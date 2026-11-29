with
	not_canceled as (
		select order_id, station_from_id, created_at
		from orders
		where canceled_at is null
	),

	ranked_orders as (
		select
			order_id,
			station_from_id,
			created_at,
			row_number() over (partition by station_from_id order by created_at, order_id) as rk
		from not_canceled
	)

select
	o1.order_id, o1.station_from_id, o1.created_at,
	o2.order_id, o2.created_at, o2.created_at - o1.created_at
from ranked_orders o1
left join ranked_orders o2 on
	o1.station_from_id = o2.station_from_id and
	o2.rk = o1.rk + 1
order by o1.created_at, o1.station_from_id