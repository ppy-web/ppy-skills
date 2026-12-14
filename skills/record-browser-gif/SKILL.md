---
name: record-browser-gif
description: Record a browser or Web UI interaction as a GIF, or encode an existing browser video or ordered screenshots into a GIF for documentation or a pull request. Use when the user asks for a GIF demo, recording or conversion.
license: MIT
metadata:
  source: https://github.com/deepseek-ai/deepseek-harness/tree/master/.agents/skills/record-browser-gif
---

# Record a browser demo

Use Python 3, FFmpeg and ffprobe on PATH. Check their availability before starting a recording. For an existing video or directory of screenshots, go straight to encoding.

## Capture a single run

1. Choose a short sequence that shows the initial state, the user action and the visible result. Start in a fresh output directory. For PR evidence, record the exact revision and environment used for the demo.
2. Follow the project's browser instructions. Prefer `ego-browser` for new captures. Run `ego-browser skill` and follow the installed version's guide for creating the task, selecting the page, saving screenshots and finishing the session. If unavailable, use Chrome DevTools MCP when available and permitted.
3. Keep the viewport and crop fixed. Check the page for private data and keep unrelated tabs and notifications out of the frame. Use a dedicated demo account or fixtures if appropriate to the request. Wait for a visible, specific state after each action, such as a changed heading, a selected row or a completed progress indicator.
4. With screenshot capture, save the browser's PNG output in a dedicated frames directory, using zero-padded names in playback order. Choose three to six distinct states. To show continuous motion, use a video recording if the browser workflow supports it. Match the recording size to the viewport and finalize the video before encoding.
5. Preview the source for readability and unintended content. If the run fails, record a fresh sequence. Keep diagnostic files separate from the selected frames.

## Encode the GIF

Resolve `<SKILL_DIR>` to the directory containing this `SKILL.md`. Replace `python` with `python3` where required. Use absolute paths for input and output.

```sh
python "<SKILL_DIR>/scripts/encode_gif.py" \
  /absolute/path/to/demo.webm \
  /absolute/path/to/demo.gif \
  --start 2 --end 32 --speed 2 --final-hold 3 \
  --fps 10 --max-width 1200 --colors 128
```

`--start` and `--end` select one continuous source interval in seconds. Defaults retain the full video at 1× speed and add a two-second final hold. `--speed` changes playback speed; disclose it and the selected interval beside the GIF so the demo cannot imply measured response latency. Use observed video times, not guessed wall-clock offsets, and preserve the complete cause and outcome of the demonstrated behavior. The final hold repeats the last selected frame. `--fps` sets the encoded GIF frame rate; increasing it cannot recover motion that the source recording did not capture. Keep the original recording for QA and use frames from a single run.

The encoder probes WebM container duration, applies trim and speed before palette conversion, and checks encoded duration, animation, width, and byte size. It refuses an empty or out-of-range interval, a selection shorter than two output frames, mode-inappropriate flags, and accidental overwrite. Reduce `--max-width`, then `--colors` or `--fps` for a large artifact; preserve readable text. Use `--force` only after resolving the exact output path.

### Screenshot capture

When continuous video is unavailable or the user requests a storyboard, follow the available browser-control workflow. Capture three to six verified states from one isolated run with the browser's screenshot API. Save returned image bytes directly under one run directory as `00-initial.png`, `01-typed.png`, and so on; use identical dimensions and crop. For a transient state, poll its DOM marker and capture within the same browser-script call.

```sh
python "<SKILL_DIR>/scripts/encode_gif.py" \
  /absolute/path/to/frames /absolute/path/to/demo.gif \
  --durations 1.5,1.5,1.5,3.5 --fps 10 --max-width 1200 --colors 128
```

One duration applies to every screenshot; otherwise supply one positive duration per frame and hold the settled state longest. Directory input rejects fewer than two frames and mismatched dimensions or duration counts. Video timing flags apply only to video files; `--durations` and `--pattern` apply only to screenshot directories.

## Verify the artifact

1. Read the encoder's JSON summary and confirm the output path, source interval and speed (or screenshot count), encoded frame count, dimensions, duration, and byte size.
2. Visually read the encoded GIF itself, not only the source frames. Confirm that the transition is legible, the last state is held long enough, and no sensitive content appears. If the viewer renders only the first frame, decode representative frames from the encoded GIF with `ffmpeg` and inspect those; the pre-encode screenshots do not prove the encoded order, palette, or final hold.
3. When working inside a Git checkout, use `git status --short` to check for unintended artifacts. Keep scratch captures outside tracked source paths.
4. Return the absolute GIF path, render it when the client supports local media, and state whether the recording used a real API, fixture, or another transport. When the task does not include attaching the GIF to a pull request, stop here.

Encoder maintenance: run `python -B -m unittest discover -s "<SKILL_DIR>/scripts" -p 'test_*.py' -v` with the media prerequisites installed.

## Optional PR attachment

Only publish when the user requests attaching the GIF to a PR. Check the live PR head against the demonstrated revision and read the current body first. If the head changed, verify the demo against the new revision before attaching.

Check `gh pr edit --help` or `gh pr create --help` for `--attach`. When supported, place a Markdown image reference such as `![Filter demo](demo.gif)` in a temporary UTF-8 body file alongside the GIF. Preserve the existing PR text. From that directory, use `gh pr edit <PR-URL> --body-file body.md --attach demo.gif` or the corresponding create command with the intended repository and branch. Recheck the PR head, body and uploaded image. If uploading is unavailable, return the verified local file and explain the blocker.

For a large demo, reduce width, palette or frame rate while keeping text legible. If needed, encode consecutive non-overlapping intervals of the same recording into numbered parts. Verify each one and use one attachment flag per part.
