{{
    config(
        materialized='table',
        tags=['aggregation', 'weather', 'monthly']
    )
}}

with daily_weather as (
    select * from {{ ref('weather_daily') }}
),

monthly_summary as (
    select
        date_trunc('month', weather_date) as weather_month,
        
        -- Temperature statistics
        avg(avg_temperature_celsius) as avg_temperature_celsius,
        min(min_temperature_celsius) as min_temperature_celsius,
        max(max_temperature_celsius) as max_temperature_celsius,
        stddev(avg_temperature_celsius) as temperature_stddev,
        
        -- Precipitation totals
        sum(total_precipitation_mm) as total_precipitation_mm,
        sum(total_rain_mm) as total_rain_mm,
        sum(total_snowfall_cm) as total_snowfall_cm,
        avg(total_precipitation_mm) as avg_daily_precipitation_mm,
        max(max_hourly_precipitation_mm) as max_precipitation_mm,
        
        -- Days with specific conditions
        sum(had_precipitation) as days_with_precipitation,
        sum(had_snowfall) as days_with_snowfall,
        sum(had_hot_day) as days_over_30c,
        sum(had_freezing_temp) as days_with_freezing,
        
        -- Wind statistics
        avg(avg_wind_speed_kmh) as avg_wind_speed_kmh,
        max(max_wind_gusts_kmh) as max_wind_gusts_kmh,
        
        -- Humidity and pressure
        avg(avg_relative_humidity_pct) as avg_relative_humidity_pct,
        avg(avg_pressure_sea_level_hpa) as avg_pressure_sea_level_hpa,
        
        -- Cloud cover
        avg(avg_cloud_cover_pct) as avg_cloud_cover_pct,
        
        -- Data quality
        count(*) as days_in_month,
        sum(observation_count) as total_observations,
        
        current_timestamp() as dbt_loaded_at
        
    from daily_weather
    group by 1
)

select * from monthly_summary

