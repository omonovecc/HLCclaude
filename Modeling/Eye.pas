{MagicEye v1.0}
unit Eye;

interface

uses
  Classes, Stdctrls;

procedure InstallEyeToFile(AName : string; Inf : TMemo);
procedure InstallEyeToDir(ADir, AMask : string; Rec : boolean; Inf : TMemo);

implementation

uses
  SysUtils, SystemPlus;

const
  EyeID   = '{MagicEye v1.0}';

procedure SetSelfEye(S,D : TStringList; Inf : TMemo);
const
  CheckSelf : string = '{$IFDEF MagicEye} if not Assigned(Self) then raise Exception.Create('+'''Error'''+'); {$ENDIF}';
var
  sc, imp  : boolean;
  i  : integer;
  t : string;
begin
  imp:=false; { Implementation section entered? False. }
  for i:=0 to S.Count-1 do
    begin
      t:=UpperCase(s[i]);
      if not imp then
        if CutFirstSubStr(t)='IMPLEMENTATION' then
          begin
            imp:=true;
            D.Add(s[i]);
            continue;
          end;
      t:=UpperCase(s[i])+' ';
      sc:=copy(t,1,6)='BEGIN ';
      D.Add(s[i]);
      if sc then D.Add(CheckSelf);
    end;
end;

procedure  DelSymbols(var t : string);
var
  l,j : integer;
begin
  while Pos('''',t)>0 do
    begin
      j:=Pos('''',t);
      t[j]:=#0;
      l:=Pos('''',t);
      if l<j then t:='' else
        t:=Copy(t,1,j-1)+copy(t,l+1,High(integer));
    end;
  while Pos('{',t)>0 do
    begin
      j:=Pos('{',t);
      l:=Pos('}',t);
      if l<j then t:='' else
        t:=Copy(t,1,j-1)+copy(t,l+1,High(integer));
    end;
end;

procedure SetPtrEye(S,D : TStringList);
const
  MethodName : TCharSet = ['A'..'Z','0'..'9','.'];
  MethodNamePlus : TCharSet = ['A'..'Z','0'..'9','.',''''];
  NameOnly   : TCharSet = ['A'..'Z','0'..'9'];
  FirstChar  : TCharSet = ['A'..'Z'];
var
  InFun, imp, Changed : boolean;
  bbb,i,j,k : integer;
  tt,t,m,n,o       : string;
begin
  imp:=false; { Implementation section entered? False. }
  k:=-1;
  bbb:=0;
  InFun:=false;
  for i:=0 to S.Count-1 do
    begin
      if i<=k then
        begin
          d.Add(s[i]);
          continue;
        end;
      tt:=' '+S[i]+' ';
      t:=UpperCase(tt);
      if not imp then
        if pos(' IMPLEMENTATION ',t)>0 then
          begin
            imp:=true;
            D.Add(s[i]);
            continue;
          end;
      if not imp then
        begin
          d.Add(s[i]);
          Continue;
        end;
      if not InFun then
        begin
          o:=t;
          n:=CutFirstSubStr(o);
          if (n='FUNCTION') or (n='PROCEDURE') or
             (n='CONSTRUCTOR') or (n='DESTRUCTOR') then
            begin
              n:=CutFirstSubStrExt(o,MethodName);
              InFun:=(length(n)>=3) and (Pos('.',n)>0);
            end;
        end;
      if not InFun then
        begin
          D.Add(s[i]);
          continue;
        end;
{======== Баланс Begin/End ======================================}
      Changed:=false;
      DelSymbols(t);
      repeat
        m:=CutFirstSubStrExt(t, MethodName);
        if length(m)<1 then break;
        if not (m[1] in FirstChar) then break;
        j:=bbb;
        if m='BEGIN' then inc(bbb);
        if m='TRY' then inc(bbb);
        if m='CLASS' then inc(bbb);
        if m='RECORD' then inc(bbb);
        if m='CASE' then inc(bbb);
        if m='END' then dec(bbb);
        Changed:=j<>bbb;
        if Changed and (bbb=0) then InFun:=false;
      until false;
      if Changed or (bbb<1) then
        begin
          D.Add(s[i]);
          continue;
        end;
      t:=UpperCase(tt);
      t:=Trim(t);
      if (length(t)<1) or (bbb<1) or (not InFun) then
        begin
          D.Add(s[i]);
          continue;
        end;
{======== Слить разбитое по строкам ==============================}
      k:=i;
      while t[length(t)] in ['+',','] do
        begin
          if k>=S.Count-1 then break;
          inc(k);
          t:=t+s[k];
          t:=Trim(t);
        end;
      t:=UpperCase(t);
{======== Собственно проверки ======}
      DelSymbols(t);
      while t<>'' do
        begin
          m:=CutFirstSubStrExt(t, MethodNamePlus);
          j:=Pos('.',m);
          if j<1 then continue;
          if m[1]='''' then break;{Lock:=not Lock;}
          j:=length(m);
          while m[j]<>'.' do dec(j);
          o:=copy(m,j+1,high(integer));
          if length(o)<1 then continue;
          if not (o[1] in FirstChar) then continue;
          if (o='CREATE') or (o='CREATECOPY') then continue;
          o:='';
          repeat
            n:=CutFirstSubStrExt(m, NameOnly);
            if m='' then break;
            if length(o)>0 then o:=o+'.';
            o:=o+n;
            D.Add('{$IFDEF MagicEye} if not Assigned('+o+') then raise exception.create('+'''Error'''+'); {$ENDIF}');
          until false;
        end;
{===================================}
      D.Add(s[i]);
    end;
end;

procedure InstallEyeToFile(AName : string; Inf : TMemo);
var
  S,D : TStringList;
begin
  Inf.Lines.Add('File:  '+AName);
  Inf.Update;
  S:=TStringList.Create;
  try D:=TStringList.Create;
  except S.Free; raise;
  end;
  try
    S.LoadFromFile(AName);
    if S.Count>0 then
      if S[0]<>EyeID then
        begin
          D.Add(EyeID);
          SetSelfEye(S,D,Inf);
          S.Clear;
          SetPtrEye(D,S);
          S.SaveToFile(AName);
        end;
{    S.LoadFromFile(AName);
    SetPtrEye(S,D);
    D.SaveToFile(AName);}
  finally
    S.Free;
    D.Free;
  end;
end;

procedure InstallEyeToDir(ADir, AMask : string; Rec : boolean; Inf : TMemo);
var
  SearchRec: TSearchRec;
begin
  Inf.Lines.Add('Dir:  '+ADir+'     Mask:  '+AMask);
  Inf.Update;

  if FindFirst(ADir+AMask, faArchive, SearchRec) = 0 then
    repeat
      if SearchRec.Attr<>faDirectory then
        InstallEyeToFile(ADir+SearchRec.Name, Inf);
    until FindNext(SearchRec)<>0;
  FindClose(SearchRec);

  if FindFirst(ADir+'*.*', faAnyFile, SearchRec) = 0 then
    repeat
      if (SearchRec.Attr=faDirectory) and
         (SearchRec.Name<>'.') and
         (SearchRec.Name<>'..')
      then
        InstallEyeToDir(ADir+SearchRec.Name+'\', AMask, Rec, Inf);
    until FindNext(SearchRec)<>0;
  FindClose(SearchRec);
  Inf.Lines.Add('Done');
end;

end.
