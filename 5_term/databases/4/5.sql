create temporary table routes_copy (like routes including all);
insert into routes_copy select * from routes;

update routes_copy r
set avg_cost_rub = round(1.35 * r.avg_cost_rub, 3)
where r.station_from_id in (
	select station_id from stations
	where min_cars > 0
)