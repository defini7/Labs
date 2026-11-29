select * from (
	select distinct
		route_id, avg_cost_rub,
		dense_rank() over (order by avg_cost_rub) as rnk
	from routes)
where rnk in (2, 4, 10)
order by rnk;
