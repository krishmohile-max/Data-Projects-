

-- DATA WRANGLING 

select*from amazon 
where invoice_id is not null
or branch is not null
or city is not null
or customer_type is not null
or	gender is not null
 or    product_line is not null
or	unit_price is not null
or	quantity is not null
or	tax_5_percent is not null
or	total is not null
or	order_date is not null
or	order_time is not null
or	payment_method is not null
or	cogs is not null
or	gross_margin_percentage is not null
or	gross_income is not null
or	rating is not null;


-- Add the new columns
SELECT *,
    CASE 
        WHEN HOUR(order_time) BETWEEN 0 AND 11 THEN 'Morning'
        WHEN HOUR(order_time) BETWEEN 12 AND 16 THEN 'Afternoon'
        ELSE 'Evening'
    END AS time_of_day
    FROM amazon;


ALTER TABLE amazon ADD COLUMN timeofday VARCHAR(20);
ALTER TABLE amazon ADD COLUMN dayname VARCHAR(20);
ALTER TABLE amazon ADD COLUMN monthname VARCHAR(20);

-- Update the new columns with data
UPDATE amazon
SET timesofday = ( CASE 
        WHEN HOUR(order_time) BETWEEN 0 AND 11 THEN 'Morning'
        WHEN HOUR(order_time) BETWEEN 12 AND 16 THEN 'Afternoon'
        ELSE 'Evening'
    END),
    dayname = DAYNAME(order_date),
monthname = MONTHNAME(order_date);


-- GENERAL INFORMATION 

-- city based analysis 
select  count(distinct city) as distinct_city from amazon;

-- Branch wise analysis 
select city,branch from amazon ; 

-- Distinct product lines 
select count(distinct product_line) as products,product_line  from amazon
group by product_line;

-- SALES AND REVENUE 

-- payment method 

select payment_method,count(payment_method) as frequency
 from amazon 
group by payment_method
order by count(payment_method) desc ;

-- product analysis

select product_line,count(product_line) as products_sold 
from amazon 
group by product_line 
order by count(product_line) desc;

-- Monthy analysis 

select gross_income,monthname(order_date) from amazon;

-- further analysis (peak monthly revenue)

select round(sum(gross_income),2) as total ,monthname(order_date)from amazon
group by monthname(order_date)
order by sum(gross_income) desc;

 -- COGS PEAKING
 
 select round(sum(cogs),2) as PEAK_COGS,monthname(order_date) as month from amazon
 group by order_date
 order by sum(cogs) desc limit 1 ;
 
 -- producline revenue analysis 
 
 select product_line,round(sum(gross_income),2) as total_revenue from amazon
 group by product_line
 order by sum(gross_income) desc ;
 
 -- city wise analysis 
 
 select city,round(sum(gross_income),2) as total_revenue from amazon 
 group by city
 order by sum(gross_income) desc ;
 
 -- VAT analysis
 
 select product_line,round(sum(tax_5_percent),2) as VAT_PAYMENT from amazon 
 group by product_line
 order by sum(tax_5_percent) desc ;
 
 
-- PERFORMANCE INSIGHTS 

select product_line,gross_income,
case 
when gross_income > (select avg(gross_income) from amazon) then 'good'
else 'bad'
end as performance 
from amazon ;

-- Brance performnance analysis 

select branch,sum(quantity) as total_rev 
from amazon
group by branch 
having sum(quantity) > (select avg(sums) from (select sum(quantity) as sums from amazon group by branch )as s );

-- GRADING BRANCH PERFORMANCE 

select round(gross_income,2) as avg_performance ,branch,
case 
when avg(gross_income) > (select avg(gross_income) from amazon) then 'GOOD'
when avg(gross_income) = (select avg(gross_income) from amazon) then 'AVERAGE'
when avg(gross_income) < (select avg(gross_income) from amazon) then 'BAD'
end as performnace 
from amazon 
group by branch, gross_income
;

-- Gendered analysis 

select gender,product_line ,
    totals 
    from (
    select  gender, 
    product_line, count(gender) as totals ,
    rank() over( order by count(gender) desc) as ranks from amazon
    group by product_line,gender) as something ;
    
    
    -- AVERAGE RATING 
    
    select product_line ,round(avg(rating),2) as AVG_RATINGS from amazon 
    group by product_line;
    
-- Customer type revenue generation 

select customer_type, total_rev_generation from 
(select customer_type ,round(sum(gross_income),2) as total_rev_generation from amazon 
group by customer_type 
order by sum(gross_income) desc) as REVENUE ;

-- CITY based  vat analysis 

select city,round(sum(tax_5_percent),2) as total_vat from amazon 
group by city 
order by sum(tax_5_percent) desc ;

-- customer basis vat payment 

select customer_type,round(sum(tax_5_percent),2) as total_vat 
from amazon
group by customer_type
order by sum(tax_5_percent) desc; 

-- distinct customer types 

select distinct customer_type from amazon ; 

-- distinct payment methods 

select distinct payment_method from amazon ;


-- high frequency customer type 

select count(customer_type) as counted_customer,customer_type from amazon
GROUP by customer_type
order by count(customer_type) desc;


-- frequency (predominance) of customer on he basis of gender 

select gender,num_gender from (
select gender,count(gender) as num_gender from amazon 
group by gender 
order by  count(gender) desc) as t
limit 1 ;

-- Gender wise distribution on the basis of branch 

select gender,branch, gender_distribution from 
(select gender ,branch,count(gender) as gender_distribution from amazon 
group by branch ,gender
order by count(gender) desc ) as Distribution ;


-- TIME BASED ANALYSIS 

-- sales occuremces on day basis

select  count(gross_income) as total_income
,dayname(order_date) as days,hour(order_time) as hourly_revenue
from amazon 
group by order_date,order_time
order by count(gross_income) desc ;

-- rating analysis 

select count(rating) as ratings ,hour(order_time) as hourly_rating from amazon
group by order_time
order by count(rating) desc;

-- branch wise rating analysis 

select branch,count(rating) as count_ratings,
hour(order_time) as hourly_ratings,
dayname(order_date) as day_wise_ratings
from amazon 
group by hour(order_time), dayname(order_date),branch
order by count(rating) desc ;

-- highest freuency of avegare ratings 

select count(rating) as or_ratings ,dayname(order_date) as days,weekday(ORDER_DATE) as dated_orders from amazon 
group by order_date
having count(rating) > (select avg(rating) as average_rating from amazon)
order by count(rating) desc;

-- high frequency of avg ratings 

select count(rating) as total_ratings, dayname(order_date),weekday(order_date) as days from amazon
group by order_date
order by count(rating) desc ;


-- ANALYSIS based on time 

select count(order_time) as purchase_frequency , case
when
	HOUR(order_time) BETWEEN 0 AND 11 THEN 'Morning'
        WHEN HOUR(order_time) BETWEEN 12 AND 16 THEN 'Afternoon'
        ELSE 'Evening'
    END AS time_of_day
    
    from amazon 
    group by time_of_day
    order by count(order_time) desc 
  ;