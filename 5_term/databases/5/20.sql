drop table if exists routes1;
drop table if exists routes2;

create temporary table routes1 (route_id int primary key);
create temporary table routes2 (route_id int primary key);

insert into routes1
select distinct route_id from routes where station_to_id in (
	select station_from_id from orders
	where canceled_at is null and must_do = true
);

insert into routes2
select distinct route_id from routes where station_to_id in (
	select station_from_id from orders
	where canceled_at is null and must_do = false
);

select
	count(*) filter (where r1.route_id is not null and r2.route_id is null),
	count(*) filter (where r1.route_id is not null and r2.route_id is not null),
	count(*) filter (where r1.route_id is null and r2.route_id is not null)
from routes1 r1 full join routes2 r2 on r1.route_id = r2.route_id;

