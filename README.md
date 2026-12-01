# CoreRetail

> **Sistem Point of Sale (POS), Manajemen Inventaris Cerdas, dan Analitik Finansial Ritel Modern.**

CoreRetail adalah aplikasi web Point of Sale (POS) dan kontrol inventaris berbasis Django yang dirancang untuk mempercepat transaksi kasir, mengotomatiskan rekonsiliasi stok gudang, dan menyajikan laporan laba bersih bisnis secara akurat.

---

## 📌 Overview

Banyak toko ritel skala kecil dan menengah menghadapi kendala operasional akibat biaya pengadaan perangkat scanner barcode fisik yang mahal, risiko ketidaksesuaian stok (*overselling*) saat jam sibuk, serta perhitungan laba usaha yang tidak akurat akibat fluktuasi harga modal beli.

CoreRetail hadir sebagai solusi terpadu dengan memanfaatkan kamera laptop atau ponsel pintar sebagai pemindai barcode berbasis web, mengunci transaksi pemotongan stok di PostgreSQL secara atomik (*row-level locking*), mengintegrasikan pembayaran digital via Midtrans Snap, serta mencatat snapshot harga modal historis untuk laporan keuangan dan margin laba bersih yang presisi.

---

## 🚀 Key Features

* **Point of Sale (POS) & Kamera Scanner:** Pemindaian barcode ritel 1D (EAN-13, Code-128, dll.) secara *real-time* via kamera browser (QuaggaJS) dan otomatisasi *add-to-cart*.
* **Multi-Metode Pembayaran:** Mendukung pembayaran Tunai (kalkulasi kembalian dan diskon otomatis) serta pembayaran digital via **Midtrans Snap** (QRIS, Virtual Account, Kartu Debit/Kredit).
* **Manajemen Inventaris & Pengadaan:** Pengelolaan katalog produk, peringatan stok menipis (*low stock alert*), penerimaan barang dari supplier, dan pencatatan stok opname fisik.
* **Mutasi Stok Terpadu:** Linimasa riwayat aliran barang yang menyatukan 5 aktivitas: Penjualan, Pembelian Supplier, Retur, Stok Opname, dan Penyesuaian Manual.
* **Supervisi, Keamanan & Backup:** Kontrol hak akses berbasis peran (Kasir, Admin Gudang, Supervisor, Owner), pembatalan transaksi (*void*), retur barang, *audit trail* (`AuditLog`), dan unduh cadangan data JSON/SQLite.
* **Laporan Finansial & Produk:** Dashboard analitik omzet dan laba bersih riil (harian, mingguan, bulanan, tahunan), visualisasi grafik tren Chart.js, serta ekspor laporan transaksi ke CSV.

---

## 🛠️ Tech Stack

| Komponen | Teknologi | Peran & Fungsi |
| :--- | :--- | :--- |
| **Backend** | Python 3.12+ & Django 6.1 (Gunicorn) | Logika bisnis utama, ORM, autentikasi, dan WSGI server produksi |
| **Frontend** | HTML5, Tailwind CSS, Lucide Icons | Antarmuka kasir dan dashboard responsif |
| **Barcode Engine** | QuaggaJS | Pemrosesan citra kamera peramban untuk deteksi barcode 1D |
| **Database** | PostgreSQL 15+ (`psycopg`, `dj-database-url`) | Penyimpanan data relasional dengan *row-level locking* atomik (fallback SQLite) |
| **Cache & Session**| Redis 7 (`django-redis`) | Caching query kategori dan akselerasi session keranjang (`cached_db`) |
| **Payment Gateway**| Midtrans Snap API | Pembayaran QRIS & VA dengan verifikasi signature HMAC SHA-512 |
| **DevOps & CI/CD** | Docker, Compose, GitHub Actions | Kontainerisasi Web + PostgreSQL + Redis dan otomatisasi unit testing |

---

## 📂 Project Structure

```text
DjangoPOS/
├── inti_project/        # Konfigurasi sistem Django (settings, urls, wsgi)
├── POSsystem/           # Modul inti aplikasi POS & inventaris
│   ├── templates/       # Template HTML antarmuka pengguna
│   ├── templatetags/    # Filter kustom peran pengguna (RBAC)
│   ├── decorators.py    # Decorator otorisasi peran (@group_required)
│   ├── models.py        # Skema entitas (Produk, Transaksi, AuditLog, dll.)
│   ├── views.py         # Logika alur kasir, gudang, dan analitik
│   └── tests.py         # Pengujian unit otomatis sistem
├── .github/workflows/   # Pipeline CI/CD GitHub Actions (PostgreSQL + Redis)
├── Dockerfile           # Konfigurasi build kontainer aplikasi
├── docker-compose.yml   # Orkestrasi layanan Web, PostgreSQL, dan Redis
├── entrypoint.sh        # Wait-for-DB, migrasi otomatis, setup role, & static files
├── requirements.txt     # Dependensi paket Python
└── manage.py            # Utilitas CLI Django
```

---

## ⚙️ Installation & Setup

### Opsi 1: Menggunakan Docker Compose (Direkomendasikan)

Pastikan Docker telah terpasang dan berjalan, lalu jalankan perintah berikut:

```bash
# 1. Clone repositori & masuk ke direktori
git clone https://github.com/RoihanTauhid/Django-POS.git
cd Django-POS

# 2. Salin template environment
cp .env.example .env

# 3. Jalankan container aplikasi, PostgreSQL, dan Redis
docker compose up -d --build
```
Aplikasi siap diakses di: **`http://127.0.0.1:8000`**

### Opsi 2: Instalasi Manual (Lokal)

1. **Siapkan Virtual Environment & Dependensi:**
   ```bash
   python3 -m venv env
   source env/bin/activate  # Windows: env\Scripts\activate
   pip install -r requirements.txt
   ```

2. **Siapkan PostgreSQL & Konfigurasi `.env`:**
   Pastikan service PostgreSQL (dan Redis opsional) aktif, buat database (mis. `coreretail_db`), lalu salin & sesuaikan `.env`:
   ```bash
   cp .env.example .env
   ```
   Contoh isi konfigurasi `.env` (kosongkan `DB_NAME` jika ingin fallback ke SQLite):
   ```env
   DB_NAME=coreretail_db
   DB_USER=postgres
   DB_PASSWORD=password_anda
   DB_HOST=127.0.0.1
   DB_PORT=5432
   REDIS_URL=redis://127.0.0.1:6379/1
   MIDTRANS_SERVER_KEY=SB-Mid-server-xxxxxxxxxxxx
   MIDTRANS_CLIENT_KEY=SB-Mid-client-xxxxxxxxxxxx
   MIDTRANS_IS_PRODUCTION=False
   ```

3. **Migrasi Database, Peran Bawaan & Jalankan Server:**
   ```bash
   python manage.py migrate
   python manage.py setup_roles
   python manage.py runserver
   ```
   Buka peramban di **`http://127.0.0.1:8000`**. *(Catatan: Pemindai kamera peramban berjalan normal di `localhost`; akses via IP jaringan lokal memerlukan protokol HTTPS).*

---

## 👤 Author

* **Pengembang:** Roihan Tauhid
* **Kontak:** [roihanntauhidd@gmail.com](mailto:roihanntauhidd@gmail.com)
* **Repositori:** [github.com/RoihanTauhid/Django-POS](https://github.com/RoihanTauhid/Django-POS)
