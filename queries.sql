-- state_late_delivery_and_reviews



with one_review as (
select order_id,
min(review_id) as review_id,
min(review_score) as review_score
from order_reviews
group by order_id
)
select c.customer_state,
count(o.order_id) as total_orders_count,
count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)> 0  and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <= 7) as "<=7days_late",
count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) > 7 and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <=14) as "8-14days_late",
count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>14 ) as ">14days_late",
round(count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>0  and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <= 7)*100.0/count(o.order_id),2) as "<=7days_late_pct",
round(count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)> 7 and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)<= 14)*100.0/count(o.order_id),2) as "8-14days_late_pct",
round(count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>14)*100.0/count(o.order_id),2) as ">14days_late_pct",
median(ore.review_score) filter(where cast(o.order_delivered_customer_date as date)<=cast(o.order_estimated_delivery_date as date)) as median_ontime_review_score,
median(ore.review_score) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>0 and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <=7) as "<=7days_late_median_review",
median(ore.review_score) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) >7 and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <=14) as "8-14days_late_median_review",
median(ore.review_score) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>14 ) as ">14days_late_median_review",
round((count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>0  and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <= 7 )*100.0/count(o.order_id)) +
(count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) > 7  and cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date) <= 14 )*100.0/count(o.order_id))+
(count(o.order_id) filter(where cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)>14 )*100.0/count(o.order_id)),2) as total_pct_late,
count(ore.review_id) filter(where ore.review_score in (1,2)) as bad_review,
count(ore.review_id) filter(where ore.review_score=3) as mid_review,
count(ore.review_id) filter(where ore.review_score in (4,5)) as good_review,
count(o.order_id) filter(where (cast(o.order_delivered_customer_date as date)<=cast(o.order_estimated_delivery_date as date) and o.order_delivered_customer_date is not null)) as ontime_count,
count(o.order_id) filter(where (cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)) and o.order_delivered_customer_date is not null) as late_count,
count(o.order_id) filter(where (cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)) and ore.review_score in (1,2) and o.order_delivered_customer_date is not null) as bad_late_count,
count(o.order_id) filter(where (cast(o.order_delivered_customer_date as date)<=cast(o.order_estimated_delivery_date as date)) and o.order_delivered_customer_date is not null and ore.review_score in(1,2)) as bad_ontime_count,
round(count(o.order_id) filter(where (cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)) and o.order_delivered_customer_date is not null and ore.review_score in (1,2))*100.0/count(ore.review_id) filter(where ore.review_score in (1,2)),2) as bad_late_pct,
round(count(o.order_id) filter(where (cast(o.order_delivered_customer_date as date)<=cast(o.order_estimated_delivery_date as date)) and o.order_delivered_customer_date is not null and ore.review_score in (1,2))*100.0/count(ore.review_id) filter(where ore.review_score in (1,2)),2) as bad_ontime_pct,
round(count(ore.review_id) filter(where ore.review_score in (1,2))*100.0/count(o.order_id),2) as bad_review_pct
from customers c 
inner join orders o on c.customer_id=o.customer_id
inner join one_review ore on o.order_id=ore.order_id
where o.order_delivered_customer_date is not null
group by c.customer_state
order by total_orders_count desc;





--route_late_delivery_vs_seller_handover


with unique_order_id as(
select order_id,min(seller_id) as seller_id,max(shipping_limit_date) as shipping_limit_date
from order_items
group by order_id
having count(distinct seller_id)=1
),
main_table as(
select s.seller_state,
c.customer_state,
count(*) filter(where cast(u.shipping_limit_date as date)<cast(o.order_delivered_carrier_date as date)) as total_delay_seller_count,
count(*) as total_count,
round(count(*) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date))*100.0/count(*),2) as late_pct,
round(count(*) filter(where cast(u.shipping_limit_date as date)<cast(o.order_delivered_carrier_date as date))*100.0/count(*),2) as seller_delay_pct,
count(*) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)) as late_del_count,
round(count(*) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date) and cast(u.shipping_limit_date as date)<cast(o.order_delivered_carrier_date as date))*100.0/nullif(count(*) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)),0),2) as late_deliveries_seller_pct
from unique_order_id u 
inner join sellers s on s.seller_id=u.seller_id
inner join orders o on o.order_id=u.order_id
inner join customers c on c.customer_id=o.customer_id
where o.order_delivered_customer_date is not null and o.order_delivered_carrier_date is not null
group by s.seller_state,c.customer_state
having total_count>=500
order by total_count desc
)
select * ,
median(case when seller_state=customer_state then late_deliveries_seller_pct end) over() as intra_state_late_deliveries_seller_pct,
median(case when seller_state!=customer_state then late_deliveries_seller_pct end) over() as inter_state_late_deliveries_seller_pct
from main_table;


--seller_accountable_late_days

with unique_order_id as(
select order_id,min(seller_id) as seller_id,max(shipping_limit_date) as shipping_limit_date
from order_items
group by order_id
having count(distinct seller_id)=1
),
main_table as(
select count(*) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)) as total_delay_counts,
median(cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)) as median_delay_days,
median(cast(o.order_delivered_carrier_date as date)-cast(u.shipping_limit_date as date)) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date) and cast(o.order_delivered_carrier_date as date) > cast(u.shipping_limit_date as date)) as seller_late_days_within_latedays,
round(sum(cast(o.order_delivered_carrier_date as date)-cast(u.shipping_limit_date as date)) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date) and cast(o.order_delivered_carrier_date as date) > cast(u.shipping_limit_date as date))*100.0/sum(cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)),2) as seller_late_pct_share,
round(sum(least(cast(o.order_delivered_carrier_date as date)-cast(u.shipping_limit_date as date) ,cast(o.order_delivered_customer_date as date) - cast(o.order_estimated_delivery_date as date))) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date) and cast(o.order_delivered_carrier_date as date) > cast(u.shipping_limit_date as date))*100.0/sum(cast(o.order_delivered_customer_date as date)-cast(o.order_estimated_delivery_date as date)) filter(where cast(o.order_delivered_customer_date as date)>cast(o.order_estimated_delivery_date as date)),2) as days_customer_got_late,
(case when s.seller_state=c.customer_state then 'intra_state' else 'inter_state' end) as intra_or_inter_state
from unique_order_id u 
inner join orders o on o.order_id=u.order_id
inner join sellers s on s.seller_id=u.seller_id
inner join customers c on c.customer_id=o.customer_id
where o.order_delivered_customer_date is not null and o.order_delivered_carrier_date is not null
group by (case when s.seller_state=c.customer_state then 'intra_state' else 'inter_state' end) 
)
select intra_or_inter_state,
sum(total_delay_counts) as total_delay_counts,
median(seller_late_pct_share) as median_seller_late_pct_share,
median(days_customer_got_late) as median_days_customer_got_late
from main_table
group by intra_or_inter_state;



