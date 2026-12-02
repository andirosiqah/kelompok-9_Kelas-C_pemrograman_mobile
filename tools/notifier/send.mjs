// tools/notifier/send.mjs
// Pengirim push FCM untuk WeatherSip.
//
// Pemakaian (dari folder tools/notifier):
//   node send.mjs heat        -> push "cuaca panas" ke semua user yang punya fcmToken
//   node send.mjs evening     -> push "belum tercapai" ke user yang belum capai target hari ini
//   node send.mjs evening --dry   -> hanya tampilkan, tidak mengirim
//
// Kredensial: simpan service account di tools/notifier/serviceAccountKey.json
// (WAJIB ada di .gitignore) atau set env GOOGLE_APPLICATION_CREDENTIALS.

import { readFileSync, existsSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore, Timestamp, FieldValue } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';

const mode = process.argv[2];
const dry = process.argv.includes('--dry');
if (!['heat', 'evening', 'nudge'].includes(mode)) {
  console.error('Pemakaian: node send.mjs <heat|evening|nudge> [--dry]');

}

// --- Firebase Admin ---------------------------------------------------------
const keyPath = new URL('./serviceAccountKey.json', import.meta.url);
if (existsSync(keyPath)) {
  initializeApp({
    credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))),
  });
} else {
  initializeApp(); // pakai GOOGLE_APPLICATION_CREDENTIALS
}
const db = getFirestore();
const messaging = getMessaging();

// --- Konfigurasi (samakan dengan WeatherProvider di app) --------------------
const LAT = -5.1477;
const LON = 119.4327; // Makassar
const HEAT_THRESHOLD = 30; // °C, sama dengan level "Cuaca panas" di app
const WITA_OFFSET_MS = 8 * 60 * 60 * 1000;

// Awal hari ini (00:00 WITA) dalam bentuk Date UTC.
function startOfTodayWita() {
  const nowWita = new Date(Date.now() + WITA_OFFSET_MS);
  const midnightWitaAsUtc = Date.UTC(
    nowWita.getUTCFullYear(),
    nowWita.getUTCMonth(),
    nowWita.getUTCDate(),
  );
  return new Date(midnightWitaAsUtc - WITA_OFFSET_MS);
}

async function fetchTemperature() {
  const url =
    `https://api.open-meteo.com/v1/forecast?latitude=${LAT}&longitude=${LON}` +
    `&current=temperature_2m,apparent_temperature`;
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Open-Meteo gagal: ${res.status}`);
  const json = await res.json();
  return {
    temp: json.current.temperature_2m,
    feels: json.current.apparent_temperature,
  };
}

async function consumedToday(uid, since) {
  const snap = await db
    .collection('users')
    .doc(uid)
    .collection('waterLogs')
    .where('timestamp', '>=', Timestamp.fromDate(since))
    .get();
  return snap.docs.reduce((sum, d) => sum + (d.data().amountMl ?? 0), 0);
}

async function send(uid, token, title, body) {
  if (dry) {
    console.log(`[dry] ${uid}: ${title} | ${body}`);
    return true;
  }
  try {
    await messaging.send({
      token,
      notification: { title, body },
      data: { screen: 'home' },
      android: { notification: { channelId: 'weathersip_hydration' } },
    });
    console.log(`terkirim -> ${uid}`);
    return true;
  } catch (e) {
    console.error(`gagal -> ${uid}: ${e.code ?? e.message}`);
    // Token kedaluwarsa/tidak valid: bersihkan supaya tidak dicoba lagi.
    if (
      e.code === 'messaging/registration-token-not-registered' ||
      e.code === 'messaging/invalid-registration-token'
    ) {
      await db.collection('users').doc(uid).update({
        fcmToken: FieldValue.delete(),
      });
    }
    return false;
  }
}
async function sendNudges() {
  const pending = await db.collection('nudges').where('status', '==', 'pending').get();
  console.log(`${pending.size} colekan menunggu`);
  for (const doc of pending.docs) {
    const { fromUid, toUid } = doc.data();
    const [fromProfile, toUser] = await Promise.all([
      db.collection('publicProfiles').doc(fromUid).get(),
      db.collection('users').doc(toUid).get(),
    ]);
    const token = toUser.data()?.fcmToken;
    if (!token) {
      if (!dry) await doc.ref.update({ status: 'no_token' });
      continue;
    }
    const p = fromProfile.data() ?? {};
    const who = p.name || p.username || 'Temanmu';
    const ok = await send(toUid, token, `${who} mencolekmu 💧`,
      'Sudah minum belum? Yuk isi air putihmu sekarang.');
    if (!dry) {
      await doc.ref.update({
        status: ok ? 'sent' : 'failed',
        processedAt: FieldValue.serverTimestamp(),
      });
    }
  }
}
async function main() {
  if (mode === 'nudge') { await sendNudges(); return; }
  const users = await db.collection('users').get();
  const targets = users.docs.filter((d) => d.data().fcmToken);
  console.log(`${targets.length} user punya token FCM (mode: ${mode})`);

  if (mode === 'heat') {
    const { temp, feels } = await fetchTemperature();
    console.log(`Suhu ${temp}°C, terasa ${feels}°C`);
    if (temp < HEAT_THRESHOLD) {
      console.log('Belum melewati ambang panas, tidak ada yang dikirim.');
      return;
    }
    const title = 'Cuaca panas hari ini ☀️';
    const body =
      `Suhu ${Math.round(temp)}°C (terasa ${Math.round(feels)}°C). ` +
      `Minum lebih sering ya!`;
    for (const d of targets) await send(d.id, d.data().fcmToken, title, body);
    return;
  }

  // mode === 'evening'
  const since = startOfTodayWita();
  for (const d of targets) {
    const data = d.data();
    const goal = data.dailyGoalMl ?? 2000;
    const consumed = await consumedToday(d.id, since);
    if (consumed >= goal) continue; // sudah tercapai
    const title = 'Target minummu belum tercapai 💧';
    const body = `Baru ${consumed} ml dari ${goal} ml. Sisa ${goal - consumed} ml, yuk minum sekarang.`;
    await send(d.id, data.fcmToken, title, body);
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});