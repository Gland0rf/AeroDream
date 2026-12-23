#ifndef AERO_WATEROPTICS_GLSL
#define AERO_WATEROPTICS_GLSL

uniform float aeroWaterBiome;

float aeroWaterTurbidity() {
    return aeroSat(aeroWaterBiome) * WATER_OPTICS * aeroOverworld();
}

vec3 aeroWaterScatterColor(float turbidity) {
    return mix(vec3(0.012, 0.22, 0.40), vec3(0.065, 0.19, 0.093), turbidity);
}

float aeroWaterPath(float sceneDistance, float exitDistance) {
    if (exitDistance <= 0.0) return sceneDistance;
    return min(sceneDistance, exitDistance);
}

#endif
