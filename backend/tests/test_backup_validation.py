from pathlib import Path

import pytest
from fastapi import HTTPException

from app.routers.database_admin import validate_backup_file


def test_valid_postgresql_and_mysql_headers(tmp_path: Path) -> None:
    postgres = tmp_path / "valid.postgresql.sql"
    postgres.write_text("-- PostgreSQL database dump\nSET statement_timeout = 0;\nCREATE TABLE sample(id int);", encoding="utf-8")
    mysql = tmp_path / "valid.mysql.sql"
    mysql.write_text("SET FOREIGN_KEY_CHECKS=0;\nSET NAMES utf8mb4;\n-- Data table `sample`", encoding="utf-8")

    validate_backup_file(postgres, "postgresql")
    validate_backup_file(mysql, "mysql")


@pytest.mark.parametrize(
    ("content", "backup_format"),
    [
        ("", "postgresql"),
        ("this is not a database dump" * 3, "postgresql"),
        ("-- PostgreSQL database dump\nSET statement_timeout = 0;", "mysql"),
    ],
)
def test_corrupt_empty_and_wrong_format_files_are_rejected(
    tmp_path: Path, content: str, backup_format: str
) -> None:
    path = tmp_path / "invalid.sql"
    path.write_text(content, encoding="utf-8")
    with pytest.raises(HTTPException) as error:
        validate_backup_file(path, backup_format)
    assert error.value.status_code == 422
