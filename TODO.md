# Warrior Clans — Validation & Issue Tracker (TODO)

Validated across all three editions:
- `public/warrior-clans/index.html` (Classic)
- `public/warrior-clans-pixel/index.html` (Pixel Edition)
- `public/warrior-clans-realistic/index.html` (Realistic Edition)

---

## 10 Validated Issues to Address

### 1. [Critical] NPC & Prey Movement Clamped to Old Map Size (`±86` / `±88`)
- **Where:** `updatePrey` / `updateNpcs` / `updatePreyAndNpcs` in all 3 editions (`-86, 86` and `-88, 88`).
- **Impact:** On the new default Medium (`WORLD_HALF = 155`, camps at `±92`) and Large (`WORLD_HALF = 215`, camps at `±130`) maps, clanmates, Medicine Cats, wild mobs, and prey get trapped inside `[-88, 88]` and cannot even re-enter their own camps to deposit prey, drop herbs, or defend camp.
- **Fix:** Replace all hardcoded `-86, 86` and `-88, 88` clamps (and hardcoded random patrol/prey bounds like `110` / `90` / `78`) with `WORLD_HALF - 4` and `WORLD_HALF - 6`.

### 2. [Critical] 3D Bridges Placed at Hardcoded `±54` While Collision Uses Dynamic `campCoord`
- **Where:** `buildBridges()` (Classic) and bridge loops in `buildVoxelWorld()` (Pixel) & `buildRealisticNature()` (Realistic).
- **Impact:** `isBridgeAt()` checks `MAP_SIZE_PRESETS[mapConfig.size].campCoord` (`±92` on Medium, `±130` on Large), but the visible 3D bridge planks and stepping stones are still placed at `z: 54` and `x: -54`. Non-RiverClan cats get blocked on the visible bridges and can walk on invisible water crossings at `±92` / `±130`.
- **Fix:** Use `const cCoord = MAP_SIZE_PRESETS[mapConfig.size].campCoord;` when constructing the southern and western bridges in all 3 editions.

### 3. [High] Minimap Rivers & Moonpool Dot Hardcoded to Old `92u` Map Size
- **Where:** `drawMinimap()` (Classic) and `updateHudAndMap()` (Pixel & Realistic).
- **Impact:** Rivers on the minimap only draw from `z = -68..92` and `x = -92..-14`, stopping halfway across Medium (`±155`) and Large (`±215`) maps. In Pixel and Realistic editions, the Moonpool dot is hardcoded to `toY(-81)` instead of `toY(MOONPOOL_POS.z)`.
- **Fix:** Draw minimap rivers using `MOONPOOL_POS.z + 14` to `WORLD_HALF` and `-WORLD_HALF` to `-14`, and plot the Moonpool at `(toX(MOONPOOL_POS.x), toY(MOONPOOL_POS.z))`.

### 4. [High] WindClan Camp Terrain Flattening & Initial `CLANS[*].camp` Hardcoded to `±54`
- **Where:** `CLANS[*].camp` initializers and `terrainHeight()` (`Math.hypot(x - 54, z + 54) > 16`) in all 3 editions.
- **Impact:** On startup before `rebuildWorld()`, camps initialize at `±54` while `WORLD_HALF` is `155`, and `terrainHeight()` flattens WindClan's camp around `(54, -54)` instead of `(CLANS.wind.camp.x, CLANS.wind.camp.z)`, leaving hilly bumps inside WindClan's camp on Medium/Large maps.
- **Fix:** Initialize `CLANS[*].camp` from `MAP_SIZE_PRESETS.medium.campCoord` (`±92`) and reference `CLANS.wind.camp.x` / `CLANS.wind.camp.z` inside `terrainHeight()`.

### 5. [Medium] Stale Control Prompts Still Say `"Press Space to Spar"` / `Space` to Pounce
- **Where:** Interaction banner (`promptBanner`) and `MENTOR_TIPS[0]` in Classic, Pixel, and Realistic editions.
- **Impact:** `Space` was remapped to **Jump** (and `Click / 1 / J` to **Claw / Air-Kick**), so telling players to press `Space` to spar or pounce causes immediate confusion during Apprentice training.
- **Fix:** Update all prompt strings and Mentor Tip #1 to say `Click / 1 to Claw (or Space + Click for Jump-Kick)`.

### 6. [Medium] Wild Mob Respawning Missing in Pixel & Realistic Editions (and Packs Don't Respawn as Packs)
- **Where:** `handleNpcDefeated()` in Pixel and Realistic editions, and wild mob respawn logic in Classic.
- **Impact:** In Pixel and Realistic editions, defeated wild mobs (Stray Dogs, Badgers, Foxes, Hawks, Adders) never respawn, and in Classic, defeated Stray Dog Packs only respawn as lone dogs (`packId = null`).
- **Fix:** Add unified wild-mob and pack respawn timers across all 3 editions so eliminated packs eventually reform in the outer wilderness.

### 7. [Medium] Swooping Hawk & Marsh Adder Reuse Quadruped Leg Animation
- **Where:** `animateCatRig()` / `createWildMobModel()` in all 3 editions.
- **Impact:** Hawks rotate their wings forward/backward on the X-axis like walking legs instead of flapping vertically on the Z-axis, and Adders remain rigid instead of undulating side-to-side.
- **Fix:** Branch animation in `updateNpcs()` / `updatePreyAndNpcs()` by `npc.mobType` so Hawks flap wings on `rotation.z` while gliding at variable altitude and Adders slither sinusoidally across their body segments.

### 8. [Medium] Medicine Cat Herb Carry Shows Brown Meat Mesh & Medicine/Nursery Dens Don't Heal Resting Cats
- **Where:** `createCatModel()` (`heldPrey`), Medicine Cat herb-gathering AI, and `nearDen` check in `updatePlayer()` across all 3 editions.
- **Impact:** When a Medicine Cat fetches herbs, their mouth displays the brown prey/meat mesh instead of a green herb bundle; resting by the Medicine Cat Den or Nursery also doesn't trigger the camp-den HP regen.
- **Fix:** Add a separate green `heldHerb` mesh to `createCatModel()` for `carriedHerbs > 0`, and include `medicineDenPos` (with faster healing!) and `nurseryDenPos` in the `nearDen` check.

### 9. [Low] `rebuildWorld()` Leaks GPU Geometry/Material Buffers on Restart or Map Size Change
- **Where:** `rebuildWorld()` in all 3 editions.
- **Impact:** Removing meshes from `worldGroup` without calling `.geometry.dispose()` and `.material.dispose()` accumulates WebGL memory across repeated restarts or map-size changes.
- **Fix:** Traverse `worldGroup` before clearing it and dispose every child mesh's geometry and non-shared material cleanly.

### 10. [Low] Code Duplication & Minor Feature Drift Across the 3 Editions
- **Where:** `public/warrior-clans/`, `public/warrior-clans-pixel/`, and `public/warrior-clans-realistic/`.
- **Impact:** All three editions duplicate ~3,500+ lines of identical gameplay, AI, progression, and HUD code, causing drift (for example, Classic is missing the camera-to-player foliage fade that Pixel and Realistic have, and bug fixes must be applied 3×).
- **Fix:** Extract shared game state, geography, AI, progression, and HUD logic into a single ES module (e.g. `public/warrior-clans-core.js`) imported by all three edition pages, leaving each edition focused purely on its visual renderer and models.
