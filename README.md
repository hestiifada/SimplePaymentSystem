# Simple Blockchain Payment System

Smart contract untuk sistem pembayaran sederhana iuran dan kantin kampus, menggunakan token uji internal di atas blockchain.

**Kelompok:** Hesti Ifada Mustio, Fasya Gilar Amali
**File kontrak:** `SimplePaymentSystem.sol`
**Bahasa / versi:** Solidity `^0.8.24`
**Lisensi:** MIT

---

## Deskripsi Singkat

`SimplePaymentSystem` adalah smart contract yang mencatat pembayaran iuran dan transaksi kantin kampus memakai token uji internal bernama Kampus Pay Token (KPT). Admin kampus mencetak saldo ke wallet mahasiswa, mahasiswa dapat memindahkan saldo antar sesama, dan pembayaran hanya dapat ditujukan ke merchant yang sudah didaftarkan admin, sehingga tidak ada dana yang mengalir ke alamat sembarangan.

Setiap pencetakan, transfer, dan pembayaran tersimpan sebagai transaksi dan event di blockchain, lengkap dengan keterangan pembayaran. Catatan ini tidak dapat diubah atau dihapus setelah terkonfirmasi, sehingga pengelola kampus maupun mahasiswa dapat mengaudit riwayat kas yang sama tanpa harus saling percaya pada satu pembukuan manual.

Kontrol akses dipisahkan berdasarkan peran: admin memegang hak pencetakan token dan pendaftaran merchant melalui modifier `onlyOwner`, sementara mahasiswa hanya dapat membelanjakan saldo miliknya sendiri. Seluruh perpindahan saldo divalidasi terlebih dahulu terhadap saldo pengirim, alamat tujuan, dan status merchant.

Proyek ini dibuat sebagai praktikum mata kuliah Teknologi Blockchain. Token di dalamnya adalah token uji tanpa nilai uang dan tidak terhubung ke sistem keuangan kampus yang sebenarnya.

---

## 1. Latar Belakang

| Aspek | Keterangan |
|---|---|
| **Masalah** | Pembayaran iuran dan kantin kampus perlu pencatatan yang dapat diaudit. Pencatatan manual (buku kas, nota kertas) mudah hilang, sulit dicocokkan, dan tidak transparan bagi mahasiswa maupun pengelola. |
| **Solusi** | Saldo token uji internal yang dicatat di blockchain; setiap transfer dan pembayaran tersimpan permanen sebagai transaksi dan event. |
| **Komponen blockchain** | Token sederhana (`balances`), event `Transfer`, immutability ledger, kontrol akses berbasis alamat. |
| **User** | Admin/kampus, mahasiswa, merchant (kantin / unit penerima iuran). |
| **Transaksi** | Pencetakan token uji (top-up), transfer antar mahasiswa, pembayaran ke merchant. |
| **Output** | Riwayat transaksi per akun dan saldo yang dapat diverifikasi siapa saja. Token uji tanpa nilai uang. |

---

## 2. Struktur Data

| Variabel | Tipe | Fungsi |
|---|---|---|
| `owner` | `address` | Admin/kampus, satu-satunya yang boleh mencetak token dan mendaftarkan merchant. |
| `name`, `symbol` | `string` | Identitas token uji: "Kampus Pay Token" / "KPT". |
| `totalSupply` | `uint256` | Jumlah seluruh token uji yang beredar. |
| `balances` | `mapping(address => uint256)` | Saldo token tiap akun. |
| `isMerchant` | `mapping(address => bool)` | Daftar merchant resmi penerima pembayaran. |

---

## 3. Daftar Fungsi

| Fungsi | Akses | Keterangan |
|---|---|---|
| `registerMerchant(address _merchant)` | Admin | Mendaftarkan kantin atau unit iuran sebagai penerima pembayaran resmi. |
| `mint(address _to, uint256 _amount)` | Admin | Mencetak token uji ke akun tujuan (top-up saldo mahasiswa). |
| `transfer(address _to, uint256 _amount)` | Semua | Memindahkan saldo antar akun, misalnya mahasiswa ke mahasiswa. |
| `pay(address _merchant, uint256 _amount, string _note)` | Semua | Membayar ke merchant terdaftar; `_note` berisi keterangan pembayaran. |
| `balanceOf(address _account)` | Semua (view) | Menampilkan saldo sekaligus peran akun (admin / merchant / mahasiswa). |

### Event

| Event | Dipicu saat |
|---|---|
| `MerchantRegistered(merchant)` | Merchant baru didaftarkan admin. |
| `Minted(to, amount)` | Admin mencetak token uji. |
| `Transfer(from, to, amount)` | Setiap perpindahan saldo, termasuk mint (`from` = alamat nol) dan pembayaran. |
| `PaymentMade(payer, merchant, amount, note)` | Pembayaran ke merchant, lengkap dengan keterangan. |

---

## 4. Validasi dan Keamanan

**Validasi saldo.** Fungsi `transfer` dan `pay` memeriksa `balances[msg.sender] >= _amount` sebelum saldo dikurangi, sehingga pembayaran melebihi saldo akan di-*revert* dengan pesan "Saldo tidak mencukupi."

**Tanpa overflow.** Solidity versi 0.8 ke atas sudah memeriksa overflow dan underflow aritmetika secara bawaan — operasi yang melewati batas `uint256` otomatis membatalkan transaksi. Karena itu kontrak ini tidak memerlukan pustaka SafeMath, dan tidak ada blok `unchecked` di dalamnya.

**Kontrol akses.** Modifier `onlyOwner` membatasi `mint` dan `registerMerchant` hanya untuk admin/kampus, sehingga mahasiswa tidak dapat menambah saldonya sendiri.

**Validasi lain.** Alamat nol ditolak, jumlah nol ditolak, transfer ke diri sendiri ditolak, dan pembayaran hanya dapat ditujukan ke alamat yang terdaftar sebagai merchant.

---

## 5. Cara Menjalankan di Remix IDE

1. Buka [remix.ethereum.org](https://remix.ethereum.org), buat file baru `SimplePaymentSystem.sol`, lalu salin isi kontrak ke dalamnya.
2. Pada tab **Solidity Compiler**, pilih versi compiler `0.8.24` atau lebih baru, lalu tekan **Compile**.
3. Pada tab **Deploy & Run Transactions**, pilih environment **Remix VM (Cancun)** agar mendapat akun latihan, lalu tekan **Deploy**. Akun yang sedang aktif saat deploy menjadi `owner`.

### Skenario demo

| Langkah | Akun | Aksi |
|---|---|---|
| 1 | Akun 1 (admin) | Deploy kontrak. |
| 2 | Akun 1 | `registerMerchant` dengan alamat Akun 2 sebagai kantin. |
| 3 | Akun 1 | `mint` 1000 ke alamat Akun 3 sebagai top-up mahasiswa. |
| 4 | Akun 3 | `pay(alamat Akun 2, 250, "Makan siang")`. |
| 5 | — | `balanceOf` Akun 3 → 750, `balanceOf` Akun 2 → 250. |
| 6 | Akun 3 | `transfer(alamat Akun 4, 100)` untuk menunjukkan transfer antar mahasiswa. |

### Pengujian kasus gagal

| Percobaan | Hasil yang diharapkan |
|---|---|
| `pay` melebihi saldo | Revert: "Error: Saldo tidak mencukupi." |
| `pay` ke alamat belum terdaftar | Revert: "Error: Tujuan bukan merchant resmi kampus." |
| `mint` dari akun mahasiswa | Revert: "Akses ditolak: Hanya admin/kampus yang dapat mengakses." |
| `transfer` dengan jumlah 0 | Revert: "Error: Jumlah transfer harus lebih dari nol." |

Riwayat transaksi dan event dapat dilihat pada panel terminal Remix di bagian bawah layar, termasuk isi event `PaymentMade` beserta keterangannya.

---

## 6. Batasan

Token pada kontrak ini adalah token uji tanpa nilai uang dan tidak terhubung dengan sistem keuangan kampus yang sebenarnya.

Blockchain hanya membuktikan bahwa saldo berpindah antar alamat; kontrak tidak dapat membuktikan bahwa barang atau jasa benar-benar diterima oleh pembayar. Penyelesaian sengketa tetap berada di luar sistem.

Satu akun kampus diwakili satu alamat wallet. Jika kunci privat mahasiswa hilang, saldonya tidak dapat dipulihkan oleh admin, karena kontrak ini tidak menyediakan fungsi pemulihan atau pembekuan akun.

Pencatatan bersifat publik pada jaringan tempat kontrak di-deploy, sehingga pola transaksi suatu alamat dapat diamati pihak lain meskipun identitas aslinya tidak tercantum.
