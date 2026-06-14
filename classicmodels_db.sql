-- ============================================================
-- Classic Models MySQL Database
-- Generated from ERD diagram
-- ============================================================

DROP DATABASE IF EXISTS classicmodels;
CREATE DATABASE classicmodels CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE classicmodels;

-- ============================================================
-- TABLE: productlines
-- ============================================================
CREATE TABLE productlines (
    productLine       VARCHAR(50)   NOT NULL PRIMARY KEY,
    textDescription   VARCHAR(4000),
    htmlDescription   MEDIUMTEXT,
    image             MEDIUMBLOB
);

INSERT INTO productlines (productLine, textDescription, htmlDescription) VALUES
('Classic Cars',      'Authentic scale miniatures of classic automobiles from the 1950s and 1960s.',      '<p>Authentic scale miniatures of <strong>classic automobiles</strong> from the 1950s and 1960s.</p>'),
('Motorcycles',       'Precision scale models of the world\'s most famous motorcycles.',                   '<p>Precision scale models of the world\'s most famous motorcycles.</p>'),
('Planes',            'Detailed scale models of military and civilian aircraft.',                           '<p>Detailed scale models of military and civilian aircraft.</p>'),
('Ships',             'Scale models of famous ships and historical vessels.',                               '<p>Scale models of famous ships and historical vessels.</p>'),
('Trains',            'Model trains from legendary eras of railroading.',                                   '<p>Model trains from legendary eras of railroading.</p>'),
('Trucks and Buses',  'Scale replicas of trucks, buses, and commercial vehicles.',                         '<p>Scale replicas of trucks, buses, and commercial vehicles.</p>'),
('Vintage Cars',      'Authentic replicas of vintage automobiles from the early 1900s.',                   '<p>Authentic replicas of vintage automobiles from the early 1900s.</p>');


-- ============================================================
-- TABLE: offices
-- ============================================================
CREATE TABLE offices (
    officeCode   VARCHAR(10)  NOT NULL PRIMARY KEY,
    city         VARCHAR(50)  NOT NULL,
    phone        VARCHAR(50)  NOT NULL,
    addressLine1 VARCHAR(50)  NOT NULL,
    addressLine2 VARCHAR(50),
    state        VARCHAR(50),
    country      VARCHAR(50)  NOT NULL,
    postalCode   VARCHAR(15)  NOT NULL,
    territory    VARCHAR(10)  NOT NULL
);

INSERT INTO offices VALUES
('1', 'San Francisco', '+1 650 219 4782', '100 Market Street',   'Suite 300',     'CA', 'USA',       '94080', 'NA'),
('2', 'Boston',        '+1 215 837 0825', '1550 Court Place',    'Suite 102',     'MA', 'USA',       '02107', 'NA'),
('3', 'NYC',           '+1 212 555 3000', '523 East 53rd Street','apt. 5A',       'NY', 'USA',       '10022', 'NA'),
('4', 'Paris',         '+33 14 723 4404', '43 Rue Jouffroy',     NULL,            NULL, 'France',    '75017', 'EMEA'),
('5', 'Tokyo',         '+81 33 224 5000', '4-1 Kioicho',         NULL,            NULL, 'Japan',     '102-8578', 'Japan'),
('6', 'Sydney',        '+61 2 9264 2451', '5-11 Wentworth Avenue','Floor #2',     NULL, 'Australia', 'NSW 2010', 'APAC'),
('7', 'London',        '+44 20 7877 2041','25 Old Broad Street',  'Level 7',       NULL, 'UK',        'EC2N 1HQ','EMEA');


-- ============================================================
-- TABLE: employees
-- ============================================================
CREATE TABLE employees (
    employeeNumber INT          NOT NULL PRIMARY KEY,
    lastName       VARCHAR(50)  NOT NULL,
    firstName      VARCHAR(50)  NOT NULL,
    extension      VARCHAR(10)  NOT NULL,
    email          VARCHAR(100) NOT NULL,
    officeCode     VARCHAR(10)  NOT NULL,
    reportsTo      INT,
    jobTitle       VARCHAR(50)  NOT NULL,
    CONSTRAINT fk_emp_office    FOREIGN KEY (officeCode) REFERENCES offices(officeCode),
    CONSTRAINT fk_emp_reportsto FOREIGN KEY (reportsTo)  REFERENCES employees(employeeNumber)
);

INSERT INTO employees VALUES
(1002, 'Murphy',    'Diane',   'x5800', 'dmurphy@classicmodelcars.com',    '1', NULL, 'President'),
(1056, 'Patterson', 'Mary',    'x4611', 'mpatterso@classicmodelcars.com',  '1', 1002, 'VP Sales'),
(1076, 'Fixter',    'Andy',    'x9273', 'afixter@classicmodelcars.com',    '6', 1056, 'Sales Rep'),
(1088, 'Bow',       'Tom',     'x428',  'tbow@classicmodelcars.com',       '6', 1056, 'Sales Rep'),
(1102, 'Bondur',    'Gerard',  'x5408', 'gbondur@classicmodelcars.com',    '4', 1056, 'Sale Manager (EMEA)'),
(1143, 'Bow',       'Anthony','x5428', 'abow@classicmodelcars.com',       '1', 1056, 'Sales Rep'),
(1165, 'Jennings',  'Leslie',  'x3291', 'ljennings@classicmodelcars.com',  '1', 1143, 'Sales Rep'),
(1166, 'Thompson',  'Leslie',  'x4065', 'lthompson@classicmodelcars.com',  '1', 1143, 'Sales Rep'),
(1188, 'Fixter',    'Julie',   'x2173', 'jfixter@classicmodelcars.com',    '2', 1143, 'Sales Rep'),
(1216, 'Patterson', 'Steve',   'x4334', 'spatterson@classicmodelcars.com', '2', 1143, 'Sales Rep'),
(1286, 'Tseng',     'Foon Yue','x2248', 'ftseng@classicmodelcars.com',     '3', 1143, 'Sales Rep'),
(1323, 'Vanauf',    'George',  'x4102', 'gvanauf@classicmodelcars.com',    '3', 1143, 'Sales Rep'),
(1337, 'Bondur',    'Loui',    'x6493', 'lbondur@classicmodelcars.com',    '4', 1102, 'Sales Rep'),
(1370, 'Hernandez', 'Gerard',  'x2028', 'ghernandez@classicmodelcars.com', '4', 1102, 'Sales Rep'),
(1401, 'Castillo',  'Pamela',  'x2759', 'pcastillo@classicmodelcars.com',  '4', 1102, 'Sales Rep');


-- ============================================================
-- TABLE: products  (only 3 products as requested)
-- ============================================================
CREATE TABLE products (
    productCode        VARCHAR(15)    NOT NULL PRIMARY KEY,
    productName        VARCHAR(70)    NOT NULL,
    productLine        VARCHAR(50)    NOT NULL,
    productScale       VARCHAR(10)    NOT NULL,
    productVendor      VARCHAR(50)    NOT NULL,
    productDescription TEXT           NOT NULL,
    quantityInStock    SMALLINT       NOT NULL,
    buyPrice           DECIMAL(10,2)  NOT NULL,
    MSRP               DECIMAL(10,2)  NOT NULL,
    CONSTRAINT fk_prod_line FOREIGN KEY (productLine) REFERENCES productlines(productLine)
);

INSERT INTO products VALUES
('S10_1678',
 '1969 Harley Davidson Ultimate Chopper',
 'Motorcycles',
 '1:10',
 'Min Lin Diecast',
 'This replica features working kickstand, front suspension, gear-shift lever, footbrake lever, drive chain, wheeled stand, bevel gears and rubber grips.',
 7933,
 48.81,
 95.70),

('S18_1749',
 '1917 Grand Touring Sedan',
 'Vintage Cars',
 '1:18',
 'Welly Diecast Productions',
 'This 1:18 scale replica of the 1917 Grand Touring Sedan features open hood revealing engine and chassis details, opening doors, and a folding rear top.',
 2724,
 86.70,
 170.00),

('S24_3969',
 '1936 Mercedes Benz 500k Roadster',
 'Vintage Cars',
 '1:24',
 'Red Start Diecast',
 'This model features grille-mounted chrome horn, thre-spoked steering wheel, detailed interior with chrome accents, working doors and hood.',
 2081,
 21.75,
 41.03);


-- ============================================================
-- TABLE: customers
-- ============================================================
CREATE TABLE customers (
    customerNumber      INT          NOT NULL PRIMARY KEY,
    customerName        VARCHAR(50)  NOT NULL,
    contactLastName     VARCHAR(50)  NOT NULL,
    contactFirstName    VARCHAR(50)  NOT NULL,
    phone               VARCHAR(50)  NOT NULL,
    addressLine1        VARCHAR(50)  NOT NULL,
    addressLine2        VARCHAR(50),
    city                VARCHAR(50)  NOT NULL,
    state               VARCHAR(50),
    postalCode          VARCHAR(15),
    country             VARCHAR(50)  NOT NULL,
    salesRepEmployeeNumber INT,
    creditLimit         DECIMAL(10,2),
    CONSTRAINT fk_cust_salesrep FOREIGN KEY (salesRepEmployeeNumber) REFERENCES employees(employeeNumber)
);

INSERT INTO customers VALUES
(103, 'Atelier graphique',              'Schmitt',   'Carine',    '40.32.2555', '54, rue Royale',                    NULL,           'Nantes',        NULL,      '44000',   'France',    1370, 21000.00),
(112, 'Signal Gift Stores',             'King',      'Jean',      '7025551838', '8489 Strong St.',                   NULL,           'Las Vegas',     'NV',      '83030',   'USA',       1166, 71800.00),
(114, 'Australian Collectors, Co.',     'Ferguson',  'Peter',     '03 9520 4555','636 St Kilda Road',                'Level 3',      'Melbourne',     'Victoria','3004',    'Australia', 1076, 117300.00),
(119, 'La Rochelle Gifts',              'Labrune',   'Janine',    '40.67.8555', '67, rue des Cinquante Otages',      NULL,           'Nantes',        NULL,      '44000',   'France',    1370, 118200.00),
(121, 'Baane Mini Imports',             'Bergulfsen','Jonas',     '07-98 9555', 'Erling Skakkes gate 78',            NULL,           'Stavern',       NULL,      '4110',    'Norway',    1337, 81700.00),
(124, 'Mini Gifts Distributors Ltd.',   'Nelson',    'Susan',     '4155551450', '5677 Strong St.',                   NULL,           'San Rafael',    'CA',      '97562',   'USA',       1165, 210500.00),
(125, 'Havel & Zbyszek Co',             'Piestrzeniewicz','Zbyszek','(26) 642-7555',NULL,                            NULL,           'Warsaw',        NULL,      NULL,      'Poland',    NULL, 0.00),
(128, 'Blauer See Auto, Co.',           'Keitel',    'Roland',    '+49 69 66 90 2555','Lyonerstr. 34',              NULL,           'Frankfurt',     NULL,      '60528',   'Germany',   1337, 59700.00),
(129, 'Mini Wheels Co.',                'Murphy',    'Julie',     '6505555787', '5557 North Pendale Street',         NULL,           'San Francisco', 'CA',      '94217',   'USA',       1165, 64600.00),
(131, 'Land of Toys Inc.',              'Lee',       'Kwai',      '2125557818', '897 Long Airport Avenue',           NULL,           'NYC',           'NY',      '10022',   'USA',       1323, 114900.00),
(141, 'Euro+ Shopping Channel',         'Freyre',    'Diego',     '(91) 555 94 44','C/ Moralzarzal, 86',            NULL,           'Madrid',        NULL,      '28034',   'Spain',     1370, 227600.00),
(144, 'Volvo Model Replicas, Co',       'Berglund',  'Christina', '0921-12 3555','Berguvsvägen 8',                  NULL,           'Luleå',         NULL,      'S-958 22','Sweden',    1337, 53100.00),
(145, 'Danish Wholesale Imports',       'Petersen',  'Jytte',     '31 12 3555', 'Vinbæltet 34',                     NULL,           'Kobenhavn',     NULL,      '1734',    'Denmark',   1401, 83400.00),
(146, 'Saveley & Henriot, Co.',         'Saveley',   'Mary',      '78.32.5555', '2, rue du Commerce',               NULL,           'Lyon',          NULL,      '69004',   'France',    1370, 123900.00),
(148, 'Dragon Souveniers, Ltd.',        'Natividad', 'Eric',      '+65 221 7555','Bronz Sok.',                      'Bronz Apt. 3/6','Singapore',    NULL,      '079903',  'Singapore', 1286, 103800.00);


-- ============================================================
-- TABLE: orders  (15 orders as requested)
-- ============================================================
CREATE TABLE orders (
    orderNumber    INT          NOT NULL PRIMARY KEY,
    orderDate      DATE         NOT NULL,
    requiredDate   DATE         NOT NULL,
    shippedDate    DATE,
    status         VARCHAR(15)  NOT NULL,
    comments       TEXT,
    customerNumber INT          NOT NULL,
    CONSTRAINT fk_ord_cust FOREIGN KEY (customerNumber) REFERENCES customers(customerNumber)
);

INSERT INTO orders VALUES
(10100, '2024-01-06', '2024-01-13', '2024-01-10', 'Shipped',    NULL,                                                     128),
(10101, '2024-01-09', '2024-01-18', '2024-01-11', 'Shipped',    'Check on availability.',                                 128),
(10102, '2024-01-10', '2024-01-18', '2024-01-14', 'Shipped',    NULL,                                                     121),
(10103, '2024-01-29', '2024-02-07', '2024-02-02', 'Shipped',    NULL,                                                     121),
(10104, '2024-01-31', '2024-02-09', '2024-02-01', 'Shipped',    NULL,                                                     141),
(10105, '2024-02-11', '2024-02-21', '2024-02-12', 'Shipped',    NULL,                                                     145),
(10106, '2024-02-17', '2024-02-24', '2024-02-20', 'Shipped',    'Difficult to negotiate with customer. We need more time.',124),
(10107, '2024-02-24', '2024-03-03', '2024-02-27', 'Shipped',    NULL,                                                     131),
(10108, '2024-03-03', '2024-03-12', '2024-03-08', 'Shipped',    NULL,                                                     146),
(10109, '2024-03-10', '2024-03-19', '2024-03-11', 'Shipped',    'Customer requested Monday (or the nearest weekday) delivery in the US.', 141),
(10110, '2024-03-18', '2024-03-24', '2024-03-20', 'Shipped',    NULL,                                                     129),
(10111, '2024-03-25', '2024-04-03', '2024-03-30', 'Shipped',    NULL,                                                     148),
(10112, '2024-04-03', '2024-04-12', '2024-04-05', 'Shipped',    'Customer requested that FedEx Ground is used for this shipping',  144),
(10113, '2024-04-14', '2024-04-19', '2024-04-16', 'Shipped',    NULL,                                                     103),
(10114, '2024-04-22', '2024-05-01', NULL,          'In Process', NULL,                                                     112);


-- ============================================================
-- TABLE: orderdetails  (each order has 3 products)
-- ============================================================
CREATE TABLE orderdetails (
    orderNumber     INT           NOT NULL,
    productCode     VARCHAR(15)   NOT NULL,
    quantityOrdered INT           NOT NULL,
    priceEach       DECIMAL(10,2) NOT NULL,
    orderLineNumber SMALLINT      NOT NULL,
    PRIMARY KEY (orderNumber, productCode),
    CONSTRAINT fk_od_order   FOREIGN KEY (orderNumber)  REFERENCES orders(orderNumber),
    CONSTRAINT fk_od_product FOREIGN KEY (productCode)  REFERENCES products(productCode)
);

INSERT INTO orderdetails VALUES
-- Order 10100
(10100, 'S10_1678', 30, 92.00,  1),
(10100, 'S18_1749', 50, 164.44, 2),
(10100, 'S24_3969', 22, 38.98,  3),
-- Order 10101
(10101, 'S10_1678', 25, 95.70,  1),
(10101, 'S18_1749', 26, 170.00, 2),
(10101, 'S24_3969', 45, 35.29,  3),
-- Order 10102
(10102, 'S10_1678', 39, 91.67,  1),
(10102, 'S18_1749', 41, 161.77, 2),
(10102, 'S24_3969', 18, 39.30,  3),
-- Order 10103
(10103, 'S10_1678', 20, 95.70,  1),
(10103, 'S18_1749', 35, 167.00, 2),
(10103, 'S24_3969', 60, 41.03,  3),
-- Order 10104
(10104, 'S10_1678', 44, 90.52,  1),
(10104, 'S18_1749', 27, 155.00, 2),
(10104, 'S24_3969', 33, 38.00,  3),
-- Order 10105
(10105, 'S10_1678', 15, 95.70,  1),
(10105, 'S18_1749', 48, 170.00, 2),
(10105, 'S24_3969', 29, 40.00,  3),
-- Order 10106
(10106, 'S10_1678', 36, 88.00,  1),
(10106, 'S18_1749', 24, 160.00, 2),
(10106, 'S24_3969', 55, 41.03,  3),
-- Order 10107
(10107, 'S10_1678', 10, 95.70,  1),
(10107, 'S18_1749', 42, 165.00, 2),
(10107, 'S24_3969', 38, 39.50,  3),
-- Order 10108
(10108, 'S10_1678', 28, 93.00,  1),
(10108, 'S18_1749', 19, 170.00, 2),
(10108, 'S24_3969', 47, 38.50,  3),
-- Order 10109
(10109, 'S10_1678', 32, 94.20,  1),
(10109, 'S18_1749', 31, 168.00, 2),
(10109, 'S24_3969', 14, 41.03,  3),
-- Order 10110
(10110, 'S10_1678', 23, 95.70,  1),
(10110, 'S18_1749', 38, 162.00, 2),
(10110, 'S24_3969', 52, 37.75,  3),
-- Order 10111
(10111, 'S10_1678', 17, 89.50,  1),
(10111, 'S18_1749', 43, 170.00, 2),
(10111, 'S24_3969', 26, 40.50,  3),
-- Order 10112
(10112, 'S10_1678', 40, 95.70,  1),
(10112, 'S18_1749', 16, 166.00, 2),
(10112, 'S24_3969', 34, 41.03,  3),
-- Order 10113
(10113, 'S10_1678', 12, 93.80,  1),
(10113, 'S18_1749', 54, 170.00, 2),
(10113, 'S24_3969', 21, 39.00,  3),
-- Order 10114
(10114, 'S10_1678', 37, 95.70,  1),
(10114, 'S18_1749', 29, 169.00, 2),
(10114, 'S24_3969', 43, 41.03,  3);


-- ============================================================
-- TABLE: payments
-- ============================================================
CREATE TABLE payments (
    customerNumber INT           NOT NULL,
    checkNumber    VARCHAR(50)   NOT NULL,
    paymentDate    DATE          NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (customerNumber, checkNumber),
    CONSTRAINT fk_pay_cust FOREIGN KEY (customerNumber) REFERENCES customers(customerNumber)
);

INSERT INTO payments VALUES
(103, 'HQ336336', '2024-10-19', 6066.78),
(103, 'JM555205', '2024-06-25', 14571.44),
(103, 'OM314933', '2024-12-18', 1676.14),
(112, 'BO864823', '2024-12-17', 14191.12),
(112, 'HQ55022',  '2024-08-20', 32641.98),
(112, 'ND748579', '2024-09-30', 33347.88),
(114, 'GG31455',  '2024-12-09', 45864.03),
(114, 'MA765515', '2024-11-04', 82261.22),
(119, 'DB889831', '2024-09-19', 19501.82),
(121, 'CR761776', '2024-11-17', 34638.14),
(124, 'AE215433', '2024-03-05', 101244.59),
(128, 'BD077620', '2024-11-15', 7565.08),
(129, 'IR846303', '2024-11-09', 11044.30),
(131, 'CM615807', '2024-05-14', 16700.47),
(141, 'CI381435', '2024-11-18', 80375.24);


-- ============================================================
-- Quick verification queries
-- ============================================================
-- SELECT 'productlines' AS tbl, COUNT(*) AS rows FROM productlines
-- UNION ALL SELECT 'offices',      COUNT(*) FROM offices
-- UNION ALL SELECT 'employees',    COUNT(*) FROM employees
-- UNION ALL SELECT 'products',     COUNT(*) FROM products
-- UNION ALL SELECT 'customers',    COUNT(*) FROM customers
-- UNION ALL SELECT 'orders',       COUNT(*) FROM orders
-- UNION ALL SELECT 'orderdetails', COUNT(*) FROM orderdetails
-- UNION ALL SELECT 'payments',     COUNT(*) FROM payments;
