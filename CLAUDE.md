# CLAUDE.md

This file provides guidance to Claude Code when working in this repository.

## Project Overview

A collection of Processing (Java) sketches. Each sketch must:
- Use 3D rendering (`P3D` renderer)
- Feature high-complexity algorithm loops (nested iterations, recursive structures, simulation steps, etc.)

## Key Commands

- Open `.pde` files in the Processing IDE to run sketches
- Each sketch lives in its own folder matching the sketch name (Processing requirement)

## Architecture

```
1bit/
  CLAUDE.md
  NBodyGravity/          — O(n²) gravitational simulation, 150 particles
  CellularAutomata3D/    — O(n³×26) 3D Game of Life on 22³ toroidal grid
  SpaceCurve3D/          — Hilbert curve (order 6, 4096 pts) animated in 3D
  FractalTree3D/         — Recursive 3D tree, 3 branches × depth 8 (~9,841 calls/frame)
  ReactionDiffusion3D/   — Gray-Scott model rendered as 3D height-mapped mesh
  Boids3D/               — O(n²) Reynolds flocking, 200 boids with trails
```

## Notes

- Always use `P3D` as the renderer: `size(width, height, P3D)`
- Favor algorithms with O(n²) or higher complexity: particle systems, N-body, cellular automata, mesh subdivision, space-filling curves, etc.
- Use `PeasyCam` or manual camera transforms for 3D navigation where appropriate
- Keep visual output interesting — rotation, lighting, and depth are expected
