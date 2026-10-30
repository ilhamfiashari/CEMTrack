# Time and weather on the public screens

Login, registration, and maintenance share `AuthSkyBackdrop`, `SkyAmbience`, and one `AtmosphereController`. The landscape follows daylight independently of the light/dark form theme. Sunlight colors transition gradually. The existing 3D maintenance technician and gear animation remain in the foreground.

- Without weather data, local device time selects sunrise (05:00–07:00), daytime (07:00–15:00), afternoon (15:00–17:00), sunset (17:00–18:30), and night. This fallback does not claim a weather condition.
- With current weather, absolute UTC sunrise/sunset timestamps select the phase, including polar day/night. The sun follows daylight progress; the night scene includes a moon and stars.
- Cloud cover controls cloud count/opacity. Clouds use cached, united silhouettes with shaded bases and illuminated crowns, avoiding overlapping translucent circles.
- Wind speed, direction, and gusts drive leaves and rain. Leaves have independent depth, flutter, tumble, front/back shading, and veins. Wind traces are deliberately sparse.
- WMO codes select clear/cloudy/overcast, fog, drizzle, rain/showers/freezing rain, snow, thunderstorm, and hail. Rain has road-impact ripples; snow drifts slowly; storm lightning is localized and infrequent.
- Reduced motion keeps a still scene. Minute updates continue to track daylight; animation and polling pause when the app is backgrounded. Polling stops when the last participating screen unmounts.

## Backend

Deploy the backend change together with the frontend. `GET /api/ambient-weather` is public, throttled to 12 requests/minute per IP, and exempt from maintenance blocking. It uses the trusted request IP to obtain an **approximate network location**, then fetches the weather. It does not request device GPS or expose the IP/coordinates in its response.

The existing app's IP-location provider, [ipapi.co](https://ipapi.co/api/), supplies approximate coordinates; [Open-Meteo](https://open-meteo.com/en/docs) supplies current weather, sunrise, sunset, wind, and gusts. The weather control in each screen's header shows the current condition, the approximate location, and a link crediting Open-Meteo.

Successful IP lookups are cached for one day; failures for one minute. Weather is cached for ten minutes by rounded location. The client shares one request across the three routes and refreshes at most once every ten minutes. An observation older than 90 minutes is not rendered as live weather. Network failure never prevents login, registration, or maintenance status checks.

Private/loopback IPs have no location lookup, so a local development request normally uses the device-time fallback. Production reverse-proxy trust continues to be controlled by the existing Laravel proxy configuration; callers cannot choose another IP via query parameters.

Provider configuration is optional and remains server-side:

```dotenv
AMBIENT_WEATHER_URL=https://api.open-meteo.com/v1/forecast
AMBIENT_WEATHER_API_KEY=
```

For an Open-Meteo customer endpoint, configure `AMBIENT_WEATHER_URL=https://customer-api.open-meteo.com/v1/forecast` and the corresponding key. The default public endpoint is Open-Meteo's noncommercial service; see its [terms](https://open-meteo.com/en/terms). No key is bundled in the application.

## Verification

Frontend tests cover WMO mapping, clock boundaries, UTC sunrise/sunset, polar night, stale observations, request caching, all precipitation painters, reduced motion, and responsive forms. Backend tests cover normalization, caching, retries, provider failure, private IPs, maintenance exemption, and the route access inventory. Deterministic tests use injected clocks/data through `AtmosphereScope`. The weather control also offers an explicitly labelled, in-memory visual preview of time and weather; returning to local weather restores the cached observation. Production API routes do not accept weather/time override query parameters.

Login and registration use photographic day/night lakeside plates with animated foliage, lake ripples, ducks, birds and exhaust. See `frontend/assets/auth_lakeside.md` for asset prompts, coordinates and rendering details. The original illustrated assets remain available for maintenance.
