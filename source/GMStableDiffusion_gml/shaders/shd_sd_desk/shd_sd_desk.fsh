// The desk of the promo pages: dark walnut boards, a warm lamp, cool light from a window on the left
precision highp float;
varying vec2 v_uv;
uniform vec4 u_desk; // width / height, lamp x, lamp y (0 .. 1), lamp size


float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.5 + noise(p * 2.03 + 1.7) * 0.3 + noise(p * 4.11 + 5.3) * 0.2; }

void main()
{
    vec2 p = vec2(v_uv.x * u_desk.x, v_uv.y);
    // boards across the picture, each with its own grain: thin streak along the board, gently waving, and pores
    float board = floor(p.y * 3.6 + 0.37);
    float inb = fract(p.y * 3.6 + 0.37);
    float seed = hash(vec2(board, 3.1));
    vec2 g = vec2(p.x + seed * 13.0, p.y);
    float wave = cloud(vec2(g.x * 1.1, g.y * 7.0)) * 0.9 + noise(vec2(g.x * 4.0, g.y * 30.0)) * 0.08;
    float streak = 0.5 + 0.5 * sin((g.y * 150.0 + wave * 18.0 + seed * 40.0));
    streak = pow(streak, 3.0);
    float broad = cloud(vec2(g.x * 0.7, g.y * 12.0 + seed * 5.0));
    float fine = noise(vec2(g.x * 3.0, g.y * 420.0)) * 0.5 + noise(vec2(g.x * 9.0, g.y * 900.0)) * 0.5;
    float pores = smoothstep(0.80, 1.0, noise(vec2(g.x * 160.0, g.y * 2600.0))) * 0.6;
    float wood = 0.30 + 0.45 * broad - 0.22 * streak - 0.18 * pores + 0.18 * (seed - 0.5);
    vec3 dark = vec3(0.105, 0.058, 0.035);
    vec3 light = vec3(0.39, 0.215, 0.115);
    vec3 c = mix(dark, light, clamp(wood, 0.0, 1.0));
    float seam = smoothstep(0.0, 0.006, inb) * smoothstep(0.0, 0.006, 1.0 - inb);
    c *= 0.35 + 0.65 * seam;
    c += vec3(0.05, 0.035, 0.02) * smoothstep(0.006, 0.02, inb) * (1.0 - smoothstep(0.02, 0.05, inb));   // the lit edge of each board
    // the lamp: warm, soft, with a sheen of varnish
    vec2 d = (v_uv - u_desk.yz) * vec2(u_desk.x, 1.0);
    float r = length(d) / u_desk.w;
    float lamp = exp(-r * r * 1.6);
    float sheen = pow(max(0.0, 1.0 - length(d - vec2(0.05, -0.04)) / (u_desk.w * 0.9)), 6.0) * (0.6 + 0.4 * fine);
    vec3 col = c * (0.18 + 1.55 * lamp * vec3(1.0, 0.80, 0.58)) + vec3(1.0, 0.85, 0.62) * sheen * 0.10;
    // cool light from the left, and a darker room around
    col += c * vec3(0.30, 0.42, 0.65) * 0.55 * smoothstep(0.75, 0.0, v_uv.x) * (0.6 + 0.4 * v_uv.y);
    float vig = length((v_uv - 0.5) * vec2(1.1, 1.25));
    col *= 1.0 - 0.55 * smoothstep(0.35, 0.85, vig);
    col += (hash(v_uv * 1733.0) - 0.5) * 0.012;
    gl_FragColor = vec4(col, 1.0);
}
