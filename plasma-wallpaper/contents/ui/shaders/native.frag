#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uRes;
    vec2 uCell;
    vec2 uGrid;
    float uAspect;
    float uTime;
    float uYaw;
    float uPitch;
    float uPupil;
    float uLid;
    float uThreat;
    float uGlitch;
    float uEyeScale;
    vec2 uEyeOff;
    vec3 uBg;
    vec3 uEnv;
    vec3 uIris;
    vec3 uSclera;
    vec3 uVeinCol;
    vec3 uPatCol;
    vec3 uSealCol;
    float uEnvMix;
    float uIrisDepth;
    float uVeinAmt;
    int uPatMode;
    float uPatScale;
    float uPatRot;
    float uPatGain;
    float uPatTex;
    float uPatRim;
    float uSealSize;
    float uSealRot;
    float uSealOp;
    float uSealGlowAmt;
    int uSealOn;
    int uSealRGB;
    float uGrain;
    float uGamma;
    float uVignette;
    int uInvert;
    vec2 uAtlasGrid;
};
layout(binding = 1) uniform sampler2D uSealTex;
layout(binding = 2) uniform sampler2D uSealGlow;
layout(binding = 3) uniform sampler2D uAtlas;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7)))
                 * 43758.5453);
}

void main() {
    vec2 fc = qt_TexCoord0 * uRes;
    vec2 cell = floor(fc / uCell);
    vec2 local = fract(fc / uCell);

    float n = hash(cell);
    float t = uTime;

    vec3 bg = vec3(0.020, 0.012, 0.020);

    float glitch = max(
        uGlitch,
        step(10.86, mod(t, 11.0))
    );

    float rowNoise = hash(
        vec2(cell.y, floor(t * 20.0))
    );

    vec2 pos = (cell + 0.5) * uCell / uRes;

    if (uGlitch >= 0.0 && glitch > 0.1 && rowNoise > 0.85)
        pos.x += sin(cell.y * 23.0) * 0.025;

    vec2 p = (pos - vec2(0.5, 0.483))
             * vec2(uRes.x / uRes.y, 1.0);

    float eyeWidth = (uRes.x / uRes.y) * uEyeScale * 0.5;
    float eyeHeight = eyeWidth * 0.421875;
    float X = p.x / eyeWidth;
    float Y = p.y / eyeHeight;

    float blink = clamp(uLid / 0.72, 0.0, 1.0);
    float lid = pow(max(0.0, 1.0-X*X), 0.85)
                * blink;

    vec3 col = bg;
    float v = 0.0;

    if (abs(X) < 1.0 && abs(Y) < lid) {

        vec2 offset = vec2(
            uYaw / 0.56 * 0.198,
            uPitch / 0.44 * 0.0896
        );

        vec2 iris = (p - offset * (eyeWidth / 0.6667)) / (eyeHeight * 0.8667);

        float rr = length(iris);
        float a = atan(iris.y, iris.x);

        float shade = (
            1.0 - pow(
                abs(Y) / max(lid, 0.01), 5.0
            ) * 0.8
        ) * (
            0.74 + 0.26 *
            sqrt(max(0.0, 1.0-X*X))
        );

        if (rr < 1.0) {
            float fiber = 0.5 + 0.5 * sin(
                a * 83.0 + rr * 25.0
                + sin(a * 19.0) * 2.0
            );

            float pupilWidth =
                0.09 + 0.025 * sin(t);

            bool pupil =
                abs(iris.x) < pupilWidth *
                sqrt(max(
                    0.0,
                    1.0-iris.y*iris.y/0.8
                ))
                && abs(iris.y) < 0.9;

            v = pupil ? 0.0 :
                (0.4 + 0.4*fiber + 0.12*n)
                * shade
                * (rr > 0.9 ? 0.34 : 1.0);

            col = vec3(1.0, 0.065, 0.16) * v * 1.35;
        } else {
            v = (0.65 + 0.25*n) * shade;
            col = vec3(0.95, 0.91, 0.89) * v * 1.15;
        }

        float density = clamp(
            v * 0.65 + n * 0.35,
            0.0, 1.0
        );

        float idx = floor(density * 10.0);

        vec2 tile = vec2(
            mod(idx, uAtlasGrid.x),
            floor(idx / uAtlasGrid.x)
        );

        float ink = texture(
            uAtlas,
            (tile + local) / uAtlasGrid
        ).a;

        col = mix(bg, col, ink);
    } else {
        float noise = hash(
            cell + vec2(floor(t*5.0), 0.0)
        );

        if (noise > 0.985 && uGlitch >= 0.0) {
            float idx = floor(n * 10.0);
            vec2 tile = vec2(mod(idx,uAtlasGrid.x),floor(idx/uAtlasGrid.x));
            float ink = texture(uAtlas,(tile+local)/uAtlasGrid).a;
            col += vec3(0.16,0.012,0.025)*ink;
        }
    }

    // CRT scanlines
    float scan = mod(fc.y, 4.0);
    if (uGrain > 0.5) col *= scan < 1.0 ? 0.82 : 1.0;
    col = clamp(bg + (col-bg)*uGamma,0.0,1.0);

    fragColor = vec4(col, 1.0) * qt_Opacity;
}
