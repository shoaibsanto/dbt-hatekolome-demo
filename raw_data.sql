-- Run once in Neon before dbt: creates the raw source tables.
create schema if not exists raw;
create table raw.customers (customer_id int primary key, full_name text, email text, country_code text, signup_date date);
create table raw.orders (order_id int primary key, customer_id int, order_date date, status text, amount_usd numeric(10,2));
insert into raw.customers values (1,'Rahim Uddin','rahim@example.com','BD','2026-01-05'),(2,'Karim Hasan','karim@example.com','BD','2026-02-11'),(3,'Anna Schmidt','anna@example.com','DE','2026-03-02'),(4,'John Smith','john@example.com','US','2026-03-20'),(5,'Sara Khan','sara@example.com','BD','2026-04-08');
insert into raw.orders values (101,1,'2026-02-01','completed',120.50),(102,1,'2026-03-15','completed',80.00),(103,2,'2026-03-01','returned',45.00),(104,3,'2026-04-10','completed',200.00),(105,4,'2026-04-18','completed',60.25),(106,4,'2026-05-02','pending',99.99),(107,5,'2026-05-10','completed',150.00),(108,2,'2026-05-20','completed',75.00);
