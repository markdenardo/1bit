// Boids3D — Reynolds flocking simulation in 3D
// 200 boids: O(n²) = 19,900 pairwise neighbor checks per frame
// Trails stored as circular buffer; boids oriented along velocity

int   NUM       = 200;
float MAX_SPEED = 3.2;
float MAX_FORCE = 0.11;
float SEP_R     = 32;
float ALI_R     = 58;
float COH_R     = 58;
int   TRAIL_LEN = 24;
float BOUND_R   = 260;

PVector[] pos, vel, acc;
PVector[][] trails;
int[]     tHead;
float     camX = 0.3, camY = 0;

void setup() {
  size(900, 900, P3D);
  colorMode(HSB, 360, 100, 100, 100);
  sphereDetail(5);

  pos    = new PVector[NUM];
  vel    = new PVector[NUM];
  acc    = new PVector[NUM];
  trails = new PVector[NUM][TRAIL_LEN];
  tHead  = new int[NUM];

  for (int i = 0; i < NUM; i++) {
    pos[i] = PVector.random3D().mult(random(50, 200));
    vel[i] = PVector.random3D().mult(random(1, 2.5));
    acc[i] = new PVector();
    for (int j = 0; j < TRAIL_LEN; j++) trails[i][j] = pos[i].copy();
  }
}

void draw() {
  background(0, 0, 5);

  camY += 0.003;
  if (mousePressed) {
    camY += (mouseX - pmouseX) * 0.005;
    camX += (mouseY - pmouseY) * 0.005;
  }

  translate(width / 2, height / 2, 0);
  rotateX(camX);
  rotateY(camY);

  ambientLight(0, 0, 14);
  pointLight(60, 50, 100, 0, -220, 120);

  // O(n²) flocking — 19,900 pairwise checks
  for (int i = 0; i < NUM; i++) {
    PVector sep = new PVector(), ali = new PVector(), coh = new PVector();
    int sc = 0, ac = 0, cc = 0;

    for (int j = 0; j < NUM; j++) {
      if (i == j) continue;
      float d = PVector.dist(pos[i], pos[j]);
      if (d < SEP_R) {
        PVector diff = PVector.sub(pos[i], pos[j]);
        diff.normalize().div(max(d, 0.01));
        sep.add(diff); sc++;
      }
      if (d < ALI_R) { ali.add(vel[j]); ac++; }
      if (d < COH_R) { coh.add(pos[j]); cc++; }
    }

    acc[i].set(0, 0, 0);
    if (sc > 0) acc[i].add(steer(vel[i], sep.div(sc), 1.9));
    if (ac > 0) acc[i].add(steer(vel[i], ali.div(ac), 1.0));
    if (cc > 0) {
      coh.div(cc).sub(pos[i]);
      acc[i].add(steer(vel[i], coh, 1.0));
    }

    // Boundary: soft sphere repulsion
    float dist = pos[i].mag();
    if (dist > BOUND_R) {
      PVector home = pos[i].copy().mult(-1).setMag(MAX_FORCE * 2.5);
      acc[i].add(home);
    }
  }

  // Integrate + draw
  for (int i = 0; i < NUM; i++) {
    vel[i].add(acc[i]).limit(MAX_SPEED);
    pos[i].add(vel[i]);

    // Update circular trail buffer
    trails[i][tHead[i]] = pos[i].copy();
    tHead[i] = (tHead[i] + 1) % TRAIL_LEN;

    float hue = map(i, 0, NUM, 160, 320);

    // Draw trail (fades out toward tail)
    for (int s = 0; s < TRAIL_LEN - 1; s++) {
      int a = (tHead[i] + s)     % TRAIL_LEN;
      int b = (tHead[i] + s + 1) % TRAIL_LEN;
      float alpha = map(s, 0, TRAIL_LEN - 1, 4, 55);
      float sw    = map(s, 0, TRAIL_LEN - 1, 0.2, 1.4);
      stroke(hue, 75, 100, alpha);
      strokeWeight(sw);
      line(trails[i][a].x, trails[i][a].y, trails[i][a].z,
           trails[i][b].x, trails[i][b].y, trails[i][b].z);
    }

    // Draw boid body
    float spd = vel[i].mag();
    float bh  = map(spd, 0, MAX_SPEED, 160, 320);
    pushMatrix();
      translate(pos[i].x, pos[i].y, pos[i].z);
      // Orient along velocity
      PVector fwd   = vel[i].copy().normalize();
      PVector hint  = (abs(fwd.y) < 0.9) ? new PVector(0, 1, 0) : new PVector(1, 0, 0);
      PVector right = fwd.cross(hint).normalize();
      PVector up    = right.cross(fwd).normalize();
      applyMatrix(right.x, up.x, -fwd.x, 0,
                  right.y, up.y, -fwd.y, 0,
                  right.z, up.z, -fwd.z, 0,
                  0,       0,    0,       1);
      noStroke();
      fill(bh, 80, 100);
      box(3, 2, 7);   // elongated along local Z (velocity axis)
    popMatrix();
  }
}

// Compute Reynolds steering force
PVector steer(PVector vel, PVector desired, float weight) {
  desired.setMag(MAX_SPEED);
  desired.sub(vel).limit(MAX_FORCE);
  desired.mult(weight);
  return desired;
}
