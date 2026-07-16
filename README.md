# E-Ticketing Helpdesk Mobile App

Aplikasi mobile E-Ticketing Helpdesk berbasis Flutter dengan backend Supabase.

## Fitur

- Autentikasi (login, register, reset password) via Supabase Auth
- 3 role pengguna: User, Helpdesk, Admin
- Alur tiket otomatis:
  - User membuat tiket -> status `open`
  - Admin menugaskan ke Helpdesk -> status `assigned`
  - Helpdesk mulai kerjakan -> status `in_progress`
  - Helpdesk selesaikan -> status `closed`
- Riwayat tiket (tracking perubahan status)
- Komentar pada tiket
- Upload lampiran (gambar)
- Dashboard statistik
- Bottom navigation bar

## Setup Supabase

### 1. Buat Project Supabase

1. Buka https://supabase.com dan sign in (Anda sudah sign in)
2. Klik "New Project"
3. Isi nama project, password database, dan region
4. Tunggu project selesai dibuat (~1-2 menit)

### 2. Setup Database Schema

1. Di dashboard Supabase, buka menu **SQL Editor** (icon database di sidebar kiri)
2. Klik **New Query**
3. Copy seluruh isi file `supabase_setup.sql` dari project ini
4. Paste ke SQL Editor
5. Klik **Run** untuk menjalankan

Script ini akan otomatis membuat:
- Tabel `profiles`, `tickets`, `ticket_history`, `ticket_comments`
- Trigger auto-create profile saat user signup
- Row Level Security (RLS) policies
- Storage bucket untuk lampiran

### 3. Dapatkan API Credentials

1. Di Supabase Dashboard, buka **Settings** -> **API**
2. Copy nilai:
   - **Project URL** (contoh: `https://xxxxx.supabase.co`)
   - **anon public key** (string panjang yang dimulai dengan `eyJ...`)

### 4. Konfigurasi di Flutter

Edit file `lib/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://xxxxx.supabase.co'; // paste Project URL
  static const String supabaseAnonKey = 'eyJhbGc...';             // paste anon key
}
```

### 5. Setup Authentication (Opsional)

Supabase sudah mengaktifkan email auth by default. Jika ingin disable email confirmation:

1. Buka **Authentication** -> **Providers** -> **Email**
2. Toggle OFF "Confirm email"

### 6. Buat User Admin & Helpdesk Awal

**Cara 1: Lewat Aplikasi (disarankan)**

1. Jalankan aplikasi (`flutter run`)
2. Klik "Daftar" dan buat akun baru (otomatis jadi User)
3. Untuk ubah ke Admin/Helpdesk, jalankan SQL ini di SQL Editor:

```sql
UPDATE public.profiles
SET role = 'admin'
WHERE email = 'email.admin@anda.com';

UPDATE public.profiles
SET role = 'helpdesk'
WHERE email = 'email.helpdesk@anda.com';
```

**Cara 2: Manual via Supabase Dashboard**

1. **Authentication** -> **Users** -> **Add User** -> **Create new user**
2. Setelah dibuat, copy User UID-nya
3. Jalankan SQL di SQL Editor:
   ```sql
   UPDATE public.profiles
   SET role = 'admin', name = 'Admin', username = 'admin'
   WHERE id = 'paste-uid-disini';
   ```

## Cara Menjalankan

### Install Dependencies

```bash
flutter pub get
```

### Run di Android

```bash
flutter run
```

### Build APK

```bash
flutter build apk --release
```

## Alur Penggunaan

### Sebagai User
1. Login dengan email/username + password
2. Tekan tombol "Buat Tiket" di Beranda atau tab "Tiket Saya"
3. Isi judul, deskripsi, dan (opsional) lampiran
4. Tekan "Simpan Tiket" -> otomatis status `open`
5. Pantau status tiket di tab "Tiket Saya"

### Sebagai Admin
1. Login dengan akun admin
2. Buka tab "Semua Tiket"
3. Filter status `Buka`
4. Tap tiket -> tekan "Tugaskan ke Helpdesk"
5. Pilih helpdesk -> status otomatis `assigned`

### Sebagai Helpdesk
1. Login dengan akun helpdesk
2. Buka tab "Tiket Ditugaskan"
3. Tap tiket dengan status `Ditugaskan`
4. Tekan "Mulai Kerjakan" -> status `in_progress`
5. Setelah selesai, tekan "Selesaikan Tiket" -> status `closed`

## Struktur Status Tiket

| Status      | Warna         | Trigger                              |
|-------------|---------------|--------------------------------------|
| open        | Biru          | User membuat tiket                   |
| assigned    | Ungu Tua      | Admin tugaskan ke helpdesk           |
| in_progress | Oranye        | Helpdesk tekan "Mulai Kerjakan"      |
| closed      | Hijau         | Helpdesk tekan "Selesaikan"          |

## Struktur Folder

```
lib/
  config/             # Konfigurasi Supabase
  models/             # Model data (User, Ticket, Comment)
  services/           # Service layer (auth, ticket)
  screens/            # UI screens
  utils/              # Theme, constants, helpers
  widgets/            # Reusable widgets
  main.dart           # Entry point
```

#### Contoh Preview:
![alt text](image.png)
![alt text](image-1.png)
## Tech Stack

- Flutter 3.x
- supabase_flutter ^2.5.6
- image_picker ^1.0.8
- shared_preferences ^2.5.3