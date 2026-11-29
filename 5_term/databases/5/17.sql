with
	not_canceled as (
		select
			order_id as o_id, station_from_id as st_id,
			coalesce((select station_name from stations where station_id = station_from_id), 'Неизвестная_станция') as st_name,
			revenue_per_car_rub * cars_required as revenue
		from orders
		where canceled_at is null
	)

select
	o_id, st_id, st_name, revenue,
	round(
		revenue * 100.0 / nullif(sum(revenue) over (partition by st_id), 0), 2
	) as part_percent
from not_canceled
order by st_name, o_id
