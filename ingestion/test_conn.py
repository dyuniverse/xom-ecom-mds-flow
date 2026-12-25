import os
import sys
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()

host = os.getenv("XSHOST")
port = os.getenv("XSPORT")
database = os.getenv("XSDATABASE")
user = os.getenv("XSUSERNAME")
password = os.getenv("XSPASSWORD")


conn_str = f"mssql+pymssql://{user}:{password}@{host}:{port}/{database}"
engine = create_engine(conn_str, connect_args={"login_timeout": 10})

tables = ["customer", "ecom_sales", "product", "region"]

try:
    with engine.connect() as conn:
        db_version = conn.execute(text("SELECT @@VERSION")).scalar()
        print("CONNECT OK!")
        print("SQL Server:", str(db_version).splitlines()[0])

        print("\nRow counts in schema [e_commerce]:")
        for tbl in tables:
            cnt = conn.execute(text(f"SELECT COUNT(*) FROM [e_commerce].[{tbl}]")).scalar()
            print(f"  - e_commerce.{tbl}: {cnt:,} rows")
except Exception as e:
    print("CONNECT FAILED!")
    print("Chi tiết lỗi:", repr(e))
    sys.exit(1)