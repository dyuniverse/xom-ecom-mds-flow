import os
from pathlib import Path
import duckdb
import requests

# Đọc cấu hình kết nối & đường dẫn từ env
# Biến lưu URL gốc của project Supabase (vd: https://xxx.supabase.co), .rstrip("/") để tránh trùng dấu '/' khi ghép link tải file
SUPABASE_URL = os.environ["SUPABASE_URL"].rstrip("/")

# Biến lưu API key/token để xác thực quyền đọc private bucket trên Supabase Storage
SUPABASE_KEY = os.environ["SUPABASE_KEY"]

# Biến lưu tên bucket chứa file parquet mẫu"
BUCKET = os.environ["SUPABASE_BUCKET"]

# Biến lưu đường dẫn file DuckDB tạm sẽ được tạo/ghi trên runner CI, lưu path này phải khớp với ci_profiles.yml
DB_PATH = os.environ["DBT_DUCKDB_PATH"]

# Thư mục tạm chứa Parquet tải về trên ephemeral runner (tự hủy sau khi job kết thúc)
DATA_DIR = Path("/tmp/ci_data")
DATA_DIR.mkdir(parents=True, exist_ok=True)

# Tên bảng phải khớp 1:1 với tên file <table_name>.parquet trên bucket và khai báo trong _source.yml
TABLES = [
    "customer",
    "ecom_sales",
    "product",
    "region",
]

# Auth cho private bucket của Supabase Storage
headers = {
    "Authorization": f"Bearer {SUPABASE_KEY}",
    "apikey": SUPABASE_KEY,
}

# Bước 1: Tải toàn bộ Parquet fixture từ Supabase Storage về /tmp/ci_data
for table in TABLES:  # Lặp qua từng tên bảng (customer, ecom_sales, product, region) để tải lần lượt
    object_path = f"{table}.parquet"  # Tên/đường dẫn file trên bucket (vd: "customer.parquet")
    # Ghép endpoint Storage API của Supabase cho private bucket (route /authenticated/ yêu cầu token hợp lệ)
    url = f"{SUPABASE_URL}/storage/v1/object/authenticated/{BUCKET}/{object_path}"
    # Gửi HTTP GET kèm headers xác thực; timeout=60s tránh job CI bị treo vô hạn nếu mạng chập chờn
    resp = requests.get(url, headers=headers, timeout=60)
    resp.raise_for_status()  # Trả lỗi & dừng CI ngay nếu HTTP là 4xx/5xx (sai key, sai bucket, thiếu quyền, mất mạng)

    local_parquet = DATA_DIR / f"{table}.parquet"  # Đường dẫn đích lưu file tạm trên runner (vd: /tmp/ci_data/customer.parquet)
    local_parquet.write_bytes(resp.content)  # Ghi thẳng binary bytes (vì Parquet là file nhị phân, không dùng write_text)

# Bước 2: Khởi tạo DuckDB tạm và tạo schema nguồn giống môi trường local
Path(DB_PATH).parent.mkdir(parents=True, exist_ok=True)  # Tạo sẵn thư mục cha của file DB (vd: /tmp) nếu chưa tồn tại, tránh lỗi IO khi mở file
con = duckdb.connect(DB_PATH)  # Mở (hoặc tạo mới nếu chưa có) file DuckDB tạm ở DB_PATH; biến con giữ kết nối để chạy SQL
con.execute("CREATE SCHEMA IF NOT EXISTS raw_ecommerce;")  # Tạo schema raw_ecommerce nếu chưa có, để khớp với _source.yml của dbt

# Bước 3: Nạp từng file Parquet thành bảng trong raw_ecommerce để dbt source() đọc được
for table in TABLES:
    local_parquet = (DATA_DIR / f"{table}.parquet").as_posix()  # Chuẩn hóa slash cho SQL DuckDB
    con.execute(f"""
        CREATE OR REPLACE TABLE raw_ecommerce.{table} AS
        SELECT * FROM read_parquet('{local_parquet}');
    """)
    print(f"Loaded raw_ecommerce.{table}")

# Đóng kết nối sớm để giải phóng lock file (DuckDB single-writer) trước khi dbt chạy
con.close()