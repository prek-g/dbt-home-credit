{{ config(materialized="view") }}

with bureau as (
    select *
    from {{ ref('stg_bureau') }}
),

aggregated as (
    select
        sk_id_curr,

        -- volume
        count(*) as total_credits,
        sum(amt_credit_sum) as total_credit_amount,
        sum(amt_credit_sum_debt) as total_debt_amount,
        sum(amt_credit_sum_limit) as total_limit_amount,

        -- delinquency
        sum(case when credit_day_overdue > 0 then 1 else 0 end) as overdue_credits_count,
        avg(case when credit_day_overdue > 0 then credit_day_overdue else null end) as avg_days_overdue,
        max(case when credit_day_overdue > 0 then credit_day_overdue else null end) as max_days_overdue,

        -- status flags
        sum(case when credit_active='active' then 1 else 0 end) as active_credits_count,
        sum(case when credit_active='closed' then 1 else 0 end) as closed_credits_count,

        -- ratios
        sum(amt_credit_sum_debt)/nullif(sum(amt_credit_sum),0) as debt_to_credit_ratio,
        sum(amt_credit_sum_overdue)/nullif(sum(amt_credit_sum),0) as overdue_to_credit_ratio,
        sum(amt_credit_sum_limit)/nullif(sum(amt_credit_sum),0) as limit_to_credit_ratio,

        -- credit prolongations
        sum(cnt_credit_prolong) as total_prolongs,

        -- annuity
        avg(annuity_amount) as avg_annuity_amount,
        max(annuity_amount) as max_annuity_amount

    from bureau
    group by sk_id_curr
)

select * from aggregated
