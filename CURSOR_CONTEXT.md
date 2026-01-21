## Cursor context (what I used during this build)

This project was developed iteratively in Cursor as a SwiftUI + Supabase + WeatherAPI app.

### Repo conventions assumed

- **MVVM** per feature:
  - Views in `Glasscast/Features/<Feature>/`
  - ViewModels in the same feature folder
  - Shared services in `Glasscast/Core/Services/`
  - Root/session state in `Glasscast/Core/App/`

### Runtime configuration

Values are read from `Glasscast/Info.plist` via:
- Supabase: `supabseUrl`, `supabaseKey`
- WeatherAPI: `weatherApiBaseUrl`, `weatherApiKey`

The `Info.plist` keys reference Xcode Build Settings variables (`$(supabase_url)`, `$(supabase_anon_key)`, etc.).

### Key files touched/created

- **Auth**: `Glasscast/Features/Auth/*`
- **Home + Tabs**: `Glasscast/Features/Home/*`
- **Cities + Favorites**: `Glasscast/Features/Cities/*`, `Glasscast/Core/Services/CityFavoritesService.swift`
- **Settings**: `Glasscast/Features/Settings/*`
- **Session routing**: `Glasscast/Core/App/RootViewModel.swift`, `Glasscast/ContentView.swift`
- **WeatherAPI**: `Glasscast/Core/Services/WeatherAPIService.swift`
- **Location**: `Glasscast/Core/Services/LocationService.swift`

