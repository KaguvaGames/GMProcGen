// Two worlds in one mesh: the first set of numbers is the old one, the second the new one
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord0;
attribute vec2 in_TextureCoord1;
attribute vec2 in_TextureCoord2;
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_colour;
uniform vec3 u_now; // how far the new world has grown; 0 land, 1 what stands on the old world, 2 on the new one, 3 water; time
float grown(vec2 p) { float t = clamp(u_now.x * 1.7 - length(p) / 141.0 * 0.7, 0.0, 1.0); return t * t * (3.0 - 2.0 * t); }
void main()
{
    vec3 p = in_Position;
    v_normal = in_Normal;
    v_colour = in_Colour.rgb;
    if (u_now.y < 0.5)
    {
        float t = grown(p.xy);
        p.z = mix(p.z, in_TextureCoord0.x, t) + sin(t * 3.14159) * 1.5;
        v_normal = normalize(mix(in_Normal, vec3(in_TextureCoord2, sqrt(max(0.0, 1.0 - dot(in_TextureCoord2, in_TextureCoord2)))), t));
        v_colour = mix(in_Colour.rgb, vec3(in_TextureCoord0.y, in_TextureCoord1), t);
    }
    else if (u_now.y < 2.5)
    {
        vec3 root = vec3(in_TextureCoord0, in_TextureCoord1.x);
        float t = grown(root.xy); // on its own: with s in one line, the HLSL that GameMaker writes loses t
        float s = u_now.y < 1.5 ? 1.0 - smoothstep(0.0, 0.3, t) : smoothstep(0.65, 1.0, t);
        if (u_now.y > 1.5) s += sin(s * 3.14159) * 0.25;
        p = root + (p - root) * s;
        if (s < 0.01) p.z = -30.0;
    }
    v_world = p;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(p, 1.0);
}
