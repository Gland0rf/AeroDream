#ifndef AERO_VOXELLIGHT_GLSL
#define AERO_VOXELLIGHT_GLSL

#include "/lib/voxel_options.glsl"

#ifdef AERO_VOXEL_ACTIVE
uniform sampler3D aeroVoxelLightSampler;
#endif

vec3 aeroVoxelLight(vec3 playerPos) {
#ifdef AERO_VOXEL_ACTIVE
    if (VOXEL_LIGHT_STRENGTH < 0.001) return vec3(0.0);
    vec3 grid = playerPos + aeroVoxelOffset(cameraPosition);
    float edge = min(min(grid.x, grid.y), grid.z);
    vec3 farEdge = float(AERO_VOXEL_SIZE) - grid;
    edge = min(edge, min(min(farEdge.x, farEdge.y), farEdge.z));
    if (edge < 0.5) return vec3(0.0);
    return textureLod(aeroVoxelLightSampler, grid / float(AERO_VOXEL_SIZE), 0.0).rgb
         * smoothstep(0.5, 3.5, edge) * VOXEL_LIGHT_STRENGTH;
#else
    return vec3(0.0);
#endif
}

#endif
