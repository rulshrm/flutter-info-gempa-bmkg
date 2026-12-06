# Info Gempa BMKG (`info_gempa_bmkg`)

Aplikasi monitoring informasi gempa bumi di Indonesia berbasis **Flutter** yang mengimplementasikan konsumsi **REST API** menggunakan data terbuka resmi dari **BMKG** (*Badan Meteorologi, Klimatologi, dan Geofisika*). Proyek ini menerapkan arsitektur berlapis (*Layered Architecture*) dengan pemisahan antara *Model*, *Service*, *Provider* (`ChangeNotifier`), dan *UI Layer*.

---

## Arsitektur & Implementasi REST API

| Konsep | Implementasi pada Proyek | Lokasi File |
| :--- | :--- | :--- |
| **Protokol & Metode HTTP** | Permintaan data ke server menggunakan `http.get` dengan header `Accept: application/json` dan validasi kode status `200 OK` | `lib/services/bmkg_service.dart` |
| **Serialisasi JSON** | Konversi respons `JSON` (`jsonDecode`) ke objek Dart menggunakan factory constructor `GempaModel.fromJson` | `lib/models/gempa_model.dart` |
| **Parallel Fetching** | Pengambilan 3 endpoint sekaligus secara efisien menggunakan `Future.wait` | `lib/providers/gempa_provider.dart` |
| **State Management** | Pengelolaan state loading, error, filter kategori, pencarian wilayah, dan waktu sinkronisasi dengan `ChangeNotifier` (`Provider`) | `lib/providers/gempa_provider.dart` |
| **Error & Timeout Handling** | Penanganan galat jaringan menggunakan blok `try-catch` serta batas waktu koneksi (`TimeoutException` 10 detik) | `lib/services/bmkg_service.dart` |

---

## Endpoint API yang Digunakan

Seluruh data diambil secara *real-time* dari **BMKG Open Data API** (`https://data.bmkg.go.id/DataMKG/TEWS`) tanpa memerlukan *API Key*:

| Endpoint | Metode | Deskripsi Data |
| :--- | :-: | :--- |
| `/autogempa.json` | `GET` | Mengambil 1 data gempa bumi paling mutakhir beserta tautan peta guncangan (*Shakemap*) |
| `/gempaterkini.json` | `GET` | Mengambil daftar 15 kejadian gempa bumi terkini dengan magnitudo $\ge 5.0$ |
| `/gempadirasakan.json` | `GET` | Mengambil daftar 15 kejadian gempa bumi terakhir yang dirasakan oleh masyarakat |

---

## Fitur Utama

* **Sorotan Gempa Terbaru (`Autogempa`):** Menampilkan kartu utama kejadian gempa terkini lengkap dengan magnitudo, lokasi pusat, kedalaman, koordinat, dan status potensi tsunami.
* **Filter Kategori & Pencarian Wilayah:** Perpindahan cepat antara kategori **Gempa M ≥ 5.0** dan **Gempa Dirasakan** menggunakan `SegmentedButton`, disertai kolom pencarian berdasarkan nama wilayah.
* **Peta Guncangan Interaktif (*Shakemap*):** Menampilkan peta guncangan resmi dari BMKG dengan dukungan perbesaran (*zoom in/out*) menggunakan `InteractiveViewer`.
* **Detail Informasi & Salin Cepat:** Modal *bottom sheet* berisi rincian parameter gempa, tombol **Salin Info** ke *clipboard*, serta **Panduan Skala Intensitas (MMI)**.
* **Pembaruan Data (*Refresh*):** Mendukung *pull-to-refresh* (`RefreshIndicator`) dan tombol muat ulang pada `AppBar` dengan penanda waktu sinkronisasi terakhir.

---

## Struktur Direktori

```text
info_gempa_bmkg/
├── pubspec.yaml
└── lib/
    ├── main.dart                     # Entry point & konfigurasi ChangeNotifierProvider
    ├── models/
    │   └── gempa_model.dart          # Model data & serialisasi JSON BMKG
    ├── services/
    │   └── bmkg_service.dart         # HTTP GET request ke endpoint BMKG
    ├── providers/
    │   └── gempa_provider.dart       # Logika state management, filter & pencarian
    └── pages/
        └── gempa_page.dart           # Antarmuka utama, daftar gempa & modal detail
```

---

## Persyaratan & Dependensi

Flutter SDK (^3.0.0 atau versi terbaru)

Pustaka pihak ketiga pada `pubspec.yaml`:

- `http` — Komunikasi HTTP ke REST API
- `provider` — Manajemen state reaktif berbasis `ChangeNotifier`

---

## Cara Menjalankan Proyek

1. Clone repositori dan masuk ke direktori proyek:

```bash
git clone <url-repositori-anda>
cd info_gempa_bmkg
```

2. Unduh seluruh dependensi proyek:

```bash
flutter pub get
```

3. Jalankan aplikasi:

   - Melalui peramban web (Microsoft Edge atau Google Chrome):

     ```bash
     flutter run -d edge
     ```

     atau

     ```bash
     flutter run -d chrome
     ```

   - Melalui emulator atau perangkat yang terhubung:

     ```bash
     flutter run
     ```