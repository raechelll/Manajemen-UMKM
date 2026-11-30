from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.core.config import settings
from app.core.database import engine
from app.routers import activity_logs, analytics, auth, dashboard, database_admin, demo_accounts, inventory, iot, iot_admin, master_data, purchases, reports, roles, sales, settings as settings_router, users
from app.services.mqtt_consumer import mqtt_consumer
from app.services.notifications import notification_worker


@asynccontextmanager
async def lifespan(_: FastAPI):
    mqtt_consumer.start()
    notification_worker.start()
    try:
        yield
    finally:
        notification_worker.stop()
        mqtt_consumer.stop()

app = FastAPI(
    title="Supply Chain UMKM API",
    version="0.1.0",
    description="FastAPI backend untuk sistem rantai pasok UMKM, IoT, dan predictive analytics.",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[settings.frontend_url],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(dashboard.router)
app.include_router(users.router)
app.include_router(roles.router)
app.include_router(settings_router.router)
app.include_router(demo_accounts.router)
app.include_router(activity_logs.router)
app.include_router(master_data.router)
app.include_router(purchases.router)
app.include_router(sales.router)
app.include_router(inventory.router)
app.include_router(iot.router)
app.include_router(iot_admin.router)
app.include_router(analytics.router)
app.include_router(reports.router)
app.include_router(database_admin.router)
app.mount("/uploads", StaticFiles(directory="/app/uploads"), name="uploads")


@app.get("/")
def root():
    return {
        "service": "Supply Chain UMKM API",
        "status": "running",
    }


@app.get("/health")
def health():
    database_status = "down"

    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
        database_status = "up"
    except SQLAlchemyError:
        pass

    return {
        "api": "up",
        "database": database_status,
    }
