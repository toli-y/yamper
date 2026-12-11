# Warrior Clans — Deep Gameplay Analysis & 5 Big Gameplay Ideas

**Analyzed Build:** `2026-12-10 20:45` (`public/warrior-clans/index.html` unified simulation engine across Stylized 3D, 8-Bit Pixel Voxel, and Naturalist Realistic PBR; 66 deterministic headless tests passing).

---

## 1. Systemic Analysis of the Current Game

### What Already Works Remarkably Well
1. **Unified, Test-Verified 3D Simulation Core:** All three visual styles (`stylized`, `pixel`, `realistic`) now share a single deterministic simulation loop (`stepHeadlessSim`) across 5 handcrafted Premade Maps (*Forest of Fourtrees*, *Lake Territories*, *Sky Gorge & Stone Arches*, *Leaf-bare Frozen Peaks*, *Twolegplace Fringe & Barn*) scaling up to Epic (`760u × 760u`).
2. **Expressive Feline Traversal, Combat & Fieldcraft:** Players have genuine 3D verticality (climbable trees, tree-to-tree Canopy Leaps, `2.8×` aerial Ambush Pounces, Double Jumps, and Spinning Air-Kicks) paired with cat terrain engineering (`[B]` sunken Burrows + `[F]` underground tunnels, `[V]` solid Bramble Fences, `[Z]` Thorn Snare Pits, `[R]` Dismantling).
3. **Autonomous Living Clans & Shared World Bosses:** All four Clans run an organic population and succession loop (`Nursery Kit → Apprentice → Warrior → Deputy → Leader`, plus herb-gathering Medicine Cats), backed by a 5-slot persistent Save/Load & Permadeath system and a 3-life cycling World Boss arena (`Scourge → Tigerstar → Ashfur` every 10 minutes at map center) that rallies all four Clans into joint assaults.

### The 5 Core Gameplay Bottlenecks (Where Depth Plateaus)
Despite a rich sandbox foundation, long-term decision-making currently flattens out after ~15–20 minutes of play because five major loops remain static or disconnected:

| Gameplay Layer | Current Implementation in `public/warrior-clans/index.html` | Why Player Agency Plateaus |
| :--- | :--- | :--- |
| **1. Time, Weather & Camp Safety** | Prey scarcity (`preyAbundanceSelect`) is frozen at game start; camps have an unconditional `15.5u` aggro-immunity bubble. | Stockpiling the Fresh-Kill Pile or Medicine Den never prepares you for an approaching winter, and building Bramble Fences/Traps around camp has no defensive purpose. |
| **2. Territory & Leadership Endgame** | Quadrant borders (`getTerritoryAt`) never move; Cairns only grant flat XP/Popularity; Full-Moon Gatherings are a single `[E]` press. | Reaching Deputy or 9-Lived Leader grants patrol buttons (`assignHuntingPatrol`, `leadBattlePatrol`) without macro-level territory conquest, alliances, or political stakes. |
| **3. Death, Lineage & Post-Warrior Mentorship** | Permadeath (`handlePlayerZeroHp`) deletes the save slot and wipes the entire world; mentorship stops once you graduate to Warrior. | Dying erases hours of built Fieldcraft and Clan history instead of letting you pass the torch to the Kits born in your Clan's Nursery—and you never get to mentor an Apprentice yourself. |
| **4. Boss Phases, Combat Telegraphs & Stealth** | World Bosses and predators deal instant cooldown-based radial hits (`attackCd`); prey spooks on a flat distance circle (`4.6u` / `11.5u`). | World Bosses (`300 HP × 3 lives`) play like oversized stat-checks rather than multi-phase set-piece fights, `[C]` Dash lacks skill-timed counterplay, and hunting ignores wind/scent. |
| **5. Mystical Lore & Medicine Calling** | Camp Dens are passive proximity HP pads; StarClan appears only once at the Moonpool; `clanHerbs` is a single abstract integer. | The signature narrative magic of *Warrior Cats*—StarClan prophecies, Dark Forest dream trials, biome herbology, and playing as a true Medicine Cat—remains largely untapped. |

---

## 2. Five Big Gameplay Ideas to Explore & Implement

Each big idea below is designed as a **flagship gameplay pillar** that interlocks directly with the existing systems in `public/warrior-clans/index.html` (zero bundlers or external dependencies, full compatibility with all 3 live visual styles, 5-slot Save/Load snapshots, and deterministic `window.WarriorHeadlessTest` coverage).

```mermaid
flowchart TD
    S["1. Living Four-Season Wheel & Camp Crisis Sieges"] -->|Scarcity & Raid Pressure| T["2. Dynamic 16-Sector Territory War & Great Rock Diplomacy"]
    S -->|Harsh Winters & Plagues| M["5. StarClan Prophecy Campaigns, Dark Forest & Playable Medicine Path"]
    T -->|Contested Landmarks & Alliances| B["4. Multi-Phase World Boss Arenas, 3D Telegraphs & Wind-Scent Stealth"]
    B -->|High-Stakes Permadeath| D["3. Generational Bloodline Dynasty & Tactical Apprentice Squads"]
    D -->|Persistent World Across Generations| T
```

---

### Big Idea 1: Living Four-Season Survival Wheel (`Newleaf → Leaf-bare`) & Camp Crisis Sieges

#### The Pitch
Turn time into a dramatic survival rhythm. Replace static abundance settings with a continuous **16-minute Four-Season Wheel (`Newleaf → Greenleaf → Leaf-fall → Leaf-bare`)** and a **Day / Dusk / Moonhigh Clock**, punctuated by telegraphed **Camp Crisis Sieges** that lift camp immunity and put your player-built Fieldcraft fortifications (`[B]` Burrows, `[V]` Bramble Fences, `[Z]` Thorn Traps) to the ultimate test.

#### Core Gameplay Mechanics
1. **Dynamic Seasonal World Transformations:**
   - **Newleaf (Spring, 4m):** Fast herb regrowth (`2×`), frequent rain showers (masks scent plumes), swollen river currents, accelerated `45s` Nursery birth timer.
   - **Greenleaf (Summer, 4m):** Peak prey abundance (`1.35×`), dry brushfire hazards, bustling border patrols.
   - **Leaf-fall (Autumn, 4m):** Gusty shifting winds, falling prey density (`0.8×`)—the critical window to rally Hunting Patrols and over-stock your Fresh-Kill Pile and Medicine Den.
   - **Leaf-bare (Winter, 4m):** Prey drops to `0.45×`, open-air hunger drain rises `1.4×`, snow blankets terrain colors dynamically, **deep rivers freeze into walkable slippery ice sheets** (eliminating RiverClan's moat advantage while forcing RiverClan to smash ice-holes to fish!), and under-fed Clanmates risk catching *Whitecough / Greencough* unless cured with stocked Catmint.
2. **Telegraphed Camp Crisis Sieges (Where Fieldcraft Shines):**
   - Every ~7–9 minutes, scouts sound a **45-second Crisis Warning** before an event strikes your camp:
     - **Midnight Badger / Stray Dog Siege:** A coordinated pack charges the camp entrance archway (`entranceAngle`) trying to raid the Fresh-Kill Plinth and Nursery.
     - **BloodClan Scavenger Raid:** Hostile rogues attempt to dismantle outer Bramble Fences and steal herbs.
     - **Greenleaf Brushfire / Flash Flood:** Advancing hazard zones force temporary evacuation.
   - During the 45-second prep window, players weave **Bramble Fences (`[V]`)** to funnel attackers into **Thorn Snare Killzones (`[Z]`)**, station Clanmates on overhanging tree perches for `2.8×` Ambush Pounces, and link an interior Camp **Burrow (`[B]`)** to an exterior forest Burrow so Kits and Elders automatically evacuate underground (`[F]`)!
3. **Natural Lunar Gatherings:**
   - Every 3rd Moonhigh triggers an authentic **Full-Moon Gathering** under glowing silver moonlight, summoning all four Clans to Fourtrees / Gathering Island automatically alongside nocturnal Owl & Mouse surges.

#### Why It's Transformative
- Gives **Fresh-Kill Piles**, **Medicine Herb stocks**, and **Fieldcraft engineering** urgent macro-purpose: you aren't just hunting for your own stomach, you are preparing your entire Clan to survive *Leaf-bare* and repel camp sieges.

#### Implementation Fit
- Extend `game.seasonState = { phase: "greenleaf", timer: 240, dayPhase: 0..1, activeCrisis: null }`.
- Re-tint vertex terrain colors / `PIXEL_WATER_TEX` / `WATER_BUMP` dynamically at season transitions and toggle `isFrozenIceAt(x, z)` inside `isWaterAt()` during *Leaf-bare*.
- Persist `seasonState` in `serializeCurrentGameSnapshot()` and add `four_season_cycle_and_camp_siege_defense` to `WarriorHeadlessTest`.

---

### Big Idea 2: Dynamic 16-Sector Territory Warfare, Contestable Landmarks & Great Rock Diplomacy

#### The Pitch
Break open the hardcoded `(0, 0)` quadrant borders! Partition the wilderness into **16 Contestable Territory Sectors** anchored by Scent Cairns and iconic landmarks (*Sunningrocks*, *Owl Tree*, *Carrionplace*, *Moonlake Causeway*, *Old Red Barn*), backed by a live **4-Clan Diplomacy Matrix (`Allied / Truce / Tense / War`)** negotiated atop the Great Rock during Gatherings.

#### Core Gameplay Mechanics
1. **Living Scent-Border Tug-of-War:**
   - Each border sector tracks Clan Control (`0–100%`). Refreshing Scent Cairns (`[E]`), defeating rival patrols in that sector, and building forward **Bramble Fence Outposts (`[V]`)** shifts sector control toward your Clan.
   - Capturing a sector physically shifts the glowing 3D ground border markers and repaints the live Minimap territory overlay—expanding safe hunting grounds for your AI Warriors while shrinking the rival Clan's range!
2. **Strategic Landmark Ownership Boons:**
   - Controlling key landmarks grants passive Clan-wide advantages across all 5 Premade Maps:
     - **Sunningrocks / Hot-Spring Hollow:** `+30%` Clan passive HP recovery & warmer *Leaf-bare* survival.
     - **Old Red Barn / Carrionplace Ruins:** Continuous mice spawns even during *Leaf-bare* famine.
     - **Ancient Owl Tree / High Eagle Crag:** Extended minimap radar revealing rival raid parties and World Boss timers early.
     - **Brick Garden / Twoleg Fence:** Passive *Catmint* supply for the Medicine Den.
3. **Interactive Great Rock Diplomatic Summits & Deputy/Leader War Orders:**
   - When attending a Full-Moon Gathering at `(0, 0)`, Deputies and Leaders open an interactive **Great Rock Summit Council**:
     - **Forge Alliance / Gift Fresh-Kill:** Share `3` surplus prey or herbs with a struggling Clan to move relations to **Allied** (grants peaceful border passage, joint patrols, and `2` allied relief warriors during Camp Sieges!).
     - **Demand Contested Sector / Issue Ultimatum:** Press a claim on *Sunningrocks*; if refused, triggers a formal **Border War Skirmish** at dawn.
     - **Break the Sacred Truce (High Risk):** Attacking during a Gathering angers StarClan—storm clouds blot out the moon, lightning strikes Fourtrees, and the aggressor Clan suffers a *StarClan Disfavor* debuff!
   - Rival AI Clans dynamically react: if one Clan annexes too many sectors, two weaker rival Clans form a defensive coalition to push them back.

#### Why It's Transformative
- Turns the Deputy and 9-Lived Leader ranks into a true **action-strategy sandbox** where every border patrol, Cairn scent-mark, and Gathering decision reshapes the political map of the forest.

#### Implementation Fit
- Replace static quadrant checks in `getTerritoryAt(x, z)` with a lightweight `4×4` (or `16`-voronoi landmark) `game.territorySectors` ownership array + `game.diplomacy[clanA][clanB]` standing score (`-100..+100`).
- Upgrade the existing Gathering `[E]` handler (`performContextInteract`) to open the `#modalOverlay` Summit Council UI.

---

### Big Idea 3: Generational Bloodline Dynasty ("Continue as Your Kit"), Mate Bonds & Tactical Apprentice Squads

#### The Pitch
Bridge the Nursery Lifecycle, Mentorship, and Permadeath into an endless **Generational Clan Dynasty**. Once you graduate to Warrior, mentor your own `-paw` Apprentice with a real-time tactical squad wheel, bond with a Clanmate to raise Kits in the Nursery, and—when your cat finally loses their last life—**continue playing in the exact same persistent world as one of your grown Kits**, while your fallen cat joins StarClan as a visible ancestral spirit!

#### Core Gameplay Mechanics
1. **Mentor Your Own Apprentice & 4-Command Tactical Squad Wheel (`[4]–[7]`):**
   - Right now, mentorship ends the second you become a Warrior. Instead, your Clan Leader assigns a newly aged Nursery Apprentice (`Mosspaw`, `Fernpaw`, etc.) to **you**!
   - Your apprentice shadows your posture (stalking when you hold `Shift`, climbing adjacent trees when you climb) and levels up three masteries (*Hunting*, *Battle Claws*, *Fieldcraft*) based on what you do together.
   - Issue instant squad commands via hotkeys `[4]–[7]` (scaling from `1` Apprentice as a Warrior up to a `4`-cat war party as Deputy/Leader):
     - **`[4] Pincer / Focus Target`:** Flanking strike that opens back-attack crits on bosses or badgers.
     - **`[5] Canopy / Bush Ambush`:** Squad perches in nearby trees/tall grass waiting to drop when you attack.
     - **`[6] Ferry Prey to Camp`:** Hand your caught prey (`carriedPrey`) to your Apprentice so they sprint it back to the Fresh-Kill Plinth while you stay on the frontier hunting!
     - **`[7] Guard / Retreat to Medicine Den`:** Disengage wounded allies before they die permanently.
2. **Kinship & Mate Affinity → Custom Genetic Litters:**
   - Fight alongside, groom/share tongues (`[E]` in camp), and gift fresh-kill to a chosen Warrior to build **Affinity (`0–100%`)**.
   - At `100%` Affinity, become **Mates**: your next Nursery cycle births `1–3` Kits carrying **blended fur/eye genetics** from both parents plus an inherited **Bloodline Trait** (e.g., *Wind-Runner's Stride* `+12% speed`, *Tiger's Fury* `+15% strong pounce`, *Seer's Ninth Sense*, or *Iron Pelt*).
3. **Pass the Torch on Death (Persistent World Dynasty vs. True Extinction):**
   - When `handlePlayerZeroHp` triggers final death in a saved game:
     - If you have living Kits/Apprentices/Kin in your Clan, you are offered **"Continue Your Bloodline"**—seamlessly transferring control to your chosen offspring in the **same save slot**, preserving every built Burrow, Fence, annexed Territory Sector, Clanmate, and Dynasty Generation counter (`Gen 2`, `Gen 3`, …)!
     - Your previous cat's spirit is enshrined in StarClan: when your descendant eventually travels to the **Moonpool** to become a 9-Lived Leader, **your own past characters visibly appear beside the Moonpool** to bestow lives upon their kin!
     - Permadeath still carries razor-sharp stakes: if your Clan and bloodline are wiped out with no living heir, the save slot is permanently lost.

#### Why It's Transformative
- Solves the biggest frustration of permadeath (losing your world investments) while amplifying the emotional storytelling of *Warrior Cats*: you build a multi-generational saga where apprentices you trained become Deputies and your kits inherit your legacy.

#### Implementation Fit
- Add `mentorId`, `apprenticeId`, `mateId`, `parentNames`, and `bloodlineTraits` to `game.player` and `clanNpcs` in `serializeCurrentGameSnapshot()`, plus `game.starclanAncestors[]` for the Moonpool 9-Lives ceremony (`completeMoonpoolCeremony`).

---

### Big Idea 4: Multi-Phase World Boss Arenas, 3D Telegraphed Predators & Wind-Scent Stealth Ecosystem

#### The Pitch
Transform both high-intensity Boss raids and quiet woodland hunting from distance/timer checks into **skill-expressive 3D spatial gameplay**. Give **Scourge**, **Tigerstar**, and **Ashfur** signature 3-Life Phase Mechanics that use the 3D terrain and trees around Fourtrees, add readable 3D ground telegraphs + **Perfect-Dodge (`[C]`) Ripostes** across predators, and introduce a live **Wind Vector + `[Tab]` Hunter's Nose Scent Trail** system.

#### Core Gameplay Mechanics
1. **3-Life Signature Phases for Each World Boss (`Scourge → Tigerstar → Ashfur`):**
   - Each Boss's 3 lives (`300 HP × 3`) correspond to escalating tactical phases at the center arena:
     - **Scourge (BloodClan Tyrant):**
       - *Life 3:* Rapid dog-tooth claw combos + linear crimson **Shadow Lunge** telegraph.
       - *Life 2:* Summons a ring of destructible **Bone-Studded BloodClan Barricades** & `2` BloodClan enforcers around Fourtrees.
       - *Life 1 (Enraged):* ** Rend-Frenzy Dash**—chains 3 lightning-fast dashes across the clearing; baiting Scourge into the Great Rock or a player Bramble Fence stuns him for `3.0s`!
     - **Tigerstar (Dark Forest Warlord):**
       - *Life 3:* Heavy cleaving swipes + **Seismic Earth-Splitter** shockwave ring (jump over the expanding ring with `[Space]`!).
       - *Life 2:* Blows a war-yowl summoning **Phantom Dark Forest Hounds** from the four corners.
       - *Life 1 (Enraged):* ** Pinning Execution Pounce**—locks onto a Clan Leader or the Player; teammates or a timed `[C]` Dodge Dash breaks the pin for massive counter-damage.
     - **Ashfur (Vengeful Spirit):**
       - *Life 3:* Spectral flame-arc projectiles + misty teleport blinks.
       - *Life 2:* **Ring of Blue Fire** encircles the ground around Fourtrees—players must **climb the four surrounding Great Oaks (`[E]`)**, Canopy-Leap (`[Space]`) across branches above the flames, and land a **`2.8×` Aerial Tree Ambush** onto Ashfur to extinguish his flame shield!
       - *Life 1 (Enraged):* Possesses/confuses nearby AI raiders briefly until struck with a charged `[Q]` Strong Pounce or `[X]` Battle Yowl.
2. **Predator Ground Telegraphs & Perfect-Dodge Riposte:**
   - Wild Boars project a `0.55s` charge lane (sidestepping into a tree trunk self-stuns the Boar); Badgers project a ground-slam circle; Hawks/Owls project a shrinking ground shadow before diving (`[C]` Dash or duck into a `[B]` Burrow to evade!).
   - **Perfect Dodge:** Triggering `[C]` Dash within `0.25s` of an incoming telegraph triggers a brief slow-pulse chime, refunds `50%` Dash cooldown, and empowers your next Claw strike into a **`2.2×` Riposte Lunging Strike**.
3. **Wind-Direction Stealth & `[Tab]` Hunter's Nose Scent Ribbons:**
   - A live **Wind Vector** gently sways grass blades and carries your cat's scent cone downwind. Approaching prey *upwind* cuts spook distance by `60%`; running *downwind* alerts Stags and Rabbits early.
   - Pressing **`[Tab]` (Scent Pulse)** renders shimmering 3D particle ribbons for `5s`: **Gold** ribbons lead to hidden high-value prey through dense foliage, **Emerald** plumes mark rare biome herbs, and **Violet/Crimson** trails reveal sneaking rival patrols or Boss tracks. Rolling in river shallows or peat bogs masks your scent for `30s` of stealth infiltration!

#### Why It's Transformative
- Connects every button on the action bar (`Space` Jump, `E` Tree Climb, `C` Dodge Dash, `Q` Strong Pounce, `B/V/Z` Fieldcraft) directly to enemy and Boss attack geometry—making combat thrilling to master and hunting authentically feline.

#### Implementation Fit
- Drive boss phases cleanly from `boss.lives` (`3`, `2`, `1`) and a deterministic `boss.abilityState` / `telegraphMesh` pool inside `dynamicGroup` (disposed via `disposeWorldTree`), and modulate prey `spookRadius` in `updatePrey(dt)` via `dot(windDir, normalize(preyPos - playerPos))`.

---

### Big Idea 5: StarClan Prophecy Campaigns, The Dark Forest Dream Realm & Full Playable Medicine Cat Path

#### The Pitch
Bring the spiritual soul and herbal depth of the *Warrior Cats* books to life. Let cats curl up to sleep (`[E]`) inside their Camp Den—or gaze into the Moonpool—to enter **interactive Dream Realms** (*StarClan's Hunting Grounds* and *The Place of No Stars / Dark Forest*), launch multi-step **Prophecy Quests** across the 5 Premade Maps, and unlock a full **Playable Medicine Cat Rank & Biome Herbology System**.

#### Core Gameplay Mechanics
1. **Sleep in Camp Dens → StarClan Omen & Prophecy Campaigns:**
   - Pressing `[E]` at your rank's Den lets you **Sleep & Dream**, restoring full HP and awakening your spirit in a starry, low-gravity astral glade where ancestor spirits (including your own fallen Dynasty cats!) deliver **3-Stage Prophecy Riddles** tied to real world landmarks:
     - *Example Prophecy:* *"When blood-red stars shadow the lake, three fangs of ice must be shattered before the dark tide rises."* → Decode the omen at specific landmarks (*Frozen Waterfall*, *Whispering Cave*, *Owl Tree*), rescue trapped kits or cleanse corrupted shrines, and culminate in a special **Eclipse World Event**.
   - Completing Prophecies unlocks permanent **StarClan Constellation Blessings** (e.g., *LionClan's Might*, *LeopardClan's Fleetness*, *TigerClan's Night-Sight*, or *Lion's Jaw* allowing `3` carried prey at once).
2. **The Place of No Stars (Dark Forest Nocturnal Trials — Risk vs. Forbidden Power):**
   - When sleeping with high battle ambition (or after touching a cursed Dark Forest Totem in ShadowClan's marsh), players can accept a secret midnight invitation to **The Place of No Stars**:
   - Fight grueling 1v1 and 1v2 phantom duels in crimson mist to learn **Forbidden Dark Forest Techniques** (e.g., *Shredding Bleed Claws*, *Shadow-Step Ambush*).
   - **Moral Choice:** Over-using Dark Forest moves in front of Clanmates lowers Clan Trust/Popularity, whereas rejecting the Dark Forest and warning the Clans unlocks a server-style **Great Battle Against the Dark Forest** endgame defence event!
3. **Full Playable Medicine Cat Career & 6-Herb Biome Crafting:**
   - Players who choose the **Medicine-Trained** calling (or apprentice under their Clan's Medicine Cat) can rise from `Medicine Cat Apprentice` → `Full Medicine Cat` at the Moonpool:
   - Replace generic `clanHerbs` with **6 physical 3D forageable herbs** distributed across rival biomes—creating tense stealth foraging missions across enemy borders:
     1. **🌼 Marigold** (*ThunderClan Oaks*) — Craft *Staunching Poultice* (`+60 HP`, cures bleed).
     2. **🌿 Catmint** (*Twolegplace Gardens / Ruins*) — Cures *Leaf-bare Greencough* in camp.
     3. **💧 Watermint & Rush** (*RiverClan Banks*) — Masks scent (`45s`) & splints sprained limbs.
     4. **🌱 Traveling Herbs** (*WindClan High Moor*) — Suppresses hunger drain for `90s` on long expeditions.
     5. **🕸️ Cobweb** (*Hollow Logs & Caves*) — Instant battle shield wrap (`+40 Temp HP`).
     6. **🫐 Deathberry / Yew Sap** (*ShadowClan Bog*) — Apply to **Thorn Traps (`[Z]`)** to inflict `45%` slow & poison on trapped bosses/raiders!
   - Medicine Cats walk freely across borders under the Warrior Code (unless carrying stolen prey!), interpret StarClan omens first, and earn Clan reverence by keeping Clanmates alive through plagues and sieges.

#### Why It's Transformative
- Provides a complete **non-linear narrative & roleplaying dimension**: players who love mystical quests, stealth foraging, moral choices, and healing get an entire career path just as rich as combat leadership.

#### Implementation Fit
- Implement Dream Realms cleanly inside the existing single-page Three.js scene by toggling sky/fog presets + hiding overland `worldGroup` while showing an elevated `dreamArenaGroup` at `y = +120` (zero page reload, instant return on waking!).
- Spawn the 6 physical herb nodes via `worldInteractables` weighted by biome quadrant and store a compact `p.herbPouch` object in Save/Load snapshots.

---

## 3. Recommended Exploration & Implementation Roadmap

All five big ideas reinforce one another, and our unified single-engine architecture (`public/warrior-clans/index.html` + `scripts/test-headless.ps1`) makes it easy to ship and verify them incrementally:

| Phase | Big Idea | Relative Effort | Immediate Synergy Unlocked | New Headless Test Suites |
| :--- | :--- | :---: | :--- | :--- |
| **Phase 1** | **#4 Multi-Phase World Bosses, 3D Telegraphs & Wind-Scent Stealth** | Medium | Immediately elevates every hunt, predator fight, and 10-minute Scourge/Tigerstar/Ashfur Boss raid across all 5 maps. | `world_boss_3_phase_mechanics`, `wind_scent_stealth_and_riposte` |
| **Phase 2** | **#1 Living Four-Season Wheel & Camp Crisis Sieges** | Medium | Gives urgent survival stakes to Fresh-Kill Piles, Medicine Den stocks, and `[B/V/Z]` camp fortifications. | `four_season_ice_and_scarcity_cycle`, `camp_crisis_siege_fieldcraft` |
| **Phase 3** | **#3 Generational Bloodline Dynasty & Apprentice Squads** | Medium–High | Turns Permadeath + 5-Slot Saves + Nursery Kits into an addictive multi-generational Clan saga with `[4]–[7]` squad tactics. | `apprentice_mentoring_and_squad_orders`, `bloodline_kit_reincarnation_dynasty` |
| **Phase 4** | **#2 Dynamic 16-Sector Territory War & Great Rock Diplomacy** | High | Unlocks true Deputy/Leader strategic endgame with shifting minimap borders, landmark boons, and Clan alliances. | `territory_sector_capture_and_boons`, `great_rock_diplomacy_alliances` |
| **Phase 5** | **#5 StarClan Prophecies, Dark Forest Trials & Playable Medicine Path** | High | Completes the *Warrior Cats* fantasy with dream realms, 6-herb cross-border foraging, and procedural prophecy quests. | `biome_herb_pouch_and_poultices`, `starclan_dream_prophecy_and_dark_forest` |
