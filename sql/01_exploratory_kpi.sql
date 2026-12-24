-- =====================================================================
-- Tujuan: Verifikasi import data & eksplorasi KPI pelayanan BPJS 2026
-- =====================================================================
-- 1. Verifikasi jumlah baris dan provinsi unik
SELECT COUNT(*) AS total_kunjungan,
    COUNT(DISTINCT provinsi_faskes) AS total_provinsi
FROM kunjungan_bpjs;
-- 2. Perbandingan waktu tunggu & kepatuhan target <= 30 menit per kanal antrean
SELECT kanal_pendaftaran_antrean,
    COUNT(*) AS total_kunjungan,
    ROUND(AVG(durasi_tunggu_pelayanan_menit), 1) AS mean_tunggu_menit,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY durasi_tunggu_pelayanan_menit
        )::NUMERIC,
        1
    ) AS median_tunggu_menit,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE durasi_tunggu_pelayanan_menit <= 30
        ) / COUNT(*),
        1
    ) AS pct_patuh_30_menit
FROM kunjungan_bpjs
GROUP BY kanal_pendaftaran_antrean
ORDER BY median_tunggu_menit ASC;
-- 3. Audit bottleneck waktu tunggu & kepuasan tinggi (>= 4) per zonasi wilayah
SELECT wilayah_zonasi,
    COUNT(*) AS total_kunjungan,
    ROUND(AVG(durasi_tunggu_pelayanan_menit), 1) AS mean_tunggu_menit,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY durasi_tunggu_pelayanan_menit
        )::NUMERIC,
        1
    ) AS median_tunggu_menit,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE rating_kepuasan_keseluruhan >= 4
        ) / COUNT(*),
        1
    ) AS pct_kepuasan_tinggi
FROM kunjungan_bpjs
GROUP BY wilayah_zonasi
ORDER BY median_tunggu_menit DESC;
-- 4. Top 5 provinsi dengan median waktu tunggu tertinggi (min. 200 kunjungan)
SELECT provinsi_faskes,
    COUNT(*) AS total_kunjungan,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY durasi_tunggu_pelayanan_menit
        )::NUMERIC,
        1
    ) AS median_tunggu_menit
FROM kunjungan_bpjs
GROUP BY provinsi_faskes
HAVING COUNT(*) >= 200
ORDER BY median_tunggu_menit DESC,
    total_kunjungan DESC
LIMIT 5;