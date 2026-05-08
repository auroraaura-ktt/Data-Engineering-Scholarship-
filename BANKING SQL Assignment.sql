-- ===================================================== 
-- BANKING DATABASE SETUP 
-- ===================================================== 

DROP DATABASE IF EXISTS banking_lab; 
CREATE DATABASE banking_lab; 
USE banking_lab;

-- Customers 
CREATE TABLE customers ( 
customer_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_name VARCHAR(100), 
city VARCHAR(50) 
);

-- Accounts 
CREATE TABLE accounts ( 
account_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_id INT, 
account_type VARCHAR(50), -- Savings / Current 
balance DECIMAL(12,2), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
);

-- Transactions 
CREATE TABLE transactions ( 
transaction_id INT PRIMARY KEY AUTO_INCREMENT, 
account_id INT, 
transaction_type VARCHAR(50), -- Deposit / Withdrawal 
amount DECIMAL(12,2), 
transaction_date DATE, 
FOREIGN KEY (account_id) REFERENCES accounts(account_id) 
);

-- Customers 
INSERT INTO customers (customer_name, city) VALUES 
('Aung Aung', 'Yangon'), 
('Su Su', 'Mandalay'), 
('Kyaw Kyaw', 'Yangon'), 
('Mya Mya', 'Bago'), 
('Ko Ko', 'Yangon');

select * from customers;

-- Accounts 
INSERT INTO accounts (customer_id, account_type, balance) VALUES 
(1, 'Savings', 5000), 
(2, 'Current', 8000), 
(3, 'Savings', 12000), 
(4, 'Savings', 3000), 
(5, 'Current', 15000); 

select * from accounts;

-- Transactions 
INSERT INTO transactions (account_id, transaction_type, amount, transaction_date) VALUES 
(1, 'Deposit', 2000, '2025-01-01'), 
(1, 'Withdrawal', 500, '2025-01-02'), 
(2, 'Deposit', 3000, '2025-01-03'), 
(3, 'Deposit', 4000, '2025-01-04'), 
(3, 'Withdrawal', 1000, '2025-01-05'), 
(4, 'Deposit', 1500, '2025-01-06'), 
(5, 'Deposit', 7000, '2025-01-07'), 
(5, 'Withdrawal', 2000, '2025-01-08');

select * from transactions;

-- 3. Assignment Questions 
-- PART A: SELECT & FROM 
-- 1. Display all customers 

SELECT * FROM CUSTOMERS;

-- 2. Show customer name and city only

SELECT CUSTOMER_NAME, CITY FROM CUSTOMERS; 

-- 3. Display all accounts with balance

SELECT * FROM ACCOUNTS;

-- PART B: WHERE 
-- 4. Find customers from Yangon 

SELECT * FROM CUSTOMERS
WHERE CITY = 'YANGON';

-- 5. Find accounts with balance greater than 10,000 

SELECT * FROM ACCOUNTS
WHERE BALANCE >= 10000;

-- 6. Show all Deposit transactions only 

SELECT * FROM TRANSACTIONS
WHERE TRANSACTION_TYPE = 'DEPOSIT';

-- 7. Find transactions between '2025-01-01' and '2025-01-05'

SELECT * FROM TRANSACTIONS
WHERE TRANSACTION_DATE BETWEEN '2025-01-01' AND '2025-01-05';

-- PART C: ORDER BY 
-- 8. Display accounts sorted by balance (highest first) 

SELECT * FROM ACCOUNTS
ORDER BY BALANCE DESC;

-- 9. Show transactions sorted by date (latest first)

SELECT * FROM TRANSACTIONS
ORDER BY TRANSACTION_DATE DESC;

-- PART D: GROUP BY 
-- 10. Total balance per account type 

SELECT ACCOUNT_TYPE, SUM(BALANCE) AS TOTAL_BALANCE_PER_ACCOUNT_TYPE
FROM ACCOUNTS
GROUP BY ACCOUNT_TYPE;

-- 11. Total transaction amount per account

SELECT ACCOUNT_ID, SUM(AMOUNT) AS TOTAL_TRANSACTION_AMOUNT_PER_ACCOUNT
FROM TRANSACTIONS
GROUP BY ACCOUNT_ID;

-- 12. Number of transactions per account

SELECT ACCOUNT_ID, COUNT(TRANSACTION_ID) AS NUMBER_OF_TRANSACTIONS_PER_ACCOUNT
FROM TRANSACTIONS
GROUP BY ACCOUNT_ID;

-- PART E: HAVING 
-- 13. Show account types with total balance > 10,000

SELECT ACCOUNT_TYPE, SUM(BALANCE) AS TOTAL_BALANCE
FROM ACCOUNTS
GROUP BY ACCOUNT_TYPE
HAVING SUM(BALANCE) > 10000; 

-- 14. Show accounts with total transaction amount > 5,000 

SELECT ACCOUNT_ID, SUM(AMOUNT) AS TOTAL_TRANSACTION_AMOUNT
FROM TRANSACTIONS
GROUP BY ACCOUNT_ID
HAVING SUM(AMOUNT) > 5000;

-- PART F: COMBINED QUERY
-- 15. For each customer:
-- Show total transactions
-- Show total amount
-- Only include customers with total amount > 3,000
-- Sort by total amount descending

-- This is Logical Thinking.
select 
	account_id, 
    count(transaction_id) as total_transactions,
    sum(amount) as total_amount
    from transactions join customers
    group by account_id
    having sum(amount) > 3000
    order by sum(amount) desc;


SELECT 
	C.CUSTOMER_ID, 
    C.CUSTOMER_NAME,
    COUNT(T.TRANSACTION_ID) AS TOTAL_TRANSACTIONS,
    SUM(T.AMOUNT) AS TOTAL_AMOUNT
    FROM CUSTOMERS C
    JOIN ACCOUNTS A
		ON C.CUSTOMER_ID = A.CUSTOMER_ID
    JOIN TRANSACTIONS T
		ON A.ACCOUNT_ID = T.ACCOUNT_ID
    GROUP BY 
		C.CUSTOMER_ID,
        C.CUSTOMER_NAME
    HAVING SUM(T.AMOUNT) > 3000
    ORDER BY SUM(T.AMOUNT) DESC;
    
    
-- PART G: ADVANCED (JOIN + CLAUSES)
-- 16. Show customer name, account type, and balance

SELECT 
	C.CUSTOMER_NAME,
    A.ACCOUNT_TYPE,
    A.BALANCE
    FROM CUSTOMERS C
    JOIN ACCOUNTS A
		ON C.CUSTOMER_ID = A.CUSTOMER_ID;
        
-- 17. Show total deposits per customer

SELECT
	C.CUSTOMER_ID,
	C.CUSTOMER_NAME,
    COUNT(T.TRANSACTION_ID) AS TOTAL_DEPOSITS
    FROM CUSTOMERS C
    JOIN ACCOUNTS A
		ON C.CUSTOMER_ID = A.CUSTOMER_ID
	JOIN TRANSACTIONS T
		ON A.ACCOUNT_ID = T.ACCOUNT_ID
	WHERE T.TRANSACTION_TYPE = 'DEPOSIT'
	GROUP BY 
		C.CUSTOMER_ID,
        C.CUSTOMER_NAME;
        
-- Logical Thinking & Checking
select
	c.customer_id,
	c.customer_name,
    t.amount,
    count(t.transaction_id) as total_deposits
    from customers c
    join accounts a
		on c.customer_id = a.customer_id
	join transactions t
		on a.account_id = t.account_id
	where t.transaction_type = 'Deposit'
	group by 
		c.customer_id,
        c.customer_name,
        t.amount;
    
-- 18. Show customers who made more than 1 transaction

SELECT
	C.CUSTOMER_ID,
    C.CUSTOMER_NAME,
    COUNT(T.TRANSACTION_ID) AS TOTAL_TRANSACTIONS
    FROM CUSTOMERS C
    JOIN ACCOUNTS A
		ON C.CUSTOMER_ID = A.CUSTOMER_ID
	JOIN TRANSACTIONS T
		ON A.ACCOUNT_ID = T.ACCOUNT_ID
	GROUP BY
		C.CUSTOMER_ID,
        C.CUSTOMER_NAME
	HAVING COUNT(TRANSACTION_ID) > 1;
    
-- 19. Show customers with total withdrawals > 1,000

SELECT 
	C.CUSTOMER_ID,
    C.CUSTOMER_NAME,
    T.AMOUNT AS TOTAL_WITHDRAWALS
    FROM CUSTOMERS C
    JOIN ACCOUNTS A
		ON C.CUSTOMER_ID = A.CUSTOMER_ID
	JOIN TRANSACTIONS T
		ON A.ACCOUNT_ID = T.ACCOUNT_ID
	WHERE T.TRANSACTION_TYPE = 'WITHDRAWAL' AND T.AMOUNT > 1000
    GROUP BY
		C.CUSTOMER_ID,
        C.CUSTOMER_NAME,
        T.AMOUNT;
	