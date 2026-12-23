#ifndef AERO_VOXEL_OPTIONS_GLSL
#define AERO_VOXEL_OPTIONS_GLSL

#include "/lib/settings.glsl"

#ifdef AERO_VOXEL_LIGHT
#if defined(IS_IRIS) && MC_GL_VERSION >= 430 && defined(IRIS_FEATURE_CUSTOM_IMAGES) && defined(IRIS_FEATURE_COMPUTE_SHADERS) && defined(IRIS_FEATURE_REVERSED_CULLING)
#define AERO_VOXEL_ACTIVE
#endif
#endif

const int AERO_VOXEL_SIZE = 36;
const int AERO_VOXEL_BIN = 6;
const int AERO_VOXEL_BINS = AERO_VOXEL_SIZE / AERO_VOXEL_BIN;

vec3 aeroVoxelOffset(vec3 camera) {
    // Keep the emitter bins aligned to the same world blocks as the camera moves.
    return mod(camera, float(AERO_VOXEL_BIN)) + float(AERO_VOXEL_SIZE / 2);
}

#endif
