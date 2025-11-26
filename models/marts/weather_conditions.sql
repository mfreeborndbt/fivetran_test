{{
    config(
        materialized='view',
        tags=['marts', 'weather', 'conditions']
    )
}}

with weather as (
    select * from {{ ref('stg_austin_weather') }}
),

categorized as (
    select
        weather_id,
        record_time_utc,
        
        -- Original metrics
        temperature_celsius,
        apparent_temperature_celsius,
        precipitation_mm,
        wind_speed_kmh,
        relative_humidity_pct,
        
        -- Temperature categories
        case
            when temperature_celsius < 0 then 'Freezing'
            when temperature_celsius < 10 then 'Cold'
            when temperature_celsius < 20 then 'Cool'
            when temperature_celsius < 25 then 'Mild'
            when temperature_celsius < 30 then 'Warm'
            else 'Hot'
        end as temperature_category,
        
        -- Precipitation categories
        case
            when precipitation_mm = 0 then 'No precipitation'
            when precipitation_mm < 2.5 then 'Light precipitation'
            when precipitation_mm < 10 then 'Moderate precipitation'
            when precipitation_mm < 50 then 'Heavy precipitation'
            else 'Extreme precipitation'
        end as precipitation_category,
        
        -- Wind categories (Beaufort scale simplified)
        case
            when wind_speed_kmh < 1 then 'Calm'
            when wind_speed_kmh < 12 then 'Light air'
            when wind_speed_kmh < 20 then 'Light breeze'
            when wind_speed_kmh < 29 then 'Gentle breeze'
            when wind_speed_kmh < 39 then 'Moderate breeze'
            when wind_speed_kmh < 50 then 'Fresh breeze'
            when wind_speed_kmh < 62 then 'Strong breeze'
            when wind_speed_kmh < 75 then 'Near gale'
            when wind_speed_kmh < 89 then 'Gale'
            else 'Strong gale or higher'
        end as wind_category,
        
        -- Comfort index
        case
            when temperature_celsius between 18 and 24 
                 and relative_humidity_pct between 30 and 60
                 and wind_speed_kmh < 20
                 and precipitation_mm = 0
            then 'Comfortable'
            when temperature_celsius > 30 or temperature_celsius < 10
            then 'Uncomfortable'
            when precipitation_mm > 5 or wind_speed_kmh > 40
            then 'Unpleasant'
            else 'Moderate'
        end as comfort_level,
        
        -- Activity recommendations
        case
            when temperature_celsius between 15 and 28
                 and precipitation_mm = 0
                 and wind_speed_kmh < 30
            then 'Excellent for outdoor activities'
            when precipitation_mm > 0 or wind_speed_kmh > 40 or temperature_celsius > 35
            then 'Not recommended for outdoor activities'
            else 'Fair for outdoor activities'
        end as outdoor_activity_recommendation,
        
        current_timestamp() as dbt_loaded_at
        
    from weather
)

select * from categorized

