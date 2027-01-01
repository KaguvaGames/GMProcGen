// What is nearer or further than the focus gets soft; bright things glow; film colours
varying vec2 v_uv;
uniform sampler2D u_soft;  // the picture, small
uniform vec2 u_dot;
uniform vec4 u_focus;      // distance, how fast it gets soft, widest (part of the height), form of the picture
uniform vec4 u_grade;      // brightness, glow, dark corners, colour strength
float blur(float d) { return clamp(abs(d - u_focus.x) / max(d, 0.5) * u_focus.y, 0.0, 1.0) * u_focus.z; }
vec3 film(vec3 x) { return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0); }
void main()
{
    vec4 here = texture2D(gm_BaseTexture, v_uv);
    // four neighbours take the grain out of the soft shadows
    vec2 s = u_dot * 0.8;
    vec3 even = (min(texture2D(gm_BaseTexture, v_uv + s).rgb, vec3(6.0)) + min(texture2D(gm_BaseTexture, v_uv - s).rgb, vec3(6.0)) + min(texture2D(gm_BaseTexture, v_uv + vec2(s.x, -s.y)).rgb, vec3(6.0)) + min(texture2D(gm_BaseTexture, v_uv + vec2(-s.x, s.y)).rgb, vec3(6.0))) * 0.25;
    float most = blur(here.a);
    float turn = 6.2831 * fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
    vec3 sum = even;
    float weight = 1.0;
    for (int i = 0; i < 36; i++)
    {
        float a = float(i) * 2.39996 + turn;
        float far = sqrt((float(i) + 0.5) / 36.0) * u_focus.z;
        vec4 other = texture2D(gm_BaseTexture, v_uv + vec2(cos(a) / u_focus.w, sin(a)) * far);
        float reach = blur(other.a);
        if (other.a > here.a) reach = min(reach, most);        // what is behind does not run over what is in front
        float w = smoothstep(far - u_dot.y * 1.5, far + u_dot.y * 1.5, reach);
        sum += min(other.rgb, vec3(6.0)) * w;
        weight += w;
    }
    vec3 colour = sum / weight;
    vec3 glow = vec3(0.0);
    for (int j = 0; j < 24; j++)
    {
        float a2 = float(j) * 2.39996 + turn;
        float far2 = (float(j) + 0.5) / 24.0;
        glow += max(texture2D(u_soft, v_uv + vec2(cos(a2) / u_focus.w, sin(a2)) * far2 * 0.11).rgb - 1.5, 0.0) * (1.0 - far2);
    }
    colour += glow / 12.0 * u_grade.y;
    vec2 c = v_uv - 0.5;
    colour *= u_grade.x * (1.0 - u_grade.z * dot(c, c) * 1.6);
    colour = film(colour);
    colour = pow(colour, vec3(1.0 / 2.2));
    float grey = dot(colour, vec3(0.3, 0.59, 0.11));
    colour = mix(vec3(grey), colour, u_grade.w);
    colour += (fract(sin(dot(gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
    gl_FragColor = vec4(colour, 1.0);
}
