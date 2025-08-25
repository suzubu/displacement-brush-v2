import * as THREE from "three";
import fragmentShader from "./shaders/frag.glsl?raw";
import vertexShader from "./shaders/vert.glsl?raw";
import brushVertexShader from "./shaders/brushVert.glsl?raw";
import brushFragmentShader from "./shaders/brushFrag.glsl?raw";

let renderer, scene, camera;
let bufferScene, bufferCamera;
let brushMaterial, quadMaterial;
let uniforms, brushMesh;
let lastMouse = new THREE.Vector2();
const prevMouse = new THREE.Vector2();
let mouseMoved = false;
let bufferTargetA, bufferTargetB, activeTarget, inactiveTarget;

const resolution = new THREE.Vector2(window.innerWidth, window.innerHeight);
const mouse = new THREE.Vector2();

init();
animate();

function init() {
  // Renderer setup
  renderer = new THREE.WebGLRenderer();
  renderer.setSize(window.innerWidth, window.innerHeight);
  document.body.appendChild(renderer.domElement);

  // Main scene + camera
  camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  scene = new THREE.Scene();

  // Texture loading
  const loader = new THREE.TextureLoader();
  const imageTex = loader.load("/logo.jpg");
  const brushTex = loader.load("/brush2.png");

  // Ping-pong render targets
  bufferTargetA = new THREE.WebGLRenderTarget(resolution.x, resolution.y, {
    minFilter: THREE.LinearFilter,
    magFilter: THREE.LinearFilter,
    format: THREE.RGBAFormat,
  });
  bufferTargetB = bufferTargetA.clone();
  activeTarget = bufferTargetA;
  inactiveTarget = bufferTargetB;

  // Brush trail scene
  bufferScene = new THREE.Scene();
  bufferCamera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);

  // Brush material (modular shader)
  brushMaterial = new THREE.ShaderMaterial({
    vertexShader: brushVertexShader,
    fragmentShader: brushFragmentShader,
    uniforms: {
      u_mouse: { value: new THREE.Vector2() },
      u_prevMouse: { value: new THREE.Vector2() },
      u_prevTexture: { value: null },
      u_brushTexture: { value: brushTex },
      u_isDrawing: { value: false },
    },
    transparent: true,
    depthWrite: false,
  });

  // ✅ Add background image to brush shader here
  brushMaterial.uniforms.u_bgImage = { value: imageTex };

  // Brush mesh
  const brushPlane = new THREE.PlaneGeometry(2, 2);
  const brushQuad = new THREE.Mesh(brushPlane, brushMaterial);
  bufferScene.add(brushQuad);

  // Brush sprite mesh for visibility toggle
  brushMesh = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 0.3));
  brushMesh.visible = false;
  bufferScene.add(brushMesh);

  // Final render material
  const plane = new THREE.PlaneGeometry(2, 2);
  uniforms = {
    u_time: { value: 0 },
    u_resolution: { value: resolution },
    u_mouse: { value: mouse },
    u_trail: { value: activeTarget.texture },
    u_image: { value: imageTex },
  };

  quadMaterial = new THREE.ShaderMaterial({
    uniforms,
    vertexShader,
    fragmentShader,
  });

  const quad = new THREE.Mesh(plane, quadMaterial);
  scene.add(quad);

  // Events
  window.addEventListener("mousemove", (e) => {
    const x = e.clientX / window.innerWidth;
    const y = 1 - e.clientY / window.innerHeight;
    mouse.set(x, y);

    mouseMoved = mouse.distanceTo(lastMouse) > 0.001;
    lastMouse.copy(mouse);
    brushMaterial.uniforms.u_isDrawing.value = mouseMoved;
  });

  window.addEventListener("resize", () => {
    resolution.set(window.innerWidth, window.innerHeight);
    renderer.setSize(window.innerWidth, window.innerHeight);
    bufferTargetA.setSize(window.innerWidth, window.innerHeight);
    bufferTargetB.setSize(window.innerWidth, window.innerHeight);
  });
}

function animate() {
  requestAnimationFrame(animate);

  uniforms.u_time.value += 0.01;
  uniforms.u_mouse.value.copy(mouse);

  // Update brush shader
  brushMaterial.uniforms.u_mouse.value.copy(mouse);
  brushMaterial.uniforms.u_prevTexture.value = inactiveTarget.texture;

  brushMaterial.uniforms.u_prevMouse.value.copy(prevMouse); // send previous mouse position
  prevMouse.copy(mouse); // store current mouse for next frame

  // Render trail scene to active target
  renderer.setRenderTarget(activeTarget);
  renderer.render(bufferScene, bufferCamera);
  renderer.setRenderTarget(null);

  // Swap targets
  const temp = activeTarget;
  activeTarget = inactiveTarget;
  inactiveTarget = temp;

  // Update trail texture for displacement shader
  uniforms.u_trail.value = activeTarget.texture;

  renderer.render(scene, camera);
}
