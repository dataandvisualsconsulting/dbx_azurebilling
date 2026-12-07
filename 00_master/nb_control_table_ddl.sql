CREATE TABLE IF NOT EXISTS dv_ws_dbx.bronze.cbf_control_tab (
    sysid INT,
    sys STRING,
    lastmonthday INT,
    startdate TIMESTAMP,
    enddate TIMESTAMP,
    retrievedata INT,
    buildbrick INT,
    sendsap INT,
    lastupdated TIMESTAMP
) USING DELTA;


select * from dv_ws_dbx.bronze.cbf_control_period;

delete from dv_ws_dbx.bronze.cbf_control_tab;

CREATE TABLE IF NOT EXISTS dv_ws_dbx.bronze.cbf_control_period (
    sysid INT,
    month STRING,
    year STRING,
    partition_id STRING
) USING DELTA;


-- 
INSERT INTO dv_ws_dbx.bronze.cbf_control_tab (sysid, sys, lastmonthday)
VALUES
  (1,  'Azure Billing Usage',          4),
  (2,  'Azure Billing Usage AMC',      4),
  (3,  'Azure Billing Reservation',    4),
  (4,  'OCI',                          4),
  (5,  'Manual',                       0),
  (6,  'AWS Load',                     12),
  (7,  'AWS-LEGACY Load',              20),
  (8,  'ServiceNow Assets',            0),
  (9,  'Power BI',                     0),
  (15, 'Azure Billing Amortized',      12),
  (16, 'Azure Billing Reservation Az', 12),
  (17, 'Azure Billing Price Shet',     12);