unit UBaseClass;

interface

Uses
  USystem, Menus, Windows, Controls, Classes, UImageWithScroll,
  MemoryWizard,
  UConsts, UPalette, SystemPlus;

Const
  // Флаги TConnect
  flEnabled   = 1; // Работа разрешена
  // Флаги TContact
  flHideValue = 1; // Скрыть значения

Type
  TBaseClass = class;

  // Режим перемещения редактора связей
  TDragRegime = (drNone,drDeviceMove,drDeviceSize,drIOMove,drHubMove,
    drLineDraw,drHubDraw,drValueMove,drContact,drCorpus,drText,
    drNewContact,drAutoLine,drBlockMove);

  RDragData = record
    What : TDragRegime;
    Ptr  : TBaseClass;
    Rect : TRect;
  End;

  TBaseClass = class({$IFDEF Debug}TBase{$ELSE}TBaseInterfaced{$ENDIF})
    Function  GetEnabled : boolean;
    Procedure SetEnabled(F : boolean);
    Procedure SetFlags(AFlag : word; Enable : boolean);
    Function  GetFlags(AFlag : word) : boolean;
  public
    FFlags   : word;
    ClipName : string;

    property Enabled : boolean read GetEnabled write SetEnabled;
    property Flags[Index : word] : boolean read GetFlags write SetFlags;
    { Методы }            
    Function  ReadData(Stream : TNStream) : boolean;    Virtual;
    Function  WriteData(Stream : TNStream) : boolean;   Virtual;

    Procedure Draw(Image : TImageWithScroll; Palette : TPalette); Virtual;
    Procedure ReSize(FZoomScale : Double; OldFZoomScale : Double); Virtual;
    procedure ReHub(FZoomScale, OldFZoomScale : Double); Virtual;
    Function  CursorIn(X,Y : integer) : boolean;      Virtual;

    Procedure CopyToString(S : TINIStrings);          Virtual;
    Procedure CopyFromString(S : TINIStrings);        Virtual;
    Procedure CopyToClip;                             Virtual;
    Procedure CopyFromClip;                           Virtual;
  End;

  TBaseList = class(TNList)
    ACount : integer;
    Function  ReadData(Stream : TNStream) : boolean;  Virtual;
    Function  WriteData(Stream : TNStream) : boolean; Virtual;
  End;

implementation

Uses
  SysUtils;
{------------------ TBaseClass -------------------}
Procedure TBaseClass.CopyToString(S : TINIStrings);
Begin
  S.Values['ClassName']:=ClassName;
  S.Values['Flags'    ]:=IntToStr(FFlags);
End;

Procedure TBaseClass.CopyFromString(S : TINIStrings);
Var SS : string;
Begin
  SS:=ClassName;
  if S.Values['ClassName']<>SS then Abort;
  FFlags:=StrToInt(S.Values['Flags']);
End;

Function  TBaseClass.GetEnabled : boolean;
Begin
  Result:=Flags[flEnabled];
End;

Procedure TBaseClass.SetEnabled(F : boolean);
Begin
  Flags[flEnabled]:=F;
End;

Procedure TBaseClass.SetFlags(AFlag : word; Enable : boolean);
Begin
  if Enable then
    FFlags:=FFlags or AFlag
  else
    FFlags:=FFlags and Not AFlag;
End;

Function  TBaseClass.GetFlags(aFlag : word) : boolean;
Begin
  Result:=(FFlags and aFlag)=aFlag;
End;

Function  TBaseClass.ReadData(Stream : TNStream) : boolean;
Begin
  Stream.Read(FFlags,SizeOf(FFlags));
  Result:=True;
End;

Function  TBaseClass.WriteData(Stream : TNStream) : boolean;
Begin
  Stream.Write(FFlags,SizeOf(FFlags));
  Result:=True;
End;

Procedure TBaseClass.Draw;
Begin
End;

Procedure TBaseClass.ReSize;
begin
end;

procedure TBaseClass.ReHub;
begin
end;

Function  TBaseClass.CursorIn(X,Y : integer) : boolean;
Begin
  Result:=False;
End;

Procedure   TBaseClass.CopyToClip;
Var
  S : TINIStrings;
Begin
  S:=TINIStrings.Create;
  try
    CopyToString(S);
    PutToClip(S.Text);
  finally
    S.Free;
  End;
End;

Procedure   TBaseClass.CopyFromClip;
Var
  S : TINIStrings;
Begin
  S:=TINIStrings.Create;
  try
    S.Text:=GetFromClip;
    CopyFromString(S);
  finally
    S.Free;
  End;
End;

{---------------------- TBaseList -----------------------}
Function  TBaseList.ReadData(Stream : TNStream) : boolean;
Begin
  Stream.Read(ACount,SizeOf(ACount));
  ReadData:=True;
End;

Function  TBaseList.WriteData(Stream : TNStream) : boolean;
Var
  I : integer;
Begin
  Stream.Write(Count,SizeOf(Count));
  For I:=0 to Count-1 do TBaseClass(Items[I]).WriteData(Stream);
  WriteData:=True;
End;

end.
