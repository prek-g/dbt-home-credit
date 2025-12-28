{{config(materialized = 'view')}}

with source as (
	select * 
	from {{source('home_credit', 'bureau')}} 
),
renamed as (
	select
		-- identifier columns
		cast(sk_id_curr AS INT) AS sk_id_curr,
		cast(sk_id_bureau AS INT) AS sk_id_bureau,

		-- categorical columns
		lower(credit_active) AS credit_active,
		lower(credit_currency) AS credit_currency,
		lower(credit_type) AS credit_type,

		-- time related columns
		cast(days_credit AS INT) AS days_credit,
		cast(credit_day_overdue AS INT) AS credit_day_overdue,
		cast(days_credit_enddate::numeric AS INT) AS days_credit_enddate,
		cast(days_enddate_fact::numeric AS INT) AS days_enddate_fact,
		cast(days_credit_update AS INT) AS days_credit_update,

		-- amounts
		cast(amt_credit_max_overdue AS numeric(18,2)) AS amt_credit_max_overdue,
		cast(cnt_credit_prolong AS numeric(18,2)) AS cnt_credit_prolong,
		cast(amt_credit_sum AS numeric(18,2)) AS amt_credit_sum,
		cast(amt_credit_sum_debt AS numeric(18,2)) AS amt_credit_sum_debt,
		cast(amt_credit_sum_limit AS numeric(18,2)) AS amt_credit_sum_limit,
		cast(amt_credit_sum_overdue AS numeric(18,2)) AS amt_credit_sum_overdue,
		cast(amt_annuity AS numeric(18,2)) AS annuity_amount
		FROM source
),
derived as (
	select
		*,
		(days_credit_enddate - days_credit) as scheduled_duration_days,
		(days_enddate_fact - days_credit)   as actual_duration_days,
		amt_credit_sum_debt/nullif(amt_credit_sum,0) AS debt_to_credit_ratio,
		amt_credit_sum_limit/nullif(amt_credit_sum,0) AS limit_to_credit_ratio,
		amt_credit_sum_overdue/nullif(amt_credit_sum,0) AS overdue_to_credit_ratio

FROM renamed
)
SELECT * FROM derived
