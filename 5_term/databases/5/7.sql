-- 🤯🤯🤯🤯🤯🤯🤯🤯🤯🤯🤯🤯🤯🤯🤯

create or replace view v_selected_routes as
with

-- неотменённые заявки
valid_orders as (
    select distinct
        station_from_id,
        must_do
    from orders
    where canceled_at is null
),

-- от станции дислокации к станции отправления заявки
candidate_routes as (
    select distinct
        d.dislocation_id,
        r.route_id,
        r.avg_cost_rub,
        vo.must_do
    from dislocations d
    join valid_orders vo on vo.station_from_id = d.station_id
    join routes r on r.station_from_id = d.station_id and r.station_to_id = vo.station_from_id
),

-- ранжируем маршруты отдельно для обязательных (дорогие) и необязательных (дешёвые)
ranked_routes as (
    -- самые дорогие для обязательных
    select
        dislocation_id,
        route_id,
        'обязательно' as category,
        row_number() over (
            partition by dislocation_id
            order by avg_cost_rub desc, route_id asc
        ) as rn
    from candidate_routes
    where must_do = true

    union all

    -- самые дешёвые для необязательных
    select
        dislocation_id,
        route_id,
        'необязательно' as category,
        row_number() over (
            partition by dislocation_id
            order by avg_cost_rub asc, route_id asc
        ) as rn
    from candidate_routes
    where must_do = false
),

-- топ-5 в каждой категории
top_routes as (
    select dislocation_id, route_id, category
    from ranked_routes
    where rn <= 5
);

select
    d.dislocation_id,
    s.station_name,
    count(tr.route_id) filter (where tr.category = 'обязательно') as mandatory_routes,
    count(tr.route_id) filter (where tr.category = 'необязательно') as optional_routes,
    count(tr.route_id) filter (where tr.category = 'обязательно') +
	count(tr.route_id) filter (where tr.category = 'необязательно') as total_routes
from dislocations d
join stations s on s.station_id = d.station_id
left join top_routes tr on tr.dislocation_id = d.dislocation_id
group by d.dislocation_id, s.station_name;