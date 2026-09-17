(* ::Package:: *)

(* ::Package:: *)
(**)


Unprotect[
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
 PlotRangeFactor,
 ImageExport,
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
 ExportData
];

InitializeLITParallel[pkgPath_String] :=
 Module[{},
  
  CloseKernels[];
  LaunchKernels[$ProcessorCount];
  
  Get[pkgPath];
  
  ParallelEvaluate[
   Get[pkgPath]
  ];
  
  <|
   "ProcessorCount" -> $ProcessorCount,
   "KernelCount" -> $KernelCount
  |>
 ];

Options[ComputeLyapunovSpectrum] = {
   LyapunovSteps -> 3000,
   ReorthonormalizationTime -> 1,
   TransientTime -> 0,
   TransientSteps -> 0,
   ReturnConvergence -> False,
   ShowPlot -> False,
   PlotExponents -> Automatic,
   PlotOpts -> {},
   PlotRangeFactor -> 1.5,
   ImageExport -> True,
   ExponentColors -> Automatic,
   LyapunovLegendPosition -> {0.55, 1},
   SortSpectrum -> True,
   WorkingPrecision -> MachinePrecision,
   AccuracyGoal -> Automatic,
   PrecisionGoal -> Automatic,
   MaxStepSize -> Automatic,
   NDSolveMethod -> Automatic
};

Options[ComputeLyapunovDiagram] =
 Join[
  DeleteCases[Options[ComputeLyapunovSpectrum], ImageExport -> _],
  {
   Parallelization -> False,
   ExportData -> False
  }
 ];

Options[ComputeLyapunovMap] =
 Join[
  DeleteCases[Options[ComputeLyapunovSpectrum], ImageExport -> _],
  {
   MapExponent -> 1,
   Parallelization -> False,
   ExportData -> False
  }
 ];


imageDateString[] :=
 DateString[{"Day", "_", "Month", "_", "Year", "_", "Hour", "_", "Minute", "_", "Second"}];

validImageExportOptionQ[x_] :=
 MatchQ[x, True | False];

imageExportEnabledQ[x_] :=
 TrueQ[x];

exportPDFImage[graphic_, dir_, prefix_, imageExport_] :=
 Module[{file},
  If[! imageExportEnabledQ[imageExport], Return[None]];
  If[! DirectoryQ[dir],
   CreateDirectory[dir, CreateIntermediateDirectories -> True]
  ];
  file = FileNameJoin[{dir, prefix <> "_" <> imageDateString[] <> ".pdf"}];
  Export[file, graphic, "PDF", ImageResolution -> 100];
  Print["Image exported as PDF to: ", file];
  file
 ];

Options[ComputeLIT] =
 Join[
  DeleteCases[Options[ComputeLyapunovSpectrum], ImageExport -> _],
  {
   MapExponent -> 1,
   Parallelization -> True,
   ChaosThreshold -> 0.008,
   ProgressPrint -> True,
   ShowStatusBar -> True,
   ExportData -> True,
   LITTemporaryDirectory -> Automatic,
   LITTemporaryPrefix -> Automatic,
   LITCombinedFileName -> Automatic
  }
 ];

validNumberQ[x_] :=
 NumericQ[x] &&
  FreeQ[x, Complex | Indeterminate | DirectedInfinity];

validVectorQ[v_] :=
 VectorQ[v, validNumberQ];

validMatrixQ[m_] :=
 MatrixQ[m, validNumberQ];

validLyapunovValueQ[x_] :=
 NumericQ[x] &&
  x =!= Infinity &&
  x =!= -Infinity &&
  x =!= Indeterminate &&
  FreeQ[x, Complex | DirectedInfinity] &&
  Abs[x] < 10^10;

gramSchmidtRows[w_?MatrixQ] :=
 Module[
  {v = ConstantArray[0, Length[w]]},
  
  Do[
   v[[n]] =
    w[[n]] -
     Sum[
      If[
       v[[i]] . v[[i]] == 0,
       0,
       ((v[[i]] . w[[n]])/(v[[i]] . v[[i]])) v[[i]]
      ],
      {i, n - 1}
     ],
   {n, Length[w]}
  ];
  
  v
 ];

extractTimeVariable[eqns_List] :=
 Module[
  {times},
  
  times =
   DeleteDuplicates@
    Cases[
     eqns,
     Derivative[1][_][tt_] :> tt,
     Infinity
    ];
  
  If[
   Length[times] == 1,
   First[times],
   Missing["TimeVariableNotFound"]
  ]
 ];

makeJacobian[rhs_List, xvars_List] :=
 Table[
  D[rhs[[i]], xvars[[j]]],
  {i, Length[rhs]},
  {j, Length[xvars]}
 ];


advanceTransientState[
   eqns_List,
   vars_List,
   time_,
   initRules_List,
   transientTime_?NumericQ,
   opts : OptionsPattern[ComputeLyapunovSpectrum]
] :=
 Module[
  {
   stateInits,
   wp,
   acc,
   prec,
   maxStep,
   method,
   ndsolveOptions,
   sol,
   stateOut
  },

  If[transientTime == 0, Return[initRules]];

  stateInits =
   Table[
    vars[[i]][0] == (vars[[i]] /. initRules),
    {i, Length[vars]}
   ];

  wp = OptionValue[WorkingPrecision];
  acc = OptionValue[AccuracyGoal];
  prec = OptionValue[PrecisionGoal];
  maxStep = OptionValue[MaxStepSize];
  method = OptionValue[NDSolveMethod];

  ndsolveOptions =
   DeleteCases[
    {
     WorkingPrecision -> wp,
     AccuracyGoal -> acc,
     PrecisionGoal -> prec,
     MaxStepSize -> maxStep,
     Method -> method
    },
    _ -> Automatic
   ];

  sol =
   Check[
    NDSolveValue[
     Join[eqns, stateInits],
     vars,
     {time, 0, transientTime},
     Sequence @@ ndsolveOptions
    ],
    Return[Missing["TransientIntegrationFailed"]]
   ];

  stateOut =
   Table[
    sol[[i]][transientTime],
    {i, Length[vars]}
   ];

  If[
   ! validVectorQ[stateOut],
   Return[Missing["InvalidTransientState"]]
  ];

  Thread[vars -> stateOut]
 ];

computeOneStep[
   eqns_List,
   vars_List,
   time_,
   initRules_List,
   tangentRows_?MatrixQ,
   dt_?NumericQ,
   opts : OptionsPattern[ComputeLyapunovSpectrum]
] :=
 Module[
  {
   dim,
   xvars,
   rhs,
   jac,
   \[Delta],
   varEqs,
   stateInits,
   tangentInits,
   unknowns,
   equations,
   sol,
   stateOut,
   tangentRowsOut,
   wp,
   acc,
   prec,
   maxStep,
   method,
   ndsolveOptions
  },
  
  dim = Length[vars];
  
  xvars = (# [time] & /@ vars);
  
  rhs = eqns[[All, 2]];
  
  jac = makeJacobian[rhs, xvars];
  
  varEqs =
   Flatten[
    Table[
     \[Delta][i, j]'[time] ==
      Sum[
       jac[[i, l]] \[Delta][l, j][time],
       {l, dim}
      ],
     {j, dim},
     {i, dim}
    ]
   ];
  
  stateInits =
   Table[
    vars[[i]][0] == (vars[[i]] /. initRules),
    {i, dim}
   ];
  
  tangentInits =
   Flatten[
    Table[
     \[Delta][i, j][0] == tangentRows[[j, i]],
     {j, dim},
     {i, dim}
    ]
   ];
  
  unknowns =
   Join[
    vars,
    Flatten[
     Table[
      \[Delta][i, j],
      {j, dim},
      {i, dim}
     ]
    ]
   ];
  
  wp = OptionValue[WorkingPrecision];
  acc = OptionValue[AccuracyGoal];
  prec = OptionValue[PrecisionGoal];
  maxStep = OptionValue[MaxStepSize];
  method = OptionValue[NDSolveMethod];
  
  ndsolveOptions =
   DeleteCases[
    {
     WorkingPrecision -> wp,
     AccuracyGoal -> acc,
     PrecisionGoal -> prec,
     MaxStepSize -> maxStep,
     Method -> method
    },
    _ -> Automatic
   ];
  
  equations =
   Join[
    eqns,
    varEqs,
    stateInits,
    tangentInits
   ];
  
  sol =
   Check[
    NDSolveValue[
     equations,
     unknowns,
     {time, 0, dt},
     Sequence @@ ndsolveOptions
    ],
    Return[Missing["NDSolveValueFailed"]]
   ];
  
  stateOut =
   Table[
    sol[[i]][dt],
    {i, dim}
   ];
  
  tangentRowsOut =
   Table[
    sol[[dim + (j - 1) dim + i]][dt],
    {j, dim},
    {i, dim}
   ];
  
  If[
   ! validVectorQ[stateOut],
   Return[Missing["InvalidStateVector"]]
  ];
  
  If[
   ! validMatrixQ[tangentRowsOut],
   Return[Missing["InvalidTangentMatrix"]]
  ];
  
  {
   Thread[vars -> stateOut],
   tangentRowsOut
  }
 ];

normalizePlotExponents[plotExponents_, dim_Integer] :=
 Module[
  {inds},
  
  inds =
   Which[
    plotExponents === Automatic,
    Range[dim],
    
    IntegerQ[plotExponents],
    {plotExponents},
    
    VectorQ[plotExponents, IntegerQ],
    plotExponents,
    
    True,
    Range[dim]
   ];
  
  Select[
   DeleteDuplicates[inds],
   1 <= # <= dim &
  ]
 ];

makeConvergencePlot[
   convergence_List,
   spectrum_List,
   plotExponents_,
   exponentColors_,
   legendPosition_,
   plotOpts_List,
   steps_,
   dt_,
   plotRangeFactor_
] :=
 Module[
  {
   dim,
   inds,
   data,
   colors,
   styles,
   legends,
   legend,
   yMin,
   yMax,
   yPlotRange,
   defaultPlotOpts
  },

  dim = Length[spectrum];

  inds = normalizePlotExponents[plotExponents, dim];

  data =
   If[
    Length[convergence] == 0,
    {},
    Table[
     Transpose[{
       Range[Length[convergence]] dt,
       Transpose[convergence][[i]]
      }],
     {i, inds}
    ]
   ];

  colors =
   Which[
    exponentColors === Automatic,
    Take[
     Join[
      {Black, Darker[Blue, 0.2], Darker[Red, 0.2]},
      ColorData[97, "ColorList"]
     ],
     Length[inds]
    ],

    ListQ[exponentColors] && Length[exponentColors] >= Length[inds],
    Take[exponentColors, Length[inds]],

    True,
    Take[
     Join[
      {Black, Darker[Blue, 0.2], Darker[Red, 0.2]},
      ColorData[97, "ColorList"]
     ],
     Length[inds]
    ]
   ];

  styles =
   Directive[#, AbsoluteThickness[1.5]] & /@ colors;

  legends =
   Table[
    Subscript["\[Lambda]", i],
    {i, inds}
   ];

  legend =
   Placed[
    LineLegend[
   Directive[#, AbsoluteThickness[3.0]] & /@ colors,
     legends,
     LegendLayout -> "Row",
     LegendMarkerSize -> {40, 2},
     LabelStyle -> {
      Black,
      FontFamily -> "Times New Roman",
      FontSize -> 16
     },
     LegendMargins -> 15
    ],
    legendPosition
   ];

  (* Default vertical plot range is determined only from the
     final stored Lyapunov spectrum. *)
  If[
   Length[convergence] > 0 && VectorQ[Last[convergence], NumericQ],
   yMin = Min[Last[convergence]];
   yMax = Max[Last[convergence]];
   yPlotRange = {plotRangeFactor yMin, plotRangeFactor yMax};
   If[yPlotRange[[1]] == yPlotRange[[2]], yPlotRange = All],
   yPlotRange = All
  ];

  defaultPlotOpts = {
    PlotRange -> {{0, steps dt}, yPlotRange},
    Frame -> True,
    Axes -> False,
    FrameLabel -> {
      "renormalization step",
      "Lyapunov exponent"
    },
    PlotStyle -> styles,
    PlotLegends -> legend,
    ImageSize -> Large
  };

  ListLinePlot[
   data,
   Evaluate[Sequence @@ Join[plotOpts, defaultPlotOpts]]
  ]
 ]

ComputeLyapunovSpectrum[
   eqns_List,
   vars_List,
   initConds_List,
   opts : OptionsPattern[]
] :=
 Module[
  {
   dim,
   time,
   steps,
   dt,
   transientTime,
   transient,
   effectiveInitConds,
   rhs,
   xvars,
   jac,
   \[Delta],
   varEqs,
   allVars,
   allInits,
   state,
   newstate,
   sol,
   W,
   norms,
   sums,
   convergence,
   k,
   spectrum,
   showPlot,
   storeConvergence,
   plotExponents,
   plotOpts,
   exponentColors,
   legendPosition,
   imageExport,
   convergencePlot,
   imageDir,
   wp,
   acc,
   prec,
   maxStep,
   method,
   ndsolveOptions
  },

  dim = Length[vars];

  If[
   Length[eqns] =!= dim,
   Return[Missing["DimensionMismatch"]]
  ];

  time = extractTimeVariable[eqns];

  If[
   Head[time] === Missing,
   Return[time]
  ];

  steps = OptionValue[LyapunovSteps];
  dt = OptionValue[ReorthonormalizationTime];
  transientTime = OptionValue[TransientTime];
  transient = OptionValue[TransientSteps];
  showPlot = TrueQ[OptionValue[ShowPlot]];
  plotExponents = OptionValue[PlotExponents];
  plotOpts = Flatten[{OptionValue[PlotOpts]}];
  exponentColors = OptionValue[ExponentColors];
  legendPosition = OptionValue[LyapunovLegendPosition];
  imageExport = OptionValue[ImageExport];
  If[! validImageExportOptionQ[imageExport], Return[Missing["InvalidImageExport"]]];

  storeConvergence =
   TrueQ[OptionValue[ReturnConvergence]] || showPlot;

  If[
   ! IntegerQ[steps] || steps <= 0,
   Return[Missing["InvalidLyapunovSteps"]]
  ];

  If[
   ! NumericQ[dt] || dt <= 0,
   Return[Missing["InvalidReorthonormalizationTime"]]
  ];

  If[
   ! NumericQ[transientTime] || transientTime < 0,
   Return[Missing["InvalidTransientTime"]]
  ];

  If[
   ! IntegerQ[transient] || transient < 0 || transient >= steps,
   Return[Missing["InvalidTransientSteps"]]
  ];

  If[
   ! And @@ (NumericQ /@ (vars /. initConds)),
   Return[Missing["NonNumericInitialConditions"]]
  ];

  effectiveInitConds =
   advanceTransientState[
    eqns,
    vars,
    time,
    initConds,
    transientTime,
    opts
   ];

  If[
   Head[effectiveInitConds] === Missing,
   Return[effectiveInitConds]
  ];

  xvars = (# [time] & /@ vars);
  rhs = eqns[[All, 2]];
  jac = makeJacobian[rhs, xvars];

  varEqs =
   Flatten[
    Table[
     \[Delta][i, j]'[time] ==
      Sum[
       jac[[i, l]] \[Delta][l, j][time],
       {l, dim}
      ],
     {j, dim},
     {i, dim}
    ]
   ];

  allVars =
   Join[
    vars,
    Flatten[
     Table[
      \[Delta][i, j],
      {j, dim},
      {i, dim}
     ]
    ]
   ];

  allInits =
   Join[
    Table[
     vars[[i]][0] == (vars[[i]] /. effectiveInitConds),
     {i, dim}
    ],
    Flatten[
     Table[
      \[Delta][i, j][0] == IdentityMatrix[dim][[i, j]],
      {j, dim},
      {i, dim}
     ]
    ]
   ];

  wp = OptionValue[WorkingPrecision];
  acc = OptionValue[AccuracyGoal];
  prec = OptionValue[PrecisionGoal];
  maxStep = OptionValue[MaxStepSize];
  method = OptionValue[NDSolveMethod];

  ndsolveOptions =
   DeleteCases[
    {
     WorkingPrecision -> wp,
     AccuracyGoal -> acc,
     PrecisionGoal -> prec,
     MaxStepSize -> maxStep,
     Method -> method
    },
    _ -> Automatic
   ];

  sums = ConstantArray[0., dim];
  convergence = {};

  state =
   Check[
    First@
     NDSolve`ProcessEquations[
      Join[
       eqns,
       varEqs,
       allInits
      ],
      allVars,
      time,
      Sequence @@ ndsolveOptions
     ],
    Return[Missing["NDSolveProcessEquationsFailed"]]
   ];

  Do[

   newstate =
    Check[
     First@NDSolve`Reinitialize[state, allInits],
     Return[Missing["NDSolveReinitializeFailed"]]
    ];

   Check[
    NDSolve`Iterate[newstate, k dt],
    Return[Missing["NDSolveIterateFailed"]]
   ];

   sol = NDSolve`ProcessSolutions[newstate];

   W =
    gramSchmidtRows[
     Evaluate[
      Table[
       \[Delta][i, j][k dt],
       {j, dim},
       {i, dim}
      ] /. sol
     ]
    ];

   norms = Norm /@ W;

   If[
    ! validVectorQ[norms] || Min[norms] <= 0,
    Return[Missing["GramSchmidtFailed"]]
   ];

   If[
    k > transient,

    sums += Log[norms];

    If[
     storeConvergence,
     AppendTo[
      convergence,
      sums/((k - transient) dt)
     ]
    ];
   ];

   allInits =
    Join[
     Table[
      vars[[i]][k dt] == (vars[[i]][k dt] /. sol),
      {i, dim}
     ],
     Flatten[
      Table[
       \[Delta][i, j][k dt] == (W/norms)[[j, i]],
       {j, dim},
       {i, dim}
      ]
     ]
    ];

   ,
   {k, steps}
  ];

  spectrum = sums/((steps - transient) dt);

  If[
   TrueQ[OptionValue[SortSpectrum]],
   spectrum = Sort[spectrum, Greater]
  ];

  If[
   showPlot || imageExportEnabledQ[imageExport],
   convergencePlot = makeConvergencePlot[
     convergence,
     spectrum,
     plotExponents,
     exponentColors,
     legendPosition,
     plotOpts,
     steps,
     dt,
     OptionValue[PlotRangeFactor]
    ];
   If[showPlot, Print[convergencePlot]];
   If[
    imageExportEnabledQ[imageExport],
    imageDir = Quiet[Check[NotebookDirectory[], Directory[]]];
    exportPDFImage[convergencePlot, imageDir, "Working_Lyapunov_spectrum", imageExport];
   ];
  ];

  If[
   TrueQ[OptionValue[ReturnConvergence]],

   <|
    "Spectrum" -> spectrum,
    "Convergence" -> convergence
   |>,

   spectrum
  ]
 ];

MaxLyapunovExponent[
   eqns_List,
   vars_List,
   initConds_List,
   opts : OptionsPattern[ComputeLyapunovSpectrum]
] :=
 Module[
  {spec, cleanOpts},
  
  cleanOpts =
   FilterRules[
    Join[
     DeleteCases[
      Flatten[{opts}],
      (ShowPlot | ReturnConvergence | PlotExponents | PlotOpts) -> _
     ],
     {
      ShowPlot -> False,
      ReturnConvergence -> False
     }
    ],
    Options[ComputeLyapunovSpectrum]
   ];
  
  spec =
   ComputeLyapunovSpectrum[
    eqns,
    vars,
    initConds,
    Sequence @@ cleanOpts
   ];
  
  Which[
   AssociationQ[spec] && KeyExistsQ[spec, "Spectrum"],
   First[spec["Spectrum"]],
   
   ListQ[spec],
   First[spec],
   
   True,
   spec
  ]
 ];

computeDiagramPoint[
   eqns_List,
   vars_List,
   initConds_List,
   pspec_List,
   fixedRules_List,
   pval_?NumericQ,
   opts : OptionsPattern[ComputeLyapunovDiagram]
] :=
 Module[
  {
   p,
   rulesNow,
   eqnsNow,
   initNow,
   spectrum,
   spectrumOpts,
   spectrumList,
   sortedSpectrum,
   partialSums,
   j,
   kaplanYorkeDimension,
   lyapunovSum
  },

  p = pspec[[1]];
  rulesNow = Join[{p -> pval}, fixedRules];

  eqnsNow = eqns /. rulesNow;
  initNow = initConds /. rulesNow;

  spectrumOpts = spectrumOptionsFromScanOptions[opts];

  spectrum =
   ComputeLyapunovSpectrum[
    eqnsNow,
    vars,
    initNow,
    Sequence @@ spectrumOpts
   ];

  spectrumList =
   Which[
    ListQ[spectrum] && Length[spectrum] == Length[vars],
    spectrum,

    AssociationQ[spectrum] &&
     KeyExistsQ[spectrum, "Spectrum"] &&
     ListQ[spectrum["Spectrum"]] &&
     Length[spectrum["Spectrum"]] == Length[vars],
    spectrum["Spectrum"],

    True,
    Missing["Failed"]
   ];

  If[
   MissingQ[spectrumList],
   Return[
    Join[
     {pval},
     ConstantArray[Missing["Failed"], Length[vars] + 2]
    ]
   ]
  ];

  (* The Kaplan--Yorke dimension is computed from a decreasingly sorted
     copy of the spectrum, independently of SortSpectrum. *)
  sortedSpectrum = Reverse @ Sort[N @ spectrumList];
  partialSums = Accumulate[sortedSpectrum];
  j = LengthWhile[partialSums, # >= 0 &];

  kaplanYorkeDimension =
   Which[
    j == 0,
    0.,

    j >= Length[sortedSpectrum],
    N @ Length[sortedSpectrum],

    True,
    N[j + partialSums[[j]]/Abs[sortedSpectrum[[j + 1]]]]
   ];

  lyapunovSum = Total[spectrumList];

  Join[{pval}, spectrumList, {kaplanYorkeDimension, lyapunovSum}]
 ];

ComputeLyapunovDiagram[
   eqns_List,
   vars_List,
   initConds_List,
   pspec_List,
   fixedRules_List : {},
   opts : OptionsPattern[]
] :=
 Module[
  {
   pvals,
   parallel,
   exportData,
   rows,
   k,
   exportFile
  },

  If[
   ! validParameterSpecQ[pspec],
   Return[Missing["InvalidParameterSpecification"]]
  ];

  If[
   ! MatchQ[fixedRules, {___Rule}],
   Return[Missing["InvalidFixedParameterRules"]]
  ];

  pvals = parameterValues[pspec];
  parallel = TrueQ[OptionValue[Parallelization]];
  exportData = TrueQ[OptionValue[ExportData]];

  rows =
   If[
    parallel,

    ParallelTable[
     computeDiagramPoint[
      eqns,
      vars,
      initConds,
      pspec,
      fixedRules,
      pvals[[k]],
      opts
     ],
     {k, Length[pvals]},
     DistributedContexts -> All
    ],

    Table[
     computeDiagramPoint[
      eqns,
      vars,
      initConds,
      pspec,
      fixedRules,
      pvals[[k]],
      opts
     ],
     {k, Length[pvals]}
    ]
   ];

  If[
   exportData,
   Module[{baseDir, exportDir, stamp},
    baseDir = Quiet[Check[NotebookDirectory[], Directory[]]];
    stamp = dateString[];
    exportDir = FileNameJoin[{baseDir, "Lyapunov_Diagram_data_" <> stamp}];
    If[! DirectoryQ[exportDir],
     CreateDirectory[exportDir, CreateIntermediateDirectories -> True]
    ];
    $LITLastLyapunovDiagramDirectory = exportDir;
    exportFile = FileNameJoin[{exportDir, "LyapunovDiagram_" <> stamp <> ".dat"}];
    Export[exportFile, rows, "Table"];
    Print["Lyapunov diagram data exported as Table to: ", exportFile];
   ]
  ];

  rows
 ];

parameterValues[{par_Symbol, pmin_, pmax_, pstep_}] :=
 N @ Range[pmin, pmax, pstep];

validParameterSpecQ[spec_] :=
 MatchQ[spec, {_Symbol, _?NumericQ, _?NumericQ, _?NumericQ}];

spectrumOptionsFromScanOptions[opts___] :=
 FilterRules[
  Join[
   DeleteCases[
    Flatten[{opts}],
    (ShowPlot | ReturnConvergence | PlotExponents | PlotOpts |
       MapExponent | Parallelization | ChaosThreshold | ProgressPrint |
       ShowStatusBar | ExportData | LITTemporaryDirectory |
       LITTemporaryPrefix | LITCombinedFileName | ImageExport) -> _
   ],
   {
    ShowPlot -> False,
    ReturnConvergence -> False,
    ImageExport -> False
   }
  ],
  Options[ComputeLyapunovSpectrum]
 ];

extractSelectedExponent[spectrum_, mapExponent_Integer] :=
 Which[
  ListQ[spectrum] && Length[spectrum] >= mapExponent,
  spectrum[[mapExponent]],
  
  AssociationQ[spectrum] &&
   KeyExistsQ[spectrum, "Spectrum"] &&
   Length[spectrum["Spectrum"]] >= mapExponent,
  spectrum["Spectrum"][[mapExponent]],
  
  True,
  Missing["Failed"]
 ];

computeMapPoint[
   eqns_List,
   vars_List,
   initConds_List,
   spec1_List,
   spec2_List,
   q1val_?NumericQ,
   q2val_?NumericQ,
   mapExponent_Integer,
   opts : OptionsPattern[ComputeLyapunovMap]
] :=
 Module[
  {q1, q2, q1IsIC, q2IsIC, eqnsNow, initNow, spectrum,
   lambda, sigma, spectrumOpts},

  q1 = spec1[[1]];
  q2 = spec2[[1]];
  q1IsIC = MemberQ[vars, q1];
  q2IsIC = MemberQ[vars, q2];

  eqnsNow = eqns /. DeleteCases[
      {If[q1IsIC, Nothing, q1 -> q1val],
       If[q2IsIC, Nothing, q2 -> q2val]}, Nothing];

  initNow =
   Join[
    DeleteCases[
     initConds,
     Rule[v_, _] /; MemberQ[Pick[{q1, q2}, {q1IsIC, q2IsIC}], v]
    ],
    If[q1IsIC, {q1 -> q1val}, {}],
    If[q2IsIC, {q2 -> q2val}, {}]
   ];

  spectrumOpts = spectrumOptionsFromScanOptions[opts];
  spectrum = ComputeLyapunovSpectrum[
    eqnsNow, vars, initNow, Sequence @@ spectrumOpts];

  lambda = extractSelectedExponent[spectrum, mapExponent];
  sigma = Which[
    ListQ[spectrum] && VectorQ[spectrum, validLyapunovValueQ], Total[spectrum],
    AssociationQ[spectrum] && KeyExistsQ[spectrum, "Spectrum"] &&
      VectorQ[spectrum["Spectrum"], validLyapunovValueQ], Total[spectrum["Spectrum"]],
    True, Missing["Failed"]
   ];

  {q1val, q2val, lambda, sigma}
 ];

ComputeLyapunovMap[
   eqns_List,
   vars_List,
   initConds_List,
   spec1_List,
   spec2_List,
   opts : OptionsPattern[]
] :=
 Module[
  {q1, q2, q1vals, q2vals, q1IsIC, q2IsIC, grid, mapExponent,
   parallel, rows, total, k, exportData, exportFile},

  If[! validParameterSpecQ[spec1] || ! validParameterSpecQ[spec2],
   Return[Missing["InvalidScanSpecification"]]];

  q1 = spec1[[1]]; q2 = spec2[[1]];
  q1IsIC = MemberQ[vars, q1]; q2IsIC = MemberQ[vars, q2];

  Module[{scannedICVars, fixedICVars, suppliedICVars, missingICVars},
   scannedICVars = Select[{q1, q2}, MemberQ[vars, #] &];
   fixedICVars = Complement[vars, scannedICVars];
   suppliedICVars = Cases[initConds, Rule[v_, _] :> v];
   missingICVars = Complement[fixedICVars, suppliedICVars];
   If[missingICVars =!= {},
    Return[Missing["MissingInitialCondition", First[missingICVars]]]
   ];
  ];

  q1vals = parameterValues[spec1]; q2vals = parameterValues[spec2];
  grid = Tuples[{q1vals, q2vals}]; total = Length[grid];
  mapExponent = OptionValue[MapExponent];
  parallel = TrueQ[OptionValue[Parallelization]];
  exportData = TrueQ[OptionValue[ExportData]];

  If[! IntegerQ[mapExponent] || mapExponent <= 0,
   Return[Missing["InvalidMapExponent"]]];

  rows = If[parallel,
    ParallelTable[
     computeMapPoint[eqns, vars, initConds, spec1, spec2,
      grid[[k, 1]], grid[[k, 2]], mapExponent, opts],
     {k, total}, DistributedContexts -> All],
    Table[
     computeMapPoint[eqns, vars, initConds, spec1, spec2,
      grid[[k, 1]], grid[[k, 2]], mapExponent, opts],
     {k, total}]
   ];

  If[
   exportData,
   Module[{baseDir, exportDir, stamp},
    baseDir = Quiet[Check[NotebookDirectory[], Directory[]]];
    stamp = dateString[];
    exportDir = FileNameJoin[{baseDir, "Lyapunov_Map_data_" <> stamp}];
    If[! DirectoryQ[exportDir],
     CreateDirectory[exportDir, CreateIntermediateDirectories -> True]
    ];
    $LITLastLyapunovMapDirectory = exportDir;
    exportFile = FileNameJoin[{exportDir, "LyapunovMap_" <> stamp <> ".dat"}];
    Export[exportFile, rows, "Table"];
    Print["Lyapunov map data exported as Table to: ", exportFile];
   ]
  ];

  rows
 ];

notebookBaseName[] :=
 Module[
  {nb},
  
  nb =
   Quiet[
    Check[
     NotebookFileName[],
     $Failed
    ]
   ];
  
  Which[
   StringQ[nb],
   FileBaseName[nb],
   
   StringQ[$InputFileName] && StringLength[$InputFileName] > 0,
   FileBaseName[$InputFileName],
   
   True,
   "LIT"
  ]
 ];

safeFileString[s_] :=
 StringReplace[
  ToString[s],
  {
   " " -> "_",
   "/" -> "_",
   "\\" -> "_",
   ":" -> "_",
   ";" -> "_",
   "," -> "_",
   "." -> "p",
   "-" -> "m",
   "(" -> "",
   ")" -> "",
   "[" -> "",
   "]" -> ""
  }
 ];

parameterString[x_] :=
 safeFileString[
  NumberForm[
   N[x],
   {Infinity, 6},
   NumberPadding -> {"", "0"},
   NumberPoint -> "."
  ]
 ];

fileParameterValueString[x_] :=
 Module[
  {s},

  s =
   ToString[
    NumberForm[
     N[x],
     {Infinity, 10},
     NumberPadding -> {"", ""},
     NumberPoint -> ".",
     ExponentFunction -> (Null &)
    ]
   ];

  s = StringReplace[s, Whitespace -> ""];
  s = StringReplace[s, RegularExpression["(\\.\\d*?)0+$"] -> "$1"];
  s = StringReplace[s, RegularExpression["\\.$"] -> ""];

  s
 ];

parameterRulesFileString[paramRules_List] :=
 Module[
  {parts},

  parts =
   Map[
    Function[
     rule,
     ToString[InputForm[First[rule]]] <>
      "_" <>
      fileParameterValueString[Last[rule]]
    ],
    paramRules
   ];

  If[
   Length[parts] > 0,
   StringRiffle[parts, "_"],
   "ICMap"
  ]
 ];

dateString[] :=
 DateString[
  {
   "Year",
   "_",
   "Month",
   "_",
   "Day",
   "_",
   "Hour",
   "_",
   "Minute",
   "_",
   "Second"
  }
 ];

makeRunPrefix[prefix_] :=
 Module[
  {base},
  
  base =
   If[
    prefix === Automatic,
    notebookBaseName[],
    ToString[prefix]
   ];
  
  safeFileString[base <> "_" <> dateString[]]
 ];

outputDirectory[dir_] :=
 Module[
  {baseDir, folderName, d},
  
  baseDir =
   Quiet[
    Check[
     NotebookDirectory[],
     Directory[]
    ]
   ];
  
  folderName =
   "LIT_data_" <> dateString[];
  
  d =
   If[
    dir === Automatic,
    FileNameJoin[{baseDir, folderName}],
    dir
   ];
  
  If[
   ! DirectoryQ[d],
   CreateDirectory[d, CreateIntermediateDirectories -> True]
  ];
  
  d
 ];

makeTmpFileName[
   dir_,
   prefix_,
   p1_,
   p2_,
   p1val_,
   p2val_
] :=
 FileNameJoin[
  {
   dir,
   StringJoin[
    prefix,
    "_tmp_",
    ToString[p1],
    "_",
    parameterString[p1val],
    "_",
    ToString[p2],
    "_",
    parameterString[p2val],
    ".dat"
   ]
  }
 ];

makeCombinedFileName[
   dir_,
   prefix_,
   combinedFileName_
] :=
 If[
  combinedFileName === Automatic,
  FileNameJoin[
   {
    dir,
    prefix <> "_combined.dat"
   }
  ],
  FileNameJoin[
   {
    dir,
    ToString[combinedFileName]
   }
  ]
 ];

computeLITPoint[
   eqns_List,
   vars_List,
   initGrid_List,
   paramRules_List,
   mapExponent_Integer,
   chaosThreshold_?NumericQ,
   parallel_,
   opts___
] :=
 Module[
  {
   spectrumOpts,
   spectra,
   vals,
   validVals,
   lyapunovSums,
   maxLyap,
   chaosCount,
   totalCount,
   chaosFraction,
   maxDivError,
   minLyapunovSum,
   maxLyapunovSum,
   meanLyapunovSum,
   contractingCount,
   contractingPercent,
   k
  },

  spectrumOpts = spectrumOptionsFromScanOptions[opts];

  spectra =
   If[
    TrueQ[parallel],

    ParallelTable[
     Quiet[
      Check[
       ComputeLyapunovSpectrum[
        eqns,
        vars,
        initGrid[[k]],
        Sequence @@ spectrumOpts
       ],
       Missing["Failed"]
      ]
     ],
     {k, Length[initGrid]},
     DistributedContexts -> All
    ],

    Table[
     Quiet[
      Check[
       ComputeLyapunovSpectrum[
        eqns,
        vars,
        initGrid[[k]],
        Sequence @@ spectrumOpts
       ],
       Missing["Failed"]
      ]
     ],
     {k, Length[initGrid]}
    ]
   ];

  vals =
   extractSelectedExponent[#, mapExponent] & /@ spectra;

  validVals =
   Cases[
    vals,
    x_ /; validLyapunovValueQ[x]
   ];

  (* Signed sums of the complete Lyapunov spectrum for each valid
     initial condition:
         Sigma_lambda = lambda_1 + ... + lambda_n.
     For a smooth continuous-time flow, this is the finite-time
     estimate of the trajectory-averaged divergence. *)
  lyapunovSums =
   Cases[
    spectra,
    s_List /; VectorQ[s, validLyapunovValueQ] :> Total[s]
   ];

  If[
   Length[validVals] > 0,

   maxLyap = Max[validVals];
   chaosCount = Count[validVals, x_ /; x > chaosThreshold];
   totalCount = Length[validVals];
   chaosFraction = N[chaosCount/totalCount];
   ,

   maxLyap = 0;
   chaosCount = 0;
   totalCount = 0;
   chaosFraction = 0;
  ];

  If[
   Length[lyapunovSums] > 0,

   minLyapunovSum = Min[lyapunovSums];
   maxLyapunovSum = Max[lyapunovSums];
   meanLyapunovSum = Mean[lyapunovSums];
   contractingCount = Count[lyapunovSums, x_ /; x < 0];
   contractingPercent = N[100 contractingCount/Length[lyapunovSums]];

   (* Retained for backward compatibility with previous output. *)
   maxDivError = Max[Abs[lyapunovSums]];
   ,

   minLyapunovSum = Missing["NoValidSpectrum"];
   maxLyapunovSum = Missing["NoValidSpectrum"];
   meanLyapunovSum = Missing["NoValidSpectrum"];
   contractingPercent = Missing["NoValidSpectrum"];
   maxDivError = Missing["NoValidSpectrum"];
  ];

  {
   maxLyap,
   100 chaosFraction,
   chaosCount,
   totalCount,
   maxDivError,
   minLyapunovSum,
   maxLyapunovSum,
   meanLyapunovSum,
   contractingPercent
  }
 ];

ComputeLIT[
   eqns_List,
   vars_List,
   initGrid_List,
   pspec1_List,
   pspec2_List,
   fixedRules_List : {},
   opts : OptionsPattern[]
] :=
 Module[
  {
   p1,
   p2,
   p1vals,
   p2vals,
   grid,
   mapExponent,
   parallel,
   chaosThreshold,
   progress,
   showStatusBar,
   exportData,
   tempDir,
   prefix,
   combinedFile,
   rows,
   result,
   eqnsNow,
   p1val,
   p2val,
   tmpFile,
   files,
   totalPoints,
   statusIndex,
   statusP1,
   statusP2,
   statusLmax,
   statusChaosPercent,
   statusChaoticIC,
   statusValidIC,
   statusDivError,
   statusSumMin,
   statusSumMax,
   statusSumMean,
   statusContractingPercent,
   statusTime,
   statusText,
   computeOneParameterPoint,
   statusPanel,
   k
  },
  
  If[
   ! validParameterSpecQ[pspec1] ||
    ! validParameterSpecQ[pspec2],
   Return[Missing["InvalidParameterSpecification"]]
  ];
  
  p1 = pspec1[[1]];
  p2 = pspec2[[1]];
  
  p1vals = parameterValues[pspec1];
  p2vals = parameterValues[pspec2];
  
  grid = Tuples[{p1vals, p2vals}];
  totalPoints = Length[grid];
  
  mapExponent = OptionValue[MapExponent];
  parallel = TrueQ[OptionValue[Parallelization]];
  chaosThreshold = OptionValue[ChaosThreshold];
  progress = TrueQ[OptionValue[ProgressPrint]];
  showStatusBar = TrueQ[OptionValue[ShowStatusBar]];
  exportData = TrueQ[OptionValue[ExportData]];
  
  If[
   ! IntegerQ[mapExponent] || mapExponent <= 0,
   Return[Missing["InvalidMapExponent"]]
  ];
  
  If[
   ! NumericQ[chaosThreshold] || chaosThreshold <= 0,
   Return[Missing["InvalidChaosThreshold"]]
  ];
  
  If[
   exportData,

   tempDir = outputDirectory[OptionValue[LITTemporaryDirectory]];
   prefix = makeRunPrefix[OptionValue[LITTemporaryPrefix]];

   combinedFile =
    makeCombinedFileName[
     tempDir,
     prefix,
     OptionValue[LITCombinedFileName]
    ];

   $LITLastLITDirectory = tempDir;
  ];
  
  statusIndex = 0;
  statusP1 = "-";
  statusP2 = "-";
  statusLmax = "-";
  statusChaosPercent = "-";
  statusChaoticIC = "-";
  statusValidIC = "-";
  statusDivError = "-";
  statusSumMin = "-";
  statusSumMax = "-";
  statusSumMean = "-";
  statusContractingPercent = "-";
  statusTime = "-";
  statusText = "initializing";
  
  If[
   progress,
   Print["===================================================="];
   Print["LIT parameter scan"];
   Print["parameter 1: ", p1, "   values: ", Length[p1vals]];
   Print["parameter 2: ", p2, "   values: ", Length[p2vals]];
   Print["parameter points: ", totalPoints];
   Print["initial conditions: ", Length[initGrid]];
   Print["data export: ", exportData];
   If[exportData, Print["output directory: ", tempDir]];
   If[exportData, Print["combined file: ", combinedFile]];
   Print["===================================================="];
  ];
  
  computeOneParameterPoint[k_Integer] :=
   Module[
    {
     localP1val,
     localP2val,
     localEqnsNow,
     localT0,
     localT1,
     localResult,
     localRow,
     localTmpFile
    },
    
    localP1val = grid[[k, 1]];
    localP2val = grid[[k, 2]];
    
    statusIndex = k;
    statusP1 = localP1val;
    statusP2 = localP2val;
    statusText = "computing";
    
    If[
     progress,
     Print["===================================================="];
     Print[p1, " = ", localP1val, "   ", p2, " = ", localP2val];
     Print["===================================================="];
    ];
    
    localEqnsNow =
     eqns /. fixedRules /. {
       p1 -> localP1val,
       p2 -> localP2val
     };
    
    localT0 = AbsoluteTime[];
    
    localResult =
     computeLITPoint[
      localEqnsNow,
      vars,
      initGrid,
      {},
      mapExponent,
      chaosThreshold,
      parallel,
      opts
     ];
    
    localT1 = AbsoluteTime[];
    
    localRow =
     {
      localP1val,
      localP2val,
      localResult[[1]],
      localResult[[2]],
      localResult[[3]],
      localResult[[4]],
      localResult[[5]],
      localResult[[6]],
      localResult[[7]],
      localResult[[8]],
      localResult[[9]]
     };
    
    statusLmax = localResult[[1]];
    statusChaosPercent = localResult[[2]];
    statusChaoticIC = localResult[[3]];
    statusValidIC = localResult[[4]];
    statusDivError = localResult[[5]];
    statusSumMin = localResult[[6]];
    statusSumMax = localResult[[7]];
    statusSumMean = localResult[[8]];
    statusContractingPercent = localResult[[9]];
    statusTime = Round[localT1 - localT0, 0.01];
    statusText = "done";
    
    If[
     progress,
     Print[
      "Lmax = ",
      NumberForm[localResult[[1]], {8, 6}],
      "    P = ",
      NumberForm[localResult[[2]], {5, 2}],
      "%",
      "    chaotic IC = ",
      localResult[[3]],
      "/",
      localResult[[4]],
      "    max|\[CapitalSigma] \!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)| = ",
      ScientificForm[localResult[[5]], 4],
      "    \[CapitalSigma]min = ",
      ScientificForm[localResult[[6]], 4],
      "    \[CapitalSigma]max = ",
      ScientificForm[localResult[[7]], 4],
      "    <\[CapitalSigma]> = ",
      ScientificForm[localResult[[8]], 4],
      "    contracting IC = ",
      NumberForm[localResult[[9]], {5, 2}],
      "%",
      "    time = ",
      Round[localT1 - localT0, 0.01],
      " s"
     ];
    ];
    
    If[
     exportData,
     
     localTmpFile =
      makeTmpFileName[
       tempDir,
       prefix,
       p1,
       p2,
       localP1val,
       localP2val
      ];
     
     Export[
      localTmpFile,
      {localRow},
      "Table"
     ];
    ];
    
    localRow
   ];
  
  statusPanel :=
   Column[
    {
     Style["LIT parameter scan", Bold],
     
Row[
 {
  "progress: ",
  Dynamic[statusIndex],
  "/",
  totalPoints,
  "   ",
  Dynamic[
   ToString[
    Round[
     N[100 statusIndex/totalPoints]
    ]
   ] <> "%"
  ]
 }
],
     
     ProgressIndicator[
      Dynamic[statusIndex],
      {0, totalPoints}
     ],
     
     Row[
      {
       Dynamic[p1],
       " = ",
       Dynamic[statusP1],
       "      ",
       Dynamic[p2],
       " = ",
       Dynamic[statusP2]
      }
     ],
     
     Row[
      {
       "Lmax = ",
       Dynamic[
        If[
         NumericQ[statusLmax],
         NumberForm[statusLmax, {8, 6}],
         statusLmax
        ]
       ],
       "    P = ",
       Dynamic[
        If[
         NumericQ[statusChaosPercent],
         NumberForm[statusChaosPercent, {5, 2}],
         statusChaosPercent
        ]
       ],
       "%",
       "    chaotic IC = ",
       Dynamic[statusChaoticIC],
       "/",
       Dynamic[statusValidIC],
       "    max|\[CapitalSigma] \!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)| = ",
       Dynamic[
        If[
         NumericQ[statusDivError],
         ScientificForm[statusDivError, 4],
         statusDivError
        ]
       ],
       "    \[CapitalSigma]min = ",
       Dynamic[
        If[
         NumericQ[statusSumMin],
         ScientificForm[statusSumMin, 4],
         statusSumMin
        ]
       ],
       "    \[CapitalSigma]max = ",
       Dynamic[
        If[
         NumericQ[statusSumMax],
         ScientificForm[statusSumMax, 4],
         statusSumMax
        ]
       ],
       "    <\[CapitalSigma]> = ",
       Dynamic[
        If[
         NumericQ[statusSumMean],
         ScientificForm[statusSumMean, 4],
         statusSumMean
        ]
       ],
       "    contracting IC = ",
       Dynamic[
        If[
         NumericQ[statusContractingPercent],
         NumberForm[statusContractingPercent, {5, 2}],
         statusContractingPercent
        ]
       ],
       "%"
      }
     ],
     
     Row[
      {
       "last point time: ",
       Dynamic[statusTime],
       " s",
       "    status: ",
       Dynamic[statusText]
      }
     ]
    },
    Spacings -> 0.5
   ];
  
  rows =
   If[
    showStatusBar,
    
    Monitor[
     Table[
      computeOneParameterPoint[k],
      {k, totalPoints}
     ],
     statusPanel
    ],
    
    Table[
     computeOneParameterPoint[k],
     {k, totalPoints}
    ]
   ];
  
  If[
   exportData,
   
   files =
    Sort@
     FileNames[
      prefix <> "_tmp_*.dat",
      tempDir
     ];
   
   If[
    Length[files] > 0,
    
    rows = Flatten[Import /@ files, 1];
    
    Export[
     combinedFile,
     rows,
     "Table"
    ];

    Scan[Quiet[DeleteFile[#]] &, files];
    
    If[
     progress,
     Print["===================================================="];
     Print["Temporary files merged and removed: ", Length[files]];
     Print["Combined file: ", combinedFile];
     Print["===================================================="];
    ];

    Print["LIT data exported as Table to: ", combinedFile];
   ];
  ];
  
  rows
 ];

Protect[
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
 ExportData
];
