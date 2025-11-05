-- READ ME 
-- BUSINESS CASE: OPPORTUNITY 
-- 2 questions 
-- 1) Is there a partnership opportunity with a bank for ***? 
-- 2) Where do we see strong addon spend that *** could capitalise on? 

-- sql codes we used to grab the data and drop into excel. Then analysis was conducted in excel to visualise the ouput and make decisions. 
-- As an engineer I built the codes to grab the data and my team mate did the analysis in excel. We both made decisions together which was designed and showcase in a powerpoint slide.
-- due to the data being semi-sensitive, I won't include the final output here. But the journey of getting there can be extracted from the below. 

-- codes below 


-- total spend per postcode per competitor per bank
SELECT
    provider_group_name AS Bank,
    merchant_name       AS Competitor,
    postcode_area       AS PostcodeArea,
    SUM(CAST(REPLACE(transaction_amount, ',', '') AS FLOAT)) AS TotalSpend
FROM ods.refclearscoredata
WHERE purpose_tag = 'Gym Membership'
  AND provider_group_name IS NOT NULL
  AND merchant_name IS NOT NULL
  AND postcode_area IS NOT NULL
  AND transaction_amount IS NOT NULL
  AND transaction_amount <> ''
  AND transaction_amount NOT LIKE '%[^0-9.-]%'
  AND ABS(CHECKSUM(user_reference)) % 20 = 0     -- ~5% sample for speed
GROUP BY provider_group_name, merchant_name, postcode_area
ORDER BY TotalSpend DESC;


-- total spend per bank per competitor 
SELECT
    provider_group_name AS Bank,
    merchant_name       AS Competitor,
    SUM(CAST(REPLACE(transaction_amount, ',', '') AS FLOAT)) AS TotalSpend
FROM ods.refclearscoredata
WHERE purpose_tag = 'Gym Membership'
  AND provider_group_name IS NOT NULL
  AND merchant_name IS NOT NULL
  AND transaction_amount IS NOT NULL
  AND transaction_amount <> ''
  AND transaction_amount NOT LIKE '%[^0-9.-]%'   -- only numeric
  AND ABS(CHECKSUM(user_reference)) % 20 = 0     -- ~5% sample for speed
GROUP BY provider_group_name, merchant_name
ORDER BY TotalSpend DESC;


-- total spend per age band per bank per competitor
SELECT
    provider_group_name AS Bank,
    merchant_name       AS Competitor,
    age_band            AS AgeBand,
    SUM(CAST(REPLACE(transaction_amount, ',', '') AS FLOAT)) AS TotalSpend
FROM ods.refclearscoredata
WHERE purpose_tag = 'Gym Membership'
  AND provider_group_name IS NOT NULL
  AND merchant_name IS NOT NULL
  AND age_band IS NOT NULL
  AND transaction_amount IS NOT NULL
  AND transaction_amount <> ''
  AND transaction_amount NOT LIKE '%[^0-9.-]%'   -- only numeric amounts
  AND ABS(CHECKSUM(user_reference)) % 20 = 0     -- ~5% sample for speed
GROUP BY provider_group_name, merchant_name, age_band
ORDER BY TotalSpend DESC;


-- total spend per age per unique customer per bank per competitor 
SELECT
    provider_group_name AS Bank,
    merchant_name       AS Competitor,
    age_band            AS AgeBand,
    COUNT(DISTINCT user_reference) AS UniqueCustomers
FROM ods.refclearscoredata
WHERE purpose_tag = 'Gym Membership'
  AND provider_group_name IS NOT NULL
  AND merchant_name IS NOT NULL
  AND age_band IS NOT NULL
  AND user_reference IS NOT NULL
  AND ABS(CHECKSUM(user_reference)) % 20 = 0   -- ~5% sample for speed
GROUP BY provider_group_name, merchant_name, age_band
ORDER BY UniqueCustomers DESC;


-- avg age per competitor 
SELECT
    merchant_name AS Competitor,
    ROUND(AVG(CASE
        WHEN age_band = '18-24' THEN 21
        WHEN age_band = '25-29' THEN 27
        WHEN age_band = '30-34' THEN 32
        WHEN age_band = '40-44' THEN 42
        WHEN age_band = '55-59' THEN 57
        WHEN age_band = '60-64' THEN 62
        ELSE NULL
    END), 1) AS AvgAge
FROM ods.refclearscoredata
WHERE purpose_tag = 'Gym Membership'
  AND merchant_name IS NOT NULL
  AND age_band IS NOT NULL
  AND ABS(CHECKSUM(user_reference)) % 20 = 0   -- ~5% sample for performance
GROUP BY merchant_name
ORDER BY AvgAge ASC;


-- unique customer per age band per competitor 
SELECT
    merchant_name AS Competitor,
    age_band      AS AgeBand,
    COUNT(DISTINCT user_reference) AS UniqueCustomers
FROM ods.refclearscoredata
WHERE purpose_tag = 'Gym Membership'
  AND merchant_name IS NOT NULL
  AND age_band IS NOT NULL
  AND user_reference IS NOT NULL
  AND ABS(CHECKSUM(user_reference)) % 20 = 0   -- ~5% sample for speed
GROUP BY merchant_name, age_band
ORDER BY Competitor, UniqueCustomers DESC;



--add on spend defined as £0-15 for low-cost gyms and £0-30 for premium gyms -- so total addon spend per total number of transactions per competitor 
WITH Clean AS (
    SELECT
        merchant_name AS Competitor,
        CAST(REPLACE(LTRIM(RTRIM(transaction_amount)), ',', '') AS FLOAT) AS Amount
    FROM ods.refclearscoredata
    WHERE purpose_tag = 'Gym Membership'
      AND merchant_name IS NOT NULL
      AND transaction_amount IS NOT NULL
      AND LTRIM(RTRIM(transaction_amount)) <> ''
      AND transaction_amount NOT LIKE '%[^0-9.-]%'
      AND ABS(CHECKSUM(user_reference)) % 20 = 0   -- ~5% sample for speed
)
SELECT
    Competitor,
    COUNT(*)           AS NumTransactions,
    SUM(Amount)        AS TotalSpend
FROM Clean
WHERE
        (Competitor IN ('David Lloyd', 'Virgin Active')
             AND Amount > 0 AND Amount <= 30)
     OR (Competitor NOT IN ('David Lloyd', 'Virgin Active')
             AND Amount > 0 AND Amount <= 15)
GROUP BY Competitor
ORDER BY TotalSpend DESC;
