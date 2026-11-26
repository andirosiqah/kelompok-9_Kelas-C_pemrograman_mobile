// web/firebase-messaging-sw.js
// Service worker agar browser bisa menerima notifikasi FCM saat tab di background.
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyAfiFFi_2ZX4ApItdkDiN9A_EdQuB_HEgE',
  appId: '1:198505139593:web:d7997414a07155ef912558',
  messagingSenderId: '198505139593',
  projectId: 'weathersip',
  authDomain: 'weathersip.firebaseapp.com',
  storageBucket: 'weathersip.firebasestorage.app',
  measurementId: 'G-G7VEG1X43J',
});

// Wajib dipanggil supaya SDK mengurus pesan background.
// Pesan bertipe "notification" otomatis ditampilkan oleh browser.
firebase.messaging();