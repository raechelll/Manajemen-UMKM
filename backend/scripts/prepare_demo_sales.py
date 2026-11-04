"""Prepare dated sales through the real API for a controlled demonstration.

The default mode is preview-only. Completed sales are intentionally not rolled
back because they are real business transactions and stock movements.
"""

import argparse
from datetime import date, timedelta
from decimal import Decimal, ROUND_HALF_UP
from getpass import getpass

import httpx


PATTERN = (
    Decimal("0.80"),
    Decimal("1.00"),
    Decimal("1.20"),
    Decimal("1.10"),
    Decimal("0.90"),
    Decimal("1.30"),
    Decimal("0.70"),
)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--base-url", default="http://localhost:8000")
    parser.add_argument("--email", default="admin@iotumkm.local")
    parser.add_argument("--password")
    parser.add_argument("--warehouse-id", type=int, required=True)
    parser.add_argument("--product-code", required=True)
    parser.add_argument("--days", type=int, default=21)
    parser.add_argument("--base-quantity", type=Decimal, default=Decimal("1"))
    parser.add_argument("--unit-price", type=Decimal, required=True)
    parser.add_argument("--end-date", type=date.fromisoformat, default=date.today())
    parser.add_argument("--confirm", action="store_true")
    args = parser.parse_args()

    if not 14 <= args.days <= 90:
        parser.error("--days harus antara 14 dan 90")
    if args.base_quantity <= 0 or args.unit_price < 0:
        parser.error("kuantitas harus positif dan harga tidak boleh negatif")

    password = args.password or getpass("Password akun SIMPAS: ")
    client = httpx.Client(base_url=args.base_url.rstrip("/"), timeout=20)
    login = client.post("/auth/login", json={"email": args.email, "password": password})
    login.raise_for_status()

    stock_response = client.get(
        "/sales/stock-options", params={"warehouse_id": args.warehouse_id}
    )
    stock_response.raise_for_status()
    product = next(
        (
            item
            for item in stock_response.json()
            if item["kode_produk"].upper() == args.product_code.upper()
        ),
        None,
    )
    if not product:
        raise SystemExit("Produk aktif tidak ditemukan pada gudang tersebut")

    rows = []
    start_date = args.end_date - timedelta(days=args.days - 1)
    for index in range(args.days):
        quantity = (args.base_quantity * PATTERN[index % len(PATTERN)]).quantize(
            Decimal("0.001"), rounding=ROUND_HALF_UP
        )
        rows.append((start_date + timedelta(days=index), quantity))

    required_stock = sum((quantity for _, quantity in rows), Decimal("0"))
    available_stock = Decimal(str(product["stok_saat_ini"]))
    print(f"Produk       : {product['kode_produk']} · {product['nama_produk']}")
    print(f"Gudang       : {args.warehouse_id}")
    print(f"Rentang      : {rows[0][0]} s.d. {rows[-1][0]} ({len(rows)} hari)")
    print(f"Stok tersedia: {available_stock} {product['satuan']}")
    print(f"Stok terpakai: {required_stock} {product['satuan']}")

    if required_stock > available_stock:
        raise SystemExit("Stok tidak cukup; penerimaan barang harus dilakukan dahulu")
    if not args.confirm:
        print("PREVIEW saja. Tambahkan --confirm untuk membuat dan menyelesaikan transaksi.")
        return

    created = 0
    for sale_date, quantity in rows:
        payload = {
            "id_pelanggan": None,
            "id_gudang": args.warehouse_id,
            "tanggal_penjualan": sale_date.isoformat(),
            "catatan": "[DEMO-HISTORI] Transaksi demonstrasi melalui API resmi",
            "items": [
                {
                    "id_produk": product["id_produk"],
                    "jumlah": str(quantity),
                    "harga_satuan": str(args.unit_price),
                }
            ],
        }
        response = client.post("/sales", json=payload)
        response.raise_for_status()
        sale = response.json()
        try:
            completed = client.post(f"/sales/{sale['id_penjualan']}/complete")
            completed.raise_for_status()
        except Exception:
            client.post(f"/sales/{sale['id_penjualan']}/cancel")
            raise
        created += 1
        print(f"OK {sale_date} {sale['nomor_penjualan']} · {quantity} {product['satuan']}")

    print(f"SELESAI {created} transaksi nyata dibuat melalui workflow Penjualan.")


if __name__ == "__main__":
    main()
