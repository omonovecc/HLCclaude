unit UExtDesignerExt;

interface

Uses
  Windows, Classes, Math, UExtDesigner;

Const
  cedMaxHeight : integer = 0;

procedure CheckContacts(var C : ICorpus; S : TStringList);
Function  CheckContact(var C : ICorpus; const Name : string; NeedCaption,Flag : boolean; Dim,MType,DY : integer; S : TStringList; OutDY : PInteger = nil) : boolean;
Function  CheckContactExt(var C : ICorpus; const Name : string; NeedCaption,Flag : boolean; Dim,CType,MType,PType,Side,DY : integer; S : TStringList; OutDY : PInteger = nil) : boolean;
function  extdesGetParamStr(C : ICorpus; const Name : string) : string;
function  extdesGetParamInt(C : ICorpus; const Name : string) : integer;
procedure extdesSetParamStr(C : ICorpus; const Name,Value : string);
procedure extdesSetParamInt(C : ICorpus; const Name : string; const Value : integer);

implementation

Function  CheckContact(var C : ICorpus; const Name : string; NeedCaption,Flag : boolean; Dim,MType,DY : integer; S : TStringList; OutDY : PInteger = nil) : boolean;
var
  CC : IContact;
begin
  Result:=False;
  C.FindContact(PChar(Name),CC);
  if Not Assigned(CC) then
  begin
   flag:=true;
   C.NewContact(CC);
  end;
  if Not Assigned(CC) then Exit;
  cedMaxHeight:=Max(cedMaxHeight,DY);
  try
    if flag then
      if NeedCaption then CC.SetCaption(PChar(Name))
       else CC.SetCaption('');

    CC.SetName(PChar(Name));
    if Assigned(S) then S.Add(Name);
    if Dim=1 then
      begin
        if Flag then CC.SetCType(ctLine)
          else
        if CC.GetCType in [ctBUS,ctDOTBUS] then CC.SetCType(ctLine);
      end
    else
      if Flag then CC.SetCType(ctBUS)
        else
      if not (CC.GetCType in [ctBUS,ctDOTBUS]) then CC.SetCType(ctBUS);
    CC.SetMType(MType);
    CC.SetPType(ptNone);
    if MType=mtOut then CC.SetPosition(Point(drRight,DY))
      else CC.SetPosition(Point(drLeft,DY));
    CC.SetDimension(Dim);

    if OutDY <> nil then OutDY^ := DY + 1;

    Result:=True;
  finally
    CC:=nil;
  end;
end;

Procedure CheckContacts(var C : ICorpus; S : TStringList);
var
  I  : integer;
  CC : IContact;
begin
  For I:=C.GetContactCount-1 downto 0 do
    begin
      C.GetContact(I,CC);
      if Assigned(CC) then
        try
          if S.IndexOf(CC.GetName)<0 then
            begin
              CC:=nil;
              C.DelContact(I);
            end;
        finally
          CC:=nil;
        end;
    end;
end;

Function  CheckContactExt(var C : ICorpus; const Name : string; NeedCaption,Flag : boolean; Dim,CType,MType,PType,Side,DY : integer; S : TStringList; OutDY : PInteger = nil) : boolean;
var
  CC : IContact;
begin
  Result:=False;
  C.FindContact(PChar(Name),CC);
  if Not Assigned(CC) then
  begin
   flag:=true;
   C.NewContact(CC);
  end;
  if Not Assigned(CC) then Exit;
  cedMaxHeight:=Max(cedMaxHeight,DY);
  try
    if flag then
      if NeedCaption then CC.SetCaption(PChar(Name))
       else CC.SetCaption('');

    CC.SetName(PChar(Name));
    if Assigned(S) then S.Add(Name);
    if Dim=1 then
      begin
        if Flag then CC.SetCType(ctLine)
          else
        if CC.GetCType in [ctBUS,ctDOTBUS] then CC.SetCType(ctLine);
      end
    else
      if Flag then CC.SetCType(ctBUS)
        else
      if not (CC.GetCType in [ctBUS,ctDOTBUS]) then CC.SetCType(ctBUS);
    CC.SetMType(MType);
    CC.SetPType(PType);
    CC.SetPosition(Point(Side,DY));
    if Dim>1 then
      begin
        Case CType of
          ctLine,ctCLK,ctDOTCLK : CType:=ctBUS;
          ctDOT : CType:=ctDOTBUS;
        end;
      end
    else
        Case CType of
          ctBUS : CType:=ctLine;
          ctDOTBUS : CType:=ctDOT;
        end;
    CC.SetCType(CType);
    CC.SetDimension(Dim);

    if OutDY <> nil then OutDY^ := DY + 1;

    Result:=True;
  finally
    CC:=nil;
  end;
end;

function  extdesGetParamStr(C: ICorpus; const Name : string) : string;
var
  P : ICorpusParameter;
begin
  C.FindParameter(PChar(Name),P);
  if P<>nil then
    begin
      SetLength(Result,P.GetValueSize);
      Move(P.GetValue^,Result[1],Length(Result));
    end
  else
    Result:='';
end;

function  extdesGetParamInt(C : ICorpus; const Name : string) : integer;
type
  PInteger = ^integer;
var
  P : ICorpusParameter;
begin
  C.FindParameter(PChar(Name),P);
  Result:=0;
  if P<>nil then
    if P.GetValueSize=SizeOf(Integer) then
      Result:=PInteger(P.GetValue)^;
end;

procedure extdesSetParamStr(C : ICorpus; const Name,Value : string);
var
  P : ICorpusParameter;
begin
  C.FindParameter(PChar(Name),P);
  if P<>nil then
    P.SetValue(PChar(Value),Length(Value));
end;

procedure extdesSetParamInt(C : ICorpus; const Name : string; const Value : integer);
var
  P : ICorpusParameter;
begin
  C.FindParameter(PChar(Name),P);
  if P<>nil then
    P.SetValue(@Value,SizeOf(Integer));
end;

end.
