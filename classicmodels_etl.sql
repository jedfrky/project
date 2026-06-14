-- ============================================================
-- ETL Script: classicmodels → classicmodels_dw
-- Extract, Transform, Load
-- Run AFTER both databases exist:
--   1. classicmodels (source)
--   2. classicmodels_dw (destination)
-- ============================================================

USE classicmodels_dw;

-- ============================================================
-- STEP 1: LOAD dim_customer
-- Extract from: classicmodels.customers
-- ============================================================
INSERT INTO classicmodels_dw.dim_customer (
    customerNumber,
    customerName,
    contactFirstName,
    contactLastName,
    city,
    state,
    country,
    creditLimit
)
SELECT
    customerNumber,
    customerName,
    contactFirstName,
    contactLastName,
    city,
    state,
    country,
    creditLimit
FROM classicmodels.customers;

-- ============================================================
-- STEP 2: LOAD dim_product
-- Extract from: classicmodels.products
-- ============================================================
INSERT INTO classicmodels_dw.dim_product (
    productCode,
    productName,
    productLine,
    productScale,
    productVendor,
    buyPrice,
    MSRP
)
SELECT
    productCode,
    productName,
    productLine,
    productScale,
    productVendor,
    buyPrice,
    MSRP
FROM classicmodels.products;

-- ============================================================
-- STEP 3: LOAD dim_date
-- Extract from: classicmodels.orders
-- Transform: break orderDate into day, month, quarter, year
-- ============================================================
INSERT INTO classicmodels_dw.dim_date (
    dateKey,
    fullDate,
    dayOfMonth,
    monthNum,
    monthName,
    quarter,
    year
)
SELECT DISTINCT
    DATE_FORMAT(orderDate, '%Y%m%d')     AS dateKey,
    orderDate                            AS fullDate,
    DAY(orderDate)                       AS dayOfMonth,
    MONTH(orderDate)                     AS monthNum,
    MONTHNAME(orderDate)                 AS monthName,
    QUARTER(orderDate)                   AS quarter,
    YEAR(orderDate)                      AS year
FROM classicmodels.orders
ORDER BY orderDate;

-- ============================================================
-- STEP 4: LOAD dim_employee
-- Extract from: classicmodels.employees
-- ============================================================
INSERT INTO classicmodels_dw.dim_employee (
    employeeNumber,
    firstName,
    lastName,
    jobTitle,
    email,
    officeCode
)
SELECT
    employeeNumber,
    firstName,
    lastName,
    jobTitle,
    email,
    officeCode
FROM classicmodels.employees;

-- ============================================================
-- STEP 5: LOAD dim_office
-- Extract from: classicmodels.offices
-- ============================================================
INSERT INTO classicmodels_dw.dim_office (
    officeCode,
    city,
    country,
    territory
)
SELECT
    officeCode,
    city,
    country,
    territory
FROM classicmodels.offices;

-- ============================================================
-- STEP 6: LOAD fact_sales
-- Extract from: classicmodels.orders + orderdetails + customers
-- Transform: join tables, calculate totalSales, look up keys
-- ============================================================
INSERT INTO classicmodels_dw.fact_sales (
    orderNumber,
    orderLineNumber,
    productKey,
    customerKey,
    dateKey,
    employeeKey,
    officeKey,
    quantityOrdered,
    priceEach,
    totalSales,
    orderStatus
)
SELECT
    o.orderNumber,
    od.orderLineNumber,

    dp.productKey,
    dc.customerKey,
    DATE_FORMAT(o.orderDate, '%Y%m%d')   AS dateKey,
    de.employeeKey,
    dof.officeKey,

    od.quantityOrdered,
    od.priceEach,
    od.quantityOrdered * od.priceEach    AS totalSales,
    o.status                             AS orderStatus

FROM classicmodels.orders o

-- get order line details
INNER JOIN classicmodels.orderdetails od
    ON o.orderNumber = od.orderNumber

-- get customer info → look up customerKey in dim_customer
INNER JOIN classicmodels.customers c
    ON o.customerNumber = c.customerNumber
INNER JOIN classicmodels_dw.dim_customer dc
    ON c.customerNumber = dc.customerNumber

-- look up productKey in dim_product
INNER JOIN classicmodels_dw.dim_product dp
    ON od.productCode = dp.productCode

-- get sales rep from customer → look up employeeKey
INNER JOIN classicmodels.employees e
    ON c.salesRepEmployeeNumber = e.employeeNumber
INNER JOIN classicmodels_dw.dim_employee de
    ON e.employeeNumber = de.employeeNumber

-- get office from employee → look up officeKey
INNER JOIN classicmodels.offices off2
    ON e.officeCode = off2.officeCode
INNER JOIN classicmodels_dw.dim_office dof
    ON off2.officeCode = dof.officeCode;

-- ============================================================
-- VERIFICATION: check row counts after ETL
-- ============================================================
SELECT 'dim_customer' AS table_name, COUNT(*) AS row_count FROM classicmodels_dw.dim_customer
UNION ALL
SELECT 'dim_product',  COUNT(*) FROM classicmodels_dw.dim_product
UNION ALL
SELECT 'dim_date',     COUNT(*) FROM classicmodels_dw.dim_date
UNION ALL
SELECT 'dim_employee', COUNT(*) FROM classicmodels_dw.dim_employee
UNION ALL
SELECT 'dim_office',   COUNT(*) FROM classicmodels_dw.dim_office
UNION ALL
SELECT 'fact_sales',   COUNT(*) FROM classicmodels_dw.fact_sales;

-- ============================================================
-- SAMPLE BUSINESS QUERIES on the new data warehouse
-- ============================================================

-- a. Which city is the best market for sales?
SELECT
    dc.city,
    dc.country,
    SUM(fs.totalSales)      AS total_sales,
    COUNT(fs.salesKey)      AS total_orders
FROM classicmodels_dw.fact_sales fs
INNER JOIN classicmodels_dw.dim_customer dc ON fs.customerKey = dc.customerKey
GROUP BY dc.city, dc.country
ORDER BY total_sales DESC;

-- b. Which product has the highest sales?
SELECT
    dp.productName,
    dp.productLine,
    SUM(fs.totalSales)      AS total_sales,
    SUM(fs.quantityOrdered) AS total_qty
FROM classicmodels_dw.fact_sales fs
INNER JOIN classicmodels_dw.dim_product dp ON fs.productKey = dp.productKey
GROUP BY dp.productName, dp.productLine
ORDER BY total_sales DESC;

-- c. Which office provides the best sales support?
SELECT
    dof.city                AS office_city,
    dof.territory,
    COUNT(fs.salesKey)      AS total_orders,
    SUM(fs.totalSales)      AS total_sales
FROM classicmodels_dw.fact_sales fs
INNER JOIN classicmodels_dw.dim_office dof ON fs.officeKey = dof.officeKey
GROUP BY dof.city, dof.territory
ORDER BY total_sales DESC;

-- d. (Extra) Which month/quarter has the most sales?
SELECT
    dd.year,
    dd.quarter,
    dd.monthName,
    SUM(fs.totalSales)      AS total_sales,
    COUNT(fs.salesKey)      AS total_orders
FROM classicmodels_dw.fact_sales fs
INNER JOIN classicmodels_dw.dim_date dd ON fs.dateKey = dd.dateKey
GROUP BY dd.year, dd.quarter, dd.monthName
ORDER BY dd.year, dd.quarter;

-- e. (Extra) Which sales rep closes the most orders?
SELECT
    de.firstName,
    de.lastName,
    de.jobTitle,
    COUNT(fs.salesKey)      AS total_orders,
    SUM(fs.totalSales)      AS total_sales
FROM classicmodels_dw.fact_sales fs
INNER JOIN classicmodels_dw.dim_employee de ON fs.employeeKey = de.employeeKey
GROUP BY de.employeeNumber, de.firstName, de.lastName, de.jobTitle
ORDER BY total_sales DESC;

