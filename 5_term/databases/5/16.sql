-- order_id, station_from_id, created_at, prev_order_id, time_between_creation

-- canceled_at is null -> prev(order_id), time_between_creation
-- order by created_at, order_id

-- 1: prev_order_id = time_between_creation = NULL

with recursive
	not_canceled as (
		select order_id, station_from_id, created_at
		from orders
		where canceled_at is null and created_at is not null
	),

	ranked_orders as (
		select
			order_id, station_from_id, created_at,
			row_number() over (partition by station_from_id order by created_at, order_id) as rnk
		from not_canceled
	),

	grabbed_data as (
		-- база
		select
			order_id,
			station_from_id,
			created_at,
			null::bigint as prev_order_id,
			null::interval as inter,
			rnk
		from ranked_orders
		where rnk = 1

		union all

		-- шаг
		select
			nc.order_id as order_id,
			nc.station_from_id as station_from_id,
			nc.created_at as created_at,
			gd.order_id as prev_order_id,
			(nc.created_at - gd.created_at) as inter,
			nc.rnk as rnk
		from grabbed_data gd
		join ranked_orders nc
		on gd.station_from_id = nc.station_from_id and nc.rnk = gd.rnk + 1
	)

select * from grabbed_data
order by created_at, order_id;