# LIT: Lyapunov Integrability Test

**LIT** is a Mathematica package for computing Lyapunov spectra, one-parameter Lyapunov diagrams, two-dimensional Lyapunov maps, and Lyapunov Integrability Test (LIT) diagrams for continuous-time dynamical systems.

The package is designed for the numerical exploration of integrability and chaos in parameter-dependent nonlinear systems. It computes Lyapunov spectra over parameter grids and ensembles of initial conditions and provides visualization tools for identifying candidate integrable regimes, regular regions, chaotic domains, dissipative or volume-preserving behavior, and transitions between them.

The Lyapunov Integrability Test uses Lyapunov spectra not only as indicators of chaos, but also as numerical diagnostics for the possible existence of additional first integrals. It is an exploratory numerical procedure and does not replace rigorous analytical integrability or non-integrability proofs.

## Author

Wojciech Szumiński  
Institute of Physics, University of Zielona Góra, Poland  
Email: w.szuminski@if.uz.zgora.pl

## Repository

```text
https://github.com/WojciechSzuminski/LIT
```

## Main features

- Computation of the complete Lyapunov spectrum.
- Computation of the largest Lyapunov exponent.
- Optional removal of a state-space transient before tangent-space initialization.
- Convergence monitoring of finite-time Lyapunov exponents.
- One-parameter Lyapunov diagrams.
- Automatic Kaplan--Yorke dimension and signed Lyapunov-sum diagnostics in Lyapunov diagrams.
- Two-dimensional Lyapunov maps over parameters, initial conditions, or mixed parameter/initial-condition planes.
- Lyapunov Integrability Test computations over two-parameter grids and ensembles of initial conditions.
- Percentage and number of chaotic initial conditions.
- Signed Lyapunov-sum statistics for LIT calculations.
- Robust LIT data export using temporary partial files, automatic final merging, and cleanup of temporary files.
- Parallel computation support.
- Dynamic status display for long LIT calculations.
- Dedicated visualization of Lyapunov diagrams, Lyapunov maps, and LIT maps.
- Power-law and logarithmic color scaling.
- Optional color reversal, contours, configurable cell edges, horizontal or vertical legends, and explicit data-column selection.
- Built-in Mathematica help for the main public functions and options.

## Requirements

- Wolfram Mathematica 15 or later.

The package is written in the Wolfram Language and is intended to be used directly inside Mathematica notebooks or Wolfram Language scripts.

## Installation

Clone the repository:

```bash
git clone https://github.com/WojciechSzuminski/LIT.git
```

Then load the package in Mathematica:

```Mathematica
Get["/path/to/LIT/src/LIT.wl"]
```

For example, on macOS:

```Mathematica
Get["/Users/yourname/Documents/GitHub/LIT/src/LIT.wl"]
```

and on Windows:

```Mathematica
Get["C:\\Users\\yourname\\Documents\\GitHub\\LIT\\src\\LIT.wl"]
```

## Getting help in Mathematica

The main public procedures contain built-in usage messages describing what the function computes, the structure of its output, and its available options. After loading the package, type `?` followed by the function name, for example:

```Mathematica
?ComputeLyapunovSpectrum
?ComputeLyapunovDiagram
?MaxLyapunovExponent
?ComputeLyapunovMap
?ComputeLIT
?PlotLyapunovDiagram
?PlotLyapunovMap
?PlotLITMap
```

Information about individual public options is available in the same way, for example:

```Mathematica
?TransientTime
?MapExponent
?ChaosThreshold
?DataColumns
?SumFloor
?ScalingFunction
?ScalingFactor
?ColorReverse
?ExportData
?ImageExport
```

The command

```Mathematica
LITInfo[]
```

prints a compact overview of the package and its principal computational and visualization functions.

## Parallel initialization

For parallel computations, initialize the package on all available kernels:

```Mathematica
InitializeLITParallel["/path/to/LIT/src/LIT.wl"]
```

This loads the LIT package on the main kernel and all parallel subkernels.

## Public functions

### Computation

- `ComputeLyapunovSpectrum`
- `ComputeLyapunovDiagram`
- `MaxLyapunovExponent`
- `ComputeLyapunovMap`
- `ComputeLIT`
- `InitializeLITParallel`

### Data export

`ExportData` controls numerical data export. For `ComputeLyapunovDiagram` and `ComputeLyapunovMap`, the default is `ExportData -> False`; setting it to `True` writes the computed array to a timestamped `.dat` file. For `ComputeLIT`, the default is `ExportData -> True` and the temporary-file workflow described below is used.

## Visualization

- `PlotLyapunovDiagram`
- `PlotLyapunovMap`
- `PlotLITMap`

`ComputeLyapunovICMap` is no longer a separate public procedure. Initial-condition maps are handled directly by `ComputeLyapunovMap`: a scanned quantity that belongs to the list of dynamical variables is interpreted as an initial condition, whereas any other scanned symbol is interpreted as a system parameter.

## Computational functions

### `ComputeLyapunovSpectrum`

```Mathematica
spectrum =
 ComputeLyapunovSpectrum[
  eqns,
  vars,
  initConds,
  LyapunovSteps -> 5000,
  ReorthonormalizationTime -> 1
 ];
```

For an `n`-dimensional system the standard output is

```Mathematica
{lambda1, lambda2, ..., lambdan}
```

With `SortSpectrum -> True` (default), the exponents are returned in decreasing order.

The option

```Mathematica
TransientTime -> ttr
```

integrates only the state variables for a time `ttr` before the tangent basis is initialized and Lyapunov accumulation begins. The default is

```Mathematica
TransientTime -> 0
```

so the option is neutral unless explicitly changed.

With

```Mathematica
ReturnConvergence -> True
```

the function additionally returns the successive finite-time Lyapunov estimates used to monitor convergence. With `ShowPlot -> True`, the selected convergence curves are displayed.

### `MaxLyapunovExponent`

```Mathematica
lambda1 =
 MaxLyapunovExponent[
  eqns,
  vars,
  initConds,
  LyapunovSteps -> 5000,
  ReorthonormalizationTime -> 1
 ];
```

This is a convenience wrapper returning the first exponent of the decreasingly sorted Lyapunov spectrum.

### `ComputeLyapunovDiagram`

`ComputeLyapunovDiagram` scans one parameter and computes the complete Lyapunov spectrum together with two additional diagnostics:

```Mathematica
diagram =
 ComputeLyapunovDiagram[
  eqns,
  vars,
  initConds,
  {p, pmin, pmax, pstep},
  fixedRules,
  Parallelization -> True
 ];
```

For an `n`-dimensional system, every output row has the form

```Mathematica
{p, lambda1, lambda2, ..., lambdan, DKY, SigmaLambda}
```

where

- `p` is the scanned parameter value,
- `lambda1, ..., lambdan` are the complete Lyapunov spectrum,
- `DKY` is the Kaplan--Yorke dimension, evaluated from a decreasingly sorted copy of the spectrum,
- `SigmaLambda = lambda1 + ... + lambdan` is the signed sum of the Lyapunov exponents.

The result can be plotted with

```Mathematica
PlotLyapunovDiagram[diagram]
```

### `ComputeLyapunovMap`

`ComputeLyapunovMap` constructs a two-dimensional map:

```Mathematica
map =
 ComputeLyapunovMap[
  eqns,
  vars,
  initConds,
  {q1, q1min, q1max, q1step},
  {q2, q2min, q2max, q2step},
  MapExponent -> 1,
  Parallelization -> True
 ];
```

The scanned quantities `q1` and `q2` may be either parameters or dynamical variables. If a scanned symbol belongs to `vars`, it is treated as a scanned initial condition. Otherwise it is treated as a scanned system parameter. Consequently, the same procedure handles parameter maps, initial-condition maps, and mixed maps.

Every output row has the form

```Mathematica
{q1, q2, lambdaK, SigmaLambda}
```

where

- `q1`, `q2` are the scanned values,
- `lambdaK` is the Lyapunov exponent selected by `MapExponent -> k`,
- `SigmaLambda` is the signed sum of the complete Lyapunov spectrum.

The four-column array can be passed directly to `PlotLyapunovMap`.

To increase the spatial resolution of a map, decrease the scan step sizes, thereby increasing the grid sampling density.

### `ComputeLIT`

`ComputeLIT` performs the LIT calculation on a two-dimensional parameter grid and an ensemble of initial conditions:

```Mathematica
lit =
 ComputeLIT[
  eqns,
  vars,
  initGrid,
  {p1, p1min, p1max, p1step},
  {p2, p2min, p2max, p2step},
  fixedRules,
  LyapunovSteps -> 3000,
  ReorthonormalizationTime -> 1,
  ChaosThreshold -> 0.008,
  Parallelization -> True,
  ProgressPrint -> False,
  ShowStatusBar -> True,
  ExportData -> True
 ];
```

For each parameter pair `(p1,p2)`, the complete Lyapunov spectrum is computed for every initial condition in `initGrid`. The exponent selected by `MapExponent` is used for the chaos statistics, while the complete spectrum is used to calculate the signed Lyapunov sum.

Every output row contains 11 columns:

```Mathematica
{
 p1, p2, Lmax, ChaosPercent, ChaoticIC, ValidIC,
 MaxAbsSigma, SigmaMin, SigmaMax, SigmaMean, ContractingPercent
}
```

where

- `p1`, `p2` are the scanned parameter values,
- `Lmax` is the maximum selected Lyapunov exponent over all valid initial conditions,
- `ChaosPercent` is the percentage of valid initial conditions for which the selected exponent exceeds `ChaosThreshold`,
- `ChaoticIC` is the number of chaotic initial conditions,
- `ValidIC` is the number of initial conditions with a valid selected Lyapunov exponent,
- `MaxAbsSigma` is the maximum of `|SigmaLambda|` over valid complete spectra,
- `SigmaMin` is the minimum signed Lyapunov sum,
- `SigmaMax` is the maximum signed Lyapunov sum,
- `SigmaMean` is the mean signed Lyapunov sum,
- `ContractingPercent` is the percentage of valid complete spectra for which `SigmaLambda < 0`.

Here

```text
SigmaLambda = lambda1 + ... + lambdan.
```

For a smooth continuous-time flow this sum is the finite-time estimate of the trajectory-averaged divergence.

## Data export

`ExportData` controls numerical data export. For `ComputeLyapunovDiagram` and `ComputeLyapunovMap`, the default is `ExportData -> False`; setting it to `True` writes the computed array to a timestamped `.dat` file. For `ComputeLIT`, the default is `ExportData -> True` and the temporary-file workflow described below is used.

## Visualization

### `PlotLyapunovDiagram`

`PlotLyapunovDiagram` visualizes the Lyapunov exponents returned by `ComputeLyapunovDiagram`. It supports the package-specific options `ExponentColors` and `LyapunovLegendPosition`, standard plot controls such as `Joined`, `Frame`, `FrameLabel`, `ImageSize`, `PlotRange`, `PlotStyle`, and `PlotLegends`, and additional compatible `ListLinePlot` options.

For plotting functions, `ImageExport -> True` (default) exports the displayed figure as PDF; set `ImageExport -> False` to disable image export. `ComputeLyapunovSpectrum` also supports `ImageExport` for its optional convergence plot. The computational functions `ComputeLyapunovDiagram`, `ComputeLyapunovMap`, and `ComputeLIT` use `ExportData` for numerical export and do not expose `ImageExport`.

### `PlotLyapunovMap` and `PlotLITMap`

Both map functions support explicit selection of the plotted columns:

```Mathematica
DataColumns -> {1, 2, k}
```

Important map options include:

- `LyapunovThreshold -> 0.008`
- `LyapunovFloor -> 0.001`
- `SumFloor -> 0.001`
- `ScalingFunction -> "Power"`
- `ScalingFactor -> 1`
- `ColorScheme -> "DarkRainbow"`
- `ColorReverse -> False`
- `SquareSizeFactor`
- `SquareEdges`
- `SquareEdgeThickness`
- `SquareEdgeOpacity`
- `SquareEdgeColor`
- `Contours`
- `ContourLevel`
- `ContourStyle`
- `InterpolationOrder`
- `FrameTicks`
- `ImagePadding`
- `LegendLabel`
- `LegendLabelFontSize`
- `LegendTicksFontSize`
- `LegendTicksNumber`
- `LegendRow`
- `CenterZero`
- `ValueRange`

The available scaling modes are

```Mathematica
ScalingFunction -> "Power"
```

and

```Mathematica
ScalingFunction -> "Log"
```

with `ScalingFactor` controlling the corresponding nonlinear color transformation.

For signed quantities such as `SigmaLambda`, `SumFloor` defines a finite-time zero tolerance around zero. `CenterZero -> True` enforces a symmetric color range around zero. `ColorReverse -> True` reverses the selected color scheme consistently in the map and legend.

Contours can be enabled with

```Mathematica
Contours -> True
```

and controlled using `ContourLevel`, `ContourStyle`, and `InterpolationOrder`.

A horizontal legend above the map can be selected with

```Mathematica
LegendRow -> True
```

while the default `LegendRow -> False` uses a vertical legend on the right.

The exact current option lists, defaults, and descriptions are available directly in Mathematica:

```Mathematica
?PlotLyapunovMap
?PlotLITMap
```

## Data export and temporary LIT files

For long LIT computations, use

```Mathematica
ExportData -> True
```

With `ExportData -> True` (the default for `ComputeLIT`), each completed parameter point is written first to a temporary `.dat` file. After the full scan finishes, the temporary files are merged into one final combined `.dat` file and the temporary files are automatically deleted. This protects partial results during long computations while leaving only the final combined data file after successful completion.

A convenient interactive setting is

```Mathematica
ProgressPrint -> False,
ShowStatusBar -> True,
ExportData -> True
```

For unattended calculations, persistent text progress can instead be used:

```Mathematica
ProgressPrint -> True,
ShowStatusBar -> False,
ExportData -> True
```

The LIT export location and file naming can be configured using:

- `LITTemporaryDirectory`
- `LITTemporaryPrefix`
- `LITCombinedFileName`

## Examples

The repository contains two worked Mathematica notebooks.

### ABC flow

`examples/ABC_flow.nb` demonstrates the package on the Arnold--Beltrami--Childress flow. The example includes Lyapunov-spectrum calculations, one-parameter Lyapunov diagrams, Lyapunov maps, LIT computations, and the corresponding visualization procedures.

### Trigonometric Nosé--Hoover oscillator

`examples/Trigonometric N-H oscillator.nb` is a new example based on the trigonometric Nosé--Hoover oscillator. It demonstrates the current workflow using the updated computational and visualization functions, including Lyapunov spectra, Lyapunov diagrams, maps over parameters or initial conditions, and LIT diagnostics.

When constructing initial-condition maps, the grid resolution is controlled by the sampling step. For example,

```Mathematica
ICu =
 Thread[{x, y, z} -> #] & /@
  Tuples[{{0}, Range[10^-3, 2 Pi, 1/2], Range[10^-3, 2 Pi, 1/2]}];
```

samples the `(y,z)` initial-condition plane at fixed `x = 0`. Decreasing the step `1/2` increases the sampling density and therefore the resolution of the resulting map.

## Scientific interpretation

The package is intended for numerical exploration. Positive Lyapunov exponents indicate sensitive dependence on initial conditions and chaotic dynamics. Near-zero spectra can identify regular regions and parameter regimes that may warrant analytical investigation for integrability.

The signed sum

```text
SigmaLambda = lambda1 + ... + lambdan
```

provides complementary information on phase-space volume contraction or expansion. In LIT computations, its minimum, maximum, mean, maximum absolute value, and the fraction of contracting initial conditions are retained as numerical diagnostics.

These diagnostics should be interpreted at the finite integration time and numerical accuracy used in the computation. They are not, by themselves, rigorous proofs of integrability or non-integrability.

## Citation

If you use LIT in scientific work, please cite the published article:

W. Szumiński, “Lyapunov integrability test (LIT): A systematic procedure for exploring integrability in continuous dynamical systems,” *Chaos* **36**(12), 123101 (2026). [https://doi.org/10.1063/5.0356279](https://doi.org/10.1063/5.0356279)

For reproducibility, you can also cite the specific software release you used. Machine-readable citation metadata is available in [`CITATION.cff`](CITATION.cff).

## License

This project is distributed under the MIT License. See the `LICENSE` file.

## Development status

The package is under active development. The current development version includes the unified Lyapunov-map workflow, one-parameter Lyapunov diagrams, transient removal, extended Lyapunov-sum diagnostics, updated visualization controls, and the trigonometric Nosé--Hoover oscillator example.
