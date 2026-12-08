unit UAnalyseLog2Pas;

interface

Uses
  Classes, SysUtils, UCorpus, UConsts;

Type
  TVariable = class
  private
    Function GetVarName : string;
  public
    Name : string;
    IsContact : boolean;
    IsMemory  : boolean;
    IsOut     : boolean;
    IsNeed    : boolean;
    IsInverse : boolean;
    property VarName : string read GetVarName;
    Constructor Create(aName : string; aMem,aOut,aNeed : boolean);
  End;

  TVars = class(TList)
  private
    Function GetVars(Index : integer) : TVariable;
  public
    property Vars[Index : integer] : TVariable read GetVars;
    Destructor Destroy; Override;
    Function   Add(Name : string; IsMem,IsOut,IsNeed : boolean) : TVariable;
  End;

Procedure Log2Pas(Name : string; Lines,IntLines,ImpLines: TStrings; C : TCorpus);

implementation

Const
  SetOfNumber : set of char = ['0'..'9'];

Constructor TVariable.Create;
Begin
  Inherited Create;
  Name:=aName;
  IsContact:=Name[1] in SetOfNumber;
  IsMemory:=aMem;
  IsOut:=aOut;
  IsNeed:=aNeed;
End;
Function TVariable.GetVarName : string;
Begin
  Result:=Name;
  if IsContact then Result:='_'+Result;
End;

Function TVars.GetVars(Index : integer) : TVariable;
Begin
  Result:=Items[Index];
End;
Destructor TVars.Destroy;
Var I : integer;
Begin
  For I:=0 to Count-1 do Vars[I].Free;
  Inherited;
End;
Function   TVars.Add(Name : string; IsMem,IsOut,IsNeed : boolean) : TVariable;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=Vars[I];
      if Result.Name=Name then
        Begin
          Result.IsOut:=True;
          Exit;
        End;
    End;
  Result:=TVariable.Create(Name,IsMem,IsOut,IsNeed);
  Inherited Add(Result);
End;

Procedure Log2Pas(Name : string; Lines,IntLines,ImpLines: TStrings; C : TCorpus);
Var
  Vars : TVars;
  VHDLLines,PLines : TStrings;
  I    : integer;
  VLine,PLine : string;
  V,DV        : TVariable;
  Procedure aCheckLine(S : string);
  Var
    P,I : integer;
    SS  : string;
    C   : char;
  Begin
    PLine:=''; VLine:='';
    // Delete space
    SS:='';
    For I:=1 to Length(S) do
      if S[I]<>' ' then SS:=SS+S[I];
    S:=SS;
    // Find dest name
    P:=Pos('=',S);
    if P<1 then Exit;
    PLine:='  '; VLine:='  ';
    SS:=Copy(S,1,P-1);
    S:=Copy(S,P+1,Length(S));
    if Length(SS)=0 then Exit;
    DV:=Vars.Add(SS,False,True,False);
    PLine:=DV.VarName+':=';
    if DV.IsMemory then VLine:='    '+DV.VarName+'<='
      else VLine:='    '+DV.VarName+':=';
    // Analize logic line
    P:=1; SS:='';
    While P<=Length(S) do
      Begin
        C:=S[P];
        Case C of
          ';' :
            Begin
              if Length(SS)>0 then
                Begin
                  V:=Vars.Add(SS,True,False,True);
                  if V=DV then V.IsNeed:=True;
                  PLine:=PLine+V.VarName+' ';
                  VLine:=VLine+V.VarName+' ';
                End;
              SS:='';
              Break;
            End;
          '0'..'9','R','r' : SS:=SS+C;
          '^','&','+','!','(',')' :
            Begin
              // if find name
              if Length(SS)>0 then
                Begin
                  V:=Vars.Add(SS,True,False,True);
                  if V=DV then V.IsNeed:=True;
                  PLine:=PLine+V.VarName+' ';
                  VLine:=VLine+V.VarName+' ';
                End;
              Case C of
                '^' : SS:='Not ';
                '&' : SS:='and ';
                '!' : SS:='or ';
                '+' : SS:='xor ';
                else SS:=C+' ';
              End;
              PLine:=PLine+SS;
              VLine:=VLine+SS;
              SS:='';
            End;
        End;
        Inc(P);
      End;
    if Length(SS)>0 then
      if SS[1]<>')' then
        Begin
          V:=Vars.Add(SS,True,False,True);
          if V=DV then V.IsNeed:=True;
          PLine:=PLine+V.VarName;
          VLine:=VLine+V.VarName;
          SS:='';
        End;
    PLine:=PLine+SS+';';
    VLine:=VLIne+SS+';';
  End;
  Procedure BuildDelphi;
  Var
    I     : integer;
    S1,S2,RS,CS : string;
  Begin
    IntLines.Add('  T'+Name+' = class(TBaseModelExt)');
    CS:=''; RS:=''; S1:=''; S2:='';
    For I:=0 to Vars.Count-1 do
      Begin
        V:=Vars[I];
        if V.IsContact then
          Begin
            if Length(CS)>0 then CS:=CS+',';
            CS:=CS+'r'+V.VarName;
            if Length(S1)>0 then S1:=S1+',';
            S1:=S1+'@r'+V.VarName;
            if Length(S2)>0 then S2:=S2+',';
            S2:=S2+''''+Copy(V.VarName,2,High(Integer))+'''';
          End
        else
          Begin
            if Length(RS)>0 then RS:=RS+',';
            RS:=RS+V.VarName;
          End;
      End;
    if Length(CS)>0 then IntLines.Add('    '+CS+' : pointer;');
    if Length(RS)>0 then IntLines.Add('    '+RS+' : boolean;');
    IntLines.Add('    Constructor Create(aHLCCAD: IHLCCAD);');
    IntLines.Add('    Procedure   OnChanged;         override; stdcall;');
    IntLines.Add('    Procedure   VHDLBuildDescribe; override; stdcall;');
    IntLines.Add('  End;');
    IntLines.Add('');

    ImpLines.Add('Constructor T'+Name+'.Create(aHLCCAD: IHLCCAD);');
    ImpLines.Add('Begin');
    ImpLines.Add('  inherited Create(aHLCCAD,0,flOnChange);');
    ImpLines.Add('  if HLCCAD.GetContactCount<>'+IntToStr(C.CountContact)+' then');
    ImpLines.Add('    Begin HLCCAD.ErrorMsg(erContactsCount,nil); Valid:=False; Exit; End;');
    if Length(S1)>0 then
      Begin
        ImpLines.Add('  if Not FindContacts(');
        ImpLines.Add('    ['+S1+'],');
        ImpLines.Add('    ['+S2+'], 0) then Exit;');
        ImpLines.Add('  Name:='''+Name+'''+ContactsToStr(['+CS+']);');
      End
    else
      ImpLines.Add('  Name:='''+Name+''';');
    ImpLines.Add('End;');
    ImpLines.Add('');
    ImpLines.Add('Procedure   T'+Name+'.OnChanged;');
    ImpLines.Add('  Function ToValue(F : boolean) : PChar;');
    ImpLines.Add('  Begin');
    ImpLines.Add('    if F then Result:=''1'' else Result:=''0'';');
    ImpLines.Add('  End;');
    CS:='';
    For I:=0 to Vars.Count-1 do
      Begin
        V:=Vars[I];
        if V.IsContact then
          Begin
            if Length(CS)>0 then CS:=CS+',';
            CS:=CS+V.VarName;
          End;
      End;
    if Length(CS)>0 then
      Begin
        ImpLines.Add('Var');
        ImpLines.Add('  '+CS+' : boolean;');
      End;
    ImpLines.Add('Begin');
    For I:=0 to Vars.Count-1 do
      Begin
        V:=Vars[I];
        if V.IsContact and V.IsNeed then
          ImpLines.Add('  '+V.VarName+':=HLCCAD.GetContactValue(r'+V.VarName+')=''1'';');
      End;
    For I:=0 to PLines.Count-1 do
      if PLines[I]<>'  ' then ImpLines.Add('  '+PLines[I]);
    For I:=0 to Vars.Count-1 do
      Begin
        V:=Vars[I];
        if V.IsContact and V.IsOut then
          ImpLines.Add('  HLCCAD.SetContactValue(r'+V.VarName+',ToValue('+V.VarName+'));');
      End;
    ImpLines.Add('End;');
    ImpLines.Add('');
    ImpLines.Add('Procedure T'+Name+'.VHDLBuildDescribe;');
    ImpLines.Add('Begin');
    ImpLines.Add('  AddVHDL(''architecture behavior of ''+Name+'' is'');');
    For I:=0 to Vars.Count-1 do
      Begin
        V:=Vars[I];
        if Not V.IsContact then
          Begin
            if V.IsMemory then CS:='signal' else CS:='variable';
            ImpLines.Add('  AddVHDL(''  '+CS+' '+V.VarName+' : std_ulogic;'');');
          End;
      End;
    ImpLines.Add('  AddVHDL(''begin'');');
    For I:=0 to VHDLLines.Count-1 do
      ImpLines.Add('  AddVHDL('''+VHDLLines[I]+''');');
    ImpLines.Add('  AddVHDL(''end behavior;'');');
    ImpLines.Add('End;');
    ImpLines.Add('');
    ImpLines.Add('Function '+Name+'_Init(HLCCAD: IHLCCAD):IModel; stdcall;');
    ImpLines.Add('Begin');
    ImpLines.Add('  Result:=T'+Name+'.Create(HLCCAD);');
    ImpLines.Add('End;');
    ImpLines.Add('');
  End;
Begin
  Vars:=TVars.Create; VHDLLines:=TStringList.Create;
  PLines:=TStringList.Create;
  try
    For I:=0 to Lines.Count-1 do
      Begin
        aCheckLine(Lines[I]);
        if Length(PLine)>0 then PLines.Add(PLine);
        if Length(VLine)>0 then VHDLLines.Add(VLine);
      End;
    BuildDelphi;
  finally
    Vars.Free; VHDLLines.Free; PLines.Free;
  End;
End;

end.
