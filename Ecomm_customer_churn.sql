SELECT * FROM customer_churn;

-- Data Cleaning: (5 marks)

-- Handling Missing Values and Outliers:

-- ➢ Impute mean for the following columns, and round off to the nearest integer if
-- required: WarehouseToHome, HourSpendOnApp, OrderAmountHikeFromlastYear,
-- DaySinceLastOrder.

USE ecomm;
UPDATE customer_churn
SET
    WarehouseToHome = IFNULL(WarehouseToHome, (SELECT ROUND(AVG(WarehouseToHome)) FROM (SELECT WarehouseToHome FROM customer_churn) t1)),
    HourSpendOnApp = IFNULL(HourSpendOnApp, (SELECT ROUND(AVG(HourSpendOnApp)) FROM (SELECT HourSpendOnApp FROM customer_churn) t2)),
    OrderAmountHikeFromlastYear = IFNULL(OrderAmountHikeFromlastYear, (SELECT ROUND(AVG(OrderAmountHikeFromlastYear)) FROM (SELECT OrderAmountHikeFromlastYear FROM customer_churn) t3)),
    DaySinceLastOrder = IFNULL(DaySinceLastOrder, (SELECT ROUND(AVG(DaySinceLastOrder)) FROM (SELECT DaySinceLastOrder FROM customer_churn) t4));    
 
 
 
--  ➢ Impute mode for the following columns: Tenure, CouponUsed, OrderCount.
 
 USE ecomm;
 
SELECT 
Tenure AS Mod_tenure,
COUNT(*) AS Count
FROM customer_churn
WHERE Tenure IS NOT NULL
GROUP BY Tenure
ORDER BY Count DESC
LIMIT 1; 

SELECT
CouponUsed AS Mod_Coupon,
COUNT(*) AS Count
FROM customer_churn
WHERE CouponUsed IS NOT NULL
GROUP BY CouponUsed
ORDER BY Count DESC
LIMIT 1;  

SELECT 
OrderCount AS Mod_Order,
COUNT(*) AS Count
FROM customer_churn
GROUP BY OrderCount 
ORDER BY Count DESC
LIMIT 1;

UPDATE customer_churn
SET Tenure = 1
WHERE Tenure IS NULL;

UPDATE customer_churn
SET CouponUsed = 1
WHERE CouponUsed IS NULL;

UPDATE customer_churn
SET OrderCount = 2
WHERE OrderCount IS NULL; 


-- ➢ Handle outliers in the 'WarehouseToHome' column by deleting rows where the
-- values are greater than 100.

USE ecomm;
DELETE FROM customer_churn 
WHERE WarehouseToHome > 100;  


-- Dealing with Inconsistencies:

-- ➢ Replace occurrences of “Phone” in the 'PreferredLoginDevice' column and
-- “Mobile” in the 'PreferedOrderCat' column with “Mobile Phone” to ensure
-- uniformity.

USE ecomm;

UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';  

UPDATE customer_churn
SET
 PreferedOrderCat = 'Mobile Phone' 
 WHERE PreferedOrderCat = 'Mobile';


-- ➢ Standardize payment mode values: Replace "COD" with "Cash on Delivery" and
-- "CC" with "Credit Card" in the PreferredPaymentMode column.

UPDATE customer_churn
SET
PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';

UPDATE customer_churn 
SET 
PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';  

-- Data Transformation: (3 marks)

-- Column Renaming:

-- ➢ Rename the column "PreferedOrderCat" to "PreferredOrderCat".

USE ecomm;

ALTER TABLE customer_churn RENAME COLUMN PreferedOrderCat TO PreferredOrderCat; 

-- ➢ Rename the column "HourSpendOnApp" to "HoursSpentOnApp".

ALTER TABLE customer_churn RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;


-- Creating New Columns:

-- ➢ Create a new column named ‘ComplaintReceived’ with values "Yes" if the
-- corresponding value in the ‘Complain’ is 1, and "No" otherwise.

USE ecomm;

ALTER TABLE customer_churn ADD COLUMN ComplaintReceived VARCHAR(20);

UPDATE customer_churn
SET 
ComplaintReceived = IF( complain = 1, 'Yes' ,'No');

-- ➢ Create a new column named 'ChurnStatus'. Set its value to “Churned” if the
-- corresponding value in the 'Churn' column is 1, else assign “Active”.  

ALTER TABLE customer_churn ADD COLUMN ChurnStatus VARCHAR(20);

UPDATE customer_churn 
SET 

ChurnStatus = IF(Churn = 1, 'Churned', 'Active'); 


-- Column Dropping:
-- ➢ Drop the columns "Churn" and "Complain" from the table.

USE ecomm;

ALTER TABLE customer_churn DROP COLUMN Churn ;
ALTER TABLE customer_churn DROP COLUMN Complain;  


-- Data Exploration and Analysis: (17 marks)

-- ➢ Retrieve the count of churned and active customers from the dataset.  

 SELECT 
 ChurnStatus,
 COUNT(churnStatus) AS COUNT
 FROM  customer_churn
 GROUP BY ChurnStatus;   
 
 
--  Display the average tenure and total cashback amount of customers who
-- churned.  
USE ecomm;

SELECT 
AVG(Tenure) AS Avg_tenure,
SUM(CashbackAmount) AS Total_cashback
FROM customer_churn 
WHERE ChurnStatus = 'Churned';  

-- Determine the percentage of churned customers who complained.  

SELECT
ROUND((SUM(CASE WHEN ComplaintReceived = 'Yes' THEN 1 Else 0 END) *100.0)/ COUNT(*),2)  AS percentage 
FROM customer_churn
WHERE ChurnStatus = 'Churned';

-- Identify the city tier with the highest number of churned customers whose
-- preferred order category is Laptop & Accessory.  

SELECT 
CityTier,
COUNT(CustomerID) AS count_of_Customers
FROM customer_churn
WHERE ChurnStatus = 'Churned'
AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY COUNT(CustomerID) DESC 
LIMIT 1;

-- ➢ Identify the most preferred payment mode among active customers.

SELECT 
PreferredPaymentMode,
COUNT(*) AS Count_of_ActiveCustomers
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY Count_of_ActiveCustomers DESC
LIMIT 1;


-- ➢ Calculate the total order amount hike from last year for customers who are single
-- and prefer mobile phones for ordering.

SELECT 
SUM(OrderAmountHikeFromlastYear) AS Hike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';  


-- ➢ Find the average number of devices registered among customers who used UPI as
-- their preferred payment mode.

SELECT 
AVG(NumberOfDeviceRegistered)
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI'  ;

-- ➢ Determine the city tier with the highest number of customers.

SELECT
CityTier,
COUNT(*) AS Count_of_Customer
FROM customer_churn
GROUP BY CityTier
ORDER BY Count_of_Customer DESC
LIMIT 1;    


-- ➢ Identify the gender that utilized the highest number of coupons.

SELECT 
Gender,
COUNT(CouponUsed) AS Count_of_UsedCoupon
FROM customer_churn 
GROUP BY Gender 
ORDER BY Count_of_UsedCoupon DESC
LIMIT 1;

-- List the number of customers and the maximum hours spent on the app in each
-- preferred order category.

SELECT 
COUNT(CustomerID) AS Number_of_Customer ,
MAX(HoursSpentOnApp) As Hours_spent_on_App,
PreferredOrderCat
FROM customer_churn
GROUP BY PreferredOrderCat;  


-- ➢ Calculate the total order count for customers who prefer using credit cards and
-- have the maximum satisfaction score.  

SELECT
    SUM(OrderCount) AS TotalOrderCount
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
  AND SatisfactionScore = (
      SELECT MAX(SatisfactionScore)
      FROM customer_churn
  ); 
  
  
--   ➢ What is the average satisfaction score of customers who have complained? 

SELECT 
AVG(SatisfactionScore) 
FROM customer_churn
WHERE ComplaintReceived = 'Yes' ;  


-- ➢ List the preferred order category among customers who used more than 5
-- coupons.  

SELECT
PreferredOrderCat,
CouponUsed
FROM customer_churn
WHERE CouponUsed > 5;  


-- ➢ List the top 3 preferred order categories with the highest average cashback
-- amount.

SELECT 
PreferredOrderCat,
AVG(CashbackAmount) AS  AVG_cashback
FROM customer_churn
GROUP BY PreferredOrderCat 
ORDER BY AVG_cashback DESC
LIMIT 3; 


-- ➢ Find the preferred payment modes of customers whose average tenure is 10
-- months and have placed more than 500 orders.  

SELECT
    PreferredPaymentMode,
    ROUND(AVG(Tenure), 2) AS AvgTenure,
    SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING ROUND(AVG(Tenure)) = 10
   AND SUM(OrderCount) > 500;  
   
   
-- ➢ Categorize customers based on their distance from the warehouse to home such
-- as 'Very Close Distance' for distances <=5km, 'Close Distance' for <=10km,
-- 'Moderate Distance' for <=15km, and 'Far Distance' for >15km. Then, display the
-- churn status breakdown for each distance category.

SELECT
    CASE
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY DistanceCategory, ChurnStatus;


-- ➢ List the customer’s order details who are married, live in City Tier-1, and their
-- order counts are more than the average number of orders placed by all
-- customers.

SELECT *
FROM customer_churn
WHERE MaritalStatus = 'Married'
  AND CityTier = 1
  AND OrderCount > (
      SELECT AVG(OrderCount)
      FROM customer_churn
  );    
  
  
--   ➢ a) Create a ‘customer_returns’ table in the ‘ecomm’ database and insert the
-- following data:  

USE ecomm; 

CREATE TABLE customer_returns (ReturnID int PRIMARY KEY , CustomerID int, ReturnDate DATE, RefundAmount DECIMAL(10,2) );

USE ecomm;

CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount DECIMAL(10, 2)
);

INSERT INTO customer_returns (ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
    (1001, 50022, '2023-01-01', 2130),
    (1002, 50316, '2023-01-23', 2000),
    (1003, 51099, '2023-02-14', 2290),
    (1004, 52321, '2023-03-08', 2510),
    (1005, 52928, '2023-03-20', 3000),
    (1006, 53749, '2023-04-17', 1740),
    (1007, 54206, '2023-04-21', 3250),
    (1008, 54838, '2023-04-30', 1990);


-- b) Display the return details along with the customer details of those who have
-- churned and have made complaints.

SELECT
    r.ReturnID,
    r.CustomerID,
    r.ReturnDate,
    r.RefundAmount,
    c.*
FROM customer_returns r
INNER JOIN customer_churn c
    ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned'
  AND c.ComplaintReceived = 'Yes';

  
  
  
    





    