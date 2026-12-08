{ RX.INC - minimal replacement of the RX Library include file.
  Defines version symbols for Delphi 3/4/5/6/7 and C++Builder,
  so that RX units (StrUtils.pas etc.) can be compiled without
  a full RX Library installation. }

{$IFDEF BCB}
  {$DEFINE CBUILDER}
{$ENDIF}

{$IFDEF VER100}   { Delphi 3 }
  {$DEFINE RX_D3}
{$ENDIF}

{$IFDEF VER120}   { Delphi 4 }
  {$DEFINE RX_D3}
  {$DEFINE RX_D4}
{$ENDIF}

{$IFDEF VER130}   { Delphi 5 }
  {$DEFINE RX_D3}
  {$DEFINE RX_D4}
  {$DEFINE RX_D5}
{$ENDIF}

{$IFDEF VER140}   { Delphi 6 }
  {$DEFINE RX_D3}
  {$DEFINE RX_D4}
  {$DEFINE RX_D5}
  {$DEFINE RX_D6}
{$ENDIF}

{$IFDEF VER150}   { Delphi 7 }
  {$DEFINE RX_D3}
  {$DEFINE RX_D4}
  {$DEFINE RX_D5}
  {$DEFINE RX_D6}
  {$DEFINE RX_D7}
{$ENDIF}
