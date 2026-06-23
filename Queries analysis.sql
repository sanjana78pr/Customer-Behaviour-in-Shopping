-- Do subscribed customers spend more? Compare average spend and total revenue b/w subscribers and non-subscribers?
select subscription_status,
Count(customer_id) as total_customers,
Round(Avg(purchase_amount)) as average_spend,
Round(sum(purchase_amount)) as total_revenue 
from customer
group by subscription_status
order by total_revenue, average_spend desc;

--which 5 products have the highest percentage of purchases with discounts applied?
select item_purchased,
Round(100* sum(case when discount_applied = 'Yes' then 1 else 0 End)/count(*),2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5;

--segment customers into new, returning, and loyal based on their total number of previous purchases, and show the count of each segment.

with customer_type as(
select customer_id, previous_purchases, 
case
     when previous_purchases = 1 then 'New'
	 when previous_purchases between 2 and 10 then 'Returning'
	 else 'loyal'
	 end as customer_segment
from customer
)

select customer_segment, count(*) as "Number of customers"
from customer_type
group by customer_segment


--what are the top 3 most purchase products within each category?
with item_counts as(
select category, item_purchased, count(customer_id) as total_orders,
ROW_NUMBER() over(partition by category order by count(customer_id) desc) as item_rank
from customer
group by category, item_purchased
)
select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank <= 3

--Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
select subscription_status,
count(customer_id) as repeat_buyers
from customer
where previous_purchases > 5
group by subscription_status
)

-- what is the revenue contribution of each age group?
select age_group,
sum(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc;