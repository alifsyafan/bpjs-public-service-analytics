-- =====================================================================
-- Tujuan: Pemeringkatan provinsi (CTE + Window Function) & beban faskes
-- =====================================================================

-- 1. Provinsi dengan median tunggu > 55 menit
WITH ringkasan_provinsi AS (
    SELECT
        provinsi_faskes,
        COUNT(*) AS total_kunjungan,
        ROUND(
            PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY durasi_tunggu_pelayanan_menit)::NUMERIC,
            1
        ) AS median_tunggu_menit
    FROM kunjungan_bpjs
    GROUP BY provinsi_faskes
),
peringkat_provinsi AS (
    SELECT
        provinsi_faskes,
        total_kunjungan,
        median_tunggu_menit,
        DENSE_RANK() OVER (ORDER BY median_tunggu_menit DESC) AS peringkat_terlama,
        ROUND(AVG(median_tunggu_menit) OVER (), 1) AS rata_rata_median_nasional
    FROM ringkasan_provinsi
)
SELECT *
FROM peringkat_provinsi
WHERE median_tunggu_menit > 55
ORDER BY peringkat_terlama ASC, total_kunjungan DESC;

-- 2. Top 2 kategori penyakit dengan kunjungan terbanyak di tiap zonasi wilayah
WITH ringkasan_penyakit AS (
    SELECT
        wilayah_zonasi,
        kategori_penyakit,
        COUNT(*) AS total_kunjungan
    FROM kunjungan_bpjs
    GROUP BY wilayah_zonasi, kategori_penyakit
),
peringkat_penyakit AS (
    SELECT
        wilayah_zonasi,
        kategori_penyakit,
        total_kunjungan,
        ROW_NUMBER() OVER (PARTITION BY wilayah_zonasi ORDER BY total_kunjungan DESC) AS rn
    FROM ringkasan_penyakit
)
SELECT
    wilayah_zonasi,
    kategori_penyakit,
    total_kunjungan,
    rn
FROM peringkat_penyakit
WHERE rn <= 2
ORDER BY wilayah_zonasi ASC, rn ASC;

-- 3. Tipe faskes primer tersibuk (Top 1) di tiap zonasi wilayah
WITH ringkasan_faskes AS (
    SELECT
        tipe_faskes_primer,
        wilayah_zonasi,
        COUNT(*) AS total_kunjungan
    FROM kunjungan_bpjs
    GROUP BY tipe_faskes_primer, wilayah_zonasi
),
peringkat_faskes AS (
    SELECT
        tipe_faskes_primer,
        wilayah_zonasi,
        total_kunjungan,
        ROW_NUMBER() OVER (PARTITION BY wilayah_zonasi ORDER BY total_kunjungan DESC) AS rn
    FROM ringkasan_faskes
)
SELECT
    tipe_faskes_primer,
    wilayah_zonasi,
    total_kunjungan,
    rn
FROM peringkat_faskes
WHERE rn = 1
ORDER BY total_kunjungan DESC;