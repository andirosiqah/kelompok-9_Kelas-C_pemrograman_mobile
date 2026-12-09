# Fakta Meong 🐾

Aplikasi Flutter yang menampilkan **fakta acak tentang kucing** dan **daftar ras kucing** dari public API. Dibuat untuk tugas mata kuliah **Pemrograman Mobile** dengan fokus pada *API handling*.

- **NIM:** D121241030
- **Nama:** Andi Rosiqah Salsabila

## Screenshot

| Tampilan utama |
|---|
| ![Tampilan utama](screenshots/home.png) |

## Sumber Data

Seluruh data berasal dari **[catfact.ninja](https://catfact.ninja)** (gratis, tanpa API key). Tidak ada data yang di-hardcode selain teks antarmuka seperti judul dan label.

| Endpoint | Kegunaan |
|---|---|
| `GET /fact` | Satu fakta acak tentang kucing |
| `GET /breeds?page={n}&limit={m}` | Daftar ras kucing dengan pagination |

## Fitur

- Menampilkan fakta acak dan tombol **Ambil Fakta Baru** (hanya mengganti fakta).
- Daftar ras kucing dengan tombol **Muat Lebih Banyak Ras** (pagination).
- Tiga kondisi tampilan yang ditangani:
  - **Loading**: skeleton yang berkedip.
  - **Sukses**: kartu fakta dan kartu ras.
  - **Error**: pesan yang jelas (tidak ada internet, timeout, server bermasalah, format data tidak sesuai) dan tombol **Coba Lagi**.
- Pull-to-refresh untuk memuat ulang seluruh data.
- Tema bertema kucing: telinga kucing pada kartu, pola jejak kaki di latar, dan avatar ras berupa wajah kucing.

## Struktur Folder

```
lib/
├── main.dart
├── models/
│   ├── cat_fact.dart       # class immutable + factory fromJson
│   ├── cat_breed.dart
│   └── breed_page.dart
├── services/
│   └── cat_service.dart    # satu-satunya file yang memanggil http
└── ui/
    ├── screens/
    │   └── home_screen.dart    # pengatur state (loading, sukses, error)
    └── widgets/                # komponen penerima data lewat constructor
        ├── breed_card.dart
        ├── cat_ears_card.dart
        ├── cat_palette.dart
        ├── error_view.dart
        ├── fact_card.dart
        ├── load_more_button.dart
        ├── loading_view.dart
        ├── paw_background.dart
        └── skeleton_box.dart
```

## Cara Menjalankan

Prasyarat: [Flutter SDK](https://docs.flutter.dev/get-started/install) terpasang dan perangkat atau emulator tersedia.

```bash
cd Tugas/Tugas_D121241030/fakta_kucing
flutter pub get
flutter run
```

Untuk menjalankan di browser:

```bash
flutter run -d chrome
```

Pengecekan kualitas kode:

```bash
flutter analyze
```

## Dependency

- [`http`](https://pub.dev/packages/http): pemanggilan API (hanya dipakai di `lib/services/cat_service.dart`).
