precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_colour;
uniform vec3 u_state; // the same as u_now of the vertex shader: on Direct3D one name in both only reaches the vertex shader
uniform vec3 u_sun;
uniform vec3 u_eye;
uniform sampler2D u_maps; // heights of the old world (red) and the new one (green)
float grown(vec2 p) { float t = clamp(u_state.x * 1.7 - length(p) / 141.0 * 0.7, 0.0, 1.0); return t * t * (3.0 - 2.0 * t); }
float ground(vec2 p)
{
    vec2 h = texture2D(u_maps, (p / 200.0 + 0.5) * (255.0 / 256.0) + 0.5 / 256.0).rg;
    return mix(h.x, h.y, grown(p)) * 63.75 - 15.0;
}
float lit(vec3 p, float first) // 0 in shadow
{
    float open = 1.0, s = first;
    for (int i = 0; i < 26; i++)
    {
        vec3 q = p + u_sun * s;
        float inside = step(abs(q.x), 100.0) * step(abs(q.y), 100.0);
        open = min(open, 1.0 - inside * clamp((ground(q.xy) - q.z) * 5.0 / (s + 1.5) + 0.25, 0.0, 1.0));
        s += 0.55 + s * 0.09;
    }
    return smoothstep(0.0, 0.75, open);
}
void main()
{
    vec3 n = normalize(v_normal), base = pow(v_colour, vec3(2.2)), p = v_world, sunlight = vec3(1.0, 0.90, 0.74) * 2.1, sky = vec3(0.42, 0.56, 0.74);
    float a = 1.0;
    if (u_state.y > 2.5) // water
    {
        vec3 to = normalize(u_eye - p);
        if (n.z > 0.5)
        {
            float t = u_state.z;
            float deep = -ground(p.xy); // on its own: with t in one line, the HLSL that GameMaker writes loses t
            if (deep < -0.3) discard;
            vec2 w = vec2(sin(p.x * 0.55 + t * 1.3) + sin(p.y * 0.9 - t * 1.7 + p.x * 0.3), cos(p.y * 0.6 - t * 1.1) + sin(p.x * 0.8 + p.y * 0.5 + t * 1.5)) * 0.045;
            w += vec2(sin(p.x * 2.3 + p.y * 1.1 + t * 2.1), cos(p.y * 2.9 - p.x * 0.7 - t * 1.9)) * 0.022 + vec2(sin(p.y * 4.7 + t * 2.7), cos(p.x * 5.3 - t * 3.1)) * 0.014;
            vec3 m = normalize(vec3(w, 1.0)), r = reflect(-to, m);
            float f = 0.03 + 0.97 * pow(1.0 - max(dot(m, to), 0.0), 5.0), s = lit(vec3(p.xy, 0.1), 0.6);
            vec3 c = mix(vec3(0.10, 0.62, 0.60), vec3(0.012, 0.13, 0.29), smoothstep(0.0, 9.0, deep)) * (0.45 + 0.55 * s);
            c = mix(c, vec3(0.55, 0.72, 0.85), f) + sunlight * pow(max(dot(r, u_sun), 0.0), 300.0) * 0.45 * s;
            float foam = smoothstep(0.35, 0.0, abs(fract(deep * 0.55 - t * 0.35 + 0.15 * sin(p.x * 0.7 + p.y * 0.5)) - 0.5)) * smoothstep(2.6, 0.2, deep);
            c = mix(c, vec3(0.95), clamp(foam * 0.65 + smoothstep(0.5, 0.0, deep) * 0.8, 0.0, 0.9) * (0.5 + 0.5 * s));
            base = c;
            a = mix(0.45, 0.93, smoothstep(0.0, 6.0, deep));
        }
        else
        {
            if (p.z < ground(p.xy * 0.99) - 0.1) discard;
            base = mix(vec3(0.05, 0.36, 0.46), vec3(0.01, 0.11, 0.24), clamp(-p.z / 14.0, 0.0, 1.0)) * (0.6 + 0.5 * max(dot(n, u_sun), 0.0));
            a = 0.86;
        }
        gl_FragColor = vec4(pow(base, vec3(1.0 / 2.2)), a);
        return;
    }
    float side = step(n.z, 0.01) * (1.0 - step(0.5, u_state.y));
    if (side > 0.5) base *= 0.75 + 0.35 * step(0.5, fract(p.z * 0.22 + 0.06 * sin(p.x * 0.2 + p.y * 0.2)));
    float s = side > 0.5 ? 1.0 : lit(p + vec3(0.0, 0.0, 0.25), u_state.y > 0.5 ? 1.6 : 0.5);
    vec3 c = base * (sunlight * max(dot(n, u_sun), 0.0) * s + sky * (0.50 + 0.30 * n.z) + vec3(0.10, 0.08, 0.05));
    c = c / (1.0 + c * 0.18);
    gl_FragColor = vec4(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2)), 1.0);
}
