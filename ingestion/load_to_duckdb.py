import os
from pathlib import Path
from urllib.parse import quote_plus
import duckdb
import dlt
from dlt.sources.sql_database import sql_database
from dotenv import load_dotenv

load_dotenv(override=True)

PROJECT_ROOT = Path(__file__).resolve().parent.parent  # đổi thành .parent nếu file nằm ngay root
DWH_DIR = PROJECT_ROOT / "dwh_dir"
DUCKDB_PATH = DWH_DIR / "xom_ecom.duckdb"


def run_ingestion() -> None:
    db_user = os.getenv("XSUSERNAME")
    password = os.getenv("XSPASSWORD")
    host = os.getenv("XSHOST")
    port = os.getenv("XSPORT", "1433")
    database = os.getenv("XSDATABASE")

    if not all([db_user, password, host, database]):
        raise ValueError("Thiếu thông tin kết nối SQL Server trong file .env")

    DWH_DIR.mkdir(parents=True, exist_ok=True)

    conn_str = (
        f"mssql+pymssql://{quote_plus(db_user)}:{quote_plus(password)}"
        f"@{host}:{port}/{database}"
    )

    source = sql_database(
        credentials=conn_str,
        schema="e_commerce",
        table_names=["customer", "ecom_sales", "product", "region"],
    )

    # Mở connection tới đúng file DB trong dwh_dir để tránh dlt tạo file lạc ở cwd
    con = duckdb.connect(str(DUCKDB_PATH))
    try:
        pipeline = dlt.pipeline(
            pipeline_name="xom_ecom_sqlserver_to_duckdb",
            destination=dlt.destinations.duckdb(credentials=con),
            dataset_name="raw_ecommerce",
        )

        load_info = pipeline.run(source, write_disposition="replace")
        print("LOAD COMPLETED!")
        print(load_info)
    finally:
        con.close()


if __name__ == "__main__":
    run_ingestion()