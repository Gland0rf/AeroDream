#include "/lib/voxel_options.glsl"

layout(local_size_x = 4, local_size_y = 4, local_size_z = 4) in;

#ifdef AERO_VOXEL_ACTIVE
const ivec3 workGroups = ivec3(9, 9, 9);
uniform usampler3D aeroVoxelSolidSampler;
uniform usampler3D aeroVoxelEmitterSampler;
uniform float frameTimeCounter;
uniform vec3 cameraPosition;
layout(rgba16f) writeonly uniform image3D aeroVoxelLightImage;
#include "/lib/emission.glsl"

bool aeroVoxelClearPath(ivec3 cell, ivec3 lampCell) {
    ivec3 difference = lampCell - cell;
    ivec3 direction = sign(difference);
    vec3 stride = 1.0 / max(vec3(abs(difference)), vec3(0.00001));
    vec3 nextBoundary = stride * 0.5;
    for (int i = 0; i < 12; i++) {
        if (all(equal(cell, lampCell))) return true;
        float boundary = min(min(nextBoundary.x, nextBoundary.y), nextBoundary.z);
        bvec3 crossed = lessThanEqual(nextBoundary, vec3(boundary + 0.00001));
        cell += ivec3(crossed) * direction;
        nextBoundary += mix(vec3(0.0), stride, crossed);
        if (!all(equal(cell, lampCell)) && texelFetch(aeroVoxelSolidSampler, cell, 0).r != 0u) return false;
    }
    return all(equal(cell, lampCell));
}

vec3 aeroVoxelEmitterColor(int material, ivec3 cell) {
    if (material == 10002 || material == 10003) return vec3(1.0, 0.32, 0.07);
    vec3 color = aeroBlockEmission(material);
    if (material == 10028 || material == 10029) {
        vec3 world = vec3(cell) + floor(cameraPosition - aeroVoxelOffset(cameraPosition) + 0.5);
        float phase = fract(dot(world, vec3(0.37, 0.71, 0.49))) * 6.2831853;
        color *= aeroFlameFlicker(phase);
    }
    return color;
}

void main() {
    ivec3 cell = ivec3(gl_GlobalInvocationID);
    vec3 light = vec3(0.0);
    if (texelFetch(aeroVoxelSolidSampler, cell, 0).r == 0u) {
        ivec3 bin = cell / AERO_VOXEL_BIN;
        for (int z = -1; z <= 1; z++) {
            for (int y = -1; y <= 1; y++) {
                for (int x = -1; x <= 1; x++) {
                    ivec3 candidate = bin + ivec3(x, y, z);
                    if (any(lessThan(candidate, ivec3(0))) || any(greaterThanEqual(candidate, ivec3(AERO_VOXEL_BINS)))) continue;
                    uint lamp = texelFetch(aeroVoxelEmitterSampler, candidate, 0).r;
                    if (lamp == 0u) continue;
                    ivec3 local = ivec3((lamp >> 6u) & 7u, (lamp >> 3u) & 7u, lamp & 7u);
                    ivec3 source = candidate * AERO_VOXEL_BIN + local;
                    float distanceToLight = length(vec3(source - cell));
                    if (distanceToLight >= 6.0 || !aeroVoxelClearPath(cell, source)) continue;
                    int material = int((lamp >> 9u) & 16383u);
                    float strength = float(lamp >> 23u) / 15.0;
                    float falloff = 1.0 - distanceToLight / 6.0;
                    light += aeroVoxelEmitterColor(material, source) * strength * falloff * falloff;
                }
            }
        }
    }
    imageStore(aeroVoxelLightImage, cell, vec4(light, 1.0));
}
#else
const ivec3 workGroups = ivec3(1, 1, 1);
void main() {}
#endif
