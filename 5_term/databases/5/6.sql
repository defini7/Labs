drop table if exists copy_stations;

create temporary table copy_stations (like stations including all);
insert into copy_stations select * from stations;

with
	rk_st as (
		select
			station_id,
			row_number() over (partition by max_cars order by station_id) as rn
		from copy_stations
	)

delete from copy_stations cs
where cs.station_id in (
	select rk_st.station_id from rk_st
	where rn > 1
);

select max_cars, count(*)
from copy_stations
group by max_cars
having count(*) > 1;