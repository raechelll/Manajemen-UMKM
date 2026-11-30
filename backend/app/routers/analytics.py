import json
from datetime import timedelta
from math import ceil

import numpy as np
import pandas as pd
from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import ensure_permission, get_current_user, require_permission
from app.routers.helpers import write_activity
from app.services.analytics_engine import evaluate_and_forecast
from app.schemas.analytics import (
    PredictionModelIn,
    PredictionRunIn,
    RestockPurchaseIn,
    RestockStatusIn,
)


router = APIRouter(prefix="/analytics", tags=["Predictive analytics"])


def page_result(rows, total: int, page: int, page_size: int) -> dict:
    return {
        "items": rows,
        "page": page,
        "page_size": page_size,
        "total": total,
        "total_pages": ceil(total / page_size) if total else 0,
    }


@router.get("/models/counts")
def model_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    return db.execute(text("""SELECT count(*) FILTER (WHERE deleted_at IS NULL) active_count,
        count(*) FILTER (WHERE deleted_at IS NOT NULL) deleted_count FROM model_prediksi""")).mappings().one()


@router.get("/models")
def models(page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "", deleted: bool = False,
           db: Session = Depends(get_db), actor: User = Depends(get_current_user)):
    ensure_permission(actor, "analytics.models.deleted.read" if deleted else "analytics.read")
    where = "m.deleted_at IS NOT NULL" if deleted else "m.deleted_at IS NULL"
    params = {"limit": page_size, "offset": (page - 1) * page_size, "search": f"%{search}%"}
    if search:
        where += " AND (m.nama_model ILIKE :search OR m.algoritma ILIKE :search OR m.versi ILIKE :search)"
    total = db.execute(text(f"SELECT count(*) FROM model_prediksi m WHERE {where}"), params).scalar_one()
    rows = db.execute(text(f"""SELECT m.id_model,m.nama_model,m.algoritma,m.versi,m.parameter_model,
        m.is_aktif,m.tanggal_dibuat,m.deleted_at,COALESCE(u.nama,'Sistem') deleted_by
        FROM model_prediksi m LEFT JOIN pengguna u ON u.id_pengguna=m.deleted_by WHERE {where}
        ORDER BY COALESCE(m.deleted_at,m.tanggal_dibuat) DESC LIMIT :limit OFFSET :offset"""), params).mappings().all()
    return page_result(rows, total, page, page_size)


@router.post("/models", status_code=201)
def create_model(payload: PredictionModelIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.update"))):
    item_id = db.execute(text("""INSERT INTO model_prediksi
        (nama_model,algoritma,versi,parameter_model,is_aktif,tanggal_dibuat)
        VALUES (:name,:algorithm,:version,CAST(:params AS jsonb),:active,now()) RETURNING id_model"""),
        {"name": payload.nama_model, "algorithm": payload.algoritma, "version": payload.versi,
         "params": json.dumps(payload.parameter_model), "active": payload.is_aktif}).scalar_one()
    write_activity(db, actor, "CREATE", "model_prediksi", f"Menambah model {payload.nama_model}", request)
    db.commit()
    return {"id_model": item_id}


@router.put("/models/{item_id}")
def update_model(item_id: int, payload: PredictionModelIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.update"))):
    name = db.execute(text("SELECT nama_model FROM model_prediksi WHERE id_model=:id AND deleted_at IS NULL FOR UPDATE"), {"id": item_id}).scalar_one_or_none()
    if not name:
        raise HTTPException(404, "Model tidak ditemukan")
    db.execute(text("""UPDATE model_prediksi SET nama_model=:name,algoritma=:algorithm,versi=:version,
        parameter_model=CAST(:params AS jsonb),is_aktif=:active WHERE id_model=:id"""),
        {"name": payload.nama_model, "algorithm": payload.algoritma, "version": payload.versi,
         "params": json.dumps(payload.parameter_model), "active": payload.is_aktif, "id": item_id})
    write_activity(db, actor, "UPDATE", "model_prediksi", f"Memperbarui model {name}", request)
    db.commit()
    return {"message": "Model berhasil diperbarui"}


@router.delete("/models/{item_id}")
def delete_model(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.update"))):
    name = db.execute(text("SELECT nama_model FROM model_prediksi WHERE id_model=:id AND deleted_at IS NULL FOR UPDATE"), {"id": item_id}).scalar_one_or_none()
    if not name:
        raise HTTPException(404, "Model aktif tidak ditemukan")
    db.execute(text("UPDATE model_prediksi SET deleted_at=now(),deleted_by=:user,is_aktif=false WHERE id_model=:id"), {"user": actor.id_pengguna, "id": item_id})
    write_activity(db, actor, "DELETE", "model_prediksi", f"Menghapus model {name}", request)
    db.commit()
    return {"message": "Model dipindahkan ke tab Dihapus"}


@router.post("/models/{item_id}/restore")
def restore_model(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.models.deleted.restore"))):
    name = db.execute(text("SELECT nama_model FROM model_prediksi WHERE id_model=:id AND deleted_at IS NOT NULL FOR UPDATE"), {"id": item_id}).scalar_one_or_none()
    if not name:
        raise HTTPException(404, "Model terhapus tidak ditemukan")
    db.execute(text("UPDATE model_prediksi SET deleted_at=NULL,deleted_by=NULL WHERE id_model=:id"), {"id": item_id})
    write_activity(db, actor, "RESTORE", "model_prediksi", f"Memulihkan model {name}", request)
    db.commit()
    return {"message": "Model berhasil dipulihkan"}


@router.delete("/models/{item_id}/permanent")
def permanent_model(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.models.deleted.delete"))):
    name = db.execute(text("SELECT nama_model FROM model_prediksi WHERE id_model=:id AND deleted_at IS NOT NULL"), {"id": item_id}).scalar_one_or_none()
    if not name:
        raise HTTPException(404, "Model terhapus tidak ditemukan")
    try:
        db.execute(text("DELETE FROM model_prediksi WHERE id_model=:id"), {"id": item_id})
        write_activity(db, actor, "DELETE_PERMANENT", "model_prediksi", f"Menghapus permanen model {name}", request)
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "Model sudah memiliki riwayat prediksi dan tidak dapat dihapus permanen") from None
    return {"message": "Model berhasil dihapus permanen"}


@router.get("/options")
def options(db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    models_data = db.execute(text("SELECT id_model,nama_model,algoritma,versi FROM model_prediksi WHERE deleted_at IS NULL AND is_aktif ORDER BY nama_model")).mappings().all()
    products = db.execute(text("""SELECT p.id_produk,p.kode_produk,p.nama_produk,COALESCE(s.simbol,s.nama_satuan) satuan
        FROM produk p JOIN satuan s ON s.id_satuan=p.id_satuan WHERE p.deleted_at IS NULL AND p.is_aktif ORDER BY p.nama_produk""")).mappings().all()
    warehouses = db.execute(text("SELECT id_gudang,nama_gudang FROM gudang WHERE deleted_at IS NULL ORDER BY nama_gudang")).mappings().all()
    return {"models": models_data, "products": products, "warehouses": warehouses}


@router.post(
    "/run",
    status_code=201,
    summary="Run demand forecasting",
    description="Builds a zero-filled daily series, evaluates with chronological validation, persists metrics, and creates forecast/restock rows.",
    responses={403: {"description": "Permission denied"}, 409: {"description": "PREDICTION_DATA_INSUFFICIENT"}, 422: {"description": "Invalid model, product, range, or horizon"}},
)
def run_prediction(payload: PredictionRunIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.update"))):
    model = db.execute(text("SELECT id_model,nama_model,algoritma,parameter_model FROM model_prediksi WHERE id_model=:id AND deleted_at IS NULL AND is_aktif"), {"id": payload.id_model}).mappings().first()
    if not model:
        raise HTTPException(400, "Model aktif tidak ditemukan")
    product_where = "AND p.id_produk=:product" if payload.id_produk else ""
    params = {"start": payload.data_mulai, "end": payload.data_sampai, "product": payload.id_produk}
    products = db.execute(text(f"""SELECT p.id_produk,p.nama_produk,p.stok_minimum
        FROM produk p WHERE p.deleted_at IS NULL AND p.is_aktif {product_where} ORDER BY p.nama_produk"""), params).mappings().all()
    date_index = pd.date_range(payload.data_mulai, payload.data_sampai, freq="D")
    successful = []
    prepared = []
    rejected: list[str] = []
    for product in products:
        sales = db.execute(text("""SELECT pe.tanggal_penjualan::date AS tanggal_data,SUM(d.jumlah) AS demand
            FROM penjualan pe JOIN detail_penjualan d ON d.id_penjualan=pe.id_penjualan
            WHERE pe.status='SELESAI' AND d.id_produk=:product
              AND pe.tanggal_penjualan::date BETWEEN :start AND :end
            GROUP BY pe.tanggal_penjualan::date ORDER BY pe.tanggal_penjualan::date"""),
            {**params, "product": product["id_produk"]}).mappings().all()
        if len(sales) < 3:
            rejected.append(f"{product['nama_produk']}: kurang dari 3 hari penjualan aktif")
            continue
        mapped = {pd.Timestamp(row["tanggal_data"]): float(row["demand"]) for row in sales}
        values = np.asarray([mapped.get(day, 0.0) for day in date_index], dtype=float)
        try:
            evaluation = evaluate_and_forecast(
                values,
                [day.date() for day in date_index],
                payload.horizon_hari,
                model["algoritma"],
                model["parameter_model"] or {},
            )
        except (ValueError, ArithmeticError) as exc:
            rejected.append(f"{product['nama_produk']}: {exc}")
            continue
        except Exception as exc:
            rejected.append(f"{product['nama_produk']}: model gagal dievaluasi ({type(exc).__name__})")
            continue
        metrics = evaluation.metadata
        wape = metrics.get("wape")
        metrics["explanation_id"] = (
            f"{model['nama_model']} dievaluasi pada data testing kronologis dengan "
            f"{metrics['evaluation_method'].replace('_', ' ').lower()}"
            + (f" dan menghasilkan WAPE {wape:.2f}%." if wape is not None else ".")
        )
        metrics["explanation_en"] = (
            f"{model['nama_model']} was evaluated on chronological testing data using "
            f"{metrics['evaluation_method'].replace('_', ' ').lower()}"
            + (f" and produced {wape:.2f}% WAPE." if wape is not None else ".")
        )
        prepared.append((product, evaluation.forecast, metrics))
        successful.append(product["nama_produk"])
    if not prepared:
        detail = "Data historis belum mencukupi untuk prediksi. Diperlukan minimal 3 hari penjualan dalam rentang sedikitnya 14 hari."
        if rejected:
            detail += " " + "; ".join(rejected[:5])
        raise HTTPException(409, detail={
            "code": "PREDICTION_DATA_INSUFFICIENT",
            "message": detail,
        })
    metadata_rows = [item[2] for item in prepared]
    single_metadata = metadata_rows[0] if len(metadata_rows) == 1 else None
    run_wape_values = [item["wape"] for item in metadata_rows if item.get("wape") is not None]
    process_id = db.execute(text("""INSERT INTO proses_prediksi
        (id_model,id_pengguna,id_produk,tanggal_proses,data_mulai,data_sampai,horizon_hari,status,
         jumlah_data,jumlah_training,jumlah_testing,training_start,training_end,testing_start,testing_end,
         evaluation_method,wape,data_quality,historical_points,active_sales_days,coverage_days,
         possible_outlier_count,model_snapshot,preprocessing_rule)
        VALUES (:model,:user,:product,now(),:start,:end,:horizon,'SELESAI',
         :data_count,:training_count,:testing_count,:training_start,:training_end,:testing_start,:testing_end,
         :method,:wape,:quality,:points,:active_days,:coverage,:outliers,
         CAST(:model_snapshot AS jsonb),CAST(:preprocessing AS jsonb)) RETURNING id_proses_prediksi"""),
        {"model": payload.id_model, "user": actor.id_pengguna, "product": payload.id_produk,
         "start": payload.data_mulai, "end": payload.data_sampai, "horizon": payload.horizon_hari,
         "data_count": sum(item["jumlah_data"] for item in metadata_rows),
         "training_count": sum(item["jumlah_training"] for item in metadata_rows),
         "testing_count": sum(item["jumlah_testing"] for item in metadata_rows),
         "training_start": single_metadata["training_start"] if single_metadata else payload.data_mulai,
         "training_end": single_metadata["training_end"] if single_metadata else None,
         "testing_start": single_metadata["testing_start"] if single_metadata else None,
         "testing_end": single_metadata["testing_end"] if single_metadata else payload.data_sampai,
         "method": single_metadata["evaluation_method"] if single_metadata else "MULTI_PRODUCT",
         "wape": single_metadata["wape"] if single_metadata else (round(sum(run_wape_values) / len(run_wape_values), 4) if run_wape_values else None),
         "quality": single_metadata["data_quality"] if single_metadata else "MIXED",
         "points": sum(item["historical_points"] for item in metadata_rows),
         "active_days": sum(item["active_sales_days"] for item in metadata_rows),
         "coverage": single_metadata["coverage_days"] if single_metadata else len(date_index),
         "outliers": sum(item["possible_outlier_count"] for item in metadata_rows),
         "model_snapshot": json.dumps({"id_model": model["id_model"], "nama_model": model["nama_model"], "algoritma": model["algoritma"], "parameter_model": model["parameter_model"] or {}}),
         "preprocessing": json.dumps(single_metadata["preprocessing"] if single_metadata else {"frequency": "DAILY", "missing_days": "ZERO_FILL", "outliers": "IQR_FLAG_ONLY", "negative_forecast": "CLIP_TO_ZERO"})}).scalar_one()
    metric_map = {}
    for product, prediction, metrics in prepared:
        metric_map[str(product["id_produk"])] = metrics
        result_ids = []
        for offset, value in enumerate(prediction, start=1):
            result_ids.append(db.execute(text("""INSERT INTO hasil_prediksi
                (id_proses_prediksi,id_produk,tanggal_prediksi,jumlah_prediksi,batas_bawah,batas_atas)
                VALUES (:process,:product,:day,:value,:lower,:upper) RETURNING id_hasil_prediksi"""),
                {"process": process_id, "product": product["id_produk"], "day": payload.data_sampai + timedelta(days=offset),
                 "value": round(float(value), 3), "lower": round(max(float(value) * .85, 0), 3), "upper": round(float(value) * 1.15, 3)}).scalar_one())
        forecast_total = float(np.sum(prediction))
        stock = float(db.execute(text("""SELECT COALESCE(SUM(CASE WHEN jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN jumlah ELSE -jumlah END),0)
            FROM pergerakan_stok WHERE id_produk=:product"""), {"product": product["id_produk"]}).scalar_one())
        recommended = forecast_total + float(product["stok_minimum"] or 0) - stock
        supplier_product = db.execute(text("""SELECT id_supplier_produk FROM supplier_produk WHERE id_produk=:product
            ORDER BY is_supplier_utama DESC,lead_time_hari NULLS LAST,harga_beli NULLS LAST LIMIT 1"""), {"product": product["id_produk"]}).scalar_one_or_none()
        if recommended > 0 and supplier_product:
            db.execute(text("""INSERT INTO rekomendasi_restok
                (id_hasil_prediksi,id_supplier_produk,jumlah_disarankan,status,alasan,tanggal_rekomendasi)
                VALUES (:result,:supplier,:quantity,'BARU',:reason,now())"""),
                {"result": result_ids[-1], "supplier": supplier_product, "quantity": round(recommended, 3),
                 "reason": f"Forecast {payload.horizon_hari} hari {forecast_total:.3f} + stok minimum {float(product['stok_minimum'] or 0):.3f} - stok tersedia {stock:.3f}"})
    db.execute(text("UPDATE proses_prediksi SET metrik_evaluasi=CAST(:metrics AS jsonb) WHERE id_proses_prediksi=:id"), {"metrics": json.dumps(metric_map), "id": process_id})
    write_activity(db, actor, "RUN_PREDICTION", "proses_prediksi", f"Menjalankan {model['nama_model']} untuk {', '.join(successful)}", request)
    db.commit()
    return {"id_proses_prediksi": process_id, "products": successful}


@router.get("/runs")
def runs(page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    total = db.execute(text("SELECT count(*) FROM proses_prediksi")).scalar_one()
    rows = db.execute(text("""SELECT pr.id_proses_prediksi,pr.tanggal_proses,pr.data_mulai,pr.data_sampai,
        pr.horizon_hari,pr.status,pr.metrik_evaluasi,m.nama_model,m.algoritma,m.versi,
        COALESCE(p.nama_produk,'Semua produk') nama_produk,u.nama dijalankan_oleh,
        count(DISTINCT h.id_produk) jumlah_produk,count(h.id_hasil_prediksi) jumlah_titik
        FROM proses_prediksi pr JOIN model_prediksi m ON m.id_model=pr.id_model
        JOIN pengguna u ON u.id_pengguna=pr.id_pengguna LEFT JOIN produk p ON p.id_produk=pr.id_produk
        LEFT JOIN hasil_prediksi h ON h.id_proses_prediksi=pr.id_proses_prediksi
        GROUP BY pr.id_proses_prediksi,m.id_model,u.id_pengguna,p.id_produk
        ORDER BY pr.tanggal_proses DESC LIMIT :limit OFFSET :offset"""),
        {"limit": page_size, "offset": (page - 1) * page_size}).mappings().all()
    return page_result(rows, total, page, page_size)


@router.get("/results")
def results(product_id: int | None = None, model_id: int | None = None, db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    conditions = ["1=1"]
    params = {}
    if product_id:
        conditions.append("h.id_produk=:product"); params["product"] = product_id
    if model_id:
        conditions.append("pr.id_model=:model"); params["model"] = model_id
    rows = db.execute(text(f"""SELECT pr.id_proses_prediksi,h.id_produk,p.kode_produk,p.nama_produk,
        COALESCE(s.simbol,s.nama_satuan) satuan,m.nama_model,m.algoritma,pr.tanggal_proses,
        pr.horizon_hari,SUM(h.jumlah_prediksi) forecast_total,MIN(h.tanggal_prediksi) periode_mulai,
        MAX(h.tanggal_prediksi) periode_sampai,pr.data_mulai,pr.data_sampai,
        pr.evaluation_method,pr.data_quality,pr.jumlah_training,pr.jumlah_testing,
        pr.metrik_evaluasi->(h.id_produk::text) metrics
        FROM hasil_prediksi h JOIN proses_prediksi pr ON pr.id_proses_prediksi=h.id_proses_prediksi
        JOIN model_prediksi m ON m.id_model=pr.id_model JOIN produk p ON p.id_produk=h.id_produk
        JOIN satuan s ON s.id_satuan=p.id_satuan WHERE {' AND '.join(conditions)}
        GROUP BY pr.id_proses_prediksi,h.id_produk,p.id_produk,s.id_satuan,m.id_model
        ORDER BY pr.tanggal_proses DESC,p.nama_produk"""), params).mappings().all()
    result = [dict(row) for row in rows]
    groups: dict[tuple, list[dict]] = {}
    for row in result:
        row["is_best_model"] = False
        groups.setdefault((row["id_produk"], row["data_mulai"], row["data_sampai"], row["horizon_hari"]), []).append(row)
    for candidates in groups.values():
        if len({item["algoritma"] for item in candidates}) < 2:
            continue
        comparable = [item for item in candidates if item.get("metrics")]
        if not comparable:
            continue
        metric_name = "wape" if any(item["metrics"].get("wape") is not None for item in comparable) else "rmse"
        comparable = [item for item in comparable if item["metrics"].get(metric_name) is not None]
        if not comparable:
            continue
        best = min(comparable, key=lambda item: float(item["metrics"][metric_name]))
        best["is_best_model"] = True
        value = float(best["metrics"][metric_name])
        best["metrics"]["selection_metric"] = metric_name.upper()
        best["metrics"]["explanation_id"] = (
            f"{best['nama_model']} dipilih sebagai model terbaik karena memiliki "
            f"{metric_name.upper()} terendah ({value:.2f}) pada periode testing yang sama."
        )
        best["metrics"]["explanation_en"] = (
            f"{best['nama_model']} is the best model because it has the lowest "
            f"{metric_name.upper()} ({value:.2f}) over the same testing period."
        )
    return result


@router.get(
    "/comparison",
    summary="Compare forecasting models",
    description="Compares runs for the same product and period; lowest WAPE is preferred with RMSE fallback.",
    responses={403: {"description": "Permission denied"}},
)
def model_comparison(
    product_id: int,
    data_mulai: str,
    data_sampai: str,
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("analytics.read")),
):
    rows = db.execute(text("""
        SELECT pr.id_proses_prediksi,m.nama_model,m.algoritma,pr.tanggal_proses,
               pr.jumlah_training,pr.jumlah_testing,pr.evaluation_method,pr.data_quality,
               pr.metrik_evaluasi->(:product_key) metrics
        FROM proses_prediksi pr JOIN model_prediksi m ON m.id_model=pr.id_model
        JOIN hasil_prediksi h ON h.id_proses_prediksi=pr.id_proses_prediksi
        WHERE h.id_produk=:product AND pr.data_mulai=CAST(:start AS date)
          AND pr.data_sampai=CAST(:end AS date) AND pr.status='SELESAI'
        GROUP BY pr.id_proses_prediksi,m.id_model
        ORDER BY pr.tanggal_proses DESC
    """), {"product": product_id, "product_key": str(product_id), "start": data_mulai, "end": data_sampai}).mappings().all()
    items = [dict(row) for row in rows]
    comparable = [item for item in items if item.get("metrics")]
    metric = "wape" if any(item["metrics"].get("wape") is not None for item in comparable) else "rmse"
    eligible = [item for item in comparable if item["metrics"].get(metric) is not None]
    best = min(eligible, key=lambda item: float(item["metrics"][metric])) if eligible else None
    return {
        "items": items,
        "selection_metric": metric.upper() if best else None,
        "best_process_id": best["id_proses_prediksi"] if best else None,
    }


@router.get("/dashboard")
def analytics_dashboard(db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    cards = db.execute(text("""WITH latest AS (SELECT DISTINCT ON (h.id_produk) h.id_produk,pr.id_proses_prediksi
        FROM hasil_prediksi h JOIN proses_prediksi pr ON pr.id_proses_prediksi=h.id_proses_prediksi
        ORDER BY h.id_produk,pr.tanggal_proses DESC)
        SELECT p.id_produk,p.kode_produk,p.nama_produk,COALESCE(s.simbol,s.nama_satuan) satuan,p.stok_minimum,
        COALESCE((SELECT SUM(CASE WHEN ps.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN ps.jumlah ELSE -ps.jumlah END) FROM pergerakan_stok ps WHERE ps.id_produk=p.id_produk),0) stok_saat_ini,
        SUM(h.jumlah_prediksi) forecast_total,MAX(pr.horizon_hari) horizon_hari,
        GREATEST(SUM(h.jumlah_prediksi)+p.stok_minimum-COALESCE((SELECT SUM(CASE WHEN ps.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN ps.jumlah ELSE -ps.jumlah END) FROM pergerakan_stok ps WHERE ps.id_produk=p.id_produk),0),0) kekurangan
        FROM latest l JOIN hasil_prediksi h ON h.id_produk=l.id_produk AND h.id_proses_prediksi=l.id_proses_prediksi
        JOIN proses_prediksi pr ON pr.id_proses_prediksi=l.id_proses_prediksi JOIN produk p ON p.id_produk=l.id_produk
        JOIN satuan s ON s.id_satuan=p.id_satuan GROUP BY p.id_produk,s.id_satuan ORDER BY kekurangan DESC""")).mappings().all()
    return {"items": cards, "total_products": len(cards), "need_restock": sum(1 for item in cards if item["kekurangan"] > 0)}


@router.get("/chart/{process_id}/{product_id}")
def prediction_chart(process_id: int, product_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    process = db.execute(text("SELECT data_mulai,data_sampai FROM proses_prediksi WHERE id_proses_prediksi=:id"), {"id": process_id}).mappings().first()
    if not process:
        raise HTTPException(404, "Proses prediksi tidak ditemukan")
    actual = db.execute(text("""SELECT pe.tanggal_penjualan::date tanggal,SUM(d.jumlah) nilai FROM penjualan pe
        JOIN detail_penjualan d ON d.id_penjualan=pe.id_penjualan WHERE pe.status='SELESAI' AND d.id_produk=:product
        AND pe.tanggal_penjualan::date BETWEEN :start AND :end GROUP BY tanggal ORDER BY tanggal"""),
        {"product": product_id, "start": process["data_mulai"], "end": process["data_sampai"]}).mappings().all()
    forecast = db.execute(text("SELECT tanggal_prediksi tanggal,jumlah_prediksi nilai,batas_bawah,batas_atas FROM hasil_prediksi WHERE id_proses_prediksi=:process AND id_produk=:product ORDER BY tanggal_prediksi"), {"process": process_id, "product": product_id}).mappings().all()
    return {"actual": actual, "forecast": forecast}


@router.get("/restock")
def restock(status: str | None = None, db: Session = Depends(get_db), _: User = Depends(require_permission("analytics.read"))):
    condition = "AND r.status=:status" if status else ""
    return db.execute(text(f"""SELECT r.id_rekomendasi,r.jumlah_disarankan,r.status,r.alasan,r.tanggal_rekomendasi,
        p.id_produk,p.kode_produk,p.nama_produk,COALESCE(sa.simbol,sa.nama_satuan) satuan,p.stok_minimum,
        h.id_proses_prediksi,SUM(h2.jumlah_prediksi) forecast_total,
        COALESCE((SELECT SUM(CASE WHEN ps.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN ps.jumlah ELSE -ps.jumlah END) FROM pergerakan_stok ps WHERE ps.id_produk=p.id_produk),0) stok_saat_ini,
        sp.id_supplier_produk,sp.harga_beli,sp.lead_time_hari,s.id_supplier,s.nama_supplier
        FROM rekomendasi_restok r JOIN hasil_prediksi h ON h.id_hasil_prediksi=r.id_hasil_prediksi
        JOIN hasil_prediksi h2 ON h2.id_proses_prediksi=h.id_proses_prediksi AND h2.id_produk=h.id_produk
        JOIN produk p ON p.id_produk=h.id_produk JOIN satuan sa ON sa.id_satuan=p.id_satuan
        JOIN supplier_produk sp ON sp.id_supplier_produk=r.id_supplier_produk JOIN supplier s ON s.id_supplier=sp.id_supplier
        WHERE 1=1 {condition} GROUP BY r.id_rekomendasi,p.id_produk,sa.id_satuan,h.id_proses_prediksi,sp.id_supplier_produk,s.id_supplier
        ORDER BY r.tanggal_rekomendasi DESC"""), {"status": status}).mappings().all()


@router.post("/restock/{item_id}/status")
def update_restock_status(item_id: int, payload: RestockStatusIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("analytics.update"))):
    row = db.execute(text("SELECT id_rekomendasi,status FROM rekomendasi_restok WHERE id_rekomendasi=:id FOR UPDATE"), {"id": item_id}).mappings().first()
    if not row:
        raise HTTPException(404, "Rekomendasi tidak ditemukan")
    if row["status"] == "DIPROSES":
        raise HTTPException(409, "Rekomendasi sudah menjadi pembelian")
    db.execute(text("UPDATE rekomendasi_restok SET status=:status WHERE id_rekomendasi=:id"), {"status": payload.status, "id": item_id})
    write_activity(db, actor, payload.status, "rekomendasi_restok", f"Mengubah rekomendasi {item_id} menjadi {payload.status}", request)
    db.commit()
    return {"message": "Status rekomendasi diperbarui"}


@router.post(
    "/restock/{item_id}/purchase",
    status_code=201,
    summary="Create a draft PO from a restock recommendation",
    description="Creates at most one draft purchase order from an eligible recommendation and marks it DIPROSES.",
    responses={403: {"description": "Permission denied"}, 404: {"description": "Recommendation not found"}, 409: {"description": "Recommendation already processed or supplier mapping unavailable"}},
)
def restock_to_purchase(item_id: int, payload: RestockPurchaseIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("purchases.create"))):
    recommendation = db.execute(text("""SELECT r.id_rekomendasi,r.status,r.jumlah_disarankan,sp.id_supplier,sp.id_produk,sp.harga_beli
        FROM rekomendasi_restok r JOIN supplier_produk sp ON sp.id_supplier_produk=r.id_supplier_produk
        WHERE r.id_rekomendasi=:id FOR UPDATE OF r"""), {"id": item_id}).mappings().first()
    if not recommendation:
        raise HTTPException(404, "Rekomendasi tidak ditemukan")
    if recommendation["status"] in ("DITOLAK", "DIPROSES"):
        raise HTTPException(409, "Rekomendasi ini tidak dapat dibuat menjadi pembelian")
    if not db.execute(text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"), {"id": payload.id_gudang}).first():
        raise HTTPException(400, "Gudang tidak valid")
    number = db.execute(text("SELECT 'PO-' || to_char(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta','YYYYMMDD') || '-' || lpad(nextval('purchase_number_seq')::text,4,'0')")).scalar_one()
    purchase_id = db.execute(text("""INSERT INTO pembelian
        (id_supplier,id_gudang,id_pengguna,nomor_pembelian,tanggal_pembelian,status,catatan)
        VALUES (:supplier,:warehouse,:user,:number,CURRENT_DATE,'DRAFT',:note) RETURNING id_pembelian"""),
        {"supplier": recommendation["id_supplier"], "warehouse": payload.id_gudang, "user": actor.id_pengguna,
         "number": number, "note": f"Dibuat dari rekomendasi restok #{item_id}"}).scalar_one()
    db.execute(text("""INSERT INTO detail_pembelian (id_pembelian,id_produk,jumlah,harga_satuan)
        VALUES (:purchase,:product,:quantity,:price)"""), {"purchase": purchase_id, "product": recommendation["id_produk"],
        "quantity": recommendation["jumlah_disarankan"], "price": recommendation["harga_beli"] or 0})
    db.execute(text("UPDATE rekomendasi_restok SET status='DIPROSES' WHERE id_rekomendasi=:id"), {"id": item_id})
    write_activity(db, actor, "CREATE_PURCHASE", "rekomendasi_restok", f"Membuat {number} dari rekomendasi {item_id}", request)
    db.commit()
    return {"id_pembelian": purchase_id, "nomor_pembelian": number}
