# Kontribusi Utama SIMPAS UMKM

1. **Manajemen rantai pasok terintegrasi.** Supplier, pembelian, penerimaan,
   penjualan, stok, penyesuaian, laporan, dan audit trail berada pada satu alur
   transaksi yang menjaga referensi antar dokumen.
2. **Rekonsiliasi stok sistem dan stok fisik IoT.** Pembacaan load cell menjadi
   pembanding, bukan transaksi stok kedua. Selisih harus diperiksa dan koreksi
   resmi dilakukan melalui penyesuaian stok.
3. **Predictive analytics permintaan.** Histori penjualan harian dievaluasi
   secara kronologis dengan Linear Regression, Random Forest, atau ARIMA serta
   metrik MAE, RMSE, MAPE, WAPE, dan R².
4. **Rekomendasi restok kembali ke purchasing.** Forecast, stok minimum, dan stok
   tersedia menghasilkan rekomendasi yang dapat dikonversi satu kali menjadi
   draft Purchase Order dengan supplier dan harga yang dapat diaudit.

Fitur administrasi, bilingual, tema, dan responsive UI mendukung penggunaan,
tetapi bukan kontribusi penelitian utama.
