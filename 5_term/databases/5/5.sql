create temporary table stations_copy (like stations including all);
insert into stations_copy select * from stations;

create temporary table dislocations_copy (like dislocations including all);
insert into dislocations_copy select * from dislocations;

insert into stations_copy
values ('007777', 'Горки-1', 0, 600);

insert into dislocations_copy
values (5555, 337755, false, 1, 1, 1, 'от 0 до 6');

select s.station_id, d.dislocation_id
from stations_copy s full join dislocations_copy d
on s.station_id = d.station_id
where s.station_id is null or d.station_id is null
order by coalesce(s.station_id, d.station_id), d.dislocation_id;