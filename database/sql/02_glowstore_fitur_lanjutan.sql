USE glowstore;

-- A. 25 QUERY SQL RELEVAN (Q01 - Q25)
SELECT id_produk, kode_sku, nama_produk, merk, shade_varian, harga, tanggal_kedaluwarsa
FROM produk ORDER BY harga ASC;

SELECT kode_sku, nama_produk, merk, harga
FROM produk WHERE nama_produk LIKE '%Serum%' OR merk LIKE '%Glow%';

SELECT kode_sku, nama_produk, merk, tanggal_kedaluwarsa,
       CASE WHEN tanggal_kedaluwarsa < CURDATE() THEN 'Kedaluwarsa' ELSE 'Hampir Kedaluwarsa' END AS status_expired
FROM produk WHERE tanggal_kedaluwarsa <= DATE_ADD(CURDATE(), INTERVAL 30 DAY) ORDER BY tanggal_kedaluwarsa ASC;

SELECT kode_pesanan, tanggal_pesan, total_harga, status_pesanan
FROM pesanan WHERE status_pesanan IN ('menunggu', 'diproses') ORDER BY tanggal_pesan DESC;

SELECT id_pelanggan, nama, email, telepon, alamat
FROM pelanggan WHERE alamat LIKE '%Medan%';

-- Q06-Q11: 6 JOIN
SELECT p.kode_sku, p.nama_produk, p.merk, k.nama_kategori, pm.nama_pemasok, p.harga
FROM produk p
JOIN kategori k ON p.id_kategori = k.id_kategori
JOIN pemasok pm ON p.id_pemasok = pm.id_pemasok
ORDER BY k.nama_kategori, p.nama_produk;

SELECT g.nama_gudang, g.kota, p.kode_sku, p.nama_produk, s.jumlah_stok, s.stok_minimum,
       IF(s.jumlah_stok <= s.stok_minimum, 'Perlu Restock', 'Aman') AS status_stok
FROM stok s
JOIN produk p ON s.id_produk = p.id_produk
JOIN gudang g ON s.id_gudang = g.id_gudang
ORDER BY g.id_gudang, s.jumlah_stok ASC;

SELECT ps.kode_pesanan, pl.nama AS nama_pelanggan, g.nama_gudang, ps.tanggal_pesan, ps.total_harga, ps.status_pesanan
FROM pesanan ps
JOIN pelanggan pl ON ps.id_pelanggan = pl.id_pelanggan
JOIN gudang g ON ps.id_gudang = g.id_gudang
ORDER BY ps.tanggal_pesan DESC;

SELECT ps.kode_pesanan, p.kode_sku, p.nama_produk, dp.qty, dp.harga_satuan, dp.subtotal
FROM detail_pesanan dp
JOIN pesanan ps ON dp.id_pesanan = ps.id_pesanan
JOIN produk p ON dp.id_produk = p.id_produk
ORDER BY ps.id_pesanan, dp.id_detail;

SELECT ps.kode_pesanan, ps.status_pesanan, pg.kurir, pg.no_resi, pg.status_kirim
FROM pesanan ps LEFT JOIN pengiriman pg ON ps.id_pesanan = pg.id_pesanan ORDER BY ps.tanggal_pesan DESC;

SELECT l.waktu, g.nama_gudang, p.nama_produk, l.jenis, l.qty,
       COALESCE(u.nama, 'Sistem Otomatis') AS petugas, l.keterangan
FROM log_stok l
JOIN produk p ON l.id_produk = p.id_produk
JOIN gudang g ON l.id_gudang = g.id_gudang
LEFT JOIN users u ON l.id_user = u.id_user
ORDER BY l.waktu DESC;

-- Q12-Q15: 4 SUBQUERY
SELECT kode_sku, nama_produk, merk, harga FROM produk WHERE harga > (SELECT AVG(harga) FROM produk) ORDER BY harga DESC;
SELECT id_pelanggan, nama, email FROM pelanggan WHERE id_pelanggan IN (SELECT DISTINCT id_pelanggan FROM pesanan);
SELECT id_pelanggan, nama, email FROM pelanggan WHERE id_pelanggan NOT IN (SELECT DISTINCT id_pelanggan FROM pesanan);
SELECT ps.kode_pesanan, ps.total_harga, ps.status_pesanan FROM pesanan ps
WHERE COALESCE((SELECT SUM(pb.jumlah_bayar) FROM pembayaran pb WHERE pb.id_pesanan = ps.id_pesanan AND pb.status_bayar = 'lunas'), 0) >= ps.total_harga;

-- Q16-Q19: AGREGASI (COUNT, SUM, AVG, MIN, MAX)
SELECT COUNT(*) AS total_produk, ROUND(AVG(harga), 2) AS rata_rata_harga, MIN(harga) AS harga_termurah, MAX(harga) AS harga_termahal FROM produk;
SELECT COUNT(*) AS jumlah_transaksi, SUM(total_harga) AS total_omzet FROM pesanan WHERE status_pesanan IN ('selesai', 'dikirim');
SELECT SUM(jumlah_stok) AS total_unit_tersedia FROM stok;
SELECT COUNT(*) AS transaksi_lunas, SUM(jumlah_bayar) AS total_uang_lunas FROM pembayaran WHERE status_bayar = 'lunas';

-- Q20-Q22: 3 GROUP BY + HAVING
SELECT k.nama_kategori, COUNT(p.id_produk) AS jumlah_produk FROM kategori k JOIN produk p ON k.id_kategori = p.id_kategori GROUP BY k.id_kategori, k.nama_kategori HAVING COUNT(p.id_produk) > 3;
SELECT g.nama_gudang, SUM(s.jumlah_stok) AS total_stok_gudang FROM gudang g JOIN stok s ON g.id_gudang = s.id_gudang GROUP BY g.id_gudang, g.nama_gudang HAVING SUM(s.jumlah_stok) > 100;
SELECT ps.kode_pesanan, COUNT(pb.id_pembayaran) AS jumlah_pembayaran, SUM(pb.jumlah_bayar) AS total_dibayar FROM pesanan ps JOIN pembayaran pb ON ps.id_pesanan = pb.id_pesanan GROUP BY ps.id_pesanan, ps.kode_pesanan HAVING COUNT(pb.id_pembayaran) > 1;

-- Q23-Q25: LAPORAN & VALIDASI
SELECT p.kode_sku, p.nama_produk, SUM(dp.qty) AS total_terjual, SUM(dp.subtotal) AS total_pendapatan
FROM detail_pesanan dp JOIN produk p ON dp.id_produk = p.id_produk JOIN pesanan ps ON dp.id_pesanan = ps.id_pesanan
WHERE ps.status_pesanan NOT IN ('dibatalkan', 'retur') GROUP BY p.id_produk, p.kode_sku, p.nama_produk ORDER BY total_terjual DESC;

SELECT ps.kode_pesanan, ps.total_harga,
       COALESCE(SUM(CASE WHEN pb.status_bayar = 'lunas' THEN pb.jumlah_bayar ELSE 0 END), 0) AS total_lunas,
       ps.total_harga - COALESCE(SUM(CASE WHEN pb.status_bayar = 'lunas' THEN pb.jumlah_bayar ELSE 0 END), 0) AS sisa_tagihan
FROM pesanan ps LEFT JOIN pembayaran pb ON ps.id_pesanan = pb.id_pesanan GROUP BY ps.id_pesanan, ps.kode_pesanan, ps.total_harga;

SELECT jenis, COUNT(*) AS frekuensi_mutasi, SUM(qty) AS total_unit FROM log_stok GROUP BY jenis;

-- B. 2 VIEW
DROP VIEW IF EXISTS v_stok_kosmetik_gudang;
CREATE VIEW v_stok_kosmetik_gudang AS
SELECT s.id_stok, g.id_gudang, g.nama_gudang, g.kota,
       p.id_produk, p.kode_sku, p.nama_produk, p.merk, k.nama_kategori,
       p.harga, p.tanggal_kedaluwarsa, s.jumlah_stok, s.stok_minimum,
       CASE
         WHEN p.tanggal_kedaluwarsa < CURDATE() THEN 'Kedaluwarsa'
         WHEN s.jumlah_stok <= s.stok_minimum THEN 'Perlu Restock'
         ELSE 'Aman'
       END AS status_stok
FROM stok s
JOIN produk p ON s.id_produk = p.id_produk
JOIN kategori k ON p.id_kategori = k.id_kategori
JOIN gudang g ON s.id_gudang = g.id_gudang;

DROP VIEW IF EXISTS v_rekap_pesanan_lengkap;
CREATE VIEW v_rekap_pesanan_lengkap AS
SELECT ps.id_pesanan, ps.kode_pesanan, ps.tanggal_pesan,
       pl.nama AS nama_pelanggan, pl.email AS email_pelanggan,
       g.nama_gudang, ps.total_harga,
       COALESCE((SELECT SUM(pb.jumlah_bayar) FROM pembayaran pb WHERE pb.id_pesanan = ps.id_pesanan AND pb.status_bayar = 'lunas'), 0) AS total_bayar_lunas,
       ps.status_pesanan, pg.kurir, pg.no_resi, pg.status_kirim
FROM pesanan ps
JOIN pelanggan pl ON ps.id_pelanggan = pl.id_pelanggan
JOIN gudang g ON ps.id_gudang = g.id_gudang
LEFT JOIN pengiriman pg ON ps.id_pesanan = pg.id_pesanan;

-- C. 2 TRIGGER
DROP TRIGGER IF EXISTS trg_before_update_stok;
DROP TRIGGER IF EXISTS trg_after_insert_detail_pesanan;

DELIMITER //
CREATE TRIGGER trg_before_update_stok
BEFORE UPDATE ON stok
FOR EACH ROW
BEGIN
  IF NEW.jumlah_stok < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gagal: jumlah stok gudang tidak boleh negatif!';
  END IF;
END //

CREATE TRIGGER trg_after_insert_detail_pesanan
AFTER INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
  DECLARE v_id_gudang INT;
  SELECT id_gudang INTO v_id_gudang FROM pesanan WHERE id_pesanan = NEW.id_pesanan;
  UPDATE stok SET jumlah_stok = jumlah_stok - NEW.qty WHERE id_produk = NEW.id_produk AND id_gudang = v_id_gudang;
  INSERT INTO log_stok (id_produk, id_gudang, id_user, jenis, qty, keterangan)
  VALUES (NEW.id_produk, v_id_gudang, NULL, 'keluar', NEW.qty, CONCAT('Pengurangan otomatis pesanan ID #', NEW.id_pesanan));
  UPDATE pesanan SET total_harga = (SELECT COALESCE(SUM(subtotal), 0) FROM detail_pesanan WHERE id_pesanan = NEW.id_pesanan) WHERE id_pesanan = NEW.id_pesanan;
END //
DELIMITER ;

-- D. 2 STORED PROCEDURE
DROP PROCEDURE IF EXISTS sp_restock_produk;
DROP PROCEDURE IF EXISTS sp_batal_pesanan;

DELIMITER //
CREATE PROCEDURE sp_restock_produk (
  IN p_id_produk INT, IN p_id_gudang INT, IN p_id_user INT, IN p_qty INT, IN p_keterangan VARCHAR(255)
)
BEGIN
  IF p_qty <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gagal: jumlah restock harus lebih dari 0!';
  END IF;
  INSERT INTO stok (id_produk, id_gudang, jumlah_stok, stok_minimum) VALUES (p_id_produk, p_id_gudang, p_qty, 5)
  ON DUPLICATE KEY UPDATE jumlah_stok = jumlah_stok + p_qty;
  INSERT INTO log_stok (id_produk, id_gudang, id_user, jenis, qty, keterangan)
  VALUES (p_id_produk, p_id_gudang, p_id_user, 'masuk', p_qty, p_keterangan);
END //

CREATE PROCEDURE sp_batal_pesanan (
  IN p_id_pesanan INT, IN p_id_user INT, IN p_keterangan VARCHAR(255)
)
BEGIN
  DECLARE v_id_gudang INT;
  DECLARE v_status VARCHAR(30);
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_id_produk INT;
  DECLARE v_qty INT;
  DECLARE cur_detail CURSOR FOR SELECT id_produk, qty FROM detail_pesanan WHERE id_pesanan = p_id_pesanan;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  SELECT id_gudang, status_pesanan INTO v_id_gudang, v_status FROM pesanan WHERE id_pesanan = p_id_pesanan;
  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pesanan tidak ditemukan!'; END IF;
  IF v_status IN ('selesai', 'dibatalkan') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pesanan tidak dapat dibatalkan!'; END IF;

  START TRANSACTION;
  OPEN cur_detail;
  read_loop: LOOP
    FETCH cur_detail INTO v_id_produk, v_qty;
    IF v_done = 1 THEN LEAVE read_loop; END IF;
    UPDATE stok SET jumlah_stok = jumlah_stok + v_qty WHERE id_produk = v_id_produk AND id_gudang = v_id_gudang;
    INSERT INTO log_stok (id_produk, id_gudang, id_user, jenis, qty, keterangan)
    VALUES (v_id_produk, v_id_gudang, p_id_user, 'batal', v_qty, p_keterangan);
  END LOOP;
  CLOSE cur_detail;
  UPDATE pesanan SET status_pesanan = 'dibatalkan' WHERE id_pesanan = p_id_pesanan;
  UPDATE pengiriman SET status_kirim = 'dibatalkan' WHERE id_pesanan = p_id_pesanan;
  COMMIT;
END //
DELIMITER ;

-- E. 2 INDEX OPTIMASI
CREATE INDEX idx_produk_nama_merk ON produk (nama_produk, merk);
CREATE INDEX idx_pesanan_status_tanggal ON pesanan (status_pesanan, tanggal_pesan);