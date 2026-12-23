glowstoreDROP DATABASE IF EXISTS glowstore;
CREATE DATABASE glowstore
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE glowstore;

-- 1. USERS
CREATE TABLE users (
  id_user INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  username VARCHAR(50) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin', 'staff_gudang') NOT NULL DEFAULT 'staff_gudang'
);

-- 2. PELANGGAN
CREATE TABLE pelanggan (
  id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  telepon VARCHAR(20) NOT NULL,
  alamat TEXT NOT NULL
);

-- 3. KATEGORI
CREATE TABLE kategori (
  id_kategori INT AUTO_INCREMENT PRIMARY KEY,
  nama_kategori VARCHAR(100) NOT NULL UNIQUE
);

-- 4. PEMASOK
CREATE TABLE pemasok (
  id_pemasok INT AUTO_INCREMENT PRIMARY KEY,
  nama_pemasok VARCHAR(120) NOT NULL,
  telepon VARCHAR(20) NOT NULL,
  email VARCHAR(100) NULL,
  alamat TEXT NOT NULL
);

-- 5. GUDANG
CREATE TABLE gudang (
  id_gudang INT AUTO_INCREMENT PRIMARY KEY,
  nama_gudang VARCHAR(100) NOT NULL,
  kota VARCHAR(100) NOT NULL,
  alamat TEXT NOT NULL
);

-- 6. PRODUK
CREATE TABLE produk (
  id_produk INT AUTO_INCREMENT PRIMARY KEY,
  kode_sku VARCHAR(50) NOT NULL UNIQUE,
  id_kategori INT NOT NULL,
  id_pemasok INT NOT NULL,
  nama_produk VARCHAR(150) NOT NULL,
  merk VARCHAR(100) NOT NULL,
  shade_varian VARCHAR(100) NULL,
  no_bpom VARCHAR(50) NOT NULL,
  harga DECIMAL(12,2) NOT NULL,
  tanggal_kedaluwarsa DATE NOT NULL,
  CONSTRAINT chk_produk_harga CHECK (harga > 0),
  CONSTRAINT fk_produk_kategori FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori) ON DELETE RESTRICT,
  CONSTRAINT fk_produk_pemasok FOREIGN KEY (id_pemasok) REFERENCES pemasok(id_pemasok) ON DELETE RESTRICT
);

-- 7. STOK (M:N produk <-> gudang)
CREATE TABLE stok (
  id_stok INT AUTO_INCREMENT PRIMARY KEY,
  id_produk INT NOT NULL,
  id_gudang INT NOT NULL,
  jumlah_stok INT NOT NULL DEFAULT 0,
  stok_minimum INT NOT NULL DEFAULT 5,
  diperbarui_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_stok_produk_gudang UNIQUE (id_produk, id_gudang),
  CONSTRAINT chk_stok_jumlah CHECK (jumlah_stok >= 0),
  CONSTRAINT chk_stok_minimum CHECK (stok_minimum >= 0),
  CONSTRAINT fk_stok_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk) ON DELETE RESTRICT,
  CONSTRAINT fk_stok_gudang FOREIGN KEY (id_gudang) REFERENCES gudang(id_gudang) ON DELETE RESTRICT
);

-- 8. PESANAN
CREATE TABLE pesanan (
  id_pesanan INT AUTO_INCREMENT PRIMARY KEY,
  kode_pesanan VARCHAR(50) NOT NULL UNIQUE,
  id_pelanggan INT NOT NULL,
  id_gudang INT NOT NULL,
  tanggal_pesan DATETIME NOT NULL,
  total_harga DECIMAL(12,2) NOT NULL DEFAULT 0,
  status_pesanan ENUM('menunggu', 'diproses', 'dikirim', 'selesai', 'dibatalkan', 'retur') NOT NULL DEFAULT 'menunggu',
  CONSTRAINT chk_pesanan_total CHECK (total_harga >= 0),
  CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan) ON DELETE RESTRICT,
  CONSTRAINT fk_pesanan_gudang FOREIGN KEY (id_gudang) REFERENCES gudang(id_gudang) ON DELETE RESTRICT
);

-- 9. DETAIL PESANAN (M:N pesanan <-> produk)
CREATE TABLE detail_pesanan (
  id_detail INT AUTO_INCREMENT PRIMARY KEY,
  id_pesanan INT NOT NULL,
  id_produk INT NOT NULL,
  qty INT NOT NULL,
  harga_satuan DECIMAL(12,2) NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  CONSTRAINT uq_detail_pesanan_produk UNIQUE (id_pesanan, id_produk),
  CONSTRAINT chk_detail_qty CHECK (qty > 0),
  CONSTRAINT chk_detail_harga CHECK (harga_satuan >= 0),
  CONSTRAINT chk_detail_subtotal CHECK (subtotal >= 0),
  CONSTRAINT fk_detail_pesanan FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan) ON DELETE RESTRICT,
  CONSTRAINT fk_detail_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk) ON DELETE RESTRICT
);

-- 10. PEMBAYARAN (1:N terhadap pesanan)
CREATE TABLE pembayaran (
  id_pembayaran INT AUTO_INCREMENT PRIMARY KEY,
  id_pesanan INT NOT NULL,
  metode_bayar VARCHAR(50) NOT NULL,
  jumlah_bayar DECIMAL(12,2) NOT NULL,
  tanggal_bayar DATETIME NULL,
  status_bayar ENUM('menunggu', 'lunas', 'gagal', 'refund') NOT NULL DEFAULT 'menunggu',
  CONSTRAINT chk_pembayaran_jumlah CHECK (jumlah_bayar > 0),
  CONSTRAINT fk_pembayaran_pesanan FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan) ON DELETE RESTRICT
);

-- 11. PENGIRIMAN (1:1 terhadap pesanan)
CREATE TABLE pengiriman (
  id_pengiriman INT AUTO_INCREMENT PRIMARY KEY,
  id_pesanan INT NOT NULL UNIQUE,
  kurir VARCHAR(50) NOT NULL,
  no_resi VARCHAR(100) NULL UNIQUE,
  tanggal_kirim DATETIME NULL,
  status_kirim ENUM('diproses', 'dikirim', 'selesai', 'dibatalkan', 'retur') NOT NULL DEFAULT 'diproses',
  CONSTRAINT fk_pengiriman_pesanan FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan) ON DELETE RESTRICT
);

-- 12. LOG STOK
CREATE TABLE log_stok (
  id_log INT AUTO_INCREMENT PRIMARY KEY,
  id_produk INT NOT NULL,
  id_gudang INT NOT NULL,
  id_user INT NULL,
  jenis ENUM('masuk', 'keluar', 'batal', 'retur') NOT NULL,
  qty INT NOT NULL,
  keterangan VARCHAR(255) NULL,
  waktu DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_log_qty CHECK (qty > 0),
  CONSTRAINT fk_log_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk) ON DELETE RESTRICT,
  CONSTRAINT fk_log_gudang FOREIGN KEY (id_gudang) REFERENCES gudang(id_gudang) ON DELETE RESTRICT,
  CONSTRAINT fk_log_user FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE RESTRICT
);

-- SEED DATA UJI (Password semua akun: "password")
INSERT INTO users (nama, username, password_hash, role) VALUES
('Admin Utama', 'admin_glow', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
('Budi Santoso', 'staff_medan', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'staff_gudang'),
('Nadia Putri', 'staff_aceh', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'staff_gudang');

INSERT INTO kategori (nama_kategori) VALUES
('Lip Care'), ('Skincare'), ('Complexion'), ('Sun Care'), ('Cleanser');

INSERT INTO pemasok (nama_pemasok, telepon, email, alamat) VALUES
('PT Kosmetik Jaya', '0215550192', 'sales@kosmetikjaya.co.id', 'Kawasan Industri Pulogadung, Jakarta'),
('CV Glow Indo', '0227788990', 'order@glowindo.id', 'Jl. Soekarno Hatta No. 88, Bandung'),
('PT Pesona Cantik Nusantara', '0318899001', 'cs@pesonacantik.co.id', 'Jl. Ahmad Yani No. 14, Surabaya'),
('CV Aura Medika Beauty', '0614455667', 'info@auramedika.id', 'Jl. Sisingamangaraja No. 22, Medan'),
('PT Natural Derm Lab', '0219988776', 'distribusi@naturalderm.co.id', 'Kawasan BSD City, Tangerang');

INSERT INTO gudang (nama_gudang, kota, alamat) VALUES
('Gudang Pusat Medan', 'Medan', 'Jl. Gatot Subroto Km. 5, Medan'),
('Gudang Cabang Banda Aceh', 'Banda Aceh', 'Jl. Panglima Polem No. 18, Banda Aceh'),
('Gudang Cabang Lhokseumawe', 'Lhokseumawe', 'Jl. Merdeka No. 9, Lhokseumawe');

INSERT INTO pelanggan (nama, email, telepon, alamat) VALUES
('Rina Putri', 'rina@mail.com', '081234567801', 'Jl. Setia Budi No. 12, Medan'),
('Sari Dewi', 'sari@mail.com', '081234567802', 'Jl. Teuku Umar No. 45, Banda Aceh'),
('Dina Maharani', 'dina@mail.com', '081234567803', 'Jl. Ring Road No. 8, Medan'),
('Ayu Lestari', 'ayu@mail.com', '081234567804', 'Jl. Darussalam No. 10, Banda Aceh'),
('Putri Amelia', 'putri@mail.com', '081234567805', 'Jl. Iskandar Muda No. 21, Lhokseumawe'),
('Larasati Wulandari', 'laras@mail.com', '081234567806', 'Jl. Dr. Mansyur No. 3, Medan'),
('Nisa Rahma', 'nisa@mail.com', '081234567807', 'Jl. Cut Nyak Dien No. 15, Banda Aceh'),
('Fitri Handayani', 'fitri@mail.com', '081234567808', 'Jl. Jamin Ginting No. 55, Medan'),
('Siti Nurhaliza', 'siti@mail.com', '081234567809', 'Jl. Sudirman No. 19, Lhokseumawe'),
('Maya Kartika', 'maya@mail.com', '081234567810', 'Jl. Diponegoro No. 7, Medan'),
('Tania Febriani', 'tania@mail.com', '081234567811', 'Jl. Sultan Iskandar No. 30, Banda Aceh'),
('Intan Permata', 'intan@mail.com', '081234567812', 'Jl. Adam Malik No. 4, Medan'),
('Citra Kirana', 'citra@mail.com', '081234567813', 'Jl. Pahlawan No. 16, Binjai'),
('Bella Saphira', 'bella@mail.com', '081234567814', 'Jl. Ahmad Yani No. 28, Lhokseumawe'),
('Rani Anggraini', 'rani@mail.com', '081234567815', 'Jl. Gajah Mada No. 11, Medan'),
('Vina Panduwinata', 'vina@mail.com', '081234567816', 'Jl. Lampriet No. 2, Banda Aceh'),
('Wulan Guritno', 'wulan@mail.com', '081234567817', 'Jl. Cemara Asri No. 9, Medan'),
('Gita Savitri', 'gita@mail.com', '081234567818', 'Jl. Krueng Aceh No. 14, Banda Aceh'),
('Hana Saraswati', 'hana@mail.com', '081234567819', 'Jl. Krakatau No. 6, Medan'),
('Kezia Aurelia', 'kezia@mail.com', '081234567820', 'Jl. Panglateh No. 13, Lhokseumawe');

INSERT INTO produk (kode_sku, id_kategori, id_pemasok, nama_produk, merk, shade_varian, no_bpom, harga, tanggal_kedaluwarsa) VALUES
('GLS-001', 1, 1, 'Velvet Lip Cream', 'GlowBeauty', '03 Terracotta', 'NA18251300112', 85000.00, '2028-06-30'),
('GLS-002', 2, 2, 'Niacinamide Serum', 'GlowSkin', '30ml', 'NA18250104521', 145000.00, '2028-09-15'),
('GLS-003', 2, 2, 'Hydrating Toner', 'GlowSkin', '150ml', 'NA18251200881', 95000.00, '2028-04-20'),
('GLS-004', 4, 5, 'Sunscreen SPF 50', 'SunShield', '50ml', 'NA18251700334', 110000.00, '2028-11-10'),
('GLS-005', 5, 3, 'Cleansing Balm', 'PureDrop', '100gr', 'NA18251201442', 135000.00, '2028-03-25'),
('GLS-006', 2, 5, 'Vitamin C Serum', 'LumiLab', '20ml', 'NA18250107719', 155000.00, '2028-08-01'),
('GLS-007', 3, 1, 'Matte Cushion', 'GlowBeauty', '02 Natural Beige', 'NA18250300912', 185000.00, '2028-07-14'),
('GLS-008', 1, 3, 'Lip Tint Berry', 'ChicLip', '05 Berry Red', 'NA18251302210', 65000.00, '2028-05-30'),
('GLS-009', 3, 4, 'Setting Spray', 'AuraMist', '100ml', 'NA18251203318', 99000.00, '2028-10-01'),
('GLS-010', 2, 2, 'Sheet Mask Aloe', 'GlowSkin', '25ml', 'NA18250204455', 25000.00, '2027-12-31'),
('GLS-011', 1, 1, 'Lip Oil Honey', 'GlowBeauty', 'Clear Gold', 'NA18251305511', 79000.00, '2028-02-18'),
('GLS-012', 3, 4, 'Loose Powder', 'AuraMist', 'Translucent', 'NA18250406623', 120000.00, '2028-08-22'),
('GLS-013', 5, 5, 'Micellar Water', 'PureDrop', '250ml', 'NA18251207734', 58000.00, '2028-01-30'),
('GLS-014', 4, 5, 'Sun Stick Matte', 'SunShield', '20gr', 'NA18251708845', 125000.00, '2028-06-15'),
('GLS-015', 2, 2, 'Retinol Night Cream', 'LumiLab', '30gr', 'NA18250109956', 175000.00, '2028-09-09'),
('GLS-016', 3, 1, 'Concealer Liquid', 'GlowBeauty', '01 Ivory', 'NA18250301167', 92000.00, '2028-04-12'),
('GLS-017', 5, 3, 'Gentle Facial Wash', 'PureDrop', '100ml', 'NA18251202278', 68000.00, '2028-10-20'),
('GLS-018', 1, 3, 'Lip Balm Rose', 'ChicLip', 'Soft Pink', 'NA18251303389', 49000.00, '2027-11-11'),
('GLS-019', 2, 4, 'Eye Cream Peptide', 'AuraMist', '15ml', 'NA18250104490', 160000.00, '2026-10-01'),
('GLS-020', 4, 5, 'Soothing Gel Aloe', 'SunShield', '200ml', 'NA18250105501', 72000.00, '2027-01-05');

INSERT INTO stok (id_produk, id_gudang, jumlah_stok, stok_minimum) VALUES
(1, 1, 49, 5), (2, 1, 28, 5), (3, 1, 35, 5), (4, 1, 40, 5), (5, 1, 22, 5),
(6, 1, 3, 5),
(7, 1, 18, 5), (8, 1, 50, 5), (9, 1, 25, 5), (10, 1, 80, 10),
(11, 1, 30, 5), (12, 1, 20, 5), (13, 1, 45, 5), (14, 1, 15, 5), (15, 1, 12, 5),
(16, 1, 4, 5),
(17, 1, 38, 5), (18, 1, 60, 5), (19, 1, 6, 5), (20, 1, 19, 5),
(1, 2, 37, 5), (2, 2, 14, 5), (4, 3, 21, 5), (8, 3, 29, 5);

INSERT INTO pesanan (kode_pesanan, id_pelanggan, id_gudang, tanggal_pesan, total_harga, status_pesanan) VALUES
('INV-001', 1, 1, '2026-12-10 14:00:00', 375000.00, 'selesai'),
('INV-002', 2, 2, '2026-12-11 10:00:00', 255000.00, 'dikirim'),
('INV-003', 3, 1, '2026-12-12 09:30:00', 315000.00, 'selesai'),
('INV-004', 4, 1, '2026-12-13 15:20:00', 370000.00, 'diproses'),
('INV-005', 5, 3, '2026-12-14 11:45:00', 265000.00, 'menunggu'),
('INV-006', 6, 1, '2026-12-15 16:10:00', 155000.00, 'dikirim'),
('INV-007', 7, 1, '2026-12-16 13:05:00', 198000.00, 'dibatalkan'),
('INV-008', 8, 1, '2026-12-17 08:50:00', 165000.00, 'selesai'),
('INV-009', 9, 2, '2026-12-18 17:30:00', 145000.00, 'retur'),
('INV-010', 10, 3, '2026-12-19 12:15:00', 110000.00, 'diproses');

INSERT INTO detail_pesanan (id_pesanan, id_produk, qty, harga_satuan, subtotal) VALUES
(1, 1, 1, 85000.00, 85000.00),
(1, 2, 2, 145000.00, 290000.00),
(2, 1, 3, 85000.00, 255000.00),
(3, 4, 2, 110000.00, 220000.00),
(3, 3, 1, 95000.00, 95000.00),
(4, 7, 2, 185000.00, 370000.00),
(5, 5, 1, 135000.00, 135000.00),
(5, 8, 2, 65000.00, 130000.00),
(6, 6, 1, 155000.00, 155000.00),
(7, 9, 2, 99000.00, 198000.00),
(8, 10, 4, 25000.00, 100000.00),
(8, 8, 1, 65000.00, 65000.00),
(9, 2, 1, 145000.00, 145000.00),
(10, 4, 1, 110000.00, 110000.00);

INSERT INTO pembayaran (id_pesanan, metode_bayar, jumlah_bayar, tanggal_bayar, status_bayar) VALUES
(1, 'QRIS', 375000.00, '2026-12-10 14:03:00', 'lunas'),
(2, 'Transfer BCA', 255000.00, '2026-12-11 10:04:00', 'lunas'),
(3, 'E-Wallet DANA', 315000.00, '2026-12-12 09:35:00', 'lunas'),
(4, 'Transfer Mandiri', 200000.00, '2026-12-13 15:25:00', 'lunas'),
(4, 'Transfer Mandiri', 170000.00, '2026-12-14 09:00:00', 'lunas'),
(5, 'QRIS', 265000.00, NULL, 'menunggu'),
(6, 'Transfer BRI', 155000.00, '2026-12-15 16:14:00', 'lunas'),
(7, 'QRIS', 198000.00, '2026-12-16 13:10:00', 'refund'),
(8, 'E-Wallet GoPay', 165000.00, '2026-12-17 08:55:00', 'lunas'),
(9, 'Transfer BCA', 145000.00, '2026-12-18 17:34:00', 'refund'),
(10, 'QRIS', 110000.00, '2026-12-19 12:18:00', 'lunas');

INSERT INTO pengiriman (id_pesanan, kurir, no_resi, tanggal_kirim, status_kirim) VALUES
(1, 'J&T Express', 'JT8829104401', '2026-12-10 16:30:00', 'selesai'),
(2, 'JNE Reguler', 'JNE990123802', '2026-12-11 15:00:00', 'dikirim'),
(3, 'SiCepat', 'SC7712345603', '2026-12-12 14:20:00', 'selesai'),
(4, 'J&T Express', NULL, NULL, 'diproses'),
(5, 'JNE Reguler', NULL, NULL, 'diproses'),
(6, 'SiCepat', 'SC7712345606', '2026-12-15 18:00:00', 'dikirim'),
(7, 'J&T Express', NULL, NULL, 'dibatalkan'),
(8, 'JNE Reguler', 'JNE990123808', '2026-12-17 13:00:00', 'selesai'),
(9, 'SiCepat', 'SC7712345609', '2026-12-18 19:00:00', 'retur'),
(10, 'J&T Express', NULL, NULL, 'diproses');

INSERT INTO log_stok (id_produk, id_gudang, id_user, jenis, qty, keterangan, waktu) VALUES
(1, 1, 1, 'masuk', 50, 'Stok awal dari PT Kosmetik Jaya', '2026-12-01 09:00:00'),
(2, 1, 1, 'masuk', 30, 'Stok awal dari CV Glow Indo', '2026-12-01 09:10:00'),
(1, 1, NULL, 'keluar', 1, 'Pengurangan otomatis INV-001', '2026-12-10 14:05:00'),
(2, 1, NULL, 'keluar', 2, 'Pengurangan otomatis INV-001', '2026-12-10 14:05:00'),
(1, 2, 3, 'keluar', 3, 'Pengiriman INV-002', '2026-12-11 10:10:00'),
(4, 1, 2, 'keluar', 2, 'Pengiriman INV-003', '2026-12-12 09:40:00'),
(3, 1, 2, 'keluar', 1, 'Pengiriman INV-003', '2026-12-12 09:40:00'),
(7, 1, 2, 'keluar', 2, 'Alokasi stok INV-004', '2026-12-14 09:15:00'),
(6, 1, 2, 'keluar', 1, 'Pengiriman INV-006', '2026-12-15 16:20:00'),
(9, 1, 1, 'batal', 2, 'Pengembalian stok pembatalan INV-007', '2026-12-16 14:00:00'),
(10, 1, 2, 'keluar', 4, 'Pengiriman INV-008', '2026-12-17 09:00:00'),
(2, 2, 3, 'retur', 1, 'Retur pelanggan INV-009', '2026-12-19 10:00:00');