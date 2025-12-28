# Home Credit Risk Analytics – dbt Feature Engineering Project

## Tools and Environment

This project was developed using:
- PostgreSQL as the analytical database
- dbt (PostgreSQL adapter) for data modeling, testing, and documentation
- Visual Studio Code as the development environment
- psql for direct database inspection and validation

![dbt_docs](images/dbt_docs.png)

## Project Objective

The objective of this project is to transform raw Home Credit data into a **client-level analytical dataset** that can be used for credit risk analysis and, in a future repository, machine learning modeling.

This project focuses on:
- understanding raw credit data semantics
- enforcing data contracts and integrity using dbt tests
- engineering behavioral and exposure-based risk features
- producing a single, well-defined fact table at client grain

The scope intentionally stops at **feature preparation**. 

---

## Project Context

At the start of the project, all raw tables were ingested into PostgreSQL with
every column stored as `TEXT`. This meant that no assumptions could be made
about data types, numerical validity, or date semantics.

Before any analysis or feature engineering could begin, each column had to be:
- inspected and understood using the official Home Credit documentation
- explicitly cast to the correct data type
- checked for sentinel values and invalid records
- standardized for consistent throughout the following layers

---

## Data Sources

The project uses three raw tables:

- `application_train`  
  Loan application data and client demographic information

- `installments_payments`  
  Historical repayment behavior at installment level

- `bureau`  
  External credit bureau records linked to applicants

In addition, the file `HomeCredit_columns_description.csv` was used extensively to:
- understand column semantics
- identify sentinel values
- distinguish informational fields from modeling noise

No assumptions were made about columns without first consulting this documentation.

---

## Column Selection Strategy (Application Data)

The `application_train` table contains **over 120 columns**. Not all are useful or safe for modeling.

The selection process followed these principles:

1. **Semantic clarity**  
   Columns were included only if their meaning was clearly defined in the documentation.

2. **Predictive relevance**  
   Preference was given to:
   - income
   - credit amount
   - annuity
   - employment and age indicators
   - observable social and regional risk indicators

3. **Avoidance of leakage and noise**
   - Columns that gave straightforward information regardling the risk we want to model/predict were avoided.

4. **Derivation over raw usage**
   Several raw columns were transformed into more interpretable features:
   - age in years from days
   - ratio-based indicators (credit-to-income, annuity-to-income)

The goal was not to maximize column count, but to maximize **signal quality**.

---

## Staging Layer: Cleaning and Understanding the Data

In the staging layer, the goal was to clean the raw tables without changing their structure:
- fix data types
- make category values consistent
- add basic helper columns
- keep one row per original record

---

## Data Quality Issues Discovered via dbt Tests

### Installments Payments

When a relationship test was added enforcing:
installments_payments.sk_id_curr → application_train.sk_id_curr


**Over 2 million rows failed the test.**

This revealed that:
- many installment records correspond to credits not present in the application sample
- transactional tables may contain broader historical data than the modeling population

These rows were not forcibly joined or filtered in staging.  
Instead, the inconsistency was **explicitly documented and respected**, and aggregation logic was designed accordingly.

---

### Bureau Data

A similar relationship test on the bureau table revealed:

- ~251,000 bureau records with no matching application

This confirmed that:
- credit bureau history can exist independently of the current loan sample
- strict inner joins at raw level would silently discard valid information

These findings directly informed later modeling decisions.

---

## Intermediate Layer: Feature Engineering Without Labels

The intermediate layer (`int_`) aggregates transactional data into **client-level behavioral features**, without joining to the application table.

This separation is intentional.

### Installment Risk Features

From installment-level data, features such as:
- average days overdue
- maximum days overdue
- percentage of late installments
- payment ratios
- zero-payment counts

were engineered to capture **repayment behavior**, not outcomes.

### Bureau Risk Features

From bureau data, features such as:
- total credit exposure
- outstanding debt
- overdue credit counts
- active vs closed credits
- debt-to-credit ratios

were constructed to reflect **external financial pressure**.

At this stage:
- no labels are introduced
- no application data is joined
- features remain reusable and auditable

---

## Why Some Records Do Not Join

A key design decision was to **not force completeness**.

Not every client:
- has installment history
- has bureau records
- has clean joins across all datasets

Rather than excluding such clients, the final model allows nulls where information is genuinely unavailable.

---

## Mart Layer: Client-Level Fact Table

![mart](images/dbt.png)

### `fct_credit_risk`

This table represents the **final analytical output** of the project.

Grain:
- one row per client (`sk_id_curr`)

Contents:
- cleaned application attributes
- aggregated installment behavior features
- aggregated bureau exposure features

---

## Summary
This project demonstrates disciplined data modeling, explicit handling of data quality issues, and a decent knowledge of the domain. It is intended as a foundation, not a final model.
The output of this project (`fct_credit_risk`) is designed to be consumed by a separate machine learning repository.

---

## Documentation and Lineage

### dbt Documentation
This project includes full dbt documentation.  
To explore the lineage and column-level details locally:

```bash
dbt docs generate
dbt docs serve
```
---
