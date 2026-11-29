with
	-- все неотмененные заявки
	not_canceled as (
		select order_id, station_from_id, must_do
		from orders
		where canceled_at is null
	),
	
	-- станции из дислокаций
	with_disloc as (
		select distinct station_id
		from dislocations
	),

	-- коды станций, для которых не отменены заказы
	stat_to_not_canceled as (
		select distinct station_to_id as station_id
		from orders
		where canceled_at is null
	),

	-- станции, которые подходят в качестве начальной точки маршрута
	valid_start_stations as (
	    select station_id from stations_with_dislocation
	    union
	    select station_id from stations_to_of_orders
	),

	-- обязательные неотмененные заявки без прямого маршрута
	orders_without_direct_route as (
	    select o.order_id, o.station_from_id
	    from valid_orders o
	    where o.must_do = true
			and not exists (
				-- проверяем, есть ли прямой маршрут от станции дислокации к station_from_id
				select 1
				from routes r
				join dislocations d on d.station_id = r.station_from_id
				where r.station_to_id = o.station_from_id
			)
	),

	-- подводящие маршруты
	feeder_routes as (
	    select
	        o.order_id,
	        r.route_id,
	        r.avg_cost_rub,
	        row_number() over (
	            partition by o.order_id 
	            order by r.avg_cost_rub asc, r.route_id asc
	        ) as rn
	    from orders_without_direct_route o
	    join routes r on r.station_to_id = o.station_from_id
	    join valid_start_stations vss on vss.station_id = r.station_from_id
	)

select
    order_id,
    route_id,
    avg_cost_rub
from feeder_routes
where rn <= 4
order by order_id, rn;