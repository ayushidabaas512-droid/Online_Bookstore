-- Online Bookstore: PostgreSQL schema and analysis queries
-- Run this file with psql. It creates the database if it does not exist,
-- reconnects to it, and recreates the three project tables.
-- CSV files are imported separately; see README.md.

SELECT 'CREATE DATABASE onlinebookstore'
WHERE NOT EXISTS (
    SELECT 1 FROM pg_database WHERE datname = 'onlinebookstore'
) \gexec

\connect onlinebookstore

-- Drop the child table before its referenced parent tables.
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS customers;

CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(100),
    author VARCHAR(100),
    genre VARCHAR(100),
    published_year INT,
    price NUMERIC(10, 2) CHECK (price IS NULL OR price >= 0),
    stock INT CHECK (stock IS NULL OR stock >= 0)
);

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(100),
    city VARCHAR(50),
    country VARCHAR(150)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    book_id INT REFERENCES books(book_id),
    order_date DATE,
    quantity INT CHECK (quantity IS NULL OR quantity > 0),
    total_amount NUMERIC(10, 2) CHECK (total_amount IS NULL OR total_amount >= 0)
);

-- Import Books.csv, Customers.csv and Orders.csv before running the
-- analysis queries below. Example \copy commands are documented in README.md.

-- BASIC ANALYSIS

-- 1. Retrieve all books in the Fiction genre.
SELECT * FROM books WHERE genre = 'Fiction';

-- 2. Find books published after 1950.
SELECT * FROM books WHERE published_year > 1950;

-- 3. List customers from Canada.
SELECT * FROM customers WHERE country = 'Canada';

-- 4. Show orders placed during November 2023.
SELECT *
FROM orders
WHERE order_date >= DATE '2023-11-01'
  AND order_date < DATE '2023-12-01';

-- 5. Calculate the total stock recorded across all books.
SELECT SUM(stock) AS total_stock FROM books;

-- 6. Find the most expensive book.
SELECT * FROM books ORDER BY price DESC NULLS LAST LIMIT 1;

-- 7. Show order records containing more than one book.
SELECT * FROM orders WHERE quantity > 1;

-- 8. Retrieve orders with a total amount greater than 20.
SELECT * FROM orders WHERE total_amount > 20;

-- 9. List the distinct genres in the catalogue.
SELECT DISTINCT genre
FROM books
WHERE genre IS NOT NULL
ORDER BY genre;

-- 10. Find the book with the lowest recorded stock.
SELECT * FROM books ORDER BY stock ASC NULLS LAST LIMIT 1;

-- 11. Calculate the sum of recorded order amounts.
-- This is an order-value total, not verified accounting revenue.
SELECT SUM(total_amount) AS total_order_value FROM orders;

-- ADVANCED ANALYSIS

-- 1. Calculate the number of book units ordered in each genre.
SELECT b.genre, SUM(o.quantity) AS total_books_ordered
FROM orders AS o
JOIN books AS b ON b.book_id = o.book_id
GROUP BY b.genre
ORDER BY total_books_ordered DESC NULLS LAST;

-- 2. Find the average price of books in the Fantasy genre.
SELECT AVG(price) AS average_price
FROM books
WHERE genre = 'Fantasy';

-- 3. List customers who have placed at least two orders.
SELECT c.customer_id, c.name, COUNT(o.order_id) AS order_count
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
HAVING COUNT(o.order_id) >= 2
ORDER BY order_count DESC;

-- 4. Find the book appearing in the greatest number of order records.
SELECT b.book_id, b.title, COUNT(o.order_id) AS order_count
FROM orders AS o
JOIN books AS b ON b.book_id = o.book_id
GROUP BY b.book_id, b.title
ORDER BY order_count DESC, b.title
LIMIT 1;

-- 5. Show the three most expensive Fantasy books.
SELECT *
FROM books
WHERE genre = 'Fantasy'
ORDER BY price DESC NULLS LAST
LIMIT 3;

-- 6. Calculate the number of book units ordered for each author.
SELECT b.author, SUM(o.quantity) AS total_books_ordered
FROM orders AS o
JOIN books AS b ON b.book_id = o.book_id
GROUP BY b.author
ORDER BY total_books_ordered DESC NULLS LAST;

-- 7. Find cities containing customers whose cumulative order value
-- exceeds 30. Each customer's spend is aggregated across all their orders.
SELECT DISTINCT c.city
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.city
HAVING SUM(o.total_amount) > 30
ORDER BY c.city;

-- 8. Find the customer with the highest cumulative order value.
SELECT c.customer_id, c.name, SUM(o.total_amount) AS total_order_value
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_order_value DESC
LIMIT 1;

-- 9. Illustrative remaining-stock estimate.
-- This is meaningful only if books.stock represents opening stock before
-- the listed orders. If stock is already current stock, do not subtract again.
SELECT
    b.book_id,
    b.title,
    b.stock AS recorded_stock,
    COALESCE(SUM(o.quantity), 0) AS units_ordered,
    b.stock - COALESCE(SUM(o.quantity), 0) AS estimated_remaining_stock
FROM books AS b
LEFT JOIN orders AS o ON o.book_id = b.book_id
GROUP BY b.book_id, b.title, b.stock
ORDER BY b.book_id;
