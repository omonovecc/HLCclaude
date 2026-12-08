(*
  Преобразует текстовое описание устройства во внутренний формат HLCCAD
  Пример текстового описания:

     **************
 1>--*.S !.DC !   *
     *---!    !.a *-->9
 5>--*.A !    !.b *-->10
 3>--*.B !    !.c *-->11
 2>--*.C !    !.d *-->12
 4>--*.D !    !.e *-->13
     *---!    !.g *-->14
 7>--0.K !    !.f *-->15
 6>--0.M !    !   *
     **************
*)

unit Reformer;

interface

Uses
  Classes, SysUtils, SystemPlus, UCorpusBuilder, UProject, ULog2Pas,
  Constants;

Const
  TSpace       = [' '];
  TInv         = ['0','o','O','о','О'];
  TFFront      = ['/'];
  TBFront      = ['\'];
  TName        = ['a'..'z','A'..'Z','0'..'9','_'];

Type
{ Преобразует каталог файлов }
  TDirReformer = class(TPublic)
  end;

{ Преобразует один файл }
  TReformer = class(TPublic)
    private
      Image  : TStringList;
      Captan : TCorpusBuilder;
      R      : TRectangle;
      function  Run:boolean;
      function  LoadImage(AImage : string):boolean;
      function  FindRect:boolean;

      function  GetDX: integer;
      function  GetDY: integer;
      procedure SetContent(x,y : integer; v : char);
      function  GetContent(x,y : integer):char;
      procedure DelLine(n : integer);
    public
      property dx: integer read GetDX; { 1..LenX        }
      property dy: integer read GetDY; { 1..Image.Count }
      property Contents[x,y : integer]: char read GetContent write SetContent;
{ Dst: Файл-проект, имя устройства, файл с картинкой}
      constructor Create(AProject, ADevice, AImage, ADCC : string; var ALog: TLog2Pas; UseLF: boolean);
  end;

implementation

function  TReformer.GetDX: integer;
begin
  if dy>0 then Result:=length(Image[0]) else Result:=0;
end;

function  TReformer.GetDY: integer;
begin
  Result:=Image.count;
end;

procedure TReformer.SetContent(x,y : integer; v : char);
var s : string;
begin
  s:=Image[y-1];
  s[x]:=v;
  Image[y-1]:=s;
end;

function TReformer.GetContent(x,y : integer):char;
begin
  Result:=Image[y-1][x];
end;

constructor TReformer.Create(AProject, ADevice, AImage, ADCC : string; var ALog: TLog2Pas; UseLF: boolean);
var s: string;
begin
  inherited Create;
  R:=TRectangle.Create;
  Image:=TStringList.create;
  Captan:=TCorpusBuilder.Create;
  if not FileExists(AProject) then
    CreateProject(AProject);
  LoadProject(AProject);
  Captan.InitCorpus(AProject, ADevice);
  LoadImage(AImage);
  if not Run then
    raise exception.create('Не удалось конвертировать файл '+AImage);
  Captan.MakeCorpus;
  // Captan.FCorpus : LRM -> PAS
  if UseLF then
    begin
      s:=ChangeFileExt(AImage,LogicFunctionExtension);
      if FileExists(s) then
        begin
          if not Assigned(ALog) then ALog:=TLog2Pas.Create(AProject, ADCC) else
            if ALog.ProjectFileName<>AProject then
              begin
                ALog.Free;
                ALog:=TLog2Pas.Create(AProject, ADCC);
              end;
          ALog.Analyse(Captan.Corpus, s);
        end;
    end;
  Free;
end;

function  TReformer.LoadImage(AImage : string):boolean;
var
  F   : TextFile;
  s   : string;
  i,j : integer;
begin
  Result:=false;
  Assign(f, AImage); {$I-} reset(f); {$I+} if IOResult<>0 then exit;
  try
    i:=0;
    while not eof(f) do
      begin
        readln(f,s);
        Image.Add(s);
        if length(s)>i then i:=length(s);
      end;
    for j:=0 to Image.count-1 do
      if length(Image[j])<i then
        Image[j]:=Image[j]+RepChar(' ',i-length(Image[j]));
  finally
    close(f);
  end;
end;

function TReformer.FindRect:boolean;
{ Ищет прямоугольник наибольшей площади (корпус) }
var
  x,y,h,w,i,m : integer;
begin
  Result:=true;
  for y:=1 to dy do
    for x:=1 to dx do
      if not (Contents[x,y] in TSpace) then
        begin
          w:=0;
          m:=dx;
          while (x+w<m) do
            if not (Contents[x+w+1,y] in TSpace) then inc(w) else break;
          h:=0;
          m:=dy;
          while (y+h<m) do
            if not (Contents[x,y+h+1] in TSpace) then inc(h) else break;
          try
            for i:=x to x+w do
              if (Contents[i,y] in TSpace) or (Contents[i,y+h] in TSpace) then abort;
            for i:=y to y+h do
              if (Contents[x,i] in TSpace) or (Contents[x+w,i] in TSpace) then abort;
            if (h+1)*(w+1)>R.Area then
              R.Assign(x,y,x+w,y+h);
          except
          end;
        end;
end;

procedure TReformer.DelLine(n : integer);
var
  i : integer;
begin
  for i:=n to Image.Count-2 do
    Image[i]:=Image[i+1];
  Image.Delete(Image.Count-1);
  R.Bottom:=R.Bottom-1;
end;

function LastWord(t : string):string;
var i : integer;
begin
  for i:=Length(t)-1 downto 1 do
    if t[i] in TSpace then
      begin
        Result:=Copy(t,i+1, High(integer));
        exit;
      end;
  Result:=t;
end;

function FirstWord(t : string):string;
var i : integer;
begin
  for i:=2 to Length(t) do
    if t[i] in TSpace then
      begin
        Result:=Copy(t,1, i);
        exit;
      end;
  Result:='';
end;

function NormalName(s: string):string;
var i: integer;
begin
  Result:='';
  for i:=1 to length(s) do
    if s[i] in TName then Result:=Result+s[i];
end;

function TReformer.Run:boolean;
var
  CurPos, m,mm,x,y,i,j,n : integer;
  f       : boolean;
  s,t     : string;
  ct      : TContactTYpe;
  c, cc   : char;
begin
  Result:=false;
  FindRect; if R.Area<=1 then exit;
{ Ищем общие разделители }
  CurPos:=R.Bottom-R.Top-4;
  if R.Right-R.Left>1 then
    for y:=R.Bottom-1 downto R.Top+1 do
      begin
        dec(CurPos);
        c:=Contents[R.Left+1,y];
        if c in TSpace then continue;
        f:=false;
        for i:=R.Left+2 to R.Right-1 do
          begin
            cc:=Contents[i,y];
            if (C<>CC) and ((CC in TSpace) or (CC in TName)) then
              begin
                f:=true;
                break;
              end;
          end;
        if f then continue;
        inc(CurPos);
        Captan.AddHorDivider(dtTotal, CurPos);
        DelLine(y-1);
      end;
(*   ****************
 3>--*.J1 ! .T !.Q1 *-->5
 2>--*.K1 !    !    *
 4>--0.S1 !    !.Q1 0-->6
     *----!----!----*
 1>--0.R  !    !    *
13>--/.C  !    !    *
     *    !    !    *
11>--*.J2 ! .T !.Q2 *-->9
12>--*.K2 !    !    *
     *----!----!----*
12>--*.S2 !    !    *
     ****************  *)
{====================================}
  m:=R.Right;
  if R.Bottom-R.Top>1 then
    begin
      y:=R.Top+1;
      for x:=R.Left+1 to R.Right-1 do { Ищем левый верт. разделитель }
        if not (Contents[x,y] in TSpace) then
          begin
            f:=true;
            c:=Contents[x,y];
            for i:=y+1 to R.Bottom-1 do
              if Contents[x,i]<>c then
                begin
                  f:=false;
                  break;
                end;
            if f then
              begin
                Captan.AddVerDivider;
                m:=x;
                break;
              end;
          end;
    end;
{ Ищем левые контакты }
  CurPos:=0; { Позиция для размещения контактов }
  if R.Left>1 then
    begin
      for y:=R.Top+1 to R.Bottom-1 do
        if not (Contents[R.Left-1,y] in TSpace) then
          begin
            s:=''; { Name }
            for x:=R.Left-1 downto 1 do
              begin
                c:=Contents[x,y];
                if (c in TSpace) and (s<>'') then break;
                if c in TName then s:=c+s else
                  if s<>'' then break;
              end;
            t:=Trim(Copy(Image[y-1], R.Left+1, m-R.Left-1));
            i:=Pos('[',t); j:=Pos(']',t);
            if (i>0) and (j>0) and (j-1>1) then
              begin
                Val(Trim(Copy(t,i+1,j-i-1)), n, j);
                if j<>0 then n:=1 else
                  t:=Copy(t,1,i-1);
              end
            else n:=1;
            if s='' then
              begin
                s:=t; t:='';
              end;
            c:=Contents[R.Left,y];
            if c in TInv then ct:=ctInverse else
              if c in TFFront then ct:=ctFFront else
                if c in TBFront then ct:=ctBFront else
                  ct:=ctOrdinary;
            Captan.AddContact(NormalName(t), s, n, ctIn, ct, csLeft, CurPos {y-R.Top-1});
            inc(CurPos);
          end
        else
          begin { Возможно - горизонтальный разделитель или текст }
            s:=Trim(Copy(Image[y-1], R.Left+1, m-R.Left-1));
            if length(s)=m-R.Left-1 then { разделитель }
              Captan.AddHorDivider(dtLeft, CurPos-1{y-R.Top-1})
            else
              begin
                Captan.AddBlockName(dtLeft, CurPos, NormalName(s));
                inc(CurPos);
              end;
          end;
    end;
{======================================================================}
  mm:=m;
  if R.Bottom-R.Top>1 then
    begin
      y:=R.Top+1;
      for x:=m+1 to R.Right-1 do { Ищем правый верт. разделитель }
        if not (Contents[x,y] in TSpace) then
          begin
            f:=true;
            c:=Contents[x,y];
            for i:=y+1 to R.Bottom-1 do
              if Contents[x,i]<>c then
                begin
                  f:=false;
                  break;
                end;
            if f then
              begin
                Captan.AddVerDivider;
                m:=x;
                break;
              end;
          end;
    end;
{ Ищем правые контакты }
  CurPos:=0; { Позиция для размещения контактов }
  if R.Right<dx then
    begin
      for y:=R.Top+1 to R.Bottom-1 do
        if not (Contents[R.Right+1,y] in TSpace) then
          begin
            s:=''; { Name }
            for x:=R.Right+1 to dx do
              begin
                c:=Contents[x,y];
                if (c in TSpace) and (s<>'') then break;
                if c in TName then s:=c+s else
                  if s<>'' then break;
              end;
            t:=Trim(Copy(Image[y-1], m+1, R.Right-m-1));
            i:=Pos('[',t); j:=Pos(']',t);
            if (i>0) and (j>0) and (j-1>1) then
              begin
                Val(Trim(Copy(t,i+1,j-i-1)), n, j);
                if j<>0 then n:=1 else
                  t:=Copy(t,1,i-1);
              end
            else n:=1;
            if s='' then
              begin
                s:=t; t:='';
              end;
            c:=Contents[R.Right,y];
            if c in TInv then ct:=ctInverse else
              if c in TFFront then ct:=ctFFront else
                if c in TBFront then ct:=ctBFront else
                  ct:=ctOrdinary;
            t:=LastWord(t);
            Captan.AddContact(NormalName(t), s, n, ctOut, ct, csRight, CurPos {y-R.Top-1});
            inc(CurPos);
          end
        else
          begin { Возможно - горизонтальный разделитель или текст }
            s:=Trim(Copy(Image[y-1], m+1, R.Right-m-1));
            s:=LastWord(s);
            if length(s)=R.Right-m-1 then { разделитель }
              Captan.AddHorDivider(dtRight, CurPos-1{y-R.Top-1})
            else
              begin
                Captan.AddBlockName(dtRight, CurPos, NormalName(s));
                inc(CurPos);
              end;  
          end;
    end;
  f:=m=mm;
  if f then m:=R.Right;
  CurPos:=0;
  for y:=R.Top+1 to R.Bottom-1 do
    begin
      t:=Trim(Copy(Image[y-1], mm+1, m-mm-1));
      if f then
        if R.Right<dx then
          if not (Contents[R.Right+1,y] in TSpace) then
            t:=FirstWord(t);
      if t<>'' then
        Captan.AddBlockName(dtTotal, CurPos, NormalName(t));
      inc(CurPos);
    end;
  Result:=true;
end;

end.
