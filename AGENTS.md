# Agent instructions

This file is the **only** source of agent guidelines for this repository. Cursor, Claude Code, ChatGPT/Codex/Copilot, and Gemini all load it (directly or through a one-line adapter). Edit this file when the playbook changes. Do not copy these rules into `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/`, or `.github/copilot-instructions.md`.

This repository uses **trunk-based development**. `main` is trunk. Cloudflare deploys the public site from `main` whenever it moves.

The site is a catalog of **browser video games**. Each game is a single HTML page. Use **Three.js** for visualization, effects, and drawing.

## Git workflow

Cloud agents still work on a short-lived `cursor/*` branch and open a pull request. That PR is the delivery vehicle, not a long-lived review queue.

After each iteration (each turn that changed code):

1. Create or update the project's landing page at `public/<project-slug>/index.html`.
2. Update `public/index.html` so the table of contents lists every project and links to its landing page.
3. Commit and push.
4. Create or update the PR against `main`, and mark it ready (`draft: false`).
5. `.github/workflows/merge-to-trunk.yml` squash-merges `cursor/*` PRs into `main` and deletes the branch.
6. In the reply to the user, include a markdown link they can open to view the updated app: `https://yamper.anatoly-yevtushenko.workers.dev/<project-slug>/`. If the hub list changed, also link `https://yamper.anatoly-yevtushenko.workers.dev/`.
7. Fetch `origin/main` before the next iteration. Do not keep committing on a merged branch.

To hold a PR open, add the `do-not-merge` label. Only do that when the user asks.

## Public site

Static files live in `public/`. `wrangler.toml` deploys them as a Workers assets-only project (`wrangler deploy`, not `wrangler pages deploy`). After a merge, Cloudflare publishes the new revision automatically.

- Hub: https://yamper.anatoly-yevtushenko.workers.dev/
- Project landing page: https://yamper.anatoly-yevtushenko.workers.dev/<project-slug>/

## Project layout

```text
public/
  index.html                 # hub table of contents
  <project-slug>/
    index.html               # playable single-page game (landing page)
```

- One folder per project. Slug is lowercase kebab-case.
- Keep project assets inside that folder.
- The hub is a list of projects with links to each landing page. It is not a game.

Hub card to add or update inside `<section class="grid">` in `public/index.html`:

```html
<article class="card">
  <div>
    <h2>Space Runner</h2>
    <p>Dodge asteroids in a Three.js tunnel.</p>
  </div>
  <a class="play-link" href="space-runner/index.html">Play <span aria-hidden="true">→</span></a>
</article>
```

Use **relative** links that point at the file (`space-runner/index.html`), not root-absolute folder links (`/space-runner/`). Relative file links work both when `public/index.html` is opened locally via `file://` and on Cloudflare, where `html_handling = "auto-trailing-slash"` redirects `/space-runner/index.html` to `/space-runner/`. Apply the same rule to links from a game back to the hub (`../index.html`).

## Libraries

Load JavaScript libraries from a CDN. Do not embed, vendor, or copy library source into the repo unless the user asks. Pin versions (import maps or versioned script URLs). Project-specific code stays in the project's HTML; third-party libraries come from the CDN.

## Three.js

Load Three.js from jsDelivr with an import map. Pin **0.185.1** for both the core module and addons. Do not add a bundler, `package.json`, or build step for games.

```html
<script type="importmap">
{
  "imports": {
    "three": "https://cdn.jsdelivr.net/npm/three@0.185.1/build/three.module.js",
    "three/addons/": "https://cdn.jsdelivr.net/npm/three@0.185.1/examples/jsm/"
  }
}
</script>
<script type="module">
  import * as THREE from "three";
</script>
```

## Technical style

Every project landing page and the hub (`public/index.html`) must show a fixed **build badge** in the top-right corner using the **build timestamp as the version number**, and maintain an **acknowledgeable Release Notes list**.

### Timestamp version badge

Keep the badge unobtrusive: very small type, low-contrast color, no interaction.

- **Version = Built timestamp** — use when that iteration was built in **Pacific Time** (`America/Los_Angeles`), formatted as `YYYY-MM-DD HH:MM` (24-hour clock, zero-padded, e.g. `2026-12-10 09:28`). Do not use separate `v1`/`v2` integer prefixes; the timestamp itself is the version number.
- **Placement** — `position: fixed; top: …; right: …;` with `pointer-events: none` so it never blocks gameplay or links.
- **Updates** — refresh the timestamp version whenever you edit that page during an iteration.

```html
<div class="build-badge" aria-hidden="true">2026-12-10 09:28</div>
```

```css
.build-badge {
  position: fixed;
  top: 0.35rem;
  right: 0.5rem;
  z-index: 9999;
  font-size: 0.65rem;
  line-height: 1.25;
  color: rgba(148, 163, 184, 0.72);
  text-align: right;
  pointer-events: none;
  user-select: none;
}
```

### Release notes & acknowledgment

Every game landing page (and the hub) must keep an ordered `RELEASE_NOTES` array keyed by the `YYYY-MM-DD HH:MM` Pacific Time version string:

- **Show until acknowledged** — compare each entry's `version` against the user's last acknowledged timestamp stored in `localStorage` (e.g. `yamper:<slug>:ackVersion`). If there are unacknowledged entries (`!ackVersion || entry.version > ackVersion`), automatically display the Release Notes modal/panel until the user clicks **Acknowledge**.
- **Only new features after acknowledgment** — once the user acknowledges a version, store the latest `YYYY-MM-DD HH:MM` version in `localStorage`. On future iterations, append a new entry to `RELEASE_NOTES` with the new timestamp version so returning users are automatically shown **only** the new features added after their last acknowledged version (`entry.version > ackVersion`).

## Headless mechanics & gameplay testing

Games expose an in-engine deterministic headless simulation & mechanics test harness (`window.WarriorHeadlessTest` and `?autotest=1`) that steps the real simulation loop (`stepSim(dt, steps)`) synchronously without relying on wall-clock timers or adding Node/`package.json`/bundlers:

- **CLI headless runner (Windows PowerShell 5.1 + Headless Chrome/Edge):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\test-headless.ps1
  ```
  Starts an ephemeral local loopback HTTP server over `public/`, launches headless Chromium against `warrior-clans/index.html?autotest=1` across all three visual styles (`stylized`, `pixel`, `realistic` — also filterable via `-Edition stylized|pixel|realistic` or `-Edition warrior-clans|warrior-clans-pixel|warrior-clans-realistic`), verifies all assertions and zero runtime/console errors, and exits `0` on 100% pass (`1` on any failure). Export JSON results with `-JsonOut report.json`.
- **Browser headless runner dashboard:** open `public/warrior-clans-tests/index.html` (or `/warrior-clans-tests/` on Cloudflare) to execute all 66 headless tests across all three visual styles inside hidden iframes via `postMessage`.
