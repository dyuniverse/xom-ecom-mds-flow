from datetime import datetime
from pathlib import Path

from cosmos import DbtDag, ExecutionConfig, ProfileConfig, ProjectConfig
from cosmos.constants import ExecutionMode

dbt_duckdb_dag = DbtDag(
    dag_id="xom_ecom_dbt_duckdb",
    project_config=ProjectConfig(
        dbt_project_path=Path("/usr/local/airflow/dags/dbt/dbt_project"),
    ),
    profile_config=ProfileConfig(
        profile_name="dbt_duckdb_mds_project",
        target_name="dev",
        profiles_yml_filepath=Path("/usr/local/airflow/dags/dbt/profiles.yml"),
    ),
    execution_config=ExecutionConfig(
        execution_mode=ExecutionMode.LOCAL,
        dbt_executable_path="/usr/local/airflow/dbt_duckdb_venv/bin/dbt",
    ),
    schedule="@daily",
    start_date=datetime(2026, 12, 1),
    catchup=False,
    tags=["dbt", "duckdb", "cosmos"],
    max_active_runs=1,
    default_args={"pool": "duckdb_serial_pool"}
)