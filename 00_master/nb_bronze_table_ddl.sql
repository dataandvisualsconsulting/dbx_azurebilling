%sql
-- Azure Billing - Bronze tables
-- Same columns as Oracle staging (MSS_CB_AZ_AMC / MSS_PS_AZ_AMC), all kept as string.
-- Types and dates are handled in silver.
-- Catalog: dv_ws_dbx (workspace catalog, already exists).

CREATE SCHEMA  IF NOT EXISTS dv_ws_dbx.bronze;
CREATE SCHEMA  IF NOT EXISTS dv_ws_dbx.control;

-- Landing area for downloaded export files
CREATE VOLUME IF NOT EXISTS dv_ws_dbx.bronze.landing;


-- Amortized cost export (replaces MSS_CB_AZ_AMC)
CREATE TABLE IF NOT EXISTS dv_ws_dbx.bronze.cb_az_amortized (
  _billing_month    STRING,     -- YYYYMM (first so stats cover the clustering columns)
  _billing_profile  STRING,
  _run_id           STRING,
  _source_file      STRING,
  _load_ts          TIMESTAMP,
  _rescued_data     STRING,
  invoiceid                     STRING,
  previousinvoiceid             STRING,
  billingaccountid              STRING,
  billingaccountname            STRING,
  billingprofileid              STRING,
  billingprofilename            STRING,
  invoicesectionid              STRING,
  invoicesectionname            STRING,
  resellername                  STRING,
  resellermpnid                 STRING,
  costcenter                    STRING,
  billingperiodenddate          STRING,
  billingperiodstartdate        STRING,
  serviceperiodenddate          STRING,
  serviceperiodstartdate        STRING,
  billdate                      STRING,  -- usage date, check header name in the file
  servicefamily                 STRING,
  productorderid                STRING,
  productordername              STRING,
  consumedservice               STRING,
  meterid                       STRING,
  metername                     STRING,
  metercategory                 STRING,
  metersubcategory              STRING,
  meterregion                   STRING,
  productid                     STRING,
  productname                   STRING,
  subscriptionid                STRING,
  subscriptionname              STRING,
  publishertype                 STRING,
  publisherid                   STRING,
  publishername                 STRING,
  resourcegroupname             STRING,
  resourceid                    STRING,
  resourcelocation              STRING,
  location                      STRING,
  effectiveprice                STRING,
  quantity                      STRING,
  unitofmeasure                 STRING,
  chargetype                    STRING,
  billingcurrency               STRING,
  pricingcurrency               STRING,
  costinbillingcurrency         STRING,
  costinpricingcurrency         STRING,
  costinusd                     STRING,
  paygcostinbillingcurrency     STRING,
  paygcostinusd                 STRING,
  exchangeratepricingtobilling  STRING,
  exchangeratedate              STRING,
  isazurecrediteligible         STRING,
  serviceinfo1                  STRING,
  serviceinfo2                  STRING,
  additionalinfo                STRING,  -- json, split in silver
  tags                          STRING,  -- json, split in silver
  paygprice                     STRING,
  frequency                     STRING,
  term                          STRING,
  reservationid                 STRING,
  reservationname               STRING,
  pricingmodel                  STRING,
  unitprice                     STRING,
  costallocationrulename        STRING,
  benefitid                     STRING,
  benefitname                   STRING,
  provider                      STRING
)
USING DELTA
CLUSTER BY (_billing_month, _billing_profile);


-- Price sheet export (replaces MSS_PS_AZ_AMC)
CREATE TABLE IF NOT EXISTS dv_ws_dbx.bronze.cb_az_price_sheet (
  _billing_month    STRING,     -- YYYYMM (first so stats cover the clustering columns)
  _billing_profile  STRING,
  _run_id           STRING,
  _source_file      STRING,
  _load_ts          TIMESTAMP,
  _rescued_data     STRING,
  billingaccountid    STRING,
  billingaccountname  STRING,
  billingprofileid    STRING,
  billingprofilename  STRING,
  servicefamily       STRING,
  product             STRING,
  productid           STRING,
  skuid               STRING,
  unitofmeasure       STRING,
  meterid             STRING,
  metername           STRING,
  metertype           STRING,
  metercategory       STRING,
  metersubcategory    STRING,
  meterregion         STRING,
  tierminimumunits    STRING,
  effectivestartdate  STRING,
  effectiveenddate    STRING,
  unitprice           STRING,
  baseprice           STRING,
  marketprice         STRING,
  currency            STRING,
  billingcurrency     STRING,
  term                STRING,
  pricetype           STRING
)
USING DELTA
CLUSTER BY (_billing_month, _billing_profile);


-- Billing profiles and blob folders (from MSF_CB_BILL_AZURE_ACCT)
CREATE TABLE IF NOT EXISTS dv_ws_dbx.control.cb_billing_profile (
  profile_id       INT,
  billing_profile  STRING,
  blob_dir         STRING,
  description      STRING,
  load_type        STRING,     -- amortized / price_sheet
  is_active        BOOLEAN
)
USING DELTA;


-- Load settings (from CBF_CONTROL_TAB)
CREATE TABLE IF NOT EXISTS dv_ws_dbx.control.cb_control (
  load_type        STRING,
  last_month_day   INT         -- load previous month until this day, then current month
)
USING DELTA;


-- Month to load (from CBF_CONTROL_PERIOD)
CREATE TABLE IF NOT EXISTS dv_ws_dbx.control.cb_control_period (
  load_type        STRING,
  billing_month    STRING,     -- YYYYMM
  status           STRING,     -- OPEN / CLOSED
  updated_ts       TIMESTAMP
)
USING DELTA;


-- Run log
CREATE TABLE IF NOT EXISTS dv_ws_dbx.control.cb_run_log (
  job_run_id          STRING,
  load_type           STRING,
  billing_profile     STRING,
  billing_month       STRING,
  export_run_id       STRING,
  step                STRING,  -- bronze / silver / gold
  file_count          INT,
  row_count           BIGINT,
  manifest_row_count  BIGINT,
  status              STRING,  -- STARTED / SUCCEEDED / FAILED / SKIPPED
  message             STRING,
  start_ts            TIMESTAMP,
  end_ts              TIMESTAMP,
  landing_path        STRING   -- volume folder of the downloaded run
)
USING DELTA;
