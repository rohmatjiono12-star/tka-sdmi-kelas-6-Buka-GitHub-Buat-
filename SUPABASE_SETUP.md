# Menyiapkan database online TKA SD/MI

Website latihan yang sudah terbit tetap dapat digunakan tanpa langkah ini. File `supabase/schema.sql` menyiapkan struktur database aman untuk pengembangan akun dan rekap nilai online.

## Yang disiapkan
- Profil dengan peran siswa, guru, orang tua, dan admin.
- Kelas dan keanggotaan siswa.
- Hubungan orang tua-anak yang harus diverifikasi.
- Riwayat percobaan Bahasa Indonesia dan Matematika.
- Row Level Security (RLS): siswa hanya dapat mengirim dan melihat percobaannya sendiri; guru melihat hasil siswa di kelasnya; orang tua hanya melihat hasil anak yang sudah diverifikasi.

## Langkah membuat database
1. Buat proyek di https://supabase.com/ lalu tunggu database siap.
2. Buka **SQL Editor** pada proyek.
3. Buka file `supabase/schema.sql` di repository ini, salin seluruh isinya, tempel ke SQL Editor, lalu tekan **Run**.
4. Di Supabase, buka **Project Settings → API**. Simpan **Project URL** dan **publishable/anon key**. Jangan pernah menaruh **service_role/secret key** di website atau membagikannya di chat.
5. Simpan kedua nilai tersebut untuk tahap integrasi aplikasi berikutnya.

## Catatan keamanan
- Pendaftaran publik otomatis diberi peran siswa. Peran guru/orang tua/admin harus ditetapkan setelah identitas diverifikasi oleh pengelola.
- Relasi orang tua-anak dan keanggotaan kelas perlu dibuat melalui alur admin yang terverifikasi.
- Skema database ini belum berarti login dan sinkronisasi sudah aktif di website. Integrasi frontend dilakukan setelah URL dan publishable/anon key proyek tersedia, lalu perlu diuji dengan beberapa akun.
