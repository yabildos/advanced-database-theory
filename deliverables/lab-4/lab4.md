# Lab work 4 — Window functions 2

Dataset: Multi-Cloud Resource Dataset (Kaggle), `data/input/cloud_dataset.csv`.

PostgreSQL 17.11. The dataset has 1,000 rows. The queries were executed successfully against `lab4_cloud_resources`. Terminal screenshots for Tasks 2–5 are included below.

## Task 1

The CSV dataset contains 1,000 cloud workload observations. The table schema matches all 16 CSV columns. COPY imports the file with its header, and SELECT verifies the row count and the first records.

```sql
-- Task 1: create the table, import the CSV with COPY, and verify the data.
CREATE TABLE lab4_cloud_resources (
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

COPY lab4_cloud_resources (
    event_time, cpu_usage, memory_usage, net_io, disk_io,
    cloud_provider, region, vm_type, vcpu, ram_gb,
    price_per_hour, target, latency_ms, throughput, cost, utilization
)
FROM '/home/admin/projects/advanced-database-theory/data/input/cloud_dataset.csv'
WITH (FORMAT csv, HEADER true);

SELECT COUNT(*) AS imported_rows,
       MIN(event_time) AS first_event,
       MAX(event_time) AS last_event
FROM lab4_cloud_resources;

SELECT event_time, cloud_provider, cpu_usage
FROM lab4_cloud_resources
ORDER BY event_time
LIMIT 5;
```

Observed result:

```text
SELECT COUNT(*) = 1000. First event: 2024-01-01 00:00:00. Last event: 2024-01-04 11:15:00.
```

## Task 2

AVG(cpu_usage) uses ROWS BETWEEN 2 PRECEDING AND CURRENT ROW. The physical frame contains up to three consecutive observations in timestamp order. The first three averages are 43.71, 29.47, and 28.43.

```sql
-- Task 2: average CPU usage in the current and two preceding physical rows.
SELECT event_time, cpu_usage,
       ROUND(AVG(cpu_usage) OVER (
           ORDER BY event_time
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS avg_cpu_last_3_rows
FROM lab4_cloud_resources
ORDER BY event_time
LIMIT 10;
```

Observed result:

```text
2024-01-01 00:00:00 | 43.71 | 43.71
2024-01-01 00:05:00 | 15.23 | 29.47
2024-01-01 00:10:00 | 26.36 | 28.43
```

![PostgreSQL result for Task 2](assets/02_result.png)

## Task 3

AVG(cpu_usage) uses RANGE BETWEEN 5 PRECEDING AND CURRENT ROW. The frame includes readings whose CPU usage is within five points below the current value. COUNT shows that the number of readings in the frame varies with the values. For CPU usage 10.06, 10.08, and 10.46, the frame sizes are 1, 2, and 3.

```sql
-- Task 3: average CPU usage among readings within 5 points below the current value.
SELECT event_time, cpu_usage,
       COUNT(*) OVER (
           ORDER BY cpu_usage
           RANGE BETWEEN 5 PRECEDING AND CURRENT ROW
       ) AS readings_in_range,
       ROUND(AVG(cpu_usage) OVER (
           ORDER BY cpu_usage
           RANGE BETWEEN 5 PRECEDING AND CURRENT ROW
       ), 2) AS avg_cpu_in_range
FROM lab4_cloud_resources
ORDER BY cpu_usage, event_time
LIMIT 10;
```

Observed result:

```text
CPU 10.06 | frame 1 | average 10.06
CPU 10.08 | frame 2 | average 10.07
CPU 10.46 | frame 3 | average 10.20
```

![PostgreSQL result for Task 3](assets/03_result.png)

## Task 4

LAG(cpu_usage) retrieves the previous observation within the same cloud provider, ordered by timestamp. The first row of each provider has no predecessor and returns NULL. For Azure at 00:05, the previous CPU usage is 43.71.

```sql
-- Task 4: compare each observation with the previous one from the same provider.
SELECT event_time, cloud_provider, cpu_usage,
       LAG(cpu_usage) OVER (
           PARTITION BY cloud_provider
           ORDER BY event_time
       ) AS previous_cpu_usage
FROM lab4_cloud_resources
ORDER BY event_time
LIMIT 10;
```

Observed result:

```text
Azure 00:00 | 43.71 | NULL
Azure 00:05 | 15.23 | 43.71
AWS 00:10 | 26.36 | NULL
AWS 00:15 | 65.07 | 26.36
```

![PostgreSQL result for Task 4](assets/04_result.png)

## Task 5

FIRST_VALUE(cpu_usage) returns the earliest CPU reading within each provider partition. The explicit frame spans the entire partition. The first readings are 26.36 for AWS, 43.71 for Azure, and 15.85 for GCP.

```sql
-- Task 5: show the first observed CPU usage for each provider on every row.
SELECT event_time, cloud_provider, cpu_usage,
       FIRST_VALUE(cpu_usage) OVER (
           PARTITION BY cloud_provider
           ORDER BY event_time
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS provider_first_cpu_usage
FROM lab4_cloud_resources
ORDER BY event_time
LIMIT 10;
```

Observed result:

```text
Azure 00:00 | 43.71 | 43.71
Azure 00:05 | 15.23 | 43.71
AWS 00:10 | 26.36 | 26.36
AWS 00:15 | 65.07 | 26.36
GCP 00:25 | 15.85 | 15.85
```

![PostgreSQL result for Task 5](assets/05_result.png)
