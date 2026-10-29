-- SQL extracted from the supplied DOCX.
-- COPY paths were adjusted to the dataset location in this workspace.
CREATE DATABASE intrusion_lab;

\connect intrusion_lab

CREATE TABLE network_intrusions (
    src_ip    INET,
    dst_ip    INET,
    protocol  VARCHAR,
    duration  NUMERIC,
    attack    VARCHAR
);
COPY network_intrusions
FROM '/home/nixos/projects/advanced-database-theory/labs/lab-01/dataset-network_intrusion_detection.csv'
WITH (FORMAT CSV, HEADER);
SELECT COUNT(*) FROM network_intrusions;

SELECT *
FROM network_intrusions
LIMIT 15;
COPY network_intrusions
TO '/home/nixos/projects/advanced-database-theory/labs/lab-01/network_intrusion_detection_export.csv'
WITH (FORMAT CSV, HEADER);
