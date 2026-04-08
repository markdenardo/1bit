// FractalTree3D — recursive 3D branching tree with Perlin-noise wind
// 3 branches per node × depth 8 → up to 9,841 recursive calls per frame

float windT = 0;

void setup() {
  size(900, 900, P3D);
  colorMode(HSB, 360, 100, 100, 100);
  sphereDetail(4);
}

void draw() {
  background(0, 0, 6);
  windT += 0.007;

  translate(width / 2, height * 0.88, 0);

  ambientLight(0, 0, 14);
  directionalLight(120, 30, 90,  0, -1, -0.5);
  directionalLight( 30, 70, 60,  1,  0.2, 0);

  branch(155, 8);
}

// 3 branches × depth 8 = 9,841 total recursive calls per frame
void branch(float len, int depth) {

  // Leaf: coloured sphere
  if (depth == 0) {
    noStroke();
    float lh = map(noise(windT * 0.5, len * 0.01), 0, 1, 80, 160);
    fill(lh, 85, 90);
    sphere(2.2);
    return;
  }

  // Perlin-noise sway for this node
  float swayX = noise(windT * 0.4 + depth * 7.13)          * 0.32 - 0.16;
  float swayZ = noise(windT * 0.5 + depth * 4.71 + 100)    * 0.32 - 0.16;

  // Colour trunk by depth (brown → green)
  float hue   = map(depth, 0, 8, 110, 30);
  float sat   = map(depth, 0, 8, 60,  20);
  float thick = depth * 0.55 + 0.45;
  stroke(hue, sat, 88);
  strokeWeight(thick);
  line(0, 0, 0, 0, -len, 0);

  translate(0, -len, 0);

  float spread = 0.43;
  float shrink = 0.67;

  for (int i = 0; i < 3; i++) {
    float azimuth = TWO_PI / 3 * i + swayX + windT * 0.02;
    float tilt    = noise(windT * 0.6 + depth * 2.3 + i * 13) * 0.18;
    pushMatrix();
      rotateY(azimuth);
      rotateZ(spread + tilt);
      rotateX(swayZ * 0.4);
      branch(len * shrink, depth - 1);
    popMatrix();
  }
}
