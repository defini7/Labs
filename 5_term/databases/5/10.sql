with recursive
	order_years as (
		select distinct extract(year from birth_date) as birth_year, oc.order_id from order_controls oc
		where birth_date is not null and oc.order_id between 1 and 50
		and exists (select 1 from orders o where oc.order_id = o.order_id)
	),

	ranked_orders as (
		select
			birth_year, order_id,
			row_number() over (partition by birth_year order by order_id) as rnk
		from order_years
	),

	product as (
		-- база
		select
			birth_year,
			order_id,
			order_id::numeric as res,
			1::numeric as rnk
		from ranked_orders
		where rnk = 1

		union all

		-- шаг
		select
			p.birth_year,
			ro.order_id,
			p.res * ro.birth_year::numeric as res,
			ro.rnk
		from product p
		join ranked_orders ro
		on p.birth_year = ro.birth_year and ro.rnk = p.rnk + 1
	)

select birth_year, res
from (
    select
        birth_year,
        res,
        row_number() over (partition by birth_year order by rnk desc) as final_rnk
    from product
)
where final_rnk = 1
order by birth_year;

	