with
	stations_with_multiple_notcanceled_orders as (
		select distinct
			o1.station_from_id as station_id, o1.order_id,
			(o1.load_time_hours_per_car + o1.unload_time_hours_per_car) as time_per_car,
			cars_required
		from orders o1
		where o1.canceled_at is null and
			(
				select count(*) from orders o2
				where o2.station_from_id = o1.station_from_id
					and o2.canceled_at is null) > 1
	),
	sorted_orders as (
		select
			station_id, order_id, time_per_car,
			sum(cars_required) over (
				partition by station_id
				order by time_per_car, order_id
				rows between unbounded preceding and current row) as running_cars
		from stations_with_multiple_notcanceled_orders
	)
	
select
    station_id,
    order_id,
    time_per_car,
    running_cars
from sorted_orders
order by station_id, time_per_car, order_id;