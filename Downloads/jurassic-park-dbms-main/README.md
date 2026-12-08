# Jurassic World – Dinosaur Park Management System (DBMS project #4)

Start with **docs/REPORT.md** (description, ER diagram, tables, normalization to 3NF, how to run).

1. `mysql -u root -p < database/01_schema.sql` then `< database/02_sample_data.sql`
2. `cd app && npm install && DB_USER=root DB_PASSWORD=... npm start` → http://localhost:3000
3. Queries + real outputs: `docs/queries_output.md` (sources in `database/03_queries.sql`, `04_transaction_demo.sql`)
