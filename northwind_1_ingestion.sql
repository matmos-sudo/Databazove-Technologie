\set ON_ERROR_STOP ON
\encoding UTF8

-- Vytvorenie databazy northwind_elt (ak este neexistuje) a pripojenie (pre psql)
SELECT 'CREATE DATABASE northwind_elt'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'northwind_elt')\gexec

\c northwind_elt

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.categories(
    categoryid INT,
    categoryname VARCHAR(50),
    description VARCHAR(255),
    _source_file_ TEXT DEFAULT 'categories.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.customers(
    customerid INT,
    customername VARCHAR(100),
    contactname VARCHAR(100),
    address VARCHAR(150),
    city VARCHAR(50),
    postalcode VARCHAR(20),
    country VARCHAR(50),
    _source_file_ TEXT DEFAULT 'customers.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.employees(
    employeeid INT,
    lastname VARCHAR(50),
    firstname VARCHAR(50),
    birthdate DATE,
    photo VARCHAR(50),
    notes TEXT,
    _source_file_ TEXT DEFAULT 'employees.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.suppliers(
    supplierid INT,
    suppliername VARCHAR(100),
    contactname VARCHAR(100),
    address VARCHAR(150),
    city VARCHAR(50),
    postalcode VARCHAR(20),
    country VARCHAR(50),
    phone VARCHAR(30),
    _source_file_ TEXT DEFAULT 'suppliers.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.shippers(
    shipperid INT,
    shippername VARCHAR(50),
    phone VARCHAR(30),
    _source_file_ TEXT DEFAULT 'shippers.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.products(
    productid INT,
    productname VARCHAR(100),
    supplierid INT,
    categoryid INT,
    unit VARCHAR(50),
    price NUMERIC(10, 2),
    _source_file_ TEXT DEFAULT 'products.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orders(
    orderid INT,
    customerid INT,
    employeeid INT,
    orderdate DATE,
    shipperid INT,
    _source_file_ TEXT DEFAULT 'orders.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orderdetails(
    orderdetailid INT,
    orderid INT,
    productid INT,
    quantity INT,
    _source_file_ TEXT DEFAULT 'orderdetails.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

BEGIN;

TRUNCATE bronze.categories,
bronze.customers,
bronze.employees,
bronze.suppliers,
bronze.shippers,
bronze.products,
bronze.orders,
bronze.orderdetails;

\COPY bronze.categories (categoryid, categoryname, description) FROM 'categories.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.customers (customerid, customername, contactname, address, city, postalcode, country) FROM 'customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.employees (employeeid, lastname, firstname, birthdate, photo, notes) FROM 'employees.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.suppliers (supplierid, suppliername, contactname, address, city, postalcode, country, phone) FROM 'suppliers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.shippers (shipperid, shippername, phone) FROM 'shippers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.products (productid, productname, supplierid, categoryid, unit, price) FROM 'products.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.orders (orderid, customerid, employeeid, orderdate, shipperid) FROM 'orders.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');
\COPY bronze.orderdetails (orderdetailid, orderid, productid, quantity) FROM 'orderdetails.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';');

COMMIT;
