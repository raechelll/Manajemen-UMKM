from __future__ import annotations

from app.routers.listing import sort_order, validate_date_range

import csv
import io
import zipfile
from datetime import date, datetime
from decimal import Decimal
from html import escape
from pathlib import Path
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Query, Request
from fastapi.responses import StreamingResponse
from reportlab import __file__ as reportlab_file
from reportlab.lib import colors
from reportlab.lib.pagesizes import A3, A4, landscape
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import LongTable, Paragraph, SimpleDocTemplate, Spacer, TableStyle
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity

router = APIRouter(prefix="/reports", tags=["Reports"])

REPORTS: dict[str, dict[str, Any]] = {
    "purchases": {
        "columns": ["tanggal", "nomor", "supplier", "gudang", "status", "jumlah_item", "total_jumlah", "total_nilai"],
        "sql": """
            SELECT p.tanggal_pembelian tanggal,p.nomor_pembelian nomor,s.nama_supplier supplier,
                   g.nama_gudang gudang,p.status,count(d.id_detail_pembelian) jumlah_item,
                   COALESCE(sum(d.jumlah),0) total_jumlah,COALESCE(sum(d.jumlah*d.harga_satuan),0) total_nilai,
                   p.id_supplier,p.id_gudang,array_agg(DISTINCT d.id_produk) product_ids,NULL::text sumber_data
            FROM pembelian p JOIN supplier s ON s.id_supplier=p.id_supplier
            JOIN gudang g ON g.id_gudang=p.id_gudang
            LEFT JOIN detail_pembelian d ON d.id_pembelian=p.id_pembelian
            GROUP BY p.id_pembelian,s.nama_supplier,g.nama_gudang
        """,
        "date": "tanggal",
        "search": ["nomor", "supplier", "gudang"],
        "product_array": True,
        "order": "tanggal DESC,nomor DESC",
    },
    "sales": {
        "columns": ["tanggal", "nomor", "pelanggan", "gudang", "status", "jumlah_item", "total_jumlah", "total_nilai"],
        "sql": """
            SELECT p.tanggal_penjualan tanggal,p.nomor_penjualan nomor,COALESCE(c.nama_pelanggan,'Umum') pelanggan,
                   g.nama_gudang gudang,p.status,count(d.id_detail_penjualan) jumlah_item,
                   COALESCE(sum(d.jumlah),0) total_jumlah,COALESCE(sum(d.jumlah*d.harga_satuan),0) total_nilai,
                   p.id_pelanggan,p.id_gudang,array_agg(DISTINCT d.id_produk) product_ids,NULL::text sumber_data
            FROM penjualan p LEFT JOIN pelanggan c ON c.id_pelanggan=p.id_pelanggan
            JOIN gudang g ON g.id_gudang=p.id_gudang
            LEFT JOIN detail_penjualan d ON d.id_penjualan=p.id_penjualan
            GROUP BY p.id_penjualan,c.nama_pelanggan,g.nama_gudang
        """,
        "date": "tanggal",
        "search": ["nomor", "pelanggan", "gudang"],
        "product_array": True,
        "order": "tanggal DESC,nomor DESC",
    },
    "inventory": {
        "columns": ["tanggal", "produk", "kode_produk", "gudang", "jenis", "jumlah", "satuan", "referensi", "pengguna", "keterangan"],
        "sql": """
            SELECT m.waktu_pergerakan tanggal,p.nama_produk produk,p.kode_produk,g.nama_gudang gudang,
                   m.jenis_pergerakan jenis,m.jumlah,u.simbol satuan,
                   COALESCE(pb.nomor_penerimaan,po.nomor_pembelian,sl.nomor_penjualan,ps.nomor_penyesuaian,'-') referensi,
                   COALESCE(pg.nama,'Sistem') pengguna,m.keterangan,m.id_produk,m.id_gudang,NULL::text status,NULL::text sumber_data
            FROM pergerakan_stok m JOIN produk p ON p.id_produk=m.id_produk
            JOIN satuan u ON u.id_satuan=p.id_satuan JOIN gudang g ON g.id_gudang=m.id_gudang
            LEFT JOIN pengguna pg ON pg.id_pengguna=m.id_pengguna
            LEFT JOIN detail_penerimaan_barang dpb ON dpb.id_detail_penerimaan=m.id_detail_penerimaan
            LEFT JOIN penerimaan_barang pb ON pb.id_penerimaan=dpb.id_penerimaan
            LEFT JOIN detail_pembelian dp ON dp.id_detail_pembelian=m.id_detail_pembelian
            LEFT JOIN pembelian po ON po.id_pembelian=dp.id_pembelian
            LEFT JOIN detail_penjualan ds ON ds.id_detail_penjualan=m.id_detail_penjualan
            LEFT JOIN penjualan sl ON sl.id_penjualan=ds.id_penjualan
            LEFT JOIN penyesuaian_stok ps ON ps.id_penyesuaian=m.id_penyesuaian
        """,
        "date": "tanggal",
        "search": ["produk", "kode_produk", "referensi", "gudang"],
        "status_column": "jenis",
        "order": "tanggal DESC",
    },
    "iot": {
        "columns": ["sensor", "kode_sensor", "jenis_sensor", "gudang", "produk", "minimum", "maksimum", "rata_rata", "jumlah_pembacaan", "jumlah_alert", "periode_mulai", "periode_sampai"],
        "sql": """
            SELECT COALESCE(s.nama_sensor,s.kode_sensor) sensor,s.kode_sensor,j.nama_jenis jenis_sensor,
                   g.nama_gudang gudang,p.nama_produk produk,r.minimum,r.maksimum,r.rata_rata,
                   r.jumlah_pembacaan,a.jumlah_alert,r.periode_mulai,r.periode_sampai,
                   s.id_produk,d.id_gudang,NULL::text status,r.sumber_data,r.periode_sampai tanggal
            FROM sensor s JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
            JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat JOIN gudang g ON g.id_gudang=d.id_gudang
            LEFT JOIN produk p ON p.id_produk=s.id_produk
            LEFT JOIN LATERAL (
              SELECT min(nilai) minimum,max(nilai) maksimum,avg(nilai) rata_rata,count(*) jumlah_pembacaan,
                     min(waktu_baca) periode_mulai,max(waktu_baca) periode_sampai,
                     string_agg(DISTINCT sumber_data, ', ') sumber_data
              FROM pembacaan_sensor
              WHERE id_sensor=s.id_sensor AND status_pembacaan='OK'
                AND (CAST(:date_from AS date) IS NULL OR waktu_baca::date>=CAST(:date_from AS date))
                AND (CAST(:date_to AS date) IS NULL OR waktu_baca::date<=CAST(:date_to AS date))
            ) r ON true
            LEFT JOIN LATERAL (
              SELECT count(*) jumlah_alert FROM peringatan_sensor
              WHERE id_sensor=s.id_sensor
                AND (CAST(:date_from AS date) IS NULL OR waktu_peringatan::date>=CAST(:date_from AS date))
                AND (CAST(:date_to AS date) IS NULL OR waktu_peringatan::date<=CAST(:date_to AS date))
            ) a ON true
            WHERE s.deleted_at IS NULL AND d.deleted_at IS NULL
        """,
        "date": None,
        "search": ["sensor", "kode_sensor", "jenis_sensor", "gudang", "produk"],
        "order": "tanggal DESC NULLS LAST,sensor",
    },
    "predictions": {
        "columns": ["tanggal", "produk", "kode_produk", "model", "algoritma", "actual_demand", "forecast", "mae", "rmse", "mape", "wape", "r2", "data_quality", "rekomendasi_restock", "status"],
        "sql": """
            SELECT pp.tanggal_proses tanggal,p.nama_produk produk,p.kode_produk,mp.nama_model model,mp.algoritma,
                   COALESCE(actual.actual_demand,0) actual_demand,COALESCE(forecast.forecast,0) forecast,
                   NULLIF(pp.metrik_evaluasi->(p.id_produk::text)->>'mae','')::numeric mae,
                   NULLIF(pp.metrik_evaluasi->(p.id_produk::text)->>'rmse','')::numeric rmse,
                   NULLIF(pp.metrik_evaluasi->(p.id_produk::text)->>'mape','')::numeric mape,
                   NULLIF(pp.metrik_evaluasi->(p.id_produk::text)->>'wape','')::numeric wape,
                   NULLIF(pp.metrik_evaluasi->(p.id_produk::text)->>'r2','')::numeric r2,
                   COALESCE(pp.metrik_evaluasi->(p.id_produk::text)->>'data_quality',pp.data_quality) data_quality,
                   COALESCE(restock.rekomendasi_restock,0) rekomendasi_restock,pp.status,
                   p.id_produk,NULL::integer id_gudang,NULL::text sumber_data
            FROM proses_prediksi pp JOIN model_prediksi mp ON mp.id_model=pp.id_model
            JOIN LATERAL (
              SELECT id_produk,sum(jumlah_prediksi) forecast,min(tanggal_prediksi) mulai,max(tanggal_prediksi) selesai
              FROM hasil_prediksi WHERE id_proses_prediksi=pp.id_proses_prediksi GROUP BY id_produk
            ) forecast ON true
            JOIN produk p ON p.id_produk=forecast.id_produk
            LEFT JOIN LATERAL (
              SELECT sum(dp.jumlah) actual_demand FROM detail_penjualan dp
              JOIN penjualan sl ON sl.id_penjualan=dp.id_penjualan
              WHERE dp.id_produk=p.id_produk AND sl.status='SELESAI'
                AND sl.tanggal_penjualan::date BETWEEN forecast.mulai AND forecast.selesai
            ) actual ON true
            LEFT JOIN LATERAL (
              SELECT sum(rr.jumlah_disarankan) rekomendasi_restock
              FROM rekomendasi_restok rr JOIN hasil_prediksi h ON h.id_hasil_prediksi=rr.id_hasil_prediksi
              WHERE h.id_proses_prediksi=pp.id_proses_prediksi
            ) restock ON true
        """,
        "date": "tanggal",
        "search": ["produk", "kode_produk", "model", "algoritma"],
        "order": "tanggal DESC",
    },
}

REPORT_TITLES = {
    "id": {
        "purchases": "Laporan pembelian",
        "sales": "Laporan penjualan",
        "inventory": "Laporan persediaan",
        "iot": "Laporan IoT",
        "predictions": "Laporan prediksi",
    },
    "en": {
        "purchases": "Purchase report",
        "sales": "Sales report",
        "inventory": "Inventory report",
        "iot": "IoT report",
        "predictions": "Prediction report",
    },
}

REPORT_COLUMN_LABELS = {
    "id": {
        "tanggal": "Tanggal / waktu", "nomor": "Nomor", "supplier": "Supplier",
        "pelanggan": "Pelanggan", "gudang": "Gudang", "status": "Status",
        "jumlah_item": "Jumlah item", "total_jumlah": "Total jumlah", "total_nilai": "Total nilai",
        "produk": "Produk", "kode_produk": "Kode produk", "jenis": "Jenis", "jumlah": "Jumlah",
        "satuan": "Satuan", "referensi": "Referensi", "pengguna": "Pengguna", "keterangan": "Keterangan",
        "sensor": "Sensor", "kode_sensor": "Kode sensor", "jenis_sensor": "Jenis sensor",
        "minimum": "Minimum", "maksimum": "Maksimum", "rata_rata": "Rata-rata",
        "jumlah_pembacaan": "Jumlah pembacaan", "jumlah_alert": "Jumlah alert",
        "periode_mulai": "Awal periode", "periode_sampai": "Akhir periode", "model": "Model",
        "algoritma": "Algoritma", "actual_demand": "Actual demand", "forecast": "Forecast",
        "mae": "MAE", "rmse": "RMSE", "mape": "MAPE", "wape": "WAPE", "r2": "R²", "data_quality": "Kualitas data",
        "rekomendasi_restock": "Rekomendasi restok",
    },
    "en": {
        "tanggal": "Date / time", "nomor": "Number", "supplier": "Supplier",
        "pelanggan": "Customer", "gudang": "Warehouse", "status": "Status",
        "jumlah_item": "Item count", "total_jumlah": "Total quantity", "total_nilai": "Total value",
        "produk": "Product", "kode_produk": "Product code", "jenis": "Type", "jumlah": "Quantity",
        "satuan": "Unit", "referensi": "Reference", "pengguna": "User", "keterangan": "Notes",
        "sensor": "Sensor", "kode_sensor": "Sensor code", "jenis_sensor": "Sensor type",
        "minimum": "Minimum", "maksimum": "Maximum", "rata_rata": "Average",
        "jumlah_pembacaan": "Reading count", "jumlah_alert": "Alert count",
        "periode_mulai": "Period start", "periode_sampai": "Period end", "model": "Model",
        "algoritma": "Algorithm", "actual_demand": "Actual demand", "forecast": "Forecast",
        "mae": "MAE", "rmse": "RMSE", "mape": "MAPE", "wape": "WAPE", "r2": "R²", "data_quality": "Data quality",
        "rekomendasi_restock": "Restock recommendation",
    },
}


def _filters(definition: dict[str, Any], date_from: date | None, date_to: date | None, search: str, product_id: int | None, warehouse_id: int | None, status: str, source: str) -> tuple[str, dict[str, Any]]:
    validate_date_range(date_from, date_to)
    clauses: list[str] = []
    params: dict[str, Any] = {"date_from": date_from, "date_to": date_to}
    date_column = definition["date"]
    if date_column and date_from:
        clauses.append(f"{date_column}::date >= :date_from")
        params["date_from"] = date_from
    if date_column and date_to:
        clauses.append(f"{date_column}::date <= :date_to")
        params["date_to"] = date_to
    if search.strip():
        params["search"] = f"%{search.strip()}%"
        clauses.append("(" + " OR ".join(f"COALESCE({column}::text,'') ILIKE :search" for column in definition["search"]) + ")")
    if product_id is not None:
        clauses.append(":product_id = ANY(product_ids)" if definition.get("product_array") else "id_produk = :product_id")
        params["product_id"] = product_id
    if warehouse_id is not None:
        clauses.append("id_gudang = :warehouse_id")
        params["warehouse_id"] = warehouse_id
    if status:
        clauses.append(f"{definition.get('status_column', 'status')} = :status")
        params["status"] = status
    if source:
        clauses.append("COALESCE(sumber_data,'') ILIKE :source")
        params["source"] = f"%{source}%"
    return (" WHERE " + " AND ".join(clauses)) if clauses else "", params


def _get_definition(kind: str) -> dict[str, Any]:
    definition = REPORTS.get(kind)
    if not definition:
        raise HTTPException(status_code=404, detail="Jenis laporan tidak ditemukan")
    return definition


def _serialize(value: Any) -> Any:
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    return value


def _pdf_display(value: Any, column: str, locale: str) -> str:
    """Return compact, semantic text that cannot spill into adjacent PDF cells."""
    if value is None or value == "":
        return "—"
    display = str(value)
    if column in {"tanggal", "periode_mulai", "periode_sampai"}:
        try:
            parsed = datetime.fromisoformat(display.replace("Z", "+00:00"))
            date_part = parsed.strftime("%d/%m/%Y" if locale == "id" else "%Y-%m-%d")
            if parsed.hour or parsed.minute or parsed.second or "T" in display or " " in display:
                return f"{date_part}<br/>{parsed.strftime('%H:%M')}"
            return date_part
        except ValueError:
            pass
    if column in {"status", "jenis", "algoritma"}:
        display = display.replace("_", " ")
    return display[:240]


def _rows(db: Session, kind: str, date_from: date | None, date_to: date | None, search: str, product_id: int | None, warehouse_id: int | None, status: str, source: str, limit: int | None = None, offset: int = 0, sort: str = "") -> tuple[dict[str, Any], list[dict[str, Any]], int]:
    definition = _get_definition(kind)
    where, params = _filters(definition, date_from, date_to, search, product_id, warehouse_id, status, source)
    base = f"SELECT * FROM ({definition['sql']}) report_rows{where}"
    total = db.execute(text(f"SELECT count(*) FROM ({base}) counted"), params).scalar_one()
    direction = sort_order(sort, {"asc": "ASC", "desc": "DESC"}, "")
    order = ",".join(f"{column} {direction}" for column in definition["columns"]) if direction else definition["order"]
    sql = f"{base} ORDER BY {order}"
    if limit is not None:
        sql += " LIMIT :limit OFFSET :offset"
        params.update(limit=limit, offset=offset)
    records = [
        {key: _serialize(row.get(key)) for key in definition["columns"]}
        for row in db.execute(text(sql), params).mappings().all()
    ]
    return definition, records, total


@router.get("/options")
def options(db: Session = Depends(get_db), _: User = Depends(require_permission("reports.read"))):
    products = db.execute(text("SELECT id_produk,kode_produk,nama_produk FROM produk WHERE deleted_at IS NULL ORDER BY nama_produk")).mappings().all()
    warehouses = db.execute(text("SELECT id_gudang,nama_gudang FROM gudang WHERE deleted_at IS NULL ORDER BY nama_gudang")).mappings().all()
    return {"products": products, "warehouses": warehouses}


@router.get("/{kind}")
def report(kind: str, date_from: date | None = None, date_to: date | None = None, search: str = "", product_id: int | None = None, warehouse_id: int | None = None, status: str = "", source: str = "", sort: str = "", page: int = Query(1, ge=1), page_size: int = Query(10, ge=10, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("reports.read"))):
    definition, records, total = _rows(db, kind, date_from, date_to, search, product_id, warehouse_id, status, source, page_size, (page - 1) * page_size, sort)
    return {"columns": definition["columns"], "items": records, "total": total, "page": page, "page_size": page_size, "total_pages": (total + page_size - 1) // page_size}


def _xlsx(columns: list[str], rows: list[dict[str, Any]]) -> bytes:
    def cell(reference: str, value: Any) -> str:
        if isinstance(value, (int, float)) and not isinstance(value, bool):
            return f'<c r="{reference}"><v>{value}</v></c>'
        return f'<c r="{reference}" t="inlineStr"><is><t>{escape("" if value is None else str(value))}</t></is></c>'

    def col_name(index: int) -> str:
        name = ""
        while index:
            index, remainder = divmod(index - 1, 26)
            name = chr(65 + remainder) + name
        return name

    sheet_rows = []
    all_rows = [columns] + [[row.get(column) for column in columns] for row in rows]
    for row_index, values in enumerate(all_rows, 1):
        cells = "".join(cell(f"{col_name(column_index)}{row_index}", value) for column_index, value in enumerate(values, 1))
        sheet_rows.append(f'<row r="{row_index}">{cells}</row>')
    output = io.BytesIO()
    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as archive:
        archive.writestr("[Content_Types].xml", '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>')
        archive.writestr("_rels/.rels", '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>')
        archive.writestr("xl/workbook.xml", '<?xml version="1.0"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Report" sheetId="1" r:id="rId1"/></sheets></workbook>')
        archive.writestr("xl/_rels/workbook.xml.rels", '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>')
        archive.writestr("xl/worksheets/sheet1.xml", '<?xml version="1.0"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>' + "".join(sheet_rows) + "</sheetData></worksheet>")
    return output.getvalue()


def _pdf(
    kind: str,
    columns: list[str],
    rows: list[dict[str, Any]],
    locale: str,
    date_from: date | None,
    date_to: date | None,
) -> bytes:
    font_dir = Path(reportlab_file).parent / "fonts"
    regular_font = "Helvetica"
    bold_font = "Helvetica-Bold"
    vera = font_dir / "Vera.ttf"
    vera_bold = font_dir / "VeraBd.ttf"
    if vera.exists() and vera_bold.exists():
        if "SimpasSans" not in pdfmetrics.getRegisteredFontNames():
            pdfmetrics.registerFont(TTFont("SimpasSans", str(vera)))
            pdfmetrics.registerFont(TTFont("SimpasSans-Bold", str(vera_bold)))
        regular_font = "SimpasSans"
        bold_font = "SimpasSans-Bold"

    page_size = landscape(A4 if len(columns) <= 8 else A3)
    output = io.BytesIO()
    document = SimpleDocTemplate(
        output,
        pagesize=page_size,
        leftMargin=12 * mm,
        rightMargin=12 * mm,
        topMargin=14 * mm,
        bottomMargin=14 * mm,
        title=REPORT_TITLES[locale][kind],
        author="SIMPAS UMKM",
    )
    title_style = ParagraphStyle(
        "ReportTitle",
        fontName=bold_font,
        fontSize=17,
        leading=21,
        textColor=colors.HexColor("#0B1F33"),
        spaceAfter=4 * mm,
    )
    meta_style = ParagraphStyle(
        "ReportMeta",
        fontName=regular_font,
        fontSize=8,
        leading=11,
        textColor=colors.HexColor("#60758A"),
        spaceAfter=5 * mm,
    )
    cell_style = ParagraphStyle(
        "ReportCell",
        fontName=regular_font,
        fontSize=6.8,
        leading=8.4,
        textColor=colors.HexColor("#183047"),
        splitLongWords=1,
    )
    header_style = ParagraphStyle(
        "ReportHeader",
        parent=cell_style,
        fontName=bold_font,
        textColor=colors.white,
    )

    label = REPORT_COLUMN_LABELS[locale]
    table_rows: list[list[Any]] = [
        [Paragraph("No.", header_style)]
        + [Paragraph(escape(label.get(column, column.replace("_", " ").title())), header_style) for column in columns]
    ]
    for index, row in enumerate(rows, 1):
        values: list[Any] = [Paragraph(str(index), cell_style)]
        for column in columns:
            display = _pdf_display(row.get(column), column, locale)
            # Escape values while retaining only our semantic date line break.
            safe_display = escape(display).replace("&lt;br/&gt;", "<br/>")
            values.append(Paragraph(safe_display, cell_style))
        table_rows.append(values)

    weights = {
        "tanggal": 1.35, "nomor": 1.25, "supplier": 1.35, "pelanggan": 1.35,
        "gudang": 1.2, "produk": 1.45, "sensor": 1.35, "keterangan": 1.7,
        "referensi": 1.35, "rekomendasi_restock": 1.4,
        "periode_mulai": 1.35, "periode_sampai": 1.35,
    }
    all_weights = [0.42] + [weights.get(column, 1.0) for column in columns]
    available_width = page_size[0] - document.leftMargin - document.rightMargin
    total_weight = sum(all_weights)
    column_widths = [available_width * weight / total_weight for weight in all_weights]
    table = LongTable(
        table_rows,
        colWidths=column_widths,
        repeatRows=1,
        hAlign="LEFT",
    )
    table_style = [
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#078BA4")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("GRID", (0, 0), (-1, -1), 0.35, colors.HexColor("#CDD9E3")),
        ("LEFTPADDING", (0, 0), (-1, -1), 4),
        ("RIGHTPADDING", (0, 0), (-1, -1), 4),
        ("TOPPADDING", (0, 0), (-1, -1), 4),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
    ]
    for row_index in range(1, len(table_rows)):
        if row_index % 2 == 0:
            table_style.append(("BACKGROUND", (0, row_index), (-1, row_index), colors.HexColor("#F3F8FA")))
    table.setStyle(TableStyle(table_style))

    period_from = date_from.isoformat() if date_from else "—"
    period_to = date_to.isoformat() if date_to else "—"
    if locale == "id":
        meta = f"Periode: {period_from} sampai {period_to} · Jumlah data: {len(rows)}"
    else:
        meta = f"Period: {period_from} to {period_to} · Rows: {len(rows)}"

    def footer(canvas: Any, doc: Any) -> None:
        canvas.saveState()
        canvas.setFont(regular_font, 7)
        canvas.setFillColor(colors.HexColor("#60758A"))
        canvas.drawString(document.leftMargin, 7 * mm, "SIMPAS UMKM")
        canvas.drawRightString(page_size[0] - document.rightMargin, 7 * mm, f"{doc.page}")
        canvas.restoreState()

    story: list[Any] = [
        Paragraph(escape(REPORT_TITLES[locale][kind]), title_style),
        Paragraph(escape(meta), meta_style),
        table,
        Spacer(1, 2 * mm),
    ]
    document.build(story, onFirstPage=footer, onLaterPages=footer)
    return output.getvalue()


@router.get("/{kind}/export")
def export_report(request: Request, kind: str, format: str = Query("csv", pattern="^(csv|xlsx|pdf)$"), locale: str = Query("id", pattern="^(id|en)$"), disposition: str = Query("attachment", pattern="^(attachment|inline)$"), date_from: date | None = None, date_to: date | None = None, search: str = "", product_id: int | None = None, warehouse_id: int | None = None, status: str = "", source: str = "", sort: str = "", db: Session = Depends(get_db), actor: User = Depends(require_permission("reports.read"))):
    definition, records, _ = _rows(db, kind, date_from, date_to, search, product_id, warehouse_id, status, source, 50000, sort=sort)
    columns = definition["columns"]
    filename = f"simpas-{kind}-{date.today().isoformat()}.{format}"
    if format == "pdf":
        payload = _pdf(kind, columns, records, locale, date_from, date_to)
        media_type = "application/pdf"
    elif format == "xlsx":
        payload = _xlsx(columns, records)
        media_type = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    else:
        stream = io.StringIO()
        writer = csv.DictWriter(stream, fieldnames=columns)
        writer.writeheader()
        writer.writerows(records)
        payload = ("\ufeff" + stream.getvalue()).encode("utf-8")
        media_type = "text/csv; charset=utf-8"
    action = "PRINT" if format == "pdf" and disposition == "inline" else "EXPORT"
    write_activity(db, actor, action, "reports", f"{action.title()} laporan {kind} ({format.upper()}) sebanyak {len(records)} baris", request)
    db.commit()
    return StreamingResponse(
        io.BytesIO(payload),
        media_type=media_type,
        headers={
            "Content-Disposition": f'{disposition}; filename="{filename}"',
            "X-Content-Type-Options": "nosniff",
        },
    )
