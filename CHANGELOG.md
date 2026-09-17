# Changelog

All notable changes to this project will be documented in this file.

The format follows a simple versioned structure.

## [1.0.0] - 2026-09-15

### Added

- `ComputeLyapunovDiagram` for one-parameter scans of the complete Lyapunov spectrum.
- `PlotLyapunovDiagram` for visualization of one-parameter Lyapunov diagrams.
- Kaplan--Yorke dimension `D_KY` and the signed Lyapunov sum `SigmaLambda` to the output of `ComputeLyapunovDiagram`.
- `TransientTime` option for state-only transient integration before initialization of the tangent basis and Lyapunov accumulation. The default is `TransientTime -> 0`.
- `TransientSteps` option for discarding an initial number of Lyapunov reorthonormalization steps.
- Signed Lyapunov-sum diagnostics in `ComputeLyapunovMap`.
- Extended signed Lyapunov-sum diagnostics in `ComputeLIT`: maximum absolute sum, minimum sum, maximum sum, mean sum, and percentage of contracting initial conditions.
- `SumFloor` for treating sufficiently small finite-time Lyapunov sums as zero in map visualization.
- `ScalingFunction` with `"Power"` and `"Log"` color-scaling modes.
- `ColorReverse` for reversing the selected color scheme.
- `CenterZero` and `ValueRange` for explicit control of scalar color ranges.
- `DataColumns` for selecting coordinate and scalar columns in map visualizations.
- Map-cell controls: `SquareSizeFactor`, `SquareEdges`, `SquareEdgeThickness`, `SquareEdgeOpacity`, and `SquareEdgeColor`.
- Contour controls: `Contours`, `ContourLevel`, `ContourStyle`, and `InterpolationOrder`.
- Legend controls including `LegendLabel`, `LegendLabelFontSize`, `LegendTicksFontSize`, `LegendTicksNumber`, and `LegendRow`.
- Dynamic status display and robust temporary-file protection for long LIT calculations.
- New worked example: **Trigonometric Nosé--Hoover oscillator**.
- Expanded built-in `?function` documentation for all main public computational and visualization functions, including descriptions of their inputs, outputs, and available options.

### Changed

- `ComputeLyapunovMap` now provides a unified interface for two-dimensional scans over parameters, initial conditions, or mixed parameter/initial-condition planes. A scanned symbol belonging to `vars` is interpreted as an initial condition; otherwise it is interpreted as a parameter.
- The separate public `ComputeLyapunovICMap` workflow has been replaced by the unified `ComputeLyapunovMap` interface.
- `ComputeLyapunovMap` now returns four columns:
  `{q1, q2, lambdaK, SigmaLambda}`.
- `ComputeLyapunovDiagram` returns:
  `{p, lambda1, ..., lambdan, D_KY, SigmaLambda}`.
- `ComputeLIT` output has been extended to 11 columns:
  `{p1, p2, Lmax, ChaosPercent, ChaoticIC, ValidIC, MaxAbsSigma, SigmaMin, SigmaMax, SigmaMean, ContractingPercent}`.
- `PlotLyapunovMap` and `PlotLITMap` have been expanded to support both Lyapunov-exponent data and signed Lyapunov-sum diagnostics.
- Map legends, frame ticks, image padding, contour behavior, color scaling, and cell-edge rendering have been revised for publication-quality figures.
- Built-in `LITInfo[]` and usage messages have been updated to reflect the current public API.
- Example notebooks have been updated to use the current computational and visualization workflow.
- Numerical export is controlled uniformly by `ExportData`: its default is `False` for `ComputeLyapunovDiagram` and `ComputeLyapunovMap`, and `True` for `ComputeLIT`. For LIT calculations, temporary partial files are merged into the final `.dat` file and deleted after successful completion.
- `ImageExport` is reserved for figure export in `ComputeLyapunovSpectrum` and the plotting functions; it is not an option of `ComputeLyapunovDiagram`, `ComputeLyapunovMap`, or `ComputeLIT`.

### Fixed

- Temporary LIT output directories are created only when temporary export is enabled.
- Finite-time Lyapunov sums can now be consistently represented as zero in visualizations using `SumFloor`.
- Automatic plotting ranges and legend handling have been revised to avoid misleading or poorly spaced map output.
- Handling of map scans over dynamical variables has been corrected so that scanned variables are treated as initial conditions rather than system parameters.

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
