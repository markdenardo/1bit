// SpaceCurve3D — 2D Hilbert curve (order 6, 4096 pts) animated through 3D space
// The curve completely fills a 64×64 grid; Z is driven by layered wave functions
// producing a continuously morphing 3D surface-filling structure

int ORDER  = 6;
int SIDE;       // 2^ORDER = 64
int TOTAL;      // SIDE² = 4096

PVector[] pts;
float    t = 0;
float    camX = 0.6, camY = 0;

void setup() {
  size(900, 900, P3D);
  colorMode(HSB, 360, 100, 100, 100);

  SIDE  = (int) pow(2, ORDER);
  TOTAL = SIDE * SIDE;
  pts   = new PVector[TOTAL];

  // Precompute 2D Hilbert curve coordinates
  int[] xy = new int[2];
  for (int d = 0; d < TOTAL; d++) {
    hilbert2D(SIDE, d, xy);
    float x = map(xy[0], 0, SIDE - 1, -300, 300);
    float y = map(xy[1], 0, SIDE - 1, -300, 300);
    pts[d] = new PVector(x, y, 0);
  }
}

void draw() {
  background(0, 0, 5);
  t += 0.006;

  if (mousePressed) {
    camY += (mouseX - pmouseX) * 0.005;
    camX += (mouseY - pmouseY) * 0.005;
  }
  camY += 0.004;

  translate(width / 2, height / 2, 0);
  rotateX(camX);
  rotateY(camY);

  // Animate Z: layered sinusoids along the curve index — O(TOTAL) per frame
  for (int i = 0; i < TOTAL; i++) {
    float p  = (float) i / TOTAL;
    float z  = sin(p * TWO_PI * 4  + t        ) * 140
             + sin(p * TWO_PI * 11 + t * 1.4  ) *  55
             + sin(p * TWO_PI * 23 + t * 0.7  ) *  22
             + noise(p * 6, t * 0.3)             *  50 - 25;
    pts[i].z = z;
  }

  // Draw curve — 4095 line segments, coloured by hue + depth
  for (int i = 0; i < TOTAL - 1; i++) {
    float h   = map(i, 0, TOTAL, 0, 360);
    float bri = map(pts[i].z, -220, 220, 55, 100);
    stroke(h, 82, bri);
    strokeWeight(0.9);
    line(pts[i].x,   pts[i].y,   pts[i].z,
         pts[i+1].x, pts[i+1].y, pts[i+1].z);
  }
}

// Standard 2D Hilbert index-to-XY (d2xy)
void hilbert2D(int n, int d, int[] xy) {
  int rx, ry, s, tmp, t = d;
  xy[0] = xy[1] = 0;
  for (s = 1; s < n; s *= 2) {
    rx = 1 & (t / 2);
    ry = 1 & (t ^ rx);
    if (ry == 0) {
      if (rx == 1) { xy[0] = s - 1 - xy[0]; xy[1] = s - 1 - xy[1]; }
      tmp   = xy[0];
      xy[0] = xy[1];
      xy[1] = tmp;
    }
    xy[0] += s * rx;
    xy[1] += s * ry;
    t /= 4;
  }
}
