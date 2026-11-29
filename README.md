
# Bank Transaction Analytics

## 1. Project Overview

An end-to-end banking data engineering project using
Databricks, PySpark, Delta Lake and dbt to process,
validate, transform and analyze bank transactions.

## 2. Business Objectives

- Analyze banking transaction patterns.
- Monitor transaction amounts and fees.
- Identify failed transactions.
- Analyze transaction performance across channels.
- Maintain historical customer information.
- Automate initial and incremental data processing.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Databricks | Data engineering platform |
| PySpark | Data processing and transformation |
| Delta Lake | Storage and incremental MERGE |
| SQL | Data validation and analytics |
| dbt | Data modeling, testing and documentation |
| Unity Catalog | Data governance |
| Databricks Workflows | Pipeline orchestration |
| GitHub | Version control |

## 4.1 Project Architecture
###  Mermaid architecture diagram
The project follows the Medallion Architecture using Databricks, PySpark, Delta Lake and dbt.

```mermaid
flowchart TD
    A[Initial CSV - 100 Records] --> C[Unity Catalog Volume]
    B[Incremental CSV - 50 Records] --> C
    C --> D[Bronze Layer - Ingestion and Audit Metadata]
    D --> E[Data Quality and Validation]
    E --> F[Rejected Records]
    E --> G[Silver Layer - Cleaning and Standardization]
    G --> H[Delta MERGE - Updates and Inserts]
    H --> I[dbt Staging]
    I --> J[Gold Dimensions - Customer, Channel, Date]
    I --> K[Gold Fact Transactions]
    I --> L[Gold KPIs - Amount, Fees and Failures]
    J --> M[Customer Snapshot - SCD Type 2]
    N[Databricks Jobs - Workflow Automation] -.-> D
    N -.-> G
    N -.-> I
    N -.-> M

    classDef bronze fill:#f5dfc5,stroke:#b77936,color:#633c18
    classDef silver fill:#e5e7eb,stroke:#9ca3af,color:#374151
    classDef gold fill:#fef0b5,stroke:#d4a72c,color:#715510

    class D bronze
    class G,H silver
    class J,K,L gold
```

### Architecture Highlights
- Initial and incremental CSV ingestion.
- Bronze Delta tables with audit metadata.
- Data validation and rejected record handling.
- Silver data cleansing and standardization.
- Incremental processing using Delta MERGE.
- dbt staging, dimensions, fact and KPI models.
- Customer historical tracking using SCD Type 2.
- dbt tests, documentation and lineage.
- Databricks workflow automation.
- Unity Catalog governance and PII identification.


## 4.2 End-to-End Data Flow

    Initial and Incremental CSV Files
                    |
                    v
           Source Data Ingestion
                    |
                    v
              Bronze Layer
         Validation and Rejection
                    |
                    v
              Silver Layer
       Cleaning and Incremental MERGE
                    |
                    v
             dbt Staging View
                    |
                    v
               Gold Layer
        Dimensions, Fact and KPIs
                    |
                    v
          Business Analytics

    Customer Dimension
            |
            v
    dbt Snapshot (SCD Type 2)
            |
            v
    Customer Historical Records

## 5. Initial Data Pipeline

- Read the initial transaction CSV file.
- Validate source columns and data quality.
- Separate valid and rejected records.
- Remove duplicate transactions.
- Load validated data into Bronze.
- Standardize and transform Silver records.
- Build Gold models using dbt.
- Initialize customer history using dbt snapshots.

## 6. Incremental Data Pipeline

- Read the incremental transaction CSV file.
- Validate incoming transaction records.
- Load valid records into the existing Bronze table.
- Transform incremental Silver records.
- Identify existing and new transaction IDs.
- Update existing records using Delta MERGE.
- Insert new transaction records.
- Refresh existing Gold models.
- Capture customer changes using dbt snapshots.

The initial and incremental pipelines use the
same final Silver and Gold target tables.

## 7. Data Quality and Validation

- Null and blank value validation.
- Duplicate transaction identification.
- Transaction date validation.
- Transaction amount and fee validation.
- Email and phone number validation.
- Transaction status and channel validation.
- Source and target schema compatibility.
- Record count reconciliation.
- Primary key uniqueness verification.
- Incremental rerun validation.

## 8. Silver Layer

The Silver layer contains cleaned and standardized
banking transaction records.

Business calculation:

    Net Transaction Value =
    Transaction Amount - Transaction Fee

Target table:

    bank_transaction_analytics.silver.transactions_cleaned

The incremental pipeline uses transaction_id
as the MERGE key.

## 9. dbt Data Modeling

### Staging Model

- stg_transactions

### Dimension Models

- dbt_dim_customer
- dbt_dim_channel
- dbt_dim_date

### Fact Model

- dbt_fact_transactions

### Gold KPI Models

- dbt_gold_transaction_summary
- dbt_gold_channel_summary

### Snapshot

- customers_snapshot

## 10. Slowly Changing Dimension Type 2

Customer city changes are tracked using dbt snapshots.

- Unique key: customer_id
- Snapshot strategy: check
- Tracked column: city
- dbt_valid_from: Record validity start time
- dbt_valid_to: Record validity end time

Active records have a NULL dbt_valid_to.
Historical records retain their previous city
and validity period.

## 11. Business KPIs

- Total transaction count
- Total transaction amount
- Total transaction fees
- Total net transaction value
- Failed transaction count
- Channel-wise failure rate
- Transaction type performance

## 12. Pipeline Reconciliation

| Metric | Count |
|---|---:|
| Initial Silver records | 69 |
| Valid incremental records | 45 |
| Expected existing record updates | 20 |
| Expected new record inserts | 25 |
| Final Silver records | 94 |

Expected reconciliation:

    69 + 25 = 94

Updates modify existing transactions without
increasing the total transaction count.

The final Silver table metadata reports 94 records.

## 13. Workflow Automation

Two workflows are configured:

### Initial Pipeline

Source Ingestion -> Bronze -> Silver ->
dbt Gold Models -> Customer Snapshot

### Incremental Pipeline

Incremental Bronze -> Incremental Silver ->
dbt Gold Models -> KPI Analysis ->
Customer History Validation

## 14. dbt Execution Commands

Initial processing:

    dbt deps
    dbt run --full-refresh
    dbt test
    dbt snapshot --select customers_snapshot

Incremental processing:

    dbt deps
    dbt run
    dbt test
    dbt snapshot --select customers_snapshot

Documentation:

    dbt docs generate

Full refresh is intended for initial setup
or controlled rebuilding, not routine incremental runs.

## 15. Data Governance and Security

Unity Catalog organizes and manages project data.

Completed governance checks:

- Silver table ownership verification.
- Table, schema and catalog grants inspection.
- Sensitive customer column identification.
- Catalog-level BROWSE permission inspection.

Sensitive columns:

- customer_id
- customer_name
- account_id
- email
- phone

### Proposed Access Control Matrix

| Layer | Data Engineer | Data Analyst | Business User |
|---|---|---|---|
| Bronze | Read/Write | No Access | No Access |
| Silver | Read/Write | Restricted Read | No Access |
| Gold | Read/Write | Approved Read | KPI Read |
| Snapshot | Read/Write | Restricted Read | No Access |

Data masking and role-based access restrictions
are recommended but have not been implemented
or tested.

## 16. Project Assumptions

- Transaction ID uniquely identifies a transaction.
- Customer ID uniquely identifies a customer.
- Newer batches provide authoritative updates.
- Customer city is the tracked historical attribute.
- Incremental processing must preserve existing data.

## 17. Version Control

GitHub is used to maintain:

- Databricks notebooks
- dbt SQL models
- YAML configuration files
- Snapshot definitions
- Data quality tests
- Project documentation

Development branch: dbt-pipeline

## 18. Business Benefits

- Improved transaction data quality.
- Reduced manual data processing.
- Consistent financial reporting.
- Historical customer tracking.
- Repeatable incremental processing.
- Centralized data governance.

## 19. Conclusion

This project demonstrates an end-to-end banking
data engineering solution using modern lakehouse
architecture, incremental processing, dimensional
modeling, historical tracking and workflow automation.
