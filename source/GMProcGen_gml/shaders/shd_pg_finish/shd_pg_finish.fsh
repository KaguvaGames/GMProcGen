// The sky behind the scene, the dark where things meet, and haze. The picture's alpha is the distance (0: nothing there)
varying vec2 v_uv;
uniform vec2 u_dot;       // one dot of the picture
uniform vec2 u_lens;      // how wide the view is at distance 1: across, up
uniform vec3 u_low;       // the sky at the bottom of the picture
uniform vec3 u_high;
uniform vec4 u_dark;      // reach in metres, strength, where the haze starts, where it is full
uniform float u_glow;     // the brightest of the backdrop's light, 0: none
vec3 place(vec2 uv, float d) { return vec3((uv * 2.0 - 1.0) * u_lens * d, d); }
void main()
{
    vec4 here = texture2D(gm_BaseTexture, v_uv);
    vec3 sky = mix(u_high, u_low, smoothstep(0.0, 1.0, v_uv.y));
    sky += u_glow * u_low * exp(-6.0 * dot(v_uv - vec2(0.5, 0.42), v_uv - vec2(0.5, 0.42)));
    if (here.a <= 0.01) { gl_FragColor = vec4(sky, 900.0); return; }
    vec3 p = place(v_uv, here.a);
    float l = texture2D(gm_BaseTexture, v_uv - vec2(u_dot.x, 0.0)).a;
    float r = texture2D(gm_BaseTexture, v_uv + vec2(u_dot.x, 0.0)).a;
    float t = texture2D(gm_BaseTexture, v_uv - vec2(0.0, u_dot.y)).a;
    float b = texture2D(gm_BaseTexture, v_uv + vec2(0.0, u_dot.y)).a;
    vec3 across = abs(l - here.a) < abs(r - here.a) ? p - place(v_uv - vec2(u_dot.x, 0.0), l) : place(v_uv + vec2(u_dot.x, 0.0), r) - p;
    vec3 down = abs(t - here.a) < abs(b - here.a) ? p - place(v_uv - vec2(0.0, u_dot.y), t) : place(v_uv + vec2(0.0, u_dot.y), b) - p;
    vec3 n = normalize(cross(down, across));
    if (n.z > 0.0) n = -n;
    float turn = 6.2831 * fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
    float dark = 0.0;
    vec2 reach = u_dark.x / (here.a * u_lens) * 0.5;
    for (int i = 0; i < 24; i++)
    {
        float a = float(i) * 2.39996 + turn;
        float far = sqrt((float(i) + 0.5) / 24.0);
        vec2 uv = v_uv + vec2(cos(a), sin(a)) * far * far * reach;
        if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) continue;
        float d = texture2D(gm_BaseTexture, uv).a;
        if (d <= 0.01) continue;
        vec3 v = place(uv, d) - p;
        float q = dot(v, v);
        dark += max(dot(v, n) - 0.012 * here.a * 0.12, 0.0) / (q + 0.02 * u_dark.x) * max(1.0 - q / (u_dark.x * u_dark.x), 0.0);
    }
    float open = clamp(1.0 - dark * u_dark.y * u_dark.x / 24.0, 0.0, 1.0);
    vec3 colour = here.rgb;
    float bright = max(colour.r, max(colour.g, colour.b));
    open = mix(open, 1.0, clamp(bright - 1.2, 0.0, 1.0));      // lamps stay bright
    colour *= mix(vec3(0.10, 0.10, 0.16), vec3(1.0), open);
    float haze = clamp((here.a - u_dark.z) / (u_dark.w - u_dark.z), 0.0, 1.0);
    gl_FragColor = vec4(mix(colour, sky, haze * haze), here.a);
}
