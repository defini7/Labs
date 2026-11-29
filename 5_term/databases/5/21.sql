with
	not_canceled as (
		select
			order_id,
			station_from_id,
			created_at,
			cars_required
		from orders
		where canceled_at is null
	),

	-- время предыдущих заявок на станциях
	with_prev_time as (
		select
			order_id,
			station_from_id,
			created_at,
			cars_required,
			lag(created_at) over (
				partition by station_from_id
				order by created_at, order_id
			) as prev_created_at
		from not_canceled
	),

	-- смотрим где начинается новая серия
	series_flags as (
		select
			order_id,
			station_from_id,
			created_at,
			cars_required,
			-- если предыдущей заявки нет или разница больше 6 часов, начинаем новую серию
			(case when prev_created_at is null or (created_at - prev_created_at) > '6 hours'::interval
			then 1 else 0 end) as is_new_series
		from with_prev_time
	),

	-- каждой серии присваиваем номер
	numbered_series as (
		select
			order_id,
			station_from_id,
			created_at,
			cars_required,
			sum(is_new_series) over (
				partition by station_from_id 
				order by created_at, order_id
			) as series_num
		from series_flags
	),

	-- группируем по станции и номеру серии
	grouped_series as (
		select
			station_from_id,
			series_num,
			min(created_at) as start_time,
			max(created_at) as end_time,
			count(*) as orders_count,
			sum(cars_required) as total_cars
		from numbered_series
		group by station_from_id, series_num
	)

select
	gs.station_from_id,
	coalesce(s.station_name, 'Неизвестная_станция') as station_name,
	gs.series_num,
	gs.start_time,
	gs.end_time,
	gs.orders_count,
	gs.total_cars
from grouped_series gs
join stations s on s.station_id = gs.station_from_id
where gs.orders_count >= 3 -- оставляем только серии из 3 и более заявок
order by gs.station_from_id, gs.start_time;