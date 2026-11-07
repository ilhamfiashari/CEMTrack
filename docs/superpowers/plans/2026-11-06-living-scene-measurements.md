# Living scene: frame-time measurements

Companion to `docs/superpowers/specs/2026-11-06-living-scene-lightweight-design.md`. The results table is left empty on purpose: frame times need a real Chrome profile and have not been measured yet.

## How to measure

1. From `frontend/`, run the app in profile mode on the fixed port:
   `flutter run -d chrome --profile --web-port=5001`
2. Open Chrome DevTools (Cmd+Opt+I), then toggle device mode (Cmd+Shift+M) and pick a custom size of 390 x 844 (phone).
3. Performance panel, gear icon: set **CPU** throttling to 4x slowdown for one pass and 6x for another.
4. Open the login page (`/login`). Press Record, leave the page alone for 10 s, stop. Read the average frame time and the dropped/long frames from the Frames track and the summary.
5. Repeat per screen and tier:
   - Login at day and at night. Use the weather menu's **Pratinjau waktu & cuaca** to pick day and night.
   - Register, forgot password and maintenance, at least at night.
   - Forced `lite` tier: temporarily construct `SceneFrameBudget(conservative: true)` (in `lib/features/auth/presentation/widgets/sky_ambience.dart`), run the same recordings, then revert the edit.
   - Optional baseline: check out the commit before this work in a separate worktree and record the same login page for a before/after comparison.
6. Fill the table below. Note the tier the budget settled on (rich, balanced, lite) if it stepped down during the recording.

## Results (to be filled in)

| screen | tier | throttle | avg frame ms | dropped frames | notes |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |
| | | | | | |

## Proxy evidence from the deterministic audit

This is not a frame time. `auditFrame` (`test/features/auth/scene/scene_audit.dart`) paints each layer once into a recording canvas and counts the calls that are expensive per frame. Measured with the roadside scene at night (clear sky, wind 9 / gusts 16), 1440 x 900, sprites, cloud, ducks, the baked canopy cutout and the night plate all loaded. Columns: saveLayer, blurred paints (mask or image filter), drawAtlas (including drawRawAtlas), drawVertices, total canvas calls.

| Layer | rich | balanced | lite | still |
|---|---|---|---|---|
| sky | 0 / 0 / 1 / 0 / 22 | 0 / 0 / 1 / 0 / 21 | 0 / 0 / 1 / 0 / 16 | 0 / 0 / 1 / 0 / 9 |
| canopy | 0 / 0 / 0 / 3 / 6 | 0 / 0 / 0 / 3 / 6 | 0 / 0 / 0 / 0 / 4 | 0 / 0 / 0 / 0 / 4 |
| water | 0 / 0 / 3 / 0 / 21 | 0 / 0 / 3 / 0 / 17 | 0 / 0 / 2 / 0 / 16 | 0 / 0 / 1 / 0 / 11 |
| night | 0 / 0 / 1 / 0 / 5 | 0 / 0 / 1 / 0 / 5 | 0 / 0 / 1 / 0 / 5 | 0 / 0 / 1 / 0 / 5 |
| particles | 0 / 0 / 2 / 0 / 5 | 0 / 0 / 2 / 0 / 5 | 0 / 0 / 2 / 0 / 5 | 0 / 0 / 0 / 0 / 3 |
| weather | 0 / 0 / 0 / 0 / 3 | 0 / 0 / 0 / 0 / 3 | 0 / 0 / 0 / 0 / 3 | 0 / 0 / 0 / 0 / 3 |
| **total** | **0 / 0 / 7 / 3 / 62** | **0 / 0 / 7 / 3 / 57** | **0 / 0 / 6 / 0 / 49** | **0 / 0 / 3 / 0 / 35** |

Reading it: no tier issues a `saveLayer` or a blurred paint per frame, a whole `rich` frame is 7 atlas draws and 3 mesh draws (the canopy cutout and its two plate strips), and `lite` drops the meshes entirely. Counts are calls per paint, not GPU cost; the leaf and window counts inside each atlas call vary by tier and are not shown. The old pipeline (one `CustomPaint` with per-frame `saveLayer`, `MaskFilter.blur`, `ImageFilter.blur` and texture meshes) was not audited the same way, so there is no before column here.

Not in the table, and stated here so the table does not overclaim:

- Weather: the measured frame is a clear night. In a storm the weather layer strokes the lightning glow with `MaskFilter.blur` during each 0.22 s flash (one blurred paint every 17 s); the weather layer is excluded from the no-blur rule. It never calls `saveLayer`.
- Tint: until the final review fixes, `AuthSkyBackdrop` wrapped the whole animated photographic stack in a `ColorFiltered` at sunrise, afternoon, sunset and in rain or storms, and always wrapped the illustrated (maintenance-style) plate in one. On CanvasKit each is a `saveLayer` on every frame, outside the audited painters. Both are gone: the tint is now each image's colour filter (plate, canopy, illustrated plate) and a colour multiply in every other layer, so there is no per-frame offscreen layer in any phase or weather. The result matches the old filter to 8-bit rounding except in saturated additive highlights (`test/features/auth/scene/scene_layers_test.dart`, "a tinted frame equals ...").

Compile check: `flutter build web --release` succeeds with the new scene code (Picture.toImageSync, drawAtlas, drawRawAtlas, ImageShader). This confirms the code builds for web, not how fast it runs.
