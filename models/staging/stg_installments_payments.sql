{{ config(materialized="view") }}

with source as (
	select *
	FROM {{source('home_credit','installments_payments') }}
),

renamed as (
	select
	-- identifier columns
	cast(sk_id_prev AS INT) AS sk_id_prev,
	cast(sk_id_curr AS INT) AS sk_id_curr,

	-- time columns
	cast(days_instalment::numeric AS INT) AS days_instalment,
	cast(days_entry_payment::numeric AS INT) AS days_entry_payment,

	-- amt columns
	cast(num_instalment_version::numeric AS INT) AS num_instalment_version,
	cast(num_instalment_number AS INT) AS num_instalment_number,
	cast(amt_instalment AS NUMERIC(18,2)) AS amt_instalment,
	cast(amt_payment AS NUMERIC(18,2)) AS amt_payment
FROM source
),
derived as (
SELECT 
	*,
	-- difference between expected installment and actual payment
	(amt_payment-amt_instalment) AS payment_diff,
	-- overdue days for the respective installment
	(days_entry_payment - days_instalment) AS days_overdue,
	-- payment ratio for installment (paid vs expected)
	amt_payment/nullif(amt_instalment,0) AS payment_ratio,
	-- flag overdue
	case when 
		days_entry_payment>days_instalment then true else false end AS is_overdue
FROM renamed
)
SELECT * FROM derived

	
