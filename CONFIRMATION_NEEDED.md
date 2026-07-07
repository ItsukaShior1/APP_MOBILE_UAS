# Konfirmasi Diperlukan Sebelum Patch

Mohon dijawab sebelum saya mulai patch besar (butuh effort + ngerubah banyak file).

## 1. Icon Notifikasi

Base64 PNG yang kamu kasih itu adalah **kotak hitam/kecil ~24×24 px**, BUKAN icon
"appointment-reminders" dari Flaticon. Total cuma ~600 bytes (icon asli ~10–20 KB).

Pilihan:
- (A) Pakai itu apa adanya (bakal kelihatan kotak hitam di notif bar)
- (B) Pakai icon Material Icons default Flutter (Icons.notifications) — aman, gak ada
      asset tambahan
- (C) Saya generate icon sederhana dari teks/glyph di Flutter (mis. bell SVG)
- (D) Kasih ulang base64 yang asli kalau saya salah decode

## 2. Strategi Notifikasi

(A) **In-app only**: Tabel `notifications` di Supabase + bell icon di AppBar tiap screen,
    buka layar khusus untuk list. Tidak ada push notification native.

(B) **Local notifications + Supabase realtime**: Pakai `flutter_local_notifications`,
    listener realtime Supabase, saat ada perubahan → trigger local notif di status bar.
    Butuh:
      - Tambah dep: `flutter_local_notifications`, `permission_handler`
      - Permission: POST_NOTIFICATIONS, CAMERA, READ_MEDIA_IMAGES (Android 13+)
      - Inisialisasi di main.dart

Rekomendasi saya: **(B)** karena lebih terasa "notifikasi beneran" di HP.

## 3. Pemberitahuan Apa Saja

Trigger notifikasi (per-user):
- User: tiket mereka → status berubah ke assigned/in_progress/closed
- Helpdesk: tiket ditugaskan ke dia
- Admin: tiket baru dibuat
- Siapa saja yg komen di tiket yang relevan: ada balasan

Konfirmasi scope event ini OK?

## 4. Camera Permission

Saya akan tambah ini ke AndroidManifest.xml + permission_handler:
- CAMERA
- (Optional) NOTIFICATION (Android 13+)
- image_picker sudah handle READ_MEDIA_IMAGES sendiri

## 5. Workflow

Saya kerjakan step-by-step:
  1. Setup permission + manifest
  2. SQL: tambah tabel `notifications`
  3. Service: NotificationService + RealtimeListener
  4. UI: bell icon di AppBar + NotificationsScreen
  5. Trigger: di setiap assignTicket/startWorking/finishTicket/addComment
  6. Test build apk

---

Jawab dengan format:
  1. (huruf) - pilihan icon
  2. (A/B) - strategi notifikasi
  3. (yes/no) - event trigger OK?
  4. (yes/no) - saya lanjut
