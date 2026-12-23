#ifndef AERO_STORM_GLSL
#define AERO_STORM_GLSL

#ifdef IS_IRIS
uniform float thunderStrength;
uniform vec4 lightningBoltPosition;
#endif

float aeroStormStrength() {
    float storm = smoothstep(0.55, 1.0, rainStrength);
#ifdef IS_IRIS
    storm = thunderStrength;
#endif
    return storm * STORM_FRONTS * aeroOverworld();
}

float aeroLightningAt(vec3 playerPos) {
#ifdef IS_IRIS
    if (LIGHTNING_INTENSITY > 0.0 && lightningBoltPosition.w > 0.0 && aeroOverworld() > 0.5) {
        vec3 delta = playerPos - lightningBoltPosition.xyz;
        // Approximate the length of the bolt so cloud bases receive light too.
        delta.y -= clamp(delta.y, 0.0, 110.0);
        float distance2 = dot(delta, delta);
        return LIGHTNING_INTENSITY * 0.65 / (1.0 + distance2 * 0.0035);
    }
#endif
    return 0.0;
}

#endif
