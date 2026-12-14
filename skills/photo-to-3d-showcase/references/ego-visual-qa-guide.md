# `ego-browser` WebGL Visual QA & Self-Critique Playbook

How to reliably open a Three.js showcase in `ego-browser`, capture fast full-page screenshots without WebGL timeouts, compare against reference images, and verify direct `file://` opening.

---

## 1. Windows PowerShell Script Execution Rule

Windows PowerShell 5.1 strips double quotes from native CLI arguments and lacks heredocs. **Never** pass multi-line scripts directly to `ego-browser nodejs -e`.

Instead:
1. Write each round as a fresh UTF-8 `.mjs` file (e.g. `round-01.mjs`, `round-02.mjs`, `round-finish.mjs`) in a conversation scratch folder using `write_file`.
2. Execute via the one-line dynamic import entry point (using forward slashes):
   ```powershell
   ego-browser nodejs -e "await import('file:///C:/path/to/scratch/round-01.mjs')"
   ```
3. Reuse the **same** `TaskSpace` across rounds in a conversation (lookup by `listTaskSpaces()` or saved numeric `spaceId`), and **always** end with a separate final script calling `await task.finish({ keep: ["p1"] })` so the user keeps the live interactive tab open.

---

## 2. Preventing `Page.captureScreenshot` 15s Timeout on WebGL Pages

**Root Cause**: A nonstop `requestAnimationFrame` loop redrawing WebGL every frame can starve Chromium's `Page.captureScreenshot`, triggering `PageUnresponsiveError` after 15 seconds.

**Proven Fix (Captures BOTH 3D Canvas + HTML Control Panel in <1s)**:
1. Inside `index.html`, expose `window.__showcaseApp.setPaused(bool)` and `window.__showcaseApp.renderOnce()`.
2. Inside the ego script, wrap every `page.screenshot()` call like this:

```js
async function captureView(page, fullPath) {
  await page.evaluate(() => {
    window.__showcaseApp.setPaused(true);
    window.__showcaseApp.renderOnce();
  });
  await page.waitForTimeout(100);
  await page.screenshot({ path: fullPath });
  await page.evaluate(() => window.__showcaseApp.setPaused(false));
  return fullPath;
}
```

*(Only if `page.screenshot()` still fails after 1 retry, fall back to `canvas.toDataURL("image/png")` via `page.evaluate()`, which requires `preserveDrawingBuffer: true` on `WebGLRenderer`.)*

---

## 3. Standard Multi-Angle QA Capture Sequence

In Round 1 (`round-01.mjs`), capture and verify:
1. `01-photo.png` — Photo-matched camera vantage point (compare directly to primary reference photo)
2. `02-front.png` — Front elevation / presentation angle
3. `03-side.png` — Side / oblique depth profile
4. `04-overview.png` — Top-down masterplan view (essential when a floorplan/site map was provided)
5. `05-sunset.png` — Click the 2nd lighting atmosphere button via `page.click(...)` and screenshot
6. `06-wireframe.png` — Toggle Wireframe Mode via `page.click(...)`, assert `getState().wireframe === true`, and screenshot

Also test Auto-Rotate toggle, real mouse drag (`mouse.move` → `mouse.down` → `mouse.move` → `mouse.up`), and wheel zoom (`mouse.wheel(0, -180)`).

---

## 4. Mandatory Side-by-Side Visual Critique Checklist

Open EVERY captured PNG with `read_file` and compare against the user's original reference images before finishing:

- [ ] **No Missing / Inverted Faces**: Are all sloped roofs, gables, overhangs, and thin panels clearly visible from outside (no CCW back-face culling bug)?
- [ ] **No Overlapping Seams / Z-Fighting**: Do L-shaped corners, roof trims, court/ground markings, and attached annexes join cleanly without crossing lines or flicker?
- [ ] **Proportions & Open Space**: Do building heights/story counts, open plazas, foreground margins, and horizon framing match the reference photos?
- [ ] **Color & Texture Fidelity**: Do wall tones, roof tiles, ground surfaces, foliage layers, and shadow contrast match the reference palette (neither washed out nor overly saturated)?
- [ ] **Clean Wireframe Mode**: Are background sky domes and infinite horizon floors excluded so Wireframe Mode cleanly reveals only the 3D subject?
- [ ] **UI Panel Polish**: Is the right-side panel crisp, legible in both lighting themes, and non-overlapping with the hero subject?

If ANY item fails, fix `index.html` and re-capture the affected angles in a follow-up round (`round-02.mjs`).

---

## 5. Direct `file://` Double-Click Verification

Before final sign-off, navigate `p1` directly to the encoded `file:///` URL (e.g. `file:///E:/path/to/index.html`):
1. Wait for `window.__showcaseApp` to initialize (`page.waitForFunction(() => Boolean(window.__showcaseApp))`).
2. Confirm `<canvas>` exists and take 1 confirmation screenshot to verify zero CORS errors and identical visual quality when double-clicked without a local server.
3. Run a separate final script:
   ```js
   const task = await taskSpace(SPACE_ID);
   await task.finish({ keep: ["p1"] });
   ```
