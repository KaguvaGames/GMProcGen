// The showcase scenes. Every corner knows where its thing stands and when it appears and goes, so a whole world can build itself
// from one vertex buffer that never changes.
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord0; // when it appears (below 0: always there), its material
attribute vec2 in_TextureCoord1; // where it stands
attribute vec2 in_TextureCoord2; // its foot, when it goes (0: never)
varying vec3 v_at;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_kind;             // material, how far it has grown, distance from the eye along the view
uniform vec4 u_clock;            // time, how long growing takes, height and speed of the wave
void main()
{
    float age = in_TextureCoord0.x < 0.0 ? 1.0 : clamp((u_clock.x - in_TextureCoord0.x) / u_clock.y, 0.0, 1.0);
    float b = age - 1.0;
    float grown = age <= 0.0 ? 0.0 : 1.0 + 2.4 * b * b * b + 1.4 * b * b;
    if (in_TextureCoord2.y > 0.0) grown *= 1.0 - smoothstep(0.0, 1.0, (u_clock.x - in_TextureCoord2.y) / 0.45);
    vec3 foot = vec3(in_TextureCoord1, in_TextureCoord2.x);
    vec3 p = foot + (in_Position - foot) * grown;
    if (in_TextureCoord0.y > 5.5 && in_TextureCoord0.y < 6.5) p.z += (in_Position.z > foot.z ? 1.0 : 0.0) * u_clock.z * grown * sin(length(foot.xy) * 0.42 - u_clock.x * u_clock.w);
    vec4 world = gm_Matrices[MATRIX_WORLD] * vec4(p, 1.0);
    v_at = world.xyz;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_colour = in_Colour;
    vec4 seen = gm_Matrices[MATRIX_VIEW] * world;
    v_kind = vec3(in_TextureCoord0.y, age, seen.z);
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * seen;
}
