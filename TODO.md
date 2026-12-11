# Warrior Clans — Validation & Issue Tracker (TODO)

All 10 items implemented and verified by deterministic headless simulation tests (`todo_validation_tracker_all_10_fixes`, 66/66 tests across all three visual styles `stylized`, `pixel`, and `realistic` in `public/warrior-clans/index.html`).

---

## 10 Validated Issues — Completed

### 1. [x] [Critical] NPC & Prey Movement Clamped to Old Map Size (`±86` / `±88`)
- **Status:** Resolved in unified simulation core (`public/warrior-clans/index.html`).
- **Implementation:** All NPC, Medicine Cat, wild mob, rogue, and prey movement & patrol bounds scale dynamically with `WORLD_HALF - 4` and `WORLD_HALF - 6` across Small (`135`), Medium (`215`), Large (`300`), and Epic (`380`) maps.

### 2. [x] [Critical] 3D Bridges Placed at Hardcoded `±54` While Collision Uses Dynamic `campCoord`
- **Status:** Resolved across all three visual themes (`stylized`, `pixel`, `realistic`).
- **Implementation:** Bridge geometry builders and `isBridgeAt()` both compute positions from `getCampCoord()` (`MAP_SIZE_PRESETS[mapConfig.size].campCoord`).

### 3. [x] [High] Minimap Rivers & Moonpool Dot Hardcoded to Old `92u` Map Size
- **Status:** Resolved across all three theme `drawMinimap()` renderers.
- **Implementation:** Minimap waterways span `MOONPOOL_POS.z + 14..WORLD_HALF` and `-WORLD_HALF..-14`, and plot the Moonpool at `(toX(MOONPOOL_POS.x), toY(MOONPOOL_POS.z))`.

### 4. [x] [High] WindClan Camp Terrain Flattening & Initial `CLANS[*].camp` Hardcoded to `±54`
- **Status:** Resolved across `CLANS` initializers and all three `terrainHeight()` functions.
- **Implementation:** `CLANS[*].camp` initializes to `MAP_SIZE_PRESETS.medium.campCoord` (`±126`) and `terrainHeight()` flattens all four Clan camp terraces around `(c.camp.x, c.camp.z)`.

### 5. [x] [Medium] Stale Control Prompts Still Say `"Press Space to Spar"` / `Space` to Pounce
- **Status:** Resolved in `MENTOR_TIPS` and `#promptBanner`.
- **Implementation:** Updated `MENTOR_TIPS[0]` to `Click / 1 to Claw (or Space + Click for Jump-Kick)` and verified Apprentice sparring prompts display `Click/1 to Spar`.

### 6. [x] [Medium] Wild Mob Respawning Missing in Pixel & Realistic Editions (and Packs Don't Respawn as Packs)
- **Status:** Resolved in unified simulation core (`handleNpcDefeated` + `updateTimersAndVisualPiles`).
- **Implementation:** Replaced wall-clock `setTimeout` calls with deterministic simulation-time `game.wildRespawnQueue` and `game.rogueRespawnQueue` across all visual styles. Eliminated packs (Stray Dog Packs, Fox Pairs, Stag Pairs) reform as coordinated multi-member packs in the outer wilderness after 32s, and aquatic River Otters respawn in water.

### 7. [x] [Medium] Swooping Hawk & Marsh Adder Reuse Quadruped Leg Animation
- **Status:** Resolved via species-branched `animateEntityRig()` in `updateNpcs()`.
- **Implementation:** Hawks and Owls flap wings symmetrically on `rotation.z` while banking and gliding at variable altitude (`bodyPivot.position.y`), Marsh Adders undulate sinusoidally across their body segments, and Hedgehogs waddle.

### 8. [x] [Medium] Medicine Cat Herb Carry Shows Brown Meat Mesh & Medicine/Nursery Dens Don't Heal Resting Cats
- **Status:** Resolved across all three `createCatModel()` builders, save-load restoration, and `updatePlayer()`.
- **Implementation:** Medicine Cats display the green `heldHerb` mesh (`heldPrey.visible = false`) whenever `carriedHerbs > 0`, and `nearDen` includes both `nurseryDenPos` (`7.5 HP/s`) and `medicineDenPos` (accelerated `13.5 HP/s` herbal regen, ×1.5 for Medicine-Trained cats).

### 9. [x] [Low] `rebuildWorld()` Leaks GPU Geometry/Material Buffers on Restart or Map Size Change
- **Status:** Resolved via universal `disposeWorldTree()`.
- **Implementation:** Disposes all non-shared static geometries and materials on `rebuildWorld()` as well as dynamic NPC, boss, prey, fieldcraft, and FX meshes on removal or restart.

### 10. [x] [Low] Code Duplication & Minor Feature Drift Across the 3 Editions
- **Status:** Resolved by converging all three editions into `public/warrior-clans/index.html` with one simulation core and three live-switchable visual themes (`stylized`, `pixel`, `realistic`).
- **Implementation:** Brought camera-to-player tree canopy occlusion fading (`updateFoliageFade` with non-mutating cached transparent fade clones) and Steaming Hot-Spring healing to all three visual styles, with lightweight redirects at `public/warrior-clans-pixel/` and `public/warrior-clans-realistic/`.
