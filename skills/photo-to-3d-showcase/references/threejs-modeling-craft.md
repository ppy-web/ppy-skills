# Three.js Modeling, Material & Lighting Craft Reference

Hard-won guidelines for building realistic, lightweight, zero-build Three.js showcase scenes that look architectural/studio-grade rather than boxy primitives.

---

## 1. Renderer, Shadow & Performance Setup

```js
const renderer = new THREE.WebGLRenderer({
  antialias: true,
  powerPreference: 'high-performance',
  preserveDrawingBuffer: true // allows emergency canvas.toDataURL fallback
});
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
// Crucial for static 3D showcases: avoid re-rendering 2048x2048 shadow maps 60x/sec!
renderer.shadowMap.autoUpdate = false;
renderer.shadowMap.needsUpdate = true;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.06;
renderer.outputColorSpace = THREE.SRGBColorSpace;
```

- Whenever lighting position/mode or wireframe state changes, trigger:
  `renderer.shadowMap.needsUpdate = true;`
- Tune directional shadow frustum tightly around the subject (`left/right/top/bottom` just covering the bounding sphere), with `bias = -0.0004` and `normalBias = 0.03` to prevent shadow acne and peter-panning.

---

## 2. Geometry & Anti-Pitfall Rules

### A. Custom Sloped / Hipped Roofs & Wedges — Verify CCW Winding!
- Three.js defaults to `THREE.FrontSide` (back-face culling). Every custom triangle in `BufferGeometry` **must be wound counter-clockwise (CCW) when viewed from outside**!
- Always verify custom meshes visually in screenshots AND set `side: THREE.DoubleSide` as defensive insurance on thin shells (roofs, canopies, flags, nets).
- Add crisp trim details on roofs (ridge cap bars, eave fascia borders) — they dramatically increase silhouette sharpness.

### B. L-Shaped, U-Shaped & Chamfered Volumes — Use `Shape` + `ExtrudeGeometry`
- **Never** overlap two rotated/intersecting boxes at the same height to form an L-shape or chamfered corner; their roof edges and parapets will cross and z-fight.
- Instead, draw the exact 2D polygon in `THREE.Shape`, extrude with `THREE.ExtrudeGeometry(shape, { depth: h, bevelEnabled: false })`, and rotate `extrudeGeo.rotateX(-Math.PI / 2)` so it rises cleanly along `+Y`.

### C. Flat Roofs & Architectural Relief
- Bare uniform grey box tops look like cardboard lids from aerial and elevated angles.
- Always give flat roofs:
  1. A subtle procedural concrete/waterproofing `CanvasTexture` (expansion joints + darker inner parapet edge).
  2. Slim parapet walls (`thickness ~ 0.18–0.22`) in wall color instead of thick stark white rims.
  3. Subtle rooftop micro-details (stair/elevator penthouses, small HVAC boxes) and 3D cornice bands on hero structures.

### D. Organic Foliage (Avoid Smooth Balloon Spheres!)
- For trees/shrubs, avoid plain smooth `SphereGeometry` or uniform single-color blobs.
- Create 2–3 reusable perturbed canopy geometries by displacing `IcosahedronGeometry(1, 2)` vertices with deterministic 3D sinusoidal noise + `flatShading: true`.
- Compose each tree from **5–6 overlapping asymmetrical clusters**: darker shaded green materials on lower/inner clusters and warmer sunlit green on upper clusters, atop a slender dark-bark trunk with subtle random position/scale jitter.

### E. Infinite Studio Horizon (No Hard Square Edge!)
- Use a large `CircleGeometry(radius, 64)` (e.g. radius `450`) paired with matching `THREE.FogExp2` and a smooth gradient `ShaderMaterial` sky dome (`THREE.BackSide`, `depthWrite: false`).
- **Crucial**: Do **NOT** register the infinite horizon floor, sky dome, or clouds in `wireframeMaterials`—otherwise toggling Wireframe Mode draws distracting radial spokes across the entire screen!

---

## 3. Procedural `CanvasTexture` Guidelines (100% `file://` Safe)

All procedural textures MUST set:
```js
tex.colorSpace = THREE.SRGBColorSpace;
tex.anisotropy = 8; // up to 16 for ground planes, tracks, courts, signage
```

Recommended procedural texture generators:
- **Building Facades + Paired Emissive Window Map**: Draw wall base, subtle brick/stone courses, cornice/sill bands, window frames, recessed glass with subtle sky-gradient sheen, and mullions on a `512x512` canvas. Simultaneously paint deterministic lit windows onto a second black canvas for `emissiveMap`—keep `emissiveIntensity = 0` in daylight and dial up to `0.85–0.95` in sunset/night atmospheres!
- **Signage / Calligraphy / Banners**: Paint directly onto dedicated gable or banner canvases using system serif/sans fonts so landmarks match real-world photos cleanly.
- **Ground Markings (Courts, Tracks, Plazas, Roads)**: Paint on a single high-res `1024x1024` or `2048x1024` canvas mapped to one clean raised slab (`y = 0.12`) instead of stacking thin coplanar decals that flicker/z-fight when zooming out.

---

## 4. Two-Atmosphere Lighting Design Pattern

Design each lighting preset as a cohesive visual bundle (not just toggling one light brightness):

| Property | Atmosphere 1: Bright Daylight (`day`) | Atmosphere 2: Golden Sunset / Warm Dusk (`sunset`) |
| :--- | :--- | :--- |
| Sky Dome Gradient | Clear sky blue → soft azure → airy pale horizon | Deep twilight indigo → dusty rose → warm amber horizon |
| Directional Sun | High elevated warm-white (`#fff6e5`, ~2.5), crisp shadows | Low raking orange-gold (`#ff984a`, ~2.8), long dramatic shadows |
| Hemisphere Fill | Sky blue / warm sandstone bounce | Cool violet sky / warm terracotta ground bounce |
| Fog & Floor | Crisp pale sky haze + soft neutral studio pad | Warm dusk haze + muted twilight ground |
| Window / Accent Glow | `emissiveIntensity = 0.0` | `emissiveIntensity = 0.85–0.95` (warm lit interior windows!) |
| UI Panel Theme | Frosted light glass (`rgba(255,255,255,0.84)`) | Frosted dark glass (`rgba(30,26,36,0.82)`, `body.theme-sunset`) |

---

## 5. Camera Presets & `window.__showcaseApp` Contract

Always include at least 3–4 calibrated presets suited to the subject:
- `photo`: Matches the exact vantage point and framing of the user's primary reference photo (verify foreground framing mathematically or visually!).
- `front`: Elevated full-width front presentation view with comfortable margins on both sides.
- `side`: ~45° oblique side profile showing height hierarchy, roof profiles, and depth.
- `overview`: High top-down view (especially valuable when a floorplan/masterplan reference exists).

Expose this minimal global API so automated QA scripts stay clean and reliable:
```js
window.__showcaseApp = {
  setView(name, instant = false),
  setLighting(mode),
  setWireframe(enabled),
  setAutoRotate(enabled),
  setPaused(paused),   // pauses/resumes requestAnimationFrame for instant screenshots
  renderOnce(),        // renders 1 synchronous frame
  getState()           // returns { lighting, autoRotate, wireframe }
};
```
