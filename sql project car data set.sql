create database cars;
use cars;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(30),
    age INT
);


CREATE TABLE cars (
    car_id INT PRIMARY KEY,
    brand VARCHAR(30),
    model VARCHAR(30),
    fuel_type VARCHAR(20),
    price DECIMAL(10,2)
);


CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    customer_id INT,
    car_id INT,
    sale_date DATE,
    payment_mode VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (car_id) REFERENCES cars(car_id)
);

INSERT INTO customers VALUES
(1, 'Amit', 'Delhi', 28),
(2, 'Rohit', 'Mumbai', 35),
(3, 'Neha', 'Bangalore', 30),
(4, 'Priya', 'Chennai', 27),
(5, 'Rahul', 'Delhi', 40);


INSERT INTO cars VALUES
(101, 'Maruti', 'Swift', 'Petrol', 650000),
(102, 'Hyundai', 'Creta', 'Diesel', 1500000),
(103, 'Tata', 'Nexon', 'Petrol', 900000),
(104, 'Mahindra', 'XUV700', 'Diesel', 2200000),
(105, 'Honda', 'City', 'Petrol', 1200000);


INSERT INTO sales VALUES
(1001, 1, 101, '2024-01-10', 'Cash'),
(1002, 2, 102, '2024-01-15', 'Loan'),
(1003, 3, 103, '2024-02-05', 'Cash'),
(1004, 4, 105, '2024-02-20', 'Loan'),
(1005, 5, 104, '2024-03-01', 'Loan');


-- How many total cars were sold?
SELECT COUNT(*) AS total_cars_sold
FROM sales;


-- What is the total revenue generated?
SELECT SUM(c.price) AS total_revenue
FROM sales s
JOIN cars c ON s.car_id = c.car_id;

-- Which car brand has the highest sales?
SELECT 
    c.brand,
    COUNT(s.sale_id) AS total_sales
FROM sales s
JOIN cars c ON s.car_id = c.car_id
GROUP BY c.brand
ORDER BY total_sales DESC
LIMIT 1;

-- City-wise number of cars sold
SELECT 
    cu.city,
    COUNT(s.sale_id) AS total_sales
FROM sales s
JOIN customers cu ON s.customer_id = cu.customer_id
GROUP BY cu.city;

-- What is the average price of cars sold?
SELECT 
    AVG(c.price) AS avg_car_price
FROM sales s
JOIN cars c ON s.car_id = c.car_id;

-- Which fuel type is most preferred?
SELECT 
    fuel_type,
    COUNT(*) AS total_count
FROM cars
GROUP BY fuel_type
ORDER BY total_count DESC;

-- How many customers purchased cars using a loan?
SELECT COUNT(*) AS loan_purchases
FROM sales
WHERE payment_mode = 'Loan';

-- List customers who bought cars priced above 10 lakh
SELECT 
    cu.customer_name,
    c.brand,
    c.price
FROM sales s
JOIN customers cu ON s.customer_id = cu.customer_id
JOIN cars c ON s.car_id = c.car_id
WHERE c.price > 1000000;

-- Monthly sales trend
SELECT 
    DATE_TRUNC('month', sale_date) AS month,
    COUNT(*) AS total_sales
FROM sales
GROUP BY month
ORDER BY month;

-- Which city generated the highest revenue?
SELECT 
    cu.city,
    SUM(c.price) AS revenue
FROM sales s
JOIN customers cu ON s.customer_id = cu.customer_id
JOIN cars c ON s.car_id = c.car_id
GROUP BY cu.city
ORDER BY revenue DESC
LIMIT 1;

-- Customers who purchased more than one car
SELECT 
    customer_id,
    COUNT(*) AS cars_bought
FROM sales
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- ⃣ Rank cars by price (High to Low)
SELECT 
    brand,
    model,
    price,
    RANK() OVER (ORDER BY price DESC) AS price_rank
FROM cars;

-- ⃣ Highest priced car sold
SELECT 
    brand,
    model,
    price
FROM cars
ORDER BY price DESC
LIMIT 1;

-- Payment mode usage percentage
SELECT 
    payment_mode,
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM sales) AS percentage
FROM sales
GROUP BY payment_mode;

-- Average customer age by city
SELECT 
    city,
    AVG(age) AS avg_age
FROM customers
GROUP BY city;


-- Find customers who bought the most expensive car in the database
SELECT 
    cu.customer_name,
    c.brand,
    c.model,
    c.price
FROM sales s
JOIN customers cu ON s.customer_id = cu.customer_id
JOIN cars c ON s.car_id = c.car_id
WHERE c.price = (SELECT MAX(price) FROM cars);

-- Find city-wise revenue and rank cities by revenue
SELECT 
    city,
    revenue,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM (
    SELECT 
        cu.city,
        SUM(c.price) AS revenue
    FROM sales s
    JOIN customers cu ON s.customer_id = cu.customer_id
    JOIN cars c ON s.car_id = c.car_id
    GROUP BY cu.city
) t;

-- Find customers who bought only petrol cars
SELECT 
    cu.customer_name
FROM sales s
JOIN customers cu ON s.customer_id = cu.customer_id
JOIN cars c ON s.car_id = c.car_id
GROUP BY cu.customer_name
HAVING COUNT(DISTINCT c.fuel_type) = 1
AND MAX(c.fuel_type) = 'Petrol';

-- Find top 2 car models sold in each city
SELECT city, model, total_sales
FROM (
    SELECT 
        cu.city,
        c.model,
        COUNT(*) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY cu.city
            ORDER BY COUNT(*) DESC
        ) AS rank_in_city
    FROM sales s
    JOIN customers cu ON s.customer_id = cu.customer_id
    JOIN cars c ON s.car_id = c.car_id
    GROUP BY cu.city, c.model
) t
WHERE rank_in_city <= 2;

-- Find customers who bought more expensive cars than the average car price
SELECT DISTINCT
    cu.customer_name,
    c.brand,
    c.price
FROM sales s
JOIN customers cu ON s.customer_id = cu.customer_id
JOIN cars c ON s.car_id = c.car_id
WHERE c.price > (SELECT AVG(price) FROM cars);







