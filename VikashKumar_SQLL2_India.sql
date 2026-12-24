/*
FINAL SUBMISSION | Vikash Kumar | NCRB 2015 | SQL Level 2
Official source: https://www.data.gov.in/resource/district-area-wise-crimes-committed-against-women-during-2015
SOURCE-AUDIT: Raw downloaded CSV has 853 physical rows: 816 area records,
36 state/UT subtotal rows (District/ Area = 'Total District(s)'), and
one source/footer row. The supplied 816-row analysis CSV excludes 37
non-area rows and includes derived Dominant_Crime_Type (20th column).
SQL IMPORTED ORIGINAL (dbo.NCRB_Analysis): 816 rows, 20 columns, with
15 crime-count columns initially NVARCHAR. Q17 creates typed final table.
No additional rows are removed between NCRB_Analysis and NCRB_Cleaned_Final.

HOW TO RUN:
1. Select your existing SSMS database (do not run USE on an unknown DB).
2. If dbo.NCRB_Analysis already contains the verified 816 rows, SKIP setup
   CREATE TABLE / BULK INSERT and execute Q1-Q60 below.
3. Otherwise use the bundled NCRB_2015_SQL_Import_816.csv. This is a prepared
   analysis input, not the raw downloaded 853-row source. Set the BULK INSERT
   file path to a path visible to the SQL Server service account, then execute
   the commented load statement. CSV has 20 fields in the table's order.
4. After loading verify 816 records; if counts differ, stop and review import.
5. Q58 uses GO to separate CREATE VIEW into its own batch.
Note: SQL Server BULK INSERT requires server-side file permissions; SSMS Import
Flat File is an alternative if BULK INSERT is unavailable.
*/

-- SETUP: Run only for a fresh database, not on an existing populated table.
IF OBJECT_ID('dbo.NCRB_Analysis', 'U') IS NULL
BEGIN
 CREATE TABLE dbo.NCRB_Analysis (
    [State_UT] NVARCHAR(255) NULL,
    [Sl_No] NVARCHAR(255) NULL,
    [District_Area] NVARCHAR(255) NULL,
    [Year] INT NULL,
    [Rape] NVARCHAR(50) NULL,
    [Attempt_to_commit_Rape] NVARCHAR(50) NULL,
    [Kidnapping_Abduction_Total] NVARCHAR(50) NULL,
    [Dowry_Deaths] NVARCHAR(50) NULL,
    [Assault_on_Women_with_intent_to_outrage_her_Modesty_Total] NVARCHAR(50) NULL,
    [Insult_to_the_Modesty_of_Women_Total] NVARCHAR(50) NULL,
    [Cruelty_by_Husband_or_his_Relatives] NVARCHAR(50) NULL,
    [Importation_of_Girls_from_Foreign_Country] NVARCHAR(50) NULL,
    [Abetment_of_Suicides_of_Women] NVARCHAR(50) NULL,
    [Dowry_Prohibition_Act_1961] NVARCHAR(50) NULL,
    [Indecent_Representation_of_Women_P_Act_1986] NVARCHAR(50) NULL,
    [Protection_of_Children_from_Sexual_Offences_Act] NVARCHAR(50) NULL,
    [Protection_of_Women_from_Domestic_Violence_Act_2005] NVARCHAR(50) NULL,
    [Immoral_Traffic_Prevention_Act] NVARCHAR(50) NULL,
    [Total_Crimes_against_Women] NVARCHAR(50) NULL,
    [Dominant_Crime_Type] NVARCHAR(255) NULL
 );
END;
GO

/* DATA LOAD: Uncomment after replacing the server-visible absolute path.
BULK INSERT dbo.NCRB_Analysis
FROM 'C:\DATA\NCRB_2015_SQL_Import_816.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', CODEPAGE = '65001', TABLOCK);
*/

-- PRE-FLIGHT: Run after importing, before Q1-Q60.
SELECT COUNT(*) AS Imported_Area_Rows FROM dbo.NCRB_Analysis; -- expected 816
SELECT COUNT(*) AS Imported_Columns FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='NCRB_Analysis'; -- expected 20

---Topic 1: Dataset Exploration (Q1–Q8)

-- Q1. Display all records
SELECT *
FROM NCRB_Analysis;


-- Q2. Count total records
SELECT COUNT(*) AS Total_records
FROM NCRB_Analysis;


-- Q3. Count total columns
SELECT COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'NCRB_Analysis';


-- Q4. Count unique States/UTs
SELECT COUNT(DISTINCT State_UT) AS Total_states
FROM NCRB_Analysis;


-- Q5. Display unique years
SELECT DISTINCT Year
FROM NCRB_Analysis
ORDER BY Year;


-- Q6. Display first 10 records
SELECT TOP 10 *
FROM NCRB_Analysis;


-- Q7. Display unique States/UTs alphabetically
SELECT DISTINCT State_UT
FROM NCRB_Analysis
ORDER BY State_UT;


-- Q8. Count district/area records by State/UT
SELECT State_UT, COUNT(*) AS Total_District
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_District DESC;


---Topic 2: Data Cleaning & Validation (Q9–Q18)

-- Q9. Total_Crimes_against_Women column mein koi NULL
SELECT *
FROM NCRB_Analysis
WHERE Total_Crimes_against_Women IS NULL;


-- Q10. Identify records with zero reported crimes
SELECT *
FROM NCRB_Analysis
WHERE TRY_CONVERT(INT, Total_Crimes_against_Women) = 0;


-- Q11. Identify duplicate records
SELECT State_UT, District_Area, Year,
       COUNT(*) AS Duplicate_Count
FROM NCRB_Analysis
GROUP BY State_UT, District_Area, Year
HAVING COUNT(*) > 1;


-- Q12. Identify negative values in crime-related columns
SELECT *
FROM NCRB_Analysis
WHERE TRY_CONVERT(INT, Rape) < 0
   OR TRY_CONVERT(INT, Dowry_Deaths) < 0
   OR TRY_CONVERT(INT, Cruelty_by_Husband_or_his_Relatives) < 0;
   

-- Q13. Identify records where rape cases exceed total crimes
SELECT *
FROM NCRB_Analysis
WHERE TRY_CONVERT(INT, Rape) > TRY_CONVERT(INT, Total_Crimes_against_Women);


-- Q14. Identify missing or blank district/area names
SELECT *
FROM NCRB_Analysis
WHERE District_Area IS NULL
   OR LTRIM(RTRIM(District_Area)) = '';
   
   
-- Q15. Check column names and data types
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'NCRB_Analysis';


-- Q16. Identify missing or invalid numeric values in all 15 crime-count fields
SELECT *
FROM NCRB_Analysis
WHERE TRY_CONVERT(INT, Rape) IS NULL
   OR TRY_CONVERT(INT, Attempt_to_commit_Rape) IS NULL
   OR TRY_CONVERT(INT, Kidnapping_Abduction_Total) IS NULL
   OR TRY_CONVERT(INT, Dowry_Deaths) IS NULL
   OR TRY_CONVERT(INT, Assault_on_Women_with_intent_to_outrage_her_Modesty_Total) IS NULL
   OR TRY_CONVERT(INT, Insult_to_the_Modesty_of_Women_Total) IS NULL
   OR TRY_CONVERT(INT, Cruelty_by_Husband_or_his_Relatives) IS NULL
   OR TRY_CONVERT(INT, Importation_of_Girls_from_Foreign_Country) IS NULL
   OR TRY_CONVERT(INT, Abetment_of_Suicides_of_Women) IS NULL
   OR TRY_CONVERT(INT, Dowry_Prohibition_Act_1961) IS NULL
   OR TRY_CONVERT(INT, Indecent_Representation_of_Women_P_Act_1986) IS NULL
   OR TRY_CONVERT(INT, Protection_of_Children_from_Sexual_Offences_Act) IS NULL
   OR TRY_CONVERT(INT, Protection_of_Women_from_Domestic_Violence_Act_2005) IS NULL
   OR TRY_CONVERT(INT, Immoral_Traffic_Prevention_Act) IS NULL
   OR TRY_CONVERT(INT, Total_Crimes_against_Women) IS NULL;

-- Q17. Create complete cleaned table (20 columns, 15 converted counts)
-- Existing validated NCRB_Cleaned_Final is retained; no data is dropped.
IF OBJECT_ID('dbo.NCRB_Cleaned_Final', 'U') IS NULL
BEGIN
    SELECT
        State_UT,
        Sl_No,
        District_Area,
        Year,
        TRY_CONVERT(INT, Rape) AS Rape,
        TRY_CONVERT(INT, Attempt_to_commit_Rape) AS Attempt_to_commit_Rape,
        TRY_CONVERT(INT, Kidnapping_Abduction_Total) AS Kidnapping_Abduction_Total,
        TRY_CONVERT(INT, Dowry_Deaths) AS Dowry_Deaths,
        TRY_CONVERT(INT, Assault_on_Women_with_intent_to_outrage_her_Modesty_Total) AS Assault_on_Women_with_intent_to_outrage_her_Modesty_Total,
        TRY_CONVERT(INT, Insult_to_the_Modesty_of_Women_Total) AS Insult_to_the_Modesty_of_Women_Total,
        TRY_CONVERT(INT, Cruelty_by_Husband_or_his_Relatives) AS Cruelty_by_Husband_or_his_Relatives,
        TRY_CONVERT(INT, Importation_of_Girls_from_Foreign_Country) AS Importation_of_Girls_from_Foreign_Country,
        TRY_CONVERT(INT, Abetment_of_Suicides_of_Women) AS Abetment_of_Suicides_of_Women,
        TRY_CONVERT(INT, Dowry_Prohibition_Act_1961) AS Dowry_Prohibition_Act_1961,
        TRY_CONVERT(INT, Indecent_Representation_of_Women_P_Act_1986) AS Indecent_Representation_of_Women_P_Act_1986,
        TRY_CONVERT(INT, Protection_of_Children_from_Sexual_Offences_Act) AS Protection_of_Children_from_Sexual_Offences_Act,
        TRY_CONVERT(INT, Protection_of_Women_from_Domestic_Violence_Act_2005) AS Protection_of_Women_from_Domestic_Violence_Act_2005,
        TRY_CONVERT(INT, Immoral_Traffic_Prevention_Act) AS Immoral_Traffic_Prevention_Act,
        TRY_CONVERT(INT, Total_Crimes_against_Women) AS Total_Crimes_against_Women,
        Dominant_Crime_Type
    INTO dbo.NCRB_Cleaned_Final
    FROM dbo.NCRB_Analysis;
END;

-- Q18. Verify complete cleaned dataset
SELECT COUNT(*) AS Total_Records, SUM(Total_Crimes_against_Women) AS Total_Crimes
FROM dbo.NCRB_Cleaned_Final;

SELECT COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'NCRB_Cleaned_Final';

-- ADDITIONAL POST-CLEANING VALIDATION (not a numbered question)
SELECT COUNT(*) AS Cleaned_Rows,
       SUM(Total_Crimes_against_Women) AS Cleaned_Total_Crimes
FROM dbo.NCRB_Cleaned_Final; -- expected 816 and 327394
SELECT COUNT(*) AS Cleaned_Columns FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='NCRB_Cleaned_Final'; -- expected 20

--Topic 3: KPI Analysis (Q19–Q24)

-- Q19. Total reported crimes against women
SELECT
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis;


-- Q20. Total reported rape cases
SELECT
    SUM(CAST(Rape AS INT)) AS Total_Rape
FROM NCRB_Analysis;


-- Q21. Total reported dowry deaths
SELECT SUM (CAST(Dowry_Deaths AS INT)) AS Total_Dowry_Deaths
FROM NCRB_Analysis;


-- Q22. Total cruelty cases by husband or relatives
SELECT
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) AS Total_Cruelty
FROM NCRB_Analysis;


-- Q23. Average reported crimes per district/area record
SELECT
    AVG(CAST(Total_Crimes_against_Women AS FLOAT)) AS Average_Crimes
FROM NCRB_Analysis;


-- Q24. Percentage contribution of selected crime categories
SELECT
    SUM(CAST(Rape AS FLOAT)) * 100 /
    SUM(CAST(Total_Crimes_against_Women AS FLOAT)) AS Rape_Percentage,

    SUM(CAST(Dowry_Deaths AS FLOAT)) * 100 /
    SUM(CAST(Total_Crimes_against_Women AS FLOAT)) AS Dowry_Percentage,

    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS FLOAT)) * 100 /
    SUM(CAST(Total_Crimes_against_Women AS FLOAT)) AS Cruelty_Percentage

FROM NCRB_Analysis;

--Topic 4: Univariate Analysis (Q25–Q30)


-- Q25. Top 10 district/area records by total crimes
SELECT TOP 10
    State_UT,
    District_Area,
    CAST(Total_Crimes_against_Women AS INT) AS Total_Crimes
FROM NCRB_Analysis
ORDER BY Total_Crimes DESC;


-- Q26. Bottom 10 district/area records with positive crime counts
SELECT TOP 10
    State_UT,
    District_Area,
    CAST(Total_Crimes_against_Women AS INT) AS Total_Crimes
FROM NCRB_Analysis
WHERE CAST(Total_Crimes_against_Women AS INT) > 0
ORDER BY Total_Crimes ASC;


-- Q27. Minimum and maximum reported crimes
SELECT
    MIN(CAST(Total_Crimes_against_Women AS INT)) AS Minimum_Crimes,
    MAX(CAST(Total_Crimes_against_Women AS INT)) AS Maximum_Crimes
FROM NCRB_Analysis;


-- Q28. Count records with zero reported crimes
SELECT COUNT(*) AS Zero_Crime_Records
FROM NCRB_Analysis
WHERE CAST(Total_Crimes_against_Women AS INT) = 0;


-- Q29. Count records reporting more than 500 crimes
SELECT COUNT(*) AS Records_Above_500
FROM NCRB_Analysis
WHERE CAST(Total_Crimes_against_Women AS INT) > 500;


-- Q30. Distribution of dominant crime categories
SELECT
    Dominant_Crime_Type,
    COUNT(*) AS Total_Records
FROM NCRB_Analysis
GROUP BY Dominant_Crime_Type
ORDER BY Total_Records DESC;


---Topic 5: Bivariate Analysis (Q31–Q38)

-- Q31. Top 5 States/UTs by total reported crimes
SELECT TOP 5
    State_UT,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_Crimes DESC;


-- Q32. Top 5 States/UTs by rape cases
SELECT TOP 5
    State_UT,
    SUM(CAST(Rape AS INT)) AS Total_Rape
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_Rape DESC;


-- Q33. Top 5 States/UTs by dowry deaths
SELECT TOP 5
    State_UT,
    SUM(CAST(Dowry_Deaths AS INT)) AS Total_Dowry_Deaths
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_Dowry_Deaths DESC;


-- Q34. Top 5 States/UTs by cruelty cases
SELECT TOP 5
    State_UT,
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) AS Total_Cruelty
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_Cruelty DESC;


-- Q35. State-wise rape percentage
SELECT
    State_UT,
    SUM(CAST(Rape AS FLOAT)) AS Total_Rape,
    SUM(CAST(Total_Crimes_against_Women AS FLOAT)) AS Total_Crimes,

    SUM(CAST(Rape AS FLOAT)) * 100 /
    NULLIF(SUM(CAST(Total_Crimes_against_Women AS FLOAT)), 0)
        AS Rape_Percentage

FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Rape_Percentage DESC;


-- Q36. State-wise cruelty percentage
SELECT
    State_UT,
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS FLOAT))
        AS Total_Cruelty,

    SUM(CAST(Total_Crimes_against_Women AS FLOAT))
        AS Total_Crimes,

    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS FLOAT)) * 100 /
    NULLIF(SUM(CAST(Total_Crimes_against_Women AS FLOAT)), 0)
        AS Cruelty_Percentage

FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Cruelty_Percentage DESC;


-- Q37. Top 10 States/UTs by average crimes per record
-- Only States/UTs with at least 10 records
SELECT TOP 10
    State_UT,
    COUNT(*) AS Total_District_Records,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes,
    AVG(CAST(Total_Crimes_against_Women AS FLOAT)) AS Average_Crimes

FROM NCRB_Analysis
GROUP BY State_UT
HAVING COUNT(*) >= 10
ORDER BY Average_Crimes DESC;


-- Q38. Top 5 States/UTs by kidnapping and abduction cases
SELECT TOP 5
    State_UT,
    SUM(CAST(Kidnapping_Abduction_Total AS INT))
        AS Total_Kidnapping_Abduction

FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_Kidnapping_Abduction DESC;


---Topic 6: Multivariate Analysis (Q39–Q44)

-- Q39. Top 5 states with multiple crime categories
SELECT TOP 5
    State_UT,
    SUM(CAST(Rape AS INT)) AS Total_Rape,
    SUM(CAST(Dowry_Deaths AS INT)) AS Total_Dowry,
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) AS Total_Cruelty,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Total_Crimes DESC;


-- Q40. Top 5 states by combined selected crimes
SELECT TOP 5
    State_UT,
    SUM(
        CAST(Rape AS INT) +
        CAST(Dowry_Deaths AS INT) +
        CAST(Cruelty_by_Husband_or_his_Relatives AS INT)
    ) AS Combined_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Combined_Crimes DESC;


-- Q41. States where rape cases exceed dowry deaths
SELECT
    State_UT,
    SUM(CAST(Rape AS INT)) AS Total_Rape,
    SUM(CAST(Dowry_Deaths AS INT)) AS Total_Dowry,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
HAVING SUM(CAST(Rape AS INT)) >
       SUM(CAST(Dowry_Deaths AS INT))
ORDER BY Total_Rape DESC;


-- Q42. Top 5 district/area records by combined crimes
SELECT TOP 5
    State_UT,
    District_Area,
    CAST(Rape AS INT) AS Total_Rape,
    CAST(Cruelty_by_Husband_or_his_Relatives AS INT) AS Total_Cruelty,
    CAST(Rape AS INT) +
    CAST(Cruelty_by_Husband_or_his_Relatives AS INT) AS Combined_Crimes
FROM NCRB_Analysis
ORDER BY Combined_Crimes DESC;


-- Q43. Top 5 states by rape and kidnapping cases
SELECT TOP 5
    State_UT,
    SUM(CAST(Rape AS INT)) AS Total_Rape,
    SUM(CAST(Kidnapping_Abduction_Total AS INT)) AS Total_Kidnapping,
    SUM(
        CAST(Rape AS INT) +
        CAST(Kidnapping_Abduction_Total AS INT)
    ) AS Combined_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Combined_Crimes DESC;


-- Q44. Dowry and cruelty contribution by state
SELECT TOP 5
    State_UT,
    SUM(CAST(Dowry_Deaths AS INT)) AS Total_Dowry,
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) AS Total_Cruelty,
    SUM(
        CAST(Dowry_Deaths AS INT) +
        CAST(Cruelty_by_Husband_or_his_Relatives AS INT)
    ) AS Combined_Crimes,
    SUM(
        CAST(Dowry_Deaths AS FLOAT) +
        CAST(Cruelty_by_Husband_or_his_Relatives AS FLOAT)
    ) * 100 /
    NULLIF(SUM(CAST(Total_Crimes_against_Women AS FLOAT)), 0)
        AS Contribution_Percentage
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Combined_Crimes DESC;


---Topic 7: HAVING Clause (Q45–Q48)

-- Q45. States with more than 10000 reported crimes
SELECT
    State_UT,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
HAVING SUM(CAST(Total_Crimes_against_Women AS INT)) > 10000
ORDER BY Total_Crimes DESC;


-- Q46. States with more than 2000 rape cases
SELECT
    State_UT,
    SUM(CAST(Rape AS INT)) AS Total_Rape
FROM NCRB_Analysis
GROUP BY State_UT
HAVING SUM(CAST(Rape AS INT)) > 2000
ORDER BY Total_Rape DESC;


-- Q47. States with at least 20 district/area records
SELECT
    State_UT,
    COUNT(*) AS Total_District_Records
FROM NCRB_Analysis
GROUP BY State_UT
HAVING COUNT(*) >= 20
ORDER BY Total_District_Records DESC;


-- Q48. States meeting both crime thresholds
SELECT
    State_UT,
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) AS Total_Cruelty,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
HAVING SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) > 5000
   AND SUM(CAST(Total_Crimes_against_Women AS INT)) > 10000
ORDER BY Total_Cruelty DESC;


---Topic 8: CTE & Subqueries (Q49–Q52)

-- Q49. Top 5 states using CTE
WITH State_Crimes AS
(
    SELECT
        State_UT,
        SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
    FROM NCRB_Analysis
    GROUP BY State_UT
)
SELECT TOP 5 *
FROM State_Crimes
ORDER BY Total_Crimes DESC;


-- Q50. State-wise rape cases using CTE
WITH State_Rape AS
(
    SELECT
        State_UT,
        SUM(CAST(Rape AS INT)) AS Total_Rape
    FROM NCRB_Analysis
    GROUP BY State_UT
)
SELECT *
FROM State_Rape
WHERE Total_Rape > 2000
ORDER BY Total_Rape DESC;


-- Q51. Records above overall average using subquery
SELECT
    State_UT,
    District_Area,
    CAST(Total_Crimes_against_Women AS INT) AS Total_Crimes
FROM NCRB_Analysis
WHERE CAST(Total_Crimes_against_Women AS INT) >
(
    SELECT AVG(CAST(Total_Crimes_against_Women AS FLOAT))
    FROM NCRB_Analysis
)
ORDER BY Total_Crimes DESC;


-- Q52. States above average state-wise total
SELECT
    State_UT,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT
HAVING SUM(CAST(Total_Crimes_against_Women AS INT)) >
(
    SELECT SUM(CAST(Total_Crimes_against_Women AS FLOAT)) /
           COUNT(DISTINCT State_UT)
    FROM NCRB_Analysis
)
ORDER BY Total_Crimes DESC;


---Topic 9: Window Functions (Q53–Q57)

-- Q53. State-wise crime ranking using ROW_NUMBER
SELECT
    State_UT,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes,
    ROW_NUMBER() OVER
    (
        ORDER BY SUM(CAST(Total_Crimes_against_Women AS INT)) DESC,
                 State_UT ASC
    ) AS Crime_Rank
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Crime_Rank;


-- Q54. State-wise rape ranking using RANK
SELECT
    State_UT,
    SUM(CAST(Rape AS INT)) AS Total_Rape,
    RANK() OVER
    (
        ORDER BY SUM(CAST(Rape AS INT)) DESC
    ) AS Rape_Rank
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Rape_Rank;


-- Q55. State-wise cruelty ranking using DENSE_RANK
SELECT
    State_UT,
    SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) AS Total_Cruelty,
    DENSE_RANK() OVER
    (
        ORDER BY SUM(CAST(Cruelty_by_Husband_or_his_Relatives AS INT)) DESC
    ) AS Cruelty_Rank
FROM NCRB_Analysis
GROUP BY State_UT
ORDER BY Cruelty_Rank;


-- Q56. State contribution using window function
WITH State_Crimes AS
(
    SELECT
        State_UT,
        SUM(CAST(Total_Crimes_against_Women AS FLOAT)) AS Total_Crimes
    FROM NCRB_Analysis
    GROUP BY State_UT
)
SELECT
    State_UT,
    Total_Crimes,
    Total_Crimes * 100 /
    SUM(Total_Crimes) OVER() AS Contribution_Percentage
FROM State_Crimes
ORDER BY Contribution_Percentage DESC;


-- Q57. State-wise total crimes using PARTITION BY
SELECT
    State_UT,
    District_Area,
    CAST(Total_Crimes_against_Women AS INT) AS District_Crimes,
    SUM(CAST(Total_Crimes_against_Women AS INT))
        OVER(PARTITION BY State_UT) AS State_Total_Crimes
FROM NCRB_Analysis
ORDER BY State_UT, District_Area;

--Topic 10: SQL VIEW (Q58–Q60)

-- Q58. Create a VIEW for state-wise total crimes
-- Run this statement as a separate batch
GO
CREATE OR ALTER VIEW vw_State_Crimes AS
SELECT
    State_UT,
    SUM(CAST(Total_Crimes_against_Women AS INT)) AS Total_Crimes
FROM NCRB_Analysis
GROUP BY State_UT;
GO

-- Q59. Top 5 states using VIEW
SELECT TOP 5 *
FROM vw_State_Crimes
ORDER BY Total_Crimes DESC;

-- Q60. States with more than 10000 crimes using VIEW
SELECT
    State_UT,
    Total_Crimes
FROM vw_State_Crimes
WHERE Total_Crimes > 10000
ORDER BY Total_Crimes DESC;