-- =====================================================================
-- Ringkasan inventory Kimia Farma (analisa tambahan, bukan kolom wajib)
-- Project : rakamin-kf-analytics-516514
-- Dataset : kimia_farma
-- Catatan : kf_inventory TIDAK digabung ke tabel_analisa, karena satu pasangan
--           cabang-produk punya rata-rata 4,07 baris inventory (tanpa kolom tanggal).
--           Menggabungkannya akan menggandakan transaksi dan menggelembungkan
--           nett_sales sekitar 4 kali lipat. Karena itu inventory diringkas dulu.
-- =====================================================================

-- Tabel ringkasan inventory per cabang
CREATE OR REPLACE TABLE `rakamin-kf-analytics-516514.kimia_farma.inventory_per_cabang` AS
SELECT
  i.branch_id,
  c.branch_name,
  c.kota,
  c.provinsi,
  COUNT(*) AS jumlah_record_stok,
  COUNT(DISTINCT i.product_id) AS jumlah_produk,
  ROUND(AVG(i.opname_stock), 2) AS rata_rata_stok,
  COUNTIF(i.opname_stock = 0) AS jumlah_stok_nol,
  ROUND(SAFE_DIVIDE(COUNTIF(i.opname_stock = 0), COUNT(*)), 4) AS persen_stok_nol
FROM `rakamin-kf-analytics-516514.kimia_farma.kf_inventory` AS i
LEFT JOIN `rakamin-kf-analytics-516514.kimia_farma.kf_kantor_cabang` AS c
  ON i.branch_id = c.branch_id
GROUP BY i.branch_id, c.branch_name, c.kota, c.provinsi;

-- Tabel ringkasan inventory per produk, dibandingkan dengan penjualannya
CREATE OR REPLACE TABLE `rakamin-kf-analytics-516514.kimia_farma.inventory_per_produk` AS
WITH stok AS (
  SELECT
    product_id,
    COUNT(*) AS jumlah_record_stok,
    ROUND(AVG(opname_stock), 2) AS rata_rata_stok,
    COUNTIF(opname_stock = 0) AS jumlah_stok_nol
  FROM `rakamin-kf-analytics-516514.kimia_farma.kf_inventory`
  GROUP BY product_id
),
jual AS (
  SELECT
    product_id,
    COUNT(*) AS jumlah_transaksi,
    ROUND(SUM(nett_sales)) AS total_nett_sales
  FROM `rakamin-kf-analytics-516514.kimia_farma.tabel_analisa`
  GROUP BY product_id
)
SELECT
  s.product_id,
  p.product_name,
  p.price,
  s.jumlah_record_stok,
  s.rata_rata_stok,
  s.jumlah_stok_nol,
  j.jumlah_transaksi,
  j.total_nett_sales
FROM stok AS s
LEFT JOIN `rakamin-kf-analytics-516514.kimia_farma.kf_product` AS p
  ON s.product_id = p.product_id
LEFT JOIN jual AS j
  ON s.product_id = j.product_id;
