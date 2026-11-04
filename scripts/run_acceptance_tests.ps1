param(
    [string]$TestDatabase = ("iotumkm_validation_" + (Get-Date -Format "yyyyMMdd_HHmmss"))
)

$ErrorActionPreference = "Stop"
if ($TestDatabase -notmatch '^iotumkm_validation_[A-Za-z0-9_]{1,42}$') {
    throw "Nama database uji wajib diawali iotumkm_validation_, hanya berisi huruf/angka/underscore, dan maksimal 63 karakter"
}

$reportDirectory = Join-Path $PSScriptRoot "..\backend\test-results"
New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null

Write-Host "Membuat database isolasi $TestDatabase"
$createCommand = 'createdb -U "$POSTGRES_USER" "' + $TestDatabase + '"'
docker compose exec -T postgres sh -c $createCommand
if ($LASTEXITCODE -ne 0) { throw "Gagal membuat database uji" }

$cloneCommand = 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" | psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "' + $TestDatabase + '" >/tmp/simpas-validation-clone.log'
docker compose exec -T postgres sh -c $cloneCommand
if ($LASTEXITCODE -ne 0) { throw "Gagal mengisi database uji" }

$backendCommand = 'base="${DATABASE_URL%/*}"; export DATABASE_URL="${base}/' + $TestDatabase + '"; alembic upgrade head && python scripts/seed.py && APP_ENV=test python -m pytest --junitxml=/app/test-results/acceptance-junit.xml -q'
docker compose exec -T backend sh -c $backendCommand
$testExit = $LASTEXITCODE

if ($testExit -eq 0) {
    Write-Host "PASS: seluruh automated software acceptance test lulus."
} else {
    Write-Host "FAIL: lihat backend/test-results/acceptance-junit.xml"
}
Write-Host "Database $TestDatabase dipertahankan sebagai evidence dan dapat dihapus manual setelah review."
exit $testExit
