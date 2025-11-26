{{
    config(
        materialized='table',
        tags=['marts', 'weather', 'hourly']
    )
}}

with weather as (
    select * from {{ ref('stg_austin_weather') }}
),

hourly_aggregates as (
    select
        date_trunc('hour', record_time_utc) as weather_hour,
        
        -- Temperature
        avg(temperature_celsius) as avg_temperature_celsius,
        max(temperature_celsius) as max_temperature_celsius,
        min(temperature_celsius) as min_temperature_celsius,
        avg(apparent_temperature_celsius) as avg_apparent_temperature_celsius,
        
        -- Precipitation
        sum(precipitation_mm) as total_precipitation_mm,
        sum(rain_mm) as total_rain_mm,
        sum(showers_mm) as total_showers_mm,
        sum(snowfall_cm) as total_snowfall_cm,
        
        -- Wind
        avg(wind_speed_kmh) as avg_wind_speed_kmh,
        max(wind_speed_kmh) as max_wind_speed_kmh,
        max(wind_gusts_kmh) as max_wind_gusts_kmh,
        
        -- Other conditions
        avg(relative_humidity_pct) as avg_relative_humidity_pct,
        avg(pressure_sea_level_hpa) as avg_pressure_sea_level_hpa,
        avg(cloud_cover_pct) as avg_cloud_cover_pct,
        
        -- Most common weather code for the hour
        mode(weather_code) as weather_code,
        
        -- Day/night
        max(is_day) as is_daytime,
        
        count(*) as observation_count,
        
        current_timestamp() as dbt_loaded_at
        
    from weather
    group by 1
)

select * from hourly_aggregates

