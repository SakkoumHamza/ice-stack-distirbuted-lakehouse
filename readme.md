# IceStack: Distributed Lakehouse on Iceberg + Trino + dbt

A fully containerized **Medallion Architecture** lakehouse for e-commerce analytics. Single-command deployment with Apache Iceberg, Trino, dbt, Airflow, and MinIO.

## 🛠️ Tech Stack

<img src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white"> <img src="https://img.shields.io/badge/Airflow-017CEE?style=for-the-badge&logo=apacheairflow&logoColor=white"> <img src="https://img.shields.io/badge/dbt-FF694B?style=for-the-badge&logo=dbt&logoColor=white"> <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white"> <img src="https://img.shields.io/badge/PostgreSQL-336791?style=for-the-badge&logo=postgresql&logoColor=white"> <img src="https://img.shields.io/badge/Git-F05032?style=for-the-badge&logo=git&logoColor=white"> <img src="https://img.shields.io/badge/MinIO-C72C48?style=for-the-badge&logo=minio&logoColor=white"> <img src="https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white"> <img src="https://img.shields.io/badge/Iceberg-DD4C51?style=for-the-badge&logo=apache&logoColor=white"> <img src="https://img.shields.io/badge/Polars-CD792C?style=for-the-badge&logo=polars&logoColor=white">

---

## 🏗️ System Architecture

![Architecture Diagram](assets/architecture-screen.png)


---

## 🐳 Docker Containers

![Container Architecture](assets/docker-containers.png)

## 🦩 Minio

![Minio Bucket Bronze layer](assets/schema_layer.png)

## 🌸 Airflow

![Minio Bucket Bronze layer](assets/airflow.png)

## 🐰 Trino ui

![Minio Bucket Bronze layer](assets/trino_cluster_overview.png)

## ❄️ Iceberg tables querying

![Minio Bucket Bronze layer](assets/trino_queries.png)


## 💾 Data Generation


---

```bash
cd dags/data && python generator.py
```

---

## 🚀 Quick Start

```bash
# Clone & spin up
git clone <repo>
cd ice-stack-distirbuted-lakehouse
docker compose up -d

# Wait ~2-3 min for services to start
docker compose ps

# Generate test data
cd dags/data && python generator.py

# Run dbt seeds
cd ../ecommerce_dbt && dbt seed

# Trigger pipeline in Airflow
# http://localhost:8080 (admin/admin)
```

## 📁 Project Structure

```
ice-stack-distirbuted-lakehouse/
├── docker-compose.yml
├── dockerfile
├── requirements.txt
│
├── dags/
│   ├── pipeline.py
│   ├── operators/dbt.py
│   └── ecommerce_dbt/
│       ├── dbt_project.yml
│       ├── profiles.yml
│       ├── models/
│       │   ├── bronze/
│       │   ├── silver/
│       │   └── gold/
│       └── seeds/
│
├── trino/
│   ├── catalog/iceberg.properties
│   ├── coordinator/
│   └── worker/
│
├── dags/data/
│   └── generator.py
│
└── assets/
    ├── architecture.png
    └── docker-containers.png
```

---


## 🔍 Query Examples

**Connect to Trino:**
```bash
docker exec -it trino-coordinator trino
```

**Show Schemas & Tables:**
```sql
-- Show all schemas
SHOW SCHEMAS IN iceberg;

-- Show tables in bronze layer
SHOW TABLES IN iceberg.default_bronze;

-- Show tables in silver layer
SHOW TABLES IN iceberg.default_silver;

-- Show tables in gold layer
SHOW TABLES IN iceberg.default_gold;
```

**Browse Bronze Layer:**
```sql
SELECT * FROM iceberg.default_bronze.customer_events LIMIT 10;
```

**Silver Aggregations:**
```sql
SELECT customer_id, session_duration_seconds, is_converted
FROM iceberg.default_silver.silver_customer_sessions
WHERE is_converted = true;
```

**Gold Analytics:**
```sql
SELECT customer_segment, COUNT(*) as count, AVG(total_ltv) as avg_ltv
FROM iceberg.default_gold.gold_customer_summary
GROUP BY customer_segment;
```

**Time Travel (Iceberg):**
```sql
SELECT * FROM iceberg.default_gold.gold_daily_metrics
FOR SYSTEM_TIME AS OF TIMESTAMP '2026-05-19 10:00:00';
```

---

## ⚙️ Configuration

**Change Pipeline Schedule** (`dags/pipeline.py`):
```python
schedule=timedelta(hours=6)  # Every 6 hours
```

**Adjust Data Volume** (`dags/data/generator.py`):
```python
NUM_CUSTOMER_EVENTS = 2_500_000  # Increase or decrease as needed
```

---

## 🛠️ Common Tasks

**Full Reset:**
```bash
docker compose down -v
docker compose up -d
```

**View Logs:**
```bash
docker compose logs -f airflow-scheduler
docker compose logs -f trino-coordinator
```

**Clear MinIO:**
```bash
docker exec minio mc rm --recursive --force admin/lakehouse
docker exec minio mc mb admin/lakehouse
```

**Run dbt Manually:**
```bash
docker exec -it airflow-scheduler bash
cd /opt/airflow/dags/ecommerce_dbt
dbt seed
dbt run --select tag:bronze
dbt run --select tag:silver
dbt run --select tag:gold
dbt test
dbt docs generate
```


#### Author: Sakkoum Hamza
#### Date: May 2026