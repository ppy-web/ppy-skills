---
name: photo-to-3d-showcase
description: >-
  End-to-end workflow for turning one or more reference images (photos,
  floorplans, masterplans, sketches, or product shots) into a self-contained,
  double-click-ready interactive 3D web showcase using pure HTML/CSS/JS and
  Three.js via CDN (zero build tools). Covers proportion & color extraction,
  procedural textures and high-craft 3D geometry, smooth OrbitControls, soft
  shadows, a right-side control panel (auto-rotate, wireframe mode, lighting
  atmospheres, camera presets), plus a mandatory visual QA loop in ego-browser
  (multi-angle screenshots compared against original references, self-fixing
  mismatches, and verifying direct file:// opening). Use whenever the user
  provides reference images and asks to build an interactive Three.js / WebGL
  3D model webpage, campus/building diorama, or 3D product showcase page.
---

# Photo-to-3D Interactive Showcase Skill

Turn reference images (single photo, multi-angle shots, or photo + masterplan/floorplan) into a polished, **zero-build, single-file interactive 3D showcase** (`index.html`) powered by Three.js via CDN, verified visually against the user's original references in `ego-browser`.

## Core Principles

1. **Zero Build & Double-Click Ready (`file://` + `http://`)**:
   - Deliver as a **single self-contained `index.html`** with inline `<style>` and inline `<script type="module">` plus an `<script type="importmap">` pointing to a verified CORS-enabled Three.js CDN (`Access-Control-Allow-Origin: *`, e.g. `cdn.jsdelivr.net` or `unpkg.com`).
   - **Why**: Browsers block external `<script type="module" src="./app.js">` over `file://` due to CORS, showing a blank page when users double-click the HTML file. An inline module importing from a CORS-enabled CDN + procedural `CanvasTexture`s works identically whether opened via local server OR direct double-click (`file://`).
2. **Faithful to Reference Images First**:
   - Strictly match proportions, silhouette, color palette, focal landmarks, and spatial relationships from the user's images—never invent generic placeholder boxes when real details are visible.
3. **Mandatory Visual Self-Critique Loop**:
   - Never deliver on the first render. Always open the rendered page in `ego-browser`, capture multiple angles (photo-matched, front, side, overview, alternate lighting, wireframe), inspect every screenshot with `read_file` side-by-side against the references, fix every visible flaw, and re-verify.

---

## Workflow

*(Below, `<SKILL_DIR>` refers to the folder containing this `SKILL.md`.)*

### Step 1 — Inspect References & Draft Spatial Blueprint
1. Locate and visually inspect **every** reference image using `read_file`.
2. Before writing code, extract a clear mental/written blueprint:
   - **Cross-View Alignment**: If both a plan/map and perspective photos exist, lock the compass/axis orientation (`X/Y/Z`) and trace the exact photo camera position onto the plan so heights, footprints, and materials agree 100%.
   - **Proportions & Massing**: Relative widths, depths, story/tier counts, roof silhouettes (flat, gabled, hipped, curved, tensile), setbacks, and open spaces.
   - **Authentic Color Palette**: Sample realistic material hues (masonry, paint, trim, glass, foliage, ground, markings)—avoid oversaturated toy colors.
   - **Hero Landmarks & Micro-Details**: Signage/text, court/ground markings, planters, railings, lamps, canopies, rooftop penthouses, and base plinth.

### Step 2 — Check CDN & Build the Single-File 3D Showcase
1. Quickly verify CDN reachability (`cdn.jsdelivr.net` / `unpkg.com`, confirming HTTP 200 and `Access-Control-Allow-Origin: *`).
2. Read [references/threejs-modeling-craft.md](./references/threejs-modeling-craft.md) for high-craft geometry, procedural textures, shadow optimization, and anti-pitfall patterns.
3. Use [templates/single-file-shell.html](./templates/single-file-shell.html) as the clean structural baseline and author the complete showcase into `<target_dir>/index.html` (defaulting to the user's reference folder unless they specify another path).
4. Ensure the page includes:
   - **Smooth Interaction**: `OrbitControls` with damping, mouse-drag orbit, wheel zoom, right-drag pan, safe polar-angle clamp (no underground clipping).
   - **Lighting & Soft Shadows**: Ambient + Hemisphere fill + directional key light (`PCFSoftShadowMap`, `ACESFilmicToneMapping`), with `renderer.shadowMap.autoUpdate = false` for static scenes (updating `needsUpdate = true` when lighting/wireframe changes).
   - **Right-Side Control Panel**: Compact translucent panel with:
     - **Auto-Rotate** toggle (`自动旋转`)
     - **Wireframe Mode** toggle (`线框模式`, excluding sky dome & infinite background ground!)
     - **2+ Distinct Lighting Atmospheres** (e.g., Bright Daylight vs Golden Sunset / Studio Light vs Warm Dusk, adapting sky shader, fog, sun angle/color, emissive window/accent glow, and UI theme)
     - **Quick Camera Presets** (`实景同款` / `正面视角` / `侧面视角` / `俯瞰总览`, smoothly eased and immediately cancelled on user drag)
   - **Deterministic QA Hook (`window.__showcaseApp`)**: Expose `setView(name, instant)`, `setLighting(mode)`, `setWireframe(bool)`, `setAutoRotate(bool)`, `setPaused(bool)`, `renderOnce()`, and `getState()`.

### Step 3 — Preview & Multi-Angle Visual QA in `ego-browser`
Read [references/ego-visual-qa-guide.md](./references/ego-visual-qa-guide.md) (and the `ego-browser` skill guide if needed) before running browser scripts.

1. Start a lightweight local static server if needed for preview (e.g. `python -m http.server <port> --bind 127.0.0.1 --directory "<dir>"`), OR test directly with `file:///...` as well.
2. Run a round-1 `ego-browser` verification script (using UTF-8 `.mjs` files on Windows PowerShell 5.1) that:
   - Pauses the RAF loop briefly (`setPaused(true); renderOnce()`) before each `page.screenshot()` so WebGL capture succeeds quickly with full UI overlay!
   - Captures: **photo-matched view**, **front view**, **side view**, **top/overview** (when plan exists), **second lighting atmosphere**, and **wireframe mode**.
   - Clicks real UI toggles/buttons to confirm all controls update state cleanly.
3. Open **all** captured screenshots with `read_file` and run a strict side-by-side critique against the user's original references:
   - Any inverted/invisible custom geometry faces (wrong CCW winding on roofs/slopes)?
   - Any overlapping/z-fighting seams on L-shaped or jointed volumes?
   - Are heights, open plazas/margins, and foreground/background framing true to the photos?
   - Do textures, rooftops, foliage, and shadows look crafted rather than boxy or toy-like?
   - Is Wireframe Mode clean (no messy radial floor lines) and does the UI panel stay crisp and unobstructed?

### Step 4 — Polish, Fix Mismatches & Final Verification
1. Apply all identified visual/structural fixes directly in `index.html`.
2. Run a final `ego-browser` verification script:
   - Re-capture the fixed views (front, side, photo-matched, wireframe) and verify with `read_file` that every flaw is resolved.
   - Perform real pointer drag & wheel zoom smoke checks.
   - Verify direct `file:///` opening loads the canvas and controls with zero errors.
   - Reset the camera to the best hero view (default daylight atmosphere, wireframe off).
3. Close out the `ego-browser` session in a **separate final script** calling `await task.finish({ keep: ["p1"] })` so the interactive preview tab remains open for the user.

### Step 5 — Concise User Delivery
- Report the clickable link to the standalone `index.html` (noting it works directly by double-clicking as well as via local server).
- Briefly summarize what landmarks/details were built, what controls the right panel offers, and the exact mismatches caught and self-fixed during screenshot comparison.
