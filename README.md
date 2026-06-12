# HSD Interior-Point Method in Lean

## Overview

This repository contains a Lean 4 formalization of a homogeneous self-dual (HSD)
interior-point method for linear programming.

## Mathematical Background

The formalization is primarily based on:

- Homogeneous self-dual embedding for linear programming
- Primal-dual interior-point methods
- Mizuno–Todd–Ye framework

## Repository Structure

```text
hsd_interior_point_lp/
├── README.md
├── setup.sh
├── build.sh
├── lakefile.lean
├── lean-toolchain
├── HSDInteriorPointLP.lean
└── HSDInteriorPointLP/
    ├── PrimalDualData.lean
    ├── NewtonSystem.lean
    ├── LocalNeighborhoodEstimates.lean
    ├── FixedYTMTheory.lean
    └── GeneratedConvergence.lean
```

## Build

```bash
./setup.sh
./build.sh
```

The project uses the Lean version specified in `lean-toolchain`.

## License

MIT License.
