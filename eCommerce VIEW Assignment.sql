-- ========================================= 
-- CREATE DATABASE 
-- ========================================= 

CREATE DATABASE ecommerce_view_demo; 
USE ecommerce_view_demo; 

-- ========================================= 
-- TABLES 
-- ========================================= 

CREATE TABLE customers ( 
customer_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_name VARCHAR(100), 
email VARCHAR(100), 
city VARCHAR(100) 
); 


CREATE TABLE products ( 
product_id INT PRIMARY KEY AUTO_INCREMENT, 
product_name VARCHAR(100), 
category VARCHAR(50), 
price DECIMAL(10,2) 
); 


CREATE TABLE orders ( 
order_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_id INT, 
order_date DATE, 
status VARCHAR(50), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
); 


CREATE TABLE order_items ( 
order_item_id INT PRIMARY KEY AUTO_INCREMENT, 
order_id INT, 
product_id INT, 
quantity INT, 
FOREIGN KEY (order_id) REFERENCES orders(order_id), 
FOREIGN KEY (product_id) REFERENCES products(product_id) 
); 


-- ========================================= 
-- SAMPLE DATA 
-- ========================================= 

INSERT INTO customers (customer_name, email, city) VALUES 
('Aung Aung', 'aung@gmail.com', 'Yangon'), 
('Su Su', 'susu@gmail.com', 'Mandalay'), 
('Kyaw Kyaw', 'kyaw@gmail.com', 'Yangon'); 


INSERT INTO products (product_name, category, price) VALUES 
('Laptop', 'Electronics', 1500000), 
('Phone', 'Electronics', 800000), 
('Shoes', 'Fashion', 120000); 


INSERT INTO orders (customer_id, order_date, status) VALUES 
(1, '2024-01-10', 'Completed'), 
(2, '2024-01-11', 'Pending'), 
(1, '2024-01-12', 'Completed'); 


INSERT INTO order_items (order_id, product_id, quantity) VALUES 
(1, 1, 1), 
(1, 2, 2), 
(2, 3, 1), 
(3, 2, 1);

-- Assignment Questions & Answers 
-- Q1. Create a VIEW to show customer basic information (hide email)

create view vw_customer_basic_information as
select customer_id, customer_name, city
from customers;

select * from vw_customer_basic_information;

-- Q2. Create a VIEW to show all completed orders 

create view vw_all_completed_orders as
select *
from orders
where status = 'Completed';

select * from vw_all_completed_orders;

-- Q3. Create a JOIN VIEW for order details (customer + product) 

create view vw_order_details as
select distinct
	c.customer_id,
    c.customer_name,
    o.order_id,
    o.order_date,
    o.status,
    ot.order_item_id,
    ot.quantity,
    p.product_id,
    p.product_name,
    p.category,
    p.price
	from customers c
	join orders o
		on c.customer_id = o.customer_id
	join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id;
    
select * from vw_order_details;

-- Q4. Create a VIEW to calculate total sales per order

create view vw_calculate_total_sales_per_order as
select 
	o.order_id,
    sum(ot.quantity * p.price) as total_sales
    from orders o
    join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id
	group by o.order_id;
    
select * from vw_calculate_total_sales_per_order;

-- Q5. Create a VIEW for high-value orders (above 1,000,000) 

create view vw_high_value_orders as
select 
	o.order_id,
    sum(ot.quantity * p.price) as total_sales
    from orders o
    join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id
	group by o.order_id
    having sum(ot.quantity * p.price) > 1000000;
    
select * from vw_high_value_orders;

-- Q6. Create a VIEW with WITH CHECK OPTION (only completed orders allowed)

create view vw_with_check_option as
select order_id, order_date, status
from orders
where status = 'Completed'
with check option;

select * from vw_with_check_option;

-- Q7. Try to update data using VIEW (Updatable View)

update vw_with_check_option
set order_date = '2026-05-10'
where order_id = 1;

insert into vw_with_check_option
values (4, '2026-05-10','Completed');

select * from vw_with_check_option;

-- Q8. Try invalid update (should fail)

insert into vw_with_check_option
values (5, '2026-04-1','Pending');

select * from vw_with_check_option;

-- Q9. Create a VIEW for customer purchase summary

create view vw_customer_purchase_summary as
select
	c.customer_name,
    sum(o.order_id) as total_orders,
    sum(p.price) as total_price
    from customers c
    join orders o
		on c.customer_id = o.customer_id
	join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id
	group by
		c.customer_name;
        
drop view vw_customer_purchase_summary;
        
select * from vw_customer_purchase_summary;

-- Q10. Create a VIEW using ALGORITHM = TEMPTABLE

create or replace
algorithm = temptable
view vw_temp_customer_purchase_summary as
select
	c.customer_name,
    sum(o.order_id) as total_orders,
    sum(p.price) as total_price
    from customers c
    join orders o
		on c.customer_id = o.customer_id
	join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id
	group by
		c.customer_name;
        
select * from vw_temp_customer_purchase_summary;

-- Q11. Create a VIEW for security (hide price)

create view vw_customer_purchase_summary_hide_price as
select
	c.customer_name,
    sum(o.order_id) as total_orders
    from customers c
    join orders o
		on c.customer_id = o.customer_id
	join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id
	group by
		c.customer_name;
        
select * from vw_customer_purchase_summary_hide_price;

-- Q12. Show all views in database

SHOW FULL TABLES 
WHERE TABLE_TYPE = 'VIEW';

-- Additional Questions
-- 1. Create a view for pending orders only

create view vw_pending_orders_only as
select * from orders
where status = 'Pending';

select * from vw_pending_orders_only;

-- 2. Create a view showing top 3 expensive products

create view vw_showing_top3_expensive_products as
select product_id, product_name, price
from products
order by price desc
limit 3;

select * from vw_showing_top3_expensive_products;

-- 3. Create a view showing customer orders by city

create view vw_showing_customer_orders_by_city as
select
	c.city,
    sum(o.order_id) as total_orders
    from customers c
    join orders o
		on c.customer_id = o.customer_id
	group by
		c.city;
        
drop view vw_showing_customer_orders_by_city;
        
select * from vw_showing_customer_orders_by_city;
    
    
-- 4. Create a view for monthly sales report

create view vw_monthly_sales_report as
select 
	month(o.order_date) as sales_month,
    year(o.order_date) as sales_year,
    sum(p.price) as total_price
    from customers c
    join orders o
		on c.customer_id = o.customer_id
	join order_items ot
		on o.order_id = ot.order_id
	join products p
		on ot.product_id = p.product_id
	group by
		month(o.order_date),
        year(o.order_date);
        
select * from vw_monthly_sales_report;

-- 5. Create a view showing products not ordered

create view vw_showing_products_not_ordered as
select
	product_id,
    product_name
    from products
    where product_id not in (
    select product_id
    from order_items
    );
    
select * from vw_showing_products_not_ordered;