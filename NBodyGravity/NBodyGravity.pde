// NBodyGravity — O(n²) pairwise gravitational simulation in 3D
// 150 particles: 11,175 force interactions + 11,175 proximity checks per frame

int N = 150;
float[] px, py, pz, vx, vy, vz, mass;
float G = 0.5, dt = 0.4, soft = 8.0;
float camX = 0.4, camY = 0;
float prevMX, prevMY;

void setup() {
  size(900, 900, P3D);
  colorMode(HSB, 360, 100, 100, 100);
  sphereDetail(8);
  px = new float[N]; py = new float[N]; pz = new float[N];
  vx = new float[N]; vy = new float[N]; vz = new float[N];
  mass = new float[N];
  for (int i = 0; i < N; i++) {
    float theta = random(TWO_PI);
    float phi   = acos(random(-1, 1));
    float r     = pow(random(1), 0.5) * 180;
    px[i] = r * sin(phi) * cos(theta);
    py[i] = r * sin(phi) * sin(theta);
    pz[i] = r * cos(phi) * 0.4;
    mass[i] = random(1, 5);
    float orb = sqrt(G * 25.0 / max(r, 1)) * 0.65;
    vx[i] = -sin(theta) * orb;
    vy[i] =  cos(theta) * orb;
    vz[i] = random(-0.4, 0.4);
  }
}

void draw() {
  background(0, 0, 5);

  if (mousePressed) {
    camY += (mouseX - prevMX) * 0.005;
    camX += (mouseY - prevMY) * 0.005;
  }
  prevMX = mouseX; prevMY = mouseY;
  camY += 0.003;

  translate(width / 2, height / 2, 0);
  rotateX(camX);
  rotateY(camY);

  ambientLight(0, 0, 18);
  pointLight(200, 40, 100, 0, -300, 200);

  // O(n²) pairwise force computation — 11,175 pair interactions/frame
  float[] fx = new float[N], fy = new float[N], fz = new float[N];
  for (int i = 0; i < N; i++) {
    for (int j = i + 1; j < N; j++) {
      float dx = px[j] - px[i];
      float dy = py[j] - py[i];
      float dz = pz[j] - pz[i];
      float d2  = dx*dx + dy*dy + dz*dz + soft*soft;
      float f   = G * mass[i] * mass[j] / (d2 * sqrt(d2));
      fx[i] += f*dx;  fy[i] += f*dy;  fz[i] += f*dz;
      fx[j] -= f*dx;  fy[j] -= f*dy;  fz[j] -= f*dz;
    }
  }

  // Symplectic Euler integration
  for (int i = 0; i < N; i++) {
    vx[i] += fx[i] / mass[i] * dt;
    vy[i] += fy[i] / mass[i] * dt;
    vz[i] += fz[i] / mass[i] * dt;
    px[i] += vx[i] * dt;
    py[i] += vy[i] * dt;
    pz[i] += vz[i] * dt;
  }

  // O(n²) proximity connection lines
  for (int i = 0; i < N; i++) {
    for (int j = i + 1; j < N; j++) {
      float dx = px[j]-px[i], dy = py[j]-py[i], dz = pz[j]-pz[i];
      float d  = sqrt(dx*dx + dy*dy + dz*dz);
      if (d < 48) {
        stroke(210, 50, 100, map(d, 0, 48, 55, 0));
        strokeWeight(0.5);
        line(px[i], py[i], pz[i], px[j], py[j], pz[j]);
      }
    }
  }

  // Draw particles coloured by speed
  for (int i = 0; i < N; i++) {
    float spd = sqrt(vx[i]*vx[i] + vy[i]*vy[i] + vz[i]*vz[i]);
    float h   = map(spd, 0, 4, 190, 360) % 360;
    pushMatrix();
      translate(px[i], py[i], pz[i]);
      noStroke();
      fill(h, 80, 100);
      sphere(mass[i] * 2.5);
    popMatrix();
  }
}
