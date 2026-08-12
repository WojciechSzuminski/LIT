(* ::Package:: *)

BeginPackage["LIT`"];

LIT::usage =
"LIT is a Mathematica package for computing Lyapunov spectra, Lyapunov maps, \
initial-condition Lyapunov maps, and Lyapunov Integrability Test (LIT) diagrams \
for continuous-time dynamical systems. The main computational functions are \
ComputeLyapunovSpectrum, MaxLyapunovExponent, ComputeLyapunovMap, \
ComputeLyapunovICMap and ComputeLIT. The main visualization functions are \
PlotLyapunovMap and PlotLITMap.";

LITInfo::usage =
"LITInfo[] prints basic information about the LIT package, including the author, \
main computational functions, visualization functions, and recommended usage.";

ComputeLyapunovSpectrum::usage =
"ComputeLyapunovSpectrum[eqns, vars, initConds] computes the Lyapunov spectrum \
of a continuous-time dynamical system using variational equations and periodic \
Gram-Schmidt reorthonormalization.

Input:
  eqns is a list of differential equations, for example {x'[t]==f1, y'[t]==f2}.
  vars is a list of dynamical variables, for example {x,y}.
  initConds is a list of initial conditions, for example {x->x0, y->y0}.

Output:
  {lambda1,lambda2,...} sorted in decreasing order by default.

Main options:
  LyapunovSteps -> n specifies the number of reorthonormalization steps.
  ReorthonormalizationTime -> dt specifies the time between two reorthonormalizations.
  TransientSteps -> m discards the first m reorthonormalization steps.
  SortSpectrum -> True sorts the final spectrum in decreasing order.
  ReturnConvergence -> True returns <|\"Spectrum\"->...,\"Convergence\"->...|>.
  ShowPlot -> True prints a convergence plot of the Lyapunov exponents.
  PlotExponents -> Automatic or {i1,i2,...} selects exponents shown in the plot.
  PlotOpts -> {...} passes additional options to ListLinePlot.
  WorkingPrecision, AccuracyGoal, PrecisionGoal, MaxStepSize and NDSolveMethod \
are passed to NDSolveValue.";

MaxLyapunovExponent::usage =
"MaxLyapunovExponent[eqns, vars, initConds] computes only the largest Lyapunov \
exponent of a continuous-time dynamical system.

Input:
  eqns is a list of differential equations.
  vars is a list of dynamical variables.
  initConds is a list of initial conditions.

Output:
  lambda1, the largest Lyapunov exponent.

Options:
  The function accepts the same numerical options as ComputeLyapunovSpectrum, \
including LyapunovSteps, ReorthonormalizationTime, TransientSteps, \
WorkingPrecision, AccuracyGoal, PrecisionGoal, MaxStepSize and NDSolveMethod. \
Plotting and convergence-output options are automatically disabled.";

ComputeLyapunovMap::usage =
"ComputeLyapunovMap[eqns, vars, initConds, {p1,p1min,p1max,p1step}, \
{p2,p2min,p2max,p2step}] computes Lyapunov-exponent data over a two-parameter grid \
for one fixed initial condition.

Input:
  eqns is a list of differential equations depending on parameters p1 and p2.
  vars is a list of dynamical variables.
  initConds is one fixed initial condition, for example {x->x0,y->y0,z->z0}.
  {p1,p1min,p1max,p1step} defines the first parameter grid.
  {p2,p2min,p2max,p2step} defines the second parameter grid.

Output:
  A list of rows {p1,p2,lambda}, where lambda is the selected Lyapunov exponent.

Main options:
  MapExponent -> 1 selects which Lyapunov exponent is returned.
  Parallelization -> True parallelizes the parameter scan.
  LyapunovSteps, ReorthonormalizationTime, TransientSteps, SortSpectrum, \
WorkingPrecision, AccuracyGoal, PrecisionGoal, MaxStepSize and NDSolveMethod \
control the Lyapunov-exponent computation.";

ComputeLyapunovICMap::usage =
"ComputeLyapunovICMap[eqns, vars, initGrid, paramRules] computes Lyapunov-exponent \
data over a grid of initial conditions for fixed parameter values.

Input:
  eqns is a list of differential equations.
  vars is a list of dynamical variables.
  initGrid is a list of initial conditions, for example \
{{x->x01,y->y01},{x->x02,y->y02},...}.
  paramRules is a list of fixed parameter rules, for example {a->1,b->2}.

Output:
  A list of rows {index,x10,x20,...,lambda}, where index labels the initial \
condition and lambda is the selected Lyapunov exponent.

Main options:
  MapExponent -> 1 selects which Lyapunov exponent is returned.
  Parallelization -> True parallelizes the scan over initial conditions.
  LyapunovSteps, ReorthonormalizationTime, TransientSteps, SortSpectrum, \
WorkingPrecision, AccuracyGoal, PrecisionGoal, MaxStepSize and NDSolveMethod \
control the Lyapunov-exponent computation.";

ComputeLIT::usage =
"ComputeLIT[eqns, vars, initGrid, {p1,p1min,p1max,p1step}, \
{p2,p2min,p2max,p2step}, fixedRules] computes Lyapunov Integrability Test data \
over a two-parameter grid.

For every parameter pair {p1,p2}, the function computes the selected Lyapunov \
exponent over all initial conditions in initGrid and returns the maximal value \
over the initial-condition grid. It can also compute the percentage of chaotic \
initial conditions using ChaosThreshold.

Input:
  eqns is a list of differential equations depending on p1, p2 and possibly \
additional fixed parameters.
  vars is a list of dynamical variables.
  initGrid is a list of initial conditions.
  {p1,p1min,p1max,p1step} defines the first parameter grid.
  {p2,p2min,p2max,p2step} defines the second parameter grid.
  fixedRules is a list of fixed parameter values, for example {a->1}.

Output:
  By default the output rows have the form \
{p1,p2,Lmax,ChaosPercent,ChaoticIC,ValidIC,MaxDivError}, where Lmax is the maximum selected \
Lyapunov exponent over the initial-condition grid, ChaosPercent is computed using \
ChaosThreshold, ChaoticIC is the number of chaotic initial conditions, ValidIC \
is the number of valid Lyapunov computations, and MaxDivError is the maximum value \
of Abs[Total[spectrum]] over the initial-condition grid.

Main options:
  MapExponent -> 1 selects which Lyapunov exponent is used.
  Parallelization -> True parallelizes computations over initial conditions.
  ChaosThreshold -> value sets the threshold used to count chaotic initial conditions.
  ProgressPrint -> True prints text progress information for each parameter pair.
  ShowStatusBar -> True displays a dynamic status bar during the parameter scan.
  LITTemporaryExport -> True exports every computed parameter point to a temporary file.
  LITTemporaryDirectory -> Automatic specifies the output directory. Automatic creates \
a dated LIT_data directory.
  LITTemporaryPrefix -> Automatic specifies the prefix of temporary and combined files.
  LITCombinedFileName -> Automatic specifies the name of the final combined file.
  LyapunovSteps, ReorthonormalizationTime, TransientSteps, SortSpectrum, \
WorkingPrecision, AccuracyGoal, PrecisionGoal, MaxStepSize and NDSolveMethod \
control the Lyapunov-exponent computation.";

InitializeLITParallel::usage =
"InitializeLITParallel[pkgPath] initializes parallel kernels for LIT computations.

Input:
  pkgPath is the full path to the main LIT package file or computational package file.

Action:
  The function closes existing subkernels, launches up to $ProcessorCount kernels, \
loads the package on the main kernel and on all subkernels.

Output:
  <|\"ProcessorCount\"->...,\"KernelCount\"->...|>.";

PlotLyapunovMap::usage =
"PlotLyapunovMap[data] plots a Lyapunov map from numerical data.

Input:
  data is a numerical table. By default it is assumed to have rows {x,y,lambda}.
  For data with additional columns, use DataColumns -> {i,j,k} to specify which \
columns correspond to {x,y,value}.

Typical data:
  Output from ComputeLyapunovMap: {p1,p2,lambda}.
  Output from ComputeLyapunovICMap: {index,x10,x20,...,lambda}.
  Output from ComputeLIT: {p1,p2,Lmax,ChaosPercent,ChaoticIC,ValidIC,MaxDivError}.

Main options:
  DataColumns -> {1,2,3} selects columns used as x, y and plotted value.
  LyapunovThreshold -> value replaces plotted values below the threshold.
  LyapunovFloor -> value is the positive floor used below LyapunovThreshold.
  ScalingFactor -> c controls logarithmic color rescaling.
  ColorScheme -> \"DarkRainbow\" chooses the Mathematica ColorData scheme.
  SquareSizeFactor -> s controls the size of rectangular cells.
  SquareEdges -> True or False controls whether cell edges are drawn.
  SquareEdgeThickness, SquareEdgeOpacity and SquareEdgeColor control cell-edge style.
  Contours -> True or False controls whether contours are drawn.
  ContourLevel -> value specifies the contour level.
  LegendTicksNumber -> n controls the approximate number of legend ticks.
  LegendPosition -> Top, Right, Bottom or Left controls the position of the legend.
  LegendMarkerSize -> Automatic or value controls the length of the color bar.
  Standard plotting options such as FrameLabel, ImageSize, PlotRange, FrameTicks, \
FrameStyle, BaseStyle, LabelStyle and ImagePadding may also be used.";

PlotLITMap::usage =
"PlotLITMap[data] plots a Lyapunov Integrability Test map using defaults adapted \
to LIT data.

Input:
  data is usually the output of ComputeLIT, with rows of the form \
{p1,p2,Lmax,ChaosPercent,ChaoticIC,ValidIC,MaxDivError}.

Default behavior:
  PlotLITMap[data] typically plots the Lmax column using DataColumns -> {1,2,3} \
and logarithmic Lyapunov color scaling.

Main options:
  DataColumns -> {1,2,3} selects which columns are plotted.
  LyapunovThreshold, LyapunovFloor, ScalingFactor and ColorScheme control the \
Lyapunov-value color scale.
  SquareSizeFactor, SquareEdges, SquareEdgeThickness, SquareEdgeOpacity and \
SquareEdgeColor control rectangular-cell rendering.
  Contours, ContourLevel and ContourStyle control contour drawing.
  LegendTicksNumber, LegendPosition and LegendMarkerSize control the color legend.
  FrameLabel, ImageSize, PlotRange, FrameTicks, FrameStyle, BaseStyle, LabelStyle \
and ImagePadding may also be used.";

LyapunovSteps::usage =
"LyapunovSteps -> n is an option of ComputeLyapunovSpectrum, MaxLyapunovExponent, \
ComputeLyapunovMap, ComputeLyapunovICMap and ComputeLIT. It specifies the number \
of reorthonormalization steps used to estimate the Lyapunov exponents. Larger \
values usually improve convergence but increase computation time.";

ReorthonormalizationTime::usage =
"ReorthonormalizationTime -> dt is an option of ComputeLyapunovSpectrum, \
MaxLyapunovExponent, ComputeLyapunovMap, ComputeLyapunovICMap and ComputeLIT. \
It specifies the integration time between two successive Gram-Schmidt \
reorthonormalizations.";

TransientSteps::usage =
"TransientSteps -> m is an option specifying how many initial reorthonormalization \
steps are discarded before accumulating the Lyapunov sums. This can reduce the \
influence of short initial transients.";

ReturnConvergence::usage =
"ReturnConvergence -> True is an option of ComputeLyapunovSpectrum. It returns \
an association <|\"Spectrum\"->spectrum,\"Convergence\"->history|>, where history \
contains the finite-time Lyapunov estimates after successive reorthonormalization \
steps. The default is False.";

ShowPlot::usage =
"ShowPlot -> True is an option of ComputeLyapunovSpectrum. It prints a convergence \
plot of the finite-time Lyapunov exponents. The default is False.";

PlotExponents::usage =
"PlotExponents -> Automatic, i or {i1,i2,...} is an option of \
ComputeLyapunovSpectrum used with ShowPlot -> True. It specifies which Lyapunov \
exponents are shown in the convergence plot.";

PlotOpts::usage =
"PlotOpts -> {...} is an option of ComputeLyapunovSpectrum used with \
ShowPlot -> True. It specifies additional options passed to ListLinePlot for the \
convergence plot.";

SortSpectrum::usage =
"SortSpectrum -> True is an option specifying whether the final Lyapunov spectrum \
is sorted in decreasing order. The default is True. If set to False, the exponents \
are returned in the order induced by the tangent-vector evolution.";

NDSolveMethod::usage =
"NDSolveMethod -> method is an option passed to NDSolveValue through Method -> method. \
Use it to choose a specific numerical integration method, for example \
NDSolveMethod -> \"ExplicitRungeKutta\". The default is Automatic.";

MapExponent::usage =
"MapExponent -> i is an option of ComputeLyapunovMap, ComputeLyapunovICMap and \
ComputeLIT. It specifies which Lyapunov exponent is returned or used in the map. \
The default is MapExponent -> 1, corresponding to the largest Lyapunov exponent.";

Parallelization::usage =
"Parallelization -> True or False is an option of ComputeLyapunovMap, \
ComputeLyapunovICMap and ComputeLIT. It specifies whether the relevant scan is \
parallelized. For ComputeLyapunovMap the parameter grid is parallelized; for \
ComputeLyapunovICMap and ComputeLIT the initial-condition computations are \
parallelized.";

ChaosThreshold::usage =
"ChaosThreshold -> lambda0 is an option of ComputeLIT. Initial conditions for which \
the selected Lyapunov exponent is larger than lambda0 are counted as chaotic. \
This produces the ChaosPercent and ChaoticIC columns in the ComputeLIT output. \
The threshold is diagnostic and should be chosen consistently with the integration \
time and numerical accuracy.";

ProgressPrint::usage =
"ProgressPrint -> True or False is an option of ComputeLIT. If True, text status \
information is printed during the parameter scan, including the current parameter \
values, Lmax, chaos percentage, number of chaotic and valid initial conditions, \
the maximum absolute sum of Lyapunov exponents, and computation time for the current parameter pair.";

ShowStatusBar::usage =
"ShowStatusBar -> True or False is an option of ComputeLIT. If True, a dynamic \
status bar is displayed during the parameter scan. It shows the number of completed \
parameter points, current parameter values, current Lmax, chaos percentage, number \
of chaotic and valid initial conditions, the maximum absolute sum of Lyapunov exponents, \
and the time for the last parameter point.";

LITTemporaryExport::usage =
"LITTemporaryExport -> True or False is an option of ComputeLIT. If True, each \
computed parameter point is immediately exported to a temporary .dat file. This \
is useful for long computations because partial results are saved even if the \
kernel is interrupted.";

LITTemporaryDirectory::usage =
"LITTemporaryDirectory -> Automatic or dir is an option of ComputeLIT specifying \
where temporary and combined output files are written. Automatic creates a dated \
directory, for example LIT_data_2026_06_30_17_30_00, in the notebook directory.";

LITTemporaryPrefix::usage =
"LITTemporaryPrefix -> Automatic or \"prefix\" is an option of ComputeLIT specifying \
the prefix used for temporary and combined output files. Automatic uses the \
notebook name and current date.";

LITCombinedFileName::usage =
"LITCombinedFileName -> Automatic or \"file.dat\" is an option of ComputeLIT \
specifying the name of the final combined output file. Automatic creates a name \
from the LITTemporaryPrefix, usually ending with _combined.dat.";

DataColumns::usage =
"DataColumns -> {i,j,k} is an option of PlotLyapunovMap and PlotLITMap specifying \
which columns of the input data are interpreted as {x,y,value}. For example, for \
ComputeLIT output use DataColumns -> {1,2,3} to plot Lmax and DataColumns -> {1,2,4} \
to plot ChaosPercent.";

LyapunovThreshold::usage =
"LyapunovThreshold -> value is an option used in Lyapunov-map visualization. \
Values smaller than or equal to this threshold are replaced by LyapunovFloor before \
color scaling. This is used to emphasize the contrast between nearly regular and \
chaotic regions.";

LyapunovFloor::usage =
"LyapunovFloor -> value is an option used in Lyapunov-map visualization. It is the \
small positive value assigned to Lyapunov exponents below LyapunovThreshold so that \
logarithmic color scaling remains well-defined.";

ScalingFactor::usage =
"ScalingFactor -> c is an option used in visualization. For Lyapunov maps it controls \
the nonlinear logarithmic color rescaling, typically of the form \
(Log[lambda/A]/Log[B/A])^c. Larger values can enhance low-value structures.";

ColorScheme::usage =
"ColorScheme -> scheme is an option specifying the Mathematica ColorData color \
scheme used in Lyapunov and LIT maps. Examples include \"DarkRainbow\", \
\"Rainbow\", \"TemperatureMap\" and other ColorData schemes.";

SquareSizeFactor::usage =
"SquareSizeFactor -> s is an option controlling the size of rectangular cells in \
Lyapunov maps. The default cell size is determined from the grid spacing; \
SquareSizeFactor multiplies this size. For example, SquareSizeFactor -> 2 draws \
cells twice as large.";

SquareEdges::usage =
"SquareEdges -> True or False is a visualization option controlling whether visible \
edges of rectangular cells are drawn. Use SquareEdges -> False for smooth-looking \
raster-like maps and SquareEdges -> True to emphasize the underlying grid.";

SquareEdgeThickness::usage =
"SquareEdgeThickness -> value is a visualization option controlling the thickness \
of rectangular-cell edges when SquareEdges -> True.";

SquareEdgeOpacity::usage =
"SquareEdgeOpacity -> value is a visualization option controlling the opacity of \
rectangular-cell edges when SquareEdges -> True. Values should typically lie between \
0 and 1.";

SquareEdgeColor::usage =
"SquareEdgeColor -> color is a visualization option controlling the color of \
rectangular-cell edges when SquareEdges -> True.";

ContourLevel::usage =
"ContourLevel -> value is a visualization option specifying the contour level drawn \
when Contours -> True. In Lyapunov maps it is typically chosen near the numerical \
threshold separating regular and chaotic regions.";

LegendTicksNumber::usage =
"LegendTicksNumber -> n is a visualization option specifying the approximate number \
of ticks in the color legend. For logarithmically scaled Lyapunov maps, tick positions \
are placed consistently with the logarithmic color transformation.";

LegendPosition::usage =
"LegendPosition -> pos is a visualization option specifying the position of the \
color legend. Typical values are Top, Right, Bottom and Left.";

LegendMarkerSize::usage =
"LegendMarkerSize -> Automatic or size is a visualization option specifying the \
length of the color legend marker. Automatic chooses a size based on ImageSize.";

$LITPrintBanner::usage =
"$LITPrintBanner is a global flag determining whether a short LIT package banner is \
printed when LIT.wl is loaded. Set $LITPrintBanner = False before loading the package \
to suppress the banner.";

Begin["`Private`"];

If[! ValueQ[LIT`$LITPrintBanner], LIT`$LITPrintBanner = True];

$LITDirectory =
 If[
  StringQ[$InputFileName] && StringLength[$InputFileName] > 0,
  DirectoryName[$InputFileName],
  Quiet@Check[NotebookDirectory[], Directory[]]
 ];

$LITCoreFile =
 FileNameJoin[{$LITDirectory, "LyapunovCore.wl"}];

$LITVisualizationFile =
 FileNameJoin[{$LITDirectory, "Visualization.wl"}];

If[
 ! FileExistsQ[$LITCoreFile],
 Print["LIT error: file not found: ", $LITCoreFile];
 Abort[]
];

If[
 ! FileExistsQ[$LITVisualizationFile],
 Print["LIT error: file not found: ", $LITVisualizationFile];
 Abort[]
];

Get[$LITCoreFile];

Get[$LITVisualizationFile];

LITInfo[] :=
 Column[
  {
   Style["LIT \[LongDash] Lyapunov Integrability Test", Bold, 14],
   "",
   "Author: Wojciech Szumi\:0144ski",
   "Affiliation: Institute of Physics, University of Zielona G\[OAcute]ra",
   "",
   Style["Main computational functions:", Bold],
   Grid[
    {
     {Style["ComputeLyapunovSpectrum[eqns, vars, initConds]", Bold],
      "computes the full Lyapunov spectrum."},
     {Style["MaxLyapunovExponent[eqns, vars, initConds]", Bold],
      "computes only the largest Lyapunov exponent."},
     {Style["ComputeLyapunovMap[eqns, vars, initConds, pspec1, pspec2]", Bold],
      "computes a two-parameter Lyapunov map for one fixed initial condition."},
     {Style["ComputeLyapunovICMap[eqns, vars, initGrid, paramRules]", Bold],
      "computes a Lyapunov map over a grid of initial conditions."},
     {Style["ComputeLIT[eqns, vars, initGrid, pspec1, pspec2, fixedRules]", Bold],
      "computes LIT data over a two-parameter grid and an initial-condition grid."}
    },
    Alignment -> Left,
    Spacings -> {2, 0.8}
   ],
   "",
   Style["Main visualization functions:", Bold],
   Grid[
    {
     {Style["PlotLyapunovMap[data]", Bold],
      "plots Lyapunov maps from tabular data."},
     {Style["PlotLITMap[data]", Bold],
      "plots LIT diagrams with defaults adapted to LIT data."}
    },
    Alignment -> Left,
    Spacings -> {2, 0.8}
   ],
   "",
   Style["Useful options:", Bold],
   Grid[
    {
     {Style["LyapunovSteps", Bold],
      "number of reorthonormalization steps."},
     {Style["ReorthonormalizationTime", Bold],
      "time interval between successive orthonormalizations."},
     {Style["Parallelization", Bold],
      "enables or disables parallel computation."},
     {Style["ChaosThreshold", Bold],
      "threshold used by ComputeLIT to count chaotic initial conditions."},
     {Style["ProgressPrint", Bold],
      "prints text progress information during ComputeLIT."},
     {Style["ShowStatusBar", Bold],
      "shows a dynamic status bar during ComputeLIT."},
     {Style["LITTemporaryExport", Bold],
      "exports temporary files during ComputeLIT."},
     {Style["DataColumns", Bold],
      "chooses which data columns are plotted."}
    },
    Alignment -> Left,
    Spacings -> {2, 0.8}
   ],
   "",
   "Use ?functionName for individual usage messages, for example ?ComputeLIT or ?PlotLITMap."
  },
  Spacings -> 0.6
 ];

If[
 TrueQ[LIT`$LITPrintBanner],
 Print[
  Column[
   {
    Style["LIT \[LongDash] Lyapunov Integrability Test", Bold, 14],
    "Author: Wojciech Szumi\:0144ski, University of Zielona G\[OAcute]ra",
    "Main functions: ComputeLyapunovSpectrum, MaxLyapunovExponent, ComputeLyapunovMap, ComputeLyapunovICMap, ComputeLIT, PlotLyapunovMap, PlotLITMap.",
    "Use LITInfo[] for more information."
   },
   Spacings -> 0.4
  ]
 ]
];

End[];

Protect[
 LIT,
 LITInfo,
 ComputeLyapunovSpectrum,
 MaxLyapunovExponent,
 ComputeLyapunovMap,
 ComputeLyapunovICMap,
 ComputeLIT,
 InitializeLITParallel,
 LyapunovSteps,
 ReorthonormalizationTime,
 TransientSteps,
 ReturnConvergence,
 ShowPlot,
 PlotExponents,
 PlotOpts,
 SortSpectrum,
 NDSolveMethod,
 MapExponent,
 Parallelization,
 ChaosThreshold,
 ProgressPrint,
 ShowStatusBar,
 LITTemporaryExport,
 LITTemporaryDirectory,
 LITTemporaryPrefix,
 LITCombinedFileName,
 PlotLyapunovMap,
 PlotLITMap,
 DataColumns,
 LyapunovThreshold,
 LyapunovFloor,
 ScalingFactor,
 ColorScheme,
 SquareSizeFactor,
 SquareEdges,
 SquareEdgeThickness,
 SquareEdgeOpacity,
 SquareEdgeColor,
 ContourLevel,
 LegendTicksNumber,
 LegendPosition,
 LegendMarkerSize,
 $LITPrintBanner
];

EndPackage[];
