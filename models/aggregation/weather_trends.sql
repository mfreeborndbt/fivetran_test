{{
    config(
        materialized='view',
        tags=['aggregation', 'weather', 'trends']
    )
}}

with daily_weather as (
    select * from {{ ref('weather_daily') }}
),

-- Calculate 7-day and 30-day moving averages
trends as (
    select
        weather_date,
        avg_temperature_celsius,
        total_precipitation_mm,
        avg_wind_speed_kmh,
        
        -- 7-day moving averages
        avg(avg_temperature_celsius) over (
            order by weather_date 
            rows between 6 preceding and current row
        ) as temp_7day_moving_avg,
        
        avg(total_precipitation_mm) over (
            order by weather_date 
            rows between 6 preceding and current row
        ) as precip_7day_moving_avg,
        
        -- 30-day moving averages
        avg(avg_temperature_celsius) over (
            order by weather_date 
            rows between 29 preceding and current row
        ) as temp_30day_moving_avg,
        
        avg(total_precipitation_mm) over (
            order by weather_date 
            rows between 29 preceding and current row
        ) as precip_30day_moving_avg,
        
        -- Year-over-year comparison
        lag(avg_temperature_celsius, 365) over (order by weather_date) as temp_1year_ago,
        avg_temperature_celsius - lag(avg_temperature_celsius, 365) over (order by weather_date) 
            as temp_yoy_change,
        
        -- Seasonal indicators
        extract(month from weather_date) as month_of_year,
        extract(quarter from weather_date) as quarter,
        case
            when extract(month from weather_date) in (12, 1, 2) then 'Winter'
            when extract(month from weather_date) in (3, 4, 5) then 'Spring'
            when extract(month from weather_date) in (6, 7, 8) then 'Summer'
            else 'Fall'
        end as season,
        
        current_timestamp() as dbt_loaded_at
        
    from daily_weather
)

select * from trends

