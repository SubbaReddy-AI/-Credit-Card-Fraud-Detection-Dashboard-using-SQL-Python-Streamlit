-- ===============================
-- BASIC ANALYSIS
-- ===============================


---Total transactions
SELECT 
    COUNT(*) AS total_transactions
FROM transactions;

---fraud vs normal
SELECT 
    class AS transaction_type,
    COUNT(*) AS transaction_count
FROM transactions
GROUP BY class
ORDER BY transaction_count DESC;

--fraud percentage
SELECT 
    class,
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions) AS percentage
FROM transactions
GROUP BY class;

--top 10 fraud transactions
SELECT 
    time, amount, class
FROM transactions
WHERE class = 1
ORDER BY amount DESC
LIMIT 10;

--top 10 lowset transactions
SELECT 
    ROUND(amount::numeric, 2) AS amount,
    class
FROM transactions
ORDER BY amount ASC
LIMIT 10;

--small fraud transactions--
SELECT 
    ROUND(amount::numeric, 2) AS amount,
    time
FROM transactions
WHERE class = 1 AND amount < 2
ORDER BY amount ASC
LIMIT 10;

--count of micro transactions
SELECT 
    COUNT(*) AS micro_txn_count
FROM transactions
WHERE amount < 2;

----Fraud percentage
SELECT 
    ROUND(
        (COUNT(*) FILTER (WHERE class = 1) * 100.0) / COUNT(*),
        2
    ) AS fraud_percentage
FROM transactions;

----time based fraud count
SELECT 
    EXTRACT(HOUR FROM (TIMESTAMP 'epoch' + time * INTERVAL '1 second')) AS hour,
    COUNT(*) AS fraud_cases
FROM transactions
WHERE class = 1
GROUP BY hour
ORDER BY fraud_cases DESC
LIMIT 10;

---Average transaction comparison
SELECT 
    class,
    ROUND(AVG(amount)::numeric, 2) AS avg_amount,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY class;

--create view
CREATE OR REPLACE VIEW fraud_transactions AS
SELECT *
FROM transactions
WHERE class = 1;

---view count
SELECT COUNT(*) AS total_fraud_records
FROM fraud_transactions;

---fraud hotspot hours
SELECT 
    EXTRACT(HOUR FROM (TIMESTAMP 'epoch' + time * INTERVAL '1 second')) AS hour,
    COUNT(*) AS total_txn,
    COUNT(*) FILTER (WHERE class = 1) AS fraud_txn
FROM transactions
GROUP BY hour
ORDER BY fraud_txn DESC
LIMIT 10;

---fraud rate per hour
SELECT 
    hour,
    fraud_count,
    total_count,
    ROUND((fraud_count * 100.0) / total_count, 2) AS fraud_rate
FROM (
    SELECT 
        EXTRACT(HOUR FROM (TIMESTAMP 'epoch' + time * INTERVAL '1 second')) AS hour,
        COUNT(*) AS total_count,
        COUNT(*) FILTER (WHERE class = 1) AS fraud_count
    FROM transactions
    GROUP BY hour
) sub
ORDER BY fraud_rate DESC
LIMIT 10;

---Amount category Analysis

SELECT 
    CASE 
        WHEN amount < 10 THEN 'Low'
        WHEN amount BETWEEN 10 AND 100 THEN 'Medium'
        ELSE 'High'
    END AS category,
    COUNT(*) FILTER (WHERE class = 1) AS fraud_count
FROM transactions
GROUP BY category
ORDER BY fraud_count DESC;


---Frequent fraud Amount patterns
SELECT 
    ROUND(amount::numeric, 0) AS rounded_amount,
    COUNT(*) AS frequency
FROM transactions
WHERE class = 1
GROUP BY rounded_amount
ORDER BY frequency DESC
LIMIT 10;

--Risk classification
SELECT 
    ROUND(amount::numeric, 2) AS amount,
    class,
    CASE 
        WHEN amount > 1000 THEN 'HIGH RISK'
        WHEN amount > 100 THEN 'MEDIUM RISK'
        ELSE 'LOW RISK'
    END AS risk_level
FROM transactions
ORDER BY amount DESC
LIMIT 10;

---Top 5% transactions
SELECT 
    ROUND(amount::numeric, 2) AS amount,
    class
FROM transactions
WHERE amount >= (
    SELECT percentile_cont(0.95) 
    WITHIN GROUP (ORDER BY amount)
    FROM transactions
)
ORDER BY amount DESC
LIMIT 10;

---Outlier Dtection
SELECT 
    ROUND(amount::numeric, 2) AS amount,
    class
FROM transactions
WHERE amount > (
    SELECT AVG(amount) + 3 * STDDEV(amount)
    FROM transactions
)
ORDER BY amount DESC
LIMIT 10;

SELECT 
    ROUND(amount::numeric, 2) AS amount,
    class,
    RANK() OVER (ORDER BY amount DESC) AS rank_position
FROM transactions
WHERE class = 1
LIMIT 10;
