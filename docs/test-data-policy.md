# Kebijakan Data Pengujian

| Kategori | Definisi | Penanda | Penggunaan |
|---|---|---|---|
| REAL DATA | Transaksi operasional UMKM | Tidak memakai tag demo/simulasi | Produksi, dashboard, laporan |
| DEVELOPMENT DEMO DATA | Transaksi valid yang sengaja dibuat untuk demonstrasi | Catatan `[DEMO-HISTORI]`; hanya melalui script development dengan preview dan `--confirm` | Development/isolated test |
| SIMULATION DATA | Telemetri tanpa hardware fisik | `sumber_data=SIMULASI` | Uji MQTT, chart, threshold |

Tidak ada array business data palsu pada frontend. Generator histori tidak
berjalan saat startup dan transaksi tetap melewati endpoint Penjualan sehingga
movement serta validasi stok tetap berlaku. Data demo harus dibuat pada database
development/isolasi dan dibersihkan dengan memulihkan backup lingkungan uji;
transaksi final pada database produksi tidak boleh dihapus untuk “membersihkan” demo.
