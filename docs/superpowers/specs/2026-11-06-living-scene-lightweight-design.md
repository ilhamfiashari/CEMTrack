# Living scene: lighter, richer animation (login, register, forgot password, maintenance)

Status: draft for review. Sub-project C of three (C scene, A recovery codes backend, B OTP/MFA without dialogs). A and B are out of scope here and get their own specs.

## Goal

Make the animated background on the four auth-style screens more lifelike and much cheaper to render, especially in mobile browsers.

Added: real water ripples, night building lights, moonlight, clouds that drift with the wind. Kept: ducks, falling leaves, wind carrying leaves, swaying canopy, moon, stars, cloud look. Animation stays, at lower cost.

## Why it is heavy today

- Web runs on CanvasKit. The whole page, form included, is one WebGL canvas, so every animation frame redraws everything on a phone GPU.
- The scene is one large `CustomPaint` ([sky_ambience.dart](../../../frontend/lib/features/auth/presentation/widgets/sky_ambience.dart), 1,618 lines, plus [living_landscape.dart](../../../frontend/lib/features/auth/presentation/widgets/living_landscape.dart)) repainted at up to 30 fps. It uses texture meshes, `saveLayer`, `MaskFilter.blur` and `ImageFilter.blur` per frame.
- [scene_frame_budget.dart](../../../frontend/lib/features/auth/presentation/widgets/scene_frame_budget.dart) only lowers fps and quality after the device is already struggling. It does not reduce the cost of a frame.

## Screens and scenes

| Screen | Backdrop | Scene |
|---|---|---|
| Login, register | `AuthSkyBackdrop(photographic: true)` | `roadside` photo plate |
| Forgot password | same, via `ResetPasswordShell` | `resetLake` photo plate |
| Maintenance | `AuthSkyBackdrop()`, non-photographic | illustrated `login_eco_city` plate, with `MaintenanceScene` (technician, gears) in front |

The engine takes a scene descriptor (plate assets, lake mask, canopy mask, skyline light points, sun/moon anchors). Three descriptors: `roadside`, `resetLake`, `ecoCity`.

Maintenance gets wind, leaves, lake ripples, moon, moonlight and building lights. It does **not** get the photographic mallards, which would clash with the illustrated plate.

## Design

### Layers

`SkyAmbience` is split into layers, each in its own `RepaintBoundary`. Only layers that move repaint.

| Layer | Content | Technique |
|---|---|---|
| 0 Plate | Day/night photo | Static. Crossfade only when time or weather changes, never per frame. |
| 1 Sky | Sun, moon, stars, clouds | Clouds are sprites translated left to right along the wind vector, wrapping around at the edges, with a slight gust stretch. No blur, no mesh deformation. Moon and its glow are baked sprites. |
| 2 Water | Ripples, ducks, moon glints | One tileable ripple tile (about 256x128) generated at startup and scrolled in two layers with different direction and speed, clipped to a precomputed lake path. Ducks and wakes go through one `drawAtlas`. |
| 3 Canopy | Swaying foliage, fluttering leaves | The canopy is cut out of the plate once at startup (sky erased with a feathered mask) and drawn on top of the sky layer, so clouds, sun and birds pass behind the tree without a per-frame `saveLayer`. The cutout is drawn through a coarse mesh (rich 12x8, balanced 6x4, lite none) whose border vertices never move. Each vertex gets a slow branch sway plus a faster per-vertex flutter term (phase varies by position), both scaled by `SceneWind`, so leaves tremble in the wind rather than the whole tree moving as one block. Photographic scenes only. |
| 4 Particles | Falling leaves, wind streaks | Leaves through one `drawAtlas` from a 3-shape atlas. Wind streaks are a few strokes. |
| 5 Night | Building lights | The scene's window rects (about 120-160), slow soft flicker, one `drawRawAtlas` with additive blend and a baked glow sprite. Lower tiers draw every 2nd or 4th window. |

### One wind model

A shared `SceneWind` (base strength and gust envelope over time) drives cloud drift, leaf paths, canopy sway amplitude, ripple scroll and wind streaks. Everything visibly moves the same way, and a gust that bends the canopy also lifts leaves.

The wind blows **left to right** on every screen, with a slight downward slope. This is fixed, not random, so motion never contradicts itself.

- **Clouds** drift left to right at the wind's pace. A cloud leaving the right edge re-enters from the left, with its size and height varied so the repeat is not obvious. A gust briefly speeds clouds up and stretches them slightly along the wind, then they settle back.
- **Wind sweeping the clouds:** soft streaks run left to right across the sky and through the cloud band. Each streak passes a cloud as the gust peaks, so the cloud visibly gets pushed by it. Streaks are a few baked strokes, not a per-frame blur.
- Leaves, ripple scroll and canopy lean follow the same direction.
- **Leaves moving in the wind:** leaves on the tree flutter, with the flutter growing during a gust and settling in the calm between. Falling leaves tumble (rotate and rock side to side) while being carried left to right, rather than sliding in a straight line.

### Baked, not per-frame

Removed from the per-frame path: `MaskFilter.blur`, `ImageFilter.blur`, `saveLayer`. Blurs are baked into textures once at init.

All sprites (leaf atlas, light glow, moon, moon glow, ripple tile, moon glint) are generated procedurally at startup. No new image assets, no download size increase. Ripples use a scrolled tile, not a fragment shader, so they do not depend on shader support in the browser.

### Night

- Roadside and reset-lake reuse the existing window groups (122 and 156 window rects in `sky_ambience.dart`), moved into the scene descriptor. Only `ecoCity` gets new window coordinates. Building lights sit on the night plate (`auth_lakeside_night.webp`, `reset_lakeside_night.webp`, `login_eco_city_dark.webp`). Point coordinates are placed per scene by inspecting each plate during implementation and stored in the scene descriptor.
- Lights fade in at dusk and out at dawn, following the existing sky phase. Flicker is slow and subtle.
- Moonlight: a baked soft glow around the moon, a faint cool wash over canopy and water, and a column of shimmering glints on the lake under the moon, clipped to the lake mask.

### Quality tiers

Keep `rich`, `balanced`, `lite`, `still`. Tiers now remove elements, not just fps.

| Tier | Elements |
|---|---|
| `rich` | Everything. |
| `balanced` | Coarser canopy mesh, fewer leaves, one ripple layer. |
| `lite` | No canopy mesh. Instead, a handful of small leaf sprites on the tree edge rock in the wind through the same `drawAtlas` call as falling leaves, so foliage still looks alive. Few falling leaves. Ducks, clouds and ripples still move. Lights flicker slowly. |
| `still` | One static frame that still looks finished: lights on, moon and moonlight visible. |

Start tier rules stay as they are: `lite` on WebKit/iOS or 2 or fewer cores, `balanced` on phones, `rich` on desktop. `SceneFrameBudget` stays as the safety net. Motion stops when the tab is hidden or `disableAnimations` is on, as today.

### Maintenance screen

`MaintenanceScene` keeps the technician and gears. Its blurred shadows are baked, and its leaves and airflow read from `SceneWind`.

## Out of scope

- Recovery codes (sub-project A) and OTP/MFA screens without dialogs (sub-project B).
- A DOM/CSS scene layer. Revisit only if profiling shows this design is not enough.
- New photographic assets.

## Verification

- Unit tests: `SceneWind`, tier policy, particle count caps per tier. The existing `scene_frame_budget_test.dart`, `living_landscape_test.dart`, `sky_ambience_test.dart` and `maintenance_scene_test.dart` stay green or are updated with reasons.
- Widget tests for each of the four screens, as today.
- Golden for night: lights, moon and moonlight visible in `still`.
- Frame-time measurement in profile mode on Chrome with CPU throttled 4-6x as the phone proxy, before and after.
- Flutter SDK is at `~/Downloads/Baru/flutter-3.47.8` (not on PATH).
- Web port for local runs: `--web-port=5001`.

## Open points

1. Maintenance keeps its illustrated plate and gets no ducks (decided; the `ecoCity` descriptor has `duckCount: 0`).
2. Light flicker is slow and subtle by design. Resolved: each window fades on its own period, about 10-24 s on `rich` (base rate .07 Hz, scaled .6 to 1.4 per window), slower on lower tiers.
3. Exact light coordinates and ripple/lake masks per scene were fixed during implementation and live in the scene descriptors. Window lights reuse the existing window groups of `roadside` and `resetLake`; only `ecoCity` got new coordinates.
4. `leafAtlas` has 7 flip rows (192 x 448): three leaf shapes across, each row squashed a little more, so a tumbling leaf turning edge-on picks a squashed row instead of being scaled non-uniformly.
