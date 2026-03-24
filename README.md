# Telecom Data Pipeline — Snowflake

A complete end-to-end data pipeline for telecom call data records (CDR) built on Snowflake using a Bronze → Silver → Gold medallion architecture.

---

## Project Overview

This pipeline ingests raw telecom call data from AWS S3, cleans and transforms it through multiple layers, and produces analytics-ready Gold tables with dashboards, alerts, and audit logs.

---

## Architecture

```
AWS S3 (CSV files)
      │
      ▼  Snowpipe (AUTO_INGEST)
BRONZE LAYER — RAW_LAYER
      │
      ▼  Streams + Tasks (cleaning)
SILVER LAYER — SILVER_LAYER
      │
      ▼  Streams + Tasks (MERGE)
GOLD LAYER — GOLD_LAYER
      │
      ▼
Dashboards + Alerts + Audit Logs
```

---

## Database Structure

```
TELECOM_DB
├── RAW_LAYER (Bronze)
│   ├── CDR_RAW_TELECOM
│   ├── STG_CDR_TELECOM
│   ├── FACT_CDR_TELECOM
│   ├── CUSTOMER_MASTER_TELECOM
│   └── TOWER_MASTER_TELECOM
│
├── SILVER_LAYER
│   ├── CDR_RAW_SILVER
│   ├── STG_CDR_SILVER
│   ├── FACT_CDR_SILVER
│   ├── CUSTOMER_MASTER_SILVER
│   ├── TOWER_MASTER_SILVER
│   └── FINAL_STG_CDR
│
└── GOLD_LAYER
    ├── Core Tables
    │   ├── CDR_RAW_GOLD
    │   ├── STG_CDR_GOLD
    │   ├── FACT_CDR_GOLD
    │   ├── CUSTOMER_MASTER_GOLD
    │   ├── TOWER_MASTER_GOLD
    │   └── FINAL_FACT_CDR
    │
    ├── Analytics Tables
    │   ├── CUSTOMER_USAGE_SUMMARY
    │   ├── REVENUE_BY_TOWER
    │   └── DAILY_CALL_SUMMARY
    │
    ├── Alert Tables
    │   ├── HIGH_USAGE_ALERT
    │   └── ALERT_RECIPIENTS
    │
    └── Ops Tables
        ├── VALIDATION_ERRORS
        └── AUDIT_LOG
```

---

## Source Files (AWS S3)

| File | Description |
|---|---|
| `CDR_RAW_Telecom.csv` | Raw call detail records |
| `STG_CDR_Telecom.csv` | Staging call records with revenue |
| `FACT_CDR_Telecom.csv` | Fact table with call dates |
| `CUSTOMER_MASTER_Telecom.csv` | Customer reference data |
| `TOWER_MASTER_Telecom.csv` | Tower reference data |

S3 Bucket: `s3://hcl-telecom-usecase/`

---

## Setup Instructions

### Step 1 — Create file format and stage

```sql
CREATE OR REPLACE FILE FORMAT telecom_csv_format
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1;

CREATE OR REPLACE STAGE telecom_stage
    URL = 's3://hcl-telecom-usecase/'
    STORAGE_INTEGRATION = s3_storage_integration
    FILE_FORMAT = telecom_csv_format;
```

### Step 2 — Create Bronze tables

Run `RAW_LAYER/CREATE_TABLES.sql`

### Step 3 — Create Snowpipes (5 pipes)

Run `RAW_LAYER/SNOWPIPES.sql`

```sql
ALTER PIPE pipe_cdr_raw         REFRESH;
ALTER PIPE pipe_stg_cdr         REFRESH;
ALTER PIPE pipe_fact_cdr        REFRESH;
ALTER PIPE pipe_customer_master REFRESH;
ALTER PIPE pipe_tower_master    REFRESH;
```

### Step 4 — Create Silver tables

Run `SILVER_LAYER/CREATE_TABLES.sql`

### Step 5 — Create Bronze Streams and Tasks

Run `RAW_LAYER/STREAMS_TASKS.sql`

```sql
ALTER TASK TELECOM_DB.RAW_LAYER.task_cdr_raw_to_silver     RESUME;
ALTER TASK TELECOM_DB.RAW_LAYER.task_stg_cdr_to_silver     RESUME;
ALTER TASK TELECOM_DB.RAW_LAYER.task_fact_cdr_to_silver    RESUME;
ALTER TASK TELECOM_DB.RAW_LAYER.task_customer_to_silver    RESUME;
ALTER TASK TELECOM_DB.RAW_LAYER.task_tower_to_silver       RESUME;
```

### Step 6 — Create FINAL_STG_CDR

Run `SILVER_LAYER/FINAL_STG_CDR.sql`

### Step 7 — Create Gold tables

Run `GOLD_LAYER/CORE_TABLES.sql`

### Step 8 — MERGE Silver → Gold

Run `GOLD_LAYER/MERGE.sql`

### Step 9 — Create Silver Streams and Tasks (Silver → Gold)

Run `SILVER_LAYER/STREAMS_TASKS.sql`

```sql
ALTER TASK TELECOM_DB.SILVER_LAYER.task_final_stg_cdr   RESUME;
ALTER TASK TELECOM_DB.SILVER_LAYER.task_final_fact_cdr  RESUME;
```

### Step 10 — Validation and Audit

Run `GOLD_LAYER/VALIDATION.sql`
Run `GOLD_LAYER/AUDIT_LOG.sql`

### Step 11 — Email Alerts

Run `GOLD_LAYER/ALERTS.sql`

```sql
CREATE OR REPLACE NOTIFICATION INTEGRATION telecom_email_integration
    TYPE = EMAIL
    ENABLED = TRUE;
```

---

## Data Cleaning Rules (Bronze → Silver)

| Rule | Column | Transformation |
|---|---|---|
| Remove duplicates | All | `SELECT DISTINCT` |
| Fix null durations | DURATION | `COALESCE(DURATION, 0)` |
| Fix date/time format | TIMESTAMP | `TIMESTAMP_NTZ` |
| Calculate revenue | REVENUE | `ROUND(DURATION * 0.02, 2)` |
| Flag international | ISINTERNATIONAL | `CASE WHEN CALLTYPE = 'INT' THEN 1 ELSE 0 END` |

---

## Data Issues Found (Bronze Layer)

| Table | Issue | Fix Applied |
|---|---|---|
| CDR_RAW | Duplicate row (CallID 1003) | SELECT DISTINCT in Silver |
| CDR_RAW | Missing duration (CallID 1002) | COALESCE(DURATION, 0) |
| CUSTOMER_MASTER | VAT_499, VAT_799 plan names | Cleaned to POSTPAID convention |
| All tables | TIMESTAMP stored as string | Cast to TIMESTAMP_NTZ |
| CDR_RAW | TOWERID defined as INT | Recreated as VARCHAR(10) |

---

## Streams and Tasks Summary

### Bronze → Silver (RAW_LAYER)

| Stream | Task | Schedule |
|---|---|---|
| stream_cdr_raw | task_cdr_raw_to_silver | 5 min |
| stream_stg_cdr | task_stg_cdr_to_silver | 5 min |
| stream_fact_cdr | task_fact_cdr_to_silver | 5 min |
| stream_customer_master | task_customer_to_silver | 5 min |
| stream_tower_master | task_tower_to_silver | 5 min |

### Silver → Gold (SILVER_LAYER)

| Stream | Task | Schedule |
|---|---|---|
| stream_final_stg | task_final_stg_cdr | 5 min |
| stream_final_stg_cdr | task_final_fact_cdr | 5 min |

---

## MERGE Keys

| Gold Table | Match Key |
|---|---|
| CDR_RAW_GOLD | CALLID |
| STG_CDR_GOLD | CALLID |
| FINAL_FACT_CDR | CALLID |
| CUSTOMER_MASTER_GOLD | PHONENUMBER |
| TOWER_MASTER_GOLD | TOWERID |

---

## Validation Checks

| Check | Column | Condition |
|---|---|---|
| Invalid caller | CALLER | LENGTH != 10 |
| Invalid receiver | RECEIVER | LENGTH != 10 |
| Negative duration | DURATION | < 0 |
| Negative revenue | REVENUE | < 0 |
| Invalid call type | CALLTYPE | NOT IN (LOCAL, STD, INT) |
| Null call ID | CALLID | IS NULL |
| Null call date | CALLDATE | IS NULL |
| Null tower ID | TOWERID | IS NULL |

---

## High Usage Alert Thresholds

| Condition | Threshold | Alert Reason |
|---|---|---|
| Duration + Revenue | Duration > 1000 AND Revenue > 20 | High duration and revenue exceeded threshold |
| Duration only | Duration > 1000 seconds | Total call duration exceeded 1000 seconds |
| Revenue only | Revenue > 20 | Total revenue exceeded 20 |
| Call count | Total calls > 5 | Total calls exceeded 5 |

Email alerts are sent daily at 9 AM UTC via `SYSTEM$SEND_EMAIL`.

---

## Dashboard KPIs

| KPI | Source Table |
|---|---|
| Total calls, revenue, duration | FINAL_FACT_CDR |
| Calls by type (LOCAL/STD/INT) | FINAL_FACT_CDR |
| Top 5 customers by revenue | FINAL_FACT_CDR + CUSTOMER_MASTER_GOLD |
| Revenue by tower and region | FINAL_FACT_CDR + TOWER_MASTER_GOLD |
| Daily call trend | FINAL_FACT_CDR |
| Revenue per customer | FINAL_FACT_CDR + CUSTOMER_MASTER_GOLD |
| Duration per customer | FINAL_FACT_CDR + CUSTOMER_MASTER_GOLD |
| Alert status (pending vs sent) | HIGH_USAGE_ALERT |
| Top customers by duration alert | HIGH_USAGE_ALERT |
| Alerts by plan type | HIGH_USAGE_ALERT |

---

## Technologies Used

| Tool | Purpose |
|---|---|
| AWS S3 | Raw file storage |
| Snowflake | Data warehouse |
| Snowpipe | Auto ingestion from S3 |
| Streams | Change data capture |
| Tasks | Scheduled automation |
| MERGE | Upsert into Gold tables |
| SYSTEM$SEND_EMAIL | Email alert notification |
| Snowsight | Dashboard and visualisation |

---

## Monitoring Queries

```sql
-- Check pipe status
SELECT SYSTEM$PIPE_STATUS('pipe_cdr_raw');

-- Check task history
SELECT * FROM TABLE(TELECOM_DB.INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'task_cdr_raw_to_silver'
)) ORDER BY SCHEDULED_TIME DESC;

-- Check copy history
SELECT * FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'CDR_RAW_TELECOM',
    START_TIME => DATEADD(HOURS, -24, CURRENT_TIMESTAMP)
));

-- Check audit log
SELECT * FROM TELECOM_DB.GOLD_LAYER.AUDIT_LOG
ORDER BY LOAD_TS DESC;

-- Check validation errors
SELECT * FROM TELECOM_DB.GOLD_LAYER.VALIDATION_ERRORS
ORDER BY ERROR_TS DESC;

-- Check pending alerts
SELECT * FROM TELECOM_DB.GOLD_LAYER.HIGH_USAGE_ALERT
WHERE ALERT_STATUS = 'PENDING';
```

---

## Project Team

| Role | Responsibility |
|---|---|
| Data Engineer | Pipeline setup, Snowflake objects |
| Cloud Engineer | AWS S3, Storage Integration |
| Analyst | Dashboard, KPI queries |

---

*This pipeline was built as part of the HCL Telecom Use Case.*
