// One sun with soft shadows, a sky, light thrown back by the ground, and lamps painted on a map from above.
// Materials: 0 matt, 1 a lamp, 2 water, 3 the table, 4 earth in layers, 5 smooth, 6 a stone of the wave
varying vec3 v_at;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_kind;
uniform sampler2D u_shade;
uniform sampler2D u_lamps;
uniform vec3 u_sun;
uniform vec3 u_side;
uniform vec3 u_top;
uniform vec4 u_middle;
uniform vec3 u_eye;
uniform vec3 u_sun_colour;
uniform vec3 u_sky_colour;
uniform vec3 u_ground_colour;
uniform vec3 u_far_colour;
uniform vec4 u_field;   // the place the map of lamps covers: middle, half size
uniform vec4 u_more;    // time, lamp strength, soft edge of the shadow, how far the table reaches

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float smooth_noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float shadow(vec3 at, vec3 n)
{
    vec3 q = at + n * 0.0011 * u_middle.w - u_middle.xyz;
    vec2 uv = vec2(dot(q, u_side), dot(q, u_top)) / u_middle.w * 0.5 + 0.5;
    if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 1.0;
    float deep = 0.5 - dot(q, u_sun) / (4.0 * u_middle.w);
    float turn = 6.2831 * fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
    float near_sum = 0.0;
    float near_count = 0.0;
    float wide = u_more.z / u_middle.w;
    for (int i = 0; i < 10; i++)
    {
        float a = float(i) * 2.39996 + turn;
        float d = texture2D(u_shade, uv + vec2(cos(a), sin(a)) * sqrt((float(i) + 0.5) / 10.0) * wide).r;
        if (d < deep - 0.0006) { near_sum += d; near_count += 1.0; }
    }
    if (near_count < 0.5) return 1.0;
    float reach = clamp((deep - near_sum / near_count) * 4.0 * u_middle.w * 0.055, 0.03, u_more.z) / u_middle.w;
    float lit = 0.0;
    for (int j = 0; j < 20; j++)
    {
        float a2 = float(j) * 2.39996 + turn;
        float d2 = texture2D(u_shade, uv + vec2(cos(a2), sin(a2)) * sqrt((float(j) + 0.5) / 20.0) * reach).r;
        lit += d2 < deep - 0.0006 ? 0.0 : 1.0;
    }
    return lit / 20.0;
}

float surface_height(float x) { return 8.6 + 1.5 * sin(x * 0.23 + 0.6) + 0.7 * sin(x * 0.51 + 2.0) + 0.25 * sin(x * 1.3); }

void main()
{
    if (v_kind.y <= 0.0) discard;
    vec3 n = normalize(v_normal);
    vec3 to_eye = normalize(u_eye - v_at);
    vec3 colour = v_colour.rgb * v_colour.rgb;
    float kind = floor(v_kind.x + 0.5);
    float shine = 0.0;
    if (kind == 1.0)
    {
        gl_FragColor = vec4(colour * (1.0 + 7.0 * (1.0 - v_colour.a)) * clamp(v_kind.y * 2.0, 0.0, 1.0), v_kind.z);
        return;
    }
    if (kind == 2.0)
    {
        vec2 w = v_at.xy * 1.6;
        float t = u_more.x;
        float a = smooth_noise(w + vec2(t * 0.55, t * 0.3));
        float b = smooth_noise(w * 1.9 - vec2(t * 0.5, -t * 0.42));
        n = normalize(vec3((a - 0.5) * 0.34 + (b - 0.5) * 0.2, (b - 0.5) * 0.34 - (a - 0.5) * 0.2, 1.0));
        shine = 1.0;
    }
    if (kind == 4.0)
    {
        float down = surface_height(v_at.x) - v_at.z + (smooth_noise(v_at.xz * 1.7) - 0.5) * 0.5;
        vec2 grain = v_at.xz + v_at.y * vec2(0.83, 0.57);
        float stone = smooth_noise(grain * 3.1) * 0.75 + smooth_noise(grain * 6.3 + 4.0) * 0.25;
        colour = vec3(0.30, 0.155, 0.075);
        if (down > 1.7) colour = vec3(0.205, 0.098, 0.052);
        if (down > 4.0) colour = vec3(0.150, 0.085, 0.070);
        if (down > 6.6) colour = vec3(0.115, 0.095, 0.110);
        if (stone > 0.795 && down > 0.9) colour = mix(colour, vec3(0.42, 0.36, 0.31), 0.75);
        colour *= 0.86 + 0.28 * smooth_noise(grain * 6.0);
        if (down < 0.42) colour = vec3(0.16, 0.36, 0.07) * (0.8 + 0.5 * smooth_noise(grain * 5.0));
    }
    if (kind == 5.0) shine = 0.35;
    float far = 0.0;
    if (kind == 3.0) far = smoothstep(0.25, 1.0, length(v_at.xy - u_field.xy) / u_more.w);

    float sun = max(dot(n, u_sun), 0.0);
    if (sun > 0.0) sun *= shadow(v_at, normalize(v_normal));
    float up = n.z * 0.5 + 0.5;
    vec3 light = u_sun_colour * sun + mix(u_ground_colour, u_sky_colour, up);
    vec2 place = (v_at.xy - u_field.xy) / u_field.zw * 0.5 + 0.5;
    if (u_more.y > 0.0 && place.x > 0.0 && place.y > 0.0 && place.x < 1.0 && place.y < 1.0)
        light += texture2D(u_lamps, place).rgb * u_more.y * (0.35 + 0.65 * up) / (1.0 + 0.25 * max(v_at.z, 0.0) * max(v_at.z, 0.0));
    vec3 seen = colour * light;
    if (shine > 0.0)
    {
        vec3 half_way = normalize(u_sun + to_eye);
        float edge = pow(1.0 - max(dot(n, to_eye), 0.0), 4.0);
        float spot = pow(max(dot(n, half_way), 0.0), shine > 0.9 ? 220.0 : 60.0);
        seen += (u_sky_colour * (0.05 + 0.75 * edge) + u_sun_colour * spot * (sun > 0.0 ? 1.0 : 0.0) * 1.5) * shine;
    }
    gl_FragColor = vec4(mix(seen, u_far_colour, far), v_kind.z);
}
