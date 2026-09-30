-- Lab work 3: window functions on the Multi-Cloud Resource Dataset.
-- Source: https://www.kaggle.com/datasets/freshersstaff/multi-cloud-resource-dataset

-- Task 1: import the unmodified CSV. Run this section once.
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

-- Task 2: average CPU usage across all rows, alongside each row.
SELECT event_time, cloud_provider, cpu_usage,
       AVG(cpu_usage) OVER () AS overall_avg_cpu
FROM lab3_cloud_resources
ORDER BY event_time
LIMIT 10;

-- Task 3: average CPU usage within each cloud provider's partition.
SELECT event_time, cloud_provider, cpu_usage,
       AVG(cpu_usage) OVER (PARTITION BY cloud_provider) AS provider_avg_cpu
FROM lab3_cloud_resources
ORDER BY event_time
LIMIT 10;

-- Task 4: running average in timestamp order.
SELECT event_time, cpu_usage,
       AVG(cpu_usage) OVER (ORDER BY event_time) AS running_avg_cpu
FROM lab3_cloud_resources
ORDER BY event_time
LIMIT 10;

-- Task 5: rank rows by latency, highest first.
SELECT event_time, cloud_provider, latency_ms,
       RANK() OVER (ORDER BY latency_ms DESC) AS latency_rank
FROM lab3_cloud_resources
ORDER BY latency_ms DESC, event_time
LIMIT 10;
