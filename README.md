
# AeroDream

**A Frutiger Aero-inspired shader pack for Minecraft Java Edition.**

Crystal-blue water, fresh greens, glossy highlights and soft pastel evenings.
The Living Worlds development update adds rain puddles, biome atmosphere,
underwater light shafts, dimension styling, handheld light, moon phases,
shooting stars, and optional resource-pack material maps.
Glass & Motion extends it with stained-glass shadows, volumetric clouds,
weather-driven gusts, geometric water waves, visible-source colored block light,
optional temporal anti-aliasing, and cinematic framing. The latest effects add
foliage backlighting, torch flicker, cave adaptation, heat shimmer, frosted
reflections and photo star trails. Valley fog, storm fronts, biome-dependent
water optics and optional Iris voxel lighting expand the atmospheric effects.

## Features

- Clear water with waves, screen-space reflections, refraction and shoreline foam
- Animated lakebed caustics, underwater bubbles and shadow-tested underwater sunlight
- Rooted foliage wind, backlit grass, leaves and petals, moving cloud shadows and dew sparkle
- Rain rings, wet surface gloss, and irregular puddles that grow and dry with wetness
- Climate-aware haze: humid jungle air, warmer dry horizons and crisp cold/high terrain
- Pastel sunsets, blue hour, after-rain rainbows, moon phases and rare shooting stars
- Glass reflections, pearlescent ice, snow sparkles and optional night auroras
- Amber/soul-teal Nether lighting and a pearlescent violet End sky
- Warm or cool handheld lights from either hand, with adjustable strength and radius
- Optional oldPBR and LabPBR 1.3 normal/smoothness maps on terrain and translucent materials
- Colored sunlight through glass, including water caustics and underwater shafts
- Optional clouds with volume, internal shading, and support for flying through them
- Weather gusts and small water height waves with matching reflection normals
- Depth-tested colored light from visible lamps and material-map emission
- Optional TAA with camera reprojection, neighborhood clipping and depth rejection
- Gradual eye adaptation in Overworld caves and gentle flicker from flame lights
- Optional heat shimmer over visible lava and magma and rough glass reflections
- Photo mode with optional star trails and cinematic bars
- Drifting lowland fog that catches sunlight, lightning and nearby voxel lights
- Dark storm fronts, wind-driven rain and lightning illumination on Iris
- Clear shallows, murkier river and swamp water, and a visible underwater surface
- Optional local colored voxel lighting with solid blocks casting shadows

## Visual styles and quality

Color styles are independent of quality: **Classic Aero** has fresh greens and
bright blues; **Tropical Aero** favors turquoise; **Soft Dream** uses gentle pastels.

| Setting | Performance | Balanced | Dream |
|---|---|---|---|
| Shadows | Hard, 1024 | Soft, 1536 | Soft, 2048 |
| Water reflection steps | 8 | 16 | 24 |
| Rain puddles | Off | Sky reflections | Sky + visible scene reflections |
| Underwater shafts | Off | 8 samples | 12 samples |
| Clouds / cloud shadows | Off | On | On |
| Glass scene reflections | Off | Off | On |
| Auroras | Off | Off | On |
| Material maps | Off | Off | Off |
| Colored glass shadows | Off | On | On |
| Cloud shape | Off | Wisps | Volume, 20 steps |
| Visible-source colored block light | Off | 12 samples | 24 samples |
| Temporal anti-aliasing | Off | Off | On |
| Heat shimmer | Off | Low | Medium |
| Valley fog | Off | Low, 8 steps | Medium, 12 steps |
| Storm fronts | Low | Medium | High |
| Voxel lighting | Opt-in on Iris | Opt-in on Iris | Opt-in on Iris |
| Photo mode | Off by default | Off by default | Off by default |

Material maps stay opt-in across all presets because the correct format depends
on your resource pack. Choose it under **Resource-Pack Materials** after selecting
a quality preset. Most new features have independent strength or quality controls.

Start with Balanced for everyday play. Dream adds volumetric clouds and TAA;
cloud integration also runs for reflections and can be expensive. You can enable
**Temporal Anti-Aliasing** independently under **Lighting & Shine**. It replaces
FXAA while active. Wind and water movement can be reduced independently.

Enable **Photo Mode** and set **Star Trail Length** above zero for a simulated
long exposure on clear Overworld nights. **Cinematic Bars** adjusts the framing.
Use F1 to hide the HUD and F2 to capture a screenshot.

Adjust **Foliage Translucency** under **Nature**, **Torch Flicker** and
**Cave-Aware Exposure** under **Lighting & Shine**, and **Heat Shimmer** under
**Performance**. Placed flame lights use visible-source colored lighting to
spread the flicker to nearby surfaces.

**Valley Fog** models a drifting layer around Y53–92, with more mist near dawn
or when the air is wet. **Storm Fronts** changes cloud density and adds slanted
rain. **Lightning Illumination** controls the light from Minecraft lightning on
Iris. **Water Optics** controls depth and turbidity, including the view upward
through the water's underside. The biome tint blends as you move between biomes.

Enable **Voxel Lighting (Iris)** under **Lighting & Shine** to light surfaces
from nearby off-screen lamps. A camera-local grid traces up to six blocks from
mapped emitters and checks solid terrain along the path. It keeps one emitter
per six-block-wide region. Thin geometry and the unrendered parts of chunks can
produce approximate shadows. The visible-source lighting setting remains
available for resource-pack emission and other loaders. The voxel option uses
Iris custom images, compute shaders and reversed shadow culling. [Iris custom images](https://shaders.properties/current/reference/buffers/custom_images/)

## Installation and compatibility

1. Install [Iris Shaders](https://www.irisshaders.dev/) for your Minecraft version.
2. Place the AeroDream folder or release ZIP in `.minecraft/shaderpacks`.
3. Enable AeroDream, select a quality preset, then choose your color style.

The pack targets the Iris/OptiFine shader interface with GLSL 3.30 compatibility
shaders. Separate entry points cover the Overworld, Nether and End. Custom
dimensions use the loader's fallback and may need their own mapping.

The recent lighting, weather, water and Photo Mode changes were tested in
Minecraft 26.3 with Iris 1.11.7 and Sodium 0.9.2. The broader loader and FPS
matrix remains open. See the [validation record](docs/VALIDATION.md).

## Resource-pack materials

With vanilla textures, leave **Material Format** set to **Off**. With a material
resource pack, select **oldPBR** or **LabPBR 1.3** to match its maps; formats cannot
be detected automatically. Normal intensity and material shine are adjustable.

**Glass Roughness** is off by default. With material maps enabled, the red
smoothness channel controls which texels frost. White keeps reflections sharp,
while darker values scatter more. With material maps off, the setting applies
uniformly to glass. Dream includes reflected scene detail when it is visible.

| Format | Normal map | Specular map |
|---|---|---|
| oldPBR | RGB tangent-space normals | R smoothness, G metalness, B emission |
| LabPBR 1.3 | RG normal XY with reconstructed Z, B ambient occlusion | R smoothness, G dielectric F0/metal IDs, A emission |

LabPBR metal IDs use the albedo-metal fallback; alpha 255 is non-emissive.
Height/parallax, porosity and texture-driven subsurface scattering are not
implemented. Water keeps its procedural wave normals. Material maps add surface
detail without altering block geometry.

The encoding follows the [LabPBR material standard](https://shaderlabs.org/wiki/LabPBR_Material_Standard).
Biome transitions use loader-side [custom uniforms](https://shaders.properties/current/reference/shadersproperties/custom_uniforms/).

## Screenshots and performance results

Use the [preset comparison viewer](docs/showcase.html) for matching in-game
captures of noon, sunset, rain, underwater, caves, Nether and End. The
in-game tests used controlled scenes, and the preset showcase captures are pending.

Measured FPS and tested hardware are also pending. The
[capture and benchmark protocol](docs/VALIDATION.md) describes consistent
settings, test scenes and a compatibility matrix. `tools/benchmark.py` calculates
average FPS and 1% lows from real per-frame millisecond CSV captures.

## Development checks

```text
python tools/build_entrypoints.py --check
python -m unittest discover -s tools -p "test_*.py"
python tools/validate.py --compile
```

`--compile` needs `glslangValidator`. On Windows, `--driver` uses a hidden OpenGL
driver context without Python dependencies. CI compiles and links the
dimension, preset and material combinations and the Iris voxel compute shader.
Edit shared programs in `shaders/program`, libraries in `shaders/lib`, and run
`python tools/build_entrypoints.py` after adding programs.

Screen-space reflections cannot show off-screen geometry. Puddles use a skylight
exposure approximation, handheld lights do not cast shadows, and underwater
shafts use the existing directional shadow map. External dynamic-light mods may
add their own lighting; turn Handheld Light to zero if the combined effect is too bright.

Colored block light gathers visible emitters over roughly six blocks and uses
screen-space depth checks; it does not replace Minecraft's off-screen lighting or
provide full voxel/global illumination. Overlapping glass uses the nearest shadow
layer. Water displacement is deliberately small and can be disabled for waterlogged
builds. TAA lacks per-object motion vectors, so fast entities, foliage and ripples
can still trail; disable TAA or lower Temporal Smoothing if needed.
