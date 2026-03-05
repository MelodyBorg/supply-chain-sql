# 🌍 Global Supply Chain Intelligence System

A production-style PostgreSQL project simulating international business 
operations across 15 countries, 15 suppliers, and 22 shipments.

Built as a full end-to-end SQL portfolio project covering schema design, 
seed data, business intelligence queries, and advanced SQL techniques.

---

## 📁 Project Structure
- `01_schema/` — Table definitions with constraints & foreign keys
- `02_seed_data/` — Realistic seed data across 7 tables
- `03_queries/` — 10 business intelligence queries
- `04_advanced/` — Views, stored procedures, recursive CTEs
- `supply_chain_db.sql` — Full database dump (import & run instantly)

---

## 🗂️ Database Schema

7 fully normalized tables:

| Table | Description |
|---|---|
| `countries` | 15 countries across 3 regions with currency codes |
| `suppliers` | 15 global suppliers with Gold/Silver/Bronze tiers |
| `products` | 15 product types across 5 categories |
| `warehouses` | 15 warehouses mapped to countries with capacity |
| `exchange_rates` | Quarterly FX rates for 8 currencies through 2024 |
| `contracts` | Supplier agreements with pricing & status |
| `shipments` | 22 shipments with delivery tracking & costs |

---

## 🔍 Business Questions Answered

1. Which suppliers have shipped the most value?
2. Which shipments need urgent attention right now?
3. How much are we spending per global region?
4. How do suppliers rank within their reliability tier?
5. Are we overspending vs contracted prices?
6. What did shipments cost in local currency?
7. Which contracts are above company average spend?
8. Which warehouses are approaching capacity?
9. How has spend trended month over month?
10. What is each supplier's overall performance score?

---

## 💡 SQL Concepts Demonstrated

- Multi-table JOINs (up to 4 tables)
- Aggregations with GROUP BY & HAVING
- Window functions — RANK(), LAG()
- Common Table Expressions (CTEs)
- Chained & recursive CTEs
- Stored procedures with plpgsql
- Views for reusable reporting layers
- Conditional aggregation with CASE
- Date arithmetic & DATE_TRUNC
- Currency conversion & NULL handling
- DISTINCT ON for latest-record queries
- Type casting & REPEAT for tree visualization

---

## 🚀 How To Run

1. Install [PostgreSQL](https://postgresapp.com) and [psql](https://www.postgresql.org)
2. In Terminal:
```bash
