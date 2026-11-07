# Living Scene (lighter, richer) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the heavy per-frame scene painter on login, register, forgot-password and maintenance with cached, baked layers driven by one left-to-right wind model, adding ripples, night lights, moonlight and wind-swept clouds.

**Architecture:** `SkyAmbience` becomes a stack of `RepaintBoundary` layers (plate, sky, canopy, water, night, particles, weather), each a small `CustomPainter` sharing one `SceneClock` and one `SceneWind`. Everything blurred or shaded is baked once into `SceneSprites`; per-frame code only translates, rotates and batches sprites with `drawAtlas`. Tiers (`SceneQuality`) now remove elements, not just fps.

**Tech Stack:** Flutter 3.47.8 / Dart 3.13 (web CanvasKit + native), `flutter_test` (`TestRecordingCanvas`).

**Spec:** `docs/superpowers/specs/2026-11-06-living-scene-lightweight-design.md`

## Global Constraints

- Run Flutter with `export PATH="$HOME/Downloads/Baru/flutter-3.47.8/bin:$PATH"` from `frontend/`. Baseline before this plan: `flutter test test/features/auth/scene_frame_budget_test.dart test/features/auth/living_landscape_test.dart test/features/auth/sky_ambience_test.dart test/features/maintenance/maintenance_scene_test.dart` passes (36 tests).
- Wind blows **left to right** on every screen, slight downward slope. No direction input from weather data. Weather speed and gust still scale strength.
- Per-frame paint code must not call `saveLayer`, and must not use `MaskFilter.blur` or `ImageFilter.blur`. Blur is allowed only inside `SceneSprites.bake` / canopy-cutout baking (one time).
- No new image assets. All sprites are generated procedurally at startup.
- Tiers: `rich`, `balanced`, `lite`, `still`. `still` draws one static finished frame (lights on at night, moon and moonlight visible). Initial tier rules in `SceneFrameBudget` stay unchanged. `SceneFrameBudget` public API stays unchanged.
- Reduced motion (`MediaQuery.disableAnimationsOf`) stops all motion, as today.
- Maintenance uses the illustrated plate (`login_eco_city*.webp`, 1672x941) and gets no ducks, no canopy mesh.
- Copy/identifiers in new code are English; existing Indonesian test names stay.
- **No git commits** unless the user asks (project rule). Do not add commit steps.
- All new files live in `frontend/lib/features/auth/presentation/widgets/scene/` unless stated; tests in `frontend/test/features/auth/scene/`.

## Review Focus

1. Resize/crop on a phone viewport: every layer must share the plate's cover transform (`AuthLandscapeGeometry.imageRect`), so lights, ripples and ducks never drift off the lake or skyline. Pinned in Task 2 and Task 5.
2. Day/night and weather change while running: the canopy cutout and plate swap without a flash or exception, and sprites are never rebaked. Pinned in Task 4 and Task 6.
3. Sprite load not finished (`sprites == null`, `cloudImage == null`, `duckImage == null`): every layer paints nothing instead of throwing. Pinned in Task 4.
4. `still` tier and reduced motion: a complete night frame (lights, moon, glints) with the ticker stopped. Pinned in Task 8.
5. Tab hidden / modal route covers the page: ticker stops and resumes (existing behavior in `sky_ambience_test.dart`) still holds with the layer stack. Pinned in Task 4.

---

### Task 1: SceneWind and SceneClock

**Files:**
- Create: `scene/scene_wind.dart`, `scene/scene_clock.dart`
- Modify: `widgets/living_landscape.dart` (`AuthSceneMotion`: delete `horizontalWindVelocity`, keep `leafDrift`, make `gustAt` delegate to `SceneWind.gustAt`)
- Modify: `widgets/sky_ambience.dart` (delete `_SkyClock`, use `SceneClock`; replace the `horizontalWindVelocity` call in `_wind` with `SceneWind.direction`)
- Test: `test/features/auth/scene/scene_wind_test.dart`; modify `test/features/auth/living_landscape_test.dart` (replace test 'west and east winds carry the scene in the matching direction')

**Interfaces:**
- Produces:
  - `abstract final class SceneWind { static const double direction = 1; static const double slope = .12; static double gustAt(double t); static double velocity({required double speed, required double peak, required double gust}); }` — `gustAt` is the existing formula from `AuthSceneMotion.gustAt` (range .22..1). `velocity` = `12 + speed*3.5 + max(0, peak-speed)*gust*5`, always > 0.
  - `class SceneClock extends ChangeNotifier { double t = 12; double wind = 0; double gust = .5; void advance(double dt, AtmosphereConditions conditions); }` — `wind` only ever increases.
- Consumes: `AtmosphereConditions.current?.windSpeed`, `.windGusts` (existing).

- [ ] **Step 1: Write failing tests** in `scene_wind_test.dart`:
  - `velocity is positive for every speed and gust`: speeds `[0, 2, 18, 60]`, gusts `[0, .5, 1]`, `expect(SceneWind.velocity(...), greaterThan(0))`.
  - `gust stays in 0.22..1.0 over ten minutes`: sample `t` every .1 s.
  - `clock wind only increases, even for an east wind report`: build `AtmosphereConditions` with `windDirection: 90` using the same construction as the weather matrix in `living_landscape_test.dart`; call `advance(.04, c)` 500 times; assert `wind` never decreases and ends `> 0`.
  - In `living_landscape_test.dart` delete the `horizontalWindVelocity` test; the 'leaf flutter never reverses' test stays.
- [ ] **Step 2: Run** `flutter test test/features/auth/scene/scene_wind_test.dart` → FAIL (files missing).
- [ ] **Step 3: Implement** both files per Interfaces. `SceneClock.advance` is the old `_SkyClock.advance` with `SceneWind.velocity` replacing `horizontalWindVelocity` (no direction term).
- [ ] **Step 4: Run** `flutter test test/features/auth` → all pass (sky_ambience and living_landscape tests still green).

---

### Task 2: Scene descriptors, ecoCity, generalized geometry

**Files:**
- Create: `scene/scene_descriptor.dart`
- Modify: `widgets/living_landscape.dart` (`AuthLandscapeScene` gains `ecoCity`; `AuthLandscapeGeometry.imageRect` gains `Size reference = referenceSize`; `dayFor`/`nightFor`/`lakeFor` handle `ecoCity` via the descriptor)
- Modify: `widgets/sky_ambience.dart` (delete `_cityWindows`/`_windowGroups`, read from descriptor)
- Test: `test/features/auth/scene/scene_descriptor_test.dart`

**Interfaces:**
- Produces:
  - `class AuthSceneDescriptor { final AuthLandscapeScene scene; final Size referenceSize; final String dayAsset; final String nightAsset; final Path lake; final List<Rect> windows; final int duckCount; static AuthSceneDescriptor of(AuthLandscapeScene scene); }`
  - `roadside`: reference 1555x1011, existing lake mask, 122 windows (the existing `_cityWindows[roadside]` groups, same order), 10 ducks. `resetLake`: 1555x1011, existing reset mask, 156 windows, 6 ducks. `ecoCity`: 1672x941, `login_eco_city.webp` / `login_eco_city_dark.webp`, 0 ducks, lake = the left-hand lake polygon of the illustration (x 0..~700, from the waterline at y≈650 down to the bottom edge, bounded by the shore diagonal), windows = grid groups on the towers of the dark plate, 60..200 rects.
  - `AuthLandscapeGeometry.imageRect(Size viewport, Alignment alignment, {Size reference = referenceSize}) -> Rect` (cover transform).
- Consumes: existing `AuthLandscapeGeometry.lakeMask`, `_resetLakeMask`, window group tuples.

- [ ] **Step 1: Write failing tests**:
  - `window counts are unchanged for photo scenes`: `of(roadside).windows.length == 122`, `of(resetLake).windows.length == 156`; `of(ecoCity).windows.length` in `60..200`.
  - `every window and lake bound lies inside the reference canvas` for all three scenes (`Offset.zero & referenceSize` contains each window rect; `lake.getBounds()` inside).
  - `ecoCity lake is on the left and contains (200, 800) but not (1200, 800)`.
  - `imageRect covers the viewport for each scene reference`: for viewports `390x844`, `1440x900`, assert `rect.width >= viewport.width && rect.height >= viewport.height` with `reference: of(scene).referenceSize`, and aspect ratio of rect equals reference aspect ratio within `1e-6`.
  - `dayFor/nightFor ecoCity` return the two `login_eco_city` assets.
- [ ] **Step 2: Run** `flutter test test/features/auth/scene/scene_descriptor_test.dart` → FAIL.
- [ ] **Step 3: Implement** the descriptor. For `ecoCity` open `assets/images/login_eco_city_dark.webp` (the Read tool shows images) and place window groups on the visible towers and the lake polygon on the shoreline; keep coordinates in 1672x941 space.
- [ ] **Step 4: Run** `flutter test test/features/auth` → pass. Update any `switch` on `AuthLandscapeScene` the analyzer flags (`flutter analyze lib/features/auth lib/features/maintenance`).

---

### Task 3: SceneSprites (baked sprites) and SceneNoise

**Files:**
- Create: `scene/scene_sprites.dart`, `scene/scene_noise.dart`
- Test: `test/features/auth/scene/scene_sprites_test.dart`

**Interfaces:**
- Produces:
  - `class SceneSprites { final ui.Image leafAtlas, glow, moon, moonGlow, rippleTile, glint, wake, streak, cloud, shadow; static Future<SceneSprites> shared(); static Rect leafCell(int index) /* 0..2 */; }` — `shared()` bakes once per process and caches the `Future`; images are never disposed.
  - Sizes: `leafAtlas` 192x64 (three 64x64 leaf shapes, same shapes/veins as today's `_leaf`, neutral tint so `drawAtlas` colors can modulate), `glow` 64x64 radial white→transparent, `moon` 256x256 (disc with maria, craters and impact rays baked from the existing `_moonSurface` drawing, transparent outside the disc), `moonGlow` 256x256 radial, `rippleTile` 256x128 tileable on both axes (soft light crests and dark troughs, drawn from periodic functions with integer cycle counts), `glint` 32x8 soft oval, `wake` 96x24 soft ring/ellipse, `streak` 256x8 tapered white stroke, `cloud` 512x128 vector cumulus (the existing union-of-lobes shape with its vertical gradient baked, white-to-pale-blue-grey), `shadow` 128x64 soft ellipse.
  - `abstract final class SceneNoise { static final List<List<double>> seeds; }` — the exact `_seeds` table (640 x 8, `Random(7189 + i*31)`) moved out of `_SkyPainter`.
- Consumes: none.

- [ ] **Step 1: Write failing tests** (`testWidgets` using `tester.runAsync` to await `SceneSprites.shared()`):
  - `every sprite has the documented size`.
  - `shared() returns the same instance twice` (`identical`).
  - `moon is opaque at the center and transparent in the corners`: read `toByteData(format: rawRgba)`; alpha at (128,128) `> 200`, alpha at (2,2) `== 0`.
  - `glow alpha falls monotonically from center to edge` along the middle row.
  - `rippleTile wraps without a seam`: mean absolute RGBA difference between column 0 and column 255, and between row 0 and row 127, is `<=` 2x the mean difference between adjacent columns/rows.
  - `leafCell(i)` rects are 64x64 at x = 0, 64, 128.
  - `SceneNoise.seeds` has 640 rows of 8 values in 0..1 and equals itself on second access (deterministic: first row's first value matches `Random(7189).nextDouble()`).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Draw each sprite with `PictureRecorder` + `Picture.toImage`. Blur (`MaskFilter`/`ImageFilter`) is allowed here. Replace `_SkyPainter._seeds` with `SceneNoise.seeds` (pure rename in `sky_ambience.dart`).
- [ ] **Step 4: Run** the new test and `flutter test test/features/auth` → pass.

---

### Task 4: Layer stack, SceneTierPolicy and audit helper (behavior-preserving move)

**Files:**
- Create: `scene/scene_frame.dart`, `scene/scene_tier_policy.dart`, `scene/scene_layers.dart`, `scene/sky_layer.dart`, `scene/water_layer.dart`, `scene/night_layer.dart`, `scene/particle_layer.dart`, `scene/weather_layer.dart`
- Modify: `widgets/sky_ambience.dart` (build a layer stack; `_SkyPainter` is removed once its methods have moved)
- Modify: `widgets/auth_sky_backdrop.dart` (resolve `SceneSprites.shared()` and pass `sprites:`; accept `scene: ecoCity` in the non-photographic path using `AuthSceneDescriptor.of(scene).dayAsset/nightAsset`)
- Modify: `maintenance/presentation/maintenance_screen.dart` line ~87: `AuthSkyBackdrop(scene: AuthLandscapeScene.ecoCity)`
- Create (test support): `test/features/auth/scene/scene_audit.dart`
- Test: `test/features/auth/scene/scene_layers_test.dart`

**Interfaces:**
- Produces:
  - `class SceneFrame { const SceneFrame({required SceneClock clock, required AtmosphereConditions conditions, required SceneQuality quality, required AuthSceneDescriptor descriptor, required bool photographic, required bool animate, required Alignment alignment, SceneSprites? sprites}); Rect imageRect(Size size); Offset worldPoint(Size size, Offset normalized); SceneTierPolicy get tier; }`
  - `class SceneTierPolicy { const SceneTierPolicy(SceneQuality quality); int get canopyColumns; int get canopyRows; int get treeLeaves; int get rippleLayers; int get windowStride; int get fallingLeafCap; int get streakCount; int get duckCount(AuthSceneDescriptor d); double get lightFlickerHz; }` with this table: canopy mesh rich 12x8, balanced 6x4, lite/still 0x0; treeLeaves rich 14, balanced 8, lite 5, still 0; rippleLayers rich 2, balanced 1, lite 1, still 0; windowStride rich 1, balanced 2, lite 4, still 1; fallingLeafCap = existing `_leaves` counts scaled by `quality.particleScale`; streakCount = existing `_wind` counts scaled likewise; duckCount rich = descriptor.duckCount, balanced 6 (capped), lite 3, still 0; lightFlickerHz rich .38, balanced .30, lite .12, still 0.
  - One painter per layer: `SkyLayerPainter`, `WaterLayerPainter`, `NightLayerPainter`, `ParticleLayerPainter`, `WeatherLayerPainter`, each `(SceneFrame frame, {ui.Image? cloudImage / duckImage …}) : super(repaint: frame.clock)`.
  - Test support: `class FrameAudit { final int saveLayers; final int blurredPaints; final int drawAtlasCalls; final int drawVerticesCalls; final int totalCalls; } FrameAudit auditFrame(CustomPainter painter, Size size)` — paints into a `TestRecordingCanvas` and counts `saveLayer` invocations, any `Paint` argument with non-null `maskFilter` or `imageFilter`, and the two draw calls.
- Consumes: Tasks 1–3.

Layer order inside `SkyAmbience.build` (each in its own `RepaintBoundary` with a stable key): `scene-plate` (`RawImage` of `landscapeImage`, photographic only, always present) → `scene-sky` → `scene-canopy` (added in Task 6) → `scene-water` → `scene-night` → `scene-particles` → `scene-weather`.

- [ ] **Step 1: Write failing tests** in `scene_layers_test.dart`:
  - `tier policy table`: assert every value in the table above for all four qualities.
  - `layer stack keys`: pump `SkyAmbience(isDark: true, photographic: true, landscapeImage: image, cloudImage: cloud, duckImage: ducks)` (load fixtures as in `living_landscape_test.dart`); `find.byKey(ValueKey('scene-plate'))`, `scene-sky`, `scene-water`, `scene-night`, `scene-particles`, `scene-weather` each found once. Non-photographic `SkyAmbience(isDark: true, scene: ecoCity)` has no `scene-plate` and no `scene-canopy`.
  - `layers paint nothing without images`: pump with `sprites: null`, `cloudImage: null`, `duckImage: null`; `tester.takeException()` is null over 5 s of pumps.
  - `ticker pauses under a modal and resumes` — keep the existing assertions in `sky_ambience_test.dart` passing unchanged against the new tree.
  - `behavior is preserved`: the existing four test files pass unchanged except Task 1's edit.
- [ ] **Step 2: Run** `flutter test test/features/auth/scene/scene_layers_test.dart` → FAIL.
- [ ] **Step 3: Implement** by moving code, not rewriting it: `_celestial`, `_moonSurface`, `_clouds`, `_birds` → `SkyLayerPainter` (clip to the existing 74%x57% bounds with `clipRect` instead of `saveLayer` **only after Task 6**; in this task keep the current `saveLayer` path so behavior is identical); `_lake`, `_ducks`, `_exhaust` → `WaterLayerPainter`; `_cityLights` → `NightLayerPainter`; `_wind`, `_leaves` → `ParticleLayerPainter`; `_fog`, `_rain`, `_snow`, `_hail`, `_lightning` → `WeatherLayerPainter` (verbatim). `SkyAmbience` keeps the ticker/frame-budget logic; `LivingLandscapeMesh` stays in the plate path until Task 6. Add the `sprites` constructor parameter.
- [ ] **Step 4: Run** `flutter test test/features/auth test/features/maintenance` → all pass. Run `flutter analyze lib/features` → no new issues.

---

### Task 5: Water layer (ripples, moon glints, ducks, exhaust as atlases)

**Files:**
- Modify: `scene/water_layer.dart`
- Test: `test/features/auth/scene/water_layer_test.dart`

**Interfaces:**
- Produces: `WaterLayerPainter` with, per frame: clip to `descriptor.lake` once, draw `rippleTile` as two `ImageShader`-tiled rects (layer A scrolls along `+x*SceneWind` velocity and slope, layer B at 0.6x speed, offset phase, lower alpha; `tier.rippleLayers` of them), moon/sun glint column via one `drawAtlas` of `glint` (night or sunrise/sunset only, entries clipped by the lake clip), ducks and wakes via one `drawAtlas` (duck cells from `duckImage`, wakes from `sprites.wake`, flipped reflection entries with low alpha), exhaust puff via one `drawAtlas` of `sprites.glow` (roadside only, not `lite`).
- Consumes: `SceneClock.wind/t/gust`, `SceneTierPolicy`, `AuthDuckSchool.poseAt`, `AuthSceneDescriptor.lake`.

- [ ] **Step 1: Write failing tests**:
  - `water layer has no blur and no saveLayer`: `auditFrame(WaterLayerPainter(frameFor(rich, night)), Size(1440, 900))` → `saveLayers == 0`, `blurredPaints == 0`; same for `balanced`, `lite`, and `ecoCity` (`duckImage: null`).
  - `ducks are one atlas call`: rich roadside → `drawAtlasCalls` is `>= 1` and `<= 3` (ducks, glints, exhaust).
  - `ripples scroll left to right`: expose `@visibleForTesting static Offset rippleOffset(SceneClock clock, int layer)`; advance clock 5 s; `dx` increases and is larger for layer 0 than layer 1.
  - `ripple layers follow tier policy`: count of tiled-rect draws equals `tier.rippleLayers` (2/1/1).
  - `ducks stay inside the lake` kept from the existing `living_landscape_test.dart`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Reference-space drawing as in the old `_landscapeLife` (translate/scale by `frame.imageRect`). Delete the per-wavelet path loop and the per-frame gradient strokes; delete `maskFilter` from exhaust.
- [ ] **Step 4: Run** `flutter test test/features/auth` → pass.

---

### Task 6: Canopy cutout and flutter mesh (photographic scenes)

**Files:**
- Create: `scene/canopy_layer.dart`, `scene/canopy_cutout.dart`
- Modify: `widgets/sky_ambience.dart` (insert `scene-canopy` layer; remove `LivingLandscapeMesh` use and `_prepareSkyMask`), `scene/sky_layer.dart` (replace `saveLayer` + `dstIn` with `clipRect`)
- Modify: `widgets/living_landscape.dart` (delete `LivingLandscapeMesh`, `prepareSkyMask`; keep `skyMaskFor`)
- Test: `test/features/auth/scene/canopy_layer_test.dart`

**Interfaces:**
- Produces:
  - `abstract final class CanopyCutout { static Future<ui.Image> bake(ui.Image plate); }` — returns an image the size of `plate`'s top-left 74%x57% region with the sky area erased: draw the region, then `skyMaskFor` with `BlendMode.dstOut` and `MaskFilter.blur(16)` (blur is allowed here, runs once).
  - `class CanopyLayerPainter extends CustomPainter { CanopyLayerPainter(SceneFrame frame, {required ui.Image plate, required ui.Image? cutout}); }` — draws the cutout through a mesh of `tier.canopyColumns x tier.canopyRows` cells (static single `drawImageRect` when 0), plus two opaque plate strips for the canopy beyond the 74% bound and the bottom foreground shrubs, each also a small mesh. Vertex displacement = `foliageWeight(u, v)` (the existing `canopy`/`branch`/`foreground` terms) × (slow sway `sin(t*.83 + u*11 + v*5)*3.4` + flutter `sin(t*4.1 + phase(u,v))*1.2*gust`) × `(.8 + gust*.7)`, direction biased along `+x`. Border vertices of every mesh have zero displacement.
  - `@visibleForTesting static List<Offset> displacements({required int columns, required int rows, required double t, required double gust})` for tests.
  - `SceneFrame` gains nothing; the painter gets `cutout` from `SkyAmbience` state, baked once per plate image (day and night plates each cached).
- Consumes: `SceneTierPolicy.canopyColumns/Rows`, `AuthLandscapeGeometry.skyMaskFor`.

- [ ] **Step 1: Write failing tests**:
  - `cutout is transparent in open sky and opaque in the canopy` (day plate fixture, `tester.runAsync`): alpha at plate-fraction (.10, .10) `== 0`; at (.62, .20) `> 200`.
  - `border vertices never move`: for `displacements(columns: 12, rows: 8, t: 3.7, gust: 1)`, every vertex on the outer ring is `Offset.zero`.
  - `displacement grows with gust`: max length at `gust: 1` `> 1.2 *` max length at `gust: .25`.
  - `balanced mesh is 6x4 and lite draws a single image rect`: `auditFrame` → `drawVerticesCalls` `>= 1` (rich, balanced), `== 0` (lite).
  - `no blur and no saveLayer`: `auditFrame` for `SkyLayerPainter` and `CanopyLayerPainter` at all tiers → `saveLayers == 0`, `blurredPaints == 0`.
  - Pixel check (flutter golden-free): render `SkyAmbience` day plate, still tier, with a cloud forced over the canopy boundary; pixels inside the canopy match the plate pixels (cloud hidden behind the tree).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Cutout is rebaked when `landscapeImage` changes (day↔night, compact resize), disposed with the old image after a post-frame callback, mirroring `AuthSkyBackdrop._resolveCloud`. Delete the old sky-mask composite.
- [ ] **Step 4: Run** `flutter test test/features/auth` → pass; fix `living_landscape_test.dart` tests that referenced `LivingLandscapeMesh`/`prepareSkyMask` by asserting the cutout behavior instead (state the reason in the test name).

---

### Task 7: Clouds drift with the wind, wind streaks sweep them

**Files:**
- Modify: `scene/sky_layer.dart`, `scene/particle_layer.dart`, `widgets/living_landscape.dart` (delete `LivingCloudMesh`), `widgets/auth_sky_backdrop.dart` (stop calling `LivingCloudMesh.prepareTexture`; keep the raw cloud image)
- Test: `test/features/auth/scene/cloud_wind_test.dart`

**Interfaces:**
- Produces:
  - `@visibleForTesting static double SkyLayerPainter.cloudX({required double origin, required double wind, required double parallax, required double span, required double width})` — `(origin + wind*parallax) % span - width`; strictly increasing between wraps, wraps from right edge to left.
  - Clouds are sprites (`cloudImage` for photographic, `sprites.cloud` for non-photographic) drawn with `drawImageRect` + `ColorFilter.modulate` tint; gust stretches the rect along `x` by `1 + .06*gust` and offsets cloud top by the existing slow sine. Odd clouds mirrored as today. No mesh, no blur, no vector path union at runtime.
  - `ParticleLayerPainter` draws `streakCount` streaks as one `drawAtlas` of `sprites.streak`, all travelling `+x` with `SceneWind.slope`; a streak's alpha peaks when `gust` peaks and its `y` is biased to the cloud band (top 35% of the viewport) for half of them so they visibly cross clouds.
- Consumes: `SceneClock.wind/gust`, `SceneTierPolicy.streakCount`.

- [ ] **Step 1: Write failing tests**:
  - `cloudX moves right and wraps`: sample `wind` 0..4000 step 5 with `span: 1400, width: 300`; between wraps each step is `>= 0`; `next < previous` happens at least once, and every such drop is larger than `span / 2` (a wrap, never a reversal).
  - `clouds never move left across 60 simulated seconds` using `SceneClock.advance` for east- and west-reported winds.
  - `streaks travel left to right`: expose the streak x for a seed at `t` and `t+1`; `x(t+1) > x(t)` except wrap.
  - `sky layer: no saveLayer, no blur, no mesh` via `auditFrame` (`drawVerticesCalls == 0`) at rich/balanced/lite, photographic and ecoCity.
  - `particle layer streak count follows policy` via atlas entry count (expose `@visibleForTesting int streakEntriesDrawn`).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement**; delete the dead `_cloudShapes` runtime path (shape moved to the baked `cloud` sprite in Task 3).
- [ ] **Step 4: Run** `flutter test test/features/auth` → pass.

---

### Task 8: Night (baked moon, moonlight, window lights) and the still frame

**Files:**
- Modify: `scene/sky_layer.dart` (moon, glow, stars), `scene/night_layer.dart`, `scene/water_layer.dart` (glint column reuse), `widgets/sky_ambience.dart` (still tier composition)
- Test: `test/features/auth/scene/night_layer_test.dart`

**Interfaces:**
- Produces:
  - Moon: `drawImageRect(sprites.moon, …)` plus `sprites.moonGlow` behind it and a faint cool wash (`sprites.glow` stretched over canopy/lake, additive, alpha ≈ .10) — no per-frame craters, gradients or `MaskFilter`.
  - `NightLayerPainter`: one `drawRawAtlas` of `sprites.glow` with `BlendMode.plus` for windows `i % tier.windowStride == 0`; per-window brightness `clamp(.35 + sin(t*Hz*2π*(.6+seed*.8) + seed*2π)*.65, 0, 1)` with `Hz = tier.lightFlickerHz`; lights fade in/out with the sky phase (alpha 0 in day, ramp across sunset and sunrise using `conditions.phase`), and are fully on (no flicker) when `Hz == 0`.
  - `still` tier: `SkyAmbience` stops the ticker, and layers paint once with `t` fixed (lights at brightness .8, moon, glow, glints visible, clouds at their t=12 position).
- Consumes: `SceneSprites.moon/moonGlow/glow`, `AuthSceneDescriptor.windows`, `SceneTierPolicy`.

- [ ] **Step 1: Write failing tests**:
  - `night layer draws lights only at night`: day conditions → `drawAtlasCalls == 0`; night → `== 1`; dusk (sunset phase) partial alpha (expose `@visibleForTesting static double lightLevel(SkyPhase)` returns 0 for day, 1 for night, between for sunset/sunrise).
  - `window stride follows tier`: entries drawn = `ceil(windows/stride)` for rich/balanced/lite.
  - `still frame is complete and static`: render `SkyAmbience` night, still tier (force via `SceneFrameBudget` degrade or a `debugQuality` constructor parameter on `SkyAmbience`), pump 10 s, compare two `RepaintBoundary.toImage` captures → identical bytes; at least one window pixel region is brighter than the plate alone (lights on).
  - `night layer, sky layer: no blur, no saveLayer` via `auditFrame`.
  - `lights stay on the skyline when the viewport is a phone crop`: map a window rect through `frame.imageRect(Size(390, 844))` and assert it equals the rect computed by the same cover transform used by the plate.
  - Golden: `test/features/auth/scene/goldens/night_still_roadside.png` for the still night frame at 390x844 and 1440x900 (`matchesGoldenFile`; generate with `--update-goldens`, then review the images by eye: lights, moon and moonlight must be visible).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Add `SkyAmbience({SceneQuality? debugQuality})` that pins quality (tests only).
- [ ] **Step 4: Run** `flutter test test/features/auth` → pass.

---

### Task 9: Falling and tree-edge leaves as one atlas

**Files:**
- Modify: `scene/particle_layer.dart`
- Test: `test/features/auth/scene/leaves_test.dart`

**Interfaces:**
- Produces: `ParticleLayerPainter` draws falling leaves (`tier.fallingLeafCap`, as today's counts) and `tier.treeLeaves` tree-edge leaves in one `drawAtlas` from `sprites.leafAtlas`, per-entry color modulation (day tint, night/storm dim, flip darkening), transforms from `RSTransform`: falling leaves translate with `AuthSceneMotion.leafDrift(clock.wind, depth, phase)` (always rightward) plus fall, and tumble (rotation `sin` rocking ±.9 rad, flip via x-scale `|cos|` min .09); tree-edge leaves are anchored at fixed reference points along the canopy edge (photographic scenes only) and rock ±.35 rad scaled by `gust`.
  - `@visibleForTesting List<RSTransform> ParticleLayerPainter.leafTransforms(...)`.
- Consumes: `SceneSprites.leafAtlas`, `SceneNoise.seeds`, `SceneTierPolicy`.

- [ ] **Step 1: Write failing tests**:
  - `leaves are one atlas call`: `auditFrame(ParticleLayerPainter)` rich → one `drawAtlas` for leaves (streaks are a second); total `drawAtlasCalls <= 2`; no `saveLayer`/blur.
  - `falling leaves never travel against the wind over 60 s`: sample x of leaf 0..10 each 1 s, modulo wrap, increments non-negative.
  - `tree-edge leaf count follows tier` (14/8/5/0) and `ecoCity` has none.
  - `tree-edge leaves rock more in a gust`: rotation amplitude at `gust 1` `> 1.5x` at `gust .25`.
  - Snow weather draws only 3 leaves (existing rule) — assert `fallingLeafCap`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement**; delete the per-leaf gradient/veins/`maskFilter` code.
- [ ] **Step 4: Run** `flutter test test/features/auth` → pass.

---

### Task 10: MaintenanceScene uses baked shadows and the shared wind

**Files:**
- Modify: `maintenance/presentation/widgets/maintenance_scene.dart`
- Test: modify `test/features/maintenance/maintenance_scene_test.dart`

**Interfaces:**
- Produces: `_MaintenancePainter` takes `ui.Image? shadow` (from `SceneSprites.shared()`, loaded in the state) and draws `_shadow` and the two gear shadows with `drawImageRect(shadow, …)` tinted by the same alpha rules; `_airflow` and the leaf drift read `SceneWind` velocity/slope so they move left to right with the background.
- Consumes: `SceneSprites.shadow`, `SceneWind`.

- [ ] **Step 1: Write failing tests** in `maintenance_scene_test.dart`:
  - `maintenance scene paints without blur or saveLayer`: `auditFrame(painter, Size(480, 620))` (painter constructed via a `@visibleForTesting` factory) → `blurredPaints == 0`, `saveLayers == 0`.
  - `airflow moves left to right`: expose the airflow x for `t` and `t+1`; increases.
  - Existing maintenance tests stay green.
- [ ] **Step 2: Run** `flutter test test/features/maintenance` → FAIL.
- [ ] **Step 3: Implement.** While `shadow == null` skip shadows.
- [ ] **Step 4: Run** `flutter test test/features/maintenance test/features/auth` → pass.

---

### Task 11: Cleanup, docs and measurement

**Files:**
- Modify: `frontend/assets/auth_lakeside.md` (replace the "Motion and coordinates" section with the layered design, wind rules, tiers; keep prompts), `frontend/assets/maintenance_technician.md` only if it mentions the old background motion
- Modify: spec `Open points` (record: maintenance keeps illustrated plate, no ducks)
- Delete dead code flagged by `flutter analyze` (unused imports, `LivingLandscapeMesh` remnants)
- Create: `docs/superpowers/plans/2026-11-06-living-scene-measurements.md` (results table)

- [ ] **Step 1: Run** `flutter analyze` → zero new warnings; `flutter test` (whole suite) → pass. Report any pre-existing failures separately.
- [ ] **Step 2: Measure before/after** with `flutter run -d chrome --profile --web-port=5001` on the login page: Chrome DevTools Performance, CPU throttle 4x and 6x, 10 s recording, note average frame time and dropped frames for `rich`, forced `lite` (temporarily construct `SceneFrameBudget(conservative: true)` locally, then revert that edit) and the pre-change commit (`git stash` the work, record, `git stash pop`). Record in the measurements file.
- [ ] **Step 3: Acceptance check** (visual): login (day, night, sunset via the weather menu's preview), register, forgot-password, maintenance. Verify: clouds drift left to right, streaks cross clouds, canopy leaves flutter, falling leaves tumble rightward, ducks and ripples on water, lights and moon at night. Phone viewport 390x844 in devtools device mode. Report what was and was not checked.
- [ ] **Step 4: Re-run** the four original test files plus `flutter test test/features/auth test/features/maintenance` → pass.
