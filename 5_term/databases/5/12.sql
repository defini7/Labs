drop table if exists stations_copy cascade;

create temporary table stations_copy (like stations including all);
insert into stations_copy select * from stations;

create or replace view v_big_stations as
select * from stations_copy
where max_cars >= 100
with check option;

update v_big_stations
set max_cars = max_cars + 1
where station_id = (select min(s.station_id) from stations_copy s);

-- ERROR:  new row violates check option for view "v_big_stations"
--update v_big_stations
--set max_cars = 99
