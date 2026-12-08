unit UCalculator;

interface

Type
  // Command
    // ccGetVaue - only for Calculate method
  TCommand = (ccEmpty,ccID,ccConst,
              ccOBracket,ccCBracket,ccPlus,ccGetValue,
              ccMinus,ccAdd,ccSub,ccMul,ccDiv,ccConcate,
              ccAND,ccOR,ccNOT,ccXOR,ccNAND,ccNOR,ccNXOR,
              ccCE,ccCNE,ccCL,ccCLE,ccCG,ccCGE);
  TSetOfCommand = set of TCommand;

Const
  COper       : TSetOfCommand = [ccMinus,ccNOT,
                                 ccAdd,ccSub,ccMul,ccDiv,ccConcate,
                                 ccAND,ccOR,ccXOR,ccNAND,ccNOR,ccNXOR,
                                 ccCE,ccCNE,ccCL,ccCLE,ccCG,ccCGE];
  CSingleOper : TSetOfCommand = [ccMinus,ccNOT];
  CDoubleOper : TSetOfCommand = [ccAdd,ccSub,ccMul,ccDiv,ccConcate,
                                 ccAND,ccOR,ccXOR,ccNAND,ccNOR,ccNXOR,
                                 ccCE,ccCNE,ccCL,ccCLE,ccCG,ccCGE];

Type
  PCItem = ^TCItem;
  TCItem = record
    Pos        : integer;
    ID         : string;
    Value      : Variant;
    Command    : TCommand;

    Left,Right : PCItem;
    Next,Prev  : PCItem;
    Owner      : PCItem;
  End;

  TCalculateMethod = Function (Cmd : TCommand; Var Value1,Value2,ResValue : Variant) : boolean of object;

  TCalculator = class
  private
    Procedure   Add(P : PCItem);
  public
    FFirst,FLast : PCItem;
    Pos : integer;

    Constructor Create;
    Destructor  Destroy; Override;

    Procedure   AddCommand(aCommand : TCommand);
    Procedure   AddID(aID : string);
    Procedure   AddConst(aConst : Variant);

    Procedure   BuildTree;
    Procedure   CheckConst(FCalculate : TCalculateMethod);

    Function    Calculate(FCalculate : TCalculateMethod) : Variant;
  End;

Function ItemToStr(P : PCItem) : string;

implementation

Uses
  SysUtils, Variants;

Function ItemToStr(P : PCItem) : string;
Var
  S : string;
Begin
  Case P.Command of
    ccEmpty      : Result:='Empty';
    ccID         : Result:=P.ID;
    ccConst      : Result:=P.Value;
    ccOBracket   : Result:='(';
    ccCBracket   : Result:=')';
    ccPlus       : Result:='+';
    ccMinus      : Result:='-';
    ccAdd        : Result:='+';
    ccSub        : Result:='-';
    ccMul        : Result:='*';
    ccDiv        : Result:='/';
    ccAND        : Result:='and';
    ccOR         : Result:='or';
    ccNOT        : Result:='not';
    ccXOR        : Result:='xor';
    ccNAND       : Result:='nand';
    ccNOR        : Result:='nor';
    ccNXOR       : Result:='nxor';
    ccCE         : Result:='=';
    ccCNE        : Result:='<>';
    ccCL         : Result:='<';
    ccCLE        : Result:='<=';
    ccCG         : Result:='>';
    ccCGE        : Result:='>=';
    else Result:='';
  End;
  if VarType(P.Value)=varEmpty then Exit;
  S:=P.Value;
  Result:=Result+'       ('+S+')';
End;

////////////////// TCalculator ///////////////////
Constructor TCalculator.Create;
Begin
  Inherited Create;
  FFirst:=nil; FLast:=nil;
End;

Destructor  TCalculator.Destroy;
  Procedure aDelete(P : PCItem);
  Begin
    if Not Assigned(P) then Exit;
    SetLength(P.ID,0);
    aDelete(P.Left);
    aDelete(P.Right);
    aDelete(P.Next);
    FreeMem(P);
  End;
Begin
  aDelete(FFirst);
  Inherited;
End;

Procedure   TCalculator.Add(P : PCItem);
Begin
  With P^ do
    Begin
      Prev:=FLast;
      Next:=nil; Left:=nil; Right:=nil; Owner:=nil;
    End;
  if Assigned(FLast) then FLast^.Next:=P
    else Begin FLast:=P; FFirst:=P; End;
  FLast:=P;
  P.Pos:=Pos;
  Inc(Pos);
End;

Procedure   TCalculator.AddCommand(aCommand : TCommand);
Var P : PCItem;
Begin
  GetMem(P,SizeOf(TCItem)); FillChar(P^,SizeOf(TCItem),#0);
  P.Command:=aCommand; P.ID:='';
  Add(P);
End;

Procedure   TCalculator.AddID(aID : string);
Var P : PCItem;
Begin
  GetMem(P,SizeOf(TCItem)); FillChar(P^,SizeOf(TCItem),#0);
  P.Command:=ccID; P.ID:=aID;
  Add(P);
End;

Procedure   TCalculator.AddConst(aConst : Variant);
Var P : PCItem;
Begin
  GetMem(P,SizeOf(TCItem)); FillChar(P^,SizeOf(TCItem),#0);
  P.Command:=ccConst; P.Value:=aConst;
  Add(P);
End;

Procedure   TCalculator.BuildTree;
  Function  aFindItemCommand(NP : boolean; PS,PF : PCItem; aCommand : TCommand) : PCItem;
  Begin
    if NP then Result:=PS
      else Result:=PF;
    if Not Assigned(Result) then Exit;
    Repeat
      if Result.Command=aCommand then Exit;
      if NP then Result:=Result.Next
        else Result:=Result.Prev;
      if Result=PF then Exit;
      if Result=PS then Exit;
    Until False;
  End;
  Procedure aCheckBrackets(P : PCItem);
  Var
    PP,PL,PR : PCItem;
  Begin
    if Not Assigned(P) then Exit;
    // Find open bracket
    PL:=aFindItemCommand(True,P,nil,ccOBracket);
    if Not Assigned(PL) then Exit;
    // Check innner brackets
    aCheckBrackets(PL.Next);
    // Find close bracket
    PR:=aFindItemCommand(True,PL.Next,nil,ccCBracket);
    if Not Assigned(PR) then Exit; // Error 'Not found ")"'

    // Create new point
    GetMem(P,SizeOf(TCItem)); FillChar(P^,SizeOf(TCItem),#0);
    P.Prev:=PL.Prev; P.Next:=PR.Next; P.Owner:=nil;
    P.Left:=nil; P.Right:=nil;
    P.Command:=ccEmpty;
    if Assigned(PL.Prev) then PL.Prev.Next:=P;
    if Assigned(PR.Next) then PR.Next.Prev:=P;

    // Check First
    if PL=FFirst then FFirst:=P;

    // Push queue
    PP:=PL.Next; FreeMem(PL); PL:=PP;
    PP:=PR.Prev; FreeMem(PR); PR:=PP;
    PL.Prev:=nil; PR.Next:=nil;
    PL.Owner:=P;
    P.Left:=PL;
  End;
  Procedure aDeleteItem(P : PCItem; aFree : boolean);
  Begin
    if Not Assigned(P) then Exit;
    if FFirst=P then FFirst:=P.Next;
    if Assigned(P.Next) then P.Next.Prev:=P.Prev;
    if Assigned(P.Prev) then P.Prev.Next:=P.Next;
    if Assigned(P.Owner) then // If top
      Begin
        if P.Owner.Left=P then P.Owner.Left:=P.Next
          else P.Owner.Right:=P.Next;
        if Assigned(P.Next) then P.Next.Owner:=P.Owner;
      End;
    if aFree then FreeMem(P)
      else
        Begin
          P.Next:=nil;
          P.Prev:=nil;
        End;
  End;
  Procedure aCheckSingleOper(P : PCItem; Var S : TSetOfCommand; FDelete : boolean);
  Var P1,P2 : PCItem;
  Begin
    if Not Assigned(P) then Exit;
    While Assigned(P) do
      Begin
        // Find symbol
        aCheckSingleOper(P.Left,S,FDelete);
        aCheckSingleOper(P.Right,S,FDelete);
        P1:=P.Next;
        if P.Command in S then 
          if FDelete then
            aDeleteItem(P,True)
          else
            Begin
              P2:=P1.Next;
              aDeleteItem(P1,False);
              P.Left:=P1; P1.Owner:=P;
              P1:=P2;
            End;
        P:=P1;
      End;
  End;
  Procedure aCheckDoubleOpers(P : PCItem; Var S : TSetOfCommand);
  Var PN,P1,P2 : PCItem;
  Begin
    if Not Assigned(P) then Exit;
    While Assigned(P) do
      Begin
        // Find symbol
        aCheckDoubleOpers(P.Left,S);
        aCheckDoubleOpers(P.Right,S);
        PN:=P.Next;
        if P.Command in S then
          Begin
            P1:=P.Prev;
            P2:=P.Next;
            PN:=P2.Next;
            aDeleteItem(P1,False); P.Left :=P1; P1.Owner:=P;
            aDeleteItem(P2,False); P.Right:=P2; P2.Owner:=P;
            aCheckDoubleOpers(P2,S);
            if P1=FFirst then FFirst:=P;
          End;
        P:=PN;
      End;
  End;
  Procedure aDeleteEmpty(P : PCItem);
  Var PN,PP : PCItem;
  Begin
    if Not Assigned(P) then Exit;
    While Assigned(P) do
      Begin
        // Find symbol
        aDeleteEmpty(P.Left); aDeleteEmpty(P.Right);
        PN:=P.Next;
        if P.Command=ccEmpty then
          Begin
            if FFirst=P then
              Begin
                FFirst:=P.Left;
                P.Left.Owner:=nil;
                FreeMem(P);
                Exit;
              End;
            PP:=P.Left;
            aDeleteItem(PP,False);
            PP.Next:=P.Next;
            if Assigned(P.Next) then P.Next.Prev:=PP;
            PP.Prev:=P.Prev;
            if Assigned(P.Prev) then P.Prev.Next:=PP;
            PP.Owner:=P.Owner;
            if PP.Owner.Left=P then
              PP.Owner.Left:=PP
            else
              PP.Owner.Right:=PP;
            PN:=PP;
          End;
        P:=PN;
      End;
  End;
Var
  S : TSetOfCommand;
Begin
  if Not Assigned(FFirst) then Exit;
  aCheckBrackets(FFirst);  
  S:=[ccPlus];                aCheckSingleOper (FFirst,S,True);
  S:=[ccMinus,ccNOT];         aCheckSingleOper (FFirst,S,False);
  S:=[ccMul,ccDiv];           aCheckDoubleOpers(FFirst,S);
  S:=[ccAdd,ccSub,ccConcate]; aCheckDoubleOpers(FFirst,S);
  S:=[ccAND,ccOR,ccXOR,
      ccNAND,ccNOR,ccNXOR];   aCheckDoubleOpers(FFirst,S);
  S:=[ccCE,ccCNE,ccCL,ccCLE,
      ccCG,ccCGE];            aCheckDoubleOpers(FFirst,S);
  aDeleteEmpty(FFirst);
End;

Procedure   TCalculator.CheckConst(FCalculate : TCalculateMethod);
  Procedure aCheckConst(P : PCItem);
  Var
    S1,S2,S3 : Variant;
  Begin
    if Not Assigned(P) then Exit;
    aCheckConst(P.Left); aCheckConst(P.Right);
    // Если это команда
    if Not (P.Command in COper) then Exit;
    // Если первый - это операнд
    if P.Left.Command<>ccConst then Exit;
    // Если есть второй операнд
    if Assigned(P.Right) then
      Begin
        // Если это константа
        if P.Right.Command<>ccConst then Exit;
        // Возьмём вторую константу
        S2:=P.Right.Value;
      End else S2:='';
    // Возьмём первую константу
    S1:=P.Left.Value;
    // Произведём рассчёт
    if Not FCalculate(P.Command,S1,S2,S3) then Exit;
    // Заменим узел и удалим сыновей
    P.Command:=ccConst; P.Value:=S3;
    FreeMem(P.Left); FreeMem(P.Right);
    P.Left:=nil;     P.Right:=nil;
  End;
Begin
  if Not Assigned(FCalculate) then Exit;
  aCheckConst(FFirst);
End;

Function    TCalculator.Calculate(FCalculate : TCalculateMethod) : Variant;
  Procedure aCalculate(P : PCItem);
  Var V1,V2 : Variant;
  Begin
    if Not Assigned(P) then Exit;
    if P.Command=ccID then
      Begin
        V1:=P.ID;
        if Not FCalculate(ccGetValue,V1,V1,P.Value) then
          raise Exception.Create('Execution error');
      End
    else
      if P.Command in COper then
        Begin
          aCalculate(P.Left);
          V1:=P.Left.Value;
          if Assigned(P.Right) then
            Begin
              aCalculate(P.Right);
              V2:=P.Right.Value;
            End;
          if Not FCalculate(P.Command,V1,V2,P.Value) then
            raise Exception.Create('Execution error');
        End;
  End;
Begin
  Result:=0;
  if Not Assigned(FCalculate) then Exit;
  if Not Assigned(FFirst) then Exit;
  aCalculate(FFirst);
  Result:=FFirst.Value;
End;

end.
