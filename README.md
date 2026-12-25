# Warehouse Database in SQL Server

A small database that answers everyday warehouse questions: what do we have, where is it, what is running low, and which pallets has everyone forgotten?

> Learning project, built with AI assistance. All data is invented and has no connection to any employer.

## What the data shows

| Question | Answer |
|---|---|
| What is running low? | 6 of 8 products are below their minimum. Hand scanners are completely out of stock. |
| What do we ship most? | Shipping labels (3,165), then small boxes (727) and large boxes (335) |
| When is it busiest? | Between 21:00 and midnight: 44 of 76 movements |
| Which pallets were forgotten? | PAL-006 (59 days) and PAL-009 (50 days) |

The "today" in this project is 31 March 2026, the last day of the data.

## The five tables

```mermaid
erDiagram
    products  ||--o{ pallets   : "is on"
    locations ||--o| pallets   : "holds"
    pallets   ||--o{ movements : "has history"
    employees ||--o{ movements : "does"
```

The database protects itself: two pallets can't stand in one location, quantities can't go below zero, and a movement must belong to a real pallet and a real employee.

## Run it

You need SQL Server (the free Developer or Express edition) and SQL Server Management Studio.

**Note:** the first script deletes and creates again a database called `WarehouseDemo`. Use a test server.

Open the files in the `sql` folder and press **F5**, in this order:

| File | What it does |
|---|---|
| `01_create_tables.sql` | Creates the database and its 5 tables |
| `02_add_data.sql` | Adds 5 employees, 8 products, 15 locations, 12 pallets and 76 movements |
| `03_queries.sql` | Answers 12 questions |
| `04_checks.sql` | Checks the data. It should print "All checks passed." |

GitHub Actions also runs all four files on SQL Server 2022 after every change.

## What I practised

Primary and foreign keys, `CHECK` and `UNIQUE` rules, `JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, `NOT EXISTS`, a CTE, `RANK()` and a running total.

## What it doesn't do yet

- A pallet holds only one product
- It doesn't store which location a pallet came from
- The stock is saved in two places (`pallets` and `movements`), so query 12 checks that they agree
