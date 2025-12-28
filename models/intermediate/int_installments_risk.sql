{{ config(materialized="view")}}

with installments as (
    SELECT
        sk_id_curr,
        days_overdue,
        days_instalment,
        days_entry_payment,
        amt_instalment,
        amt_payment,
        payment_diff,
        is_overdue,
        payment_ratio
    FROM {{ref('stg_installments_payments')}}
),
aggregated as (
    select
        -- identifier
        sk_id_curr,
        -- nuber of installments
        count(*) as total_installments,
        -- delinquency
        avg(case when days_overdue > 0 then days_overdue else null end) as avg_days_overdue,
        sum(case when is_overdue=true then 1 else 0 end) as late_installments,
        max(case when days_overdue>0 then days_overdue else null end) as max_days_overdue,
        --amounts
        sum(amt_instalment) as total_instalment_amount,
        sum(amt_payment) as total_paid_amount,
        sum(case when amt_payment<amt_instalment
            THEN amt_instalment - amt_payment
            ELSE NULL END) AS total_underpaid_amount,
        --payment behavior
        avg(payment_ratio) as avg_payment_ratio,
        stddev(payment_ratio) as std_payment_ratio,
        sum(case when amt_payment=0 then 1 else 0 end) as zero_payment_cnt,
        --recency
        max(days_instalment) as max_installment_days

    FROM installments
    GROUP BY sk_id_curr
),
final as (
    select
        *,
        late_installments::numeric/nullif(total_installments,0) as pct_late_installments,
        case when late_installments > 0 then true else false end as ever_late
    FROM aggregated
)
select * from final
