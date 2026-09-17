# Examples

This directory contains Mathematica notebooks illustrating applications of the LIT package and numerical computations used in the accompanying research papers.

The examples are organized into separate subdirectories. Each subdirectory contains Mathematica notebooks used to reproduce selected numerical results and figures presented in the corresponding study.

## Available examples

### `ABC_flow/`

Numerical computations for the Arnold--Beltrami--Childress (ABC) flow

\[
\dot{x}=a\sin z+c\cos y,\qquad
\dot{y}=b\sin x+a\cos z,\qquad
\dot{z}=c\sin y+b\cos x.
\]

The notebooks contain computations used in the study of the dynamics near the integrable coordinate axes of the ABC flow, including:

- Poincaré sections near the integrable limit,
- numerical computation of periodic orbits,
- shooting calculations,
- integration of the variational equations,
- monodromy matrices and characteristic multipliers,
- comparison of numerical Floquet multipliers with first-order averaging predictions,
- numerical continuation of elliptic and hyperbolic periodic-orbit branches.

These computations accompany the paper:

> W. Szumiński and J. Llibre,  
> *Dynamics, periodic orbits and C1 non-integrability of the ABC flow*.

---

### `Trigonometric_Nose_Hoover/`

Numerical computations for the trigonometric Nosé--Hoover oscillator

\[
\dot{x}=\sin y,\qquad
\dot{y}=-\sin x-a\sin y\sin z,\qquad
\dot{z}=b(1-2\cos y).
\]

The notebooks contain computations used to investigate the global dynamics and integrability properties of the model, including:

- Poincaré sections,
- bifurcation diagrams,
- complete Lyapunov spectra,
- Kaplan--Yorke dimensions,
- Lyapunov maps over initial-condition grids,
- Lyapunov Integrability Test (LIT) diagrams in parameter space,
- maps of the percentage of chaotic initial conditions,
- phase-space contraction diagnostics based on the sum of Lyapunov exponents.

These computations accompany the paper:

> W. Szumiński and J. Llibre,  
> *A trigonometric Nosé--Hoover oscillator: chaos, periodic orbits and integrability analysis*.

## Running the examples

The notebooks are written for Wolfram Mathematica.

Examples that use the LIT package require the package to be loaded before the corresponding calculations are performed, for example:

```Mathematica
Get["/path/to/LIT/src/LIT.wl"];
```

For parallel computations, initialize LIT on the available parallel kernels:

```Mathematica
InitializeLITParallel["/path/to/LIT/src/LIT.wl"];
```

Paths should be adjusted to the local installation of the repository.

## Computational remarks

Some of the calculations, particularly high-resolution Lyapunov maps, LIT parameter scans, Poincaré sections, and numerical continuation, may require substantial computational time.

The notebooks contain the numerical parameters used for the corresponding computations. For quick tests, grid resolutions, integration times, and the number of Lyapunov steps can be reduced.

The examples are intended both to illustrate the use of the LIT package and to provide reproducible Mathematica implementations of selected numerical experiments presented in the associated research papers.
