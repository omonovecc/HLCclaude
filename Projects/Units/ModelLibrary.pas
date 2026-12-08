unit ModelLibrary;

interface

Uses
  SysUtils, SystemPlus, Classes, BaseExtModel, IntTypes;

Type
  TBaseModelExt = class(TBaseModel)
    Procedure   AutoStart; override; stdcall;
    // For VHDL
    Function    DelayToStr : string;
    Function    ContactsToStr(Contacts: array of pointer) : string;
    Function    ContactNamesToStr(Contacts: array of pointer) : string;
    Function    CheckInputSignal(P : pointer) : string;
    Function    CheckInputSignalNOT(P : pointer) : string;
    Function    CheckInputSignalExt(P : pointer; const aName : string; aDim : integer) : string;
    Procedure   CheckInputOper(P : pointer; Tab : integer);
    Procedure   IOOperInProc(const IName,Name : string; P : pointer; IsSignal,OutDelay,ExtractLine : boolean; Tab,Dim : integer);
    Function    CheckFront(List : TList) : boolean;
    Procedure   CalculateIOType(P : pointer);
    Procedure   CalculateIOTypeNOT(P : pointer);
    Function    CompareToVHDL(Name : string; Contact : pointer; Dim : integer; Inv : boolean) : string;
    Function    OperToVHDL(Name : string; Contact : pointer) : string;
    Procedure   InsertIntToStrFunction(Dim : integer);
    Procedure   InsertMemTable(Var Mem : IMemory; SType : string; DD,MA : integer; const MemName : string = 'Mem');
    Procedure   PrepareCreateBF(DD : string; Dim : integer; LargeCondition : boolean);
    Procedure   CreateBF(SD,SE,DD : string; DC : Pointer; Dim : integer; LargeCondition : boolean);
    Function    GetVHDLMemoryFileName(const FileName,DefExt : string; Var RFileName,WFileName : string) : boolean;
    // Contacts type not must be with clocking
    Function    CheckUnclockPin(Contacts : array of pointer) : boolean; overload;
    Function    CheckUnclockPin(Contacts : TList) : boolean; overload;
    // Only one contact can be with clocking
    Function    CheckOneClockPin(Contacts : array of pointer) : boolean;
  End;

Const
  ctFrontType : set of byte = [ctClk,ctDOTClk];

Function ContactTypeToChar(T : byte) : char;

// For VHDL
Function vhdlNewVariable(Name : string; Dim : integer; DefValue : char) : string;
Function vhdlNewMemVariable(Name : string; Dim : integer; MemValue : string) : string;
Function vhdlNewSignal(Name : string; Dim : integer) : string;
Function vhdlValue(C : Char; Dim : integer) : string;
Function vhdlOper(Name : string; T : byte) : string;
Function BinHigh(J : integer) : integer;
function vhdlValueQuote(Value : string) : string;

implementation

Procedure   TBaseModelExt.AutoStart;
Begin
  OnChanged;
End;

Function    TBaseModelExt.DelayToStr : string;
Begin
  Result:=CompToStr(HLCCAD.GetDeviceDelay)+' ps';
End;

Function    TBaseModelExt.ContactsToStr(Contacts: array of pointer) : string;
Var I : integer;
Begin
  Result:='';
  For I:=Low(Contacts) to High(Contacts) do
    if Assigned(Contacts[I]) then
      Result:=Result+ContactTypeToChar(HLCCAD.GetContactCType(Contacts[I]))
    else
      Result:=Result+'N';
End;

Function    TBaseModelExt.ContactNamesToStr(Contacts: array of pointer) : string;
Var I : integer;
Begin
  Result:='';
  For I:=Low(Contacts) to High(Contacts) do
    if Assigned(Contacts[I]) then
      Result:=Result+'_'+StrToID(HLCCAD.GetContactName(Contacts[I]));
End;

Function    TBaseModelExt.CheckInputSignal(P : pointer) : string;
Var
  T : byte;
Begin
  if Not Assigned(P) then Exit;
  Result:=StrToID(HLCCAD.GetContactName(P));
  T:=HLCCAD.GetContactCType(P);
  if HLCCAD.GetContactPType(P)<>ptNormal then Result:=Result+'_i';
  if T in [ctLine,ctBus] then Exit;
  if T in [ctClk,ctDOTClk] then
    AddVHDL(vhdlNewSignal(Result+'_f',1));
  Result:=Result+Result;
  AddVHDL(vhdlNewSignal(Result,HLCCAD.GetContactDim(P)));
End;

Function    TBaseModelExt.CheckInputSignalExt(P : pointer; const aName : string; aDim : integer) : string;
begin
  if Assigned(P) then Result:=CheckInputSignal(P)
    else begin Result:=aName; AddVHDL(vhdlNewSignal(aName,aDim)); end;
end;

Function    TBaseModelExt.CheckInputSignalNot(P : pointer) : string;
Var
  T : byte;
Begin
  if Not Assigned(P) then Exit;
  Result:=StrToID(HLCCAD.GetContactName(P));
  T:=HLCCAD.GetContactCType(P);
  if HLCCAD.GetContactPType(P)<>ptNormal then Result:=Result+'_i';
  if T in [ctDOT,ctDOTBus] then Exit;
  if T in [ctClk,ctDOTClk] then
    AddVHDL(vhdlNewSignal(Result+'_f',1));
  Result:=Result+Result;
  AddVHDL(vhdlNewSignal(Result,HLCCAD.GetContactDim(P)));
End;

Procedure   TBaseModelExt.CheckInputOper(P : pointer; Tab : integer);
Var
  T : byte;
  S : string;
Begin
  T:=HLCCAD.GetContactCType(P);
  if Not (T in [ctLine,ctBus]) then
    Begin
      S:=StrToID(HLCCAD.GetContactName(P));
      IOOperInProc(S+S,S,P,False,False,False,Tab,0);
    End;
End;

Procedure   TBaseModelExt.IOOperInProc(const IName,Name : string; P : pointer; IsSignal,OutDelay,ExtractLine : boolean; Tab,Dim : integer);
Var
  T : byte;
  S,SDelay,SE : string;
Begin
  // Check delay
  if OutDelay and vhdlDelay then SDelay:=' after '+DelayToStr else SDelay:='';
  // Check type
  if IsSignal then SE:='<=' else SE:=':=';
  // Check contact type
  if Assigned(P) then T:=HLCCAD.GetContactCType(P)
    else T:=ctLine;

  S:=RepChar(' ',Tab)+'  '+IName+SE;
  if T in [ctDOT,ctDOTBus] then S:=S+'not ';
  if Pos(' ',Name)>0 then S:=S+'('+Name+')'
    else S:=S+Name;
  AddVHDL(S+SDelay+';');
End;

Procedure   TBaseModelExt.CalculateIOType(P : pointer);
Var
  T : byte;
  SN,ST : string;
Begin
  // Check contact type
  if Not Assigned(P) then Exit;
  SN:=StrToID(HLCCAD.GetContactName(P));
  T:=HLCCAD.GetContactCType(P);
  Case T of
    ctDOT,ctDOTBus :
      Begin
        AddVHDL('  '+SN+SN+' <= not '+SN+';  -- Check NOT on '+SN);
      End;
    ctClk,ctDOTClk :
      Begin
        if T=ctClk then ST:='rising' else ST:='falling';
        AddVHDL('  process('+SN+','+SN+'_f)  -- Check front on '+SN);
        AddVHDL('    variable FState : std_logic := ''0'';');
        AddVHDL('  begin');
        AddVHDL('    if '+ST+'_edge('+SN+') then FState:=''1''; end if;');
        AddVHDL('    '+SN+SN+'<=FState;');
        if vhdlDelay then ST:=' after 1 ps' else ST:='';
        AddVHDL('    '+SN+'_f'+'<=FState'+ST+';');
        AddVHDL('    if FState=''1'' then FState:=''0''; end if;');
        AddVHDL('  end process;');
      End;
  End;
End;

Procedure   TBaseModelExt.CalculateIOTypeNOT(P : pointer);
Var
  T : byte;
  SN,ST : string;
Begin
  // Check contact type
  if Not Assigned(P) then Exit;
  SN:=StrToID(HLCCAD.GetContactName(P));
  T:=HLCCAD.GetContactCType(P);
  Case T of
    ctLine,ctBus :
      Begin
        AddVHDL('  '+SN+SN+' <= not '+SN+';  -- Check NOT on '+SN);
      End;
    ctClk,ctDOTClk :
      Begin
        if T=ctDOTClk then ST:='rising' else ST:='falling';
        AddVHDL('  process('+SN+','+SN+'_f)  -- Check front on '+SN);
        AddVHDL('    variable FState : std_logic := ''0'';');
        AddVHDL('  begin');
        AddVHDL('    if '+ST+'_edge('+SN+') then FState:=''1''; end if;');
        AddVHDL('    '+SN+SN+'<=FState;');
        if vhdlDelay then ST:=' after 1 ps' else ST:='';
        AddVHDL('    '+SN+'_f'+'<=FState'+ST+';');
        AddVHDL('    if FState=''1'' then FState:=''0''; end if;');
        AddVHDL('  end process;');
      End;
  End;
End;

Function    TBaseModelExt.CheckFront(List : TList) : boolean;
Var I : integer;
Begin
  Result:=True;
  For I:=0 to List.Count-1 do
    if HLCCAD.GetContactCType(List[I]) in ctFrontType then Exit;
  Result:=False;
End;

Function    TBaseModelExt.CompareToVHDL(Name : string; Contact : pointer; Dim : integer; Inv : boolean) : string;
Begin
  if Inv then
    Case HLCCAD.GetContactCType(Contact) of
      ctLine,ctBus   : Result:=Name+'='+vhdlValue('0',Dim);
      ctDOT,ctDOTBus : Result:=Name+'='+vhdlValue('1',Dim);
      ctClk          : Result:='falling_edge('+Name+')';
      ctDOTClk       : Result:='rising_edge('+Name+')';
      else Result:='';
    End
  else
    Case HLCCAD.GetContactCType(Contact) of
      ctLine,ctBus   : Result:=Name+'='+vhdlValue('1',Dim);
      ctDOT,ctDOTBus : Result:=Name+'='+vhdlValue('0',Dim);
      ctClk          : Result:='rising_edge('+Name+')';
      ctDOTClk       : Result:='falling_edge('+Name+')';
      else Result:='';
    End;
End;

Procedure   TBaseModelExt.InsertIntToStrFunction(Dim : integer);
Begin
  AddVHDL('  function To_integer(arg1 : std_logic_vector('+IntToStr(Dim-1)+' downto 0)) return integer is');
  AddVHDL('    variable Result : integer := 0;');
  AddVHDL('  begin');
  AddVHDL('    for i in arg1''range loop');
  AddVHDL('      Result:=Result*2;');
  AddVHDL('      case arg1(i) is');
  AddVHDL('        when ''1''|''H'' => Result:=Result+1;');
  AddVHDL('        when others  => NULL;');
  AddVHDL('      end case;');
  AddVHDL('    end loop;');
  AddVHDL('    return Result;');
  AddVHDL('  end To_integer;');
End;

Procedure   TBaseModelExt.InsertMemTable(Var Mem : IMemory; SType : string; DD,MA : integer; Const MemName : string = 'Mem');
Var
  I    : integer;
  S,SO : string;
Begin
  AddVHDL('    '+SType+' '+MemName+' : TMemData :=');
  SO:='      (';
  For I:=0 to MA do
    Begin
      SetLength(S,DD);
      Mem.ReadStr(I*DD,DD,PChar(S));
      if DD>1 then S:='"'+S+'"' else S:=''''+S+'''';
      if Length(SO)+Length(S)>60 then
        Begin
          AddVHDL(SO);
          SO:='       '+S;
        End
      else
        Begin
          SO:=SO+S;
        End;
      if I<MA then SO:=SO+',';
    End;
  SO:=SO+');';
  AddVHDL(SO);
End;

Function    TBaseModelExt.OperToVHDL(Name : string; Contact : pointer) : string;
Begin
  if HLCCAD.GetContactCType(Contact) in [ctDOT,ctDOTBus] then Result:='not '+Name
    else Result:=Name;
End;

Procedure   TBaseModelExt.PrepareCreateBF(DD : string; Dim : integer; LargeCondition : boolean);
Begin
  if vhdlExtractZ then
    Begin
      AddVHDL(vhdlNewSignal(DD+'_d',Dim));
      AddVHDL(vhdlNewSignal(DD+'_oen',1));
      if LargeCondition then
        AddVHDL(vhdlNewSignal(DD+'_oec',1));
    End;
End;

Procedure   TBaseModelExt.CreateBF(SD,SE,DD : string; DC : Pointer; Dim : integer; LargeCondition : boolean);
Var
  I      : integer;
  S,SDel : string;
Begin
  if vhdlDelay then SDel:=' after '+DelayToStr else SDel:='';
  if vhdlExtractZ then
    Begin
      AddVHDL('  -- Extract Z state');
      if LargeCondition then
        Begin
          AddVHDL('  '+DD+'_oec<='+SE+';');
          SE:=DD+'_oec';
        End;
      AddVHDL('  '+DD+'_oen<=not '+SE+';');
      if Dim>1 then
        Begin
          For I:=0 to Dim-1 do
            Begin
              S:=IntToStr(I);
              AddVHDL('  '+DD+'_d('+S+')<='+SD+'('+S+') and '+SE+';');
            End;
        End
      else
        AddVHDL('  '+DD+'_d<='+SD+' and '+SE+';');
      AddVHDL('  '+DD+'_o<='+OperToVHDL(DD+'_d',DC)+SDel+';');
      if Dim>1 then
        For I:=0 to Dim-1 do
          Begin
            S:=IntToStr(I);
            AddVHDL('  '+DD+'_oe('+S+')<='+DD+'_oen'+SDel+';');
          End
      else
        AddVHDL('  '+DD+'_oe<='+DD+'_oen'+SDel+';');
    End
  else
    AddVHDL('  '+DD+'<='+OperToVHDL(SD,DC)+SDel+' when '+SE+'=''1'' else '+
      vhdlValue('Z',Dim)+Sdel+';');
End;

Function    TBaseModelExt.GetVHDLMemoryFileName(const FileName,DefExt : string; Var RFileName,WFileName : string) : boolean;
Begin
  Result:=False;
  RFileName:=GetParamStr('Filename','');
  if RFileName='' then Exit;
  if (Copy(RFileName,1,2)<>'\\') and (Copy(RFileName,2,1)<>':') then
    RFileName:=HLCCAD.GetProjectPath+RFileName;
  if Not FileExists(RFileName) then Exit;
  WFileName:=HLCCAD.GetVHDLoutputDir+ExtractFileName(RFileName);
  if DefExt<>'' then WFileName:=ChangeFileExt(WFileName,DefExt);
  Result:=True;
End;

Function    TBaseModelExt.CheckUnclockPin(Contacts : array of pointer) : boolean;
var
  I : integer;
  P : pointer;
begin
  Result:=True;
  For I:=Low(Contacts) to High(Contacts) do
    begin
      P:=Contacts[I];
      if P<>nil then
        if HLCCAD.GetContactCType(P) in [ctCLK,ctDOTCLK] then
          begin
            HLCCAD.ErrorMsg(erSynthesPinType,P);
            if HLCCAD.GetCompileMode=mmVHDLBuild then Valid:=False;
            Result:=False;
          end;
    end;
end;

Function    TBaseModelExt.CheckUnclockPin(Contacts : TList) : boolean;
var
  I : integer;
  P : pointer;
begin
  Result:=True;
  For I:=0 to Contacts.Count-1 do
    begin
      P:=Contacts.List[I];
      if P<>nil then
        if HLCCAD.GetContactCType(P) in [ctCLK,ctDOTCLK] then
          begin
            Result:=False;
            HLCCAD.ErrorMsg(erSynthesPinType,P);
            if HLCCAD.GetCompileMode=mmVHDLBuild then Valid:=False;
          end;
    end;
end;


Function    TBaseModelExt.CheckOneClockPin(Contacts : array of pointer) : boolean;
var
  I : integer;
  P : pointer;
  F : boolean;
begin
  Result:=True; F:=False;
  For I:=Low(Contacts) to High(Contacts) do
    begin
      P:=Contacts[I];
      if P<>nil then
        if HLCCAD.GetContactCType(P) in [ctCLK,ctDOTCLK] then
          if F then
            begin
              HLCCAD.ErrorMsg(erSynthesPinType,P);
              if HLCCAD.GetCompileMode=mmVHDLBuild then Valid:=False;
              Result:=False;
            end
          else
            F:=True;
    end;
end;

//////////////////// Other ////////////////////

Function ContactTypeToChar(T : byte) : char;
Begin
  Case T of
    ctLine   : Result:='L';
    ctDOT    : Result:='D';
    ctClk    : Result:='C';
    ctDOTClk : Result:='K';
    ctBus    : Result:='B';
    ctDOTBus : Result:='T';
    else Result:=' ';
  End;
End;

Function vhdlNewVariable(Name : string; Dim : integer; DefValue : char) : string;
Begin
  Result:='    variable '+Name+' : std_logic';
  if Dim>1 then Result:=Result+'_vector ('+IntToStr(Dim-1)+' downto 0)';
{  if DefValue<>#0 then
    Result:=Result+':='+vhdlValue(DefValue,Dim);}
  Result:=Result+';'
End;

Function vhdlNewMemVariable(Name : string; Dim : integer; MemValue : string) : string;
Begin
  Result:='    variable '+Name+' : std_logic';
  if Dim>1 then Result:=Result+'_vector ('+IntToStr(Dim-1)+' downto 0)';
  if MemValue<>#0 then
    Result:=Result+':='+MemValue;
  Result:=Result+';'
End;

Function vhdlNewSignal(Name : string; Dim : integer) : string;
Begin
  Result:='  signal   '+Name+' : std_logic';
  if Dim<>1 then
    Begin
      if Dim>0 then Dec(Dim);
      Result:=Result+'_vector ('+IntToStr(Dim)+' downto 0)';
    End;
  Result:=Result+';'
End;

Function vhdlOper(Name : string; T : byte) : string;
Begin
  if T in [ctDOT,ctDOTBus] then Result:='not '+Name
    else Result:=Name;
End;

Function vhdlValue(C : Char; Dim : integer) : string;
Begin
  Result:=RepChar(C,Dim);
  if Dim>1 then Result:='"'+Result+'"'
    else Result:=''''+Result+'''';
End;

Function BinHigh(J : integer) : integer;
Begin
  Result:=0;
  While J>0 do
    Begin Result:=(Result shl 1)+1; Dec(J); End;
End;

function vhdlValueQuote(Value : string) : string;
begin
  if Length(Value)=1 then
    Result:=''''+Value+''''
  else
    Result:='"'+Value+'"'
end;

end.
