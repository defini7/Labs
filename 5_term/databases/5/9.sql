with
	routes_start_dicloc as (
		select distinct r.route_id from routes r
		join dislocations d on r.station_from_id = d.station_id
	),
	routes_end_mustdo_notcanceled_orders as (
		select distinct r.route_id from routes r
		join orders o on r.station_to_id = o.station_from_id
		where o.must_do = true and o.canceled_at is null
	),
	common_routes as (
		select * from routes_start_dicloc intersect
		select * from routes_end_mustdo_notcanceled_orders
	)
select count(*) as common_count from common_routes;