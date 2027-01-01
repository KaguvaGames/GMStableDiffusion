// A sheet of paper with a drawing or a painting on it, and the front with which one becomes the other
precision highp float;
varying vec2 v_uv;
uniform sampler2D u_next;
uniform vec4 u_book;
uniform vec3 u_shape; // the sheet's size in grain cells (0: 16 x 9), how much darker it is (lamp light) // how away the next picture has come (0 .. 1), is this one a painting, is the next one, how bright the front is

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float grain(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cloud(vec2 p) { return grain(p) * 0.55 + grain(p * 2.1 + 3.7) * 0.28 + grain(p * 4.3 + 9.1) * 0.17; }

vec3 on_paper(vec3 c, float painted, vec3 paper, float fine, float inside)
{
    // wax crayon: the paper shows through where its grain is low
    float ink = clamp(distance(c, vec3(1.0)) * 3.0, 0.0, 1.0);
    vec3 crayon = mix(paper, c * (0.90 + 0.16 * fine), ink * (0.62 + 0.38 * smoothstep(0.22, 0.50, fine)));
    // paint: a little of the grain, and a darker rim where it dried
    float rim = inside * (1.0 - inside) * 4.0;
    vec3 paint = mix(paper, c * (0.965 + 0.07 * fine) * (1.0 - 0.35 * rim), inside);
    return mix(crayon, paint, painted);
}

void main()
{
    vec2 cells = u_shape.x > 0.0 ? u_shape.xy : vec2(16.0, 9.0);
    vec2 p = v_uv * cells;
    float fine = grain(p * 34.0) * 0.6 + grain(p * 13.0) * 0.4;
    float large = cloud(p * 1.2);
    vec3 paper = vec3(0.957, 0.929, 0.867) * (0.94 + 0.05 * fine + 0.03 * large);
    vec2 q = min(v_uv, 1.0 - v_uv) * cells;
    float inside = smoothstep(0.0, 0.05, min(q.x, q.y) - 0.06 - 0.20 * cloud(p * 1.9 + 5.0) - 0.05 * fine);
    float away = length((v_uv - 0.5) * vec2(1.15, 0.9)) * 1.1;
    float front = u_book.x * 1.25 - 0.62 * away - 0.45 * large;
    float come = smoothstep(0.0, 0.07, front);
    vec3 now = on_paper(texture2D(gm_BaseTexture, v_uv).rgb, u_book.y, paper, fine, inside);
    vec3 next = on_paper(texture2D(u_next, v_uv).rgb, u_book.z, paper, fine, inside);
    float glow = exp(-abs(front - 0.03) * 26.0);
    float spark = step(0.985, hash(floor(p * 26.0))) * exp(-abs(front + 0.03) * 12.0);
    vec3 c = mix(now, next, come) + (vec3(1.0, 0.66, 0.24) * glow + vec3(1.0, 0.9, 0.6) * spark * 1.6) * u_book.w;
    gl_FragColor = vec4(c * (1.0 - u_shape.z), 1.0);
}
