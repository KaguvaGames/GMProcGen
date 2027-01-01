varying vec2 v_deep;
void main()
{
    if (v_deep.y > 0.5 && v_deep.y < 2.5) discard; // lamps and water throw no shadow
    gl_FragColor = vec4(v_deep.x, 0.0, 0.0, 1.0);
}
