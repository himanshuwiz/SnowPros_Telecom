CREATE OR REPLACE FILE FORMAT telecom_csv_format
TYPE = 'CSV'
FIELD_DELIMITER = ','
SKIP_HEADER = 1;

CREATE OR REPLACE STAGE telecom_stage
URL = 's3://hcl-telecom-usecase/'
STORAGE_INTEGRATION = s3_storage_integration
FILE_FORMAT = telecom_csv_format;


list @telecom_stage;

select $1,$2 from @telecom_stage/CDR_RAW_Telecom.csv;

CREATE OR REPLACE PIPE pipe_cdr_raw
  AUTO_INGEST = TRUE
  AS
  COPY INTO CDR_RAW_TELECOM (CALLID, CALLER, RECEIVER, DURATION, CALLTYPE, TOWERID, TIMESTAMP)
  FROM @telecom_stage/CDR_RAW_Telecom.csv
  FILE_FORMAT = (FORMAT_NAME = telecom_csv_format);


CREATE OR REPLACE PIPE pipe_stg_cdr
  AUTO_INGEST = TRUE
  AS
  COPY INTO STG_CDR_TELECOM (CALLID, CALLER, RECEIVER, DURATION, CALLTYPE, TOWERID, TIMESTAMP, REVENUE, ISINTERNATIONAL)
  FROM @telecom_stage/STG_CDR_Telecom.csv
  FILE_FORMAT = (FORMAT_NAME = telecom_csv_format);

CREATE OR REPLACE PIPE pipe_fact_cdr
  AUTO_INGEST = TRUE
  AS
  COPY INTO FACT_CDR_TELECOM (CDR_KEY, CALLID, CALLER, RECEIVER, DURATION, REVENUE, ISINTERNATIONAL, CALLDATE)
  FROM @telecom_stage/FACT_CDR_Telecom.csv
  FILE_FORMAT = (FORMAT_NAME = telecom_csv_format);

  select * from fact_cdr_telecom;


CREATE OR REPLACE PIPE pipe_customer_master
  AUTO_INGEST = TRUE
  AS
  COPY INTO CUSTOMER_MASTER_TELECOM (PHONENUMBER, CUSTOMERNAME, PLANTYPE)
  FROM @telecom_stage/CUSTOMER_MASTER_Telecom.csv
  FILE_FORMAT = (FORMAT_NAME = telecom_csv_format);


CREATE OR REPLACE PIPE pipe_tower_master
  AUTO_INGEST = TRUE
  AS
  COPY INTO TOWER_MASTER_TELECOM (TOWERID, REGION, CITY)
  FROM @telecom_stage/TOWER_MASTER_Telecom.csv
  FILE_FORMAT = (FORMAT_NAME = telecom_csv_format);


select * from tower_master_telecom; 

