(* ::Package:: *)

(* ::Package:: *)
(**)


Unprotect[
 PlotLyapunovMap,
 PlotLITMap,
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
 DataColumns
];

Options[PlotLyapunovMap] = {
   LyapunovThreshold -> 0.008,
   LyapunovFloor -> 0.001,
   ScalingFactor -> 2,
   ColorScheme -> "DarkRainbow",
   SquareSizeFactor -> 1,
   SquareEdges -> False,
   SquareEdgeThickness -> 0.001,
   SquareEdgeOpacity -> 0.4,
   SquareEdgeColor -> Black,
   Contours -> True,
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
     FontSize -> 13,
     Thickness[0.0025]
   ],
   BaseStyle -> {
     FontFamily -> "Times New Roman",
     FontSize -> 13
   },
   LabelStyle -> Black,
   AspectRatio -> 1,
   ImageSize -> 300,
   ImagePadding -> {{40,0},{40,10}},
   PlotRange -> Automatic,
   PlotLegends -> True,
   LegendLabel -> "\!\(\*SubscriptBox[\(\[Lambda]\), \(1\)]\)",
   LegendTicksNumber -> 5,
   DataColumns -> {1, 2, 3}
};

Options[PlotLITMap] = Options[PlotLyapunovMap];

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

scaledValue[\[Lambda]_, A_, B_, c_] :=
 Module[
  {v},
  
  If[
   ! NumericQ[\[Lambda]] || \[Lambda] <= 0 || B <= A,
   Return[0]
  ];
  
  v = (Log[\[Lambda]/A]/Log[B/A])^c;
  
  Clip[v, {0, 1}]
 ];
 formatLegendValue[x_?NumericQ] :=
 Module[
  {p, y, digits},
  
  If[x == 0, Return["0"]];
  
  p = Floor[Log10[Abs[x]]];
  y = Round[x, N[10^p]];
  digits = Max[0, -p];
  
  ToString[
   NumberForm[
    y,
    {Infinity, digits},
    NumberPadding -> {"", ""},
    NumberPoint -> "."
   ],
   StandardForm
  ]
 ];
 
makeLegendTicks[A_, B_, c_, n_Integer] :=
 Module[
  {svals, vals},
  
  If[
   B <= A,
   Return[
    {
     {0, formatLegendValue[A]},
     {1, formatLegendValue[B]}
    }
   ]
  ];
  
  svals = N@Range[0, 1, 1/Max[n, 1]];
  
  vals = A (B/A)^(svals^(1/c));
  
  Table[
   {
    svals[[i]],
    If[
     i == 1,
     formatLegendValue[A],
     formatLegendValue[vals[[i]]]
    ]
   },
   {i, Length[svals]}
  ]
 ];

makeColorFunction[colorScheme_, A_, B_, c_] :=
 Function[
  \[Lambda],
  ColorData[colorScheme][scaledValue[\[Lambda], A, B, c]]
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
  Contours -> {level},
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
   c_,
   imageSize_,
   imagePadding_,
   aspectRatio_,
   legendLabel_,
   legendTicksNumber_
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
  labelX = barWidth + tickLength + 28;
  legendWidth = labelX + 25;

  ticks =
   makeLegendTicks[
    A,
    B,
    c,
    legendTicksNumber
   ];

  nStrips = 1000;

  strips =
   Raster[
    Table[
     {
      List @@
       ColorConvert[
        ColorData[colorScheme][N[i/(nStrips - 1)]],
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
         FontSize -> 11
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
       FontSize -> 15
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

PlotLyapunovMap[
   data_,
   opts : OptionsPattern[]
] :=
 Module[
  {
   threshold,
   floor,
   c,
   colorScheme,
   squareFactor,
   squareEdges,
   squareEdgeThickness,
   squareEdgeOpacity,
   squareEdgeColor,
   dataColumns,
   cleanData,
   A,
   B,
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
   legendTicksNumber,
   legend,
   imagePadding
  },
  
  If[
   ! validLyapunovMapDataQ[data],
   Return[Missing["InvalidLyapunovMapData"]]
  ];
  
  threshold = OptionValue[LyapunovThreshold];
  floor = OptionValue[LyapunovFloor];
  c = OptionValue[ScalingFactor];
  colorScheme = OptionValue[ColorScheme];
  squareFactor = OptionValue[SquareSizeFactor];
  squareEdges = OptionValue[SquareEdges];
  squareEdgeThickness = OptionValue[SquareEdgeThickness];
  squareEdgeOpacity = OptionValue[SquareEdgeOpacity];
  squareEdgeColor = OptionValue[SquareEdgeColor];
  dataColumns = OptionValue[DataColumns];
  
  If[
   ! validDataColumnsQ[data, dataColumns],
   Return[Missing["InvalidDataColumns"]]
  ];
  
  If[
   ! NumericQ[threshold] || threshold <= 0,
   Return[Missing["InvalidLyapunovThreshold"]]
  ];
  
  If[
   ! NumericQ[floor] || floor <= 0,
   Return[Missing["InvalidLyapunovFloor"]]
  ];
  
  If[
   ! NumericQ[c] || c <= 0,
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
  
  cleanData = cleanLyapunovData[data, dataColumns, threshold, floor];
  
  A = floor;
  B = Max[cleanData[[All, 3]]];
  
  If[B <= A, B = 1.01 A];
  
  p1Range = MinMax[cleanData[[All, 1]]];
  p2Range = MinMax[cleanData[[All, 2]]];
  
  dx0 = 1.5 safeStep[cleanData[[All, 1]]];
  dy0 = 1.5 safeStep[cleanData[[All, 2]]];
  
  dx = squareFactor dx0;
  dy = squareFactor dy0;
  
  edgeForm =
   makeSquareEdgeForm[
    squareEdges,
    squareEdgeColor,
    squareEdgeOpacity,
    squareEdgeThickness
   ];
  
  colorFunction = makeColorFunction[colorScheme, A, B, c];
  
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
  
  plotRange =
   If[
    OptionValue[PlotRange] === Automatic,
    {
     p1Range + {-dx, dx},
     p2Range + {-dy, dy}
    },
    OptionValue[PlotRange]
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
    FrameTicks -> OptionValue[FrameTicks],
    FrameStyle -> OptionValue[FrameStyle],
    BaseStyle -> OptionValue[BaseStyle],
    LabelStyle -> OptionValue[LabelStyle],
    FrameLabel -> frameLabel
   ];
  
  contourQ = TrueQ[OptionValue[Contours]];
  
  contourLevel =
   If[
    OptionValue[ContourLevel] === Automatic,
    threshold,
    OptionValue[ContourLevel]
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
      {p1Range, p2Range, {A, B}}
     ];
    
    Show[
     basePlot,
     contourPlot,
     PlotRange -> plotRange
    ],
    
    basePlot
   ];
  
  legendQ = TrueQ[OptionValue[PlotLegends]];
  legendLabel = OptionValue[LegendLabel];
  legendTicksNumber = OptionValue[LegendTicksNumber];
  
  If[
   legendQ,
   
   legend =
    makeLyapunovLegend[
     colorScheme,
     A,
     B,
     c,
     OptionValue[ImageSize],
     imagePadding,
     OptionValue[AspectRatio],
     legendLabel,
     legendTicksNumber
    ];
   
   Legended[
    plot,
    Placed[Row[
   {
    Spacer[12],
    legend
   }
  ], Right]
   ],
   
   plot
  ]
 ];

PlotLITMap[
   data_,
   opts : OptionsPattern[]
] :=
 Module[
  {userOptions},
  
  userOptions = {opts};
  
  PlotLyapunovMap[
   data,
   Sequence @@ Join[
     {
      SquareEdges -> True,
      Contours -> False,
      LegendLabel -> "\!\(\*SubscriptBox[\(\[Lambda]\), \(1,max\)]\)"
     },
     userOptions
   ]
  ]
 ];

Protect[
 PlotLyapunovMap,
 PlotLITMap,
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
 DataColumns
];
