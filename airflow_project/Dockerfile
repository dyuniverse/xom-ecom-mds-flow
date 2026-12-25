# ==============================================================================
# Mục đích file:
#   Đóng gói môi trường Airflow chạy qua Astro CLI (local / Linux) và tạo thêm
#   một môi trường Python riêng cho dbt (DuckDB) ngay bên trong Docker image.
#
# Tại sao cần làm như vậy:
#   - Airflow core và astronomer-cosmos chạy ở môi trường chính của image;
#     dbt-core + dbt-duckdb được tách sang venv riêng để tránh xung đột thư viện
#     (dependency collision) và giữ ranh giới rõ giữa orchestration vs transform.
#   - Khai báo đường dẫn cứng (/usr/local/airflow/dbt_duckdb_venv) giúp tường minh,
#     tránh phụ thuộc ngầm vào WORKDIR và khớp trực tiếp với dbt_executable_path
#     trong ExecutionConfig của DAG Cosmos.
#   - Venv này được tạo lúc `docker build` (khi astro dev start lần đầu hoặc
#     rebuild), tồn tại vĩnh viễn trong image chứ không tạo lại mỗi lần start/stop.
# ==============================================================================

# 1. Base image: lấy runtime Airflow 11.3.0 chuẩn của Astronomer (nền Linux).
FROM quay.io/astronomer/astro-runtime:11.3.0

# 2. Tạo venv riêng cho dbt tại đường dẫn tường minh, sau đó cài thẳng dbt-core
#    (ghim 1.11.14 để đồng bộ với local) và adapter dbt-duckdb bằng pip của venv.
#    --no-cache-dir giúp giảm dung lượng layer image; gọi thẳng binary của venv
#    nên không cần source/deactivate dễ lệch shell.
RUN python -m venv /usr/local/airflow/dbt_duckdb_venv && \
    /usr/local/airflow/dbt_duckdb_venv/bin/pip install --no-cache-dir \
        "dbt-core==1.11.14" \
        "dbt-duckdb"