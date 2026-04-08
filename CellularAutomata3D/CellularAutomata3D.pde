// CellularAutomata3D — 3D Game of Life on a 22³ toroidal grid
// O(n³ × 26) neighbor evaluation each generation
// Rules: born=4, survive=5-7

int DIM = 22;
boolean[][][] grid, next;
float camX = 0.45, camY = 0;
int gen = 0;

void setup() {
  size(900, 900, P3D);
  colorMode(HSB, 360, 100, 100, 100);
  grid = new boolean[DIM][DIM][DIM];
  next = new boolean[DIM][DIM][DIM];
  seed();
}

void seed() {
  for (int x = 0; x < DIM; x++)
    for (int y = 0; y < DIM; y++)
      for (int z = 0; z < DIM; z++)
        grid[x][y][z] = random(1) < 0.14;
  gen = 0;
}

void draw() {
  background(0, 0, 8);

  if (mousePressed) {
    camY += (mouseX - pmouseX) * 0.005;
    camX += (mouseY - pmouseY) * 0.005;
  }
  camY += 0.005;

  translate(width / 2, height / 2, 0);
  rotateX(camX);
  rotateY(camY);

  ambientLight(0, 0, 18);
  directionalLight(50, 60, 100, -1, -1, -0.5);
  directionalLight(200, 40, 70,  1,  0.5, 1);

  float cs  = 18.0;
  float off = DIM * cs / 2.0;
  int alive = 0;

  // O(DIM³) render pass
  for (int x = 0; x < DIM; x++) {
    for (int y = 0; y < DIM; y++) {
      for (int z = 0; z < DIM; z++) {
        if (!grid[x][y][z]) continue;
        alive++;
        float hue = (x * 13 + y * 7 + z * 17 + gen * 5) % 360;
        pushMatrix();
          translate(x*cs - off + cs*0.5,
                    y*cs - off + cs*0.5,
                    z*cs - off + cs*0.5);
          noStroke();
          fill(hue, 72, 95);
          box(cs * 0.82);
        popMatrix();
      }
    }
  }

  // Evolve every 8 frames — O(DIM³ × 26) neighbor checks
  if (frameCount % 8 == 0) {
    evolve();
    gen++;
    if (alive < 8 || alive > DIM*DIM*DIM / 2) seed();
  }
}

void evolve() {
  for (int x = 0; x < DIM; x++)
    for (int y = 0; y < DIM; y++)
      for (int z = 0; z < DIM; z++) {
        int n = neighbors(x, y, z);
        next[x][y][z] = grid[x][y][z] ? (n >= 5 && n <= 7) : (n == 4);
      }
  boolean[][][] tmp = grid;
  grid = next;
  next = tmp;
}

int neighbors(int cx, int cy, int cz) {
  int count = 0;
  for (int dx = -1; dx <= 1; dx++)
    for (int dy = -1; dy <= 1; dy++)
      for (int dz = -1; dz <= 1; dz++) {
        if (dx == 0 && dy == 0 && dz == 0) continue;
        if (grid[(cx+dx+DIM)%DIM][(cy+dy+DIM)%DIM][(cz+dz+DIM)%DIM]) count++;
      }
  return count;
}
