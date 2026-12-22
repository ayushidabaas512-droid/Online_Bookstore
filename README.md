# Online Bookstore — PostgreSQL SQL Analysis

A PostgreSQL learning project using three related CSV datasets to practise relational database design and answer business-style questions with SQL.

## Project overview

The project contains three related tables:

- **Books** — title, author, genre, publication year, price and recorded stock.
- **Customers** — customer name, contact fields, city and country.
- **Orders** — order date, customer, book, quantity and order amount.

The SQL exercises cover filtering, sorting, joins, aggregation, grouping, HAVING, and NULL handling.

## Repository structure

| File | Purpose |
|---|---|
| \`Books.csv\` | Book catalogue dataset |
| \`Customers.csv\` | Customer dataset |
| \`Orders.csv\` | Order dataset |
| \`online_bookstore.sql\` | PostgreSQL database setup and analysis queries |

## Technology

- PostgreSQL
- SQL
- CSV datasets
- Git and GitHub

## Database relationships

- \`Books.book_id\` is the primary key of the Books table.
- \`Customers.customer_id\` is the primary key of the Customers table.
- \`Orders.customer_id\` references Customers.
- \`Orders.book_id\` references Books.

## How to run

### 1. Prerequisites

Install PostgreSQL and use its command-line client, \`psql\`.

### 2. Create the database and tables

From the repository directory, run:

\`\`\`bash
psql -U postgres -f online_bookstore.sql
\`\`\`

The script uses psql-specific commands (\`\\gexec\` and \`\\connect\`), so run it with \`psql\`, not as plain SQL in a generic query editor.

> **Important — table reset:** the current setup script drops and recreates the project tables. Running it again after importing data will delete the existing rows in those tables. Use it for a fresh setup only, and back up any data before rerunning it.

### 3. Import the CSV files

After the tables are created, connect to the \`onlinebookstore\` database and run these commands from the folder containing the CSV files. The date style below assumes the dates in Orders.csv use month/day/year format; change it if the source file uses another format.

\`\`\`sql
SET datestyle TO 'MDY';
\\copy books(book_id, title, author, genre, published_year, price, stock) FROM 'Books.csv' WITH (FORMAT csv, HEADER true);
\\copy customers(customer_id, name, email, phone, city, country) FROM 'Customers.csv' WITH (FORMAT csv, HEADER true);
\\copy orders(order_id, customer_id, book_id, order_date, quantity, total_amount) FROM 'Orders.csv' WITH (FORMAT csv, HEADER true);

-- Advance SERIAL sequences after importing explicit IDs.
SELECT setval(pg_get_serial_sequence('books', 'book_id'), COALESCE(MAX(book_id), 1), COUNT(*) > 0) FROM books;
SELECT setval(pg_get_serial_sequence('customers', 'customer_id'), COALESCE(MAX(customer_id), 1), COUNT(*) > 0) FROM customers;
SELECT setval(pg_get_serial_sequence('orders', 'order_id'), COALESCE(MAX(order_id), 1), COUNT(*) > 0) FROM orders;
\`\`\`

Change the file paths if the CSV files are stored elsewhere. Import into a newly created schema only; importing the same files again can cause duplicate primary-key errors.

### 4. Run the analysis

Execute the query sections in \`online_bookstore.sql\` after importing the CSV files. Examples include:

- Filtering books by genre and publication year.
- Finding customers by country.
- Reviewing orders in a date range.
- Summarising recorded stock and order values.
- Identifying expensive and frequently ordered books.
- Summarising units ordered by genre and author.
- Finding customers with multiple orders or higher cumulative order value.

## Skills demonstrated

- Relational database design and primary/foreign keys
- SELECT, WHERE, DISTINCT and ORDER BY
- SUM, AVG and COUNT
- GROUP BY and HAVING
- INNER JOIN and LEFT JOIN
- COALESCE and NULL handling
- Translating business questions into SQL queries

## Data assumptions and limitations

This is a learning project, not a production bookstore system. Validate the dataset and business definitions before treating any output as a business metric.

- Confirm that the CSV data is synthetic or appropriately anonymised before sharing it publicly. Do not expose real customer contact details.
- The stock estimate query assumes \`Books.stock\` is opening stock before the listed orders. If it is already current stock, subtracting orders again would be incorrect.
- The order-value total is a sum of the supplied \`total_amount\` field; it is not independently verified accounting revenue.
- Customer spend is aggregated across their orders for the city-spend analysis.

## Further improvements

1. Add a data dictionary and explicit dataset provenance.
2. Validate row counts, nulls, duplicate IDs and foreign-key relationships.
3. Separate schema creation, CSV loading and analysis queries into dedicated files.
4. Add verified query outputs and explain the business insight from each result.
5. Add reproducible checks for important query outputs.

## Author

**Ayushi Dabaas**

A portfolio learning project demonstrating SQL and relational database fundamentals.
