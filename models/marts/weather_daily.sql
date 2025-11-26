{{
    config(
        materialized='table',
        tags=['marts', 'weather', 'daily']
    )
}}

with weather as (
    select * from {{ ref('stg_austin_weather') }}
),

daily_aggregates as (
    select
        date_trunc('day', record_time_utc) as weather_date,
        
        -- Temperature statistics
        avg(temperature_celsius) as avg_temperature_celsius,
        min(temperature_celsius) as min_temperature_celsius,
        max(temperature_celsius) as max_temperature_celsius,
        avg(apparent_temperature_celsius) as avg_apparent_temperature_celsius,
        
        -- Precipitation totals
        sum(precipitation_mm) as total_precipitation_mm,
        sum(rain_mm) as total_rain_mm,
        sum(showers_mm) as total_showers_mm,
        sum(snowfall_cm) as total_snowfall_cm,
        max(precipitation_mm) as max_hourly_precipitation_mm,
        
        -- Humidity
        avg(relative_humidity_pct) as avg_relative_humidity_pct,
        min(relative_humidity_pct) as min_relative_humidity_pct,
        max(relative_humidity_pct) as max_relative_humidity_pct,
        
        -- Pressure
        avg(pressure_sea_level_hpa) as avg_pressure_sea_level_hpa,
        min(pressure_sea_level_hpa) as min_pressure_sea_level_hpa,
        max(pressure_sea_level_hpa) as max_pressure_sea_level_hpa,
        
        -- Wind
        avg(wind_speed_kmh) as avg_wind_speed_kmh,
        max(wind_speed_kmh) as max_wind_speed_kmh,
        max(wind_gusts_kmh) as max_wind_gusts_kmh,
        avg(wind_direction_degrees) as avg_wind_direction_degrees,
        
        -- Cloud cover
        avg(cloud_cover_pct) as avg_cloud_cover_pct,
        
        -- Data quality
        count(*) as observation_count,
        count(distinct weather_code) as distinct_weather_codes,
        
        -- Flags
        max(case when precipitation_mm > 0 then 1 else 0 end) as had_precipitation,
        max(case when snowfall_cm > 0 then 1 else 0 end) as had_snowfall,
        max(case when temperature_celsius > 30 then 1 else 0 end) as had_hot_day,  -- >86F
        max(case when temperature_celsius < 0 then 1 else 0 end) as had_freezing_temp,
        
        current_timestamp() as dbt_loaded_at
        
    from weather
    group by 1
)

select * from daily_aggregates

