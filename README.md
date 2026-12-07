# Analisis Kinerja Bisnis Kimia Farma 2020-2023

Project final task Big Data Analytics (Rakamin x Kimia Farma).

## Isi repository
- `01_tabel_analisa.sql` : query pembuatan tabel analisa di BigQuery (16 kolom wajib)
- `02_inventory_ringkasan.sql` : ringkasan inventory per cabang dan per produk (analisa tambahan)
- `03_pengecekan.sql` : query validasi hasil

## Sumber data
kf_final_transaction, kf_kantor_cabang, kf_product, kf_inventory
(BigQuery project `rakamin-kf-analytics-516514`, dataset `kimia_farma`)

## Catatan perhitungan
- `persentase_gross_laba` mengikuti tier harga pada soal (harga sebelum diskon)
- `nett_sales` = harga x (1 - diskon)
- `nett_profit` = nett_sales x persentase_gross_laba (asumsi: laba dihitung dari harga setelah diskon)
- `kf_inventory` tidak digabung langsung ke tabel analisa karena tidak memiliki kolom tanggal dan satu
  pasangan cabang-produk memiliki rata-rata 4,07 baris, sehingga penggabungan akan menggandakan transaksi

## Dashboard
Looker Studio: https://datastudio.google.com/reporting/0870f037-827e-4a88-8d88-c971b8eecc3b
