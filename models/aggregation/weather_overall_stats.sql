{{
    config(
        materialized='table',
        tags=['aggregation', 'weather', 'stats']
    )
}}

with daily_weather as (
    select * from {{ ref('weather_daily') }}
),

overall_stats as (
    select
        'Austin Weather' as location,
        min(weather_date) as first_observation_date,
        max(weather_date) as last_observation_date,
        datediff(day, min(weather_date), max(weather_date)) as days_of_data,
        
        -- All-time temperature records
        min(min_temperature_celsius) as record_low_temperature_celsius,
        max(max_temperature_celsius) as record_high_temperature_celsius,
        avg(avg_temperature_celsius) as overall_avg_temperature_celsius,
        
        -- All-time precipitation records
        max(max_hourly_precipitation_mm) as record_hourly_precipitation_mm,
        max(total_precipitation_mm) as record_daily_precipitation_mm,
        sum(total_precipitation_mm) as total_precipitation_all_time_mm,
        avg(total_precipitation_mm) as avg_daily_precipitation_mm,
        
        -- Wind records
        max(max_wind_gusts_kmh) as record_wind_gust_kmh,
        avg(avg_wind_speed_kmh) as overall_avg_wind_speed_kmh,
        
        -- Frequency statistics
        sum(had_precipitation) as total_days_with_precipitation,
        sum(had_snowfall) as total_days_with_snowfall,
        sum(had_hot_day) as total_days_over_30c,
        sum(had_freezing_temp) as total_days_with_freezing,
        
        -- Percentages
        round(100.0 * sum(had_precipitation) / count(*), 2) as pct_days_with_precipitation,
        round(100.0 * sum(had_hot_day) / count(*), 2) as pct_days_over_30c,
        round(100.0 * sum(had_freezing_temp) / count(*), 2) as pct_days_with_freezing,
        
        -- Data quality
        sum(observation_count) as total_observations,
        
        current_timestamp() as dbt_loaded_at
        
    from daily_weather
)

select * from overall_stats

