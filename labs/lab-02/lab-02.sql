-- SQL extracted from the supplied DOCX.
-- COPY paths were adjusted to the dataset location in this workspace.
CREATE TABLE lab2_json_import (
    document_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    document JSONB NOT NULL
);

COPY lab2_json_import (document)
FROM '/home/nixos/projects/advanced-database-theory/labs/lab-02/dataset-network_intrusion_detection.json'
WITH (FORMAT TEXT);

SELECT document_id,
       jsonb_typeof(document) AS json_type,
       jsonb_array_length(document) AS imported_records
FROM lab2_json_import;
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
SELECT COUNT(*) AS relational_records,
       MIN(duration) AS minimum_duration,
       MAX(duration) AS maximum_duration
FROM lab2_network_intrusions;

SELECT *
FROM lab2_network_intrusions
ORDER BY record_id
LIMIT 10;
CREATE TABLE lab2_json_export AS
SELECT jsonb_agg(
    to_jsonb(row_data) - 'record_id'
    ORDER BY row_data.record_id
) AS document
FROM lab2_network_intrusions AS row_data;

ALTER TABLE lab2_json_export
    ALTER COLUMN document SET NOT NULL;

SELECT jsonb_typeof(document) AS json_type,
       jsonb_array_length(document) AS exported_records
FROM lab2_json_export;

COPY (
    SELECT document::TEXT
    FROM lab2_json_export
)
TO '/home/nixos/projects/advanced-database-theory/labs/lab-02/network_intrusion_detection_export.json'
WITH (FORMAT TEXT);
