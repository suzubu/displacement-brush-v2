precision mediump float;
uniform float u_time;
uniform vec2 u_mouse;
uniform vec2 u_resolution;
uniform sampler2D u_image;
uniform sampler2D u_brush;
uniform sampler2D u_trail;

void main() {
  vec2 uv = gl_FragCoord.xy / u_resolution.xy;
  vec2 diff = uv - u_mouse;
  float dist = length(diff);
  float ripple = sin(10.0 * dist - u_time * 3.0);
  float effect = 0.004 * ripple;
  vec2 displacedUv = uv + normalize(diff) * effect;

  // Sample distortion trail
  vec4 trail = texture2D(u_trail, uv);
  vec2 trailOffset = (trail.rg - 0.5) * 0.05;
  displacedUv += trailOffset;

  vec4 image = texture2D(u_image, displacedUv);
  gl_FragColor = image;
}
