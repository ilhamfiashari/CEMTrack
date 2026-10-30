# Password-reset lakeside scene

The user's attached forgot-password reference fixes the composition: logo/header at the top, a three-line environmental story with three feature symbols on the left, a three-step reset form on the right, and a photographic lake with a rocky foreground shore. The forms, validation, request events and OTP expiry handling remain live application behavior.

## Assets

Generated with the built-in image generation tool from the user's reference. These are reconstructed background plates with the interface removed, rather than an original layered photograph.

- `images/reset_lakeside_day.webp` — 1555 × 1012, WebP quality 90.
- `images/reset_lakeside_night.webp` — 1554 × 1012, WebP quality 90, matching night composition.
- `images/auth_cloud.png` and `images/auth_mallards.png` — the shared photographic cloud and mallard textures. Their prompts are recorded in `auth_lakeside.md`.

`AuthLandscapeScene.resetLake` selects these plates and the reset-specific water mask, foliage deformation and six swimming lanes. The rocky left bank stays outside the water animation. Roadside login/register retain their existing scene and ten ducks. No car or exhaust is placed in the reset scene.

The reset scene uses the same `AtmosphereController` as login: device time is the fallback; fresh observations select weather, sun phase, wind and precipitation. The header offers the same explicitly labelled time/weather preview. The live minute timer continues under reduced motion; travel, swimming and texture deformation freeze. The shared reset shell carries the same landscape into OTP verification and the new-password step.

## Day-plate prompt

Use case: precise-object-edit / photorealistic-natural. EDIT TARGET: the user's MOST RECENT attached CEMTrack forgot-password screenshot (NOT the earlier login road/car scene). Produce the clean photographic BACKGROUND PLATE of exactly this forgot-password reference. Remove every piece of interface: logo, all headings, all text, pill controls, feature icons, quote, the white password-reset card and its fields, progress steps and buttons, and copyright. Reconstruct the natural scene behind all removed UI. Preserve the reference's exact landscape composition, crop, viewpoint, lighting, foliage, shoreline and skyline: photoreal blue sky across upper left/center; large sunlit green tree canopy arching across upper edge and top right with trunk at far right; pale soft sunlight and small yellow-green leaves along left edge; distant blue mountains around y=.49; an attractive medium-distance small modern skyline across center/right around x=.43-.75,y=.57; a lush tree-lined FAR shore at y=.67; a broad blue/green lake across the lower third y=.69-1; irregular natural rocks and grasses along the foreground LEFT shoreline x=0-.48,y=.78-1; a few soft foreground green leaves at bottom left and bottom right. No road and NO CAR. Keep the left-side reading area x=.04-.40,y=.18-.65 bright and airy, matching the reference. Aspect ratio approximately 1.54:1 landscape, photographic material detail, high quality. Do not bake in birds, swimming ducks, falling leaves, sun disk, moon, stars, rain, snow, fog or exhaust: these will be real animated objects in code. Attached leaves on tree should remain photographic. No words, no logos, no watermark, no UI, no icons, no panels. This is the exact natural background underlying the supplied forgot-password image, not a redesigned environment.

## Night-plate prompt

Use case: lighting-weather. Create the NIGHT lighting plate of this exact forgot-password lakeside photograph. Change only the light and time to photorealistic deep blue night, preserving camera/crop and every shoreline rock, plant, leaf, branch, building, mountain and waterline in exactly the same place. Cool navy sky with faint cloud texture but NO moon and NO stars (they are animated by the application), realistic cool light on leaves and foreground rocks, distant warm illuminated building windows and soft broken warm reflections in the lake. Keep the near left shoreline and tree canopy visible in subdued night light. Remove the bright golden daylight from left edge; retain that edge's foliage. No road, no car, no birds, no ducks, no falling leaves, no UI, no text, no logos, no watermark. Geometry must align perfectly with the supplied daylight plate so the scene stays the same between day and night.
