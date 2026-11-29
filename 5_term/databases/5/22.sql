with recursive 
    -- начинаем с каждого сотрудника как с потенциального руководителя
    hierarchy as (
        -- база (каждый сотрудник является сам себе руководителем 0-го уровня)
        select 
            p.pass_id as root_manager_id,
            p.pass_id as employee_id,
            array[p.pass_id] as path
        from persons p

        union all

        -- шаг (ищем подчиненных)
        select
            h.root_manager_id,
            p.pass_id as employee_id,
            h.path || p.pass_id as path
        from hierarchy h
        join persons p on p.supervisor_id = h.employee_id
        where not p.pass_id = any(h.path)
    ),
    
    -- исключаем самого руководителя
    subordinates_only as (
        select root_manager_id, employee_id
        from hierarchy
        where root_manager_id <> employee_id
    ),

    -- собираем заявки, контролируемые подчиненными
    subordinate_orders as (
        select distinct
            so.root_manager_id,
            oc.order_id
        from subordinates_only so
        join order_controls oc on oc.pass_id = so.employee_id
        join orders o on o.order_id = oc.order_id
        where o.canceled_at is null
    ),

    -- считаем статистику по каждому руководителю
    manager_stats as (
        select
            p.pass_id,
            p.surname,
            -- считаем уникальных подчиненных
            (select count(distinct employee_id) 
            from subordinates_only so 
            where so.root_manager_id = p.pass_id) as sub_count,
            coalesce(count(so.order_id), 0) as orders_count,
            coalesce(sum(o.cars_required), 0) as total_cars
        from persons p
        left join subordinate_orders so on so.root_manager_id = p.pass_id
        left join orders o on o.order_id = so.order_id
        group by p.pass_id, p.surname
    ),
    
    ranked_managers as (
        select
            pass_id,
            surname,
            sub_count,
            orders_count,
            total_cars,
            dense_rank() over (order by orders_count desc) as rnk
        from manager_stats
    )

select
    pass_id,
    surname,
    sub_count,
    orders_count,
    total_cars
from ranked_managers
where rnk <= 3
order by rnk, surname;