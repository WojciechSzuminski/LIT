(* ::Package:: *)

BeginPackage["LIT`"];

LIT::usage =
"LIT is a Mathematica package for computing Lyapunov spectra, one-parameter \
Lyapunov diagrams, two-dimensional Lyapunov maps over parameters or initial \
conditions, and Lyapunov Integrability Test (LIT) diagrams for continuous-time \
dynamical systems. The main computational functions are \
ComputeLyapunovSpectrum, ComputeLyapunovDiagram, MaxLyapunovExponent, ComputeLyapunovMap, \
ComputeLIT. The main visualization functions are \
PlotLyapunovDiagram, PlotLyapunovMap and PlotLITMap.";

LITInfo::usage =
"LITInfo[] prints basic information about the LIT package, including the author, \
main computational functions, visualization functions, and recommended usage.";

ComputeLyapunovSpectrum::usage =
"ComputeLyapunovSpectrum[eqns, vars, initConds] computes the complete Lyapunov spectrum for one trajectory of a continuous dynamical system.

Input:
  eqns -- list of differential equations.
  vars -- list of dynamical variables.
  initConds -- initial conditions given as rules.

Output:
  {lambda1, lambda2, ..., lambdan}
where lambda1,...,lambdan are the Lyapunov exponents. With SortSpectrum -> True they are returned in decreasing order.

With ReturnConvergence -> True, the output is:
  <|\"Spectrum\" -> {lambda1,...,lambdan}, \"Convergence\" -> data|>
where \"Convergence\" contains the successive finite-time estimates accumulated during the computation.

With ShowPlot -> True, a convergence plot of the selected Lyapunov exponents is also displayed.

Options:
  LyapunovSteps -> 3000 -- number of Lyapunov accumulation steps.
  ReorthonormalizationTime -> 1 -- integration time between successive reorthonormalizations.
  TransientTime -> 0 -- initial transient integration time discarded before Lyapunov accumulation.
  TransientSteps -> 0 -- number of initial reorthonormalization steps discarded as transient.
  ReturnConvergence -> False -- whether convergence data are returned together with the final spectrum.
  ShowPlot -> False -- whether a convergence plot is displayed.
  PlotExponents -> Automatic -- selects the Lyapunov exponents shown in the convergence plot.
  PlotOpts -> {} -- additional options passed to the convergence plot.
  ImageExport -> True -- automatically exports the Lyapunov-spectrum convergence plot as Lyapunov_spectrum_day_month_year_hour_minute_second.pdf. The PDF is written to the notebook directory.\n  PlotRangeFactor -> 1.5 -- controls the automatic vertical range of the convergence plot. The range is computed only from the final Lyapunov spectrum: {PlotRangeFactor Min[lambda_i(Tfinal)], PlotRangeFactor Max[lambda_i(Tfinal)]}. Thus the default is {1.5 Min[lambda_i(Tfinal)], 1.5 Max[lambda_i(Tfinal)]}. An explicit PlotRange supplied through PlotOpts overrides this automatic range.
  ExponentColors -> Automatic -- sets the colors used for individual Lyapunov exponents.
  LyapunovLegendPosition -> {0.55, 1} -- sets the position of the Lyapunov-exponent legend.
  SortSpectrum -> True -- whether the final Lyapunov spectrum is sorted.
  WorkingPrecision -> MachinePrecision -- working precision used by the numerical integration.
  AccuracyGoal -> Automatic -- accuracy goal used by NDSolve.
  PrecisionGoal -> Automatic -- precision goal used by NDSolve.
  MaxStepSize -> Automatic -- maximum integration step size used by NDSolve.
  NDSolveMethod -> Automatic -- numerical integration method passed to NDSolve.\nWorking image export:\n  When ImageExport is enabled, automatically generated preview PDFs use the prefix Working_ to distinguish them from final figures exported later with the Plot... functions.";

ComputeLyapunovDiagram::usage =
"ComputeLyapunovDiagram[eqns, vars, initConds, {p,pmin,pmax,pstep}, fixedRules] computes a Lyapunov diagram by varying one parameter p.

Input:
  eqns -- list of differential equations.
  vars -- list of dynamical variables.
  initConds -- initial conditions.
  {p,pmin,pmax,pstep} -- scanned parameter and its range.
  fixedRules -- optional rules fixing the remaining parameters.

Output:
  one row for each value of p:
  {p, lambda1, lambda2, ..., lambdan, D_KY, SigmaLambda}

where:
  p -- parameter value,
  lambda1,...,lambdan -- complete Lyapunov spectrum,
  D_KY -- Kaplan--Yorke dimension,
  SigmaLambda = lambda1 + ... + lambdan -- signed sum of the Lyapunov exponents.

For an n-dimensional system the output therefore contains n+3 columns per parameter value.

Options:
  LyapunovSteps -> 3000 -- number of Lyapunov accumulation steps.
  ReorthonormalizationTime -> 1 -- integration time between successive reorthonormalizations.
  TransientTime -> 0 -- initial transient integration time discarded before Lyapunov accumulation.
  TransientSteps -> 0 -- number of initial reorthonormalization steps discarded as transient.
  ReturnConvergence -> False -- whether convergence data are returned together with the final spectrum.
  ShowPlot -> False -- whether a convergence plot is displayed.
  PlotExponents -> Automatic -- selects the Lyapunov exponents shown in the convergence plot.
  PlotOpts -> {} -- additional options passed to convergence plots generated when ShowPlot -> True.
  PlotRangeFactor -> 1.5 -- inherited from ComputeLyapunovSpectrum; for any convergence plot generated during the computation, its automatic y range is determined from the final spectrum at that parameter value. For the final parameter-dependent diagram and its lambda_i, D_KY, and SigmaLambda panels, use PlotLyapunovDiagram, where PlotRangeFactor acts on the full parameter interval.
  ExponentColors -> Automatic -- sets the colors used for individual Lyapunov exponents.
  LyapunovLegendPosition -> {0.55, 1} -- sets the position of the Lyapunov-exponent legend.
  SortSpectrum -> True -- whether the final Lyapunov spectrum is sorted.
  WorkingPrecision -> MachinePrecision -- working precision used by the numerical integration.
  AccuracyGoal -> Automatic -- accuracy goal used by NDSolve.
  PrecisionGoal -> Automatic -- precision goal used by NDSolve.
  MaxStepSize -> Automatic -- maximum integration step size used by NDSolve.
  NDSolveMethod -> Automatic -- numerical integration method passed to NDSolve.
  ImageExport -> True -- automatically exports separate PDF files for the spectrum, Kaplan--Yorke dimension, and Lyapunov sum/divergence to the same Lyapunov_Diagram_data timestamped directory used for exported .dat data.\n  Parallelization -> False -- whether independent calculations are evaluated in parallel.
  ExportData -> False -- whether the computed numerical data are exported.\nWorking image export:\n  When ImageExport is enabled, automatically generated preview PDFs use the prefix Working_ to distinguish them from final figures exported later with the Plot... functions.";

PlotLyapunovDiagram::usage =
"PlotLyapunovDiagram[...] plots Lyapunov-diagram data.

Options:
  ExponentColors -> Automatic -- sets the colors used for individual Lyapunov exponents.
  LyapunovLegendPosition -> {0.55, 1} -- sets the position of the Lyapunov-exponent legend.
  ShowKaplanYorkeDimension -> False -- whether the Kaplan--Yorke dimension is shown in an additional panel.
  ShowLyapunovSum -> False -- whether the sum of all Lyapunov exponents is shown in an additional panel.
  KaplanYorkePlotRange -> Automatic -- automatic y range for the Kaplan--Yorke panel, computed from all D_KY values over the entire parameter interval and enlarged about the midpoint by PlotRangeFactor. An explicit range overrides the automatic rule.
  LyapunovSumPlotRange -> Automatic -- automatic y range for the Lyapunov-sum panel, computed from all SigmaLambda values over the entire parameter interval and enlarged about the midpoint by PlotRangeFactor. An explicit range overrides the automatic rule.
  ImageExport -> True -- automatically exports each displayed panel separately as PDF: PlotLyapunovDiagram_spectrum_..., PlotLyapunovDiagram_KY_..., and PlotLyapunovDiagram_DIV_.... The most recent Lyapunov-diagram data directory is used when available.\n  PlotRangeFactor -> 1.5 -- controls the automatic y-range enlargement for all three quantities: the Lyapunov spectrum, D_KY, and SigmaLambda. For nonconstant values y, let ymin = Min[y], ymax = Max[y], c = (ymin+ymax)/2, and r = (ymax-ymin)/2. Then the automatic range is {c-PlotRangeFactor r, c+PlotRangeFactor r}. The lambda_i extrema are taken over all exponents and all parameter values. The D_KY and SigmaLambda extrema are taken over their complete columns over the entire parameter interval. For constant data, a small symmetric nonzero margin around the constant value is used.
  Joined -> True -- whether successive points are joined by lines.
  Frame -> True -- whether a frame is drawn.
  Axes -> False -- whether ordinary axes are drawn.
  AspectRatio -> 0.7 -- aspect ratio of the graphic.
  FrameLabel -> Automatic -- labels of the plot frame.
  FrameStyle -> Directive[ Black, FontFamily -> \"Times New Roman\", FontSize -> 14, Thickness[0.0025] ] -- graphical style of the frame.
  BaseStyle -> { FontFamily -> \"Times New Roman\", FontSize -> 14 } -- base style used by the graphic.
  LabelStyle -> Black -- style used for labels.
  ImageSize -> 400 -- overall image size.
  PlotRange -> Automatic -- plotting range of the main Lyapunov-spectrum panel. With Automatic, the x range spans the complete parameter interval and the y range is obtained from all lambda_i values over that interval using PlotRangeFactor. An explicit PlotRange overrides this automatic range.
  PlotStyle -> Automatic -- style used for plotted curves.
  PlotLegends -> Automatic -- controls display of the plot legend.";

MaxLyapunovExponent::usage =
"MaxLyapunovExponent[eqns, vars, initConds] computes the largest Lyapunov exponent for one trajectory of a continuous dynamical system.

Input:
  eqns -- list of differential equations.
  vars -- list of dynamical variables.
  initConds -- initial conditions given as rules.

Output:
  lambda1
where lambda1 is the first exponent of the decreasingly sorted Lyapunov spectrum.

Options:
  LyapunovSteps -> 3000 -- number of Lyapunov accumulation steps.
  ReorthonormalizationTime -> 1 -- integration time between successive reorthonormalizations.
  TransientTime -> 0 -- initial transient integration time discarded before Lyapunov accumulation.
  TransientSteps -> 0 -- number of initial reorthonormalization steps discarded as transient.
  ReturnConvergence -> False -- whether convergence data are returned together with the final spectrum.
  ShowPlot -> False -- whether a convergence plot is displayed.
  PlotExponents -> Automatic -- selects the Lyapunov exponents shown in the convergence plot.
  PlotOpts -> {} -- additional options passed to the convergence plot.
  ExponentColors -> Automatic -- sets the colors used for individual Lyapunov exponents.
  LyapunovLegendPosition -> {0.55, 1} -- sets the position of the Lyapunov-exponent legend.
  SortSpectrum -> True -- whether the final Lyapunov spectrum is sorted.
  WorkingPrecision -> MachinePrecision -- working precision used by the numerical integration.
  AccuracyGoal -> Automatic -- accuracy goal used by NDSolve.
  PrecisionGoal -> Automatic -- precision goal used by NDSolve.
  MaxStepSize -> Automatic -- maximum integration step size used by NDSolve.
  NDSolveMethod -> Automatic -- numerical integration method passed to NDSolve.";

ComputeLyapunovMap::usage =
"ComputeLyapunovMap[eqns, vars, initConds, {q1,q1min,q1max,q1step}, {q2,q2min,q2max,q2step}] computes a two-dimensional Lyapunov map.

The scanned quantities q1 and q2 may be system parameters or dynamical variables. If q1 or q2 belongs to vars, it is interpreted as a scanned initial condition; otherwise it is interpreted as a scanned parameter.

Input:
  eqns -- list of differential equations.
  vars -- list of dynamical variables.
  initConds -- fixed initial conditions for variables that are not scanned.
  {q1,q1min,q1max,q1step} -- first scan specification.
  {q2,q2min,q2max,q2step} -- second scan specification.

Output:
  one row for each grid point:
  {q1, q2, lambda_k, SigmaLambda}

where:
  q1, q2 -- values of the scanned quantities,
  lambda_k -- Lyapunov exponent selected by MapExponent -> k,
  SigmaLambda = lambda1 + ... + lambdan -- signed sum of the complete Lyapunov spectrum.

The resulting four-column data can be passed directly to PlotLyapunovMap.

Options:
  LyapunovSteps -> 3000 -- number of Lyapunov accumulation steps.
  ReorthonormalizationTime -> 1 -- integration time between successive reorthonormalizations.
  TransientTime -> 0 -- initial transient integration time discarded before Lyapunov accumulation.
  TransientSteps -> 0 -- number of initial reorthonormalization steps discarded as transient.
  ReturnConvergence -> False -- whether convergence data are returned together with the final spectrum.
  ShowPlot -> False -- whether a convergence plot is displayed.
  PlotExponents -> Automatic -- selects the Lyapunov exponents shown in the convergence plot.
  PlotOpts -> {} -- additional options passed to convergence plots generated when ShowPlot -> True.
  PlotRangeFactor -> 1.5 -- inherited from ComputeLyapunovSpectrum; controls the automatic y range of such convergence plots from the final Lyapunov spectrum at each computed point.
  ExponentColors -> Automatic -- sets the colors used for individual Lyapunov exponents.
  LyapunovLegendPosition -> {0.55, 1} -- sets the position of the Lyapunov-exponent legend.
  SortSpectrum -> True -- whether the final Lyapunov spectrum is sorted.
  WorkingPrecision -> MachinePrecision -- working precision used by the numerical integration.
  AccuracyGoal -> Automatic -- accuracy goal used by NDSolve.
  PrecisionGoal -> Automatic -- precision goal used by NDSolve.
  MaxStepSize -> Automatic -- maximum integration step size used by NDSolve.
  NDSolveMethod -> Automatic -- numerical integration method passed to NDSolve.
  ImageExport -> True -- automatically exports a PDF map to the same Lyapunov_Map_data timestamped directory used for exported .dat data. The file name identifies the selected Lyapunov exponent.\n  MapExponent -> 1 -- index of the Lyapunov exponent stored as the map quantity.
  Parallelization -> False -- whether independent calculations are evaluated in parallel.
  ExportData -> False -- whether the computed numerical data are exported.\nWorking image export:\n  When ImageExport is enabled, automatically generated preview PDFs use the prefix Working_ to distinguish them from final figures exported later with the Plot... functions.";


ComputeLIT::usage =
"ComputeLIT[eqns, vars, initGrid, {p1,p1min,p1max,p1step}, {p2,p2min,p2max,p2step}, fixedRules] performs the Lyapunov Integrability Test on a two-dimensional parameter grid and an ensemble of initial conditions.

For each parameter pair (p1,p2), ComputeLIT computes a complete Lyapunov spectrum for every initial condition in initGrid. The exponent selected by MapExponent is used for the chaos statistics, while the complete spectrum is used to calculate the signed Lyapunov sum.

Input:
  eqns -- list of differential equations.
  vars -- list of dynamical variables.
  initGrid -- list of initial conditions, each given as a list of rules.
  {p1,p1min,p1max,p1step} -- first parameter scan.
  {p2,p2min,p2max,p2step} -- second parameter scan.
  fixedRules -- optional rules fixing the remaining parameters.

Output:
  one row for each parameter pair:
  {p1, p2, lambdaMax, Pchaos, Nchaotic, Nvalid, maxAbsSigma, SigmaMin, SigmaMax, SigmaMean, Pcontracting}

where:
  p1, p2 -- parameter values,
  lambdaMax -- maximum value of the Lyapunov exponent selected by MapExponent over all valid initial conditions,
  Pchaos -- percentage of valid initial conditions for which the selected exponent is greater than ChaosThreshold,
  Nchaotic -- number of chaotic initial conditions,
  Nvalid -- number of initial conditions with a valid selected Lyapunov exponent,
  maxAbsSigma -- maximum of |SigmaLambda| over valid complete spectra,
  SigmaMin -- minimum signed Lyapunov sum,
  SigmaMax -- maximum signed Lyapunov sum,
  SigmaMean -- mean signed Lyapunov sum,
  Pcontracting -- percentage of valid complete spectra with SigmaLambda < 0,
  SigmaLambda = lambda1 + ... + lambdan.

The resulting eleven-column data can be passed directly to PlotLITMap.

Options:
  LyapunovSteps -> 3000 -- number of Lyapunov accumulation steps.
  ReorthonormalizationTime -> 1 -- integration time between successive reorthonormalizations.
  TransientTime -> 0 -- initial transient integration time discarded before Lyapunov accumulation.
  TransientSteps -> 0 -- number of initial reorthonormalization steps discarded as transient.
  ReturnConvergence -> False -- whether convergence data are returned together with the final spectrum.
  ShowPlot -> False -- whether a convergence plot is displayed.
  PlotExponents -> Automatic -- selects the Lyapunov exponents shown in the convergence plot.
  PlotOpts -> {} -- additional options passed to convergence plots generated when ShowPlot -> True.
  PlotRangeFactor -> 1.5 -- inherited from ComputeLyapunovSpectrum; controls the automatic y range of such convergence plots from the final Lyapunov spectrum at each computed point.
  ExponentColors -> Automatic -- sets the colors used for individual Lyapunov exponents.
  LyapunovLegendPosition -> {0.55, 1} -- sets the position of the Lyapunov-exponent legend.
  SortSpectrum -> True -- whether the final Lyapunov spectrum is sorted.
  WorkingPrecision -> MachinePrecision -- working precision used by the numerical integration.
  AccuracyGoal -> Automatic -- accuracy goal used by NDSolve.
  PrecisionGoal -> Automatic -- precision goal used by NDSolve.
  MaxStepSize -> Automatic -- maximum integration step size used by NDSolve.
  NDSolveMethod -> Automatic -- numerical integration method passed to NDSolve.
  MapExponent -> 1 -- index of the Lyapunov exponent stored as the map quantity.
  Parallelization -> True -- whether independent calculations are evaluated in parallel.
  ChaosThreshold -> 0.008 -- threshold of the largest Lyapunov exponent used to classify a trajectory as chaotic.
  ProgressPrint -> True -- whether textual progress information is printed.
  ShowStatusBar -> True -- whether a status/progress bar is displayed.
  ExportData -> True -- whether LIT data are exported. During the scan, each completed parameter point is saved immediately to a temporary .dat file; after the full scan, the temporary files are merged into the final combined .dat file and then removed.
  LITTemporaryDirectory -> Automatic -- directory used for temporary LIT files.
  LITTemporaryPrefix -> Automatic -- prefix used for temporary LIT file names.
  LITCombinedFileName -> Automatic -- file name used for the combined LIT output.\nWorking image export:\n  When ImageExport is enabled, automatically generated preview PDFs use the prefix Working_ to distinguish them from final figures exported later with the Plot... functions.";

InitializeLITParallel::usage =
"InitializeLITParallel[pkgPath] closes existing parallel kernels, launches up to $ProcessorCount kernels, loads the LIT package from pkgPath on the main kernel and all parallel kernels, and returns an association with ProcessorCount and KernelCount.";

PlotLyapunovMap::usage =
"PlotLyapunovMap[...] visualizes Lyapunov-map data as a colored two-dimensional map.

Options:\n  ImageExport -> True -- automatically exports the map as PDF. The file name identifies lambda_1 or DIV according to DataColumns and includes a timestamp. The most recent Lyapunov-map data directory is used when available.\n  LyapunovThreshold -> 0.008 -- threshold below which Lyapunov-exponent values are treated as numerically non-chaotic.
  LyapunovFloor -> 0.001 -- displayed floor value for Lyapunov-exponent values at or below the threshold.
  SumFloor -> 0.001 -- symmetric zero band for the sum of Lyapunov exponents.
  ScalingFunction -> \"Power\" -- color scaling transformation; available choices are \"Power\" and \"Log\".
  ScalingFactor -> 1 -- positive exponent used by the selected color scaling.
  ColorScheme -> \"DarkRainbow\" -- Mathematica ColorData color scheme.
  ColorReverse -> False -- whether the direction of the color scheme is reversed.
  SquareSizeFactor -> 1.3 -- size of map cells relative to the grid spacing.
  SquareEdges -> True -- whether map-cell edges are drawn.
  SquareEdgeThickness -> 0.001 -- thickness of map-cell edges.
  SquareEdgeOpacity -> 0 -- opacity of map-cell edges.
  SquareEdgeColor -> Black -- color of map-cell edges.
  Contours -> False -- whether contour lines are drawn.
  ContourLevel -> Automatic -- contour level or levels; Automatic chooses a quantity-dependent default.
  ContourStyle -> Directive[Black, Thickness[0.002], Opacity[1]] -- graphical style of contour lines.
  InterpolationOrder -> 1 -- interpolation order used to construct contour lines.
  Frame -> True -- whether a frame is drawn.
  Axes -> False -- whether ordinary axes are drawn.
  FrameLabel -> Automatic -- labels of the plot frame.
  FrameTicks -> Automatic -- frame ticks; explicit Mathematica tick specifications are also accepted.
  FrameStyle -> Directive[ Black, FontFamily -> \"Times New Roman\", FontSize -> 13, Thickness[0.0025] ] -- graphical style of the frame.
  BaseStyle -> { FontFamily -> \"Times New Roman\", FontSize -> 13 } -- base style used by the graphic.
  LabelStyle -> Black -- style used for labels.
  AspectRatio -> 1 -- aspect ratio of the graphic.
  ImageSize -> 300 -- overall image size.
  ImagePadding -> {{40, 0}, {40, 10}} -- padding around the graphic.
  PlotRange -> Automatic -- displayed plotting range.
  PlotLegends -> True -- controls display of the plot legend.
  LegendLabel -> Automatic -- label of the color legend.
  LegendLabelFontSize -> 15 -- font size of the legend label.
  LegendTicksFontSize -> 11 -- font size of legend tick labels.
  LegendTicksNumber -> 5 -- number of intervals used for legend ticks.
  LegendRow -> False -- whether the color legend is horizontal above the map rather than vertical on the right.
  DataColumns -> {1, 2, 3} -- two coordinate columns and scalar-value column to be plotted.
  CenterZero -> Automatic -- whether the scalar color range is centered symmetrically at zero.
  ValueRange -> Automatic -- scalar range used for color scaling.";

PlotLITMap::usage =
"PlotLITMap[...] visualizes LIT data as a colored two-dimensional map.

Options:\n  ImageExport -> True -- automatically exports the map as PDF. The file name identifies the LIT quantity selected by DataColumns and includes a timestamp. The same timestamped LIT data directory as the final ComputeLIT .dat file is used when available.\n  LyapunovThreshold -> 0.008 -- threshold below which Lyapunov-exponent values are treated as numerically non-chaotic.
  LyapunovFloor -> 0.001 -- displayed floor value for Lyapunov-exponent values at or below the threshold.
  SumFloor -> 0.001 -- symmetric zero band for the sum of Lyapunov exponents.
  ScalingFunction -> \"Power\" -- color scaling transformation; available choices are \"Power\" and \"Log\".
  ScalingFactor -> 1 -- positive exponent used by the selected color scaling.
  ColorScheme -> \"DarkRainbow\" -- Mathematica ColorData color scheme.
  ColorReverse -> False -- whether the direction of the color scheme is reversed.
  SquareSizeFactor -> 1 -- size of map cells relative to the grid spacing.
  SquareEdges -> True -- whether map-cell edges are drawn.
  SquareEdgeThickness -> 0.0015 -- thickness of map-cell edges.
  SquareEdgeOpacity -> 0.6 -- opacity of map-cell edges.
  SquareEdgeColor -> Black -- color of map-cell edges.
  Contours -> False -- whether contour lines are drawn.
  ContourLevel -> Automatic -- contour level or levels; Automatic chooses a quantity-dependent default.
  ContourStyle -> Directive[Black, Thickness[0.002], Opacity[1]] -- graphical style of contour lines.
  InterpolationOrder -> 1 -- interpolation order used to construct contour lines.
  Frame -> True -- whether a frame is drawn.
  Axes -> False -- whether ordinary axes are drawn.
  FrameLabel -> Automatic -- labels of the plot frame.
  FrameTicks -> Automatic -- frame ticks; explicit Mathematica tick specifications are also accepted.
  FrameStyle -> Directive[ Black, FontFamily -> \"Times New Roman\", FontSize -> 13, Thickness[0.0025] ] -- graphical style of the frame.
  BaseStyle -> { FontFamily -> \"Times New Roman\", FontSize -> 13 } -- base style used by the graphic.
  LabelStyle -> Black -- style used for labels.
  AspectRatio -> 1 -- aspect ratio of the graphic.
  ImageSize -> 300 -- overall image size.
  ImagePadding -> {{40, 0}, {40, 10}} -- padding around the graphic.
  PlotRange -> Automatic -- displayed plotting range.
  PlotLegends -> True -- controls display of the plot legend.
  LegendLabel -> Automatic -- label of the color legend.
  LegendLabelFontSize -> 15 -- font size of the legend label.
  LegendTicksFontSize -> 11 -- font size of legend tick labels.
  LegendTicksNumber -> 5 -- number of intervals used for legend ticks.
  LegendRow -> False -- whether the color legend is horizontal above the map rather than vertical on the right.
  DataColumns -> {1, 2, 3} -- two coordinate columns and scalar-value column to be plotted.
  CenterZero -> Automatic -- whether the scalar color range is centered symmetrically at zero.
  ValueRange -> Automatic -- scalar range used for color scaling.";

ShowKaplanYorkeDimension::usage =
"ShowKaplanYorkeDimension is an option for PlotLyapunovDiagram that specifies whether the Kaplan--Yorke dimension D_KY is displayed in an additional panel. The default is False.";

ShowLyapunovSum::usage =
"ShowLyapunovSum is an option for PlotLyapunovDiagram that specifies whether the signed sum of all Lyapunov exponents, SigmaLambda = lambda1 + ... + lambdan, is displayed in an additional panel. The default is False.";

ImageExport::usage =
"ImageExport is an option controlling PDF image export. The default is True. Set ImageExport -> False to disable PDF export. Exported PDFs use ImageResolution -> 100 internally. Images generated automatically by ComputeLyapunovSpectrum, ComputeLyapunovDiagram, ComputeLyapunovMap, and ComputeLIT are working previews and their filenames begin with Working_. Images exported later from PlotLyapunovDiagram, PlotLyapunovMap, and PlotLITMap do not use the Working_ prefix and are intended for user-customized final figures.";

PlotRangeFactor::usage =
"PlotRangeFactor is an option for ComputeLyapunovSpectrum and PlotLyapunovDiagram. The default is 1.5.

For ComputeLyapunovSpectrum, the automatic convergence-plot range is based only on the final Lyapunov spectrum:
  {q Min[lambda_i(Tfinal)], q Max[lambda_i(Tfinal)]},
where q = PlotRangeFactor. Thus q -> 1.5 reproduces the default final-point rule.

For PlotLyapunovDiagram, q enlarges the min-max interval about its midpoint. For nonconstant data, with ymin = Min[y], ymax = Max[y], c = (ymin+ymax)/2, and r = (ymax-ymin)/2, the automatic y range is
  {c-q r, c+q r}.
For the Lyapunov-spectrum panel, Min and Max are taken over all lambda_i values and all parameter values. For the Kaplan--Yorke and Lyapunov-sum panels, they are taken over all D_KY and SigmaLambda values, respectively, over the entire parameter interval. Constant data receive a small symmetric nonzero margin.";

KaplanYorkePlotRange::usage =
"KaplanYorkePlotRange is an option for PlotLyapunovDiagram. The default is Automatic. With Automatic, the y range is determined from all D_KY values over the entire parameter interval and enlarged about the midpoint of their min-max interval by PlotRangeFactor. An explicit PlotRange specification overrides the automatic range.";

LyapunovSumPlotRange::usage =
"LyapunovSumPlotRange is an option for PlotLyapunovDiagram. The default is Automatic. With Automatic, the y range is determined from all SigmaLambda values over the entire parameter interval and enlarged about the midpoint of their min-max interval by PlotRangeFactor. An explicit PlotRange specification overrides the automatic range.";

ExportData::usage =
"ExportData -> True or False controls numerical data export. For ComputeLyapunovDiagram and ComputeLyapunovMap, True exports the computed data in Mathematica \"Table\" format as a .dat file. For ComputeLIT, the default is True: every completed parameter point is first saved as a temporary .dat file, protecting partial results during long scans; after all parameter points have been computed, these files are merged into one final combined .dat file and the temporary files are automatically deleted. The final LIT file remains in the timestamped LIT_data directory.";

LyapunovSteps::usage =
"LyapunovSteps -> n is an option of ComputeLyapunovSpectrum, MaxLyapunovExponent, \
ComputeLyapunovMap and ComputeLIT. It specifies the number \
of reorthonormalization steps used to estimate the Lyapunov exponents. Larger \
values usually improve convergence but increase computation time.";

ReorthonormalizationTime::usage =
"ReorthonormalizationTime -> dt is an option of ComputeLyapunovSpectrum, \
MaxLyapunovExponent, ComputeLyapunovMap and ComputeLIT. \
It specifies the integration time between two successive Gram-Schmidt \
reorthonormalizations.";

TransientTime::usage =
"TransientTime -> Ttr is an option of ComputeLyapunovSpectrum, MaxLyapunovExponent, \
ComputeLyapunovMap and ComputeLIT. It specifies an optional \
Sandri-style transient integration performed before the Lyapunov calculation. \
During this transient only the original dynamical system is integrated. After time \
Ttr the resulting state is used as the new initial condition and the tangent basis is \
initialized to IdentityMatrix[dim]. The transient time is not included in the \
Lyapunov averaging interval. The default is TransientTime -> 0.";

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

ExponentColors::usage =
"ExponentColors -> Automatic or {c1,c2,...} specifies the colors of the \
Lyapunov-exponent convergence curves. The same colors are used in the legend.";

LyapunovLegendPosition::usage =
"LyapunovLegendPosition -> {x,y} specifies the position of the Lyapunov-exponent \
legend. The default is {0.55,1}.";

SortSpectrum::usage =
"SortSpectrum -> True is an option specifying whether the final Lyapunov spectrum \
is sorted in decreasing order. The default is True. If set to False, the exponents \
are returned in the order induced by the tangent-vector evolution.";

NDSolveMethod::usage =
"NDSolveMethod -> method is an option passed to NDSolveValue through Method -> method. \
Use it to choose a specific numerical integration method, for example \
NDSolveMethod -> \"ExplicitRungeKutta\". The default is Automatic.";

MapExponent::usage =
"MapExponent -> i is an option of ComputeLyapunovMap and \
ComputeLIT. It specifies which Lyapunov exponent is returned or used in the map. \
The default is MapExponent -> 1, corresponding to the largest Lyapunov exponent.";

Parallelization::usage =
"Parallelization -> True or False is an option of ComputeLyapunovMap, \
ComputeLIT. It specifies whether the relevant scan is \
parallelized. For ComputeLyapunovMap the parameter grid is parallelized; for \
ComputeLIT the initial-condition computations are \
parallelized.";

ChaosThreshold::usage =
"ChaosThreshold -> lambda0 is an option of ComputeLIT.\
\
For each valid initial condition, the selected exponent determined by MapExponent is classified as chaotic when\
  lambda_MapExponent > lambda0.\
\
The resulting count and percentage are stored in columns 5 (ChaoticIC) and 4 (ChaosPercent), respectively. The default is 0.008.\
\
ChaosThreshold is a numerical diagnostic threshold, not a theorem-level criterion. It should be chosen consistently with integration time, convergence of finite-time exponents and numerical accuracy.";

ProgressPrint::usage =
"ProgressPrint -> True or False is an option of ComputeLIT. If True, text status \
information is printed during the parameter scan, including the current parameter \
values, Lmax, chaos percentage, number of chaotic and valid initial conditions, \
the maximum absolute sum of Lyapunov exponents, the minimum and maximum signed \
sum of the Lyapunov spectrum over the initial-condition grid, and computation time \
for the current parameter pair.";

ShowStatusBar::usage =
"ShowStatusBar -> True or False is an option of ComputeLIT. If True, a dynamic \
status bar is displayed during the parameter scan. It shows the number of completed \
parameter points, current parameter values, current Lmax, chaos percentage, number \
of chaotic and valid initial conditions, the maximum absolute sum of Lyapunov exponents, \
the minimum, maximum and mean signed sum of the Lyapunov spectrum, the percentage of \
contracting initial conditions, and the time for the last parameter point.";

LITTemporaryDirectory::usage =
"LITTemporaryDirectory -> Automatic or dir is an option of ComputeLIT specifying \
where temporary files and the final combined output file are written. Temporary files are deleted after a successful merge. Automatic creates a dated \
directory, for example LIT_data_2026_06_30_17_30_00, in the notebook directory.";

LITTemporaryPrefix::usage =
"LITTemporaryPrefix -> Automatic or \"prefix\" is an option of ComputeLIT specifying \
the prefix used for temporary and combined output files. Automatic uses the \
notebook name and current date.";

LITCombinedFileName::usage =
"LITCombinedFileName -> Automatic or \"file.dat\" is an option of ComputeLIT \
specifying the name of the final combined output file. Automatic creates a name \
from the LITTemporaryPrefix, usually ending with _combined.dat.";


CenterZero::usage =
"CenterZero is an option of PlotLITMap and PlotLyapunovMap.\
\
  CenterZero -> True\
    uses a color range symmetric about zero: {-M,M}, where M is the largest absolute endpoint.\
  CenterZero -> False\
    uses the actual scalar data range.\
  CenterZero -> Automatic\
    centers ComputeLIT column 10 (SumLambdaMean) and the signed Sigma column of ComputeLyapunovMap; other columns use their natural range.\
\
Recommended:\
  column 8 SumLambdaMin   -> False\
  column 9 SumLambdaMax   -> False\
  column 10 SumLambdaMean -> True\
  column 11 ContractingPercent -> False";

ValueRange::usage =
"ValueRange is an option of PlotLITMap and PlotLyapunovMap specifying the scalar interval used for color scaling.\
\
  ValueRange -> Automatic\
    uses the data range, except for ComputeLIT columns 4 (ChaosPercent) and 11 (ContractingPercent), for which {0,100} is used.\
  ValueRange -> {vmin,vmax}\
    forces an explicit color interval.\
\
Examples:\
  ValueRange -> {0,100}      for percentages\
  ValueRange -> {0,0.003}    for a nonnegative contraction diagnostic\
  ValueRange -> {-0.003,0.003} for a signed quantity when a prescribed symmetric range is desired.";

DataColumns::usage =
"DataColumns -> {i,j,k} selects the horizontal coordinate, vertical coordinate and plotted value.

For PlotLyapunovMap, the current ComputeLyapunovMap output is
  {q1,q2,lambda,Sigma},
so
  DataColumns -> {1,2,3} plots lambda,
  DataColumns -> {1,2,4} plots Sigma = Sum_i lambda_i.

For PlotLITMap, ComputeLIT has 11 columns:
  {1,2,3}   -> {p1,p2,Lmax}
  {1,2,4}   -> ChaosPercent
  {1,2,5}   -> ChaoticIC
  {1,2,6}   -> ValidIC
  {1,2,7}   -> MaxDivError = max Abs[Sum lambda_i]
  {1,2,8}   -> SumLambdaMin
  {1,2,9}   -> SumLambdaMax
  {1,2,10}  -> SumLambdaMean
  {1,2,11}  -> ContractingPercent.";

LyapunovThreshold::usage =
"LyapunovThreshold -> value is an option used in Lyapunov-map visualization. \
Values smaller than or equal to this threshold are replaced by LyapunovFloor before \
color scaling. This is used to emphasize the contrast between nearly regular and \
chaotic regions.";

LyapunovFloor::usage =
"LyapunovFloor -> value is an option used in Lyapunov-map visualization. It is the \
small positive value assigned to Lyapunov exponents below LyapunovThreshold before \
the nonlinear power-law color scaling is applied.";



SumFloor::usage =
"SumFloor -> eps is an option of PlotLyapunovMap for signed Lyapunov-sum maps obtained from ComputeLyapunovMap, e.g. DataColumns -> {1,2,4} for the current four-column output.\
\
Values satisfying Abs[Sum lambda_i] <= eps are treated as numerically zero. This is a finite-time tolerance analogous in purpose to LyapunovFloor, but it is applied symmetrically around zero and only to the signed sum diagnostic.\
\
The default is SumFloor -> 0.001.\
\
With Contours -> True, ContourLevel -> Automatic or ContourLevel -> 0 draws the two boundaries\
  Sum lambda_i = -SumFloor  and  Sum lambda_i = +SumFloor.\
Set SumFloor -> 0 to recover an exact zero contour.";

ScalingFunction::usage =
"ScalingFunction -> \"Power\" or \"Log\" is an option of PlotLITMap, \
PlotLITMap and PlotScalarMap controlling the color scaling.

  \"Power\":
    s = ((v-vmin)/(vmax-vmin))^p

  \"Log\":
    s = (Log[v/vmin]/Log[vmax/vmin])^p

where p is specified by ScalingFactor. The default is ScalingFunction -> \"Power\". \
With ScalingFactor -> 1, the default Power scaling is linear. Log scaling requires \
a strictly positive displayed value range.";

ScalingFactor::usage =
"ScalingFactor -> p is an option of PlotLyapunovMap, PlotLITMap and PlotScalarMap. \
It is the exponent used by ScalingFunction:

  Power: s = ((v-vmin)/(vmax-vmin))^p
  Log:   s = (Log[v/vmin]/Log[vmax/vmin])^p

The default is ScalingFactor -> 1. Therefore the default combination \
ScalingFunction -> \"Power\", ScalingFactor -> 1 gives linear color scaling. \
The option changes only the visualization and does not modify the numerical data.";

ColorScheme::usage =
"ColorScheme -> scheme is an option specifying the Mathematica ColorData color \
scheme used in Lyapunov and LIT maps. Examples include \"DarkRainbow\", \
\"Rainbow\", \"TemperatureMap\" and other ColorData schemes.";

ColorReverse::usage =
"ColorReverse -> True or False is an option of PlotLyapunovMap and PlotLITMap.\
\
  False\
    uses the selected ColorData scheme in its standard orientation.\
  True\
    reverses the selected ColorData scheme. The reversal is applied consistently\
    to the map and its color legend, while numerical legend values remain ordered\
    from the minimum at the bottom to the maximum at the top.\
\
The default is ColorReverse -> False.";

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
of ticks in the color legend. For nonlinearly scaled Lyapunov maps, tick positions \
are placed consistently with the nonlinear power-law color transformation.";

LegendLabelFontSize::usage =
"LegendLabelFontSize -> size is a visualization option specifying the font size of \
the legend label. The option is used for both vertical and horizontal legends.";

LegendTicksFontSize::usage =
"LegendTicksFontSize -> size is a visualization option specifying the font size of \
the numerical tick labels in the legend. The option is used for both vertical and \
horizontal legends.";

LegendRow::usage =
"LegendRow -> False places the color legend vertically on the right. \
LegendRow -> True places a horizontal color legend above the map; its color bar \
spans the same width as the plotted frame.";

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

Unprotect[LITInfo];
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
     {Style["ComputeLyapunovDiagram[eqns, vars, initConds, pspec, fixedRules]", Bold],
      "computes the complete Lyapunov spectrum along a one-parameter scan."},
     {Style["MaxLyapunovExponent[eqns, vars, initConds]", Bold],
      "computes only the largest Lyapunov exponent."},
     {Style["ComputeLyapunovMap[eqns, vars, initConds, pspec1, pspec2]", Bold],
      "computes a two-parameter Lyapunov map for one fixed initial condition."},
     {Style["ComputeLyapunovMap[eqns, vars, initGrid, paramRules]", Bold],
      "computes a Lyapunov map over a grid of initial conditions and returns the selected exponent together with the sum of the full Lyapunov spectrum."},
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
     {Style["PlotLyapunovDiagram[data]", Bold],
      "plots all Lyapunov exponents along a one-parameter scan."},
     {Style["PlotLyapunovMap[data]", Bold],
      "plots maps returned by ComputeLyapunovMap, including the selected exponent and the signed sum of the spectrum."},
     {Style["PlotLITMap[data]", Bold],
      "plots diagnostic maps returned by ComputeLIT."}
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
     {Style["TransientTime", Bold],
      "state-only transient integration time before the tangent basis is initialized."},
     {Style["Parallelization", Bold],
      "enables or disables parallel computation."},
     {Style["ChaosThreshold", Bold],
      "threshold used by ComputeLIT to count chaotic initial conditions."},
     {Style["ProgressPrint", Bold],
      "prints text progress information during ComputeLIT."},
     {Style["ShowStatusBar", Bold],
      "shows a dynamic status bar during ComputeLIT."},
     {Style["ExportData", Bold],
      "exports LIT data; during ComputeLIT, temporary point files are merged at completion and then removed."},
     {Style["DataColumns", Bold],
      "chooses which data columns are plotted."},
     {Style["SumFloor", Bold],
      "finite-time zero tolerance for signed sums of Lyapunov exponents."},
     {Style["ScalingFactor", Bold],
      "controls the nonlinear power-law color scaling."},
     {Style["ColorReverse", Bold],
      "reverses the selected color scheme in both the map and legend."},
     {Style["CenterZero", Bold],
      "uses a symmetric color range for signed scalar data."}
    },
    Alignment -> Left,
    Spacings -> {2, 0.8}
   ],
   "",
   "Use ?functionName or ?optionName for detailed documentation, for example ?ComputeLIT, ?PlotLITMap, ?DataColumns or ?ScalingFactor."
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
    "Main functions: ComputeLyapunovSpectrum, ComputeLyapunovDiagram, MaxLyapunovExponent, ComputeLyapunovMap, ComputeLIT, PlotLyapunovDiagram, PlotLyapunovMap, PlotLITMap.",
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
 ComputeLyapunovDiagram,
 MaxLyapunovExponent,
 ComputeLyapunovMap,
 ComputeLIT,
 InitializeLITParallel,
 LyapunovSteps,
 ReorthonormalizationTime,
 TransientTime,
 TransientSteps,
 ReturnConvergence,
 ShowPlot,
 PlotExponents,
 PlotOpts,
 ExponentColors,
 LyapunovLegendPosition,
 SortSpectrum,
 NDSolveMethod,
 MapExponent,
 Parallelization,
 ChaosThreshold,
 ProgressPrint,
 ShowStatusBar,
 LITTemporaryDirectory,
 LITTemporaryPrefix,
 LITCombinedFileName,
 PlotLyapunovDiagram,
 PlotLyapunovMap,
 PlotLITMap,
 PlotScalarMap,
 DataColumns,
 LyapunovThreshold,
 LyapunovFloor,
 SumFloor,
 ScalingFunction,
 ScalingFactor,
 ColorScheme,
 ColorReverse,
 SquareSizeFactor,
 SquareEdges,
 SquareEdgeThickness,
 SquareEdgeOpacity,
 SquareEdgeColor,
 ContourLevel,
 LegendTicksNumber,
 LegendRow,
 LegendPosition,
 LegendMarkerSize,
 LegendLabelFontSize,
 LegendTicksFontSize,
 CenterZero,
 ValueRange,
 $LITPrintBanner
];

EndPackage[];
