create database bmw_sales;

use bmw_sales;

create table cars_sales (
id int auto_increment primary key,
year int,
month int,
region varchar(50),
model varchar(50),
Units_Sold  int,
Avg_Price_EUR decimal(10,2),
Revenue_EUR bigint,
BEV_Share decimal(5,3),
Premium_Share decimal(5,2),
GDP_Growth decimal(5,2),
Fuel_Price_Index decimal(5,2)
); 

-- Q1. How many total records are in the dataset?
select count(*) from cars_sales;
-- MY FINDING: The BMW Global Sales dataset contains "3072" records spanning from 2018 to 2025.

-- Q2. What are the unique regions in the dataset?
select distinct region
from cars_sales;
-- MY FINDING: The dataset covers 4 regions:  Europe, China, USA, RestOfWorld.


-- Q3. What are all the BMW models available?
select distinct model
from cars_sales;
-- MY FINDING: BMW has 8 models in this dataset: 
-- 3 Series, 5 Series, X3, X5, X7, i4, iX, MINI.


-- Q4. What is the total units sold across all years?
select sum(units_sold) as total_units_sold
from cars_sales;
-- MY FINDING: BMW sold a total of 24515445 units globally across 2018-2025.


-- Q5. What is the total revenue generated overall?
select sum(Revenue_EUR) as total_Revenue_EUR
from cars_sales;
-- MY FINDING: BMW generated a total revenue of EUR 1571019298118 across all regions and models.


-- Q6. Which region sold the most units overall?
select sum(units_sold) as total_units_sold, region
from cars_sales
group by region
order by total_units_sold desc;
-- MY FINDING: China is BMW's highest selling region 
-- with 6,256,750 total units, followed by RestOfWorld 
-- (6,113,872), USA (6,099,647) and Europe (6,045,176).


-- Q7. Which BMW model generates the highest total revenue?
select sum(revenue_eur) as total_revenue_eur, model
from cars_sales
group by model
order by total_revenue_eur desc;

-- MY FINDING: The X7 generates the highest revenue at 
-- EUR 286,427,856,714, followed by iX (EUR 235,060,013,889) 
-- and X5 (EUR 212,814,244,305).
-- Top 3 models are all SUVs or EVs showing BMW's 
-- premium and electric strategy is paying off.

-- Q8. What is the average price per model?
select ROUND(AVG(avg_price_eur),2 ) as avg_price ,model
from cars_sales
group by model
order by avg_price desc;

-- MY FINDING: The X7 is BMW's most premium priced model 
-- at EUR 92,006 avg price, followed by iX (EUR 74,965) 
-- and X5 (EUR 68,940). The 3 Series is most affordable 
-- at EUR 47,986. EVs command premium pricing over sedans.


-- Q9. How did total units sold change each year?
select sum(units_sold) as total_units_sold, year
from cars_sales
GROUP BY year
order by year asc;

-- MY FINDING: BMW sales grew consistently from 2,765,193 
-- in 2018 to 3,293,423 in 2024 showing steady growth.
-- Surprisingly sales INCREASED in 2020 despite COVID,
-- suggesting BMW's premium segment was resilient.
-- Peak year is 2025 (scroll to confirm).


-- Q10. Which region has the highest average BEV share?
select avg(BEV_Share) as total_BEV_Share,region 
from cars_sales
group by region
order by total_BEV_Share desc;

-- MY FINDING: RestOfWorld leads EV adoption at 10.79% 
-- BEV share, closely followed by Europe (10.77%) and 
-- USA (10.76%). China is lowest at 10.71% despite being 
-- the highest volume market. All regions are remarkably 
-- close suggesting BMW's EV push is globally consistent.


-- Q11. Rank models by total revenue using a window function.
select model,
sum(revenue_eur) as total_revenue_eur,
rank() over(order by sum(revenue_eur)desc)  as rank_revenue_eur
from cars_sales
group by model;

-- MY FINDING: X7 ranks #1 in revenue (EUR 286B), 
-- followed by electric iX (#2, EUR 235B) and X5 (#3).
-- Bottom 2 are traditional sedans: X3 (#6) and 
-- 3 Series (#7) — confirming SUVs and EVs dominate 
-- BMW's revenue despite sedans being iconic models.

-- Q12. Year-over-year growth in total units sold.
WITH yearly AS (
    SELECT year, SUM(units_sold) AS total_units
    FROM cars_sales
    GROUP BY year
)
SELECT year,
       total_units,
       LAG(total_units) OVER (ORDER BY year) AS prev_year,
       total_units - LAG(total_units) OVER (ORDER BY year) AS growth
FROM yearly;

-- MY FINDING: Only dip was 2019 (-5,355 units).
-- Biggest single year jump was 2020 (+276,718) 
-- showing BMW's COVID resilience.
-- Growth has accelerated every year since 2021,
-- with 2024 showing strongest recent growth (+115,635).


-- Q13. Which model has the highest BEV share per region?
with bev as (
select region, model,
round(avg(bev_share),3) as avg_bev 
from cars_sales
group by region,model
)

select region,model,avg_bev,
rank() over(partition by region 
              order by avg_bev desc) as bev_rank
from bev;

-- MY FINDING: In China, 5 Series, X7 and MINI are tied 
-- at Rank 1 for highest BEV share (10.8%).
-- 3 Series ranks last (#7) in China at 10.6%.
-- Scroll down to see Europe, USA, RestOfWorld rankings.



-- Q14. In which year did each region hit its peak sales?
WITH regional AS (
    SELECT region, year,
           SUM(units_sold) AS total_units
    FROM cars_sales
    GROUP BY region, year
)

SELECT region, year, total_units
FROM (
    SELECT region, year, total_units,
           RANK() OVER (PARTITION BY region 
                        ORDER BY total_units DESC) AS rnk
    FROM regional
) ranked
WHERE rnk = 1;

-- MY FINDING: China peaked in 2025 (887,189 units),
-- USA peaked in 2025 (873,519 units),
-- Europe peaked in 2025 (824,827 units),
-- RestOfWorld peaked in 2024 (809,122 units).
-- 3 out of 4 regions hit all-time peak in 2025
-- showing BMW's strongest ever global performance.



-- Q15. Does higher fuel price lead to higher BEV share?
SELECT CASE
           WHEN fuel_price_index < 1 THEN 'Low'
           WHEN fuel_price_index < 1.5 THEN 'Medium'
           ELSE 'High'
       END AS fuel_bucket,
       ROUND(AVG(bev_share), 3) AS avg_bev_share
FROM cars_sales
GROUP BY fuel_bucket;

-- MY FINDING: Medium fuel price = 0.114 avg BEV share,
-- Low fuel price = 0.021 avg BEV share.
-- When fuel prices are higher, EV adoption is 5x higher!
-- This confirms that fuel price is a strong driver 
-- of electric vehicle adoption for BMW customers.
