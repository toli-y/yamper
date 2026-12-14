# Model inventory

Models in this folder and their parameters. Add or update an entry whenever a model is added, replaced or re-exported.

Last updated: 2026-12-12

## Summary

| File | Animal | Size | Triangles | Vertices | Bones | Animations | Colored | License |
|---|---|---|---|---|---|---|---|---|
| [cat_animation.glb](cat_animation.glb) | Cat | 1,743 KB | 902 | 785 | 52 | 14 | Yes (textured) | CC-BY-4.0 |
| [sphynx_cat__rigged__animated_10_anims.glb](sphynx_cat__rigged__animated_10_anims.glb) | Cat | 30,247 KB | 43,308 | 33,524 | 108 | 12 | Yes (textured) | CC-BY-4.0 |
| [dog_warrior_3d_character_model_free.glb](dog_warrior_3d_character_model_free.glb) | Dog | 6,632 KB | 18,769 | 22,899 | none | none | Yes (textured) | CC-BY-4.0 |
| [tuxedo_cat_animated_2.0.glb](tuxedo_cat_animated_2.0.glb) | Cat | 567 KB | 6,376 | 4,025 | 47 | 6 | Yes | CC-BY-4.0 |
| [the_eternal_-_stylized_animated_model.glb](the_eternal_-_stylized_animated_model.glb) | Figure | 8,696 KB | 82,834 | 70,048 | 820 | 1 | Yes (unlit) | CC-BY-4.0 |
| [donkey.glb](donkey.glb) | Donkey | 1,068 KB | 2,000 | 4,044 | 50 | 13 (26 clips) | Yes | CC0 |
| [cat_low_poly.glb](cat_low_poly.glb) | Cat | 384 KB | 11,822 | 7,696 | none | none | No (white) | CC-BY-4.0 |
| [cat_low_poly_rigged.glb](cat_low_poly_rigged.glb) | Cat | 1,255 KB | 11,822 | 7,692 | 29 | 19 | No (white) | CC-BY-4.0 |
| [cat_low_poly_rigged.blend](cat_low_poly_rigged.blend) | Cat | 2,177 KB | 11,822 | 7,388 | 29 | 19 | No (white) | CC-BY-4.0 |

Dimensions below are in model units, in the rest pose, using glTF / Three.js axes (Y up). Both animals face **+Z**. The donkey and the cat use very different scales, so rescale them when they share a scene.

## donkey.glb

- **Title / author:** "Donkey" by Quaternius
- **Source:** https://poly.pizza/m/qmX6nhnvp7
- **License:** Public Domain (CC0), no credit required
- **Original filename:** `Donkey by Quaternius - qmX6nhnvp7.glb` (copied unchanged)
- **Generator:** FBX2glTF v0.9.7
- **Dimensions (width × height × length):** 1.16 × 3.95 × 4.71
- **Meshes:** 1 mesh (`Donkey`) in 8 parts, one per material. No UVs, textures, vertex colors or shape keys.

### Materials

Flat colors, shown as sRGB.

| Material | Color |
|---|---|
| `Main` | `#6C6E6D` |
| `Main_Light` | `#A8A8A8` |
| `Main_Dark` | `#323232` |
| `Hair` | `#323232` |
| `Muzzle` | `#372E21` |
| `Hooves` | `#3E3B36` |
| `Eye_Dark` | `#141414` |
| `Eye_White` | `#CBCBCB` |

### Skeleton (50 bones, armature `AnimalArmature`)

- **Body:** `Body`, `Back`, `Torso`, `Torso2`, `Torso3`
- **Neck and head:** `Neck1`–`Neck3`, `Head`
- **Ears:** `Ear1`–`Ear4` (`.L`, `.R`)
- **Front legs:** `FrontShoulder`, `FrontUpperLeg`, `FrontLowerLeg` (`.L`, `.R`)
- **Back legs:** `BackShoulder`, `BackLeg`, `BackUpperLeg`, `BackLowerLeg` (`.L`, `.R`)
- **Tail:** `Tail1`–`Tail7`
- **IK helpers:** `PoleTarget`, `PoleTargetBack`, `IKFrontLeg`, `IKBackLeg`, `FF`, `FFB` (`.L`, `.R`)

### Animations (24 fps)

| Clip | Seconds |
|---|---|
| `Idle` | 3.33 |
| `Idle_2` | 3.33 |
| `Idle_Headlow` | 3.33 |
| `Eating` | 6.00 |
| `Walk` | 1.17 |
| `Gallop` | 0.50 |
| `Gallop_Jump` | 1.38 |
| `Jump_toIdle` | 1.50 |
| `Attack_Headbutt` | 1.58 |
| `Attack_Kick` | 0.79 |
| `Idle_HitReact_Left` | 0.46 |
| `Idle_HitReact_Right` | 0.50 |
| `Death` | 0.83 |

Each clip also exists a second time as `AnimalArmature|<name>`. The durations match except `AnimalArmature|Death`, which is 1.00 s.

## cat_low_poly.glb

The unmodified source model. It is not in the Model Explorer.

- **Title / author:** "Cat Low Poly" by [lilyjoyhanna](https://sketchfab.com/lilyjoyhanna)
- **Source:** https://sketchfab.com/3d-models/cat-low-poly-88c519da2bdc485eac3f63e6e444a404
- **License:** [CC-BY-4.0](http://creativecommons.org/licenses/by/4.0/), credit required
- **Generator:** Sketchfab-12.67.0
- **Dimensions (width × height × length):** 12.59 × 37.25 × 54.76
- **Meshes:** 4 (`Object_2` body, `Object_3`, `Object_4`, `Object_5`), with UVs, no textures or shape keys
- **Materials:** `initialShadingGroup`, `Cat2SG`, `phongE1SG`, `phongE2SG`, all white
- **Skeleton / animations:** none
- **Three.js note:** materials use `KHR_materials_pbrSpecularGlossiness`, which current Three.js (including 0.185.1) does not support. Use the rigged file.

## cat_low_poly_rigged.glb

The cat above with a skeleton and animations added (modified from the original).

- **Credit:** same author, source and CC-BY-4.0 license as `cat_low_poly.glb`; also stored in the file's `copyright` field
- **Generator:** Khronos glTF Blender I/O v5.3.43
- **Dimensions (width × height × length):** 12.59 × 37.25 × 54.76
- **Meshes:** `CatBody` (6,250 tris), `CatEyes` (2,128), `CatNoseMouth` (2,952), `CatWhiskers` (492), with UVs, no textures or shape keys
- **Materials:** `initialShadingGroup` (body), `phongE1SG` (eyes), `phongE2SG` (nose and mouth), `Cat2SG` (whiskers). Non-metallic, roughness 0.6, no color set, so they render white. Assign colors per mesh in code. Model Explorer paints 30 coats (`CAT_COATS`: tabby, marble, spotted, ticked, solid, white spotting, colorpoint, calico, tortoiseshell, smoke) and slit-pupil eyes with shaders, from each point's rest position, so no textures are needed.
- **Animations:** `idle` (6.00 s), `walk` (1.20 s), `gallop` (0.67 s), `scratch` (0.80 s, one forepaw), `double_scratch` (1.20 s, rears up, both forepaws), `pounce` (2.20 s), `jump` (1.30 s), `leap` (0.90 s), `roll` (1.40 s), `look_around` (4.50 s), `groom` (4.00 s), `stretch` (3.50 s), `head_shake` (1.20 s), `sniff` (3.00 s), `die` (1.80 s, holds the last pose). All play in place: code moves the model and adds jump height. Paws do not slide when the ground speed is about 16.9 model units per second for `walk` (single-tracked) and 72 for `gallop`, at normal playback. `jump` (standing) is airborne from 27% to 72% of the clip and lands front paws first; `leap` (running jump) is airborne from 15% to 72.3%, lands on the gallop's front footfall and ends on its first hind footfall, so `gallop` can follow from its start. `pounce` is airborne from 46% to 74%, and `roll` turns over (to the cat's left) from 20% to 78%.

### Skeleton (29 bones, armature `CatRig`)

- **Body:** `root`, `hips`, `spine`, `chest`
- **Head:** `neck`, `head`, `ear.L`, `ear.R`
- **Front legs:** `shoulder`, `upper_arm`, `forearm`, `front_paw` (`.L`, `.R`)
- **Hind legs:** `thigh`, `shin`, `hock`, `hind_paw` (`.L`, `.R`)
- **Tail:** `tail.1`–`tail.5`

Three.js removes dots from node names when loading, so `ear.L` becomes `earL` and `tail.1` becomes `tail1`. The same applies to the donkey's bones.

## cat_low_poly_rigged.blend

Editable Blender 5.3 file for `cat_low_poly_rigged.glb`: same four meshes and `CatRig` armature, with the same 19 actions. Edit this file and re-export the `.glb`.

## cat_animation.glb

A textured, animated cat. It is a different model from the low-poly cat above.

- **Title / author:** "cat animation" by [hino](https://sketchfab.com/Slava251114)
- **Source:** https://sketchfab.com/3d-models/cat-animation-9c5c0721cc3b4c068706085a2b3e0dc8
- **License:** [CC-BY-4.0](http://creativecommons.org/licenses/by/4.0/) as stated in the file, credit required. Bone names such as `HatPoint` and `WearItems` suggest it may come from a game, so the license is worth checking before wider use.
- **Generator:** Sketchfab-0.13.0
- **Geometry:** 902 triangles, 785 vertices, one mesh, one texture (`cu_cat_col_low_3`)
- **Skeleton:** 52 joints (`cu_cat_*`)

### Animations

The clips play in place; code has to move the model. The jump clip has no height either.

| Clip | Seconds |
|---|---|
| `A_idle` | 1.97 |
| `A_walk` | 0.97 |
| `A_run` | 0.47 |
| `AtoB` | 1.30 |
| `B_wash` | 3.97 |
| `B_idle` | 1.97 |
| `A_jump_idle_noloop` | 1.97 |
| `A_nail_pole_start` | 1.30 |
| `A_nail_pole_idle` | 1.97 |
| `A_nail_pole_end` | 1.30 |
| `A_hang` | 2.00 |
| `A_eat_no_loop` | 1.97 |
| `C_Sleep` | 1.97 |
| `A_punch_R` | 0.60 |

## sphynx_cat__rigged__animated_10_anims.glb

Model Explorer uses a compressed copy, `public/model-explorer/models/sphynx_cat.glb`: color textures downscaled to 2048 px and normal maps to 1024 px, geometry and animations unchanged. This original is over Cloudflare's 25 MiB per-file limit.

- **Title / author:** "Sphynx Cat – Rigged & Animated (10 Anims)" by [Animal Animator](https://sketchfab.com/animalanimator)
- **Source:** https://sketchfab.com/3d-models/sphynx-cat-rigged-animated-10-anims-0b86bde7a8b64fd7a459035b339a790f
- **License:** [CC-BY-4.0](http://creativecommons.org/licenses/by/4.0/), credit required
- **Geometry:** 43,308 triangles, 33,524 vertices, 6 meshes, 8 images
- **Skeleton:** 108 joints
- **Animations (seconds):** `Cat_Idle` 6.00, `Cat_Walk` 0.80, `Cat_Trot` 0.53, `Cat_Gallop_Run` 0.40, `Cat_Climb_Tree` 0.73, `Cat_Swim` 0.60, `Cat_Leap_Jump` 2.40, `Cat_Stalk_Hunt` 1.60, `Cat_Hiss_Defensive` 3.60, `Cat_Pounce_Attack` 3.00, `Cat_Lick_Paw` 4.00, `Cat_Bite_Attack` 2.00

## dog_warrior_3d_character_model_free.glb

Model Explorer uses the rigged version, `dog_warrior_rigged.glb` (see below).

- **Title / author:** "Dog warrior 3D character model free" by [iRahulRajput](https://sketchfab.com/rt699448)
- **Source:** https://sketchfab.com/3d-models/dog-warrior-3d-character-model-free-1b9ed8294c514a08b1df2b27e678155f
- **License:** [CC-BY-4.0](http://creativecommons.org/licenses/by/4.0/), credit required
- **Geometry:** 18,769 triangles, 22,899 vertices, 1 mesh, 1 image
- **Skeleton / animations:** none

## tuxedo_cat_animated_2.0.glb

Model Explorer uses the extended version, `tuxedo_cat_extended.glb` (see below).

- **Title / author:** "Tuxedo Cat Animated 2.0" by [DreamNoms](https://sketchfab.com/DreamNoms)
- **Source:** https://sketchfab.com/3d-models/tuxedo-cat-animated-20-783fcb78b55b4394a212c2b6392e1113
- **License:** [CC-BY-4.0](http://creativecommons.org/licenses/by/4.0/), credit required
- **Geometry:** 6,376 triangles, 4,025 vertices, 8 meshes, no textures
- **Skeleton:** 47 joints
- **Animations (seconds):** `IdleNorm` 0.88, `WalkCycle` 1.04, `IdleTailSwoosh` 0.83, `SitDown` 1.00, `IdleSit` 1.00, `StandUp` 1.04

## the_eternal_-_stylized_animated_model.glb

In Model Explorer as `the_eternal.glb` (unchanged copy).

- **Title / author:** "The Eternal - Stylized Animated model" by [Meleagors](https://sketchfab.com/Meleagors)
- **Source:** https://sketchfab.com/3d-models/the-eternal-stylized-animated-model-0e1cf5d115fe49eda318ffe0b2602c56
- **License:** [CC-BY-4.0](http://creativecommons.org/licenses/by/4.0/), credit required
- **Geometry:** 82,834 triangles, 70,048 vertices, 76 meshes, 1 texture, unlit materials
- **Skeleton:** 820 joints
- **Animations (seconds):** `Rig|GalaxyBuilding` 10.00. There is no walk cycle.

## Clips added for Model Explorer

- **`cat_low_poly_rigged.glb` / `.blend`:** added `sit_down` (0.80 s), `sit_idle` (3.00 s), `stand_up` (0.70 s) and `eat` (2.60 s); later rebuilt `gallop`, `jump` and `walk`, added `leap`, and replaced `attack` with `scratch` and `double_scratch`, and added the idles `groom`, `stretch`, `head_shake` and `sniff`, 19 clips in all. Warrior Clans uses a copy as `public/warrior-clans/models/cat.glb`. The body mesh was then slimmed in its rest pose (tucked belly, narrower waist, leaner haunches); bones and weights are unchanged.
- **`dog_warrior_rigged.glb` / `.blend`:** the dog warrior turned to face forward, with a 17-bone skeleton and clips `idle`, `walk`, `run`, `jump`, `jab`, `cross`, `hook`, `kick`, `flying_kick`, `howl`, `sit_down`, `sit_idle`, `stand_up`, `eat`, `die`. Same author, source and CC-BY-4.0 license as the original; modified. Copied to the viewer as `dog_warrior.glb`.
- **`tuxedo_cat_extended.glb`:** the tuxedo cat plus `Run`, `Jump`, `Swipe`, `Pounce`, `Eat`, `Die`. Same author, source and CC-BY-4.0 license; modified. Copied to the viewer as `tuxedo_cat.glb`.
- **The Eternal:** unchanged file. The viewer moves the whole figure to hover, rest and fall.
