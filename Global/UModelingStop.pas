unit UModelingStop;

interface

Uses
  SysUtils, USystem, SystemPlus, wiTypes, WinterSupport, WinterSupport2, IntTypes,
  CorpusModel;

// Реализация точек останова и прочих
Type
  // Абстрактный элемент точек останова
  TModelingStopItem = class
    TraceType : TTraceType;

    Function  IsStoping : boolean; virtual; abstract;
    Procedure DeletePtr(P : Pointer); virtual; abstract;
  End;

  // Окна Winter'a
  TWinterModelingStopItem = class(TModelingStopItem)
    Corpus : TDLLLinker;
    Window : IWinterWindow;
    Counter  : integer;
    {$IFDEF NewWInter}
    CPU : pointer;
    {$ENDIF}

    Function    IsStoping : boolean; override;
    Procedure   DeletePtr(P : Pointer); override;
    Constructor Create(aCorpus : TDLLLinker; {$IFDEF NewWInter}aCPU : pointer{$ELSE}Var aWindow : IWinterWindow{$ENDIF}; aTrace : TTraceType);
    Destructor  Destroy; override;
  End;

implementation

Function    TWinterModelingStopItem.IsStoping : boolean;
Begin
  {$IFDEF WithWInter}
  {$IFDEF IEESD2000}
  Result:=True;
  Corpus.ClearMemSrcView;
  Case TraceType of
    ttTrace :
      begin
        TraceType:=ttEmpty;
        exit;
      end;
    ttTraceOver :
      begin
        if Corpus.LastInstr in [itCall,itICall] then
          begin
            TraceType:=ttTraceUntilReturn;
            Inc(Counter);
          end
        else begin TraceType:=ttEmpty; exit; end;
      end;
    ttTraceUntilReturn :
      begin
        if Corpus.LastInstr in [itCall,itICall] then Inc(Counter)
          else
        if Corpus.LastInstr in [itRet,itIRet] then Dec(Counter);
        if Counter=0 then
          begin
            Counter:=1;
            TraceType:=ttEmpty; exit;
          end; 
      end;
  end;

  {$IFNDEF NewWInter}
  if Window.IsStoping<>0 then exit;
  {$ELSE}
//  if WInterBeforeExecute(CPU)<>0 then exit;
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
  Result:=False;
End;

Procedure   TWinterModelingStopItem.DeletePtr(P : Pointer);
Begin
  if P=Pointer(Window) then Free;
End;

Constructor TWinterModelingStopItem.Create;
Begin
  Inherited Create;
  Corpus:=aCorpus;
  {$IFDEF NewWInter}
  CPU:=aCPU;
  {$ELSE}
  Window:=aWindow;
  {$ENDIF}
  TraceType:=aTrace;
  if TraceType=ttTraceUntilReturn then Counter:=1;
  Corpus.AddWindow(Self);
End;

Destructor  TWinterModelingStopItem.Destroy;
Begin
  Corpus.DebugWindows.DeleteItem(Self);
  Window:=nil;
  Inherited;
End;

end.
