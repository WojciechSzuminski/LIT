# Examples

This directory contains Mathematica notebooks illustrating the use of the LIT package on several benchmark dynamical systems.

Each subdirectory contains a self-contained example showing how to define the system, choose the parameter and initial-condition grids, compute Lyapunov exponents or LIT diagrams, and visualize the results.

The examples are intended to reproduce and illustrate the numerical experiments discussed in the accompanying manuscript.

## Available examples

- `ABC_flow/` — LIT diagrams  for the Arnold--Beltrami--Childress flow.
- `Heavy_top/` — LIT diagrams for the Euler--Poisson equations of the heavy top.
- `Quantum_dots/` — LIT analysis of a Hamiltonian model related to quantum dots.
- `Helical_Hamiltonian/` — partial integrability and hyperchaos in a three-degree-of-freedom Hamiltonian system.
- `Double_pendulum/` — LIT analysis of the classical double pendulum in the parameter plane.

## Notes

The examples may require substantial computational time depending on the grid size, integration time, and number of available parallel kernels.

For quick tests, it is recommended to reduce the number of Lyapunov steps and use coarser parameter or initial-condition grids.
