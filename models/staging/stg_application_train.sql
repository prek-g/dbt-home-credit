{{ config(materialized='view') }}

with source as (
    select * 
    from {{ source('home_credit', 'application_train') }}
),

renamed as (
    select
        -- identifiers
        cast(sk_id_curr as int) as sk_id_curr,

        -- target
        cast(target as int) as target,
        case when target::int = 1 then true else false end as is_default,

        -- demographics
        cast(days_birth::numeric as int) as days_birth,
        cast((-days_birth::numeric / 365.25) as int) as age_years,

        cast(days_employed as int) as days_employed,
        case 
            when days_employed::int < 365243 then round(-days_employed::numeric/365.25,2)
            else null
        end as employment_years,

        cast(days_registration::numeric as int) as days_registration,
        cast((-days_registration::numeric / 365.25) as numeric(10,2)) as years_registration,

        cast(days_id_publish::numeric as int) as days_publish,
        cast((-days_id_publish::numeric / 365.25) as numeric(10,2)) as years_publish,

        -- financials
        cast(amt_income_total as numeric(18,2)) as income_total,
        cast(amt_credit as numeric(18,2)) as credit_amount,
        cast(amt_annuity as numeric(18,2)) as annuity_amount,
        cast(amt_goods_price as numeric(18,2)) as goods_price,
        cast(cnt_children as int) as cnt_children,

        -- flag columns normalized
        case when flag_own_car = 'y' then true else false end as owns_car,
        case when flag_own_realty = 'y' then true else false end as owns_realty,
        case when flag_phone::int = 1 then true else false end as has_phone,
        case when flag_email::int = 1 then true else false end as has_email,
        case when flag_work_phone::int = 1 then true else false end as has_work_phone,
        case when flag_cont_mobile::int = 1 then true else false end as has_mobile,

        -- categorical columns normalized
        lower(name_contract_type) as contract_type,
        lower(code_gender) as gender,
        lower(name_income_type) as income_type,
        lower(name_education_type) as education_type,
        lower(name_family_status) as family_status,
        lower(name_housing_type) as housing_type,
        lower(occupation_type) as occupation_type,
        lower(organization_type) as organization_type,

        -- region & social circle columns
        cast(region_rating_client as int) as region_rating_client,
        cast(region_rating_client_w_city as int) as region_rating_client_w_city,
        cast(def_30_cnt_social_circle::numeric as int) as def_30_cnt_social_circle,
        cast(def_60_cnt_social_circle::numeric  as int) as def_60_cnt_social_circle,
        cast(obs_30_cnt_social_circle::numeric  as int) as obs_30_cnt_social_circle,
        cast(obs_60_cnt_social_circle::numeric  as int) as obs_60_cnt_social_circle
    from source
),

derived as (
    select
        *,
        credit_amount::numeric / nullif(income_total::numeric,0) as credit_to_income_ratio,
        annuity_amount::numeric / nullif(income_total::numeric,0) as annuity_to_income_ratio,
        def_30_cnt_social_circle::numeric / nullif(obs_30_cnt_social_circle::numeric,0) as def_obs_ratio_30,
        def_60_cnt_social_circle::numeric / nullif(obs_60_cnt_social_circle::numeric,0) as def_obs_ratio_60
    from renamed
)

select * from derived