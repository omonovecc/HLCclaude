unit UDeviceParameter;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Help, SystemPlus, WindowsPlus, UMessageWindow, IntTypes,
  MemoryWizard, uStrs,
  UExtDesigner, USystem;

Const
  dpoAutoStart = 2;

type
  TDeviceParameter = class;
  TDeviceParameters = class;

  TFormDeviceParameter = class(TForm)
    BoxType: TComboBox;
    LabelType: TLabel;
    LabelName: TLabel;
    EditName: TEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    MemoParameters: TMemo;
    BoxOptions: TGroupBox;
    CheckOnMenu: TCheckBox;
    ButtonFromProject: TButton;
    LabelParameters: TLabel;
    procedure ButtonFromProjectClick(Sender: TObject);
  private
    { Private declarations }
    FCorpus : Pointer;
    Procedure   SetParam(P : TDeviceParameter);
    Procedure   LoadPhrase;
  public
    { Public declarations }
    Constructor Create_(V : TDeviceParameter; Corpus : Pointer);
  end;

  TDeviceParameter = class(TBaseInterfaced, ICorpusParameter)
  public
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Caption
    Function    GetCaption : PChar;                                 stdcall;
    Procedure   SetCaption(S : PChar);                              stdcall;
    // Caption for button (external type)
    Function    GetInfo : PChar;                                    stdcall;
    Procedure   SetInfo(S : PChar);                                 stdcall;
    // Type of parameter
    Function    GetType : integer;                                  stdcall;
    Procedure   SetType(S : integer);                               stdcall;
    // Data (not visible)
    Function    GetData : pointer;                                  stdcall;
    Function    GetDataSize : integer;                              stdcall;
    // Value
    Function    GetValue : pointer;                                 stdcall;
    Function    GetValueSize : integer;                             stdcall;
    // Text (string with #13#10)
    Function    GetParams : PChar;                                  stdcall;
    Procedure   SetParams(S : PChar);                               stdcall;
    // Options (dptXXXX)
    Function    GetOptions : integer;                               stdcall;
    Procedure   SetOptions(S : integer);                            stdcall;
    // Flag of default parameter
    Function    GetDefault : boolean;                               stdcall;
    Procedure   SetDefault(S : boolean);                            stdcall;
    // "Before execute" name list
    Function    GetBeforeList : PChar;                              stdcall;
    Procedure   SetBeforeList(S : PChar);                           stdcall;
    // "After execute" name list
    Function    GetAfterList : PChar;                               stdcall;
    Procedure   SetAfterList(S : PChar);                            stdcall;
  private
    FCaption,FInfo       : string;
    FType                : TDeviceParameterType;
    FData,FValue         : Pointer;
    FDataSize,FValueSize : integer;
    FParams              : TStringList;
    FOptions             : integer;
    FDefault             : boolean;
    FBefore,FAfter       : TStringList;
    Procedure   SetType_(T : TDeviceParameterType);
    Procedure   SetDataSize(S : integer);
    Procedure   SetValueSize(S : integer);
    Function    GetAsStringInfo : string;
    Procedure   SetAsStringInfo(SI : string);
    Function    GetOptions_(Index : integer) : boolean;
    Procedure   SetOptions_(Index : integer; F : boolean);
    Function    GetValueAsString : string;
    Procedure   SetValueAsString(S : string);
    Function    GetValueAsInteger : integer;
    Procedure   SetValueAsInteger(S : integer);
    Function    GetValueAsInt64 : int64;
    Procedure   SetValueAsInt64(S : int64);
    Function    GetShowMenu : boolean;
    Procedure   SetShowMenu(F : boolean);
  public
//    ISelf : PCorpusParameter;
    Editor : pointer;  
    property Caption       : string      read FCaption write FCaption;
    property Info          : string      read FInfo write FInfo;
    property Data          : Pointer     read FData;
    property Value         : Pointer     read FValue;
    property ValueAsString : string      read GetValueAsString write SetValueAsString;
    property ValueAsInteger: integer     read GetValueAsInteger write SetValueAsInteger;
    property ValueAsInt64  : int64       read GetValueAsInt64 write SetValueAsInt64;
    property DataSize      : integer     read FDataSize write SetDataSize;
    property ValueSize     : integer     read FValueSize write SetValueSize;
    property Default       : boolean     read FDefault write FDefault;
    property ShowMenu      : boolean     read GetShowMenu write SetShowMenu;
    property AsStringInfo  : string      read GetAsStringInfo write SetAsStringInfo;
    property Params        : TStringList read FParams;
    property Before        : TStringList read FBefore;
    property After         : TStringList read FAfter;
    property Type_         : TDeviceParameterType read FType write SetType_;
    property Options[Index : integer] : boolean read GetOptions_ write SetOptions_;

    Constructor Create(aCaption : string; aType : TDeviceParameterType; aOptions : integer);
    Constructor CreateFromInfo(SI : string);
    Destructor  Destroy; override;

    // From interface
    Procedure   SetData(P : Pointer; S : integer);                  stdcall;
    Procedure   SetValue(P : Pointer; S : integer);                 stdcall;

    Function    CopyTo : TDeviceParameter;
    Procedure   Assign(P : TDeviceParameter);

    Function    EditValue(Corpus,Scheme : Pointer; aParams : TDeviceParameters) : boolean;

    Procedure   SetParamAsText(StrValue,BinValue : string);
    Function    GetParamAsText : string;
  End;

  TDeviceParameters = class(TNList)
  private
    Function    GetParams(Index : integer) : TDeviceParameter;
    Function    GetParamsByName(Index : string) : TDeviceParameter;
    Function    GetParamsByType(Index : TDeviceParameterType) : TDeviceParameter;
    Function    GetIsDefault(Index : string) : boolean;
    Function    GetAsStringInfo : string;
    Procedure   SetAsStringInfo(SI : string);
    function    GetParamsValueByName(S : string) : string;
  public
    property IsDefault[Index : string] : boolean read GetIsDefault;
    property Params[Index : integer] : TDeviceParameter read GetParams; Default;
    property ParamsByName[Index : string] : TDeviceParameter read GetParamsByName;
    property ParamsByType[Index : TDeviceParameterType] : TDeviceParameter read GetParamsByType;
    property ParamsValueByName[Index : string] : string read GetParamsValueByName;
    property AsStringInfo : string read GetAsStringInfo write SetAsStringInfo;

    Procedure Assign(P : TDeviceParameters);
    Function  CopyTo : TDeviceParameters;
    Function  CopyNotDefaultTo : TDeviceParameters;
  End;

var
  FormDeviceParameter: TFormDeviceParameter;

Function  CallDeviceEditor(aCorpus,aScheme : pointer; const aProcName : string) : boolean;
Function  CallDeviceParam (aCorpus,aScheme : pointer; const aDLLName,aProcName,aParams : string) : boolean;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase, UCorpus, USelectDeviceParameter, UConsts, uWInterEditor,
  UInputInteger, UInputTime, UInputEnumerate, UMemoEditor, UMain, uProject,
  UScheme, teTextEditor, UCPU, UDeviceParameters, UExtParameterTypes;

Type
  TExtParameter = class(TBaseInterfaced,IExtParameter)
  private
    Function    GetLanguage : PChar; stdcall;
    Function    GetCaption : PChar; stdcall;
    Function    GetDataSize : integer; stdcall;
    Function    GetData : pointer; stdcall;
    Procedure   SetData(Ptr : pointer; Size : integer); stdcall;
    Function    GetValueSize : integer; stdcall;
    Function    GetValue : pointer; stdcall;
    Procedure   SetValue(Ptr : pointer; Size : integer); stdcall;
    Procedure   SetCaption(S : PChar); stdcall;
    Function    GetTextParameters : PChar; stdcall;
    Procedure   SetTextParameters(S : PChar); stdcall;
    Function    GetDLLPath : PChar; stdcall;
    Function    GetSchemeProjectPath : PChar; stdcall;
    Procedure   GetCorpus(Var P : ICorpus); stdcall;
    Procedure   StartHelp(FileName : PChar); stdcall;
    Function    GetMainHandle : integer; stdcall;
    Procedure   AddMessage(MT : integer; Text : PChar); stdcall;
    // Get owner scheme
    function    GetOwnerScheme(var S : IScheme) : HResult; stdcall;
  private
    FParam  : TDeviceParameter;
    L       : integer;
    EP      : TInitExtParameterDesigner;
    Path    : string;
    FCorpus : TCorpus;
  public
    constructor Create(aCorpus : TCorpus; P : TDeviceParameter; ProjectName : string);
    destructor  Destroy; override;
    procedure   Run;
  End;

Function  CallDeviceParam (aCorpus,aScheme : pointer; const aDLLName,aProcName,aParams : string) : boolean;
var
  P : TDeviceParameter;
  Corpus : TCorpus absolute aCorpus;
  Scheme : TScheme absolute aScheme;
begin
  try
    P:=TDeviceParameter.Create('',dptExternal,0);
    try
      P.FParams.Add(aDLLName);
      P.FParams.Add(aProcName);
      P.FParams.Add(aParams);
      P.FParams.Text:=P.FParams.Text;
      With TExtParameter.Create(Corpus,P,Corpus.ProjectName) do
        try
          Result:=True;
          Run;
        finally Free; end;
    finally P.Free; end;
  except Result:=False; end;
end;

Function  CallDeviceEditor(aCorpus,aScheme : pointer; const aProcName : string) : boolean;
var
  P : TDeviceParameter;
  S,S1 : string;
  N:Integer;
  Corpus : TCorpus absolute aCorpus;
  Scheme : TScheme absolute aScheme;
begin
  N:=Round((Scheme.Zoom-1)/ZoomFactor);
  Scheme.ReSizeToNormal;
  Result:=False;
  try
    P:=TDeviceParameter.Create('',dptExternal,0);
    try
      With Corpus do
        begin
          Corpus.FindDLLParams(S1,S);
          P.FParams.Add(FullName(S1));
        end;
      if S<>'' then
      try
        if aProcName='' then S:=S+'_Editor' else S:=S+'_'+aProcName;
        P.FParams.Add(S);
        With TExtParameter.Create(Corpus,P,Corpus.ProjectName) do
          try
            Result:=True;
            Run;
          finally Free;
          end;
      except
      end;
    finally
      P.Free;
    end;
    if Not Result then
      if Corpus.DParameters.Count>0 then
        begin
          P:=Corpus.DParameters[0];
          Result:=P.EditValue(Corpus, Scheme, nil);
        end;
  except
    Result:=False;
  end;
  Scheme.ReSizeToN(N);
end;

//////////////////// TExtParameter ////////////////////
Function    TExtParameter.GetLanguage : PChar;
Begin
  Result:=PChar(MainForm.LNGName);
End;

Function    TExtParameter.GetCaption : PChar;
Begin
  Result:=PChar(FParam.Caption);
End;

Function    TExtParameter.GetDataSize : integer;
Begin
  Result:=FParam.DataSize;
End;

Function    TExtParameter.GetData : pointer;
Begin
  Result:=FParam.Data;
End;

Procedure   TExtParameter.SetData(Ptr : pointer; Size : integer);
Begin
  FParam.SetData(Ptr,Size);
End;

Function    TExtParameter.GetValueSize : integer;
Begin
  Result:=FParam.ValueSize;
End;

Function    TExtParameter.GetValue : pointer;
Begin
  Result:=FParam.Value;
End;

Procedure   TExtParameter.SetValue(Ptr : pointer; Size : integer);
Begin
  FParam.SetValue(Ptr,Size);
End;

Procedure   TExtParameter.SetCaption(S : PChar);
Begin
  FParam.Info:=S;
End;

Function    TExtParameter.GetTextParameters : PChar;
Begin
  Result:=PChar(FParam.Params.Text);
End;

Procedure   TExtParameter.SetTextParameters(S : PChar);
Begin
  FParam.Params.Text:=S;
End;

Function    TExtParameter.GetDLLPath : PChar;
Begin
  Result:=PChar(Path);
End;

Function    TExtParameter.GetSchemeProjectPath : PChar;
Begin
  Result:=nil;
  if Not Assigned(FCorpus.Owner) then Exit;
  Result:=StoreString(ExtractFilePath(TScheme(FCorpus.Owner).Project.FileName));
End;

Procedure   TExtParameter.GetCorpus;
Begin
  P:=FCorpus;
End;

Procedure   TExtParameter.StartHelp(FileName : PChar);
Begin
  HelpNavigator.Browser.OpenHelp(FileName);
End;

Function    TExtParameter.GetMainHandle : integer;
Begin
  Result:=Application.Handle;
End;

Procedure   TExtParameter.AddMessage(MT : integer; Text : PChar);
begin
  MessageWindow.AddStrMessage(TMessageType(MT),Text,0);
end;

Constructor TExtParameter.Create(aCorpus : TCorpus; P : TDeviceParameter; ProjectName : string);
Var S0,S1 : string;
Begin
  inherited Create;
  _AddRef;
  FParam:=P; FCorpus:=aCorpus;
  if FParam.Params.Count>0 then S0:=FParam.Params[0]
    else S0:=GetSchemeProjectPath;
  if S0='' then
    begin
      if not aCorpus.FindDLLParams(S0,S1) then S0:='';
      S1:='';
    end;
  if FParam.Params.Count>1 then S1:=FParam.Params[1];
  Path:=SetRelativePath(ProjectName,S0);
  L:=LoadLibrary(PChar(Path));
  if L=0 then raise Exception.CreateFmt(Ph(pherFileNotFound),[S0]);
  @EP:=GetProcAddress(L,PChar(S1));
  if Not Assigned(EP) then raise Exception.CreateFmt(Ph(pherProcNotFound),[S1,S0]);
  Path:=ExtractFilePath(Path);
  _AddRef;
End;

Procedure   TExtParameter.Run;
Begin
  EP(Self);
End;

Destructor  TExtParameter.Destroy;
Begin
  Application.ProcessMessages;
  if L<>0 then FreeLibrary(L);
  inherited;         
End;

//////////////////////// TDeviceParameter ////////////////////////
// Interface version
Function    TDeviceParameter.GetVersion : integer;
Begin
  Result:=0;
End;
// Caption
Function    TDeviceParameter.GetCaption : PChar;
Begin
  Result:=PChar(FCaption);
End;
Procedure   TDeviceParameter.SetCaption(S : PChar);
Begin
  Caption:=S;
End;
// Caption for button (external type)
Function    TDeviceParameter.GetInfo : PChar;
Begin
  Result:=PChar(FInfo);
End;
Procedure   TDeviceParameter.SetInfo(S : PChar);
Begin
  FInfo:=S;
End;
// Type of parameter
Function    TDeviceParameter.GetType : integer;
Begin
  Result:=Integer(FType);
End;
Procedure   TDeviceParameter.SetType(S : integer);
Begin
  FType:=TDeviceParameterType(S);
End;
// Data (not visible)
Function    TDeviceParameter.GetData : pointer;
Begin
  Result:=FData;
End;
Function    TDeviceParameter.GetDataSize : integer;
Begin
  Result:=FDataSize;
End;
// Value
Function    TDeviceParameter.GetValue : pointer;
Begin
  Result:=FValue;
End;
Function    TDeviceParameter.GetValueSize : integer;
Begin
  Result:=FValueSize;
End;
// Text (string with #13#10)
Function    TDeviceParameter.GetParams : PChar;
Begin
  Result:=StoreString(FParams.Text);
End;
Procedure   TDeviceParameter.SetParams(S : PChar);
Begin
  FParams.Text:=S;
End;
// Options (dptXXXX)
Function    TDeviceParameter.GetOptions : integer;
Begin
  Result:=FOptions;
End;
Procedure   TDeviceParameter.SetOptions(S : integer);
Begin
  FOptions:=S;
End;
// Flag of default parameter
Function    TDeviceParameter.GetDefault : boolean;
Begin
  Result:=FDefault;
End;
Procedure   TDeviceParameter.SetDefault(S : boolean);
Begin
  FDefault:=S;
End;
// "Before execute" name list
Function    TDeviceParameter.GetBeforeList : PChar;
Begin
  Result:=PChar(FBefore.Text);
End;
Procedure   TDeviceParameter.SetBeforeList(S : PChar);
Begin
  FBefore.Text:=S;
End;
// "After execute" name list
Function    TDeviceParameter.GetAfterList : PChar;
Begin
  Result:=PChar(FAfter.Text);
End;
Procedure   TDeviceParameter.SetAfterList(S : PChar);
Begin
  FAfter.Text:=S;
End;

Constructor TDeviceParameter.Create;
Begin
  Inherited Create;
  _AddRef;
  FCaption:=aCaption;
  Type_:=aType;
  FOptions:=aOptions;
  FParams:=TStringList.Create;
  ShowMenu:=True;
  FBefore:=TStringList.Create;
  FAfter:=TStringList.Create;
End;

Constructor TDeviceParameter.CreateFromInfo(SI : string);
Begin
  inherited Create;
  _AddRef;
  Create('',dptString,0);
  AsStringInfo:=SI;
End;

Destructor  TDeviceParameter.Destroy;
Begin
  FParams.Free;
  FBefore.Free;
  FAfter.Free;
  FreeMem(FData);
  FreeMem(FValue);
  Inherited;
End;

Procedure   TDeviceParameter.SetType_(T : TDeviceParameterType);
Begin
  if T=FType then Exit;
  FType:=T;
  Case FType of
    dptNumber    : ValueSize:=4;
    dptTime      : ValueSize:=8;
    else          ValueSize:=0;
  End;
End;

Function    TDeviceParameter.GetAsStringInfo : string;
Begin
  Result:=PasStrToStr(FCaption)+
          IntToHex(Integer(FType),4)+
          IntToHex(Integer(Default),4)+
          IntToHex(1,4)+
          IntToHex(FOptions,4)+
          IntToHex(FDataSize,4)+PtrToHex(FData,FDataSize)+
          IntToHex(FValueSize,4)+PtrToHex(FValue,FValueSize)+
          PasStrToStr(StringsToStr(FParams))+
          IntToHex(FOptions,4)+
          PasStrToStr(StringsToStr(FBefore))+
          PasStrToStr(StringsToStr(FAfter));
End;

Procedure   TDeviceParameter.SetAsStringInfo(SI : string);
Var
  Pos,I : integer;
  Version : integer;
  Function aGetInt : integer;
  Begin
    Result:=HexToInt(Copy(SI,Pos,4)); Inc(Pos,4);
  End;
  Function  aGetBoolean : boolean;
  Begin
    Result:=Copy(SI,Pos,1)='1'; Inc(Pos);
  End;
  Function aGetStr : string;
  Var I : integer;
  Begin
    I:=aGetInt;
    Result:=Copy(SI,Pos,I); Inc(Pos,I);
  End;
  Procedure aGetPtr(Var Ptr : pointer; Var Size : integer);
  Begin
    I:=aGetInt;
    if Version=0 then StrToPtr(Copy(SI,Pos,I),Ptr,Size)
      else Begin I:=I*2; HexToPtr(Copy(SI,Pos,I),Ptr,Size); End;
    Inc(Pos,I);
  End;
Begin
  Pos:=1;
  Caption:=aGetStr;
  Type_:=TDeviceParameterType(aGetInt);
  Default:=Boolean(aGetInt);
  Version:=aGetInt;
  FOptions:=aGetInt;

  aGetPtr(FData,FDataSize);
  aGetPtr(FValue,FValueSize);

  FParams.Text:=StrToStrs(aGetStr);
  FOptions:=aGetInt;

  FBefore.Text:=StrToStrs(aGetStr);
  FAfter.Text:=StrToStrs(aGetStr);
End;

Function    TDeviceParameter.CopyTo : TDeviceParameter;
Begin
  Result:=TDeviceParameter.Create(FCaption,FType,FOptions);
  try
    Assign(Result);
  except
    Result.Free; raise;
  End;
End;

Procedure   TDeviceParameter.Assign(P : TDeviceParameter);
Begin
  P.FCaption:=Caption;
  P.FType:=FType;
  P.FOptions:=FOptions;
  P.FDefault:=FDefault;
  P.SetData(FData,FDataSize);
  P.SetValue(FValue,FValueSize);
  P.Before.Text:=FBefore.Text;
  P.After.Text:=FAfter.Text;
  P.FParams.Text:=FParams.Text;
End;

Procedure   TDeviceParameter.SetDataSize(S : integer);
Begin
  if FDataSize=S then Exit;
  ReallocMem(FData,S);
  if FDataSize<>S then FillChar(FData^,S,0);
  FDataSize:=S;
End;

Procedure   TDeviceParameter.SetValueSize(S : integer);
Begin
  if FValueSize=S then Exit;
  ReallocMem(FValue,S);
  if FValueSize<>S then FillChar(FValue^,S,0);
  FValueSize:=S;
End;

Procedure   TDeviceParameter.SetData(P : pointer; S : integer);
Begin
  DataSize:=S;
  Move(P^,FData^,S);
End;

Procedure   TDeviceParameter.SetValue(P : pointer; S : integer);
Begin
  ValueSize:=S;
  Move(P^,FValue^,S);
End;

Function    TDeviceParameter.GetOptions_(Index : integer) : boolean;
Begin
  Result:=(FOptions and Index)<>0;
End;

Procedure   TDeviceParameter.SetOptions_(Index : integer; F : boolean);
Begin
  if F then FOptions:=FOptions or Index
    else FOptions:=FOptions and Not Index;
End;

Function    TDeviceParameter.GetValueAsString : string;
Var I,J : integer;
Begin
  if FValueSize<2 then
    Begin Result:=''; Exit; End;
  SetLength(Result,FValueSize+1);
  Move(FValue^,Result[1],FValueSize);
  Result[FValueSize+1]:=#0;
  J:=Length(Result);
  For I:=J downto 1 do
    if Result[I]<>#0 then Break;
  Result:=Copy(Result,1,I);
End;

Procedure   TDeviceParameter.SetValueAsString(S : string);
var
  I : integer;
  LI : int64;
Begin
  Case FType of
    dptString,
    dptValue,
    dptText,
    dptFileName,
    dptAssembler,
    dptProject,
    dptProjectID : if S='' then SetValue(nil,0) else SetValue(@S[1],Length(S)+1);

    dptNumber : begin I:=StrToIntDef(S,0); SetValue(@I,SizeOf(Integer)); end;
    dptTime   : begin LI:=StrToIntDef(S,0); SetValue(@LI,SizeOf(Int64)); end;

    dptEnumerate,dptLogical : begin I:=FParams.IndexOf(S); SetValue(@I,SizeOf(Integer)); end;
    dptExternal : ;
  end;
End;

function TDeviceParameter.GetValueAsInteger: integer;
begin
  if ValueSize=SizeOf(Integer) then
    Result:=PInteger(Value)^
  else
    Result:=0;
end;

procedure TDeviceParameter.SetValueAsInteger(S: integer);
begin
  SetValue(@S,SizeOf(Integer));
end;

function TDeviceParameter.GetValueAsInt64: int64;
begin
  if ValueSize=SizeOf(Int64) then
    Result:=PInt64(Value)^
  else
    Result:=0;
end;

procedure TDeviceParameter.SetValueAsInt64(S: int64);
begin
  SetValue(@S,SizeOf(Int64));
end;

Function    TDeviceParameter.GetShowMenu : boolean;
Begin
  Result:=(FOptions and dpoOnMenu)<>0;
End;

Procedure   TDeviceParameter.SetShowMenu(F : boolean);
Begin
  if F then FOptions:=FOptions or dpoOnMenu
    else FOptions:=FOptions and not dpoOnMenu;
End;

Function    TDeviceParameter.EditValue(Corpus,Scheme : Pointer; aParams : TDeviceParameters) : boolean;
Var
  I : integer;
  S : string;
  T : TTime;
  P : TExtParameter;
  F : boolean;
  Strs : TStringList;
  DP : TDeviceParameter;
  Corpus_ : TCorpus absolute Corpus;
  Procedure aCheckAsm;
  Var
    I   : integer;
    CPU : TCPU;
    S   : string;
    P : TDeviceParameter;
  begin
    // Get CPU
    S:=ValueAsString;
    CPU:=CPUList.FindCPUByName(S);
    if Not Assigned(CPU) then
      Begin
        if Assigned(Corpus_.Owner) then
          MessageWindow.AddEditorMessage(
            erWarning,Format(Ph(pherAssemblerNotFound),[S]),
            TScheme(Corpus_.Owner).ProjectName,TScheme(Corpus_.Owner).FileName,
            Corpus_.Name,Corpus_.Bounds.TopLeft,0)
        else
          MessageDlg(Format(Ph(pherAssemblerNotFound),[S]),Dialogs.mtError,[mbOk],0);
        Exit;
      End;
    // Find source
    For I:=0 to Corpus_.FParameters.Count-1 do
      Begin
        P:=Corpus_.FParameters[I];
        if P.Default then Continue;
        S:=P.Caption;
        if CompareText(Copy(S,Length(S)-3,4),',SRC')=0 then
          CPU.Assembler(P.ValueAsString,P.Params.Text,Corpus_);
      End;
  end;
  Function aGetInteger : integer;
  Begin
    if Assigned(Value) then Result:=PInteger(Value)^ else Result:=0;
  End;
  Function aGetComp : comp;
  Begin
    if Assigned(Value) then Result:=PComp(Value)^ else Result:=0;
  End;
  Procedure aExecute(List : TStringList);
  Var
    I  : integer;
    S  : string;
    DP : TDeviceParameter;
  Begin
    I:=0;
    While I<List.Count do
      Begin
        S:=List[I];
        if Length(S)>0 then
          Begin
            DP:=Corpus_.FParameters.ParamsByName[S];
            if Assigned(DP) then
              if Not DP.EditValue(Corpus, Scheme, aParams) then Abort;
          End;
        Inc(I);
      End;
  End;
Begin
  Result:=False;
  if Assigned(Corpus) then
    begin
      if aParams = nil then aParams := TCorpus(Corpus).DParameters;
      aExecute(FBefore);
    end;
  F:=True;
  Case Type_ of
    dptString :
      Begin
        S:=PChar(Value);
        if Not InputQuery(Caption,'',S) then Exit;
        if Length(S)=0 then SetValue(nil,0)
          else SetValue(@S[1],Length(S)+1);
      End;
    dptValue :
      begin
        S:=PChar(Data);
        if Not InputQuery(Caption,'',S) then Exit;

        if Length(S)=0 then SetData(nil,0)
          else SetData(@S[1],Length(S)+1);
        S:=ValueToBinValue(S);
        if Length(S)=0 then SetValue(nil,0)
          else SetValue(@S[1],Length(S)+1);
      end;
    dptFileName  :                  
      Begin
        if Not Assigned(Scheme) then Exit;
        S:=PChar(Value);
        if S=' ' then S:='';
        if (Length(S)=0) or ShiftState then
          Begin
            if Not ChooseFile(Ph(phdpParameterfile),Ph(phParameterFileExtension),'',S,True) then Exit;
            S:=Corpus_.GetRelativePath(S);
            if Length(S)=0 then SetValue(nil,0)
              else SetValue(@S[1],Length(S)+1);
          End
        else F:=False;
        if not ShiftState then
          TextManager.OpenFromFile(Corpus_.SetRelativePath(S));
      End;
    dptNumber    :
      Begin
        I:=InputInteger(aGetInteger);
        SetValue(@I,4);
      End;
    dptTime      :
      Begin
        T:=InputTime(Caption,aGetComp);
        SetValue(@T,8);
      End;
    dptEnumerate :
      Begin
        I:=InputEnumerate(aGetInteger,Params.Text);
        SetValue(@I,4);
      End;
    dptText      :
      Begin
        S:=InputMemo(PChar(Value));
        if Length(S)=0 then SetValue(nil,0)
          else SetValue(@S[1],Length(S)+1);
      End;
    dptAssembler :
      Begin
        if ShiftState then
          begin
            S:=InputStrFromList(PChar(Value),GetCPUNameListStr);
            if Length(S)=0 then SetValue(nil,0)
              else SetValue(@S[1],Length(S)+1);
          end
        else aCheckAsm;
      End;
    dptProject :
      begin
        {$IFDEF WithWInter}
        {$IFDEF NewWInter}
        if (Value=nil) or (PChar(Value)='') or ShiftState or (ViewMode<>vmEdit) then
          begin
            Strs:=TStringList.Create;
            try
              Strs.Text:=GetWProjectStrs;
            finally
            end;
            S:=InputStrFromList(PChar(Value),GetWProjectStrs);
            if Length(S)=0 then SetValue(nil,0)
              else SetValue(@S[1],Length(S)+1);
          end
        else
          With TCorpus(Corpus) do
            EditWProject(FullName(PChar(Value)),
              aParams.ParamsValueByName['Project ID'],
              aParams.ParamsValueByName['CPU type']);
        {$ELSE}
        S:=InputStrFromList(PChar(Value),GetWProjectStrs);
        if Length(S)=0 then SetValue(nil,0)
          else SetValue(@S[1],Length(S)+1);
        {$ENDIF}
        {$ENDIF}
      end;
    dptProjectID :
      begin
        {$IFDEF WithWInter}
        DP:=TCorpus(Corpus).FParameters.ParamsByType[dptProject];
	if DP<>nil then
	  S:=GetWProjectCPUIDs(DP.ValueAsString,aParams.ParamsValueByName['CPUID'])
	else S:='';
        {$ENDIF}
        S:=InputStrFromList(PChar(Value),S);
        if Length(S)=0 then SetValue(nil,0)
          else SetValue(@S[1],Length(S)+1);
      end;
    dptLogical   :
      Begin
        I:=InputEnumerate(aGetInteger,'False'#13#10'True');
        SetValue(@I,4);
      End;
    dptExternal  :
      Begin
        if Not Assigned(Corpus) then Exit;
        P:=TExtParameter.Create(Corpus,Self,ExtractFilePath(TCorpus(Corpus).ProjectName));
        try
          P._AddRef;
          P.Run;
        finally
          P.Free;
        End;
      End;
  End;
  if Assigned(Corpus) then aExecute(FAfter);
  Result:=F;
End;

Procedure   TDeviceParameter.SetParamAsText(StrValue,BinValue : string);
var
  I : integer;
  T : int64;
  Procedure aCheckAsm;
  begin
  end;
begin
  Case Type_ of
    dptString,dptValue,dptText,dptFileName :
      Begin
        SetValue(@StrValue[1],Length(StrValue)+1);
      End;
    dptNumber    :
      Begin
        I:=BinStrToInt(BinValue);
        SetValue(@I,4);
      End;
    dptTime      :
      Begin
        T:=BinStrToInt64(BinValue);
        SetValue(@T,8);
      End;
    dptEnumerate :
      Begin
        I:=Params.IndexOf(StrValue);
        SetValue(@I,4);
      End;
    dptAssembler :
      Begin
        if Length(StrValue)=0 then SetValue(nil,0)
          else SetValue(@StrValue[1],Length(StrValue)+1);
        aCheckAsm;
      End;
    dptProject,dptProjectID :
      Begin
        if Length(StrValue)=0 then SetValue(nil,0)
          else SetValue(@StrValue[1],Length(StrValue)+1);
      End;
    dptLogical   :
      Begin
        I:=CompareText(StrValue,'True');
        SetValue(@I,4);
      End;
    dptExternal  :
      Begin
{        if Not Assigned(Corpus) then Exit;
        P:=TExtParameter.Create(Corpus,Self,ExtractFilePath(TCorpus(Corpus).ProjectName));
        try
          P._AddRef;
          P.Run;
        finally
          P.Free;
        End;}
      End;
  End;
end;

Function    TDeviceParameter.GetParamAsText : string;
begin
  Result:='';
end;

/////////////////// TDeviceParameters //////////////////////
Function    TDeviceParameters.GetIsDefault(Index : string) : boolean;
Var P : TDeviceParameter;
Begin
  P:=ParamsByName[Index];
  if Assigned(P) then Result:=P.Default
    else Result:=True;
End;

Function    TDeviceParameters.GetParams(Index : integer) : TDeviceParameter;
Begin
  Result:=List[Index];
End;

Function    TDeviceParameters.GetParamsByName(Index : string) : TDeviceParameter;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=List[I];
      if CompareText(Result.Caption,Index)=0 then Exit;
    End;
  Result:=nil;
End;

Function    TDeviceParameters.GetParamsByType(Index : TDeviceParameterType) : TDeviceParameter;
var I : integer;
begin
  For I:=0 to Count-1 do
    Begin
      Result:=List[I];
      if Result.Type_=Index then Exit;
    End;
  Result:=nil;
end;

Procedure   TDeviceParameters.Assign(P : TDeviceParameters);
Var I : integer;
Begin
  FreeAll;
  For I:=0 to P.Count-1 do Add(P.Params[I].CopyTo);
End;

Function    TDeviceParameters.CopyTo : TDeviceParameters;
Var I : integer;
Begin
  Result:=TDeviceParameters.Create;
  try
    For I:=0 to Count-1 do
      Result.Add(TDeviceParameter(Params[I]).CopyTo);
  except
    Result.Free; raise;
  End;
End;

Function    TDeviceParameters.CopyNotDefaultTo : TDeviceParameters;
Var
  I : integer;
  P : TDeviceParameter;
Begin
  Result:=TDeviceParameters.Create;
  try
    For I:=0 to Count-1 do
      Begin
        P:=TDeviceParameter(Params[I]);
        if Not P.Default then Result.Add(P.CopyTo);
      End;
  except
    Result.Free; raise;
  End;
End;

Function    TDeviceParameters.GetAsStringInfo : string;
Var
  I : integer;
  S : string;
Begin
  Result:=IntToHex(Count,4);
  For I:=0 to Count-1 do
    Begin
      S:=Params[I].AsStringInfo;
      Result:=Result+IntToHex(Length(S),4)+S;
    End;
End;

Procedure   TDeviceParameters.SetAsStringInfo(SI : string);
Var
  I,C,J,P : integer;
Begin
  FreeAll;
  try
    C:=HexToInt(Copy(SI,1,4));
    P:=5;
    For I:=1 to C do
      Begin
        J:=HexToInt(Copy(SI,P,4)); Inc(P,4);
        Add(TDeviceParameter.CreateFromInfo(Copy(SI,P,J)));
        Inc(P,J);
      End;
  except End;
End;

//////////////////// TFormDeviceParameter /////////////////////
Procedure   TFormDeviceParameter.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;

                     Caption:=Ph(phdprTitle        );
  LabelName         .Caption:=Ph(phdprName         );
  LabelType         .Caption:=Ph(phdprType         );
  LabelParameters   .Caption:=Ph(phdprParameters   );
  BoxOptions        .Caption:=Ph(phdprOptions      );
  CheckOnMenu       .Caption:=Ph(phdprOnMenu       );
  ButtonFromProject.Caption:=Ph(phdprFromProject  );

  ButtonOk         .Caption:=Ph(phOk              );
  ButtonCancel     .Caption:=Ph(phCancel          );
End;

Constructor TFormDeviceParameter.Create_(V : TDeviceParameter; Corpus : Pointer);
Begin
  Create(nil);
  SetParam(V);
  FCorpus:=Corpus;
  ButtonFromProject.Visible:=Assigned(FCorpus);

  Loadphrase;

  if ShowModal<>mrOk then Abort;

  V.Caption:=EditName.Text;
  V.Type_:=TDeviceParameterType(BoxType.ItemIndex);
  V.Options[dpoOnMenu]:=CheckOnMenu.Checked;
  V.FParams.Text:=MemoParameters.Lines.Text;
End;

Procedure   TFormDeviceParameter.SetParam(P : TDeviceParameter);
Begin
  if Not Assigned(P) then Exit;
  EditName.Text:=P.Caption;
  BoxType.ItemIndex:=Integer(P.Type_);
  MemoParameters.Lines.Text:=P.Params.Text;
  CheckOnMenu.Checked:=P.Options[dpoOnMenu];
End;

procedure TFormDeviceParameter.ButtonFromProjectClick(Sender: TObject);
Var P : TDeviceParameter;
begin
  if Not Assigned(TCorpus(FCorpus).Project) then Exit;
  With TFormSelectDeviceParameter.Create_(TCorpus(FCorpus).Project.Params,False) do
    try
      P:=GetActiveParameter;
    finally
      Release;
    End;
  SetParam(P);
end;

function TExtParameter.GetOwnerScheme(var S: IScheme): HResult;
begin
  if FCorpus.Owner=nil then S:=nil
    else S:=TScheme(FCorpus.Owner);
  if S<>nil then Result:=s_Ok else Result:=s_False;
end;

function TDeviceParameters.GetParamsValueByName(S: string): string;
var
  P : TDeviceParameter;
begin
  Result:='';
  P:=ParamsByName[S];
  if P=nil then exit;
  Result:=P.ValueAsString;
end;

end.
