precision mediump float;

uniform vec2 u_mouse;
uniform vec2 u_prevMouse;
uniform sampler2D u_prevTexture;
uniform sampler2D u_brushTexture;
uniform bool u_isDrawing;
uniform float u_time;
varying vec2 v_uv;
uniform sampler2D u_fgImage;
uniform sampler2D u_bgImage;
void main() {
  // Retrieve previous frame with decay
  vec4 prev = texture2D(u_prevTexture, v_uv) * 0.96;

  // Interpolate brush along mouse trail for smooth, continuous stroke
  float totalBrush = 0.0;
  float steps = 20.0;
  // Directional vector for glow offset
  vec2 direction = normalize(u_mouse - u_prevMouse);
  float speed = length(u_mouse - u_prevMouse); // mouse movement speed
  float speedFactor = clamp(speed * 20.0, 0.0, 1.5); // tune multiplier to taste
  vec2 normal = vec2(-direction.y, direction.x); // perpendicular to stroke direction
  // Side glow accumulators
  float sideGlowLeft = 0.0;
  float sideGlowRight = 0.0;

  for (float i = 0.0; i < steps; i++) {
    float t = i / (steps - 1.0);
    vec2 interpMouse = mix(u_prevMouse, u_mouse, t);
    vec2 brushUV = (v_uv - interpMouse) * 3.5 + 0.5;
    float radius = length(brushUV - vec2(0.5));
    float fade = 1.0 - smoothstep(0.2, 0.5, radius);
    float brushSample = texture2D(u_brushTexture, brushUV).a * fade;
    totalBrush += brushSample;

    vec2 leftUV = (v_uv - (interpMouse + normal * 0.01)) * 3.5 + 0.5;
    vec2 rightUV = (v_uv - (interpMouse - normal * 0.01)) * 3.5 + 0.5;
    sideGlowLeft += texture2D(u_brushTexture, leftUV).a * fade;
    sideGlowRight += texture2D(u_brushTexture, rightUV).a * fade;
  }

  totalBrush /= steps;
  sideGlowLeft /= steps;
  sideGlowRight /= steps;

  // Multi-band edge glow using radial falloff layers (based on last interpMouse)
  vec2 lastBrushUV = (v_uv - u_mouse) * 5.5 + 0.5;
  vec2 glowDir = normalize(lastBrushUV - vec2(0.5));
  float dist = length(lastBrushUV - vec2(0.5));

  float glowEdge = 1.0 - smoothstep(0.02, 0.12, dist); // inner core
  float glowMid = 1.0 - smoothstep(0.05, 0.2, dist);   // middle soft band
  float glowOuter = 1.0 - smoothstep(0.15, 0.4, dist); // wide outer haze

  // Combined glow weighted for softness
  float glowIntensity = glowEdge * 1.5 + glowMid * 0.6 + glowOuter * 0.2;

  // Ripple modulation for subtle animated flow
  float ripple = sin(dist * 20.0 - u_time * 3.0) * 0.05 * (0.5 + speedFactor);

  // Base softness using interpolated brush
  float softness = pow(sin(totalBrush * 3.1415), 1.5); // rounded peak for glassy feel
  float directionalGlow = (sideGlowLeft + sideGlowRight) * (0.6 + speedFactor * 0.4);
  float intensity = (softness + ripple) * 1.8 + glowIntensity + directionalGlow * 1.2;

  vec2 distortion = glowDir * totalBrush * 0.2;
  // Foreground: main image, Background: revealed image via displacement
  vec4 base = texture2D(u_fgImage, v_uv);
  // Distort the sampling position of the background using brush shape
  vec2 distortedUV = v_uv + distortion;
  vec4 reveal = texture2D(u_bgImage, distortedUV);

  // Blend between foreground and revealed background based on brush intensity
  float blendFactor = clamp(softness * 2.8 + glowEdge * 2.5, 0.0, 1.0);
  vec3 finalColor = mix(base.rgb, reveal.rgb, blendFactor);

  // Blend based on softness + edge presence
  vec4 blended = mix(prev, vec4(finalColor * intensity, 1.0), clamp(softness + glowEdge, 0.0, 1.0));

  // Final output
  float motionFade = smoothstep(0.001, 0.015, length(u_mouse - u_prevMouse));
  gl_FragColor = mix(prev, blended, motionFade);
}