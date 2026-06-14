-- ============================================================
-- classicmodels_dw — Data Warehouse Database
-- Star Schema: fact_sales + 5 dimension tables
-- ============================================================

DROP DATABASE IF EXISTS classicmodels_dw;
CREATE DATABASE classicmodels_dw CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE classicmodels_dw;

-- ============================================================
-- DIMENSION TABLE 1: dim_customer
-- Answers: Which city is the best market for sales?
-- ============================================================
CREATE TABLE dim_customer (
    customerKey        INT           NOT NULL AUTO_INCREMENT PRIMARY KEY,
    customerNumber     INT           NOT NULL,
    customerName       VARCHAR(50)   NOT NULL,
    contactFirstName   VARCHAR(50),
    contactLastName    VARCHAR(50),
    city               VARCHAR(50),
    state              VARCHAR(50),
    country            VARCHAR(50),
    creditLimit        DECIMAL(10,2)
);

-- ============================================================
-- DIMENSION TABLE 2: dim_product
-- Answers: Which product has the highest sales?
-- ============================================================
CREATE TABLE dim_product (
    productKey         INT           NOT NULL AUTO_INCREMENT PRIMARY KEY,
    productCode        VARCHAR(15)   NOT NULL,
    productName        VARCHAR(70)   NOT NULL,
    productLine        VARCHAR(50),
    productScale       VARCHAR(10),
    productVendor      VARCHAR(50),
    buyPrice           DECIMAL(10,2),
    MSRP               DECIMAL(10,2)
);

-- ============================================================
-- DIMENSION TABLE 3: dim_date
-- Answers: Which month/quarter has the most sales?
-- ============================================================
CREATE TABLE dim_date (
    dateKey            INT           NOT NULL PRIMARY KEY,
    fullDate           DATE          NOT NULL,
    dayOfMonth         INT,
    monthNum           INT,
    monthName          VARCHAR(15),
    quarter            INT,
    year               INT
);

-- ============================================================
-- DIMENSION TABLE 4: dim_employee
-- Answers: Which sales rep closes the most orders?
-- ============================================================
CREATE TABLE dim_employee (
    employeeKey        INT           NOT NULL AUTO_INCREMENT PRIMARY KEY,
    employeeNumber     INT           NOT NULL,
    firstName          VARCHAR(50),
    lastName           VARCHAR(50),
    jobTitle           VARCHAR(50),
    email              VARCHAR(100),
    officeCode         VARCHAR(10)
);

-- ============================================================
-- DIMENSION TABLE 5: dim_office
-- Answers: Which office provides the best sales support?
-- ============================================================
CREATE TABLE dim_office (
    officeKey          INT           NOT NULL AUTO_INCREMENT PRIMARY KEY,
    officeCode         VARCHAR(10)   NOT NULL,
    city               VARCHAR(50),
    country            VARCHAR(50),
    territory          VARCHAR(10)
);

-- ============================================================
-- FACT TABLE: fact_sales
-- Center of the star — holds all measurable numbers
-- ============================================================
CREATE TABLE fact_sales (
    salesKey           INT           NOT NULL AUTO_INCREMENT PRIMARY KEY,
    orderNumber        INT           NOT NULL,
    orderLineNumber    SMALLINT      NOT NULL,
    productKey         INT           NOT NULL,
    customerKey        INT           NOT NULL,
    dateKey            INT           NOT NULL,
    employeeKey        INT           NOT NULL,
    officeKey          INT           NOT NULL,
    quantityOrdered    INT,
    priceEach          DECIMAL(10,2),
    totalSales         DECIMAL(10,2),
    orderStatus        VARCHAR(15),

    CONSTRAINT fk_fs_product   FOREIGN KEY (productKey)  REFERENCES dim_product(productKey),
    CONSTRAINT fk_fs_customer  FOREIGN KEY (customerKey) REFERENCES dim_customer(customerKey),
    CONSTRAINT fk_fs_date      FOREIGN KEY (dateKey)     REFERENCES dim_date(dateKey),
    CONSTRAINT fk_fs_employee  FOREIGN KEY (employeeKey) REFERENCES dim_employee(employeeKey),
    CONSTRAINT fk_fs_office    FOREIGN KEY (officeKey)   REFERENCES dim_office(officeKey)
);

-- ============================================================
-- Verify tables were created
-- ============================================================
-- SHOW TABLES;

