# Living lakeside authentication scene

Login and registration use the user's photographic reference composition: a distant city beyond a lake, a tree canopy at the upper right, and a white car on the road at the lower right. The existing authentication forms, validation, Google sign-in, language and theme controls remain live Flutter widgets.

## Assets and provenance

Generated with the built-in image generation tool, using the user's attached reference. These are generated landscape plates, not a claim of an exact original photograph. No external stock photograph or footage was downloaded.

- `images/auth_lakeside_day.webp`: daylight plate, 1555 × 1011, WebP quality 90.
- `images/auth_lakeside_night.webp`: matching night plate, 1556 × 1011, WebP quality 90.
- `images/auth_cloud.webp`: isolated photographic cloud with transparency, 1400 × 425, cleaned up from the older `auth_cloud.png` (no longer loaded).
- `images/scene_mask_roadside.webp`, `scene_mask_reset.webp`: per plate, red = water, green = open sky, blue = shallow shore. Segmented offline from the plates with OpenCV.
- `images/scene_noise.webp`: tiling noise, red and green fbm, blue a caustic web.
- `web/scene3d.bin`: gzipped meshes of the sailing boat, the ferry, both mallards and the gull, modelled in code for this project by `tool/scene3d/export.py`.
- `images/boat_sail_still.webp`: one path-traced view of the sailing boat with its reflection, for the splash.
- `images/auth_mallards.png`: transparent photographic male/female mallard atlas, generated with the built-in image tool; both face right before the renderer applies their swimming direction.

The background plates contain no interface text. All copy and controls are rendered by the application. The original illustrated `login_eco_city` assets are retained for the maintenance scene.

## Motion and coordinates

The scene is a stack of layers in `lib/features/auth/presentation/widgets/scene/`, assembled by `SkyAmbience`. Each layer is its own `RepaintBoundary` with a `CustomPaint`, repainted by one shared `SceneClock` ticker. The sky, canopy, water, night and particle layers never call `saveLayer`, `MaskFilter.blur` or `ImageFilter.blur` per frame; their blurs exist only inside one-time bakes. The weather layer is the one exception to the no-blur rule: during a storm, the lightning glow is stroked with `MaskFilter.blur` for the 0.22 s of each 17 s flash. No layer issues a `saveLayer`.

The time-of-day and weather tint (warm at sunrise, afternoon and sunset, grey in rain and storms) is not a `ColorFiltered` over the animated stack, which would cost an offscreen layer (a `saveLayer` on CanvasKit) on every frame and, when wrapped or unwrapped, remount `SkyAmbience`. `AuthSkyBackdrop` passes it as `SkyAmbience.plateTint`: the plate and the canopy draw with it as their image colour filter, and every other layer multiplies its own colours by it (`SceneFrame.applyTint`). Modulate is linear, so the frame equals the old filtered one except where an additive highlight (ripple crests on bright water, a lit window) saturated a channel: the old filter tinted the clipped white, the new path clips the tinted colour, so those few highlight pixels are slightly brighter and less warm. The illustrated plate takes its tint through `Image.color` with `BlendMode.modulate`, again without a layer. While the tint changes on the photographic plates (a 3 s tween), the backdrop rebuilds `SkyAmbience` on every tween frame: there is no cached child, because the tint is one of its inputs, so every layer painter is rebuilt and repaints with the new tint. (On the illustrated plate the 5 s tween rebuilds only the plate `Image`; `SkyAmbience` sits beside it.) That costs one widget rebuild per frame for a few seconds after a phase or weather change, with no `saveLayer`; the scene's state (clock, cutout cache, frame budget) is kept.

### Coordinates

`AuthLandscapeGeometry` provides one cover transform for the plate and every object on it. The reference canvas is 1555 x 1011 (1672 x 941 for the eco city). The tailpipe sits at (1448, 883), checked against the source photograph. Resizing crops the whole world consistently, so a duck or a lit window never leaves its place on the plate.

### Descriptors

`AuthSceneDescriptor` holds everything that differs per scene, in that scene's reference coordinates: plate assets, reference size, lake path, lit-window rects, duck count and the tree-edge leaf anchors.

| Descriptor | Used by | Plate | Ducks | Canopy |
|---|---|---|---|---|
| `roadside` | login, register | `auth_lakeside_day/night.webp` | 10 | yes |
| `resetLake` | forgot password | `reset_lakeside_day/night.webp` | 6 | yes |
| `ecoCity` | maintenance | illustrated `login_eco_city(_dark).webp` | 0 | no |

The window groups of `roadside` and `resetLake` are the original ones; only `ecoCity` has its own coordinates, placed on the lit towers of the dark plate. The maintenance screen keeps its illustrated plate.

### Layers

Keys are `SceneLayerKeys`, back to front.

| Key | Content |
|---|---|
| `scene-plate` | Day/night photograph in a static `RawImage`. Photographic scenes only. |
| `scene-sky` | Drift of the photographed clouds, cumulus banks, moon, stars, birds; the daytime sun is the photographed one. On photographic scenes it is clipped to the canopy region. |
| `scene-canopy` | Swaying foliage, drawn over the sky. Photographic scenes only. |
| `scene-water` | The water program (or, on the illustrated scene, two scrolled ripple layers), moon or sun glints, boats, ducks with wakes and reflections, car exhaust. |
| `scene-night` | Lit city windows and the faint moonlight wash. |
| `scene-particles` | Light shafts, sun bloom, pollen, wind streaks, falling leaves, leaves rocking on the canopy edge. |
| `scene-weather` | Fog, rain, snow, hail, lightning. |

### Wind

`SceneWind` is the one wind model. It blows left to right on every screen with a slight downward slope (`direction = 1`, `slope = .12`), whatever direction the weather report gives, so the scene never contradicts itself. `SceneClock` accumulates time, the gust envelope and the distance the air has travelled; cloud drift, ripple scroll, streaks, falling leaves, canopy sway and the maintenance airflow all read from it.

- Clouds have their own distance, `SceneClock.sky`, at `SceneWind.cloudVelocity` (about 2 to 5 px/s, no gusts): a bank takes minutes to cross. They re-enter from the left as a different bank. They change shape by boiling and evaporating in `scene_cloud.frag`, not by stretching.
- Wind streaks are baked tapered strokes, far faster than clouds, because they are near.
- Falling leaves tumble and rock while being carried left to right.

### Shaders

Three fragment programs in `shaders/`, loaded once with their textures by `SceneArt.shared()`. Each is one quad and none needs an offscreen layer. If a program or texture is missing, or the tier is `lite`, the layer draws its sprite version instead.

- `scene_water.frag`: refracts the photographed lake through a perspective wave field, Schlick fresnel towards the sky colour, GGX sun or moon glitter, caustics on the shallow shore, soft cloud shadows on lake and hills, and light bounced from the trees.
- `scene_sky.frag`: moves the clouds that are already in the photo (two copies hand over to each other).
- `scene_cloud.frag`: lights, erodes and rims each cumulus bank, masked so it never veils leaves.

Uniforms are written in declaration order by `SceneUniforms.setFloats`; change both sides together.

### 3D objects

Boats, ducks and gulls are real meshes, drawn every frame in the photograph's perspective (`SceneCamera`), so they turn through every angle without steps or cross-fades.

- `SceneModels.layout` is pure Dart: it gives each object its position in metres, heading, pitch, roll and joints. `SceneBoatCourse` moves boats on ellipses, `SceneDucks` swims figure-eights with dives for food, `SceneGulls` circles with bursts of wing beats and glides. `layout` also takes the visible part of the plate: gulls turn and boats stay inside it, and ducks keep to lanes no boat crosses, so nothing disappears behind the panel or into another object.
- `web/scene3d.js` draws them with WebGL2 on an `OffscreenCanvas`: GGX materials per pixel, a sun shadow map, sky and lake light, a mirrored pass broken by ripples, and the wake. Every object gets its own cell of one image, which the sky and water layers draw at their place in the scene.
- The renderer and its meshes load after the first frame of the scene. Without WebGL2, and in the installed app, ducks and birds keep their sprites and the lake has no boats.

The object and view layouts are arrays of floats: change `scene_models.dart` and `scene3d.js` together. `scene_boats_test.dart` keeps the courses on the water and apart; `scene_models_test.dart` checks that nothing jumps or flips between two frames.

### Page layout

`AuthStage` (`auth_stage.dart`) holds what the sign-in pages share: the landscape, the header, the headline and the card. A `ShellRoute` in `lib/routes.dart` keeps one stage alive around the landing page, login, register and the reset steps, so only the form changes between them. Each page wraps its form in `AuthShell`, which tells the stage what to show; on a page without a stage (maintenance) `AuthShell` brings its own.

- **Wide (1000 px and up):** the landscape fills the window. The card floats left of the car, which stands at the right edge of the plate (`AuthLandscapeGeometry.car`), and has the same place on every page. `cover` gives the scene the card's rectangle: boats and gulls stay left of it and ducks whose lane meets it are left out, so nothing vanishes behind it.
- **Narrow:** the landscape is a band above a sheet with the form, and both scroll as one page.
- **Page changes** (`AuthStage.change`, 460 ms): one form fades into the other with a 22 px shift, the card's height follows, and the roadside and reset lakes melt into each other over 800 ms. The next lake is fetched while login is idle. Reduced motion drops the travel and the melt.
- **Further steps** such as the login verification code open on the same card through `AuthStage.push`.

`foreground` places a widget at the lower right of the landscape (the maintenance technician). Nothing on these pages follows the pointer.

### Splash

`web/index.html` shows the same lake while the engine loads, from small copies in `web/splash/` (under 130 KB each; portrait phones load their own crop). On capable desktops a worker runs a short version of the water and sky programs on an `OffscreenCanvas`, so it stays smooth while WASM compiles; phones, small devices and reduced motion keep the photo with compositor-only CSS motion. It leaves on `flutter-first-frame` and adds no wait. In the installed app `SplashScreen` shows the same picture for at least 0.9 s, and the Android launch window uses its sky colours.

### Baked sprites

`SceneSprites.shared()` rasterises every soft shape once per process, procedurally (no new image assets): `leafAtlas` (192 x 448: three leaf shapes across, seven flip rows squashed from face-on to edge-on so a tumbling leaf picks a row), `glow`, `moon`, `moonGlow`, `rippleTile` (256 x 128, tiles on both axes), `glint`, `wake`, `streak`, `cloud` (vector cumulus used when no photographic cloud is supplied) and `shadow` (maintenance contact shadows). Layers draw these images through `drawAtlas` or `drawImageRect`. Ducks are re-baked once into upright, mirrored and reflected cells so the whole school is one `drawAtlas` call.

### Canopy cutout

`CanopyCutout.bake` copies the top-left 74% x 57% of the plate once and erases the sky with the blurred `skyMaskFor` path. Drawn over the sky layer, it hides sun, clouds and birds behind the tree without a per-frame `saveLayer`. The cutout and two opaque plate strips (canopy right of the cutout, foreground shrubs) are drawn through a coarse mesh whose border never moves. Each vertex gets a slow branch sway plus a faster per-vertex flutter, both scaled by the wind. Until the cutout is ready the layer draws nothing and the plate shows the tree.

### Quality tiers

`SceneTierPolicy` decides what each `SceneQuality` draws. Tiers remove elements, not only frames.

| | rich | balanced | lite | still |
|---|---|---|---|---|
| Frame rate | 60 | 30 | 30 | 0 (one frame) |
| Shaders | yes | yes | no | no |
| Boats | 2 | 2 | 1 | 1 |
| Canopy mesh | 12 x 8 | 6 x 4 | none (cutout as one image) | none |
| Tree-edge leaves | 14 | 8 | 5 | 0 |
| Ripple layers | 2 | 1 | 1 | 0 |
| Window stride | every window | every 2nd | every 4th | every window |
| Falling leaves (max) | 46 | 23 | 10 | 0 |
| Wind streaks (max) | 19 | 10 | 4 | 0 |
| Ducks (roadside / reset) | 10 / 6 | 6 / 6 | 3 / 3 | 0 |
| Window fade rate | .07 Hz | .06 Hz | .03 Hz | steady |

`SceneFrameBudget` starts on `rich` on desktop, `balanced` on phones and tablets, and `lite` for Safari/iOS, the installed apps and devices with up to 4 cores or 4 GB. It steps down when frames run slow. Reduced motion, data saver and devices with up to 2 cores or 2 GB get one still picture without a ticker.

`ScenePacer` asks for a frame only when the scene will paint, so a 30 fps scene on a 120 Hz phone does not pay for 120. The scene also stops while the on-screen keyboard is up, behind a dialog and in the background.

### Still frame

`still` paints one finished frame at the clock's current time: lights steady, moon and moonlight visible, stars and the lake glints present, no clouds, leaves or streaks.

### Night

Lights fade in at dusk and out at dawn with the sky phase. Every window is one entry of a single additive `drawRawAtlas` of the baked glow sprite, fading on its own slow period (about 10-24 s on `rich`). The moon is a baked disc with a baked halo; a faint cool wash covers the canopy and the lake, and a column of glints shimmers on the lake under the moon, clipped to the lake path.

### Weather and preview

The shared weather controller uses real observations when available and the device clock otherwise. The weather menu offers **Pratinjau waktu & cuaca** to inspect sunrise, day, afternoon, sunset, night, clear/cloudy/foggy weather, drizzle, rain, storm and snow. Preview is explicitly labelled, remains only in memory, and can be reset with **Cuaca setempat**. It does not overwrite cached observations or send a location/time override to the API. Local loopback requests do not obtain a geolocation.

### Audit helper

`test/features/auth/scene/scene_audit.dart` provides `auditFrame(painter, size)`, which paints one frame into a recording canvas and counts `saveLayer`, blurred paints, atlas calls, `drawVertices` calls and total canvas calls. Tests use it to pin zero `saveLayer` for every layer at every tier, and zero blurred paints for every layer except the weather layer's storm lightning.

## Image prompts

### Day plate

Use case: precise-object-edit / photorealistic-natural. Edit target: the USER'S attached PHOTOREALISTIC CEMTrack login reference, showing a large lake across the lower-left, distant small city skyline at horizontal center, a winding road along bottom right with a white hatchback at FAR RIGHT near x=.96,y=.85, foreground oak canopy extending from upper-right across the top. The other illustrated image is NOT the style target. Produce only the clean full-bleed PHOTOREALISTIC BACKGROUND PLATE for that exact user screenshot, with all UI completely removed: remove logo, headings, copy, statistics bar, quote, form, white card, fields, buttons, controls, copyright; reconstruct the sky/tree/lake behind them. Preserve the reference's layout, perspective and placement of lake, small distant skyline at x=.45,y=.57, road at bottom-right, real white hatchback at x=.96,y=.85, right-edge tree trunk and large leafy canopy at upper right. Aspect ratio approximately 1.54:1, wide landscape, high detail. Clear pale blue sky covering upper left two thirds, airy distant clouds, tiny city skyline on the far shore, green vegetation, rippling blue lake at y=.69 to .89, photographic foliage in foreground and top right, realistic vehicle far right. Keep the left half at y=.18 to .6 mostly pale sky and unobstructed for live text. Keep the upper-right sun subtle and diffuse (live animation will draw sun), and DO NOT add birds, ducks, falling leaves, exhaust smoke, rain or snow: these will be real animated layers. Preserve photo-real leaves attached to tree. NO typography, NO interface, NO panels, NO rounded boxes, NO logos, NO symbols, NO watermarks. Faithfully match the user's photographic reference instead of the illustrated eco-city asset.

### Night plate

Use case: lighting-weather. Asset: NIGHT lighting version of this exact background image for a live animated website. Change ONLY time of day and illumination to realistic peaceful blue-hour/deep night. Preserve exact camera, crop, aspect, ALL geometry, tree foliage outlines, lake shore, skyline, road, car position at bottom right. Dark navy starless cloud-light sky (animated moon and stars will be added in code, do not bake them in), subtle cool moonlight on lake and foliage, warm softly illuminated distant city windows with slight lake reflections, car has subtle red tail lights. Remove bright sun through canopy, replace with subdued cool night illumination. Maintain visible tree texture and road but convincingly night, not a blue day. No UI, no text, no logos, no birds, no ducks, no exhaust, no snow or rain, no sun, no moon, no stars. The picture must register perfectly with the supplied daylight photo so the two can crossfade.

### Cloud sprite

Use case: photorealistic-natural. Asset: one isolated realistic soft cumulus cloud bank sprite for compositing into a photographic lakeside sky. A long, low, horizontally spread white cumulus bank with small irregular wispy edges, naturally translucent fine vapor at the edges, white sunlit crown and subtle cool pale gray underside. Wide horizontal cloud shape, airy, photographic volumetric texture, not an illustration, no rounded cartoon icon lobes. The cloud fills about 85 percent of image width and the middle 45 percent of image height. Genuine transparent alpha around cloud; no blue sky, no ground, no sun, no birds, no shadows outside cloud, no text. Light comes from upper right. One cloud only, usable in both daylight and tinted nighttime.

### Mallard atlas

Use case: photorealistic-natural. Asset: a transparent two-cell sprite atlas of REALISTIC MALLARD DUCKS swimming, for a photographic lakeside website animation. Wide landscape image exactly two equally sized cells arranged side by side. LEFT CELL: a single adult male mallard swimming in strict side profile facing right, beautiful emerald green head, narrow white neck ring, chestnut breast, naturally detailed grey/tan folded wing feathers, orange-yellow beak, dark tail. RIGHT CELL: a single adult female mallard in strict side profile facing right, warm mottled brown/tan plumage with real feather detail, brown head, orange-brown beak. Both are at waterline, bodies floating level with head held naturally above the body, feet below waterline NOT visible. Same anatomical scale, same camera angle, natural soft daylight from upper right. Each duck centered in its half with at least 12 percent transparent space around it, no overlap, nothing crossing the center division. Genuine alpha transparency everywhere outside the ducks, including below the flat floating waterline. No water, no ripples, no wake, no reflections, no ground, no sky, no labels, no panel borders, no background color, no shadows outside silhouettes. Real wildlife photography style, no cartoon, no illustration, no stylization. The two ducks must be clean cutouts; motion, reflections and water wakes will be drawn by the application.
