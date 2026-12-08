# ISSUES.md

---

## 1: Demo has no way to view a scene in a visionOS immersive space

+++
status: open
priority: medium
kind: feature
labels: area:demo, effort:m
milestone: Demo
created: 2026-11-12T21:05:10Z
updated: 2026-11-23T02:14:51Z
+++

Migrated from SceneSprockets#385. Bare issue numbers below refer to SceneSprockets.

The demo's visionOS immersive space (SceneImmersiveElement, #381) has never run on a device. The immersive space and toolbar toggle exist, and the window-edits-while-immersive crash is fixed (#386).

The visionOS build from GitHub fails to codesign: SceneSprocketsAddOns_SceneSprocketsTerrain.bundle has a top-level Resources folder. The fix (renamed to Heightmaps) is SceneSprocketsAddOns 0f5cd695, committed but not pushed; with local packages (MetalSprockets Workspaces/SceneSprocketsDemo.xcworkspace) the demo builds for visionOS.

To do:
- Verify on a Vision Pro: the immersive space opens and renders, and the window (keynote slides) works while immersive without a crash.
- Push SceneSprocketsAddOns 0f5cd695 and update the resolved version here.

Related: #392 (particle crash seen in a session that used the immersive space).

- `2026-11-23T02:52:20Z`: Question 1 (verify): On a Vision Pro: does the demo's immersive space open and render, and do the keynote slides keep working in the window while immersive? Recommended: Run it and report yes/no
- `2026-11-23T02:52:20Z`: Question 2 (decision): May I push SceneSprocketsAddOns 0f5cd695 (Terrain bundle Resources→Heightmaps codesign fix) and update the resolved version here? Recommended: Yes
- `2026-11-23T13:33:52Z`: Answer 1: I will test
- `2026-11-23T13:33:59Z`: Answer 2: Yes
- `2026-11-23T13:40:38Z`: SceneSprocketsAddOns 0f5cd695 (Terrain bundle codesign fix) pushed to main; the demo package now resolves it. Waiting on the on-device check (Q1).

---

## 2: Keynote's Animation Blending slide does not show blending well

+++
status: open
priority: low
kind: enhancement
labels: area:demo, effort:m
milestone: Demo
created: 2026-11-23T12:29:18Z
updated: 2026-11-23T12:29:21Z
+++

Migrated from SceneSprockets#656.

The Animation Blending slide (KeynoteDemo.animationBlendingSlide) blends two hand-made clips on a box with a sphere head: a linear Bounce (body translation) and a Sway (body and head rotation). The blend between them is hard to read, and it does not look like character animation.

---

## 3: Keynote Video Textures slide uses a weak video

+++
status: open
priority: low
kind: enhancement
labels: area:demo, effort:s
created: 2026-12-02T20:54:45Z
updated: 2026-12-02T20:57:46Z
+++

Migrated from SceneSprockets#683.

The keynote's Video Textures slide plays AppleEventVideo.mp4 (DemoAssets). The video does not show off video textures well.

## Proposed fix (per schwa)
Use a better video.

- `2026-12-03T03:58:47Z`: Replaced with a 10 s Big Buck Bunny clip (640x360, 258 KB, CC BY 3.0, credited in CREDITS.md); screen is now 16:9. Offscreen renders show the screen black (no video frames headless), so needs a check in the app.

---

## 4: Golden images of transparent renders are compared without a background

+++
status: blocked
priority: low
kind: task
labels: area:build, effort:s
created: 2026-12-02T21:36:44Z
updated: 2026-12-03T03:53:30Z
+++

Migrated from SceneSprockets#691. Bare issue numbers below refer to SceneSprockets.

The keynote goldens now have a transparent background (#677), because the keynote clears to alpha 0 and draws its gradient in SwiftUI. The golden PNGs store that transparency, so they are hard to review (viewers show white or a checkerboard) and the comparison ignores how the image looks over a background. The package uses GoldenImage 0.1.7.

## Proposed fix (per schwa)
Update GoldenImage to 0.1.9 or newer, and use its background support for golden images of renders with a transparent background.

- `2026-12-03T03:05:05Z`: Tried 2026-12-02. GoldenImage 0.1.9 (with or without a background) fails the keynote goldens that have semi-transparent pixels (light icon lines, particle haze): keynote-category-masks, keynote-shadow-settings, keynote-shadows-spot, keynote-particles. It fails even against a golden freshly recorded from the same render, which ImageMagick reports as identical (PSNR 120). With .roundTripToDisk every golden fails, opaque ones too. So 0.1.9 composites an in-memory CGImage (premultipliedFirst, from DemoSnapshot.image) differently from the same image loaded from PNG. Reverted; the packages stay on 0.1.7.
- `2026-12-03T03:05:05Z`: Question 1 (decision): GoldenImage 0.1.9 compares semi-transparent pixels differently for in-memory and PNG-loaded images; should this wait for a GoldenImage fix? Recommended: Yes: file the bug in GoldenImage, fix it there, then retry this with the fixed version
- `2026-12-03T03:53:28Z`: Filed upstream as GoldenImage#42. Waiting on that fix.
- `2026-12-03T03:53:30Z`: Answer 1: Yes (schwa, 2026-12-02): filed as GoldenImage#42.

---

## 5: SceneSprocketsDemoSupport test run sometimes takes 15+ minutes instead of ~2

+++
status: new
priority: medium
kind: bug
labels: area:build, effort:m
created: 2026-12-03T02:25:23Z
+++

Migrated from SceneSprockets#699.

Running the SceneSprocketsDemoSupport tests (xcb test) usually takes about 140 s of test time. Three of the last six runs on 2026-12-02 ran past 15 minutes and were killed; rerunning the same code then passed in about 140 s.

A sample of the stuck swiftpm-testing-helper (one thread at ~95% CPU after 16 minutes) showed the main thread in GoldenImageTests.matchesGolden → DemoSnapshot.render → KeynoteDemo.init, building slides (voxelsSlide → VoxelGrid.magicaVoxelModels, terrainSlide → Terrain.init). It was moving through slide building, not stuck at one call. About 40 coremedia videomediaconverter/videomentor threads were also alive.

Not known yet: which test is slow, and whether the machine load (load average ~7 at the time) or the video texture slide's AVPlayer threads are involved.

---

## 6: App is built as a DemoKit demo catalog instead of a standalone app

+++
status: closed
priority: low
kind: task
labels: area:demo, effort:m
created: 2026-12-08T19:25:46Z
updated: 2026-12-08T19:38:57Z
closed: 2026-12-08T19:38:57Z
+++

The app shows a single demo, the keynote, but it is still built on DemoKit: the support package depends on DemoKit, DemoKitDemos.swift registers KeynoteDemoView as a catalog demo, and SceneDemoView.swift, the scenesprockets-demos CLI and DemoTests.swift import it. The catalog layer (demo picker, Demo/CatalogDemoView types) adds indirection for one presentation.

## Proposed fix (per schwa)
Remove DemoKit and make this a normal app that shows the presentation directly.

---

## Milestone M1: Demo

+++
status: open
created: 2026-11-23T02:11:50Z
updated: 2026-11-23T02:14:51Z
+++

Demo app, keynote and SceneView UI.

---
