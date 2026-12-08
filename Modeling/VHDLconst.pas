unit VHDLconst;

interface

uses
  VHDL_Engine;

Const // соответствие констант (индекс) моделируемым значениям
  LogicStateSymbols : array[lsU..lsN] of char = ('U','X','0','1','Z','W','L','H','-');
  SymbolsLogicState : array[#0..#255] of TLogicState = (
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsN,lsX,lsX,
    ls0,ls1,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsH,lsX,lsX,lsX,lsL,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsU,lsX,lsW,lsX,lsX,lsZ,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsW,lsX,lsX,lsX,lsW,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsU,lsX,lsW,lsX,lsX,lsZ,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,
    lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX,lsX);

  { TODO : not_table - filled by arms!!! }  
  not_table : array[Low(TLogicState)..High(TLogicState)] of TLogicState =
    //      ////////////////////////////////////////////////////
    //      |  U    X    0    1    Z    W    L    H    -
    //      ////////////////////////////////////////////////////
            ( lsU, lsU, ls1, ls0, lsU, lsU, ls1, ls0, lsU );  //

  and_table : TLogicTable = (
    //      ////////////////////////////////////////////////////
    //      |  U    X    0    1    Z    W    L    H    -         |   |
    //      ////////////////////////////////////////////////////
            ( lsU, lsU, ls0, lsU, lsU, lsU, ls0, lsU, lsU ),  // | U |
            ( lsU, lsX, ls0, lsX, lsX, lsX, ls0, lsX, lsX ),  // | X |
            ( ls0, ls0, ls0, ls0, ls0, ls0, ls0, ls0, ls0 ),  // | 0 |
            ( lsU, lsX, ls0, ls1, lsX, lsX, ls0, ls1, lsX ),  // | 1 |
            ( lsU, lsX, ls0, lsX, lsX, lsX, ls0, lsX, lsX ),  // | Z |
            ( lsU, lsX, ls0, lsX, lsX, lsX, ls0, lsX, lsX ),  // | W |
            ( ls0, ls0, ls0, ls0, ls0, ls0, ls0, ls0, ls0 ),  // | L |
            ( lsU, lsX, ls0, ls1, lsX, lsX, ls0, ls1, lsX ),  // | H |
            ( lsU, lsX, ls0, lsX, lsX, lsX, ls0, lsX, lsX )   // | - |
    );
    // truth table for "or" function
  or_table : TLogicTable = (
    //      ////////////////////////////////////////////////////
    //      |  U    X    0    1    Z    W    L    H    -         |   |
    //      ////////////////////////////////////////////////////
            ( lsU, lsU, lsU, ls1, lsU, lsU, lsU, ls1, lsU ),  // | U |
            ( lsU, lsX, lsX, ls1, lsX, lsX, lsX, ls1, lsX ),  // | X |
            ( lsU, lsX, ls0, ls1, lsX, lsX, ls0, ls1, lsX ),  // | 0 |
            ( ls1, ls1, ls1, ls1, ls1, ls1, ls1, ls1, ls1 ),  // | 1 |
            ( lsU, lsX, lsX, ls1, lsX, lsX, lsX, ls1, lsX ),  // | Z |
            ( lsU, lsX, lsX, ls1, lsX, lsX, lsX, ls1, lsX ),  // | W |
            ( lsU, lsX, ls0, ls1, lsX, lsX, ls0, ls1, lsX ),  // | L |
            ( ls1, ls1, ls1, ls1, ls1, ls1, ls1, ls1, ls1 ),  // | H |
            ( lsU, lsX, lsX, ls1, lsX, lsX, lsX, ls1, lsX )   // | - |
    );
    // truth table for "xor" function
  xor_table : TLogicTable = (
    //      ////////////////////////////////////////////////////
    //      |  U    X    0    1    Z    W    L    H    -         |   |
    //      ////////////////////////////////////////////////////
            ( lsU, lsU, lsU, lsU, lsU, lsU, lsU, lsU, lsU ),  // | U |
            ( lsU, lsX, lsX, lsX, lsX, lsX, lsX, lsX, lsX ),  // | X |
            ( lsU, lsX, ls0, ls1, lsX, lsX, ls0, ls1, lsX ),  // | 0 |
            ( lsU, lsX, ls1, ls0, lsX, lsX, ls1, ls0, lsX ),  // | 1 |
            ( lsU, lsX, lsX, lsX, lsX, lsX, lsX, lsX, lsX ),  // | Z |
            ( lsU, lsX, lsX, lsX, lsX, lsX, lsX, lsX, lsX ),  // | W |
            ( lsU, lsX, ls0, ls1, lsX, lsX, ls0, ls1, lsX ),  // | L |
            ( lsU, lsX, ls1, ls0, lsX, lsX, ls1, ls0, lsX ),  // | H |
            ( lsU, lsX, lsX, lsX, lsX, lsX, lsX, lsX, lsX )   // | - |
    );

implementation

end.
