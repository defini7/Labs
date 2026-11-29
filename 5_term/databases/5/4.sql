with grouped_data as (
    select distinct
        case
            when period_number < 0 then 'Отрицательные'
            else period_number::text
        end as group_name,
        station_id
    from dislocations
    where period_number between 10 and 15 or period_number < 0
    group by
        case
            when period_number < 0 then 'Отрицательные'
            else period_number::text
        end,
        station_id
)
select
    group_name,
    count(*) as st_count,
    sum(length(s.station_name)) as len_sum
from grouped_data gd
join stations s on s.station_id = gd.station_id
group by group_name
order by len_sum desc, group_name;