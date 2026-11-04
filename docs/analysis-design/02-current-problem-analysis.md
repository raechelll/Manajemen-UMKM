# Analisis Permasalahan

## Kondisi yang ditangani

Operasional rantai pasok UMKM sering tersebar di catatan terpisah. Dampaknya
adalah jumlah stok sulit direkonsiliasi, keterlambatan restok, histori transaksi
tidak mudah diaudit, dan keputusan pembelian bergantung pada perkiraan manual.
Pembacaan sensor juga berisiko dianggap sebagai transaksi, padahal sensor dapat
terlambat, duplikat, salah kalibrasi, atau sedang gagal.

## Masalah dan rancangan solusi

| Masalah | Risiko | Respons sistem |
|---|---|---|
| PO langsung dianggap stok | Stok tercatat sebelum barang tiba | Stok baru bertambah ketika receipt dibuat |
| Penerimaan melebihi PO | Stok dan hutang pembelian tidak konsisten | Lock transaksi dan validasi remaining quantity |
| Penjualan paralel | Overselling/stok negatif | Lock stok per produk-gudang dan validasi atomik |
| Sensor dianggap kebenaran transaksi | Audit trail stok hilang | IoT hanya dibandingkan; koreksi lewat stock adjustment |
| MQTT QoS 1 mengirim ulang | Reading dan alert ganda | `message_id` unik dan duplicate ignored |
| Reading terlambat | Latest reading mundur | Pisahkan event time dan receive time |
| Hari tanpa penjualan hilang | Time series bias | Resampling harian dengan zero-fill |
| Evaluasi pada data training | Metric terlalu optimistis | Split kronologis dan rolling validation bila cukup |
| Data historis dihapus fisik | Laporan/audit rusak | Soft delete dan FK memblokir permanent delete |
| Backup hanya mengembalikan status sukses | Pemulihan palsu | Verifikasi file, metadata, safety backup, dan restore atomik |

## Akar masalah

1. Tidak ada sumber data terintegrasi lintas pembelian, gudang, dan penjualan.
2. Perubahan stok tidak selalu memiliki referensi transaksi yang dapat ditelusuri.
3. Data sensor dan transaksi memiliki karakter reliabilitas yang berbeda.
4. Prediksi tanpa pemisahan waktu rawan data leakage.
5. Kontrol akses hanya di UI tidak cukup untuk melindungi endpoint.

## Kriteria keberhasilan

- Stok tidak negatif dan receipt tidak melampaui PO, termasuk saat request paralel.
- Setiap movement dapat ditelusuri ke receipt, sale, atau adjustment.
- Reading buruk tidak menjadi nilai normal dan tidak mematikan consumer.
- Forecast hanya dibuat dari data yang cukup dan metrik testing nyata.
- Aksi kritis memiliki audit log tanpa password/token.
- Restore telah dibuktikan di database isolasi, bukan database utama.

