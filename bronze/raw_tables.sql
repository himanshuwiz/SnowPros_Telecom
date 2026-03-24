CREATE OR REPLACE TABLE TOWER_MASTER_Telecom (
    TowerID     VARCHAR(10),
    Region      VARCHAR(100),
    City        VARCHAR(100)
);

CREATE OR REPLACE TABLE CDR_RAW_Telecom (
    CallID      INT,
    Caller      VARCHAR(20),
    Receiver    VARCHAR(20),
    Duration    FLOAT,
    CallType    VARCHAR(50),
    TowerID     VARCHAR(10),
    Timestamp   TIMESTAMP_NTZ
);

CREATE OR REPLACE TABLE STG_CDR_Telecom (
    CallID          INT,
    Caller          VARCHAR(20),
    Receiver        VARCHAR(20),
    Duration        INT,
    CallType        VARCHAR(50),
    TowerID         VARCHAR(10),
    Timestamp       TIMESTAMP_NTZ,
    Revenue         FLOAT,
    IsInternational INT
);

CREATE OR REPLACE TABLE FACT_CDR_Telecom (
    CDR_Key         INT,
    CallID          INT,
    Caller          VARCHAR(20),
    Receiver        VARCHAR(20),
    Duration        INT,
    Revenue         FLOAT,
    IsInternational INT,
    CallDate        DATE
);

CREATE OR REPLACE TABLE CUSTOMER_MASTER_Telecom (
    PhoneNumber     VARCHAR(20),
    CustomerName    VARCHAR(100),
    PlanType        VARCHAR(50)
);