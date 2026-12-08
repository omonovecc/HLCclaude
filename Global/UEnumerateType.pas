unit UEnumerateType;

interface

uses Classes, USystem, MemoryWizard, uSections;

Type
  TEnumItem = class;
  TEnumType = class;

  TOutputType = class(TBase)
  private
    FEnumName       : string;
    FEnumType       : TEnumType;
    FMaxLen         : integer;
    FLeadingZero    : boolean;
    Procedure   SetEnumName(S : string);
    Procedure   SetLeadingZero(F : boolean);
  public
    Dimension       : integer;
    System          : integer;
    EnumEnable      : boolean;

    property EnumName : string read FEnumName write SetEnumName;
    property EnumType : TEnumType read FEnumType;
    property LeadingZero : boolean read FLeadingZero write SetLeadingZero;


    Constructor Create;
    Procedure   Assign(P : TOutputType);
    Function    Convert(const S : string) : string;
    Function    BackConvertValue(const S : string) : string;
    Function    ConvertValue(const S : string) : string;
  End;

  TEnumItem = class(TBase)
  private
    FInput,FBinInput,FOutput : string;  { Выход }
    Procedure SetInput(S : string);
  public
    property BinInput : string read FBinInput;
    property Input    : string read FInput  write SetInput;
    property OutPut   : string read FOutput write FOutput;
    Constructor Create(aInput,aOutput : string);
    Destructor  Destroy; override;
  End;

  TEnumType = class(TBase)
  private
    FName : string;
    Function  GetEnum(Index : integer) : TEnumItem;
    Procedure SetEnum(Index : integer; aEnum : TEnumItem);
    Function  GetCount : integer;
  public
    FEnum : TNList;  { Список перечисляемых типов }
    property Name : string read FName write FName;
    property Enum[Index : integer] : TEnumItem read GetEnum write SetEnum; Default;
    property Count : integer read GetCount;

    Constructor Create(aName : string);
    Destructor  Destroy; Override;
    Function    IndexOf(aEnum : TEnumItem) : integer;
    Function    Change(aBinValue : string) : string;
    Function    ChangeBack(aValue : string) : string;
    Procedure   AddType(aInput,aOutput : string);
    Procedure   Clear;

    Function    CopyTo : TEnumType;
  End;

  TEnumeratesTypes = class(TBase)
  private
    FEnumerates : TNList;
    Function  GetEnum(Index : integer) : TEnumType;
    Procedure SetEnum(Index : integer; Enum : TEnumType);
    Function  GetCount : integer;
  public
    property Enumerates[Index : integer] : TEnumType read GetEnum write SetEnum; Default;
    property Count : integer read GetCount;

    Constructor Create;
    Destructor  Destroy; Override;
//    Procedure   Load(aFileName,aSignature : string);
//    Procedure   Store(aFileName,aSignature : string);
    procedure   Load(DSK : TSectionStrings);
    procedure   Store(DSK : TSectionStrings);

    Procedure   AddFrom(ET : TEnumeratesTypes);
    Procedure   AddEnumType(aEnumType : TEnumType);
    Procedure   DelEnumType(aEnumType : TEnumType);
    Function    GetEnumType(aEnumName : string) : TEnumType;
    Procedure   Clear;
    Procedure   DeleteAll;
  End;

Const
  EnumeratesTypes : TEnumeratesTypes = nil;

Procedure InitEnumeratesTypes;
Procedure DoneEnumeratesTypes;

Function  EnumTypeToStrList(E : TEnumType) : TStringList;
Function  GetNormalValue(const S : string) : string;
function  SystemToStr(Sys : integer) : string;

implementation

Uses
  SystemPlus,
  SysUtils, Dialogs, Controls, UConsts,
  ULanguage, Phrase, UDialog, Forms;

Function  GetNormalValue(const S : string) : string;
Var I,J : integer;
Begin
  Result:=S; J:=0;
  For I:=1 to Length(Result) do
    begin
      J:=I;
      if Result[I]<>'0' then Break;
    end;
  if J>1 then Delete(Result,1,J-1)
End;

//////////////////// TOutputType ////////////////////
Procedure   TOutputType.SetLeadingZero(F : boolean);
begin
  FLeadingZero:=F;
  if F then
    FMaxLen:=Length(SystemExchangeSilence(RepChar('1',Dimension),2,System));
end;

Procedure   TOutputType.SetEnumName(S : string);
Begin
  FEnumName:=S;
  FEnumType:=EnumeratesTypes.GetEnumType(FEnumName);
End;

Constructor TOutputType.Create;
begin
  Inherited Create;
  System:=16;
end;

Procedure   TOutputType.Assign(P : TOutputType);
Begin
  if Not Assigned(P) then Exit;
  EnumEnable:=P.EnumEnable;
  FEnumName:=P.EnumName;
  System:=P.System;
  Dimension:=P.Dimension;
  LeadingZero:=P.LeadingZero;
End;

Function    TOutputType.Convert(const S : string) : string;
Var
  SS : string;
  I,J  : integer;
  C : char;
Begin
  try
    if System=1 then
    begin
      I:=Dimension; if I<1 then I:=Length(S);
      Result:=BinToSignedDec(S,I);
    end
  else
    begin
      Result:=SystemExchangeSilence(S,2,System);
      if FLeadingZero then
        Result:=RepChar('0',FMaxLen-Length(Result))+Result
      else
        Result:=GetNormalValue(Result);
    end;
  if Length(Result)>1 then
    if Result[1] in ['U','Z'] then
      begin
        C:=Result[1];
        J:=1;
        For I:=2 to Length(Result) do
          begin
            if Result[I]<>C then Break;
            Inc(J);
          end;
        if J=Length(Result) then Result:=C;
      end;
  except Result:=S;
  End;
  if Assigned(FEnumType) and EnumEnable then
    Begin
      SS:=EnumType.Change(S);
      if SS<>'' then Result:=SS;
    End;
End;

Function    TOutputType.BackConvertValue(const S : string) : string;
Var I : integer;
Begin
  try
    I:=Dimension; if I<1 then I:=Length(S);
    Case System of
      1 : Result:=SignedDecToBin(S,I);
      else Result:=SystemExchangeSilence(S,System,2);
    End;
    Result:=RepChar('0',Dimension-Length(Result))+Result;
  except Result:=S;
  End;
End;

Function    TOutputType.ConvertValue(const S : string) : string;
Var I : integer;
Begin
  try
    I:=Dimension; if I<1 then I:=Length(S);
    Case System of
      1 : Result:=BinToSignedDec(S,I);
      else Result:=SystemExchangeSilence(S,2,System);
    End;
  except Result:=S;
  End;
End;

{------------------- TEnumItem ---------------------}
Constructor TEnumItem.Create(aInput,aOutput : string);
Begin
  Inherited Create;
  Input:=aInput;
  FOutput:=aOutput;
End;

Destructor TEnumItem.Destroy;
Begin
  Inherited;
End;

Procedure   TEnumItem.SetInput(S : string);
Var I : integer;
Begin
  FInput:=S;
  I:=Pos(',',S);
  if I>0 then
    Begin
      try
        S:=SystemExchangeSilence(
          Copy(S,1,I-1),StrToInt(Copy(S,I+1,Length(S))),2);
      except
      End;
    End;
  FBinInput:=GetNormalValue(S);
End;
{---------------- TEnumType ----------------------}
Constructor TEnumType.Create(aName : string);
Begin
  Inherited Create;
  FEnum:=TNList.Create;
  FName:=aName;
End;

Destructor  TEnumType.Destroy;
Begin
  FEnum.Free;
  Inherited;
End;

Procedure   TEnumType.AddType(aInput,aOutput : string);
Var
  I : TEnumItem;
Begin
  I:=TEnumItem.Create(aInput,aOutput);
  try
    FEnum.Add(I);
  except
    I.Free; raise;
  End;
End;

Function    TEnumType.IndexOf(aEnum : TEnumItem) : integer;
Begin
  Result:=FEnum.IndexOf(aEnum);
End;

Function    TEnumType.GetEnum(Index : integer) : TEnumItem;
Begin
  Result:=FEnum[Index];
End;

Procedure   TEnumType.SetEnum(Index : integer; aEnum : TEnumItem);
Begin
  if Assigned(aEnum) then FEnum.Insert(Index,aEnum)
    else FEnum.AtFree(Index);
End;

Function    TEnumType.GetCount : integer;
Begin
  Result:=FEnum.Count;
End;

Procedure   TEnumType.Clear;
Begin
  FEnum.FreeAll;
End;

Function    TEnumType.CopyTo : TEnumType;
Var I : integer;
Begin
  Result:=TEnumType.Create(FName);
  try
    For I:=0 to Count-1 do
      Result.AddType(Enum[I].Input,Enum[I].Output);
  except
    Result.Free; raise;
  End;
End;

Function    TEnumType.Change(aBinValue : string) : string;
Var I : integer;
Begin
  aBinValue:=GetNormalValue(aBinValue);
  For I:=0 to Count-1 do
    With Enum[I] do
      if EqualStr(BinInput,aBinValue) then
        Begin Result:=Output; Exit; End;
  Result:='';
End;

Function    TEnumType.ChangeBack(aValue : string) : string;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    With Enum[I] do
      if aValue=Output then
        Begin Result:=BinInput; Exit; End;
  Result:='';
End;

{------------------ TEnumeratesTypes -----------------}
Constructor TEnumeratesTypes.Create;
Begin
  Inherited Create;
  FEnumerates:=TNList.Create;
End;

Destructor  TEnumeratesTypes.Destroy;
Begin
  FEnumerates.Free;
  Inherited;
End;

Procedure   TEnumeratesTypes.Load(DSK : TSectionStrings);
var
  i, j : integer;
  ET  : TEnumType;
  sI, sJ, s1 : string;
Begin
  DSK.ReadSection('EnumeratesTypes', nil);
  i := 0;
  repeat
    // Load Types
    sI := IntToStr(i);
    s1 := DSK.ReadString('Name'+sI, '');
    if s1 = '' then break;
    ET := TEnumType.Create(s1);
    EnumeratesTypes.AddEnumType(ET);

    // Load Items
    j := 0;
    repeat
      sJ := IntToStr(j);
      s1 := DSK.ReadString('Item' + sI + '_'+ sJ, '');
      if s1 = '' then break;
      ET.AddType(s1, DSK.ReadString('Value' + sI + '_'+ sJ, ''));
      inc(j);
    until false;

    inc(i);
  until false;
End;

Procedure   TEnumeratesTypes.Store(DSK : TSectionStrings);
var
  i, j : integer;
  sI, sJ : string;
Begin
  DSK.Clear;
  for i := 0 to Count-1 do
    with Enumerates[i] do
      begin
        si := IntToStr(i);
        DSK.WriteString('Name' + sI, Name);
        for J := 0 to Count-1 do
          with Enum[j] do
            begin
              sJ := IntToStr(j);
              DSK.WriteString('Item' + sI + '_'+ sJ, Input);
              DSK.WriteString('Value' + sI + '_'+ sJ, Output);
            end;
      end;
  DSK.WriteSection('EnumeratesTypes', nil);
End;

Procedure   TEnumeratesTypes.AddFrom(ET : TEnumeratesTypes);
Var
  I : integer;
  E,OE : TEnumType;
  Res : word;
Begin
  if Not Assigned(ET) then Exit;
  Res:=mrYes;
  For I:=0 to ET.Count-1 do
    Begin
      E:=ET.Enumerates[I];
      OE:=GetEnumType(E.Name);
      if Assigned(OE) then
        Begin
          if Not (Res in [mrIgnore,mrAll]) then
            Res:=MessageDlg(Format(Ph(phetTypeDetectedReplace),[E.Name]),
              mtConfirmation,[mbYes,mbNo,mbCancel,mbIgnore,mbAll],0);
          Case Res of
            mrYes,mrAll :
              Begin
                DelEnumType(OE);
                AddEnumType(E);
              End;
            mrCancel : Abort;
          End;
        End
      else
        Begin
          AddEnumType(E);
          ET.FEnumerates[I]:=nil;
        End;
//      ET.FEnumerates.DeleteItem(E);
    End;
End;

Procedure   TEnumeratesTypes.AddEnumType(aEnumType : TEnumType);
Begin
  FEnumerates.Add(aEnumType);
End;

Procedure   TEnumeratesTypes.DelEnumType(aEnumType : TEnumType);
Begin
  FEnumerates.FreeItem(aEnumType);
End;

Function    TEnumeratesTypes.GetEnumType(aEnumName : string) : TEnumType;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=Enumerates[I];
      if UpperCase(Result.Name)=UpperCase(aEnumName) then Exit;
    End;
  Result:=nil;
End;

Function    TEnumeratesTypes.GetEnum(Index : integer) : TEnumType;
Begin
  Result:=FEnumerates[Index];
End;

Procedure   TEnumeratesTypes.SetEnum(Index : integer; Enum : TEnumType);
Begin
  if Assigned(Enum) then FEnumerates.Insert(Index,Enum)
    else FEnumerates.AtFree(Index);
End;

Function    TEnumeratesTypes.GetCount : integer;
Begin
  Result:=FEnumerates.Count;
End;

Procedure   TEnumeratesTypes.Clear;
Begin
  FEnumerates.Clear;
End;

Procedure   TEnumeratesTypes.DeleteAll;
Begin
  FEnumerates.Clear;
End;

{----------------------------------------------------------}

procedure InitEnumeratesTypes;
Begin
  if Assigned(EnumeratesTypes) then EnumeratesTypes.Free;
  EnumeratesTypes := TEnumeratesTypes.Create;
end;

Procedure DoneEnumeratesTypes;
Begin
  FreeAndNil(EnumeratesTypes);
End;

Function  EnumTypeToStrList(E : TEnumType) : TStringList;
Var I : integer;
Begin
  Result:=TStringList.Create;
  try
    if Not Assigned(E) then Exit;
    For I:=0 to E.Count-1 do Result.Add(E.Enum[I].Output);
  except
    Result.Free; raise;
  End;
End;

function  SystemToStr(Sys : integer) : string;
begin
  case Sys of
    1 : Result:='un dec';
    2 : Result:='bin';
    8 : Result:='oct';
    10 : Result:='dec';
    16 : Result:='hex';
    256 : Result:='char';
    else Result:=intToStr(Sys);
  end;
end;

end.
