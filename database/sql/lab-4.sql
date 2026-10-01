-- Lab work 4: advanced window functions on the Multi-Cloud Resource Dataset.
-- Dataset: https://www.kaggle.com/datasets/freshersstaff/multi-cloud-resource-dataset
-- Run Task 1 only once on a fresh database. Tasks 2–5 can be run repeatedly.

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

-- Task 2: average CPU usage in the current and two preceding physical rows.
SELECT event_time, cpu_usage,
       ROUND(AVG(cpu_usage) OVER (
           ORDER BY event_time
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS avg_cpu_last_3_rows
FROM lab4_cloud_resources
ORDER BY event_time
LIMIT 10;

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

-- Task 4: compare each observation with the previous one from the same provider.
SELECT event_time, cloud_provider, cpu_usage,
       LAG(cpu_usage) OVER (
           PARTITION BY cloud_provider
           ORDER BY event_time
       ) AS previous_cpu_usage
FROM lab4_cloud_resources
ORDER BY event_time
LIMIT 10;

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
