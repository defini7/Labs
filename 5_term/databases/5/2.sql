select 'дорога' as group_kind, road_id as group_id, road_name as name_road_or_department, station_id, station_name as name_station
from roads r join lateral (
	select s.station_id, s.station_name
	from stations s
	join station_roads sr on sr.station_id = s.station_id
	where r.road_id = sr.road_id
	order by s.station_id
	limit 2
) on true

union

select 'отделение', department_id, department_name, station_id, station_name
from departments d join lateral (
	select s.station_id, s.station_name
	from stations s
	join station_departments sd on sd.station_id = s.station_id
	where d.department_id = sd.department_id
	order by s.station_id
	limit 2
) on true;