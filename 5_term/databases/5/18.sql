with
	total_cars as (
		select
			station_id, period_number,
			sum(cars_count) as cars
		from dislocations
		where period_number is not null
		group by station_id, period_number
	),

	periods_avg as (
		select
			station_id,
			period_number,
			cars,
			avg(cars) over (
				partition by station_id
				order by period_number
				rows between 2 preceding and current row) as average
		from total_cars
	)

select
	pa.station_id,
	s.station_name,
	pa.period_number,
	pa.cars,
	pa.average
from periods_avg pa
left join stations s on s.station_id = pa.station_id
order by s.station_name, pa.period_number;