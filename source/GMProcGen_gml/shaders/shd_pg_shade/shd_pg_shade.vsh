// The scene as the sun sees it. The movement is the one of shd_pg_stage
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord0;
attribute vec2 in_TextureCoord1;
attribute vec2 in_TextureCoord2;
varying vec2 v_deep;
uniform vec4 u_clock;
uniform vec3 u_sun_v;
uniform vec3 u_side_v;
uniform vec3 u_top_v;
uniform vec4 u_middle_v; // the middle of the lit square and half its size
uniform float u_flip;
void main()
{
    float age = in_TextureCoord0.x < 0.0 ? 1.0 : clamp((u_clock.x - in_TextureCoord0.x) / u_clock.y, 0.0, 1.0);
    float b = age - 1.0;
    float grown = age <= 0.0 ? 0.0 : 1.0 + 2.4 * b * b * b + 1.4 * b * b;
    if (in_TextureCoord2.y > 0.0) grown *= 1.0 - smoothstep(0.0, 1.0, (u_clock.x - in_TextureCoord2.y) / 0.45);
    vec3 foot = vec3(in_TextureCoord1, in_TextureCoord2.x);
    vec3 p = foot + (in_Position - foot) * grown;
    if (in_TextureCoord0.y > 5.5 && in_TextureCoord0.y < 6.5) p.z += (in_Position.z > foot.z ? 1.0 : 0.0) * u_clock.z * grown * sin(length(foot.xy) * 0.42 - u_clock.x * u_clock.w);
    vec3 q = (gm_Matrices[MATRIX_WORLD] * vec4(p, 1.0)).xyz - u_middle_v.xyz;
    float deep = 0.5 - dot(q, u_sun_v) / (4.0 * u_middle_v.w);
    v_deep = vec2(deep, in_TextureCoord0.y);
    gl_Position = vec4(dot(q, u_side_v) / u_middle_v.w, u_flip * dot(q, u_top_v) / u_middle_v.w, deep, 1.0);
}
