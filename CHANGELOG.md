# Changelog

All notable changes to this project will be documented in this file.

The format follows a simple versioned structure.

## [Unreleased]

### Added

- Initial development version of the LIT Mathematica package.
- Computation of Lyapunov spectra using variational equations and periodic Gram-Schmidt reorthonormalization.
- Computation of the largest Lyapunov exponent.
- Two-parameter Lyapunov maps.
- Initial-condition Lyapunov maps.
- Lyapunov Integrability Test computations over parameter grids and initial-condition grids.
- Temporary file export for long LIT computations.
- Automatic merging of temporary files into a combined output file.
- Dynamic status bar for LIT computations.
- Parallel computation support.
- Visualization functions for Lyapunov and LIT maps.
- Logarithmic color scaling for weakly chaotic regions.

### Changed

- None.

### Fixed

- None.

## [0.1.0] - 2026-06-30

### Added

- First private development version of the package.
- Core functions:
  - `ComputeLyapunovSpectrum`
  - `MaxLyapunovExponent`
  - `ComputeLyapunovMap`
  - `ComputeLyapunovICMap`
  - `ComputeLIT`
  - `InitializeLITParallel`
- Visualization functions:
  - `PlotLyapunovMap`
  - `PlotLITMap`
