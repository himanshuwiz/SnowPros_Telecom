CREATE OR REPLACE TABLE TELECOM_DB.GOLD_LAYER.HIGH_USAGE_ALERT (
    ALERT_ID            INT AUTOINCREMENT PRIMARY KEY,
    PHONENUMBER         VARCHAR(20),
    CUSTOMERNAME        VARCHAR(100),
    PLANTYPE            VARCHAR(50),
    TOTAL_CALLS         INT,
    TOTAL_DURATION      FLOAT,
    TOTAL_REVENUE       FLOAT,
    INTERNATIONAL_CALLS INT,
    ALERT_REASON        VARCHAR(200),
    ALERT_STATUS        VARCHAR(20) DEFAULT 'PENDING',
    ALERT_TS            TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO TELECOM_DB.GOLD_LAYER.HIGH_USAGE_ALERT
    (PHONENUMBER, CUSTOMERNAME, PLANTYPE, TOTAL_CALLS, TOTAL_DURATION, TOTAL_REVENUE, INTERNATIONAL_CALLS, ALERT_REASON, ALERT_STATUS)
VALUES
    ('9001112222', 'Karan Mehta',    'PREPAID_149', 3, 450,  9.00,  0, 'Slight increase in call activity', 'PENDING'),
    ('9002223333', 'Ritika Sharma',  'PREPAID_199', 4, 620, 12.40,  1, 'Call duration gradually increasing', 'PENDING'),
    ('9003334444', 'Ankit Jain',     'POSTPAID_499',5, 780, 15.60,  1, 'Moderate usage increase detected', 'PENDING'),
    ('9004445555', 'Neha Kapoor',    'PREPAID_299', 5, 890, 17.80,  2, 'Approaching high usage threshold', 'PENDING'),
    ('9005556666', 'Rohit Agarwal',  'POSTPAID_699',6, 950, 19.00,  2, 'Call duration nearing limit', 'PENDING'),
    ('9006667777', 'Simran Kaur',    'POSTPAID_799',6, 1020,20.40,  2, 'Total call duration exceeded 1000 seconds', 'PENDING'),
    ('9007778888', 'Aditya Singh',   'POSTPAID_999',7, 1100,22.00,  3, 'High duration usage detected', 'PENDING'),
    ('9008889999', 'Pooja Verma',    'POSTPAID_999',8, 1180,23.60,  3, 'High duration and revenue exceeded threshold', 'SENT'),
    ('9009990000', 'Manish Tiwari',  'POSTPAID_999',9, 1250,25.00,  4, 'Very high usage pattern detected', 'SENT'),
    ('9010001111', 'Sakshi Gupta',   'POSTPAID_999',10,1350,27.00,  5, 'Extreme usage spike detected', 'SENT');
SELECT * FROM TELECOM_DB.GOLD_LAYER.HIGH_USAGE_ALERT;