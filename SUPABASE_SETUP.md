# Database publik TKA SD/MI Kelas 6

Website dapat digunakan umum tanpa membuat akun atau kata sandi siswa.

## Data yang dikumpulkan
Sebelum hasil dikirim ke database, siswa hanya mengisi:
- Nama siswa
- Asal sekolah

Setelah latihan, sistem menyimpan nama, sekolah, mata pelajaran, nilai, jumlah jawaban benar, jawaban, dan waktu pengiriman. Jangan meminta alamat rumah, nomor telepon, tanggal lahir, atau data sensitif lainnya.

## Menyiapkan database
1. Buat proyek di https://supabase.com/.
2. Buka **SQL Editor** pada proyek.
3. Buka file `supabase/schema.sql` di repository ini, salin seluruh isinya, tempel ke SQL Editor, lalu tekan **Run**.
4. Di **Project Settings → API**, salin **Project URL** dan **publishable/anon key** untuk integrasi website.
5. Jangan pernah memasukkan **service_role/secret key** ke dalam kode website atau membagikannya melalui chat.

## Privasi dan keamanan
- Pengunjung boleh mengirim hasil tanpa login.
- Kebijakan database mengizinkan pengiriman hasil, tetapi tidak mengizinkan pengunjung membaca, mengubah, atau menghapus data hasil dari website publik.
- Pengelola memeriksa rekap melalui dashboard Supabase yang dilindungi akun pengelola.
- Karena pengguna dapat mencakup anak-anak, tampilkan pemberitahuan privasi yang mudah dipahami dan pastikan dasar persetujuan/pemberitahuan kepada orang tua atau sekolah tersedia sebelum pengumpulan data.
- Tentukan masa penyimpanan dan hapus data yang tidak lagi diperlukan.

## Status
File SQL menyiapkan tabel dan aturan akses database. Integrasi formulir identitas, pengiriman nilai dari aplikasi, dan halaman rekap pengelola masih merupakan tahap pengembangan berikutnya.