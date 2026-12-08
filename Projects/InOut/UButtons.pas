unit UButtons;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, SystemPlus;

type
  RButtonsInfo = record
    Button   : TPoint;
    Distance : TPoint;
    Flat     : boolean;
    Size     : TPoint;
    Names    : string;
  end;

  TFormButtons = class(TForm)
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    KI       : RButtonsInfo;
    Strs     : TStringList;
    Procedure  SpeedButtonClick(Sender : TObject);
  public
    { Public declarations }
    Counts   : PInts;
    Modified : boolean;
    Procedure Init(const aKI : RButtonsInfo);
  end;

var
  FormButtons: TFormButtons;

Function  CreateKeyForm(const BI : RButtonsInfo) : TFormButtons;
Procedure SetButtonsInfoFrom(var BI : RButtonsInfo; Ptr : PByte; Size : integer);
Procedure SetButtonsInfoTo(var BI : RButtonsInfo; var P : PByte; var Size : integer);

implementation

{$R *.DFM}
Const
  ButtonSignature = $FBCB;

Procedure SetButtonsInfoFrom(var BI : RButtonsInfo; Ptr : PByte; Size : integer);
var I : integer;
begin
  BI.Names:='';
  FillChar(BI,SizeOf(RButtonsInfo),0);
  BI.Button.X:=30; BI.Button.Y:=30;
  BI.Distance.X:=5; BI.Distance.Y:=5;
  BI.Size.X:=4; BI.Size.Y:=4;

  if Size<SizeOf(RButtonsInfo)+SizeOf(Integer) then exit;
  if PInteger(Ptr)^<>ButtonSignature then exit;
  Inc(Ptr,SizeOf(Integer));
  I:=SizeOf(RButtonsInfo)-SizeOf(Pointer);
  Move(Ptr^,BI,I);
  Inc(Ptr,I);
  I:=PInteger(Ptr)^;
  SetLength(BI.Names,I);
  Inc(Ptr,SizeOf(Integer));
  if I>0 then Move(Ptr^,BI.Names[1],I);
end;

Procedure SetButtonsInfoTo(var BI : RButtonsInfo; var P : PByte; var Size : integer);
var
  I : integer;
  Ptr : PByte;
begin
  Size:=SizeOf(RButtonsInfo)+SizeOf(Integer)+Length(BI.Names);
  GetMem(P,Size);
  Ptr:=Pointer(P);
  PInteger(Ptr)^:=ButtonSignature;
  Inc(Ptr,SizeOf(Integer));
  I:=SizeOf(RButtonsInfo)-SizeOf(Pointer);
  Move(BI,Ptr^,I);
  Inc(Ptr,I);
  I:=length(BI.Names);
  PInteger(Ptr)^:=I;
  Inc(Ptr,SizeOf(Integer));
  if I>0 then
    Move(BI.Names[1],Ptr^,I);
end;

Function  CreateKeyForm(const BI : RButtonsInfo) : TFormButtons;
begin
  Result:=TFormButtons.Create(nil);
  Result.Init(BI);
end;

Procedure  TFormButtons.SpeedButtonClick(Sender : TObject);
var
   B : TSpeedButton absolute Sender;
begin
  if B.Down then Counts^[B.Tag]:=1 else Counts^[B.Tag]:=0;
  Modified:=True;
end;

procedure TFormButtons.FormKeyPress(Sender: TObject; var Key: Char);
var
  I : integer;
  B : TSpeedButton;
begin
  For I:=0 to Strs.Count-1 do
    if Copy(Strs[I],1,1)=Key then
      begin
        B:=Pointer(Strs.Objects[I]);
        if B<>nil then
          begin
            B.Down:=not B.Down;
            SpeedButtonClick(B);
          end;
        exit;
      end;
end;

Procedure TFormButtons.Init(const aKI : RButtonsInfo);
var
  I,X,Y : integer;
  B   : TSpeedButton;
begin
  KI:=aKI;
  I:=KI.Size.X*KI.Size.Y;
  I:=I*SizeOf(Integer);
  if Counts=nil then GetMem(Counts,I);
  FillChar(Counts^,I,0);

  Width :=(KI.Button.X+KI.Distance.X)*KI.Size.X+KI.Distance.X+(Width-ClientWidth);
  Height:=(KI.Button.Y+KI.Distance.X)*KI.Size.Y+KI.Distance.X+(Height-ClientHeight);
  if Strs=nil then Strs:=TStringList.Create;
  Strs.Text:=KI.Names;
  I:=0;
  For Y:=0 to KI.Size.Y-1 do
    For X:=0 to KI.Size.X-1 do
      begin
        B:=TSpeedButton.Create(Self);
        B.Parent:=Self;
        B.OnClick:=SpeedButtonClick;
        B.Left:=(KI.Button.X+KI.Distance.X)*X+KI.Distance.X;
        B.Top :=(KI.Button.Y+KI.Distance.X)*Y+KI.Distance.X;
        B.Width:=KI.Button.X;
        B.Height:=KI.Button.Y;
        B.AllowAllUp:=True;
        B.GroupIndex:=I+1;
        B.Tag:=I;

        if I<Strs.Count then
          begin
            B.Caption:=Strs[I];
            Strs.Objects[I]:=B;
          end;
        Inc(I);
      end;
end;

procedure TFormButtons.FormDestroy(Sender: TObject);
begin
  Strs.Free;
end;

end.
