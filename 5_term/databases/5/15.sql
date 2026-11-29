with recursive
	-- ищем сначала сотрудника без начальника, а потом спускаемся по цепочке подчиненных
	org_tree as (
		-- база
	    select
	        p.pass_id as root_id,
	        p.pass_id as current_id,
	        array[p.pass_id]::text[] as path_ids,
	        array[p.surname || ' ' || p.first_name] as path_names,
	        1 as num_persons
	    from persons p
	    where p.supervisor_id is null
	
	    union all
	
	    -- шаг
	    select
	        ot.root_id,
	        p.pass_id as current_id,
	        ot.path_ids || p.pass_id as path_ids,
	        ot.path_names || (p.surname || ' ' || p.first_name) as path_names,
	        ot.num_persons + 1 as num_persons
	    from org_tree ot
		-- ищем сотрудников, чьим руководителем является текущий сотрудник
	    join persons p on p.supervisor_id = ot.current_id
	    -- сотрудник не должен повторяться в цепочке
	    where not p.pass_id = any(ot.path_ids)
	),

	max_chain as (
	    select max(num_persons) as max_len
	    from org_tree
	)
	
select
    path_names,
    num_persons
from org_tree, max_chain
-- смотрим по максимальной длине (мб, несколько?)
where num_persons = max_len
order by path_ids;