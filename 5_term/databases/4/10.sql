select 
    station_to_id, 
    senders_count,
    case 
        when rn_max <= 4 and rn_min <= 4 then 'макс./мин.'
        when rn_max <= 4 then 'макс.'
        when rn_min <= 4 then 'мин.'
    end as mark
from (
    select
        station_to_id, 
        senders_count,
        row_number() over (order by senders_count desc, station_to_id asc) as rn_max,
        row_number() over (order by senders_count asc, station_to_id asc) as rn_min
    from (
        select
            station_to_id, 
            count(distinct station_from_id) as senders_count
        from orders
        group by station_to_id
    )
)
where rn_max <= 4 or rn_min <= 4
order by
    case when rn_max <= 4 then 1 else 2 end,
    senders_count desc, 
    station_to_id asc;