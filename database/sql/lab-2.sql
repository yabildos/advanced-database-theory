-- Lab work 2: PostgreSQL with JSON format
-- Source dataset: Network Intrusion Detection (1,000 records)

BEGIN;

DROP TABLE IF EXISTS lab2_json_export;
DROP TABLE IF EXISTS lab2_network_intrusions;
DROP TABLE IF EXISTS lab2_json_import;

-- Task 2: load the complete one-line JSON document into one JSONB row.
CREATE TABLE lab2_json_import (
    document_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    document JSONB NOT NULL
);

COPY lab2_json_import (document)
FROM '/home/admin/projects/advanced-database-theory/data/input/network_intrusion_detection.json'
WITH (FORMAT TEXT);

-- Task 3: expand the JSON array into typed relational columns.
CREATE TABLE lab2_network_intrusions AS
SELECT
    row_number() OVER ()::INTEGER AS record_id,
    item.src_ip,
    item.dst_ip,
    item.protocol,
    item.duration,
    item.attack
FROM lab2_json_import AS source
CROSS JOIN LATERAL jsonb_to_recordset(source.document) AS item (
    src_ip INET,
    dst_ip INET,
    protocol VARCHAR(10),
    duration NUMERIC(6, 2),
    attack VARCHAR(30)
);

ALTER TABLE lab2_network_intrusions
    ADD PRIMARY KEY (record_id);

-- Task 4: aggregate the full relational table into one JSONB record.
CREATE TABLE lab2_json_export AS
SELECT jsonb_agg(
    to_jsonb(row_data) - 'record_id'
    ORDER BY row_data.record_id
) AS document
FROM lab2_network_intrusions AS row_data;

ALTER TABLE lab2_json_export
    ALTER COLUMN document SET NOT NULL;

COMMIT;

-- Verification queries required by the assignment.
SELECT document_id, jsonb_typeof(document) AS json_type,
       jsonb_array_length(document) AS imported_records
FROM lab2_json_import;

SELECT COUNT(*) AS relational_records,
       MIN(duration) AS minimum_duration,
       MAX(duration) AS maximum_duration
FROM lab2_network_intrusions;

SELECT *
FROM lab2_network_intrusions
ORDER BY record_id
LIMIT 10;

SELECT jsonb_typeof(document) AS json_type,
       jsonb_array_length(document) AS exported_records
FROM lab2_json_export;

COPY (
    SELECT document::TEXT
    FROM lab2_json_export
)
TO '/home/admin/projects/advanced-database-theory/data/output/network_intrusion_detection.json'
WITH (FORMAT TEXT);
