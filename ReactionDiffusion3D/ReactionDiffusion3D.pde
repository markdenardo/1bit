// ReactionDiffusion3D — Gray-Scott model on a 100×100 grid, rendered as a 3D mesh
// 8 simulation steps per frame → 80,000 reaction-diffusion ops/frame
// Mesh render: 19,800 triangle-strip vertices/frame

int   W = 100, H = 100;
float[][] A, B, nA, nB;
float dA = 1.0, dB = 0.5;
float f  = 0.055, k = 0.062;  // coral / fingerprints pattern
int   STEPS = 8;

float camX = 0.72, camY = 0;

void setup() {
  size(900, 900, P3D);
  colorMode(HSB, 360, 100, 100, 100);
  A  = new float[W][H]; B  = new float[W][H];
  nA = new float[W][H]; nB = new float[W][H];

  // A=1 everywhere; seed B in centre patch
  for (int x = 0; x < W; x++)
    for (int y = 0; y < H; y++) { A[x][y] = 1; B[x][y] = 0; }
  for (int x = W/2-6; x < W/2+6; x++)
    for (int y = H/2-6; y < H/2+6; y++)
      B[x][y] = random(0.5, 1.0);
}

void draw() {
  background(0, 0, 5);

  // Run Gray-Scott steps — O(W × H) per step
  for (int s = 0; s < STEPS; s++) stepRD();

  camY += 0.004;
  if (mousePressed) {
    camY += (mouseX - pmouseX) * 0.005;
    camX += (mouseY - pmouseY) * 0.005;
  }

  translate(width / 2, height / 2, 0);
  rotateX(camX);
  rotateY(camY);

  ambientLight(0, 0, 18);
  directionalLight(200, 60, 100, -1, -0.8, -0.5);
  directionalLight( 30, 40,  70,  1,  0.5,  1.0);

  float sc    = 5.2;
  float zSc   = 160;
  float offX  = W * sc / 2.0;
  float offY  = H * sc / 2.0;

  // Render as TRIANGLE_STRIP height map — O(W × H) vertices
  for (int x = 0; x < W - 1; x++) {
    beginShape(TRIANGLE_STRIP);
    for (int y = 0; y < H; y++) {
      float b1 = B[x][y],   b2 = B[x+1][y];
      float z1 = b1 * zSc,  z2 = b2 * zSc;
      float h1 = map(b1, 0, 1, 200, 360);
      float h2 = map(b2, 0, 1, 200, 360);
      noStroke();
      fill(h1, 85, 65 + b1 * 35);
      vertex(x*sc - offX,       y*sc - offY, z1);
      fill(h2, 85, 65 + b2 * 35);
      vertex((x+1)*sc - offX,   y*sc - offY, z2);
    }
    endShape();
  }
}

void stepRD() {
  for (int x = 0; x < W; x++) {
    for (int y = 0; y < H; y++) {
      int xm = (x - 1 + W) % W, xp = (x + 1) % W;
      int ym = (y - 1 + H) % H, yp = (y + 1) % H;

      float lapA = A[xm][y] + A[xp][y] + A[x][ym] + A[x][yp] - 4*A[x][y];
      float lapB = B[xm][y] + B[xp][y] + B[x][ym] + B[x][yp] - 4*B[x][y];

      float a = A[x][y], b = B[x][y];
      float react = a * b * b;

      nA[x][y] = constrain(a + (dA*lapA - react + f*(1-a)),      0, 1);
      nB[x][y] = constrain(b + (dB*lapB + react - (f+k)*b),      0, 1);
    }
  }
  float[][] tmp;
  tmp = A;  A  = nA;  nA = tmp;
  tmp = B;  B  = nB;  nB = tmp;
}
