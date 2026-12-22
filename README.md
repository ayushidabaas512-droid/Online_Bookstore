# Online Bookstore — SQL Analysis

A PostgreSQL practice project for exploring a fictional online bookstore dataset with relational tables and business-oriented SQL queries.

## Project overview

This project uses three related datasets:

- **Books** — book titles, authors, genres, publication years, prices and stock.
- **Customers** — customer names, contact fields, cities and countries.
- **Orders** — order dates, customers, books, quantities and order amounts.

The SQL script creates the database schema and contains beginner-to-intermediate analysis queries using filtering, sorting, aggregation, joins and grouping.

> **Dataset note:** The CSV files are included as project practice data. Do not treat names or contact details as verified real customer records. Replace or anonymise any data before using this project in a real business context.

## Repository structure

| File | Purpose |
|---|---|
| \`Books.csv\` | Book catalogue sample data |
| \`Customers.csv\` | Customer sample data |
| \`Orders.csv\` | Order sample data |
| \`online_bookstore.sql\` | PostgreSQL database schema and analysis queries |

## Tech stack

- PostgreSQL
- SQL
- CSV datasets
- Git and GitHub

## Database schema

\`\`\`text
Books
-----
Book_ID (PK)
Title
Author
Genre
Published_Year
Price
Stock

Customers
---------
Customer_ID (PK)
Name
Email
Phone
City
Country

Orders
------
Order_ID (PK)
Customer_ID (FK -> Customers.Customer_ID)
Book_ID (FK -> Books.Book_ID)
Order_Date
Quantity
Total_Amount
\`\`\`

## How to run

### 1. Install PostgreSQL

Install PostgreSQL and open the SQL Shell (\`psql\`) or another PostgreSQL client.

### 2. Create the schema

Run \`online_bookstore.sql\` in \`psql\`. The script uses the PostgreSQL-specific \`\\c\` command, so run it in \`psql\` rather than a generic SQL editor that does not support psql meta-commands.

**Important:** The current SQL script creates the tables but does not import the CSV files automatically. Load the CSV data into the matching tables before running the analysis queries.

### 3. Import the CSV files

After the tables have been created, use PostgreSQL's \`\\copy\` command from the directory containing the CSV files:

\`\`\`sql
\\copy Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock)
FROM 'Books.csv' WITH (FORMAT csv, HEADER true);

\\copy Customers(Customer_ID, Name, Email, Phone, City, Country)
FROM 'Customers.csv' WITH (FORMAT csv, HEADER true);

\\copy Orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount)
FROM 'Orders.csv' WITH (FORMAT csv, HEADER true, DATEFORMAT 'MDY');
\`\`\`

If your files are stored elsewhere, replace the file paths with the correct local paths. Run the import commands only once on a freshly created schema to avoid duplicate primary-key values.

### 4. Run the analysis queries

Execute the query sections in \`online_bookstore.sql\` after loading the data. The script includes examples such as:

- Filtering books by genre and publication year.
- Finding customers by country.
- Reviewing orders within a date range.
- Calculating total stock and order amounts.
- Identifying the most expensive and most frequently ordered books.
- Summarising books sold by genre and author.
- Finding customers with multiple orders.

## Skills demonstrated

- Relational database design and primary/foreign keys
- SELECT, WHERE, DISTINCT and ORDER BY
- Aggregate functions: SUM, AVG and COUNT
- GROUP BY and HAVING
- INNER JOIN and LEFT JOIN
- NULL handling with COALESCE
- Translating business questions into SQL queries

## Current limitations and next improvements

This is a learning project, not a production bookstore system. Before treating the results as business metrics, validate the dataset and business definitions. In particular, clarify whether \`Books.Stock\` represents opening stock or current stock before calculating remaining inventory, and aggregate customer spending by customer/city when answering total-spend questions.

Potential next steps:

1. Add a data dictionary and documented assumptions.
2. Validate row counts, nulls, duplicate IDs and foreign-key relationships.
3. Separate schema creation, data loading and analysis queries into dedicated SQL files.
4. Add query result screenshots and explain the business insight from each result.
5. Add reproducible checks or tests for important query outputs.

## Author

**Ayushi Dabaas**

This repository is a portfolio learning project demonstrating SQL and relational database fundamentals.
