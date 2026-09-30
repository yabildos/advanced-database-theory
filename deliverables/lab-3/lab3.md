# Lab work 3 — Window functions (individual work)

## Dataset

The **Multi-Cloud Resource Dataset** contains 1,000 rows of cloud workload metrics for AWS, Azure, and GCP. The original CSV was downloaded from [Kaggle — Multi-Cloud Resource Dataset](https://www.kaggle.com/datasets/freshersstaff/multi-cloud-resource-dataset). The source file is `Cloud_Dataset.csv`; the local copy is `data/input/cloud_dataset.csv` in this project. Its contents were not changed (SHA-256: `4eb74e9c13b7b7ef7c7cb5eddd2e9a62cfde2026f80aa18a5abed3edfe270a86`).

## Task 1 — Import and verify the CSV

The table has one column for each CSV field. `COPY` imported all 1,000 data rows, and `COUNT(*)` confirmed the number of saved rows.

```sql
CREATE TABLE lab3_cloud_resources (
    event_time TIMESTAMP,
    cpu_usage NUMERIC,
    memory_usage NUMERIC,
    net_io NUMERIC,
    disk_io NUMERIC,
    cloud_provider TEXT,
    region TEXT,
    vm_type TEXT,
    vcpu INTEGER,
    ram_gb NUMERIC,
    price_per_hour NUMERIC,
    target TEXT,
    latency_ms NUMERIC,
    throughput NUMERIC,
    cost NUMERIC,
    utilization NUMERIC
);

COPY lab3_cloud_resources (
    event_time, cpu_usage, memory_usage, net_io, disk_io,
    cloud_provider, region, vm_type, vcpu, ram_gb,
    price_per_hour, target, latency_ms, throughput, cost, utilization
)
FROM '/home/admin/projects/advanced-database-theory/data/input/cloud_dataset.csv'
WITH (FORMAT csv, HEADER true);

SELECT COUNT(*) AS imported_rows FROM lab3_cloud_resources;
```

The import command returned `COPY 1000`, and the verification query returned `1000`.

![Task 1: imported row count](assets/01_import_check.png)

## Task 2 — Aggregate function with `OVER()`

`AVG(cpu_usage) OVER ()` calculates the average CPU usage across the whole table while retaining each original row. The average is `53.7011` for all displayed rows.

```sql
SELECT event_time, cloud_provider, cpu_usage,
       AVG(cpu_usage) OVER () AS overall_avg_cpu
FROM lab3_cloud_resources
ORDER BY event_time
LIMIT 10;
```

![Task 2: aggregate with OVER](assets/02_over.png)

## Task 3 — `PARTITION BY`

`PARTITION BY cloud_provider` separates AWS, Azure, and GCP rows for the calculation. The query shows each row and the average CPU usage of its own provider.

```sql
SELECT event_time, cloud_provider, cpu_usage,
       AVG(cpu_usage) OVER (PARTITION BY cloud_provider) AS provider_avg_cpu
FROM lab3_cloud_resources
ORDER BY event_time
LIMIT 10;
```

![Task 3: average CPU usage by cloud provider](assets/03_partition_by.png)

## Task 4 — `ORDER BY` inside `OVER()`

Ordering the window by the timestamp produces a running average: each row includes its own CPU usage and all earlier measurements.

```sql
SELECT event_time, cpu_usage,
       AVG(cpu_usage) OVER (ORDER BY event_time) AS running_avg_cpu
FROM lab3_cloud_resources
ORDER BY event_time
LIMIT 10;
```

![Task 4: running average in timestamp order](assets/04_window_order_by.png)

## Task 5 — Ranking function with `ORDER BY`

`RANK()` assigns positions by latency, with the highest latency first. Rows with equal latency receive the same rank.

```sql
SELECT event_time, cloud_provider, latency_ms,
       RANK() OVER (ORDER BY latency_ms DESC) AS latency_rank
FROM lab3_cloud_resources
ORDER BY latency_ms DESC, event_time
LIMIT 10;
```

![Task 5: ranking by latency](assets/05_rank.png)
