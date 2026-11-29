drop table if exists station_department_names;

create temporary table station_department_names (
    station_id character(6),
    st_name character varying(255),
    dep_name character varying(255),
    primary key (station_id, dep_name)
);

insert into station_department_names
select distinct s.station_id, s.station_name, d.department_name
from stations s cross join departments d
where length(s.station_name) - length(regexp_replace(lower(s.station_name), '[аеёиоуыэюя]', '', 'g')) = 5;