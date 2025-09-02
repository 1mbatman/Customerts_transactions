CREATE DATABASE Customers_transactions;
UPDATE customers SET Gender = NULL WHERE Gender = '';
UPDATE customers SET Age = NULL WHERE Age = ''; 
ALTER TABLE customers MODIFY Age INT NULL;

SELECT * FROM customers;

CREATE TABLE transactions
(date_new DATE,
Id_check INT,
ID_client INT,
Count_products DECIMAL(10,3),
Sum_payment DECIMAL(10,2));

LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\transactions_final.csv"
INTO TABLE transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW VARIABLES LIKE 'secure_file_priv';

SELECT * FROM transactions;
SELECT * FROM customers;

# Список клиентов с непрерывной историей за годвой период, 
-- средний чек за период с 01.06.2015 по 01.06.2016, 
-- средняя сумма покупок за месяц, 
-- количество всех операций по клиенту за период.
SELECT ID_client
FROM transactions 
WHERE
    date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY
    ID_client
HAVING
    COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 12;
    
SELECT ID_client,
		ROUND(AVG(Sum_payment),2) AS avg_check,
        ROUND(SUM(Sum_payment) / 12, 2) AS avg_sum_payment,
        COUNT(*) AS count_trasaction 
FROM 
	transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY ID_client
ORDER BY ID_client;

# Средняя сумма чека в месяц.
SELECT
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    ROUND(AVG(Sum_payment), 2) AS avg_check_month
FROM 
	transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

# Среднее количество операций в месяц. 
SELECT 
	COUNT(Id_check) / 12 AS avg_count_operations
FROM 
	transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01';

# Среднее количество клиентов, которые совершали операции.
SELECT
    ROUND(AVG(clients_month), 2) AS avg_clients_month
FROM (
    SELECT
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(DISTINCT ID_client) AS clients_month
    FROM
        transactions
    WHERE
        date_new >= '2015-06-01' AND date_new < '2016-06-01'
    GROUP BY
        month
) AS monthly_clients;

# Доля от общего количества операций за год и долю в месяц от общей суммы операций.
SELECT
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(*) AS transactions_in_month,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions 
                               WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'), 2) AS percent_of_total_transactions
FROM transactions
GROUP BY month
ORDER BY month;

# вывести % соотношение M/F/NA в каждом месяце с их долей затрат.
SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    IFNULL(c.Gender, 'NA') AS gender,
    COUNT(t.Id_check) AS operations,
    ROUND(SUM(t.Sum_payment), 2) AS total_sum,

    ROUND(
        COUNT(t.Id_check) * 100.0 /
        SUM(COUNT(t.Id_check)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')),2
    ) AS percent_operations,

    ROUND(
        SUM(t.Sum_payment) * 100.0 /
        SUM(SUM(t.Sum_payment)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')),2
    ) AS percent_sum
FROM transactions t
JOIN customers c ON t.ID_client = c.ID_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month, gender
ORDER BY month, gender;

# возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, 
-- с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.
SELECT
    CASE
        WHEN c.Age IS NULL THEN 'NA'
        WHEN c.Age < 10 THEN '<10'
        WHEN c.Age BETWEEN 10 AND 20 THEN '10-20'
        WHEN c.Age BETWEEN 20 AND 30 THEN '20-30'
        WHEN c.Age BETWEEN 30 AND 40 THEN '30-40'
        WHEN c.Age BETWEEN 40 AND 50 THEN '40-50'
        WHEN c.Age BETWEEN 50 AND 60 THEN '50-60'
        ELSE '60+'
    END AS age_group,
    COUNT(t.Id_check) AS total_operations,
    ROUND(SUM(t.Sum_payment), 2) AS total_amount
FROM transactions t
JOIN customers c ON t.ID_client = c.ID_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY age_group
ORDER BY age_group;

SELECT * FROM customers;