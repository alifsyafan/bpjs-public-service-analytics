# Analisis Waktu Tunggu & Kepuasan Layanan FKTP BPJS (2026)

Portofolio analisis data _end-to-end_ untuk mengidentifikasi _bottleneck_ antrean, kesenjangan geografis, dan faktor penentu kepuasan pasien pada Fasilitas Kesehatan Tingkat Pertama (FKTP) di 38 provinsi Indonesia (n = 10.000 kunjungan).

**Interactive Dashboard:** [Buka Dashboard di Looker Studio](https://datastudio.google.com/reporting/baf21a31-daec-478d-847c-48bbffc20ada)

## 1. Tujuan & Pertanyaan Bisnis

1. Faktor kanal pendaftaran dan wilayah mana yang paling berhubungan dengan tingginya waktu tunggu pasien?
2. Apakah penggunaan Aplikasi Mobile JKN benar-benar lebih cepat dibanding loket manual secara statistik?
3. Provinsi mana yang menjadi prioritas perbaikan layanan publik?

## 2. Sumber Data & Catatan Kejujuran

- **Sumber:** Dataset Kaggle _Pelayanan BPJS Kesehatan & Faskes Primer 2026_ (lisensi CC0-1.0), 10.000 baris × 29 kolom.
- **Catatan:** Dataset ini merupakan dataset kurasi publik (bukan data internal resmi BPJS Kesehatan). Dua kolom anotasi pemodelan (`penalaran_klinis_pelayanan_cot`, `posterior_confidence`) sengaja dikecualikan dari analisis operasional.

## 3. Metodologi & Tech Stack

- **Audit & Validasi Data (Google Sheets):** Pemeriksaan kelengkapan (0 null), keunikan ID (10.000 unik), tipe data, rentang logis, dan konsistensi kategori.
- **SQL Analytics (PostgreSQL 18):** Perhitungan KPI (`FILTER (WHERE ...)`), median (`PERCENTILE_CONT`), _filtering_ sampel (`HAVING`), CTE, dan _Window Function_ (`ROW_NUMBER`, `DENSE_RANK`).
- **Statistik & EDA (Python: pandas, SciPy, seaborn):** Uji hipotesis _Welch's t-test_ (`equal_var=False`), pemeriksaan _confounding variable_ via `pd.crosstab`, dan visualisasi distribusi (_boxplot_).
- **Visualisasi & BI (Looker Studio):** Dashboard eksekutif 1 halaman dengan _KPI scorecard_, _calculated fields_, filter interaktif, dan tabel prioritas provinsi.

## 4. Temuan Utama (_Key Insights_)

- **Kepatuhan SLA Rendah:** Secara keseluruhan, hanya **21,64%** kunjungan yang terlayani ≤ 30 menit (median nasional: **51 menit**), sementara **69,75%** pasien memberi rating kepuasan ≥ 4.
- **Kesenjangan Antar Kanal Antrean:** Median waktu tunggu **Aplikasi Mobile JKN** adalah **32 menit** dibanding **Loket Manual** (**88 menit**) — selisih rata-rata ~56,7 menit (_Welch's t-test_, `p < 0.001`).
- **Bukti _Confounding Variable_:** Proporsi pengguna Mobile JKN menumpuk di **Perkotaan Padat (45,0%)** dan **Peri-Urban (45,7%)**, sedangkan di **Pedesaan (20,8%)** dan **DTPK (22,7%)** jauh lebih rendah. Artinya, keunggulan kecepatan Mobile JKN belum bisa diklaim sebagai sebab-akibat tunggal tanpa evaluasi (seperti _Difference-in-Differences_ atau RCT).
- **Kesenjangan Geografis & Provinsi Prioritas:** Wilayah **Pedesaan** (median 67 mnt) dan **DTPK** (64 mnt) tertinggal ~20 menit dibanding Perkotaan/Peri-Urban (45 mnt). Lima provinsi dengan median waktu tunggu tertinggi adalah **Kalimantan Utara (67 mnt)**, serta **Papua Selatan, Papua, Papua Barat Daya, dan Maluku Utara (58 mnt)**.

## 5. Rekomendasi Strategis

1. Prioritaskan perbaikan alur layanan dan kapasitas pendaftaran di **Kalimantan Utara, wilayah Papua, dan Maluku Utara** serta zonasi Pedesaan/DTPK.
2. Dorong adopsi **Mobile JKN** di Pedesaan/DTPK dibarengi kesiapan jaringan dan SDM faskes, bukan hanya sosialisasi aplikasi semata.
3. Kumpulkan data deret waktu sebelum–sesudah implementasi kanal digital agar dampak kebijakan dapat dievaluasi secara kausal (_Policy Impact Evaluation_).

## 6. Struktur Repositori

- `sql/01_exploratory_kpi.sql` - Verifikasi import, KPI kanal/zonasi, & top 5 provinsi.
- `sql/02_cte_window.sql` - Pemeringkatan provinsi (CTE + _Window Function_) & analisis beban faskes.
- `notebooks/01_eda_statistik.ipynb` - Uji hipotesis, cek _confounding variable_, dan _boxplot_.
- `data/raw/` - Panduan sumber dataset mentah (disimpan terpisah/read-only).
- `data/processed/` - Data turunan siap pakai (ringkasan KPI per provinsi, tanpa kolom anotasi model).
