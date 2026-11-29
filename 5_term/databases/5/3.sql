with
	top as (
		select station_id
		from stations
		order by station_id
		limit 50
	)
	
select t1.station_id as start_st, t2.station_id as finish_st,
	(case
		when t1.station_id = t2.station_id then 1
		else count(r.route_id)
	end)
	as num_routes
from top t1 cross join top t2
left join routes r on t1.station_id = r.station_from_id and t2.station_id = r.station_to_id
group by t1.station_id, t2.station_id
order by t1.station_id, t2.station_id