varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_hue;   // radians

void main()
{
    vec4 base = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);

    // Turn the colors around the gray axis, which changes hue and keeps brightness
    vec3 k = vec3(0.57735026);
    float c = cos(u_hue);
    float s = sin(u_hue);
    vec3 rgb = base.rgb * c + cross(k, base.rgb) * s + k * dot(k, base.rgb) * (1.0 - c);

    gl_FragColor = vec4(clamp(rgb, 0.0, 1.0), base.a);
}