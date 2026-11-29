\set ON_ERROR_STOP ON

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.dim_customers(
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    postal_code VARCHAR(20),
    country VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_employees(
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    full_name VARCHAR(105) NOT NULL,
    birth_date DATE NOT NULL,
    photo VARCHAR(50),
    notes TEXT
);

CREATE TABLE IF NOT EXISTS gold.dim_products(
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit VARCHAR(50) NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    category_name VARCHAR(50) NOT NULL,
    category_description VARCHAR(255),
    supplier_name VARCHAR(100) NOT NULL,
    supplier_contact VARCHAR(100) NOT NULL,
    supplier_city VARCHAR(50) NOT NULL,
    supplier_country VARCHAR(50) NOT NULL,
    supplier_phone VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_shippers(
    shipper_id INT PRIMARY KEY,
    shipper_name VARCHAR(50) NOT NULL,
    phone VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_date(
    date_id INT PRIMARY KEY,
    order_date DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INT NOT NULL
);

-- Tabulka faktov predaja (detail poloziek objednavok)
CREATE TABLE IF NOT EXISTS gold.fact_sales(
    order_detail_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    customer_id INT NOT NULL REFERENCES gold.dim_customers(customer_id),
    employee_id INT NOT NULL REFERENCES gold.dim_employees(employee_id),
    product_id INT NOT NULL REFERENCES gold.dim_products(product_id),
    shipper_id INT NOT NULL REFERENCES gold.dim_shippers(shipper_id),
    date_id INT NOT NULL REFERENCES gold.dim_date(date_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    total_price NUMERIC(12, 2) NOT NULL CHECK (total_price >= 0), -- quantity * unit_price
    item_count INT NOT NULL -- pocet poloziek (1 na riadok pre SUM)
);

CREATE INDEX IF NOT EXISTS idx_fact_sales_order_id ON gold.fact_sales(order_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_customer_id ON gold.fact_sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_employee_id ON gold.fact_sales(employee_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_product_id ON gold.fact_sales(product_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_shipper_id ON gold.fact_sales(shipper_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_date_id ON gold.fact_sales(date_id);

BEGIN;

TRUNCATE gold.fact_sales,
gold.dim_customers,
gold.dim_employees,
gold.dim_products,
gold.dim_shippers,
gold.dim_date;

INSERT INTO gold.dim_customers(
    customer_id,
    customer_name,
    contact_name,
    address,
    city,
    postal_code,
    country
)
SELECT
    c.customer_id,
    c.customer_name,
    c.contact_name,
    c.address,
    c.city,
    c.postal_code,
    c.country
FROM silver.stg_customers c;

INSERT INTO gold.dim_employees(
    employee_id,
    first_name,
    last_name,
    full_name,
    birth_date,
    photo,
    notes
)
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.full_name,
    e.birth_date,
    e.photo,
    e.notes
FROM silver.stg_employees e;

INSERT INTO gold.dim_products(
    product_id,
    product_name,
    unit,
    unit_price,
    category_name,
    category_description,
    supplier_name,
    supplier_contact,
    supplier_city,
    supplier_country,
    supplier_phone
)
SELECT
    p.product_id,
    p.product_name,
    p.unit,
    p.price,
    c.category_name,
    c.description,
    s.supplier_name,
    s.contact_name,
    s.city,
    s.country,
    s.phone
FROM silver.stg_products p
LEFT JOIN silver.stg_categories c
    ON p.category_id = c.category_id
LEFT JOIN silver.stg_suppliers s
    ON p.supplier_id = s.supplier_id;

INSERT INTO gold.dim_shippers(
    shipper_id,
    shipper_name,
    phone
)
SELECT
    s.shipper_id,
    s.shipper_name,
    s.phone
FROM silver.stg_shippers s;

INSERT INTO gold.dim_date(
    date_id,
    order_date,
    day,
    month,
    year,
    day_of_week,
    day_name,
    week,
    month_name,
    quarter
)
SELECT
    TO_CHAR(d.order_date, 'YYYYMMDD')::INT AS date_id,
    d.order_date,
    EXTRACT(DAY FROM d.order_date)::INT AS day,
    EXTRACT(MONTH FROM d.order_date)::INT AS month,
    EXTRACT(YEAR FROM d.order_date)::INT AS year,
    EXTRACT(ISODOW FROM d.order_date)::INT AS day_of_week,
    TO_CHAR(d.order_date, 'FMDay') AS day_name,
    EXTRACT(WEEK FROM d.order_date)::INT AS week,
    TO_CHAR(d.order_date, 'FMMonth') AS month_name,
    EXTRACT(QUARTER FROM d.order_date)::INT AS quarter
FROM (
    SELECT DISTINCT order_date
    FROM silver.stg_orders
) d
ORDER BY d.order_date;

INSERT INTO gold.fact_sales(
    order_detail_id,
    order_id,
    customer_id,
    employee_id,
    product_id,
    shipper_id,
    date_id,
    quantity,
    unit_price,
    total_price,
    item_count
)
SELECT
    od.order_detail_id,
    o.order_id,
    c.customer_id,
    e.employee_id,
    p.product_id,
    s.shipper_id,
    d.date_id,
    od.quantity,
    p.unit_price,
    (od.quantity * p.unit_price)::NUMERIC(12, 2) AS total_price,
    1 AS item_count
FROM silver.stg_orderdetails od
JOIN silver.stg_orders o
    ON od.order_id = o.order_id
JOIN gold.dim_customers c
    ON o.customer_id = c.customer_id
JOIN gold.dim_employees e
    ON o.employee_id = e.employee_id
JOIN gold.dim_products p
    ON od.product_id = p.product_id
JOIN gold.dim_shippers s
    ON o.shipper_id = s.shipper_id
JOIN gold.dim_date d
    ON o.order_date = d.order_date;

COMMIT;
