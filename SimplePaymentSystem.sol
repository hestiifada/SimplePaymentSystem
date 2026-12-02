// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title SimplePaymentSystem
 * @dev Smart Contract untuk Sistem Pembayaran Sederhana (Iuran / Kantin Kampus)
 * Masalah: pembayaran iuran dan kantin kampus perlu pencatatan yang dapat diaudit.
 * Solusi: saldo token uji internal; transfer dan pembayaran tercatat di blockchain.
 * Kelompok: Ramadhanni Zidan, N Tahta, Kuncoro Singgih
 */
contract SimplePaymentSystem {

    // Alamat pemilik (admin/kampus) yang berhak mencetak token dan mendaftarkan merchant
    address public owner;

    // Identitas token uji internal (TANPA nilai uang / hanya untuk latihan)
    string public name = "Kampus Pay Token";
    string public symbol = "KPT";

    // Total token uji yang beredar
    uint256 public totalSupply;

    // Mapping saldo token setiap akun (mahasiswa, merchant, admin)
    mapping(address => uint256) public balances;

    // Mapping daftar merchant resmi (kantin/unit penerima iuran) yang terdaftar
    mapping(address => bool) public isMerchant;

    // Event yang dipicu saat ada pencetakan, transfer, dan pembayaran
    event Minted(address indexed to, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event PaymentMade(address indexed payer, address indexed merchant, uint256 amount, string note);
    event MerchantRegistered(address indexed merchant);

    // Modifier untuk membatasi fungsi hanya bisa dipanggil oleh owner/admin
    modifier onlyOwner() {
        require(msg.sender == owner, "Akses ditolak: Hanya admin/kampus yang dapat mengakses.");
        _;
    }

    // Constructor untuk menetapkan pembuat kontrak sebagai owner
    constructor() {
        owner = msg.sender;
    }

    // ==========================================
    // FUNGSI PENDUKUNG: Mendaftarkan Merchant
    // ==========================================
    function registerMerchant(address _merchant) public onlyOwner {
        require(_merchant != address(0), "Error: Alamat merchant tidak valid.");
        require(!isMerchant[_merchant], "Error: Merchant sudah terdaftar.");

        isMerchant[_merchant] = true;

        emit MerchantRegistered(_merchant);
    }

    // ==========================================
    // FUNGSI UTAMA 1: Mencetak Token Uji (Top Up Saldo Mahasiswa)
    // ==========================================
    function mint(address _to, uint256 _amount) public onlyOwner {
        require(_to != address(0), "Error: Alamat tujuan tidak valid.");
        require(_amount > 0, "Error: Jumlah token harus lebih dari nol.");

        // Solidity >=0.8 otomatis revert saat overflow, jadi penjumlahan aman
        totalSupply += _amount;
        balances[_to] += _amount;

        emit Minted(_to, _amount);
        emit Transfer(address(0), _to, _amount);
    }

    // ==========================================
    // FUNGSI UTAMA 2: Transfer Antar Akun (Mahasiswa ke Mahasiswa)
    // ==========================================
    function transfer(address _to, uint256 _amount) public {
        require(_to != address(0), "Error: Alamat tujuan tidak valid.");
        require(_to != msg.sender, "Error: Tidak dapat transfer ke diri sendiri.");
        require(_amount > 0, "Error: Jumlah transfer harus lebih dari nol.");
        require(balances[msg.sender] >= _amount, "Error: Saldo tidak mencukupi.");

        balances[msg.sender] -= _amount;
        balances[_to] += _amount;

        emit Transfer(msg.sender, _to, _amount);
    }

    // ==========================================
    // FUNGSI UTAMA 3: Membayar ke Merchant (Iuran / Kantin)
    // ==========================================
    function pay(address _merchant, uint256 _amount, string memory _note) public {
        require(isMerchant[_merchant], "Error: Tujuan bukan merchant resmi kampus.");
        require(_amount > 0, "Error: Jumlah pembayaran harus lebih dari nol.");
        require(balances[msg.sender] >= _amount, "Error: Saldo tidak mencukupi.");

        balances[msg.sender] -= _amount;
        balances[_merchant] += _amount;

        emit Transfer(msg.sender, _merchant, _amount);
        emit PaymentMade(msg.sender, _merchant, _amount, _note);
    }

    // ==========================================
    // FUNGSI UTAMA 4: Mengecek Saldo Akun
    // ==========================================
    function balanceOf(address _account) public view returns (uint256 saldo, string memory peran) {
        string memory currentRole;

        if (_account == owner) {
            currentRole = "ADMIN / KAMPUS";
        } else if (isMerchant[_account]) {
            currentRole = "MERCHANT (Kantin/Unit Iuran)";
        } else {
            currentRole = "MAHASISWA / UMUM";
        }

        return (balances[_account], currentRole);
    }
}
