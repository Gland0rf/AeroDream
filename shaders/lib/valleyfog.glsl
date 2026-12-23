#ifndef AERO_VALLEYFOG_GLSL
#define AERO_VALLEYFOG_GLSL

float aeroValleyDensity(vec3 world, float time) {
    vec2 wind = vec2(0.33, 0.12) * time;
    float floorMask = smoothstep(53.0, 62.0, world.y);
    float ceiling = 73.0 + aeroNoise((world.xz - wind) * 0.027) * 19.0;
    float canopy = 1.0 - smoothstep(ceiling - 12.0, ceiling, world.y);
    float wisps = aeroNoise((world.xz - wind * 1.6) * 0.075 + world.y * vec2(0.042, 0.030));
    return floorMask * canopy * smoothstep(0.20, 0.78, wisps);
}

vec4 aeroValleyFog(vec3 ray, float sceneDistance, vec3 sunDir, float skyExposure) {
    if (VALLEY_FOG < 0.001 || aeroOverworld() < 0.5 || skyExposure < 0.01) return vec4(0.0);
    float moisture = max(aeroMorning() * 0.80, rainStrength * 0.78);
    moisture = max(moisture, aeroClimate().z * 0.46);
    if (moisture < 0.01) return vec4(0.0);

    float start = 1.0;
    float finish = min(sceneDistance, 150.0);
    if (abs(ray.y) > 0.0001) {
        float bottom = (53.0 - cameraPosition.y) / ray.y;
        float top = (92.0 - cameraPosition.y) / ray.y;
        start = max(start, min(bottom, top));
        finish = min(finish, max(bottom, top));
    } else if (cameraPosition.y < 53.0 || cameraPosition.y > 92.0) {
        return vec4(0.0);
    }
    if (finish <= start) return vec4(0.0);

    float stepLength = (finish - start) / float(VALLEY_FOG_SAMPLES);
    float density = 0.0;
    for (int i = 0; i < VALLEY_FOG_SAMPLES; i++) {
        vec3 world = cameraPosition + ray * (start + (float(i) + 0.5) * stepLength);
        density += aeroValleyDensity(world, frameTimeCounter);
    }
    float alpha = 1.0 - exp(-density * stepLength * moisture * skyExposure * VALLEY_FOG * 0.055);
    float daylight = smoothstep(-0.15, 0.28, sunDir.y);
    vec3 inFog = ray * mix(start, finish, 0.34);
    float lit = 1.0;
#if SHADOW_QUALITY > 0
    vec3 shadow = aeroShadowCoordinate(inFog);
    if (aeroInsideShadow(shadow)) lit = aeroLuma(aeroShadowSample(shadow, 0.001));
#endif
    float forward = pow(max(dot(ray, sunDir), 0.0), 6.0);
    vec3 color = mix(vec3(0.14, 0.20, 0.32), vec3(0.58, 0.75, 0.83), daylight);
    color += vec3(0.30, 0.22, 0.12) * forward * daylight * lit * (1.0 - rainStrength * 0.75);
    color += vec3(0.56, 0.71, 1.0) * aeroLightningAt(inFog);
    color += aeroVoxelLight(inFog) * 0.58;
    return vec4(color * alpha, alpha);
}

#endif
