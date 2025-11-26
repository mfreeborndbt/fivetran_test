{{
    config(
        materialized='view',
        tags=['staging', 'weather']
    )
}}

with source as (
    select * from {{ source('s3_raw', 'austin_weather') }}
),

renamed as (
    select
        -- Primary key
        md5(cast(coalesce(cast(record_time_utc as varchar), '') || '-' || coalesce(cast(latitude as varchar), '') || '-' || coalesce(cast(longitude as varchar), '') as varchar)) as weather_id,
        
        -- Timestamps
        record_time_utc,
        _fivetran_synced,
        _modified as file_modified_at,
        
        -- Location
        latitude,
        longitude,
        timezone_abbrev,
        utc_offset_seconds,
        is_day,
        
        -- Temperature measurements
        temperature_2_m as temperature_celsius,
        apparent_temperature as apparent_temperature_celsius,
        
        -- Humidity and precipitation
        relative_humidity_2_m as relative_humidity_pct,
        precipitation as precipitation_mm,
        rain as rain_mm,
        showers as showers_mm,
        snowfall as snowfall_cm,
        
        -- Weather conditions
        weather_code,
        cloud_cover as cloud_cover_pct,
        
        -- Pressure
        pressure_msl as pressure_sea_level_hpa,
        surface_pressure as pressure_surface_hpa,
        
        -- Wind
        wind_speed_10_m as wind_speed_kmh,
        wind_direction_10_m as wind_direction_degrees,
        wind_gusts_10_m as wind_gusts_kmh,
        
        -- Metadata
        _file as source_file,
        _line as source_line,
        
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed

