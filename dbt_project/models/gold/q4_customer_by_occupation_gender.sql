with source as(
    select *
    from {{ ref('slv_customer') }}
)

select
	occupation,
	sum(
		case
			when gender = 'Male' then 1 else 0
		end
	) as Males,
	sum(
	case
		when gender = 'Female' then 1 else 0
	end
) as Females,
	sum(
		case
			when gender = 'Unknown' then 1 else 0
		end
	) as Unknowns
from source
group by occupation