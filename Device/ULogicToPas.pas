unit ULogicToPas;

interface

Uses
  UCorpus, SysUtils;

Procedure LogicToPas(C : TCorpus; LogicLines,PasLines : TStringList);

implementation

Procedure LogicToPas(C : TCorpus; LogicLines,PasLines : TStringList);
Var
  I : integer;
  S : string;
  Dest : string;

  Procedure   TLogicAnalys.Analys(Line : string);
  Type
    TAnalysState = (asVarDest,asLet,asAny);
  Var
    State        : TAnalysState;
    ResName,S    : string;
    C            : char;
    I,CBreak,X,Y : integer;
    List         : TOperStack;
    Pos          : TPoint;
    Procedure Error(S : string);
    Begin
      raise EAnalysError.Error(S,Y,I-X-1);
    End;
    Procedure aAnalys(Var C : char);
    Begin
      Case State of
        // Если имя результата
        asVarDest :
          Begin
            if (C=' ') or (C='=') then
              Begin
                if Length(S)>0 then
                  Begin
                    ResName:=S;
                    S:='';
                    State:=asLet;
                  End
                else
                  if C=' ' then C:=#0
                    else Error('Expression expected but ''='' found');
              End
            else
              if C in VarCharSet then
                Begin S:=S+C; C:=#0; Pos:=Point(I-X,Y); End
              else
                Error('Expected ''=''');
          End;
        // '='
        asLet :
          Begin
            if C='=' then Begin State:=asAny; C:=#0; End
              else
            if C<>' ' then Error('Expected ''=''')
              else C:=#0;
          End;
        // Start analys
        asAny :
          Begin
            if C in [' ','(',')',';'] then
              if Length(S)>0 then
                Begin
                  try
                    List.Put(TOperate.CreateFrom(S,Point(I-X,Y)));
                  except
                    List.Put(TOperand.Create(S,Point(I-X,Y)));
                  End;
                  S:='';
                End;
            Case C of
              ';' :
                Begin
                  State:=asVarDest;
                  C:=#0;
                End;
              ' ' : C:=#0;
              '(' :
                Begin
                  Inc(CBreak);
                  List.Put(TOperate.CreateFrom(C,Point(I-X,Y)));
                  C:=#0;
                End;
              ')' :
                Begin
                  if CBreak=0 then
                    Error('Expression expected but '')'' found');
                  Dec(CBreak);
                  List.Put(TOperate.CreateFrom(C,Point(I-X,Y)));
                  C:=#0;
                End;
              else
                if C in VarCharSet then Begin S:=S+C; C:=#0; End
                  else Error('Invalid operand name');
            End;
          End;
      End;
    End;

  Begin
    State:=asVarDest;
    Y:=0; X:=0; CBreak:=0;
    S:='';
    List:=TOperStack.Create;
    try
      For I:=1 to Length(Line) do
        Begin
          C:=Line[I];
          if C in [#10,#13] then
            Begin
              if C=#13 then Inc(Y);
              X:=I;
              C:=' ';
            End;
          While C<>#0 do aAnalys(C);
          if (State=asVarDest) and (List.Count>0) then
            Begin
              CheckWrong(List);
              BuildPolandRec(Pos,ResName,List);
              List.FList.FreeAll;
            End;
        End;
       Case State of
        asVarDest : if Length(S)>0 then Error('Expected ''=''');
        asLet : Error('Expected ''=''');
        asAny : Error('Expected '';''');
      End;
    finally
      List.Free;
    End;
  End;
Begin
  For I:=0 to LogicLines.Count-1 do
    Begin
      S:=LogicLines[I];

    End;
End;

end.
 