- [x] Update `lib/services/cashier_session_report_services.dart`:
  - [x] Terapkan merge offline-first di `getHistory()` (server + local)
  - [x] Prioritaskan data local untuk sesi yang sama (berdasarkan `local_id` lalu `id`)
  - [x] Pertahankan pagination/meta konsisten

- [x] Update `lib/pages/common_widgets/cashier_session_report/cashier_session_report_per_user.dart`:
  - [x] Perbaiki deteksi shift aktif agar konsisten (`status == open` dan `shiftEndTime == null`)

- [ ] Backend optimization (`../pos_server/app/Http/Controllers/Api/CashierSessionReportApiController.php`):
  - [ ] Ringankan `getHistory()` (select minimal, relasi minimal, payload ringkas)
  - [ ] Tambah endpoint `currentSession` untuk current shift ringan
  - [ ] Optimalkan `show()` agar detail efisien dan tetap lengkap

- [ ] Routes update (`../pos_server/routes/api.php`):
  - [ ] Tambahkan route endpoint `currentSession`

- [ ] Flutter service/controller/ui:
  - [ ] `lib/services/cashier_session_report_services.dart`: tambah method hit currentSession
  - [ ] `lib/controller/cashier_session_report_controller.dart`: tambah state+fetch current shift mandiri
  - [ ] `lib/pages/common_widgets/cashier_session_report/cashier_session_report_per_user.dart`: current tab gunakan current endpoint
  - [ ] `lib/pages/common_widgets/cashier_session_report/detail_cashier_session_report.dart`: hapus loadSessions saat init, detail fetch mandiri + refresh

- [ ] Thorough testing:
  - [ ] Verifikasi Info Shift jadi lebih ringan
  - [ ] Verifikasi detail punya request mandiri dan bisa refresh
  - [ ] Verifikasi kasus internet lemah/stale data tetap konsisten
  - [ ] Verifikasi pagination history tetap benar
