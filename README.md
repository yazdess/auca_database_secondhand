# Second Hand Marketplace

A relational database project for a second-hand marketplace where users can publish listings, buy and sell used items, save listings to favorites, make payments, and leave reviews.

**Databases final project · Aktan Asankulov · ID 13197**

- Oracle 19+ is also required. [ORACLE PROGRESS](my_oracleProgress.pdf)

## ER Diagram

The Entity Relationship Diagram illustrates the database tables, their attributes, and the relationships between them.

![Entity Relationship Diagram](ERDiagram.png)


## Repository Structure

The repository is organized by project functionality:

```text
.
├── backup/
│   ├── backup.sh
│   └── restore_test.sh
│
├── db/
│   ├── docs/
│   │   ├── performance.md
│   │   ├── performance_output.txt
│   │   ├── transactions.md
│   │   └── transactions_output.txt
│   │
│   ├── data_operations.sql
│   ├── indexes.sql
│   ├── queries_advanced.sql
│   ├── queries_basic.sql
│   ├── schema.sql
│   ├── seed.sql
│   └── transactions.sql
│
├── imp_exp/
│   ├── import_export.sql
│   ├── new_cities.csv
│   └── new_listings.csv
│
├── ERDiagram.png
├── README.md
└── my_oracleProgress.pdf
```

The repository also contains several additional files with numeric names. They are not described here because their purpose is to create folders.

### Main directories and files

| Path | Purpose |
|---|---|
| `backup/` | Database backup and restore test scripts |
| `db/` | Database schema, sample data, SQL operations, queries, transactions, and indexes |
| `db/docs/` | Documentation and saved output related to transactions and performance |
| `imp_exp/` | SQL commands and CSV files for importing and exporting data |
| `ERDiagram.png` | Entity Relationship Diagram of the database |
| `my_oracleProgress.pdf` | Additional project/course document |

---

## Database Design

### Main entities

| Entity | Purpose |
|---|---|
| `users` | Stores user account information |
| `user_profiles` | Stores additional profile information |
| `cities` | Stores city reference data |
| `categories` | Stores listing categories and their hierarchy |
| `conditions` | Stores the condition of an item |
| `listings` | Stores items published for sale |
| `listing_images` | Stores image references for listings |
| `favorites` | Connects users with their saved listings |
| `orders` | Stores purchase orders |
| `order_items` | Stores the listings included in each order |
| `payments` | Stores payment information |
| `reviews` | Stores buyer reviews of sellers |

### Relationships

The database includes several types of relationships:

| Relationship | Type | Implementation |
|---|---|---|
| Users — User profiles | One-to-one | `user_profiles.user_id` is a primary key and foreign key |
| Users — Listings | One-to-many | `listings.seller_id` |
| Categories — Listings | One-to-many | `listings.category_id` |
| Categories — Categories | Self-reference | `parent_category_id` |
| Cities — Users | One-to-many | `users.city_id` |
| Conditions — Listings | One-to-many | `listings.condition_id` |
| Listings — Listing images | One-to-many | `listing_images.listing_id` |
| Users — Listings (favorites) | Many-to-many | `favorites` |
| Orders — Listings | Many-to-many | `order_items` |
| Orders — Payments | One-to-many | `payments.order_id` |
| Orders — Reviews | One-to-one | `reviews.order_id` is unique |

### Normalization

The database design follows the main normalization principles:

- **First Normal Form (1NF):** Each column contains a single value. Listing images are stored in a separate `listing_images` table instead of keeping several image URLs in one field.
- **Second Normal Form (2NF):** Tables with composite primary keys, such as `favorites` and `order_items`, do not contain non-key attributes that depend only on part of the key.
- **Third Normal Form (3NF):** Repeated reference information is separated into tables such as `cities`, `conditions`, and `categories`.

The `price_at_purchase` field in `order_items` is intentionally retained. A listing's current price can change, but an order must preserve the price at which the item was purchased.

---

## Database Implementation

The SQL scripts are located in the `db/` directory.

| File | Description |
|---|---|
| `schema.sql` | Creates the database tables, relationships, keys, and constraints |
| `seed.sql` | Inserts initial sample data |
| `data_operations.sql` | Demonstrates data manipulation operations |
| `queries_basic.sql` | Contains basic SQL queries |
| `queries_advanced.sql` | Contains advanced SQL queries |
| `transactions.sql` | Demonstrates database transactions |
| `indexes.sql` | Creates indexes and supports performance testing |

### Data operations

The `db/data_operations.sql` file demonstrates basic data manipulation:

- `INSERT` — adding records;
- `UPDATE` — modifying existing records;
- `DELETE` — removing records.

These operations are used to demonstrate how marketplace data can be managed.
---

## SQL Queries

The project includes basic and advanced queries for retrieving and analyzing marketplace data.

### Basic queries

The `db/queries_basic.sql` file covers tasks such as:

| № | Query task | SQL concepts |
|---|---|---|
| 1 | Retrieve the latest active listings | `WHERE`, `ORDER BY`, `LIMIT` |
| 2 | Search listings by a word in the title | `ILIKE` |
| 3 | Find listings within a price range | `BETWEEN` |
| 4 | Display listings with their category names | `JOIN` |
| 5 | Display sellers and their cities | Multiple `JOIN` operations |
| 6 | Find users who have not published listings | `LEFT JOIN`, `IS NULL` |
| 7 | Display a user's favorite listings | `JOIN` |
| 8 | Count listings in each category | `COUNT`, `GROUP BY` |
| 9 | Find the most expensive active listings | `ORDER BY`, `LIMIT` |

### Advanced queries

The `db/queries_advanced.sql` file demonstrates more complex SQL features:

| № | Query task | SQL concepts |
|---|---|---|
| 1 | Calculate the average listing price by category | `AVG`, `GROUP BY`, `HAVING` |
| 2 | Find listings priced above their category average | Subqueries or CTE |
| 3 | Calculate seller ratings | `JOIN`, `AVG`, `COUNT` |
| 4 | Find users who both buy and sell | `INTERSECT` |
| 5 | Find sellers without completed sales | `EXCEPT` or `NOT EXISTS` |
| 6 | Calculate cumulative sales over time | `SUM() OVER` |
| 7 | Sort listings according to their status | `ORDER BY CASE` |

---

## Transactions and ACID

The transaction examples are located in `db/transactions.sql`.

The main example is the purchase of a marketplace listing. A purchase involves several related operations:

1. Creating an order.
2. Adding the purchased listing to the order.
3. Updating the listing status to `sold`.
4. Recording the payment.

These operations should succeed together or be rolled back together.

The project demonstrates transaction commands and concepts such as:

| Feature | Purpose |
|---|---|
| `BEGIN` | Starts a transaction |
| `COMMIT` | Saves transaction changes |
| `ROLLBACK` | Cancels transaction changes |
| `SAVEPOINT` | Creates a point to which part of a transaction can be rolled back |
| `SELECT ... FOR UPDATE` | Locks a listing row during a purchase |
| Isolation levels | Control how concurrent transactions interact |

The transaction documentation and saved execution output are in:

- [transactions report](transactions.md)

- [transactions output](transactions_output.txt)

---

## Indexes and Performance

Indexes are used to improve the performance of database queries.

The `db/indexes.sql` file contains the index-related SQL operations and performance tests. The project uses `EXPLAIN ANALYZE` to inspect query execution plans and compare query performance.

The performance documentation and saved output are in:

- [performance report](performance.md)

- [performance output](performance_output.txt)

The performance analysis focuses on comparing query execution before and after indexes are created.

---

## Data Import and Export

The `imp_exp/` directory contains the SQL script and CSV files used for import and export operations.

| File | Description |
|---|---|
| `import_export.sql` | SQL commands for importing and exporting data |
| `new_cities.csv` | CSV data containing new city records |
| `new_listings.csv` | CSV data containing new listing records |

The import/export part demonstrates working with external CSV data and transferring records between files and PostgreSQL.

---

## Backup and Restore

The `backup/` directory contains scripts for database backup and restore testing.

| File | Description |
|---|---|
| `backup.sh` | Creates a database backup |
| `restore_test.sh` | Tests restoring a backup into a separate database |

The project uses PostgreSQL backup utilities such as `pg_dump` and `pg_restore`.

A typical manual backup command is:

```bash
pg_dump -d marketplace -Fc -f marketplace_backup.dump
```

To inspect the backup archive:

```bash
pg_restore --list marketplace_backup.dump
```

To restore it into a test database:

```bash
createdb marketplace_restore_test
pg_restore -d marketplace_restore_test marketplace_backup.dump
```

The restore test should be performed on a separate database so that the original `marketplace` database is not overwritten.

A backup is useful only if it can be restored successfully. For this reason, the repository includes a separate restore test script.

---

## Course Topics Covered

The project brings together the main PostgreSQL and relational database topics studied during the course.

| № | Topic | Project implementation |
|---|---|---|
| 1 | Introduction to Relational Databases | Project overview and database choice |
| 2 | Installing PostgreSQL and pgAdmin | Installation and local PostgreSQL setup |
| 3 | Basic psql Commands | Database and table inspection commands |
| 4 | First SQL Query | Basic queries |
| 5 | Databases Overview | `marketplace` database |
| 6 | Tables, Data Types and Constraints | `schema.sql` |
| 7 | Primary Keys | Primary and composite keys |
| 8 | Foreign Keys and Relationships | Foreign keys and table relationships |
| 9 | Database Design Basics | ER diagram and normalization |
| 10 | Viewing Database and Table Structure | `\dt`, `\d`, ER diagram |
| 11 | Basic Data Operations | `seed.sql`, `data_operations.sql` |
| 12 | Querying Data | Basic and advanced queries |
| 13 | Aggregate Functions | `COUNT`, `SUM`, `AVG`, `GROUP BY`, `HAVING` |
| 14 | Joining Tables | Different types of joins |
| 15 | Advanced Querying | CTEs, subqueries, window functions, indexes |
| 16 | Transactions and ACID | `transactions.sql` |
| 17 | Data Import/Export and Backup | `imp_exp/` and `backup/` |

---

## How to Run the Project

The following is the general order for setting up the database and exploring the project.

### Requirements

- PostgreSQL
- `psql` command-line client
- A terminal
- Optional: pgAdmin for graphical database management

### Setup

Clone the repository and open its directory:

```bash
git clone <repository-url>
cd <repository-directory>
```

Create the database:

```bash
createdb marketplace
```

Connect to PostgreSQL:

```bash
psql marketplace
```

Run the SQL scripts in the following order:

```sql
\i db/schema.sql
\i db/seed.sql
\i db/data_operations.sql
\i db/queries_basic.sql
\i db/queries_advanced.sql
\i db/transactions.sql
\i db/indexes.sql
```

Import/export operations are demonstrated separately:

```sql
\i imp_exp/import_export.sql
```

Backup and restore scripts are run from the terminal, not from inside the `psql` prompt:

```bash
bash backup/backup.sh
bash backup/restore_test.sh
```
---
