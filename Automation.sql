create database customer_behaviour;
show databases;

use customer_behaviour;
show tables;
select * from cb;


-- Q1. What is total revenue generate by male vs female customers?
select gender, sum(purchase_amount) as total_revenue
from cb
group by gender;


-- Q2. Which customer used a discount but still spent more than the average purchase amount?
select customer_id, purchase_amount
from cb where discount_applied = "yes" and 
purchase_amount>=(select avg(purchase_amount) as average_amount
from cb);


-- Q3. Which are the top 5 products with the highest average review rating?
select item_purchased, 
round(avg(review_rating),2) as average_rating from cb
group by item_purchased
order by average_rating desc limit 5;


-- Q4. Compare the average purchase amount between standard and express shipping?
select shipping_type,
round(avg(purchase_amount),2) as average_amount
from cb where shipping_type in ("Express","Standard")
group by shipping_type
order by average_amount desc;

select * from cb;


-- Q5. Do subscibed customers spend more? Compare average spend and total revenue between subscribers and non-subscribers?
select subscription_status,
count(customer_id) as total_customers,
round(avg(purchase_amount),2) as average_amount,
round(sum(purchase_amount),2) as Total_revenue
from cb
group by subscription_status
order by Total_revenue, average_amount desc;


-- Q6. Segment customers into new, returning, and loyal based on their total numbers of previos purchases, and show the count of each segment.
with customer_type as (select customer_id, previous_purchases,
		case
		when previous_purchases = 1 then "New"
        when previous_purchases between 2 and 10 then "Returning"
        else "Loyal"
        end as customer_segment
        from cb)
        select customer_segment, count(*) as "Total_customers"
        from customer_type
        group by customer_segment;
        

-- Q7. Which 5 produts have the highest percentage of purchases with discount applied?
select item_purchased,
round(100*sum(case when discount_applied = "yes" then 1 else 0 end)/count(*),2) as discount_rate
from cb
group by item_purchased
order by discount_rate desc limit 5;


-- Q8. What are the top 3 most purchased products within each category?
with item_count as(
		select category, item_purchased,
        count(customer_id) as total_orders,
        row_number() over (partition by category order by count(customer_id)desc) as Item_rank
        from cb
        group by category, item_purchased)
        select item_rank, category, item_purchased, total_orders
        from item_count
        where item_rank <=3;
        
        
-- Q9. Are customers who are repeat buyers( more than 5 previous pruchases) also likely to subscribe?
select subscription_status,
count(customer_id) as repeat_buyers
from cb
where previous_purchases >5
group by subscription_status;


-- Q10. What is the revenue contribution of each age group?
select age_group, 
sum(purchase_amount) as total_revenue
from cb 
group by age_group
order by total_revenue desc;