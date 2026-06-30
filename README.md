# LIT: Lyapunov Integrability Test

**LIT** is a Mathematica package for computing Lyapunov spectra, Lyapunov maps, and Lyapunov Integrability Test diagrams for continuous-time dynamical systems.

The package is designed for the numerical exploration of integrability in parameter-dependent nonlinear systems. It computes Lyapunov exponents over grids of parameters and initial conditions and constructs diagrams that help identify candidate integrable regimes, regular regions, chaotic domains, and transitions between them.

The main idea of the Lyapunov Integrability Test is to use Lyapunov spectra not only as indicators of chaos, but also as numerical diagnostics for the possible existence of additional first integrals.

## Author

Wojciech Szumiński  
Institute of Physics, University of Zielona Góra, Poland  
Email: w.szuminski@if.uz.zgora.pl

## Repository

```text
https://github.com/WojciechSzuminski/LIT
```

## Main features

- Computation of the full Lyapunov spectrum.
- Computation of the largest Lyapunov exponent.
- Lyapunov maps over two-parameter grids.
- Lyapunov maps over grids of initial conditions.
- Lyapunov Integrability Test diagrams.
- Detection of candidate integrable regimes.
- Estimation of the percentage of chaotic initial conditions.
- Temporary export of partial results during long computations.
- Automatic merging of temporary files.
- Parallel computation support.
- Visualization tools for Lyapunov and LIT diagrams.
- Logarithmic color scaling for weakly chaotic regions.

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

For example, on macOS the path may look like:

```Mathematica
Get["/Users/yourname/Documents/GitHub/LIT/src/LIT.wl"]
```

On Windows, it may look like:

```Mathematica
Get["C:\\Users\\yourname\\Documents\\GitHub\\LIT\\src\\LIT.wl"]
```

## Getting help in Mathematica

All main procedures and options contain built-in usage messages. After loading the package, help for any procedure can be displayed directly in Mathematica by typing a question mark followed by the name of the procedure.

For example:

```Mathematica
?ComputeLyapunovSpectrum
```

```Mathematica
?MaxLyapunovExponent
```

```Mathematica
?ComputeLyapunovMap
```

```Mathematica
?ComputeLyapunovICMap
```

```Mathematica
?ComputeLIT
```

```Mathematica
?PlotLyapunovMap
```

```Mathematica
?PlotLITMap
```

Similarly, one can display information about options:

```Mathematica
?LyapunovSteps
```

```Mathematica
?ReorthonormalizationTime
```

```Mathematica
?ChaosThreshold
```

```Mathematica
?ProgressPrint
```

```Mathematica
?ShowStatusBar
```

```Mathematica
?DataColumns
```

The command

```Mathematica
LITInfo[]
```

prints a short summary of the package and its main functions.

## Parallel initialization

For parallel computations, initialize the package on all available kernels:

```Mathematica
InitializeLITParallel["/path/to/LIT/src/LIT.wl"]
```

This loads the LIT package both on the main kernel and on all parallel subkernels.

## Main functions

### Computation

- `ComputeLyapunovSpectrum`
- `MaxLyapunovExponent`
- `ComputeLyapunovMap`
- `ComputeLyapunovICMap`
- `ComputeLIT`
- `InitializeLITParallel`

### Visualization

- `PlotLyapunovMap`
- `PlotLITMap`

## Basic usage

### Full Lyapunov spectrum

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

### Largest Lyapunov exponent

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

### Lyapunov Integrability Test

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
  LITTemporaryExport -> True
 ];
```

### Plotting a LIT diagram

```Mathematica
PlotLITMap[
 lit,
 DataColumns -> {1, 2, 3},
 LyapunovThreshold -> 0.008,
 LyapunovFloor -> 0.001,
 ColorScheme -> "DarkRainbow"
]
```

## Quick example: ABC flow

The Arnold--Beltrami--Childress flow is defined by

```Mathematica
eqns = {
   x'[t] == a Sin[z[t]] + c Cos[y[t]],
   y'[t] == b Sin[x[t]] + a Cos[z[t]],
   z'[t] == c Sin[y[t]] + b Cos[x[t]]
};
```

Load the package:

```Mathematica
Get["/path/to/LIT/src/LIT.wl"];
```

Define the dynamical variables:

```Mathematica
vars = {x, y, z};
```

Define a grid of initial conditions:

```Mathematica
ini =
 Thread[{x, y, z} -> #] & /@
  Tuples[{{0}, Range[0, 2 Pi, 1], Range[0, 2 Pi, 1]}];
```

Compute the LIT diagram in the parameter plane `(b,c)`:

```Mathematica
lit =
 ComputeLIT[
  eqns,
  vars,
  ini,
  {b, -5, 5, 1},
  {c, -5, 5, 1},
  {a -> 1},
  LyapunovSteps -> 2000,
  ReorthonormalizationTime -> 1,
  ChaosThreshold -> 0.008,
  Parallelization -> True,
  ProgressPrint -> False,
  ShowStatusBar -> True,
  LITTemporaryExport -> True
 ];
```

Plot the result:

```Mathematica
PlotLITMap[
 lit,
 DataColumns -> {1, 2, 3},
 LyapunovThreshold -> 0.008,
 LyapunovFloor -> 0.001,
 ColorScheme -> "DarkRainbow",
 SquareEdges -> False
]
```

## Output format of `ComputeLIT`

By default, `ComputeLIT` returns rows of the form

```Mathematica
{p1, p2, Lmax, ChaosPercent, ChaoticIC, ValidIC}
```

where:

- `p1`, `p2` are the scanned parameter values,
- `Lmax` is the maximal selected Lyapunov exponent over the initial-condition grid,
- `ChaosPercent` is the percentage of initial conditions with Lyapunov exponent above `ChaosThreshold`,
- `ChaoticIC` is the number of chaotic initial conditions,
- `ValidIC` is the number of successfully computed initial conditions.

To plot the maximal Lyapunov exponent, use:

```Mathematica
DataColumns -> {1, 2, 3}
```

To plot the percentage of chaotic initial conditions, use:

```Mathematica
DataColumns -> {1, 2, 4}
```

## Temporary export

For long computations, it is recommended to use

```Mathematica
LITTemporaryExport -> True
```

Then each computed parameter point is exported to a temporary file. This protects partial results if the computation is interrupted.

A typical robust setting is:

```Mathematica
ProgressPrint -> False,
ShowStatusBar -> True,
LITTemporaryExport -> True
```

This displays a dynamic status bar, keeps the notebook clean, and saves partial results to disk.

For computations run overnight, one may instead use:

```Mathematica
ProgressPrint -> True,
ShowStatusBar -> False,
LITTemporaryExport -> True
```

This produces persistent text logs in the notebook.

## Visualization

The package provides visualization functions for Lyapunov and LIT diagrams.

The most important plotting options are:

- `DataColumns`
- `LyapunovThreshold`
- `LyapunovFloor`
- `ScalingFactor`
- `ColorScheme`
- `SquareSizeFactor`
- `SquareEdges`
- `ContourLevel`
- `LegendTicksNumber`
- `LegendPosition`
- `LegendMarkerSize`

For example:

```Mathematica
PlotLITMap[
 lit,
 DataColumns -> {1, 2, 3},
 LyapunovThreshold -> 0.008,
 LyapunovFloor -> 0.001,
 ScalingFactor -> 2,
 ColorScheme -> "DarkRainbow",
 SquareEdges -> False,
 LegendPosition -> Top
]
```

## Scientific background

The Lyapunov Integrability Test is based on the systematic computation of Lyapunov spectra over parameter grids and ensembles of initial conditions. Regions where the relevant Lyapunov exponents remain close to zero are interpreted as candidate integrable regimes, while regions with positive Lyapunov exponents indicate chaotic dynamics.

The method is intended as a numerical diagnostic and exploratory framework. It does not replace rigorous analytical integrability or non-integrability proofs, but it can guide the search for first integrals and help identify parameter regimes deserving further analytical study.

## Citation

If you use this package in scientific work, please cite the associated manuscript and the repository.

Citation information is provided in the `CITATION.cff` file.

## License

This project is distributed under the MIT License. See the `LICENSE` file.

## Development status

The package is under active development. New examples, documentation, benchmark systems, and additional numerical tools will be added in future versions.
