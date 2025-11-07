☕ Triawan Cafe & Resto – Flutter App

Frontend mobile app untuk Triawan Cafe & Resto, aplikasi pemesanan menu café modern yang menampilkan daftar makanan dan minuman, detail produk, serta sistem keranjang (cart) dan transaksi.
Dibangun menggunakan Flutter dengan state management Provider dan gaya UI bernuansa hangat khas coffee shop ☕.

🚀 Fitur Utama

🏠 Halaman Utama (Home)

Menampilkan semua menu dengan kategori: Semua, Makanan, Coffee, Non-Coffee.

Fitur pencarian real-time berdasarkan nama menu.

Banner promo otomatis berganti setiap beberapa detik.

🧺 Keranjang (Cart)

Menampilkan daftar item yang dipilih.

Dapat menambah, mengurangi, atau menghapus item.

Total harga diperbarui secara otomatis.

📄 Detail Menu (Detail Screen)

Menampilkan foto, deskripsi, dan harga menu.

Tombol Add to Cart hanya menambahkan saat diklik (bukan otomatis dari quantity).

💳 Transaksi (Transaction Screen)

Menampilkan daftar transaksi yang telah dilakukan pengguna.

✨ Splash Screen Modern

Tampilan logo besar dengan animasi fade-in dan gradasi warna hangat elegan.

🧱 Teknologi yang Digunakan
Komponen	Teknologi
Framework	Flutter 3.x
Bahasa	Dart
State Management	Provider
Font	Google Fonts (Poppins)
HTTP Request	http
API Source	Flask RESTful API (Backend Project)
UI Design	Custom theme, gradient-based warm tone
📂 Struktur Proyek
lib/
├── main.dart                    # Entry point aplikasi
├── models/
│   └── menu_model.dart          # Struktur data menu
├── providers/
│   └── cart_provider.dart       # State management keranjang
├── screens/
│   ├── splash_screen.dart       # Splash screen dengan animasi
│   ├── home_screen.dart         # Halaman utama
│   ├── detail_screen.dart       # Detail menu
│   ├── cart_screen.dart         # Keranjang belanja
│   └── transaction_screen.dart  # Riwayat transaksi
├── services/
│   └── api_service.dart         # Koneksi ke backend Flask
└── widgets/
    └── menu_card.dart           # Komponen kartu menu

🎨 Desain & Tema Warna

Tema warna diambil dari nuansa latte dan kayu kopi, memberikan kesan hangat dan elegan.

Elemen	Warna	Hex
Warna utama	Coklat tua	#5A3825
Aksen gradasi	Karamel & cream	#F3E2C0 – #D6B38A
Background	Latte soft	#EED9C4
Teks utama	Gelap elegan	#2B1208
⚙️ Cara Menjalankan Proyek
1️⃣ Clone Repository
git clone https://github.com/username/triawan_cafe_flutter.git
cd triawan_cafe_flutter

2️⃣ Jalankan Flutter Packages
flutter pub get

3️⃣ Konfigurasi API Endpoint

Pastikan api_service.dart diarahkan ke URL backend kamu, contoh:

final String baseUrl = "http://127.0.0.1:5000/api";


Atau jika pakai hosting:

final String baseUrl = "https://triawan-cafe-api.vercel.app/api";

4️⃣ Jalankan Aplikasi
flutter run

🖼️ Preview UI
Screen	Deskripsi
Splash Screen	Tampilan awal elegan dengan animasi fade
Home Screen	Daftar menu & kategori interaktif
Detail Screen	Informasi menu & tombol tambah ke keranjang
Cart Screen	Daftar item pesanan
Transaction Screen	Riwayat transaksi pengguna
🔗 Integrasi dengan Backend

Pastikan backend API Flask sudah berjalan sebelum menjalankan aplikasi Flutter.
Aplikasi ini akan otomatis memuat data dari endpoint:

Endpoint	Deskripsi
/api/menu	Menampilkan semua menu
/api/menu/<id>	Menampilkan detail menu
/api/order	Menyimpan transaksi pengguna