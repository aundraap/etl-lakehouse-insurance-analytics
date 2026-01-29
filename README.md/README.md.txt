Project Summary  

This project simulates a real analytics engineering workflow for an insurance company. It ingests raw (mock) claims and payments data, cleans and models it through a Bronze → Silver → Gold architecture, and produces an analytics‑ready star schema with automated data quality checks. Built locally using Python, SQL, and SQLite, it mirrors the design patterns of an Azure Data Lakehouse—providing a cloud‑aligned alternative when a full Azure environment isn’t available. The result is a reproducible, well‑documented ETL lakehouse designed to answer real business questions around claim lifecycle, payment behavior, policy performance, and adjuster efficiency.

## 1. Project Overview

This project is a portfolio‑grade ETL lakehouse for an insurance claims and payments dataset. It’s designed to look and feel like a real analytics engineering workflow.

The pipeline follows a layered **Bronze → Silver → Gold** architecture:

- **Bronze:** Raw CSVs, preserved exactly as received (100% Mock data based on real insurance industry metrics)
- **Silver:** Cleaned, typed, deduplicated staging tables  
- **Gold:** A star schema with fact tables, dimensions, surrogate keys, and a semantic status dimension

The warehouse supports downstream analytics such as claim lifecycle analysis, payment velocity, policy‑level financials, and adjuster performance, with all transformations and quality checks captured in version‑controlled SQL.

## 2. Architecture Diagram

```text
                ┌──────────────────────────┐
                │        Bronze Layer       │
                │  Raw CSVs (claims, payments)
                └─────────────┬────────────┘
                              │  Ingestion
                              ▼
                ┌──────────────────────────┐
                │        Silver Layer       │
                │  Cleaned Staging Tables   │
                │  stg_FactClaims           │
                │  stg_FactPayments         │
                └─────────────┬────────────┘
                              │  Transform & Model
                              ▼
                ┌──────────────────────────┐
                │         Gold Layer        │
                │  FactClaims               │
                │  FactPayments             │
                │  DimPolicy                │
                │  DimAdjuster              │
                │  DimDate                  │
                │  DimClaimStatus (semantic)│
                └──────────────────────────┘
```
## 3. Tech Stack

- **Python** — Orchestration, ingestion, and automated SQL execution  
- **SQLite** — Lightweight warehouse engine for local development  
- **SQL** — All transformations, modeling, and data quality checks  
- **Pandas** — CSV ingestion and preprocessing  
- **DB Browser for SQLite** — Visual inspection and validation  
- **Git & GitHub** — Version control and documentation  

## 4. Repo Structure 
```text
etl-lakehouse-insurance-analytics/
│
├── bronze/                     # Raw CSVs (claims, payments)
│   ├── claims_raw.csv
│   └── payments_raw.csv
│
├── silver/                     # Cleaned staging tables
│   ├── stg_FactClaims.sql
│   └── stg_FactPayments.sql
│
├── gold/                       # Star schema tables
│   ├── FactClaims.sql
│   ├── FactPayments.sql
│   ├── DimPolicy.sql
│   ├── DimAdjuster.sql
│   ├── DimDate.sql
│   └── DimClaimStatus.sql
│
├── python/                     # Python orchestration scripts
│   ├── ingest.py
│   ├── transform.py
│   └── utils.py
│
├── quality/                    # Data quality checks
│   ├── dq_uniqueness.sql
│   ├── dq_nulls.sql
│   └── dq_referential_integrity.sql
│
├── README.md
└── requirements.txt
```

## 5. How to Run the Pipeline

### **Install dependencies**
```bash
pip install -r requirements.txt
```
### **Run Bronze Ingestion**
```bash
python python/ingest.py
```
### **Run Silver transformations**
```bash
python python/transform.py --layer silver
```
### **Build the Gold layer**
```bash
python python/transform.py --layer gold
```
### **Validate data quality**
```bash
python python/transform.py --check-quality
```

## 6. Data Quality Framework

This project includes a lightweight but realistic data quality framework inspired by modern analytics engineering practices.

Checks Implemented

### **Uniqueness:**

- claim_id in FactClaims

- payment_id in FactPayments

- Surrogate keys in all dimensions

### **Null Handling:**

- Required fields validated (dates, amounts, policy_id)

- Optional fields allowed but flagged

### **Referential Integrity:**

- Payments must map to valid claims

- Claims must map to valid policies

- Adjusters must exist in DimAdjuster

### **Type Enforcement:**

- Dates cast to ISO format

- Amounts cast to numeric

- Status values validated against DimClaimStatus

All checks run automatically during the Silver → Gold transition.

## 7. Business Questions Supported

This warehouse is designed to answer real insurance analytics questions, including:

### **Claim Lifecycle**

- How long do claims take from open → closed?

- Which adjusters handle the fastest or slowest claims?

### **Payment Behavior**

- What is the average payment amount by claim type?

- Are there patterns in payment timing or leakage?

### **Policy Performance**

- Which policies generate the highest claim costs?

- What is the distribution of claims by policy type?

### **Operational Insights**

- Adjuster workload distribution

- Claims per month, quarter, or year

- Status transitions over time

These questions map directly to the Gold layer tables.

## 8. Example SQL Queries

Total claim cost by policy
```sql
SELECT 
    p.policy_id,
    SUM(f.amount_paid) AS total_paid
FROM FactPayments f
JOIN FactClaims c ON f.claim_id = c.claim_id
JOIN DimPolicy p ON c.policy_id = p.policy_id
GROUP BY p.policy_id;
```
Average lifecycle duration
```sql
SELECT 
    AVG(julianday(closed_date) - julianday(opened_date)) AS avg_days_open
FROM FactClaims
WHERE closed_date IS NOT NULL;
```
Payments by adjuster
```sql
SELECT 
    a.adjuster_name,
    COUNT(*) AS num_payments,
    SUM(f.amount_paid) AS total_paid
FROM FactPayments f
JOIN FactClaims c ON f.claim_id = c.claim_id
JOIN DimAdjuster a ON c.adjuster_id = a.adjuster_id
GROUP BY a.adjuster_name;
```
## 9. Future Enhancements

- Add dbt‑style documentation and lineage

- Introduce Great Expectations for richer data quality

- Add incremental loading logic

- Add dashboards (Power BI or Tableau)

- Expand semantic layers (claim severity, fraud indicators)

- Add unit tests for SQL transformations

---
