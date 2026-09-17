(* ::Package:: *)

(* ::Package:: *)
(**)


Unprotect[
 PlotLyapunovDiagram,
 PlotLyapunovMap,
 PlotLITMap,
 PlotScalarMap,
 LyapunovThreshold,
 LyapunovFloor,
 SumFloor,
 ScalingFunction,
 ScalingFactor,
 PlotRangeFactor,
 ImageExport,
 ColorScheme,
 ColorReverse,
 SquareSizeFactor,
 SquareEdges,
 SquareEdgeThickness,
 SquareEdgeOpacity,
 SquareEdgeColor,
 ContourLevel,
 LegendTicksNumber,
 LegendLabelFontSize,
 LegendTicksFontSize,
 LegendRow,
 DataColumns,
 CenterZero,
 ValueRange
];

Options[PlotLyapunovDiagram] =
 Join[
  {
   ExponentColors -> Automatic,
   LyapunovLegendPosition -> {0.55, 1},
   ShowKaplanYorkeDimension -> False,
   ShowLyapunovSum -> False,
   KaplanYorkePlotRange -> Automatic,
   LyapunovSumPlotRange -> Automatic,
   PlotRangeFactor -> 1.5,
   ImageExport -> True,
   Joined -> True,
   Frame -> True,
   Axes -> False,
   AspectRatio -> 0.7,
   FrameLabel -> Automatic,
   FrameStyle -> Directive[
     Black,
     FontFamily -> "Times New Roman",
     FontSize -> 14,
     Thickness[0.0025]
   ],
   BaseStyle -> {
     FontFamily -> "Times New Roman",
     FontSize -> 14
   },
   LabelStyle -> Black,
   ImageSize -> 400,
   PlotRange -> Automatic,
   PlotStyle -> Automatic,
   PlotLegends -> Automatic
  },
  DeleteCases[
   Options[ListLinePlot],
   (Joined | Frame | Axes | AspectRatio | FrameLabel | FrameStyle |
      BaseStyle | LabelStyle | ImageSize | PlotRange | PlotStyle |
      PlotLegends) -> _
  ]
 ];


Options[PlotLITMap] = {
   ImageExport -> True,
   LyapunovThreshold -> 0.008,
   LyapunovFloor -> 0.001,
   SumFloor -> 0.001,
   ScalingFunction -> "Power",
   ScalingFactor -> 1,
   ColorScheme -> "DarkRainbow",
   ColorReverse -> False,
   SquareSizeFactor -> 1,
   SquareEdges -> True,
   SquareEdgeThickness -> 0.0015,
   SquareEdgeOpacity -> 0.6,
   SquareEdgeColor -> Black,
   Contours -> False,
   ContourLevel -> Automatic,
   ContourStyle -> Directive[Black, Thickness[0.002], Opacity[1]],
   InterpolationOrder -> 1,
   Frame -> True,
   Axes -> False,
   FrameLabel -> Automatic,
   FrameTicks -> Automatic,
   FrameStyle -> Directive[
     Black,
     FontFamily -> "Times New Roman",
     FontSize -> 12,
     Thickness[0.0025]
   ],
   BaseStyle -> {
     FontFamily -> "Times New Roman",
     FontSize -> 13
   },
   LabelStyle -> Black,
   AspectRatio -> 1,
   ImageSize -> 300,
   ImagePadding -> {{50, 11}, {48, 10}},
   PlotRange -> Automatic,
   PlotLegends -> True,
   LegendLabel -> Automatic,
   LegendLabelFontSize -> 15,
   LegendTicksFontSize -> 11,
   LegendTicksNumber -> 5,
   LegendRow -> False,
   DataColumns -> {1, 2, 3},
   CenterZero -> Automatic,
   ValueRange -> Automatic
};

Options[PlotLyapunovMap] = {
   ImageExport -> True,
   LyapunovThreshold -> 0.008,
   LyapunovFloor -> 0.001,
   SumFloor -> 0.001,
   ScalingFunction -> "Power",
   ScalingFactor -> 1,
   ColorScheme -> "DarkRainbow",
   ColorReverse -> False,
   SquareSizeFactor -> 1.3,
   SquareEdges -> True,
   SquareEdgeThickness -> 0.001,
   SquareEdgeOpacity -> 0,
   SquareEdgeColor -> Black,
   Contours -> False,
   ContourLevel -> Automatic,
   ContourStyle -> Directive[Black, Thickness[0.002], Opacity[1]],
   InterpolationOrder -> 1,
   Frame -> True,
   Axes -> False,
   FrameLabel -> Automatic,
   FrameTicks -> Automatic,
   FrameStyle -> Directive[
     Black,
     FontFamily -> "Times New Roman",
     FontSize -> 12,
     Thickness[0.0025]
   ],
   BaseStyle -> {
     FontFamily -> "Times New Roman",
     FontSize -> 13
   },
   LabelStyle -> Black,
   AspectRatio -> 1,
   ImageSize -> 300,
   ImagePadding -> {{50, 11}, {48, 10}},
   PlotRange -> Automatic,
   PlotLegends -> True,
   LegendLabel -> Automatic,
   LegendLabelFontSize -> 15,
   LegendTicksFontSize -> 11,
   LegendTicksNumber -> 5,
   LegendRow -> False,
   DataColumns -> {1, 2, 3},
   CenterZero -> Automatic,
   ValueRange -> Automatic
};

(* Backward-compatible scalar-map wrapper uses the LIT-map option set. *)
Options[PlotScalarMap] = Options[PlotLITMap];

validLyapunovMapDataQ[data_] :=
 MatrixQ[data, NumericQ] &&
  Length[Dimensions[data]] == 2 &&
  Dimensions[data][[2]] >= 3;

validDataColumnsQ[data_, columns_] :=
 MatchQ[columns, {_Integer, _Integer, _Integer}] &&
  DuplicateFreeQ[columns] &&
  Min[columns] >= 1 &&
  Max[columns] <= Dimensions[data][[2]];

cleanLyapunovData[data_, columns_, threshold_, floor_] :=
 Module[
  {clean},
  
  clean = data[[All, columns]];
  
  clean[[All, 3]] =
   clean[[All, 3]] /. x_ /; NumericQ[x] && x <= threshold -> floor;
  
  clean
 ];

safeStep[vals_List] :=
 Module[
  {u, d, positiveD},
  
  u = Sort@DeleteDuplicates[vals];
  d = Differences[u];
  positiveD = Select[d, # > 0 &];
  
  If[
   Length[positiveD] == 0,
   1,
   Min[positiveD]
  ]
 ];

scaledValue[\[Lambda]_, A_, B_, scalingFunction_, p_] :=
 Module[
  {u, v},

  If[
   ! NumericQ[\[Lambda]] || B <= A || ! NumericQ[p] || p <= 0,
   Return[0.]
  ];

  u =
   Switch[
    scalingFunction,
    "Power",
    (\[Lambda] - A)/(B - A),

    "Log",
    If[
     A <= 0 || B <= 0 || \[Lambda] <= 0,
     Return[0.],
     Log[\[Lambda]/A]/Log[B/A]
    ],

    _,
    Return[0.]
   ];

  v = Clip[N[u], {0., 1.}]^p;

  Clip[N[v], {0., 1.}]
 ];


formatLegendValueNSig[x_?NumericQ, n_Integer] :=
 Module[
  {xx, p10, step, y, decimals},

  xx = N[x];

  If[Abs[xx] < 10^-14, Return["0"]];

  p10 = Floor[Log10[Abs[xx]]];
  step = 10.^(p10 - n + 1);
  y = Round[xx, step];
  decimals = Max[0, n - 1 - p10];

  (* NumberForm itself is returned as the label.  Converting it with
     ToString[..., StandardForm] changes integer-looking machine
     numbers such as 100. into the literal string "100.". *)
  If[
   decimals == 0,
   Round[y],
   NumberForm[
    y,
    {12, decimals},
    NumberPadding -> {"", ""},
    NumberPoint -> "."
   ]
  ]
 ];

formatLegendValue[x_?NumericQ] :=
 formatLegendValueNSig[x, 1];


formatAxisTickValue[x_?NumericQ] :=
 Module[
  {xx = N[x]},

  If[
   Abs[xx - Round[xx]] < 10^-10,
   ToString[Round[xx]],
   ToString[
    NumberForm[
     xx,
     {12, 6},
     NumberPadding -> {"", ""},
     NumberPoint -> "."
    ],
    StandardForm
   ]
  ]
 ];

cleanFrameTicks[ticks_] :=
 ticks /. {
   {pos_?NumericQ, lab_?NumericQ, rest___} :>
    {pos, formatAxisTickValue[lab], rest},
   {pos_?NumericQ, lab_String, rest___} /;
      StringMatchQ[lab, NumberString] :>
    Module[{v = Quiet@Check[ToExpression[lab], lab]},
     If[
      NumericQ[v],
      {pos, formatAxisTickValue[v], rest},
      {pos, lab, rest}
     ]
    ]
  };

(* Automatic frame ticks for parameter-grid maps.
   Major ticks are placed at every second grid point and carry labels.
   Minor ticks are placed at the remaining grid-point centers and are unlabeled.
   The opposite sides of the frame carry the same tick marks without labels. *)
makeMapAxisTicks[vals_List, showLabels_: True] :=
 Module[
  {u, majorPos, ticks},

  u = Sort@DeleteDuplicates[N@vals];

  If[Length[u] == 0, Return[{}]];

  majorPos = u[[1 ;; ;; 2]];

  ticks =
   Table[
    If[MemberQ[majorPos, x],
     {
      x,
      If[TrueQ[showLabels], formatAxisTickValue[x], ""],
      {0.012, 0.}
     },
     {x, "", {0.006, 0.}}
    ],
    {x, u}
   ];

  ticks
 ];

makeMapFrameTicks[xVals_List, yVals_List] :=
 {
  {
   makeMapAxisTicks[yVals, True],
   makeMapAxisTicks[yVals, False]
  },
  {
   makeMapAxisTicks[xVals, True],
   makeMapAxisTicks[xVals, False]
  }
 };


makeAdaptiveLegendLabels[vals_List] :=
 Module[
  {labels, i, n},

  labels = formatLegendValueNSig[#, 1] & /@ vals;

  For[
   i = 2,
   i <= Length[labels],
   i++,

   If[
    labels[[i]] === labels[[i - 1]],
    n = 2;

    While[
     labels[[i]] === labels[[i - 1]] && n <= 8,
     labels[[i]] = formatLegendValueNSig[vals[[i]], n];
     n++;
    ];
   ];
  ];

  labels
 ];

makeLegendTicks[A_, B_, scalingFunction_, p_, n_Integer] :=
 Module[
  {svals, vals, labels},

  If[
   B <= A,
   Return[
    {
     {0., formatLegendValue[A]},
     {1., formatLegendValue[B]}
    }
   ];
  ];

  svals = N@Subdivide[0., 1., Max[n, 1]];

  vals =
   Switch[
    scalingFunction,
    "Power",
    A + (B - A) svals^(1/p),

    "Log",
    A (B/A)^(svals^(1/p)),

    _,
    A + (B - A) svals
   ];

  labels = makeAdaptiveLegendLabels[vals];

  Table[
   {svals[[i]], labels[[i]]},
   {i, Length[svals]}
  ]
 ];


makeColorFunction[colorScheme_, A_, B_, scalingFunction_, p_, colorReverse_] :=
 Function[
  \[Lambda],
  With[
   {s = scaledValue[\[Lambda], A, B, scalingFunction, p]},
   ColorData[colorScheme][If[TrueQ[colorReverse], 1 - s, s]]
  ]
 ];

makeSquareEdgeForm[
   squareEdges_,
   squareEdgeColor_,
   squareEdgeOpacity_,
   squareEdgeThickness_
] :=
 If[
  TrueQ[squareEdges],
  
  EdgeForm[
   Directive[
    squareEdgeColor,
    Opacity[squareEdgeOpacity],
    Thickness[squareEdgeThickness]
   ]
  ],
  
  EdgeForm[
   Directive[
    RGBColor[0, 0, 0, 0],
    Thickness[0.001]
   ]
  ]
 ];

makeRectangleMap[
   data_,
   colorFunction_,
   dx_,
   dy_,
   edgeForm_
] :=
 Module[
  {rectangles},
  
  rectangles =
   Table[
    With[
     {
      x = data[[i, 1]],
      y = data[[i, 2]],
      \[Lambda] = data[[i, 3]]
     },
     {
      edgeForm,
      FaceForm[colorFunction[\[Lambda]]],
      Rectangle[
       {x - dx/2, y - dy/2},
       {x + dx/2, y + dy/2}
      ]
     }
    ],
    {i, Length[data]}
   ];
  
  rectangles
 ];

makeContourPlot[
   data_,
   level_,
   contourStyle_,
   interpolationOrder_,
   plotRange_
] :=
 ListContourPlot[
  data,
  Contours -> If[ListQ[level], level, {level}],
  ContourStyle -> contourStyle,
  ContourShading -> None,
  InterpolationOrder -> interpolationOrder,
  PlotRange -> plotRange,
  Frame -> False,
  Axes -> False
 ];

makeDefaultFrameLabel[] :=
 {
  Style[
   "\!\(\*SubscriptBox[\(p\), \(1\)]\)",
   FontFamily -> "Times New Roman",
   FontSize -> 15
  ],
  Style[
   "\!\(\*SubscriptBox[\(p\), \(2\)]\)",
   FontFamily -> "Times New Roman",
   FontSize -> 15
  ]
 };

makeLyapunovLegend[
   colorScheme_,
   A_,
   B_,
   scalingFunction_,
   p_,
   imageSize_,
   imagePadding_,
   aspectRatio_,
   legendLabel_,
   legendLabelFontSize_,
   legendTicksFontSize_,
   legendTicksNumber_,
   colorReverse_
] :=
 Module[
  {
   leftPadding,
   rightPadding,
   bottomPadding,
   topPadding,
   frameWidth,
   frameHeight,
   totalHeight,
   barWidth,
   tickLength,
   tickGap,
   labelX,
   legendWidth,
   ticks,
   nStrips,
   strips,
   tickGraphics
  },

  leftPadding = imagePadding[[1, 1]];
  rightPadding = imagePadding[[1, 2]];
  bottomPadding = imagePadding[[2, 1]];
  topPadding = imagePadding[[2, 2]];

  frameWidth =
   imageSize - leftPadding - rightPadding;

  frameHeight =
   aspectRatio frameWidth;

  totalHeight =
   bottomPadding + frameHeight + topPadding;

  barWidth = 14;
  tickLength = 4;
  tickGap = 5;
  labelX = barWidth + tickLength + 42;
  legendWidth = labelX + 25;

  ticks =
   makeLegendTicks[
    A,
    B,
    scalingFunction,
    p,
    legendTicksNumber
   ];

  nStrips = 1000;

  strips =
   Raster[
    Table[
     {
      List @@
       ColorConvert[
        ColorData[colorScheme][
         If[
          TrueQ[colorReverse],
          1 - N[i/(nStrips - 1)],
          N[i/(nStrips - 1)]
         ]
        ],
        "RGB"
       ]
     },
     {i, 0, nStrips - 1}
    ],
    {
     {0, bottomPadding},
     {barWidth, bottomPadding + frameHeight}
    }
   ];

  tickGraphics =
   Flatten[
    Table[
     With[
      {
       s = ticks[[i, 1]],
       lab = ticks[[i, 2]],
       y = bottomPadding + frameHeight ticks[[i, 1]]
      },
      {
       Black,
       Thickness[0.0015],
       Line[
        {
         {barWidth, y},
         {barWidth + tickLength, y}
        }
       ],
       Text[
        Style[
         lab,
         Black,
         FontFamily -> "Times New Roman",
         FontSize -> legendTicksFontSize
        ],
        {
         barWidth + tickLength + tickGap,
         y
        },
        {-1, 0}
       ]
      }
     ],
     {i, Length[ticks]}
    ],
    1
   ];

  Graphics[
   {
    strips,
    Black,
    Thickness[0.0015],
    Line[
     {
      {0, bottomPadding},
      {barWidth, bottomPadding},
      {barWidth, bottomPadding + frameHeight},
      {0, bottomPadding + frameHeight},
      {0, bottomPadding}
     }
    ],
    tickGraphics,
    Text[
     Rotate[
      Style[
       legendLabel,
       FontFamily -> "Times New Roman",
       FontSize -> legendLabelFontSize
      ],
      90 Degree
     ],
     {
      labelX,
      bottomPadding + frameHeight/2
     }
    ]
   },
   PlotRange -> {
    {-1, legendWidth},
    {0, totalHeight}
   },
   PlotRangePadding -> None,
   ImagePadding -> 0,
   AspectRatio -> totalHeight/legendWidth,
   ImageSize -> {legendWidth, totalHeight}
  ]
 ];

makeHorizontalLegend[
   colorScheme_, A_, B_, scalingFunction_, p_, imageSize_, imagePadding_,
   legendLabel_, legendLabelFontSize_, legendTicksFontSize_,
   legendTicksNumber_, colorReverse_, tickMaker_
] :=
 Module[
  {
   leftPadding,
   rightPadding,
   frameWidth,
   barHeight,
   barY,
   tickLength,
   tickGap,
   labelY,
   tickY,
   totalHeight,
   ticks,
   nStrips,
   strips,
   tickGraphics
  },

  leftPadding = imagePadding[[1, 1]];
  rightPadding = imagePadding[[1, 2]];

  (* The horizontal color bar has exactly the same width as the
     plotting frame of the map. *)
  frameWidth = imageSize - leftPadding - rightPadding;

  (* Geometry of the horizontal legend. *)
  barHeight = 12;
  barY = 34;
  tickLength = 4;
  tickGap = 5;
  tickY = barY - tickLength - tickGap - 2;
  labelY = barY + barHeight + 13;
  totalHeight = 74;

  (* IMPORTANT: use exactly the same tick generator as the
     corresponding vertical legend.  Therefore LegendRow changes
     only the orientation, not tick positions or labels. *)
  ticks = tickMaker[A, B, scalingFunction, p, legendTicksNumber];

  nStrips = 1000;

  (* A 1 x nStrips RGB raster.  The additional outer list is
     essential; without it Mathematica may interpret the data as a
     scalar raster and display the legend in grayscale. *)
  strips =
   Raster[
    {
     Table[
      List @@
       ColorConvert[
        ColorData[colorScheme][
         If[
          TrueQ[colorReverse],
          1 - N[i/(nStrips - 1)],
          N[i/(nStrips - 1)]
         ]
        ],
        "RGB"
       ],
      {i, 0, nStrips - 1}
     ]
    },
    {
     {leftPadding, barY},
     {leftPadding + frameWidth, barY + barHeight}
    }
   ];

  tickGraphics =
   Flatten[
    Table[
     With[
      {
       x = leftPadding + frameWidth ticks[[i, 1]],
       lab = ticks[[i, 2]]
      },
      {
       Black,
       Thickness[0.0015],
       Line[
        {
         {x, barY},
         {x, barY - tickLength}
        }
       ],
       Text[
        Style[
         lab,
         Black,
         FontFamily -> "Times New Roman",
         FontSize -> legendTicksFontSize
        ],
        {x, tickY},
        {0, 0}
       ]
      }
     ],
     {i, Length[ticks]}
    ],
    1
   ];

  Graphics[
   {
    strips,

    Black,
    Thickness[0.0015],
    Line[
     {
      {leftPadding, barY},
      {leftPadding + frameWidth, barY},
      {leftPadding + frameWidth, barY + barHeight},
      {leftPadding, barY + barHeight},
      {leftPadding, barY}
     }
    ],

    tickGraphics,

    If[
     legendLabel === "" || legendLabel === None,
     Nothing,
     Text[
      Style[
       legendLabel,
       FontFamily -> "Times New Roman",
       FontSize -> legendLabelFontSize
      ],
      {
       leftPadding + frameWidth/2,
       labelY
      },
      {0, 0}
     ]
    ]
   },

   PlotRange -> {
    {0, imageSize},
    {0, totalHeight}
   },
   PlotRangePadding -> None,
   ImagePadding -> 0,
   AspectRatio -> totalHeight/imageSize,
   ImageSize -> {imageSize, totalHeight}
  ]
 ];


(* ============================================================ *)
(* GENERIC SCALAR-MAP HELPERS                                    *)
(* ============================================================ *)

(* Extract the two map coordinates and the scalar quantity selected
   by DataColumns.  Invalid/non-numeric rows are discarded defensively,
   although PlotLITMap normally receives an entirely numeric matrix. *)
cleanScalarData[data_, columns_] :=
 Module[{clean},
  clean = data[[All, columns]];
  Select[
   N[clean],
   MatchQ[#, {_?NumericQ, _?NumericQ, _?NumericQ}] &&
     And @@ (TrueQ[Element[#, Reals]] & /@ #) &
  ]
 ];

(* Determine the scalar interval used by the colour map.
   ValueRange -> {a,b} always has priority.  With CenterZero -> True
   an automatic range is made symmetric about zero. *)
makeScalarRange[values_List, centerZero_, valueRange_, dataColumns_] :=
 Module[{vals, mn, mx, m, a, b},

  vals = Select[N[values], NumericQ];
  If[Length[vals] == 0, Return[Missing["NoValidScalarValues"]]];

  If[valueRange =!= Automatic,
   If[
    ! MatchQ[valueRange, {_?NumericQ, _?NumericQ}],
    Return[Missing["InvalidValueRange"]]
   ];

   {a, b} = N[valueRange];
   If[! TrueQ[a < b], Return[Missing["InvalidValueRange"]]];
   Return[{a, b}]
  ];

  {mn, mx} = MinMax[vals];

  If[TrueQ[centerZero],
   m = Max[Abs[mn], Abs[mx]];
   If[m == 0., m = 10^-12];
   {-N[m], N[m]},

   If[mn == mx,
    m = Max[Abs[mn], 1.] 10^-6;
    {N[mn - m], N[mx + m]},
    {N[mn], N[mx]}
   ]
  ]
 ];

(* Generic scalar colouring uses the same nonlinear map as the original
   Lyapunov legend.  The map remains well defined for signed intervals
   because lambda is first shifted by vmin. *)
makeScalarColorFunction[colorScheme_, A_, B_, scalingFunction_, p_, colorReverse_] :=
 makeColorFunction[colorScheme, A, B, scalingFunction, p, colorReverse];

(* Scalar legends use the same inverse scaling and tick placement as the
   colour function.  Keeping this as a separate helper preserves the
   PlotLITMap interface and allows later specialisation if required. *)
makeScalarLegendTicks[A_, B_, scalingFunction_, p_, n_Integer] :=
 makeLegendTicks[A, B, scalingFunction, p, n];

makeScalarLegend[
   colorScheme_, A_, B_, scalingFunction_, p_, imageSize_, imagePadding_, aspectRatio_,
   legendLabel_, legendLabelFontSize_, legendTicksFontSize_,
   legendTicksNumber_, colorReverse_
] :=
 makeLyapunovLegend[
  colorScheme, A, B, scalingFunction, p, imageSize, imagePadding, aspectRatio,
  legendLabel, legendLabelFontSize, legendTicksFontSize,
  legendTicksNumber, colorReverse
 ];

(* ============================================================ *)
(* UNIFIED LIT MAP                                               *)
(* ============================================================ *)

litMapLyapunovQuantityQ[data_, dataColumns_] :=
 Module[
  {ncol, k},
  ncol = Dimensions[data][[2]];
  k = dataColumns[[3]];

  Which[
   ncol == 3 && k == 3, True,
   ncol == 4 && k == 3, True,
   ncol >= 11 && k == 3, True,
   ncol == 6 && k == 5, True,
   True, False
  ]
 ];

litMapSumQuantityQ[data_, dataColumns_] :=
 Module[
  {ncol, k},
  ncol = Dimensions[data][[2]];
  k = dataColumns[[3]];

  Which[
   (* ComputeLyapunovMap: Sigma *)
   ncol == 4 && k == 4, True,

   (* Legacy six-column initial-condition-map data: Sigma *)
   ncol == 6 && k == 6, True,

   (* ComputeLIT: Sigma_min, Sigma_max, <Sigma> *)
   ncol >= 11 && MemberQ[{8, 9, 10}, k], True,

   True, False
  ]
 ];

litMapDefaultCenterZeroQ[data_, dataColumns_] :=
 Module[
  {ncol, k},
  ncol = Dimensions[data][[2]];
  k = dataColumns[[3]];

  Which[
   ncol >= 11 && k == 10, True,
   ncol == 4 && k == 4, True,
   ncol == 6 && k == 6, True,
   True, False
  ]
 ];

litMapDefaultValueRange[data_, dataColumns_] :=
 Module[
  {ncol, k},
  ncol = Dimensions[data][[2]];
  k = dataColumns[[3]];

  Which[
   ncol >= 11 && MemberQ[{4, 11}, k], {0., 100.},
   True, Automatic
  ]
 ];

litMapDefaultLegendLabel[data_, dataColumns_] :=
 Module[
  {ncol, k},
  ncol = Dimensions[data][[2]];
  k = dataColumns[[3]];

  Which[
   ncol == 3 && k == 3,
   "\!\(\*SubscriptBox[\(\[Lambda]\), \(1\)]\)",

   ncol == 4 && k == 3,
   "\!\(\*SubscriptBox[\(\[Lambda]\), \(1\)]\)",

   ncol == 4 && k == 4,
   "\!\(\*UnderoverscriptBox[\(\[Sum]\), \(i = 1\), \(3\)]\)\!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)",

   ncol >= 11 && k == 3,
   "\!\(\*SubscriptBox[\(\[Lambda]\), \(1,max\)]\)",

   ncol >= 11 && k == 4,
   "chaos [%]",

   ncol >= 11 && k == 5,
   "chaotic IC",

   ncol >= 11 && k == 6,
   "valid IC",

   ncol >= 11 && k == 7,
   "\!\(\*SubscriptBox[\(max\), \(IC\)]\)|\!\(\*UnderoverscriptBox[\(\[Sum]\), \(i\), \(\)]\)\!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)|",

   ncol >= 11 && k == 8,
   "\!\(\*SubscriptBox[\(min\), \(IC\)]\)\!\(\*UnderoverscriptBox[\(\[Sum]\), \(i\), \(\)]\)\!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)",

   ncol >= 11 && k == 9,
   "\!\(\*SubscriptBox[\(max\), \(IC\)]\)\!\(\*UnderoverscriptBox[\(\[Sum]\), \(i\), \(\)]\)\!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)",

   ncol >= 11 && k == 10,
   "\!\(\*SubscriptBox[\(\[LeftAngleBracket]\[Sum]\[Lambda]\[RightAngleBracket]\), \(IC\)]\)",

   ncol >= 11 && k == 11,
   "contracting [%]",

   ncol == 6 && k == 5,
   "\!\(\*SubscriptBox[\(\[Lambda]\), \(1\)]\)",

   ncol == 6 && k == 6,
   "\!\(\*UnderoverscriptBox[\(\[Sum]\), \(i = 1\), \(3\)]\)\!\(\*SubscriptBox[\(\[Lambda]\), \(i\)]\)",

   True,
   ""
  ]
 ];


visualizationImageDateString[] :=
 DateString[{"Day", "_", "Month", "_", "Year", "_", "Hour", "_", "Minute", "_", "Second"}];

validVisualizationImageExportQ[x_] :=
 MatchQ[x, True | False];

visualizationExportDirectory[kind_] :=
 Module[{d},
  d = Switch[
    kind,
    "Diagram", If[ValueQ[$LITLastLyapunovDiagramDirectory], $LITLastLyapunovDiagramDirectory, Automatic],
    "LyapunovMap", If[ValueQ[$LITLastLyapunovMapDirectory], $LITLastLyapunovMapDirectory, Automatic],
    "LIT", If[ValueQ[$LITLastLITDirectory], $LITLastLITDirectory, Automatic],
    _, Automatic
   ];
  If[d === Automatic, Quiet[Check[NotebookDirectory[], Directory[]]], d]
 ];

visualizationExportPDF[graphic_, kind_, prefix_, imageExport_] :=
 Module[{dir, file},
  If[! validVisualizationImageExportQ[imageExport] || ! TrueQ[imageExport], Return[None]];
  dir = visualizationExportDirectory[kind];
  If[! DirectoryQ[dir], CreateDirectory[dir, CreateIntermediateDirectories -> True]];
  file = FileNameJoin[{dir, prefix <> "_" <> visualizationImageDateString[] <> ".pdf"}];
  Export[file, graphic, "PDF", ImageResolution -> 100];
  Print["Image exported as PDF to: ", file];
  file
 ];

mapQuantityFileTag[data_, dataColumns_] :=
 Module[{ncol = Dimensions[data][[2]], k = dataColumns[[3]]},
  Which[
   ncol == 4 && k == 3, "lambda_1",
   ncol == 4 && k == 4, "DIV",
   ncol == 6 && k == 5, "lambda_1",
   ncol == 6 && k == 6, "DIV",
   True, "column_" <> ToString[k]
  ]
 ];

litQuantityFileTag[data_, dataColumns_] :=
 Module[{ncol = Dimensions[data][[2]], k = dataColumns[[3]]},
  Which[
   ncol >= 11 && k == 3, "lambda_1_max",
   ncol >= 11 && k == 4, "Pchaos",
   ncol >= 11 && k == 5, "Nchaotic",
   ncol >= 11 && k == 6, "Nvalid",
   ncol >= 11 && k == 7, "maxAbsDIV",
   ncol >= 11 && k == 8, "DIV_min",
   ncol >= 11 && k == 9, "DIV_max",
   ncol >= 11 && k == 10, "DIV_mean",
   ncol >= 11 && k == 11, "Pcontracting",
   True, "column_" <> ToString[k]
  ]
 ];

PlotLITMap[
   data_,
   opts : OptionsPattern[]
] :=
 Module[
  {
   threshold,
   floor,
   sumFloor,
   scalingFunction,
   p,
   colorScheme,
   colorReverse,
   centerZeroOption,
   centerZero,
   valueRangeOption,
   valueRange,
   squareFactor,
   squareEdges,
   squareEdgeThickness,
   squareEdgeOpacity,
   squareEdgeColor,
   dataColumns,
   cleanData,
   lyapunovQ,
   sumQ,
   range,
   vmin,
   vmax,
   p1Range,
   p2Range,
   dx0,
   dy0,
   dx,
   dy,
   edgeForm,
   colorFunction,
   rectangles,
   basePlot,
   contourQ,
   contourLevel,
   contourPlot,
   plot,
   frameLabel,
   plotRange,
   legendQ,
   legendLabel,
   legendLabelFontSize,
   legendTicksFontSize,
   legendTicksNumber,
   legendRow,
   legend,
   imagePadding,
   frameTicks,
   imageExport,
   resultGraphic
  },

  imageExport = OptionValue[ImageExport];
  If[! validVisualizationImageExportQ[imageExport], Return[Missing["InvalidImageExport"]]];

  If[
   ! validLyapunovMapDataQ[data],
   Return[Missing["InvalidLITMapData"]]
  ];

  dataColumns = OptionValue[DataColumns];

  If[
   ! validDataColumnsQ[data, dataColumns],
   Return[Missing["InvalidDataColumns"]]
  ];

  threshold = OptionValue[LyapunovThreshold];
  floor = OptionValue[LyapunovFloor];
  sumFloor = OptionValue[SumFloor];
  scalingFunction = OptionValue[ScalingFunction];
  p = OptionValue[ScalingFactor];
  colorScheme = OptionValue[ColorScheme];
  colorReverse = OptionValue[ColorReverse];
  centerZeroOption = OptionValue[CenterZero];
  valueRangeOption = OptionValue[ValueRange];
  squareFactor = OptionValue[SquareSizeFactor];
  squareEdges = OptionValue[SquareEdges];
  squareEdgeThickness = OptionValue[SquareEdgeThickness];
  squareEdgeOpacity = OptionValue[SquareEdgeOpacity];
  squareEdgeColor = OptionValue[SquareEdgeColor];

  lyapunovQ = litMapLyapunovQuantityQ[data, dataColumns];
  sumQ = litMapSumQuantityQ[data, dataColumns];

  If[
   lyapunovQ && (! NumericQ[threshold] || threshold <= 0),
   Return[Missing["InvalidLyapunovThreshold"]]
  ];

  If[
   lyapunovQ && (! NumericQ[floor] || floor < 0),
   Return[Missing["InvalidLyapunovFloor"]]
  ];

  If[
   sumQ && (! NumericQ[sumFloor] || sumFloor < 0),
   Return[Missing["InvalidSumFloor"]]
  ];

  If[
   ! MemberQ[{"Power", "Log"}, scalingFunction],
   Return[Missing["InvalidScalingFunction"]]
  ];

  If[
   ! NumericQ[p] || p <= 0,
   Return[Missing["InvalidScalingFactor"]]
  ];

  If[
   ! NumericQ[squareFactor] || squareFactor <= 0,
   Return[Missing["InvalidSquareSizeFactor"]]
  ];

  If[
   ! NumericQ[squareEdgeThickness] || squareEdgeThickness < 0,
   Return[Missing["InvalidSquareEdgeThickness"]]
  ];

  If[
   ! NumericQ[squareEdgeOpacity] ||
    squareEdgeOpacity < 0 ||
    squareEdgeOpacity > 1,
   Return[Missing["InvalidSquareEdgeOpacity"]]
  ];

  cleanData = cleanScalarData[data, dataColumns];

  If[
   Length[cleanData] == 0,
   Return[Missing["NoValidLITMapData"]]
  ];

  (* Lyapunov thresholding is applied only to genuine Lyapunov columns. *)
  If[
   lyapunovQ,
   cleanData[[All, 3]] =
    Map[
     If[NumericQ[#] && # <= threshold, N[floor], #] &,
     cleanData[[All, 3]]
    ]
  ];

  (* For signed Lyapunov-sum data,
     SumFloor defines the same symmetric finite-time zero band.
     This treats small positive/negative finite-time residuals as zero,
     while retaining genuinely negative mean contraction. *)
  If[
   sumQ,
   cleanData[[All, 3]] =
    Map[
     If[NumericQ[#] && Abs[#] <= sumFloor, 0., #] &,
     cleanData[[All, 3]]
    ]
  ];

  centerZero =
   Which[
    centerZeroOption === Automatic,
    litMapDefaultCenterZeroQ[data, dataColumns],

    MemberQ[{True, False}, centerZeroOption],
    centerZeroOption,

    True,
    Return[Missing["InvalidCenterZero"]]
   ];

  valueRange =
   If[
    valueRangeOption === Automatic,
    litMapDefaultValueRange[data, dataColumns],
    valueRangeOption
   ];

  range =
   If[
    lyapunovQ && valueRange === Automatic,
    Module[{mx},
     mx = Max[cleanData[[All, 3]]];
     If[mx <= floor, mx = floor + Max[Abs[floor], 1.] 10^-6];
     {N[floor], N[mx]}
    ],
    makeScalarRange[
     cleanData[[All, 3]],
     centerZero,
     valueRange,
     dataColumns
    ]
   ];

  If[
   Head[range] === Missing,
   Return[range]
  ];

  {vmin, vmax} = range;

  If[
   scalingFunction === "Log" && (vmin <= 0 || vmax <= 0),
   Return[Missing["LogScalingRequiresPositiveRange"]]
  ];

  p1Range = MinMax[cleanData[[All, 1]]];
  p2Range = MinMax[cleanData[[All, 2]]];

  dx0 = safeStep[cleanData[[All, 1]]];
  dy0 = safeStep[cleanData[[All, 2]]];

  dx = squareFactor dx0;
  dy = squareFactor dy0;

  edgeForm =
   makeSquareEdgeForm[
    squareEdges,
    squareEdgeColor,
    squareEdgeOpacity,
    squareEdgeThickness
   ];

  colorFunction =
   makeScalarColorFunction[
    colorScheme,
    vmin,
    vmax,
    scalingFunction,
    p,
    colorReverse
   ];

  rectangles =
   makeRectangleMap[
    cleanData,
    colorFunction,
    dx,
    dy,
    edgeForm
   ];

  frameLabel =
   If[
    OptionValue[FrameLabel] === Automatic,
    makeDefaultFrameLabel[],
    OptionValue[FrameLabel]
   ];

  (* The frame is separated from the outermost cells by half a cell.
     The cell itself already extends by dx0/2 and dy0/2 around the
     sampled grid point, hence the full automatic extension is dx0,dy0. *)
  plotRange =
   If[
    OptionValue[PlotRange] === Automatic,
    {
     p1Range + {-dx0, dx0},
     p2Range + {-dy0, dy0}
    },
    OptionValue[PlotRange]
   ];

  frameTicks =
   If[
    OptionValue[FrameTicks] === Automatic,
    makeMapFrameTicks[cleanData[[All, 1]], cleanData[[All, 2]]],
    cleanFrameTicks[OptionValue[FrameTicks]]
   ];

  imagePadding = OptionValue[ImagePadding];

  basePlot =
   Graphics[
    rectangles,
    PlotRange -> plotRange,
    AspectRatio -> OptionValue[AspectRatio],
    ImageSize -> OptionValue[ImageSize],
    ImagePadding -> imagePadding,
    Frame -> OptionValue[Frame],
    Axes -> OptionValue[Axes],
    FrameTicks -> frameTicks,
    FrameStyle -> OptionValue[FrameStyle],
    BaseStyle -> OptionValue[BaseStyle],
    LabelStyle -> OptionValue[LabelStyle],
    FrameLabel -> frameLabel
   ];

  contourQ = TrueQ[OptionValue[Contours]];

  contourLevel =
   Which[
    OptionValue[ContourLevel] =!= Automatic,
    If[
     sumQ && OptionValue[ContourLevel] === 0 && sumFloor > 0,
     {-sumFloor, sumFloor},
     OptionValue[ContourLevel]
    ],

    lyapunovQ,
    threshold,

    sumQ,
    If[sumFloor > 0, {-sumFloor, sumFloor}, 0],

    TrueQ[centerZero],
    0,

    True,
    (vmin + vmax)/2
   ];

  plot =
   If[
    contourQ,

    contourPlot =
     makeContourPlot[
      cleanData,
      contourLevel,
      OptionValue[ContourStyle],
      OptionValue[InterpolationOrder],
      {p1Range, p2Range, {vmin, vmax}}
     ];

    Show[
     basePlot,
     contourPlot,
     PlotRange -> plotRange
    ],

    basePlot
   ];

  legendQ = TrueQ[OptionValue[PlotLegends]];

  legendLabel =
   If[
    OptionValue[LegendLabel] === Automatic,
    litMapDefaultLegendLabel[data, dataColumns],
    OptionValue[LegendLabel]
   ];

  legendLabelFontSize = OptionValue[LegendLabelFontSize];
  legendTicksFontSize = OptionValue[LegendTicksFontSize];
  legendTicksNumber = OptionValue[LegendTicksNumber];
  legendRow = TrueQ[OptionValue[LegendRow]];

  resultGraphic = If[
   legendQ,

   legend =
    If[
     legendRow,
     makeHorizontalLegend[
      colorScheme, vmin, vmax, scalingFunction, p, OptionValue[ImageSize], imagePadding,
      legendLabel, legendLabelFontSize, legendTicksFontSize,
      legendTicksNumber, colorReverse, makeScalarLegendTicks
     ],
     makeScalarLegend[
      colorScheme, vmin, vmax, scalingFunction, p, OptionValue[ImageSize], imagePadding,
      OptionValue[AspectRatio], legendLabel, legendLabelFontSize,
      legendTicksFontSize, legendTicksNumber, colorReverse
     ]
    ];

   Legended[
    plot,
    If[
     legendRow,
     Placed[legend, Top],
     Placed[Row[{Spacer[2], legend}], Right]
    ]
   ],

   plot
  ]
 ;

  If[TrueQ[imageExport],
   visualizationExportPDF[resultGraphic, "LIT", "PlotLITMap_" <> litQuantityFileTag[data, dataColumns], imageExport];
  ];

  resultGraphic
 ];
validLyapunovDiagramDataQ[data_] :=
 MatrixQ[data] &&
  Length[Dimensions[data]] == 2 &&
  Dimensions[data][[1]] >= 1 &&
  Dimensions[data][[2]] >= 4;

automaticYRange15[vals_, factor_: 1.5] :=
 Module[{ymin, ymax, center, halfRange},
  ymin = Min[Flatten[vals]];
  ymax = Max[Flatten[vals]];

  If[
   ymin == ymax,
   halfRange = 0.05 Max[Abs[ymin], 1.*^-12] factor/1.5;
   Return[{ymin - halfRange, ymax + halfRange}]
  ];

  center = (ymin + ymax)/2;
  halfRange = (ymax - ymin)/2;

  {
   center - factor halfRange,
   center + factor halfRange
  }
 ];

PlotLyapunovDiagram[
   data_,
   opts : OptionsPattern[]
] :=
 Module[
  {
   nExp,
   curves,
   colors,
   styles,
   plotStyle,
   legendStyles,
   plotLegends,
   legendPosition,
   legend,
   frameLabel,
   plotRange,
   rangeFactor,
   kyPlotRange,
   sumPlotRange,
   xmin,
   xmax,
   ymin,
   ymax,
   dy,
   defaultColors,
   plotOpts,
   spectrumPlot,
   kyPlot,
   sumPlot,
   showKY,
   showSum,
   imageExport
  },

  imageExport = OptionValue[ImageExport];
  If[! validVisualizationImageExportQ[imageExport], Return[Missing["InvalidImageExport"]]];

  If[
   ! validLyapunovDiagramDataQ[data],
   Return[Missing["InvalidLyapunovDiagramData"]]
  ];

  (* ComputeLyapunovDiagram stores {p, lambda1, ..., lambdan, DKY, sumLambda}. *)
  nExp = Dimensions[data][[2]] - 3;

  If[nExp < 1, Return[Missing["InvalidLyapunovDiagramData"]]];

  curves =
   Table[
    data[[All, {1, i + 1}]],
    {i, nExp}
   ];

  defaultColors = {
    Black,
    Darker[Blue, .2],
    Darker[Red, .2]
  };

  colors =
   Replace[
    OptionValue[ExponentColors],
    Automatic :>
     Table[
      If[
       i <= Length[defaultColors],
       defaultColors[[i]],
       ColorData[97][i]
      ],
      {i, nExp}
     ]
   ];

  If[
   ! ListQ[colors] || Length[colors] < nExp,
   colors =
    Table[
     If[
      i <= Length[defaultColors],
      defaultColors[[i]],
      ColorData[97][i]
     ],
     {i, nExp}
    ]
  ];

  styles =
   Table[
    Directive[colors[[i]], AbsoluteThickness[1.]],
    {i, nExp}
   ];

  plotStyle =
   Replace[
    OptionValue[PlotStyle],
    Automatic -> styles
   ];

  (* Explicitly thicker legend samples compensate PDF LineLegend rendering. *)
  legendStyles =
   Table[
    Directive[colors[[i]], AbsoluteThickness[1.5]],
    {i, nExp}
   ];

  legendPosition = OptionValue[LyapunovLegendPosition];
  plotLegends = OptionValue[PlotLegends];

  legend =
   If[
    plotLegends === Automatic,
    Placed[
     LineLegend[
      legendStyles,
      Table[Subscript["\[Lambda]", i], {i, nExp}],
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
    ],
    plotLegends
   ];

  frameLabel =
   Replace[
    OptionValue[FrameLabel],
    Automatic -> {None, Style["\[Lambda]", 16]}
   ];

  plotRange = OptionValue[PlotRange];
  rangeFactor = OptionValue[PlotRangeFactor];

  If[
    plotRange === Automatic,
    xmin = Min[data[[All, 1]]];
    xmax = Max[data[[All, 1]]];
    plotRange = {
      {xmin, xmax},
      automaticYRange15[data[[All, 2 ;; nExp + 1]], rangeFactor]
     };
   ];

  plotOpts =
   DeleteCases[
    FilterRules[
     Flatten[{opts}],
     Options[ListLinePlot]
    ],
    (Joined | Frame | Axes | AspectRatio | FrameLabel | FrameStyle |
       BaseStyle | LabelStyle | ImageSize | ImagePadding | PlotRange |
       PlotStyle | PlotLegends) -> _
   ];

  spectrumPlot = ListLinePlot[
   curves,
   Evaluate @ Sequence @@
    Join[
     plotOpts,
     {
      Joined -> OptionValue[Joined],
      Frame -> OptionValue[Frame],
      Axes -> OptionValue[Axes],
      AspectRatio -> OptionValue[AspectRatio],
      FrameStyle -> OptionValue[FrameStyle],
      BaseStyle -> OptionValue[BaseStyle],
      LabelStyle -> OptionValue[LabelStyle],
      ImageSize -> OptionValue[ImageSize],
      ImagePadding -> OptionValue[ImagePadding],
      PlotStyle -> plotStyle,
      PlotLegends -> legend,
      FrameLabel -> frameLabel,
      PlotRange -> plotRange
     }
    ]
  ];

  showKY = TrueQ[OptionValue[ShowKaplanYorkeDimension]];
  showSum = TrueQ[OptionValue[ShowLyapunovSum]];

  kyPlotRange = OptionValue[KaplanYorkePlotRange];
  If[
   kyPlotRange === Automatic,
   kyPlotRange = {
     All,
     automaticYRange15[data[[All, nExp + 2]], rangeFactor]
    };
  ];

  sumPlotRange = OptionValue[LyapunovSumPlotRange];
  If[
   sumPlotRange === Automatic,
   sumPlotRange = {
     All,
     automaticYRange15[data[[All, nExp + 3]], rangeFactor]
    };
  ];

  kyPlot = If[
    showKY,
    ListPlot[
     data[[All, {1, nExp + 2}]],
     Joined -> True,
     AspectRatio -> 0.7,
     Frame -> True,
     Axes -> False,
     ImageSize -> 400,
     FrameLabel -> {
       First[frameLabel],
       Style[Subscript["D", "KY"], 16]
     },
     FrameStyle -> Directive[Black, FontFamily -> "Times New Roman", FontSize -> 14, Thickness[0.0025]],
     LabelStyle -> Black,
     PlotStyle -> {Black, AbsoluteThickness[1.]},
     PlotRange -> kyPlotRange
    ],
    Nothing
   ];

  sumPlot = If[
    showSum,
    ListPlot[
     data[[All, {1, nExp + 3}]],
     Joined -> True,
     AspectRatio -> 0.7,
     Frame -> True,
     Axes -> False,
     ImageSize -> 400,
     FrameLabel -> {
       First[frameLabel],
       Style[Subscript["\[CapitalLambda]", "\[CapitalSigma]"], 16]
     },
     FrameStyle -> Directive[Black, FontFamily -> "Times New Roman", FontSize -> 14, Thickness[0.0025]],
     LabelStyle -> Black,
     PlotStyle -> {Black, AbsoluteThickness[1.]},
     PlotRange -> sumPlotRange
    ],
    Nothing
   ];

  If[TrueQ[imageExport],
   visualizationExportPDF[spectrumPlot, "Diagram", "PlotLyapunovDiagram_spectrum", imageExport];
   If[showKY, visualizationExportPDF[kyPlot, "Diagram", "PlotLyapunovDiagram_KY", imageExport]];
   If[showSum, visualizationExportPDF[sumPlot, "Diagram", "PlotLyapunovDiagram_DIV", imageExport]];
  ];

  If[showKY || showSum, Column[DeleteCases[{spectrumPlot, kyPlot, sumPlot}, Nothing]], spectrumPlot]
 ];

(* ------------------------------------------------------------ *)
(* Independent Lyapunov-map renderer                            *)
(* ------------------------------------------------------------ *)

PlotLyapunovMap[
   data_,
   opts : OptionsPattern[]
] :=
 Module[
  {
   threshold,
   floor,
   sumFloor,
   scalingFunction,
   p,
   colorScheme,
   colorReverse,
   centerZeroOption,
   centerZero,
   valueRangeOption,
   valueRange,
   squareFactor,
   squareEdges,
   squareEdgeThickness,
   squareEdgeOpacity,
   squareEdgeColor,
   dataColumns,
   cleanData,
   lyapunovQ,
   sumQ,
   range,
   vmin,
   vmax,
   p1Range,
   p2Range,
   dx0,
   dy0,
   dx,
   dy,
   edgeForm,
   colorFunction,
   rectangles,
   basePlot,
   contourQ,
   contourLevel,
   contourPlot,
   plot,
   frameLabel,
   plotRange,
   legendQ,
   legendLabel,
   legendLabelFontSize,
   legendTicksFontSize,
   legendTicksNumber,
   legendRow,
   legend,
   imagePadding,
   frameTicks,
   imageExport,
   resultGraphic
  },

  imageExport = OptionValue[ImageExport];
  If[! validVisualizationImageExportQ[imageExport], Return[Missing["InvalidImageExport"]]];

  If[
   ! validLyapunovMapDataQ[data],
   Return[Missing["InvalidLyapunovMapData"]]
  ];

  dataColumns = OptionValue[DataColumns];

  If[
   ! validDataColumnsQ[data, dataColumns],
   Return[Missing["InvalidDataColumns"]]
  ];

  threshold = OptionValue[LyapunovThreshold];
  floor = OptionValue[LyapunovFloor];
  sumFloor = OptionValue[SumFloor];
  scalingFunction = OptionValue[ScalingFunction];
  p = OptionValue[ScalingFactor];
  colorScheme = OptionValue[ColorScheme];
  colorReverse = OptionValue[ColorReverse];
  centerZeroOption = OptionValue[CenterZero];
  valueRangeOption = OptionValue[ValueRange];
  squareFactor = OptionValue[SquareSizeFactor];
  squareEdges = OptionValue[SquareEdges];
  squareEdgeThickness = OptionValue[SquareEdgeThickness];
  squareEdgeOpacity = OptionValue[SquareEdgeOpacity];
  squareEdgeColor = OptionValue[SquareEdgeColor];

  lyapunovQ = litMapLyapunovQuantityQ[data, dataColumns];
  sumQ = litMapSumQuantityQ[data, dataColumns];

  If[
   lyapunovQ && (! NumericQ[threshold] || threshold <= 0),
   Return[Missing["InvalidLyapunovThreshold"]]
  ];

  If[
   lyapunovQ && (! NumericQ[floor] || floor < 0),
   Return[Missing["InvalidLyapunovFloor"]]
  ];

  If[
   sumQ && (! NumericQ[sumFloor] || sumFloor < 0),
   Return[Missing["InvalidSumFloor"]]
  ];

  If[
   ! MemberQ[{"Power", "Log"}, scalingFunction],
   Return[Missing["InvalidScalingFunction"]]
  ];

  If[
   ! NumericQ[p] || p <= 0,
   Return[Missing["InvalidScalingFactor"]]
  ];

  If[
   ! NumericQ[squareFactor] || squareFactor <= 0,
   Return[Missing["InvalidSquareSizeFactor"]]
  ];

  If[
   ! NumericQ[squareEdgeThickness] || squareEdgeThickness < 0,
   Return[Missing["InvalidSquareEdgeThickness"]]
  ];

  If[
   ! NumericQ[squareEdgeOpacity] ||
    squareEdgeOpacity < 0 ||
    squareEdgeOpacity > 1,
   Return[Missing["InvalidSquareEdgeOpacity"]]
  ];

  cleanData = cleanScalarData[data, dataColumns];

  If[
   Length[cleanData] == 0,
   Return[Missing["NoValidLyapunovMapData"]]
  ];

  (* Lyapunov thresholding is applied only to genuine Lyapunov columns. *)
  If[
   lyapunovQ,
   cleanData[[All, 3]] =
    Map[
     If[NumericQ[#] && # <= threshold, N[floor], #] &,
     cleanData[[All, 3]]
    ]
  ];

  (* For signed Lyapunov-sum data,
     SumFloor defines the same symmetric finite-time zero band.
     This treats small positive/negative finite-time residuals as zero,
     while retaining genuinely negative mean contraction. *)
  If[
   sumQ,
   cleanData[[All, 3]] =
    Map[
     If[NumericQ[#] && Abs[#] <= sumFloor, 0., #] &,
     cleanData[[All, 3]]
    ]
  ];

  centerZero =
   Which[
    centerZeroOption === Automatic,
    litMapDefaultCenterZeroQ[data, dataColumns],

    MemberQ[{True, False}, centerZeroOption],
    centerZeroOption,

    True,
    Return[Missing["InvalidCenterZero"]]
   ];

  valueRange =
   If[
    valueRangeOption === Automatic,
    litMapDefaultValueRange[data, dataColumns],
    valueRangeOption
   ];

  range =
   If[
    lyapunovQ && valueRange === Automatic,
    Module[{mx},
     mx = Max[cleanData[[All, 3]]];
     If[mx <= floor, mx = floor + Max[Abs[floor], 1.] 10^-6];
     {N[floor], N[mx]}
    ],
    makeScalarRange[
     cleanData[[All, 3]],
     centerZero,
     valueRange,
     dataColumns
    ]
   ];

  If[
   Head[range] === Missing,
   Return[range]
  ];

  {vmin, vmax} = range;

  If[
   scalingFunction === "Log" && (vmin <= 0 || vmax <= 0),
   Return[Missing["LogScalingRequiresPositiveRange"]]
  ];

  p1Range = MinMax[cleanData[[All, 1]]];
  p2Range = MinMax[cleanData[[All, 2]]];

  dx0 = safeStep[cleanData[[All, 1]]];
  dy0 = safeStep[cleanData[[All, 2]]];

  dx = squareFactor dx0;
  dy = squareFactor dy0;

  edgeForm =
   makeSquareEdgeForm[
    squareEdges,
    squareEdgeColor,
    squareEdgeOpacity,
    squareEdgeThickness
   ];

  colorFunction =
   makeScalarColorFunction[
    colorScheme,
    vmin,
    vmax,
    scalingFunction,
    p,
    colorReverse
   ];

  rectangles =
   makeRectangleMap[
    cleanData,
    colorFunction,
    dx,
    dy,
    edgeForm
   ];

  frameLabel =
   If[
    OptionValue[FrameLabel] === Automatic,
    makeDefaultFrameLabel[],
    OptionValue[FrameLabel]
   ];

  (* The frame is separated from the outermost cells by half a cell.
     The cell itself already extends by dx0/2 and dy0/2 around the
     sampled grid point, hence the full automatic extension is dx0,dy0. *)
  plotRange =
   If[
    OptionValue[PlotRange] === Automatic,
    {
     p1Range + {-dx0, dx0},
     p2Range + {-dy0, dy0}
    },
    OptionValue[PlotRange]
   ];

  frameTicks =
   If[
    OptionValue[FrameTicks] === Automatic,
    Automatic,
    cleanFrameTicks[OptionValue[FrameTicks]]
   ];

  imagePadding = OptionValue[ImagePadding];

  basePlot =
   Graphics[
    rectangles,
    PlotRange -> plotRange,
    AspectRatio -> OptionValue[AspectRatio],
    ImageSize -> OptionValue[ImageSize],
    ImagePadding -> imagePadding,
    Frame -> OptionValue[Frame],
    Axes -> OptionValue[Axes],
    FrameTicks -> frameTicks,
    FrameStyle -> OptionValue[FrameStyle],
    BaseStyle -> OptionValue[BaseStyle],
    LabelStyle -> OptionValue[LabelStyle],
    FrameLabel -> frameLabel
   ];

  contourQ = TrueQ[OptionValue[Contours]];

  contourLevel =
   Which[
    OptionValue[ContourLevel] =!= Automatic,
    If[
     sumQ && OptionValue[ContourLevel] === 0 && sumFloor > 0,
     {-sumFloor, sumFloor},
     OptionValue[ContourLevel]
    ],

    lyapunovQ,
    threshold,

    sumQ,
    If[sumFloor > 0, {-sumFloor, sumFloor}, 0],

    TrueQ[centerZero],
    0,

    True,
    (vmin + vmax)/2
   ];

  plot =
   If[
    contourQ,

    contourPlot =
     makeContourPlot[
      cleanData,
      contourLevel,
      OptionValue[ContourStyle],
      OptionValue[InterpolationOrder],
      {p1Range, p2Range, {vmin, vmax}}
     ];

    Show[
     basePlot,
     contourPlot,
     PlotRange -> plotRange
    ],

    basePlot
   ];

  legendQ = TrueQ[OptionValue[PlotLegends]];

  legendLabel =
   If[
    OptionValue[LegendLabel] === Automatic,
    litMapDefaultLegendLabel[data, dataColumns],
    OptionValue[LegendLabel]
   ];

  legendLabelFontSize = OptionValue[LegendLabelFontSize];
  legendTicksFontSize = OptionValue[LegendTicksFontSize];
  legendTicksNumber = OptionValue[LegendTicksNumber];
  legendRow = TrueQ[OptionValue[LegendRow]];

  resultGraphic = If[
   legendQ,

   legend =
    If[
     legendRow,
     makeHorizontalLegend[
      colorScheme, vmin, vmax, scalingFunction, p, OptionValue[ImageSize], imagePadding,
      legendLabel, legendLabelFontSize, legendTicksFontSize,
      legendTicksNumber, colorReverse, makeScalarLegendTicks
     ],
     makeScalarLegend[
      colorScheme, vmin, vmax, scalingFunction, p, OptionValue[ImageSize], imagePadding,
      OptionValue[AspectRatio], legendLabel, legendLabelFontSize,
      legendTicksFontSize, legendTicksNumber, colorReverse
     ]
    ];

   Legended[
    plot,
    If[
     legendRow,
     Placed[legend, Top],
     Placed[Row[{Spacer[2], legend}], Right]
    ]
   ],

   plot
  ]
 ;

  If[TrueQ[imageExport],
   visualizationExportPDF[resultGraphic, "LyapunovMap", "PlotLyapunovMap_" <> mapQuantityFileTag[data, dataColumns], imageExport];
  ];

  resultGraphic
 ];
validLyapunovDiagramDataQ[data_] :=
 MatrixQ[data] &&
  Length[Dimensions[data]] == 2 &&
  Dimensions[data][[1]] >= 1 &&
  Dimensions[data][[2]] >= 4;

(* ------------------------------------------------------------ *)
(* Backward-compatible scalar-map wrapper                       *)
(* ------------------------------------------------------------ *)

PlotScalarMap[
   data_,
   opts : OptionsPattern[]
] :=
 PlotLITMap[
  data,
  opts
 ];

Protect[
 PlotLyapunovDiagram,
 PlotLyapunovMap,
 PlotLITMap,
 PlotScalarMap,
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
 LegendLabelFontSize,
 LegendTicksFontSize,
 LegendRow,
 DataColumns,
 CenterZero,
 ValueRange
];
