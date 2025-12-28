{{ config(materialized='table') }}

with application as (
    select * from {{ ref('stg_application_train') }} as app
),
installments as (
    select 
        sk_id_curr,
        total_installments,
        avg_days_overdue,
        late_installments,
        max_days_overdue,
        total_instalment_amount,
        total_paid_amount,
        total_underpaid_amount,
        avg_payment_ratio,
        std_payment_ratio,
        zero_payment_cnt,
        pct_late_installments,
        ever_late
    from {{ ref('int_installments_risk') }} as ip
),
bureau as (
    select
        sk_id_curr,
        total_credits,
        total_credit_amount,
        total_debt_amount,
        total_limit_amount,
        overdue_credits_count,
        avg_days_overdue as bureau_avg_days_overdue,
        max_days_overdue as bureau_max_days_overdue,
        active_credits_count,
        closed_credits_count,
        debt_to_credit_ratio,
        overdue_to_credit_ratio,
        limit_to_credit_ratio,
        total_prolongs,
        avg_annuity_amount,
        max_annuity_amount
    FROM {{ref('int_bureau_risk')}} as b
)

select
    app.*,
    ip.total_installments,
    ip.avg_days_overdue,
    ip.late_installments,
    ip.max_days_overdue,
    ip.total_instalment_amount,
    ip.total_paid_amount,
    ip.total_underpaid_amount,
    ip.avg_payment_ratio,
    ip.std_payment_ratio,
    ip.zero_payment_cnt,
    ip.pct_late_installments,
    ip.ever_late,
    b.total_credits,
    b.total_credit_amount,
    b.total_debt_amount,
    b.total_limit_amount,
    b.overdue_credits_count,
    b.bureau_avg_days_overdue,
    b.bureau_max_days_overdue,
    b.active_credits_count,
    b.closed_credits_count,
    b.debt_to_credit_ratio,
    b.overdue_to_credit_ratio,
    b.limit_to_credit_ratio,
    b.total_prolongs,
    b.avg_annuity_amount,
    b.max_annuity_amount
from application app
left join installments ip on app.sk_id_curr = ip.sk_id_curr
left join bureau b on app.sk_id_curr = b.sk_id_curr
