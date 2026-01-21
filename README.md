# Glasscast (SwiftUI)

Glasscast is a SwiftUI weather app featuring:
- Email/password auth via **Supabase**
- Glass-style UI (Auth, Home, Cities, Settings)
- Weather data via **WeatherAPI**
- Favorites sync to Supabase per user

## Project structure

- `Glasscast/Core/`: shared app/services code
  - `Core/App/`: root/session state
  - `Core/Services/`: Supabase, WeatherAPI, Location, Favorites services
- `Glasscast/Features/`: feature screens following MVVM
  - `Features/Auth/`: login + signup
  - `Features/Home/`: home + tab container
  - `Features/Cities/`: city search + favorites
  - `Features/Settings/`: preferences + account + sign out

## Setup

### 1) Add dependencies

Supabase Swift is already configured as a Swift Package in `Glasscast.xcodeproj`.

### 2) Configure secrets (Supabase + WeatherAPI)

This app reads runtime config from `Info.plist`:
- `supabseUrl` (note spelling) → `$(supabase_url)`
- `supabaseKey` → `$(supabase_anon_key)`
- `weatherApiBaseUrl` → `$(weather_api_base_url)`
- `weatherApiKey` → `$(weather_api_key)`

Those `$(...)` values come from **Xcode Build Settings** (per configuration: Debug/Release).

#### Recommended approach (no hard-coded secrets)

In Xcode:
- Open the project → target **Glasscast** → **Build Settings**
- Set these user-defined settings for Debug & Release:
  - `supabase_url`
  - `supabase_anon_key`
  - `weather_api_base_url` (optional; default is `https://api.weatherapi.com/v1`)
  - `weather_api_key`

Then keep `Glasscast/Info.plist` as-is (it references those variables).

### 3) Supabase database setup (favorites)

Create table `favorite_cities` with columns:
- `id` (UUID, primary key, default `gen_random_uuid()`)
- `user_id` (UUID, not null)
- `city_name` (text, not null)
- `lat` (double precision, not null)
- `lon` (double precision, not null)
- `created_at` (timestamp with time zone, default `now()`)

Add RLS policies so users can only access their own favorites, e.g.:
- Select: `auth.uid() = user_id`
- Insert: `auth.uid() = user_id`
- Delete: `auth.uid() = user_id`

### 4) Location permission

`Info.plist` includes `NSLocationWhenInUseUsageDescription`. On app launch we request location; if the user denies, the app falls back to **New Delhi**.

## Notes

- `favorite_cities.id` is assumed to be a UUID (matches the app model).
- If your existing table uses a different type (e.g. integer), update the Swift models accordingly.

