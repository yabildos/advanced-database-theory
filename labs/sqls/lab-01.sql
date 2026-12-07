CREATE DATABASE intrusion_lab;

\connect intrusion_lab

CREATE TABLE network_intrusions (
    src_ip    INET,
    dst_ip    INET,
    protocol  VARCHAR,
    duration  NUMERIC,
    attack    VARCHAR
);
\copy network_intrusions
FROM 'labs/data/lab-01/dataset-network_intrusion_detection.csv'
WITH (FORMAT CSV, HEADER);
SELECT COUNT(*) FROM network_intrusions;

SELECT *
FROM network_intrusions
LIMIT 15;
\copy network_intrusions
TO 'labs/data/lab-01/network_intrusion_detection_export.csv'
WITH (FORMAT CSV, HEADER);
