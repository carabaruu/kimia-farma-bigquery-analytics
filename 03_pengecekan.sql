-- =====================================================================
-- Query pengecekan hasil. Jalankan satu per satu (blok dipisah baris kosong).
-- =====================================================================

-- 1. Cek tabel_analisa. Hasil yang benar: 672458 baris, cabang_kosong 0, produk_kosong 0,
--    total_nett_sales 321171190319, total_nett_profit 91214988060
SELECT
  COUNT(*) AS jumlah_baris,
  COUNTIF(branch_name IS NULL) AS cabang_kosong,
  COUNTIF(product_name IS NULL) AS produk_kosong,
  ROUND(SUM(nett_sales)) AS total_nett_sales,
  ROUND(SUM(nett_profit)) AS total_nett_profit
FROM `rakamin-kf-analytics-516514.kimia_farma.tabel_analisa`;

-- 2. Cek tabel ringkasan inventory.
--    per_cabang : 1725 baris, stok 46.01 sampai 54.34
--    per_produk : 150 baris,  stok 49.0 sampai 50.87
SELECT 'per_cabang' AS tabel, COUNT(*) AS jumlah_baris,
  MIN(rata_rata_stok) AS stok_min, MAX(rata_rata_stok) AS stok_max
FROM `rakamin-kf-analytics-516514.kimia_farma.inventory_per_cabang`
UNION ALL
SELECT 'per_produk', COUNT(*), MIN(rata_rata_stok), MAX(rata_rata_stok)
FROM `rakamin-kf-analytics-516514.kimia_farma.inventory_per_produk`;
