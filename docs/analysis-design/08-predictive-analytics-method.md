# Metode Predictive Analytics

## Sumber dan preprocessing

Sumber aktual adalah detail `penjualan` berstatus `SELESAI`, dikelompokkan per
produk dan tanggal. Rentang kalender penuh dibuat dari `data_mulai` sampai
`data_sampai`; hari tanpa transaksi diisi demand `0`. Transaksi asli tidak diubah.

Minimum teknis saat ini:

- sedikitnya 3 hari dengan penjualan aktif;
- coverage kalender sedikitnya 14 hari.

Run yang tidak memenuhi syarat ditolak dengan
`PREDICTION_DATA_INSUFFICIENT`, bukan dipaksa menghasilkan forecast.

## Split dan validasi

- Data selalu diurutkan berdasarkan tanggal.
- Sekitar 80% tanggal awal digunakan sebagai training dan 20% tanggal terbaru
  sebagai testing; testing selalu terjadi setelah training.
- Bila jumlah data memadai, evaluasi dapat memakai rolling-origin. Bila tidak,
  digunakan chronological holdout.
- Tidak ada random shuffle time series.

Metode, batas tanggal, jumlah data, ukuran training/testing, preprocessing, dan
snapshot parameter model disimpan pada `proses_prediksi` agar run dapat diaudit.

## Model

| Model | Implementasi/parameter penting |
|---|---|
| Linear Regression | Trend waktu sebagai fitur; konfigurasi tersimpan |
| Random Forest | Seed tetap untuk reproducibility; parameter tersimpan |
| ARIMA | Order dari konfigurasi model; histori kronologis |

## Metric

Untuk actual `y_i`, prediction `p_i`, dan jumlah titik `n`:

- `MAE = mean(abs(y_i - p_i))`
- `RMSE = sqrt(mean((y_i - p_i)^2))`
- `MAPE = mean(abs((y_i-p_i)/y_i))*100`, hanya untuk `y_i != 0`
- `WAPE = sum(abs(y_i-p_i))/sum(abs(y_i))*100`, tersedia jika denominator > 0
- `R² = 1 - SS_res/SS_tot`, bila variasi actual memungkinkan

WAPE diprioritaskan untuk perbandingan karena demand UMKM dapat mengandung nol.
Jika WAPE tidak tersedia, basis pemilihan beralih ke RMSE. Penjelasan model
terbaik dibentuk deterministik dari metric database, bukan narasi generatif.

## Kualitas data dan outlier

Kualitas diklasifikasikan `INSUFFICIENT`, `MINIMAL`, `ADEQUATE`, atau `GOOD`
berdasarkan jumlah titik, hari aktif, dan coverage. IQR digunakan untuk menghitung
`possible_outlier_count`; outlier tetap dipakai secara default agar sistem tidak
menghapus kejadian bisnis yang mungkin valid.

## Reproducibility

Satu prediction run merekam model, parameter, produk, rentang data, horizon,
preprocessing, train/test boundary, metric, waktu, user, dan baris hasil.
Random Forest memakai random seed tetap. Versi library/runtime belum disimpan per
run, sehingga environment container dan lock dependency tetap bagian dari evidence.

