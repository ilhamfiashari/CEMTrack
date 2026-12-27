/*
  Real 3D objects of the login scenery: boats, mallards and gulls.

  A small WebGL2 renderer with a depth buffer, MSAA, per-pixel physically based
  light and a sun shadow map. It draws every object with the camera of the
  photograph into its own cell of one image, plus a cell with the mirror image
  and the wake on the water. Flutter composites those cells between the lake
  and the foliage (scene_models.dart). See assets/auth_lakeside.md.
*/
(function () {
  'use strict';

  const OBJECT = 16; // floats per object in
  const PLACE = 16;  // floats per object out
  const WIDTH = 1536;
  const MODELS = ['sail', 'ferry', 'drake', 'hen', 'gull'];
  const CELL = 1400; // tallest cell
  const SHADOW = 512;

  const COMMON = `#version 300 es
    precision highp float; precision highp int; precision highp sampler2DShadow;
    uniform vec4 uCam;    // horizon y, camera height, centre x, focal (plate px)
    uniform vec4 uBox;    // plate rectangle shown by this cell
    uniform float uTime;
    vec4 project(vec3 w) {
      float d = -w.z;
      vec2 s = vec2(uCam.z * d + uCam.w * w.x, uCam.x * d - uCam.w * (w.y - uCam.y));
      vec2 n = (s - uBox.xy * d) / uBox.zw * 2.0 - d;
      return vec4(n.x, -n.y, (d - 40.0) * .55 / 40.0 * d * .1, d);
    }
    float hash(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
    float noise(vec2 p) {
      vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
      return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
    }`;

  // Skeletal motion shared by the colour and the shadow pass.
  const POSE = `
    layout(location=0) in vec4 aPos; layout(location=1) in vec3 aNormal;
    layout(location=2) in vec4 aColor; layout(location=3) in vec4 aMaterial;
    uniform mat4 uModel; uniform float uUnit; uniform vec4 uPose; uniform vec4 uPivot;
    void pose(out vec3 p, out vec3 n) {
      p = aPos.xyz * uUnit; n = aNormal;
      float w = aPos.w / 32000.0; int kind = int(aMaterial.z * 255.0 + .5);
      if (kind == 7) {
        // Two hinges per wing: the hand lags behind the arm.
        float s = sign(w), u = abs(w);
        float arm = min(u, .44) * .60, hand = max(u - .44, 0.0) * .60;
        float a = uPose.x, b = uPose.x + uPose.y * smoothstep(.36, .60, u);
        p.z = s * (.030 + arm * cos(a) + hand * cos(b));
        p.y += arm * sin(a) + hand * sin(b);
        p.x -= hand * (.18 + .30 * abs(uPose.y));
        float r = mix(a, b, smoothstep(.30, .56, u)) * s;
        n = vec3(n.x, n.y * cos(r) + n.z * sin(r), n.z * cos(r) - n.y * sin(r));
      } else if (w > 0.0 && (kind == 5 || kind == 6)) {
        vec3 q = p - uPivot.xyz; float y = uPose.x * w, c = cos(y), s = sin(y);
        q = vec3(q.x * c + q.z * s, q.y, q.z * c - q.x * s); n = vec3(n.x * c + n.z * s, n.y, n.z * c - n.x * s);
        y = uPose.y * w; c = cos(y); s = sin(y);
        q = vec3(q.x * c - q.y * s, q.x * s + q.y * c, q.z); n = vec3(n.x * c - n.y * s, n.x * s + n.y * c, n.z);
        p = q + uPivot.xyz;
      } else if (kind == 1) {
        // Wind runs through the cloth, strongest away from the mast.
        float f = smoothstep(.1, 2.6, abs(p.x - .5)) * (.6 + uPose.x);
        float k = p.y * 1.3 + p.x * 1.9 - uTime * 3.4;
        p.z += sin(k) * .030 * f; n = normalize(n + vec3(-cos(k) * .10 * f, 0.0, 0.0));
      }
    }`;

  const BODY_V = COMMON + POSE + `
    uniform mat4 uLight; uniform float uMirror;
    out vec3 vWorld, vNormal, vLocal; out vec4 vColor, vMaterial; out vec3 vShadow;
    void main() {
      vec3 p, n; pose(p, n);
      vec4 w = uModel * vec4(p, 1.0);
      vWorld = w.xyz; vNormal = mat3(uModel) * n; vLocal = p; vColor = aColor; vMaterial = aMaterial;
      vShadow = (uLight * w).xyz;
      gl_Position = project(vec3(w.x, w.y * uMirror, w.z));
    }`;

  const BODY_F = COMMON + `
    in vec3 vWorld, vNormal, vLocal; in vec4 vColor, vMaterial; in vec3 vShadow;
    uniform sampler2DShadow uShadowMap; uniform float uShadowOn, uMirror, uNight, uSize, uFog;
    uniform vec3 uSunDir, uSun, uSky, uHaze, uWater, uTint;
    out vec4 color;
    vec3 env(vec3 r, float rough) {
      // The photographed surroundings, coarse: sky, bright horizon, trees, lake.
      vec3 up = mix(uHaze, uSky, smoothstep(.02, .75, r.y));
      vec3 trees = mix(vec3(.055, .085, .035) * (uSun + .4) * .55, uHaze, .18);
      float soft = .03 + rough * .5;
      vec3 c = mix(trees, up, smoothstep(.10 - soft, .10 + soft, r.y));
      return mix(uWater, c, smoothstep(-soft, soft * .6, r.y));
    }
    float shadow() {
      if (uShadowOn < .5) return 1.0;
      float s = 0.0;
      for (int i = 0; i < 9; i++) s += texture(uShadowMap, vShadow + vec3(vec2(i % 3 - 1, i / 3 - 1) * 1.3 / ${SHADOW}.0, 0.0));
      return s / 9.0;
    }
    void main() {
      if (vWorld.y < 0.0) discard;
      int kind = int(vMaterial.z * 255.0 + .5);
      vec3 albedo = pow(vColor.rgb, vec3(2.2)); float ao = vColor.a, rough = vMaterial.x, metal = vMaterial.y;
      vec3 V = normalize(vec3(0.0, uCam.y, 0.0) - vWorld), N = normalize(vNormal), L = uSunDir;
      bool thin = kind == 1 || kind == 7;
      if (thin && dot(N, V) < 0.0) N = -N;
      vec3 glow = vec3(0.0);
      if (kind == 1) {
        // Panel seams and the weave of sailcloth.
        float seam = abs(fract(vLocal.y * .86 + vLocal.x * .10) - .5);
        albedo *= 1.0 - .16 * smoothstep(.475, .5, seam); albedo *= .97 + .06 * noise(vLocal.xy * 9.0);
      } else if (kind == 2) {
        rough = .06; glow = vec3(1.0, .60, .24) * uNight * (.75 + .25 * noise(vLocal.xx * 3.0)) * 1.5;
      } else if (kind == 3) {
        float plank = fract(vLocal.z * 9.0); albedo *= .78 + .34 * noise(vec2(vLocal.x * 1.6, floor(vLocal.z * 9.0) * 7.0));
        albedo *= 1.0 - .5 * smoothstep(.42, .5, abs(plank - .5));
      } else if (kind == 4) {
        vec2 g = abs(fract(vLocal.xz * vec2(6.4, 6.6)) - .5); albedo += .10 * smoothstep(.46, .5, max(g.x, g.y)) * vec3(.7, .8, 1.0);
      } else if (kind == 5 || kind == 6) {
        // Overlapping feathers: scalloped edges, fine barring, broken light.
        vec2 q = vec2(vLocal.x * 34.0, (vLocal.y - abs(vLocal.z) * .7) * 46.0); q.x += .5 * mod(floor(q.y), 2.0);
        vec2 c = fract(q) - vec2(.62, .5); float edge = smoothstep(.36, .60, length(c * vec2(.8, 1.0)));
        float body = smoothstep(.20, .10, vLocal.y) * smoothstep(.17, .10, vLocal.x);
        float k = kind == 6 ? .85 : .30;
        albedo *= 1.0 + body * k * .55 * (edge - .38); albedo *= .86 + .28 * noise(vLocal.xz * 90.0 + vLocal.y * 60.0);
        N = normalize(N + body * .13 * vec3(c.x, 0.0, c.y) * edge);
        if (kind == 5 && vLocal.y > .165) albedo = mix(albedo, vec3(.05, .04, .20), pow(1.0 - max(dot(N, V), 0.0), 2.0) * .6);
        albedo *= mix(.62, 1.0, smoothstep(.0, .030, vLocal.y)); // wet at the waterline
      } else if (kind == 7) {
        float quill = abs(fract(abs(vLocal.z) * 22.0) - .5); albedo *= 1.0 - .22 * smoothstep(.38, .5, quill);
      }
      if (kind < 5) albedo *= mix(.66, 1.0, smoothstep(.03, .16, vWorld.y + .03 * noise(vec2(vWorld.x * 3.0, uTime))));

      float nl = dot(N, L), nv = max(dot(N, V), .02), lit = max(nl, 0.0) * shadow();
      vec3 H = normalize(L + V); float nh = max(dot(N, H), 0.0), vh = max(dot(V, H), 0.0);
      vec3 f0 = mix(vec3(kind == 2 ? .06 : .04), albedo, metal); float a = max(rough * rough, .02);
      float d = nh * nh * (a * a - 1.0) + 1.0; float D = a * a / (3.1416 * d * d);
      float k2 = a * .5; float G = 1.0 / ((nv * (1.0 - k2) + k2) * (max(nl, .0) * (1.0 - k2) + k2) * 4.0);
      vec3 F = f0 + (1.0 - f0) * pow(1.0 - vh, 5.0);
      vec3 spec = min(vec3(6.0), D * G * F) * lit;
      vec3 diffuse = albedo * (1.0 - metal);

      // Sky from above, haze from the sides, light thrown up by the lake.
      vec3 ambient = mix(mix(uWater * 1.15, uHaze * .62, smoothstep(-.9, .05, N.y)), uSky * .55 + uHaze * .45, smoothstep(-.05, .95, N.y));
      vec3 c = diffuse * (uSun * lit * (kind == 1 ? .58 : .80) + ambient * ao);
      if (thin) c += diffuse * uSun * max(-nl, 0.0) * (kind == 1 ? .34 : .34) * vec3(1.0, .95, .84);
      // Sun caustics dancing on the hull just above the water.
      if (kind == 0 && N.y < .35) {
        vec2 p = vec2(vWorld.x * .8 + vWorld.z * .6, vWorld.y * 1.5);
        float web = 1.0 - abs(noise(p * 1.7 + vec2(uTime * .55, -uTime * .8)) + noise(p * 2.6 - vec2(uTime * .45, uTime * .6)) - 1.0);
        c += albedo * uSun * pow(web, 2.6) * .07 * smoothstep(1.3, .1, vWorld.y);
      }
      vec3 fr = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
      c += env(reflect(-V, N), rough) * fr * ao * (kind >= 5 ? .5 : 1.0) + uSun * spec + glow;
      c = mix(c, uHaze, (1.0 - exp(vWorld.z * (1.0 / 1300.0 + uFog / 210.0))) * .86);
      c = c * (1.0 + c / 5.5) / (1.0 + c * .55);
      color = vec4(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2)) * uTint, 1.0);
    }`;

  const DEPTH_V = COMMON + POSE + `
    uniform mat4 uLight;
    void main() { vec3 p, n; pose(p, n); vec3 s = (uLight * uModel * vec4(p, 1.0)).xyz; gl_Position = vec4(s * 2.0 - 1.0, 1.0); }`;
  const DEPTH_F = `#version 300 es
    precision highp float; void main() {}`;

  // The mirror image, bent and broken by the ripples.
  const MIRROR_V = `#version 300 es
    precision highp float; const vec2 q[4] = vec2[4](vec2(0, 0), vec2(1, 0), vec2(0, 1), vec2(1, 1)); out vec2 uv;
    void main() { uv = q[gl_VertexID]; gl_Position = vec4(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0, 0.0, 1.0); }`;
  const MIRROR_F = COMMON + `
    in vec2 uv; uniform sampler2D uImage; uniform vec4 uCell; // cell in image: x, y, w, h (0..1, top down)
    uniform float uLine, uScale; uniform vec3 uWater, uTint; uniform float uStrength; out vec4 color;
    void main() {
      vec2 p = uBox.xy + uv * uBox.zw; float down = p.y - uLine;           // plate px under the waterline
      float metres = max(down, 0.0) / uScale, row = p.y / uScale;
      float swell = sin(row * 3.1 - uTime * 1.35 + p.x / uScale * .35) + .6 * sin(row * 6.7 + uTime * 2.1 - p.x / uScale * .6);
      float fine = noise(vec2(p.x / uScale * .8, row * 7.0 - uTime * 1.2)) - .5;
      vec2 bend = vec2(swell * .055 + fine * .34, fine * .22) * (.16 + min(metres, 7.0) * .30) * uScale / uBox.zw;
      vec2 at = clamp(uv + bend, vec2(.004), vec2(.996));
      vec4 c = texture(uImage, vec2(uCell.x + at.x * uCell.z, 1.0 - uCell.y - at.y * uCell.w));
      float gaps = mix(1.0, smoothstep(.20, .62, noise(vec2(p.x / uScale * .55, row * 4.6 - uTime * .9))), min(metres * .22, .72));
      float alpha = c.a * uStrength * gaps * exp(-metres * .085);
      vec3 rgb = c.a > .001 ? c.rgb / c.a : vec3(0.0);
      rgb = mix(rgb, pow(uWater, vec3(1.0 / 2.2)) * uTint, .24);
      color = vec4(rgb * alpha, alpha);
    }`;

  // Ripples and foam on the water plane around a moving hull.
  const WAKE_V = COMMON + `
    uniform mat4 uModel; uniform vec4 uHull; out vec2 vAt; // length, beam, reach, spread (lengths)
    const vec2 q[4] = vec2[4](vec2(0, 0), vec2(1, 0), vec2(0, 1), vec2(1, 1));
    void main() {
      vec2 s = q[gl_VertexID]; vAt = vec2(mix(-uHull.z, .85, s.x), mix(-uHull.w, uHull.w, s.y));
      vec4 w = uModel * vec4(vAt.x * uHull.x, 0.0, vAt.y * uHull.x, 1.0); gl_Position = project(vec3(w.x, 0.0, w.z));
    }`;
  const WAKE_F = COMMON + `
    in vec2 vAt; uniform vec4 uHull; uniform vec4 uWake; // speed, foam, ripple, seed
    uniform vec3 uHaze, uWater, uTint; out vec4 color;
    void main() {
      float side = abs(vAt.y), back = .5 - vAt.x, half_ = uHull.y / uHull.x * .5;
      float hull = length(vec2(vAt.x / .52, vAt.y / (half_ * 1.06)));
      float age = clamp(back / (uHull.z + .5), 0.0, 1.0), fade = (1.0 - age) * (1.0 - age) * smoothstep(-.12, .12, back);
      // Diverging and transverse waves inside the Kelvin wedge.
      float arm = side - half_ * .8 - max(back, 0.0) * .34;
      float wedge = exp(-arm * arm / (.0035 + .020 * age));
      float t = uTime * 2.2 * uWake.x + uWake.w;
      float crest = sin(back * 17.0 - side * 15.0 + t) * wedge;
      float cross_ = sin(back * 13.0 - side * side * 9.0 + t) * smoothstep(.02, -.10, arm) * .45;
      float wave = (crest + cross_) * fade * uWake.z * uWake.x;
      // Rings pushed out by the bobbing hull.
      wave += sin((hull - 1.0) * 9.0 - uTime * 2.6) * exp(-max(hull - 1.0, 0.0) * 2.4) * step(1.0, hull) * uWake.z * .40;
      vec2 f = vec2(vAt.x * 26.0 + uTime * uWake.x * 1.6, vAt.y * 34.0);
      float froth = noise(f + uWake.w) * .6 + noise(f * 2.3) * .4;
      float track = smoothstep(half_ * (.75 + age), 0.0, side) * step(.45, back) * smoothstep(1.0, .1, age);
      float lip = smoothstep(1.22, 1.02, hull) * (.35 + .65 * smoothstep(-.1, .5, vAt.x));
      float foam = clamp((track * .75 + lip + max(crest, 0.0) * fade * .55) * smoothstep(.42, .74, froth), 0.0, 1.0) * uWake.y * uWake.x;
      float edge = smoothstep(uHull.w, uHull.w * .7, side) * smoothstep(-uHull.z, -uHull.z * .7, vAt.x) * smoothstep(.85, .6, vAt.x);
      float dark = smoothstep(1.45, .85, hull) * .36 + max(-wave, 0.0) * .34; float light = max(wave, 0.0) * .46;
      vec3 sky = pow(uHaze, vec3(1.0 / 2.2)) * uTint;
      vec3 deep = pow(uWater, vec3(1.0 / 2.2)) * uTint * .32;
      float a = clamp(foam + light, 0.0, 1.0); vec4 c = vec4(sky * a, a); c += vec4(deep, 1.0) * clamp(dark, 0.0, 1.0) * (1.0 - a);
      color = c * edge;
    }`;

  function multiply(a, b) {
    const o = new Float32Array(16);
    for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) o[c * 4 + r] = a[r] * b[c * 4] + a[4 + r] * b[c * 4 + 1] + a[8 + r] * b[c * 4 + 2] + a[12 + r] * b[c * 4 + 3];
    return o;
  }
  /* Bow along +x, y up: roll, then pitch (bow up), then heading, then place. */
  function modelMatrix(x, y, z, yaw, pitch, roll, size) {
    const cy = Math.cos(yaw), sy = Math.sin(yaw), cp = Math.cos(pitch), sp = Math.sin(pitch), cr = Math.cos(roll), sr = Math.sin(roll);
    const X = [cy * cp, sp, -sy * cp];
    const Y = [-cy * sp * cr + sy * sr, cp * cr, sy * sp * cr + cy * sr];
    const Z = [cy * sp * sr + sy * cr, -cp * sr, -sy * sp * sr + cy * cr];
    return new Float32Array([X[0] * size, X[1] * size, X[2] * size, 0, Y[0] * size, Y[1] * size, Y[2] * size, 0, Z[0] * size, Z[1] * size, Z[2] * size, 0, x, y, z, 1]);
  }

  /*
    Safari divides the colours of a premultiplied bitmap by their alpha when it
    becomes a texture, which turns thin foam into solid white. Send a quarter
    grey through the same door Flutter uses and see how it comes out.
  */
  function premultipliedArrives(premultipliedAlpha) {
    const from = new OffscreenCanvas(4, 4), source = from.getContext('webgl2', { alpha: true, premultipliedAlpha });
    source.clearColor(.25, .25, .25, .25); source.clear(source.COLOR_BUFFER_BIT);
    const bitmap = from.transferToImageBitmap();
    const gl = new OffscreenCanvas(4, 4).getContext('webgl2'), pixel = new Uint8Array(4);
    gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 4, 4, 0, gl.RGBA, gl.UNSIGNED_BYTE, bitmap);
    gl.bindFramebuffer(gl.FRAMEBUFFER, gl.createFramebuffer());
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, gl.getParameter(gl.TEXTURE_BINDING_2D), 0);
    gl.readPixels(1, 1, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, pixel);
    bitmap.close();
    for (const c of [source, gl]) c.getExtension('WEBGL_lose_context')?.loseContext();
    return Math.abs(pixel[0] - 64) < 6 && Math.abs(pixel[3] - 64) < 6;
  }

  class Renderer {
    constructor(data) {
      const premultipliedAlpha = premultipliedArrives(true) || !premultipliedArrives(false);
      this.canvas = new OffscreenCanvas(WIDTH, 512);
      const gl = this.gl = this.canvas.getContext('webgl2', { alpha: true, antialias: true, depth: true, premultipliedAlpha, powerPreference: 'high-performance' });
      if (!gl) throw new Error('no webgl2');
      this.canvas.addEventListener('webglcontextlost', () => { this.lost = true; });
      this.body = this.program(BODY_V, BODY_F);
      this.depth = this.program(DEPTH_V, DEPTH_F);
      this.mirror = this.program(MIRROR_V, MIRROR_F);
      this.wake = this.program(WAKE_V, WAKE_F);
      this.meshes = this.upload(data);
      this.empty = gl.createVertexArray();
      this.shadowMap = gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D, this.shadowMap);
      gl.texStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT24, SHADOW, SHADOW);
      for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE], [gl.TEXTURE_COMPARE_MODE, gl.COMPARE_REF_TO_TEXTURE], [gl.TEXTURE_COMPARE_FUNC, gl.LEQUAL]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
      this.shadowTarget = gl.createFramebuffer();
      gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadowTarget);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, this.shadowMap, 0);
      gl.drawBuffers([gl.NONE]);
      this.reflected = gl.createFramebuffer();
      this.reflection = gl.createTexture();
      this.reflectionDepth = gl.createRenderbuffer();
      this.places = new Float32Array(PLACE * 32);
      this.old = [];
      this.resize(512);
    }

    program(vertex, fragment) {
      const gl = this.gl, id = gl.createProgram();
      for (const [type, source] of [[gl.VERTEX_SHADER, vertex], [gl.FRAGMENT_SHADER, fragment]]) {
        const shader = gl.createShader(type);
        gl.shaderSource(shader, source); gl.compileShader(shader);
        if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(shader));
        gl.attachShader(id, shader);
      }
      gl.linkProgram(id);
      if (!gl.getProgramParameter(id, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(id));
      const at = {};
      for (let i = 0; i < gl.getProgramParameter(id, gl.ACTIVE_UNIFORMS); i++) { const n = gl.getActiveUniform(id, i).name; at[n] = gl.getUniformLocation(id, n); }
      return { id, at };
    }

    upload(data) {
      const gl = this.gl, size = new DataView(data).getUint32(0, true);
      const head = JSON.parse(new TextDecoder().decode(new Uint8Array(data, 4, size))), base = 4 + size;
      return MODELS.map((name) => {
        const m = head[name], vao = gl.createVertexArray();
        gl.bindVertexArray(vao);
        gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
        gl.bufferData(gl.ARRAY_BUFFER, new Uint8Array(data, base + m.v, m.vn * 20), gl.STATIC_DRAW);
        [[4, gl.SHORT, false, 0], [3, gl.BYTE, true, 8], [4, gl.UNSIGNED_BYTE, true, 12], [4, gl.UNSIGNED_BYTE, true, 16]]
          .forEach(([n, type, norm, at], i) => { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, type, norm, 20, at); });
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, gl.createBuffer());
        gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, new Uint16Array(data, base + m.i, m.n), gl.STATIC_DRAW);
        gl.bindVertexArray(null);
        const lo = m.lo.slice(), hi = m.hi.slice();
        if (name === 'gull') { lo[1] = -.5; hi[1] = .55; lo[0] -= .12; }
        if (name === 'drake' || name === 'hen') { lo[2] -= .10; hi[2] += .10; hi[1] += .05; lo[1] -= .1; }
        return { vao, count: m.n, unit: m.s, lo, hi, length: m.hi[0] - m.lo[0], beam: name === 'sail' ? 2.35 : name === 'ferry' ? 3.3 : .21 };
      });
    }

    resize(height) {
      const gl = this.gl; this.canvas.height = this.height = height;
      gl.bindTexture(gl.TEXTURE_2D, this.reflection);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, WIDTH, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      gl.bindRenderbuffer(gl.RENDERBUFFER, this.reflectionDepth);
      gl.renderbufferStorage(gl.RENDERBUFFER, gl.DEPTH_COMPONENT24, WIDTH, height);
      gl.bindFramebuffer(gl.FRAMEBUFFER, this.reflected);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, this.reflection, 0);
      gl.framebufferRenderbuffer(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.RENDERBUFFER, this.reflectionDepth);
    }

    /* Plate rectangle of points, snapped to whole device pixels. */
    bounds(points, view) {
      const [horizon, eye, centre, focal, scale, dx, dy] = view;
      let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
      for (const [x, y, z] of points) {
        const d = Math.max(-z, 1), px = centre + focal * x / d, py = horizon - focal * (y - eye) / d;
        x0 = Math.min(x0, px); x1 = Math.max(x1, px); y0 = Math.min(y0, py); y1 = Math.max(y1, py);
      }
      x0 = Math.max(x0, view[7] - 8); y0 = Math.max(y0, view[8] - 8); x1 = Math.min(x1, view[9] + 8); y1 = Math.min(y1, view[10] + 8);
      if (x1 <= x0 || y1 <= y0) return null;
      const left = Math.floor(x0 * scale + dx) - 2, top = Math.floor(y0 * scale + dy) - 2;
      const w = Math.ceil(x1 * scale + dx) + 2 - left, h = Math.ceil(y1 * scale + dy) + 2 - top;
      // A cell larger than the atlas is drawn whole at a lower density, never cut.
      const fit = Math.min(1, (WIDTH - 2) / w, CELL / h);
      return { x: (left - dx) / scale, y: (top - dy) / scale, w: w / scale, h: h / scale, pw: Math.max(1, Math.floor(w * fit)), ph: Math.max(1, Math.floor(h * fit)) };
    }

    render(count, objects, view) {
      if (this.lost) return null;
      const gl = this.gl, time = view[29], items = [];
      const sun = view.subarray(11, 14);
      for (let i = 0; i < count; i++) {
        const o = objects.subarray(i * OBJECT, i * OBJECT + OBJECT), mesh = this.meshes[o[0]], bird = o[0] === 4;
        const matrix = modelMatrix(o[1], o[2], -o[3], o[4], o[5], o[6], o[7]), corners = [], mirrored = [];
        const at = (x, y, z) => [0, 1, 2].map((r) => matrix[r] * x + matrix[4 + r] * y + matrix[8 + r] * z + matrix[12 + r]);
        for (const x of [mesh.lo[0], mesh.hi[0]]) for (const y of [mesh.lo[1], mesh.hi[1]]) for (const z of [mesh.lo[2], mesh.hi[2]]) {
          const p = at(x, y, z); if (!bird) p[1] = Math.max(p[1], 0); corners.push(p); mirrored.push([p[0], -p[1], p[2]]);
        }
        const item = { o, mesh, matrix, index: i, body: this.bounds(corners, view) };
        if (!bird) {
          // An upended duck touches the water with its breast only.
          const boat = o[0] < 2, flat = modelMatrix(o[1], 0, -o[3], o[4], 0, 0, o[7] * Math.max(.45, Math.cos(o[5])));
          item.flat = flat; item.hull = [mesh.length, mesh.beam, boat ? 3.0 : 3.4, boat ? 1.05 : 1.35];
          for (const x of [-item.hull[2], .85]) for (const z of [-item.hull[3], item.hull[3]]) {
            const a = x * mesh.length, b = z * mesh.length; mirrored.push([flat[0] * a + flat[8] * b + flat[12], 0, flat[2] * a + flat[10] * b + flat[14]]);
          }
          item.water = this.bounds(mirrored, view);
        }
        items.push(item);
      }
      // Shelf packing, tall cells first.
      const cells = items.flatMap((i) => [i.body, i.water]).filter(Boolean).sort((a, b) => b.ph - a.ph);
      let x = 1, y = 1, row = 0;
      for (const c of cells) {
        if (x + c.pw + 1 > WIDTH) { x = 1; y += row + 1; row = 0; }
        c.px = x; c.py = y; x += c.pw + 1; row = Math.max(row, c.ph);
      }
      const need = Math.ceil((y + row + 1) / 128) * 128;
      if (need > 4096) return null;
      if (need > this.height || need < this.height * .5) this.resize(Math.max(256, need));
      const height = this.height;
      const show = (program, cell) => {
        gl.viewport(cell.px, height - cell.py - cell.ph, cell.pw, cell.ph);
        gl.scissor(cell.px, height - cell.py - cell.ph, cell.pw, cell.ph);
        gl.uniform4f(program.at.uBox, cell.x, cell.y, cell.w, cell.h);
      };
      const common = (program) => {
        const at = program.at; gl.useProgram(program.id);
        if (at.uCam) gl.uniform4f(at.uCam, view[0], view[1], view[2], view[3]);
        if (at.uTime) gl.uniform1f(at.uTime, time % 3600);
        if (at.uSunDir) gl.uniform3fv(at.uSunDir, sun);
        [['uSun', 14], ['uSky', 17], ['uHaze', 20], ['uWater', 23], ['uTint', 26]].forEach(([n, i]) => { if (at[n]) gl.uniform3fv(at[n], view.subarray(i, i + 3)); });
        if (at.uNight) gl.uniform1f(at.uNight, view[30]);
        if (at.uFog) gl.uniform1f(at.uFog, view[31]);
      };
      const draw = (program, item) => {
        const at = program.at, o = item.o;
        gl.uniformMatrix4fv(at.uModel, false, item.matrix); gl.uniform1f(at.uUnit, item.mesh.unit);
        gl.uniform4f(at.uPose, o[8], o[9], o[10], o[11]); gl.uniform4f(at.uPivot, .150, .090, 0, 0);
        gl.bindVertexArray(item.mesh.vao); gl.drawElements(gl.TRIANGLES, item.mesh.count, gl.UNSIGNED_SHORT, 0);
      };
      gl.disable(gl.CULL_FACE); gl.enable(gl.SCISSOR_TEST); gl.depthMask(true); gl.clearColor(0, 0, 0, 0);
      gl.scissor(0, 0, WIDTH, height);
      gl.bindFramebuffer(gl.FRAMEBUFFER, this.reflected); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);

      for (const item of items) {
        const boat = item.o[0] < 2;
        gl.disable(gl.BLEND); gl.enable(gl.DEPTH_TEST);
        let light = item.matrix;
        if (boat) {
          light = this.lightMatrix(item, sun);
          gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadowTarget); common(this.depth);
          gl.viewport(0, 0, SHADOW, SHADOW); gl.scissor(0, 0, SHADOW, SHADOW); gl.clear(gl.DEPTH_BUFFER_BIT);
          gl.uniformMatrix4fv(this.depth.at.uLight, false, light);
          gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(2.5, 6); draw(this.depth, item); gl.disable(gl.POLYGON_OFFSET_FILL);
        }
        common(this.body);
        gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, this.shadowMap); gl.uniform1i(this.body.at.uShadowMap, 0);
        gl.uniform1f(this.body.at.uShadowOn, boat ? 1 : 0); gl.uniformMatrix4fv(this.body.at.uLight, false, light);
        for (const [cell, target, side] of [[item.water, this.reflected, -1], [item.body, null, 1]]) {
          if (!cell) continue;
          gl.bindFramebuffer(gl.FRAMEBUFFER, target); show(this.body, cell);
          gl.uniform1f(this.body.at.uMirror, side); draw(this.body, item);
        }
      }
      // Mirror images and wakes, straight onto the visible image.
      gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.disable(gl.DEPTH_TEST); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      gl.bindVertexArray(this.empty); gl.bindTexture(gl.TEXTURE_2D, this.reflection);
      for (const item of items) {
        const cell = item.water, o = item.o; if (!cell) continue;
        const scale = view[3] / o[3], line = view[0] + view[3] * view[1] / o[3];
        common(this.mirror); show(this.mirror, cell); gl.uniform1i(this.mirror.at.uImage, 0);
        gl.uniform4f(this.mirror.at.uCell, cell.px / WIDTH, cell.py / height, cell.pw / WIDTH, cell.ph / height);
        gl.uniform1f(this.mirror.at.uLine, line); gl.uniform1f(this.mirror.at.uScale, scale); gl.uniform1f(this.mirror.at.uStrength, .74);
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
        common(this.wake); show(this.wake, cell); gl.uniformMatrix4fv(this.wake.at.uModel, false, item.flat);
        gl.uniform4f(this.wake.at.uHull, ...item.hull); gl.uniform4f(this.wake.at.uWake, o[12], o[0] < 2 ? .85 : .10, o[0] < 2 ? .75 : 1, o[13]);
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      }
      const bitmap = this.canvas.transferToImageBitmap();
      this.places.fill(0);
      for (const item of items) [item.body, item.water].forEach((c, k) => {
        if (c) this.places.set([c.px, c.py, c.pw, c.ph, c.x, c.y, c.w, c.h], item.index * PLACE + k * 8);
      });
      // Flutter has uploaded an image long before it is four frames old.
      this.old.push(bitmap); if (this.old.length > 4) this.old.shift().close();
      return { bitmap, places: this.places };
    }

    /* World to shadow-map texture space, fitted around one boat. */
    lightMatrix(item, l) {
      const m = item.matrix, mesh = item.mesh, mid = [0, 1, 2].map((i) => (mesh.lo[i] + mesh.hi[i]) / 2);
      const r = Math.hypot(...[0, 1, 2].map((i) => mesh.hi[i] - mesh.lo[i])) / 2 * item.o[7];
      const c = [0, 1, 2].map((i) => m[i] * mid[0] + m[4 + i] * mid[1] + m[8 + i] * mid[2] + m[12 + i]);
      const n = Math.hypot(l[0], l[2]), u = [l[2] / n, 0, -l[0] / n], v = [l[1] * u[2], l[2] * u[0] - l[0] * u[2], -l[1] * u[0]];
      const s = .5 / r, dot = (a) => a[0] * c[0] + a[1] * c[1] + a[2] * c[2];
      return new Float32Array([u[0] * s, v[0] * s, -l[0] * s, 0, u[1] * s, v[1] * s, -l[1] * s, 0, u[2] * s, v[2] * s, -l[2] * s, 0, .5 - dot(u) * s, .5 - dot(v) * s, .5 + dot(l) * s, 1]);
    }
  }

  window.cemtrackScene3d = {
    supported: 'OffscreenCanvas' in window && 'DecompressionStream' in window && 'WebGL2RenderingContext' in window,
    async create(url) {
      const response = await fetch(url);
      if (!response.ok) throw new Error('models unavailable');
      let data = await response.arrayBuffer();
      const magic = new Uint8Array(data, 0, 2);
      // Some servers unpack gzip on the way; then the bytes are ready to use.
      if (magic[0] === 0x1f && magic[1] === 0x8b) data = await new Response(new Blob([data]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();
      return new Renderer(data);
    },
  };
})();
