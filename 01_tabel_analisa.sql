-- =====================================================================
-- Tabel analisa kinerja bisnis Kimia Farma 2020-2023
-- Project : rakamin-kf-analytics-516514
-- Dataset : kimia_farma
-- Sumber  : kf_final_transaction (fakta), kf_kantor_cabang, kf_product (dimensi)
-- Catatan : kf_inventory tidak masuk kolom wajib, dipakai untuk analisa tambahan
-- =====================================================================

CREATE OR REPLACE TABLE `rakamin-kf-analytics-516514.kimia_farma.tabel_analisa` AS
WITH base AS (
  -- transaksi dengan data cabang dan produk.
  -- LEFT JOIN dipakai supaya tidak ada transaksi yang hilang kalau ID tidak cocok.
  -- actual_price diambil dari harga transaksi (sudah dicek sama dengan harga di kf_product).
  SELECT
    t.transaction_id,
    t.date,
    t.branch_id,
    c.branch_name,
    c.kota,
    c.provinsi,
    c.rating AS rating_cabang,
    t.customer_name,
    t.product_id,
    p.product_name,
    t.price AS actual_price,
    t.discount_percentage,
    t.rating AS rating_transaksi
  FROM `rakamin-kf-analytics-516514.kimia_farma.kf_final_transaction` AS t
  LEFT JOIN `rakamin-kf-analytics-516514.kimia_farma.kf_kantor_cabang` AS c
    ON t.branch_id = c.branch_id
  LEFT JOIN `rakamin-kf-analytics-516514.kimia_farma.kf_product` AS p
    ON t.product_id = p.product_id
),
laba AS (
  -- persentase laba ditentukan dari tier harga (harga sebelum diskon).
  SELECT
    *,
    CASE
      WHEN actual_price <= 50000  THEN 0.10
      WHEN actual_price <= 100000 THEN 0.15
      WHEN actual_price <= 300000 THEN 0.20
      WHEN actual_price <= 500000 THEN 0.25
      ELSE 0.30
    END AS persentase_gross_laba
  FROM base
)
-- nett_sales (harga setelah diskon) dan nett_profit.
-- discount_percentage berskala pecahan (0 sampai 0.15), jadi tidak dibagi 100.
-- nett_profit dihitung dari nett_sales, bukan dari harga sebelum diskon.
SELECT
  transaction_id,
  date,
  branch_id,
  branch_name,
  kota,
  provinsi,
  rating_cabang,
  customer_name,
  product_id,
  product_name,
  actual_price,
  discount_percentage,
  persentase_gross_laba,
  ROUND(actual_price * (1 - discount_percentage), 2) AS nett_sales,
  ROUND(actual_price * (1 - discount_percentage) * persentase_gross_laba, 2) AS nett_profit,
  rating_transaksi
FROM laba;
