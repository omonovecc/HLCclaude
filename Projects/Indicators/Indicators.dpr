library Indicators;

uses
  SysUtils,
  Windows,
  Messages,
  Forms,
  Classes,
  IntTypes in '..\Units\IntTypes.pas',
  BaseExtModel in '..\Units\BaseExtModel.pas',
  SystemPlus in '..\Units\SystemPlus.pas',
  UViewerForm in 'UViewerForm.pas' {FormViewer},
  USSIDesigner in 'USSIDesigner.pas' {FormSIIDesigner},
  UExtParameterTypes in '..\Units\UExtParameterTypes.pas',
  UExtDesigner in '..\Units\UExtDesigner.pas',
  UIndicators in 'UIndicators.pas',
  UScaleDesigner in 'UScaleDesigner.pas' {FormScaleDesigner},
  UColorRangeForm in 'UColorRangeForm.pas' {FormColorRange},
  UMatrixDesigner in 'UMatrixDesigner.pas' {FormMatrixDesigner},
  UExtDesignerExt in '..\Units\UExtDesignerExt.pas',
  IntTypesExt in '..\Units\IntTypesExt.pas';

{$R *.RES}
Const
  CountForm : integer = 0;
  TempStr   : string = '';

//////////////////// TIndicator ////////////////////
Type
  TIndicator = class(TBaseModel, IGeneralControl, IFormControl)
  private
    Function    HandleEvent(var Message: TMessage) : boolean;

    Function    _SaveDesktop : PChar;                                      stdcall;
    Procedure   _LoadDesktop(S : PChar);                                   stdcall;

    Function    _GetCaption : PChar;                                       stdcall;
    Procedure   _GetBounds(var R : TRect);                                 stdcall;
    Procedure   _SetBounds(var B : TRect);                                     stdcall;
    Function    _GetType : integer;                                        stdcall;
    Procedure   _BringToFront;                                             stdcall;
    Function    _GetActive : boolean;                                      stdcall;
    Function    _GetVisible : boolean;                                     stdcall;
    Procedure   _SetVisible(F : boolean);                                  stdcall;
  public
    FForm : TForm;
    ISC   : ISystemControl;
    Procedure   ShowForms;                                                           override;
    Procedure   OnDestroy;                                                           override;
    Procedure   AfterCreate;                                                         override;
    Procedure   OnChangedTime(T : TTime);                                            virtual;
  end;

//////////////////// TIndicator ////////////////////
Function    TIndicator._GetCaption : PChar;
begin
  Result:=StrToPChar(FForm.Caption);
end;

Procedure   TIndicator._GetBounds(var R : TRect);
begin
  R:=FForm.BoundsRect;
end;

Procedure   TIndicator._SetBounds(var B : TRect);
begin
  FForm.Left:=B.Left;
  FForm.Top:=B.Top;
end;

Function    TIndicator._GetType : integer;
begin
  Result:=ftIndicator;
end;

Procedure   TIndicator._BringToFront;
begin
  FForm.Show;
  FForm.BringToFront;
end;

Function    TIndicator._GetActive : boolean;
begin
  Result:=FForm.Active;
end;

Function    TIndicator._GetVisible : boolean;
begin
  Result:=FForm.Visible;
end;

Procedure   TIndicator._SetVisible(F : boolean);
begin
  FForm.Visible:=F;
end;

Function    TIndicator._SaveDesktop : PChar;
var S : string;
begin
  S:=
    'Left='   +IntToStr(FForm.Left)+#13#10+
    'Top='    +IntToStr(FForm.Top )+#13#10+
    'Visible='+IntToStr(Byte(FForm.Visible))+#13#10;
  Result:=StrToPChar(S);
end;

Procedure   TIndicator._LoadDesktop(S : PChar);
var SL : TStringList;
begin
  SL:=TStringList.Create;
  try
    SL.Text:=S;
    FForm.Left   :=StrToIntDef(SL.Values['Left'],FForm.Left);
    FForm.Top    :=StrToIntDef(SL.Values['Top'],FForm.Top);
    FForm.Visible:=StrToIntDef(SL.Values['Visible'],Byte(FForm.Visible))<>0;
  finally
    SL.Free;
  end;
end;

Function    TIndicator.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  case Message.MSG of
    cmTimeChanging : OnChangedTime(PTime(Message.WParam)^);
  end;             
end;

Procedure   TIndicator.ShowForms;
begin
  if Assigned(FForm) then FForm.Show;
end;

Procedure   TIndicator.OnDestroy;
var IFC : IFormControl;
begin
  if Assigned(ISC) then
    begin
      IFC:=Self;
      ISC.sysctrlUnRegisterWindow(IFC);
    end;
  Application.UnHookMainWindow(HandleEvent);
  if Assigned(FForm) then
    begin
      FForm.Release;
      FForm:=nil;
      Application.ProcessMessages;
    end;
  Dec(CountForm);
  if CountForm=0 then Application.Handle:=0;
  Inherited;
end;

Procedure   TIndicator.AfterCreate;
var IFC : IFormControl;
begin
  Application.HookMainWindow(HandleEvent);
  HLCCAD.QueryInterface(GID_ISystemControl,ISC);
  if Assigned(ISC) then
    begin
      IFC:=Self;
      ISC.sysctrlRegisterWindow(IFC);
    end;
end;

Procedure   TIndicator.OnChangedTime(T : TTime);
begin
end;

//////////////////// TSSI ////////////////////
type
  TSSI = class(TIndicator)
    DP   : TList;
    DI   : TList;
    DH   : TList;
    E    : pointer;
    VE   : PChar;
    VLE  : string;
    HE   : IHistory;
    Form : TFormViewer;
    Data  : TIData;

    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Destructor  Destroy;                                                             override;
    Procedure   AutoStart;                                                           override;
    Procedure   OnChanged;                                                           override;
    Procedure   AfterCreate;                                                         override;
    Procedure   OnChangedTime(T : TTime);                                            override;
  End;

Constructor TSSI.Create(aHLCCAD: IHLCCAD; aAction : integer);
var
  I,K : integer;
  P   : pointer;
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  K:=HLCCAD.GetContactCount;

  if Not FindExistContacts([@E],['E'],mtIn) then Exit;
  if Assigned(E) then
    begin
      Dec(K);
      VE:=HLCCAD.GetContactValue(E);
    end;

  if K=0 then
    Begin Valid:=False; HLCCAD.ErrorMsg(erContactsCount,nil); Exit; End;
  DI:=TList.Create;
  DH:=TList.Create;
  DP:=TList.Create;
  For I:=1 to K do
    begin
      if Not FindContacts([@P],['I'+IntToStr(I)],mtIn) then Exit;
      DP.Add(P);
      DI.Add(HLCCAD.GetContactValue(P));
    end;

  SetLength(VLE,DI.Count); FillChar(VLE[1],DI.Count,'0');

  HLCCAD.GetDeviceParamValue('Designer',P,I);
  if not InitIDataFrom(dtScale,Data,I,P) then
    begin Valid := false; HLCCAD.ErrorMsg(erParameters, nil); exit; end;

  Name:='SSI';
end;

Procedure   TSSI.AutoStart;
var
  I   : integer;
  CH  : IHistory;
begin
  // Get history objects
  For I:=DP.Count-1 downto 0 do
    begin
      GetHistory(DP.List[I],CH);
      DH.Add(Pointer(CH));
    end;
  if Assigned(E) then
    GetHistory(E,HE);
end;

Procedure   TSSI.AfterCreate;
begin
  // Creat form
  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;
  Inc(CountForm);
  Form:=TFormViewer.Create_(TSSIImage.Create(ExtractFilePath(HLCCAD.GetModelPath),dtSegments,@Data));
  if Not Assigned(Form) then Exit;
  FForm:=Form;
  Form.IImage.SetCount(DI.Count);
  Form.Show;
  Form.Fresh(nil);
  Inherited;
end;

Destructor  TSSI.Destroy;
begin
  DI.Free;
  DH.Free;
  HE:=nil;
  FreeIData(Data);
  inherited;
end;

Procedure   TSSI.OnChanged;
var I : integer;
begin
  For I:=0 to DI.Count-1 do
    begin
      if Assigned(E) then
        if VE[I]='0' then Continue;
      Form.IImage.SetInfo(DI.Count-1-I,PBinStrToInt(DI.List[I]))
    end;
  Form.Fresh(nil);
end;

Procedure   TSSI.OnChangedTime(T : TTime);
var
  I  : integer;
  CH : IHistory;
  TT : TTime;
  V  : string;
begin
  // Check enabled line
  if Assigned(HE) then
    begin
      HE.HGoToTime(T,0);
      V:=HE.HGetCurrent(TT,TT);
    end;
  // Draw history value
  For I:=0 to DH.Count-1 do
    begin
      if Assigned(HE) then
        if V[I+1]='0' then Continue;
      CH:=IHistory(DH.List[I]);
      if Not Assigned(CH) then Continue;
      try
        CH.HGoToTime(T,0);
        Form.IImage.SetInfo(DI.Count-1-I,PBinStrToInt(CH.HGetCurrent(TT,TT)));
      finally
        CH:=nil;
      end;
    end;
  Form.Fresh(nil);
end;

Function SSI_Init(HLCCAD:PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TSSI.Create(HLCCAD^,Action).PSelf;
End;

//////////////////// TScale ////////////////////
Type
  TScale = class(TIndicator)
    D,E   : Pointer;
    VD,VE : PChar;
    HD,HE : IHistory;
    Dim   : integer;
    Form  : TFormViewer;
    Data  : TIData;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Destructor  Destroy;                                                             override;
    Procedure   AutoStart;                                                           override;
    Procedure   OnChanged;                                                           override;
    Procedure   AfterCreate;                                                         override;
    Procedure   OnChangedTime(T : TTime);                                            override;
  End;

Constructor TScale.Create(aHLCCAD: IHLCCAD; aAction : integer);
var
  P : pointer;
  I : integer;
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if Not FindContacts([@D],['D'],mtIn) then Exit;

  HLCCAD.GetDeviceParamValue('Designer',P,I);
  if not InitIDataFrom(dtScale,Data,I,P) then
    begin Valid := false; HLCCAD.ErrorMsg(erParameters, nil); exit; end;

  if GetBtI(Data.Options,iopEnabledLine)=1 then
    begin
      if Not FindContacts([@E],['E'],mtIn) then Exit;
      if Not CheckDimensions([E],[1]) then Exit;
      VE:=HLCCAD.GetContactValue(E);
    end;

  VD:=HLCCAD.GetContactValue(D);
  Dim:=HLCCAD.GetContactDim(D);

  Name:='Scale';
end;

Destructor  TScale.Destroy;
begin
  HD:=nil; HE:=nil;
  FreeIData(Data);
  inherited;
end;

Procedure   TScale.AutoStart;
begin
  GetHistory(D,HD);
  if Assigned(E) then
    GetHistory(E,HE);
end;

Procedure   TScale.OnChanged;
var I : integer;
begin
  if Assigned(VE) then
    For I:=0 to Dim-1 do
      Form.IImage.SetInfo(Dim-1-I,Integer(PBytes(VD)[I] xor Byte(VE^)))
  else
    For I:=0 to Dim-1 do
      Form.IImage.SetInfo(Dim-1-I,Integer(PBytes(VD)[I]=$31));
  Form.Fresh(nil);
end;

Procedure   TScale.OnChangedTime(T : TTime);
var
  I : integer;
  _VD,_VE : PChar;
begin
  if Not Assigned(HD) then Exit;
  HD.HGoToTime(T,0);
  if Assigned(HE) then
    begin
      HE.HGoToTime(T,0);
      _VE:=HE.HGetCurrent(T,T);
    end else _VE:=nil;
  _VD:=HD.HGetCurrent(T,T);
  if Assigned(_VE) then
    For I:=0 to Dim-1 do
      Form.IImage.SetInfo(Dim-1-I,Integer(PBytes(_VD)[I] xor Byte(_VE^)))
  else
    For I:=0 to Dim-1 do
      Form.IImage.SetInfo(Dim-1-I,Integer(PBytes(_VD)[I]=$31));
  Form.Fresh(nil);
end;

Procedure   TScale.AfterCreate;
begin
  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;
  Inc(CountForm);
  Form:=TFormViewer.Create_(TScaleImage.Create(ExtractFilePath(HLCCAD.GetModelPath),dtScale,@Data));
  if Not Assigned(Form) then Exit;
  FForm:=Form;
  Form.IImage.SetCount(Dim);
  Form.Show;
  Form.Fresh(nil);
  Inherited;
end;

Function Scale_Init(HLCCAD:PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TScale.Create(HLCCAD^,Action).PSelf;
End;

//////////////////// TMatrix ////////////////////
Type
  TMatrix = class(TIndicator)
    E,C,R,P    : Pointer;
    VE,VC,VR,VP : PChar;
    HC,HR,HP : IHistory;
    Form  : TFormViewer;
    Data  : TIData;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Destructor  Destroy;                                                             override;
    Procedure   AutoStart;                                                           override;
    Procedure   OnChanged;                                                           override;
    Procedure   AfterCreate;                                                         override;
    Procedure   OnChangedTime(T : TTime);                                            override;
  End;

Constructor TMatrix.Create(aHLCCAD: IHLCCAD; aAction : integer);
var
  PP : pointer;
  I : integer;
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if HLCCAD.GetContactCount<2 then
    Begin Valid:=False; HLCCAD.ErrorMsg(erContactsCount,nil); Exit; End;
  if Not FindContacts([@C,@R],['C','R'],mtIn) then Exit;

  if not FindExistContacts([@E],['E'],mtIn) then exit;
  if E <> nil then
    if not CheckDimensions([E],[1]) then Exit;

  HLCCAD.GetDeviceParamValue('Designer',PP,I);
  if not InitIDataFrom(dTMatrix,Data,I,PP) then
    begin Valid := false; HLCCAD.ErrorMsg(erParameters, nil); exit; end;

  if GetBtI(Data.Options,iopPalette)=1 then
    begin
      if Not CheckDimensions([C,R],[CountToDim(Data.Cols),CountToDim(Data.Rows)]) then Exit;
      if Not FindContacts([@P],['P'],mtIn) then Exit;
      if Not CheckDimensions([P],[Data.HW]) then Exit;
      VP:=HLCCAD.GetContactValue(P);
    end
  else
    if Not CheckDimensions([C,R],[Data.Cols,Data.Rows]) then Exit;

  VC:=HLCCAD.GetContactValue(C);
  VR:=HLCCAD.GetContactValue(R);
  if E<>nil then VE := HLCCAD.GetContactValue(E);
  Name:='Matrix';
end;

Destructor  TMatrix.Destroy;
begin
  HC:=nil; HR:=nil; HP:=nil;
  FreeIData(Data);
  inherited;
end;

Procedure   TMatrix.AutoStart;
begin
  GetHistory(C,HC);
  GetHistory(R,HR);
  GetHistory(P,HP);
end;

Procedure   TMatrix.OnChanged;
var
  X,Y,I : integer;
begin
  I:=0;
  if VE <> nil then
    if VE <> '1' then exit;
  if Assigned(VP) then
    begin
      Form.IImage.SetInfo(BinStrToInt(VR)*Data.Cols+BinStrToInt(VC),BinStrToInt(VP));
    end
  else
    For Y:=Data.Rows-1 downto 0 do
    For X:=0 to Data.Cols-1 do
      begin
        Form.IImage.SetInfo(I,Byte(PBytes(VC)^[X]<>PBytes(VR)^[Y]));
        Inc(I);
      end;
  Form.Fresh(nil);
end;

Procedure   TMatrix.OnChangedTime(T : TTime);
var
  I,X,Y : integer;
  _VC,_VR : PChar;
begin
  if Assigned(HP) then Exit;
  if Not Assigned(HC) or Not Assigned(HR) then Exit;
  HC.HGoToTime(T,0); HR.HGoToTime(T,0); if Assigned(HP) then HP.HGoToTime(T,0);
  _VC:=HC.HGetCurrent(T,T); _VR:=HR.HGetCurrent(T,T);
  I:=0;
  For Y:=Data.Rows-1 downto 0 do
    For X:=0 to Data.Cols-1 do
      begin
        Form.IImage.SetInfo(I,Byte(PBytes(_VC)^[X]<>PBytes(_VR)^[Y]));
        Inc(I);
      end;
  Form.Fresh(nil);
end;

Procedure   TMatrix.AfterCreate;
begin
  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;
  Inc(CountForm);
  Form:=TFormViewer.Create_(TMatrixImage.Create(ExtractFilePath(HLCCAD.GetModelPath),dtMatrix,@Data));
  if Not Assigned(Form) then Exit;
  FForm:=Form;
  Form.IImage.SetCount(Data.Cols*Data.Rows);
  Form.Show;
  Form.Fresh(nil);
  Inherited;
end;

Function Matrix_Init(HLCCAD:PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TMatrix.Create(HLCCAD^,Action).PSelf;
End;

Exports
  SSI_Init, Scale_Init, Matrix_Init;

end.
