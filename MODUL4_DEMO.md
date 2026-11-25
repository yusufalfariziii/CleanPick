# CleanPick — PKPL Modul 4 Demo

## Scope

Dokumentasi demo memuat dua White-Box Testing dan Unit Testing untuk 8 fitur Customer.

### 8 fitur demo
1. Login
2. Register
3. Forgot Password
4. Create Order / Pemesanan
5. Price Preview / Order Confirmation
6. Order Detail
7. Cancel Order
8. Search Riwayat Pesanan

**Payment tidak dimasukkan ke scope demo 8 fitur ini** agar fitur Search yang baru ditambahkan masuk ke delapan fitur yang didemokan.

## White-Box Testing
- White-Box #1: Create Order / `CreateOrder.call()`
  - Cyclomatic Complexity = 5
  - Independent Path = 5
  - Statement Coverage target = 9/9 = 100%
  - Branch Coverage target = 8/8 = 100%
- White-Box #2: Search Riwayat Pesanan / `SearchOrders.call()`
  - Query kosong dan query tidak kosong merupakan dua jalur utama.
  - Test juga mencakup query cocok, tidak cocok, dan pencarian berdasarkan tanggal.

## Unit Testing Framework
Flutter `flutter_test` + `mocktail`.

Test file utama:
`test/module4_unit_test.dart`

Test doubles:
- **Mock**: `MockAuthRepository`, `MockOrderRepository` — memverifikasi interaksi use case dengan repository.
- **Fake**: `FakeOrderRepository` — menyediakan repository sederhana untuk mengisolasi validasi CreateOrder.

## Perintah
```bash
flutter pub get
flutter test test/module4_unit_test.dart
flutter test --coverage
```

Hasil PASS/coverage harus dicantumkan setelah command dijalankan pada komputer dengan Flutter SDK.

## GitHub Evidence
- Issue URL: isi setelah Issue dibuat.
- Dedicated Unit Testing commit URL: isi setelah commit dibuat.
