(* ::Package:: *)

(* ::Package:: *)
(**)


Unprotect[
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
 LITCombinedFileName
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
   TransientSteps -> 0,
   ReturnConvergence -> False,
   ShowPlot -> False,
   PlotExponents -> Automatic,
   PlotOpts -> {},
   SortSpectrum -> True,
   WorkingPrecision -> MachinePrecision,
   AccuracyGoal -> Automatic,
   PrecisionGoal -> Automatic,
   MaxStepSize -> Automatic,
   NDSolveMethod -> Automatic
};

Options[ComputeLyapunovMap] =
 Join[
  Options[ComputeLyapunovSpectrum],
  {
   MapExponent -> 1,
   Parallelization -> False
  }
 ];

Options[ComputeLyapunovICMap] =
 Join[
  Options[ComputeLyapunovSpectrum],
  {
   MapExponent -> 1,
   Parallelization -> False
  }
 ];

Options[ComputeLIT] =
 Join[
  Options[ComputeLyapunovSpectrum],
  {
   MapExponent -> 1,
   Parallelization -> True,
   ChaosThreshold -> 0.008,
   ProgressPrint -> True,
   ShowStatusBar -> True,
   LITTemporaryExport -> True,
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
   plotOpts_List
] :=
 Module[
  {dim, inds, data, legends, defaultPlotOpts},
  
  dim = Length[spectrum];
  
  inds = normalizePlotExponents[plotExponents, dim];
  
  data =
   If[
    Length[convergence] == 0,
    {},
    Transpose[convergence][[inds]]
   ];
  
  legends =
   Table[
    Subscript["\[Lambda]", i],
    {i, inds}
   ];
  
  defaultPlotOpts = {
    PlotRange -> All,
    Frame -> True,
    Axes -> False,
    FrameLabel -> {
      "renormalization step",
      "Lyapunov exponent"
    },
    PlotLegends -> legends,
    ImageSize -> Large
  };
  
  ListLinePlot[
   data,
   Evaluate[Sequence @@ Join[plotOpts, defaultPlotOpts]]
  ]
 ];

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
   transient,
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
  transient = OptionValue[TransientSteps];
  showPlot = TrueQ[OptionValue[ShowPlot]];
  plotExponents = OptionValue[PlotExponents];
  plotOpts = Flatten[{OptionValue[PlotOpts]}];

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
   ! IntegerQ[transient] || transient < 0 || transient >= steps,
   Return[Missing["InvalidTransientSteps"]]
  ];

  If[
   ! And @@ (NumericQ /@ (vars /. initConds)),
   Return[Missing["NonNumericInitialConditions"]]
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
     vars[[i]][0] == (vars[[i]] /. initConds),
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
   showPlot,
   Print[
    makeConvergencePlot[
     convergence,
     spectrum,
     plotExponents,
     plotOpts
    ]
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
       ShowStatusBar | LITTemporaryExport | LITTemporaryDirectory |
       LITTemporaryPrefix | LITCombinedFileName) -> _
   ],
   {
    ShowPlot -> False,
    ReturnConvergence -> False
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
   pspec1_List,
   pspec2_List,
   p1val_?NumericQ,
   p2val_?NumericQ,
   mapExponent_Integer,
   opts : OptionsPattern[ComputeLyapunovMap]
] :=
 Module[
  {
   p1,
   p2,
   eqnsNow,
   spectrum,
   lambda,
   spectrumOpts
  },
  
  p1 = pspec1[[1]];
  p2 = pspec2[[1]];
  
  eqnsNow =
   eqns /. {
     p1 -> p1val,
     p2 -> p2val
   };
  
  spectrumOpts = spectrumOptionsFromScanOptions[opts];
  
  spectrum =
   ComputeLyapunovSpectrum[
    eqnsNow,
    vars,
    initConds,
    Sequence @@ spectrumOpts
   ];
  
  lambda = extractSelectedExponent[spectrum, mapExponent];
  
  {
   p1val,
   p2val,
   lambda
  }
 ];

ComputeLyapunovMap[
   eqns_List,
   vars_List,
   initConds_List,
   pspec1_List,
   pspec2_List,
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
   rows,
   total,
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
  total = Length[grid];
  
  mapExponent = OptionValue[MapExponent];
  parallel = TrueQ[OptionValue[Parallelization]];
  
  If[
   ! IntegerQ[mapExponent] || mapExponent <= 0,
   Return[Missing["InvalidMapExponent"]]
  ];
  
  rows =
   If[
    parallel,
    
    ParallelTable[
     computeMapPoint[
      eqns,
      vars,
      initConds,
      pspec1,
      pspec2,
      grid[[k, 1]],
      grid[[k, 2]],
      mapExponent,
      opts
     ],
     {k, total},
     DistributedContexts -> All
    ],
    
    Table[
     computeMapPoint[
      eqns,
      vars,
      initConds,
      pspec1,
      pspec2,
      grid[[k, 1]],
      grid[[k, 2]],
      mapExponent,
      opts
     ],
     {k, total}
    ]
   ];
  
  rows
 ];

computeICPoint[
   eqns_List,
   vars_List,
   initCond_List,
   paramRules_List,
   index_Integer,
   mapExponent_Integer,
   opts : OptionsPattern[ComputeLyapunovICMap]
] :=
 Module[
  {
   eqnsNow,
   spectrum,
   lambda,
   spectrumOpts,
   initValues
  },
  
  eqnsNow = eqns /. paramRules;
  
  spectrumOpts = spectrumOptionsFromScanOptions[opts];
  
  spectrum =
   ComputeLyapunovSpectrum[
    eqnsNow,
    vars,
    initCond,
    Sequence @@ spectrumOpts
   ];
  
  lambda = extractSelectedExponent[spectrum, mapExponent];
  
  initValues = vars /. initCond;
  
  Join[
   {index},
   initValues,
   {lambda}
  ]
 ];

ComputeLyapunovICMap[
   eqns_List,
   vars_List,
   initGrid_List,
   paramRules_List,
   opts : OptionsPattern[]
] :=
 Module[
  {
   mapExponent,
   parallel,
   rows,
   nIC,
   i
  },
  
  nIC = Length[initGrid];
  
  mapExponent = OptionValue[MapExponent];
  parallel = TrueQ[OptionValue[Parallelization]];
  
  If[
   ! IntegerQ[mapExponent] || mapExponent <= 0,
   Return[Missing["InvalidMapExponent"]]
  ];
  
  rows =
   If[
    parallel,
    
    ParallelTable[
     computeICPoint[
      eqns,
      vars,
      initGrid[[i]],
      paramRules,
      i,
      mapExponent,
      opts
     ],
     {i, nIC},
     DistributedContexts -> All
    ],
    
    Table[
     computeICPoint[
      eqns,
      vars,
      initGrid[[i]],
      paramRules,
      i,
      mapExponent,
      opts
     ],
     {i, nIC}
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
   divErrors,
   maxLyap,
   chaosCount,
   totalCount,
   chaosFraction,
   maxDivError,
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

  divErrors =
   Cases[
    spectra,
    s_List /; VectorQ[s, validLyapunovValueQ] :> Abs[Total[s]]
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

  maxDivError =
   If[
    Length[divErrors] > 0,
    Max[divErrors],
    Missing["NoValidSpectrum"]
   ];

  {
   maxLyap,
   100 chaosFraction,
   chaosCount,
   totalCount,
   maxDivError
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
   tempExport,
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
  tempExport = TrueQ[OptionValue[LITTemporaryExport]];
  
  If[
   ! IntegerQ[mapExponent] || mapExponent <= 0,
   Return[Missing["InvalidMapExponent"]]
  ];
  
  If[
   ! NumericQ[chaosThreshold] || chaosThreshold <= 0,
   Return[Missing["InvalidChaosThreshold"]]
  ];
  
  If[
   tempExport,

   tempDir = outputDirectory[OptionValue[LITTemporaryDirectory]];
   prefix = makeRunPrefix[OptionValue[LITTemporaryPrefix]];

   combinedFile =
    makeCombinedFileName[
     tempDir,
     prefix,
     OptionValue[LITCombinedFileName]
    ];
  ];
  
  statusIndex = 0;
  statusP1 = "-";
  statusP2 = "-";
  statusLmax = "-";
  statusChaosPercent = "-";
  statusChaoticIC = "-";
  statusValidIC = "-";
  statusDivError = "-";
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
   Print["temporary export: ", tempExport];
   If[tempExport, Print["output directory: ", tempDir]];
   If[tempExport, Print["combined file: ", combinedFile]];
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
      localResult[[5]]
     };
    
    statusLmax = localResult[[1]];
    statusChaosPercent = localResult[[2]];
    statusChaoticIC = localResult[[3]];
    statusValidIC = localResult[[4]];
    statusDivError = localResult[[5]];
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
      "    time = ",
      Round[localT1 - localT0, 0.01],
      " s"
     ];
    ];
    
    If[
     tempExport,
     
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
       ]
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
   tempExport,
   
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
    
    If[
     progress,
     Print["===================================================="];
     Print["Temporary files merged: ", Length[files]];
     Print["Combined file: ", combinedFile];
     Print["===================================================="];
    ];
   ];
  ];
  
  rows
 ];

Protect[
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
 LITCombinedFileName
];
