```{=openxml}
<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:after="220"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="32"/></w:rPr><w:t>Lab work 1</w:t></w:r></w:p>
<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>PostgreSQL with CSV format</w:t></w:r></w:p>
<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:after="220"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>Network Intrusion Detection</w:t></w:r></w:p>
<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:after="360"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/></w:rPr><w:t xml:space="preserve">Student: </w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/></w:rPr><w:t>Abildos Y.</w:t></w:r></w:p>
<w:p><w:pPr><w:spacing w:before="160" w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>1. Objective</w:t></w:r></w:p>
```

The objective of this laboratory work is to acquire practical skills in importing and exporting data in PostgreSQL using the `COPY` command with CSV files.

```{=openxml}
<w:p><w:pPr><w:spacing w:before="260" w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>2. Dataset selection</w:t></w:r></w:p>
```

The **Network Intrusion Detection** dataset was selected because it is related to network security and DevSecOps. It contains 1,000 network traffic records in CSV format.

**Source:** [Kaggle — Network Intrusion Detection](https://www.kaggle.com/datasets/sahideseker/network-intrusion-detection)

The CSV file contains five columns:

- `src_ip` — source IP address, stored as `INET`;
- `dst_ip` — destination IP address, stored as `INET`;
- `protocol` — network protocol, stored as `VARCHAR`;
- `duration` — connection duration, stored as `NUMERIC`;
- `attack` — traffic or attack category, stored as `VARCHAR`.

```{=openxml}
<w:p><w:pPr><w:spacing w:before="260" w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>3. PostgreSQL table and CSV import</w:t></w:r></w:p>
```

The following table was created to match the structure of the CSV file:

```text
CREATE TABLE network_intrusions (
    src_ip INET,
    dst_ip INET,
    protocol VARCHAR,
    duration NUMERIC,
    attack VARCHAR
);
```

The table structure was verified with `\d network_intrusions`.

![Figure 1. Table creation and structure verification](assets/database-setup.png){width=6.2in}

The CSV file was imported with the following command:

```text
COPY network_intrusions
FROM '/home/admin/projects/advanced-database-theory/data/input/network_intrusion_detection.csv'
WITH (FORMAT CSV, HEADER);
```

PostgreSQL returned `COPY 1000`, confirming that 1,000 records were imported.

```{=openxml}
<w:p><w:pPr><w:spacing w:before="260" w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>4. Import verification</w:t></w:r></w:p>
```

The number of imported records and a sample of the data were checked with:

```text
SELECT COUNT(*) FROM network_intrusions;
SELECT * FROM network_intrusions LIMIT 15;
```

The count query returned 1,000 rows. The sample contained valid IP addresses, protocols, durations, and attack categories.

![Figure 2. Successful import and SQL verification](assets/import-export-verification.png){width=6.2in}

```{=openxml}
<w:p><w:pPr><w:spacing w:before="260" w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>5. CSV export and spreadsheet verification</w:t></w:r></w:p>
```

All records were exported to a new CSV file:

```text
COPY network_intrusions
TO '/home/admin/projects/advanced-database-theory/data/output/network_intrusion_detection.csv'
WITH (FORMAT CSV, HEADER);
```

PostgreSQL returned `COPY 1000`. The original and exported files both contained 1,001 lines: one header row and 1,000 data rows.

The exported file was opened in LibreOffice Calc. All five columns were recognized correctly, and the records were readable.

![Figure 3. Exported CSV opened in LibreOffice Calc](assets/libreoffice-verification.png){width=6.2in}

```{=openxml}
<w:p><w:pPr><w:spacing w:before="260" w:after="80"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:b/><w:sz w:val="28"/></w:rPr><w:t>6. Conclusion</w:t></w:r></w:p>
```

During this laboratory work, a cybersecurity dataset was imported from CSV into PostgreSQL with `COPY FROM`. The imported records were verified with `SELECT`, exported to a new CSV file with `COPY TO`, and checked in spreadsheet software. Both import and export processed 1,000 records successfully.
