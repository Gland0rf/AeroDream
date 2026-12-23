#if MC_GL_VERSION >= 430 && defined(IRIS_FEATURE_CUSTOM_IMAGES) && defined(IRIS_FEATURE_COMPUTE_SHADERS) && defined(IRIS_FEATURE_REVERSED_CULLING)
#extension GL_ARB_shader_image_load_store : require
#endif
#include "/lib/wind.glsl"
#include "/lib/voxel_options.glsl"

uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;

in vec2 mc_Entity;
in vec4 at_midBlock;
out vec2 shadowUV;
out vec4 shadowTint;
flat out int shadowMaterial;

#ifdef AERO_VOXEL_ACTIVE
const float voxelDistance = 36.0;
uniform int renderStage;
layout(r32ui) uniform uimage3D aeroVoxelSolidImage;
layout(r32ui) uniform uimage3D aeroVoxelEmitterImage;

uint aeroVoxelPriority(int material) {
    if (material == 10027) return 7u;
    if (material == 10029) return 10u;
    if (material == 10003) return 3u;
    if (material == 10002 || material == 10016 || (material >= 10024 && material <= 10028)) return 15u;
    return 0u;
}

void aeroVoxelize(int material, vec3 playerPosition) {
    bool solid = renderStage == MC_RENDER_STAGE_TERRAIN_SOLID;
    bool cutout = renderStage == MC_RENDER_STAGE_TERRAIN_CUTOUT
               || renderStage == MC_RENDER_STAGE_TERRAIN_CUTOUT_MIPPED;
    bool translucent = renderStage == MC_RENDER_STAGE_TERRAIN_TRANSLUCENT;
    if (!solid && !cutout && !translucent) return;

    vec3 center = playerPosition + aeroVoxelOffset(cameraPosition) + at_midBlock.xyz / 64.0;
    ivec3 cell = ivec3(floor(center));
    if (any(lessThan(cell, ivec3(0))) || any(greaterThanEqual(cell, ivec3(AERO_VOXEL_SIZE)))) return;

    // Thin or translucent geometry passes light; treat the solid terrain layer as occupied.
    if (solid && material != 10013 && material != 10014 && material != 10022 && material != 10001) {
        imageAtomicMax(aeroVoxelSolidImage, cell, 1u);
    }
    uint priority = aeroVoxelPriority(material);
    if (priority != 0u) {
        uvec3 local = uvec3(cell % AERO_VOXEL_BIN);
        uint packedLight = (priority << 23u) | (uint(material) << 9u)
                         | (local.x << 6u) | (local.y << 3u) | local.z;
        imageAtomicMax(aeroVoxelEmitterImage, cell / AERO_VOXEL_BIN, packedLight);
    }
}
#endif

void main() {
    int material = int(mc_Entity.x);
    vec4 shadowView = gl_ModelViewMatrix * gl_Vertex;
    vec3 playerPosition = (shadowModelViewInverse * shadowView).xyz;
#ifdef AERO_VOXEL_ACTIVE
    aeroVoxelize(material, playerPosition);
#endif
    vec3 displacement = aeroWindOffset(material, playerPosition, cameraPosition,
                                       at_midBlock, frameTimeCounter);
    shadowView.xyz += mat3(shadowModelView) * displacement;

    gl_Position = gl_ProjectionMatrix * shadowView;
    shadowUV = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    shadowTint = gl_Color;
    shadowMaterial = material;
}
