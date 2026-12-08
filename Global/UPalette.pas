unit UPalette;

interface

Uses
  Classes, Graphics, USystem, SystemPlus, SysUtils, uSections;

Type
  TPaletteItemType = (pitLine,pitShape,pitText,pitAll);
  TPaletteItem = class
  private
    FName           : string;
    FColor,FBkColor : TColor;
    FSize           : integer;
    FFontName       : string;
    FFontStyles     : TFontStyles;
    FBlack          : boolean;
    FType           : TPaletteItemType;
    Function    GetName     : string;
    Procedure   SetName(S : string);
    Function    GetColor    : TColor;
    Function    GetBkColor  : TColor;
    Function    GetSize     : integer;
    Function    GetFontName : string;
    Procedure   SetBlack(F : boolean);
    Function    GetType : TPaletteItemType;
    Function    GetFontStyles : TFontStyles;
  public
    property  Name     : string  read  GetName write SetName;
    property  Color    : TColor  read  GetColor;
    property  BkColor  : TColor  read  GetBkColor;
    property  Size     : integer read  GetSize;
    property  FontName : string  read  GetFontName;
    property  Black    : boolean write SetBlack;
    property  IType    : TPaletteItemType read GetType;
    property  FontStyles : TFontStyles    read GetFontStyles;
    Constructor Create     (aType       : TPaletteItemType;
                            aName       : string;
                            aFG,aBG     : TColor;
                            aSize       : integer;
                            aFontName   : string;
                            aFontStyles : TFontStyles);
    Constructor CreateLine (aName : string; aColor : TColor);
    Constructor CreateShape(aName : string; aFG,aBG : TColor);
    Constructor CreateText (aName : string; aFG : TColor;
                            aSize : integer; aFontName : string;
                            aFontStyles : TFontStyles);
    Constructor CreateAll  (aName       : string;
                            aFG,aBG     : TColor;
                            aSize       : integer;
                            aFontName   : string;
                            aFontStyles : TFontStyles);
    Function    CopyTo : TPaletteItem;
    Constructor Load(Stream : TNStream); overload;
    Procedure   Store(Stream : TNStream); overload;
    constructor Load(Index : integer; DSK : TSectionStrings); overload;
    procedure   Store(Index : integer; DSK : TSectionStrings); overload;
  End;

  TPalette = class
  private
    FItems : TList;
    FBlack : boolean;
    Procedure   SetBlack(F : boolean);
    Function    GetItem(Index : integer) : TPaletteItem;
    Procedure   SetItem(Index : integer; Itm : TPaletteItem);
    Function    GetCount : integer;
  public
    property  IsBlack : boolean read FBlack;
    property  Items[Index : integer] : TPaletteItem read GetItem Write SetItem; Default;
    property  Count : integer read GetCount;
    property  AllBlack : boolean write SetBlack;

    Constructor Create;
    Destructor  Destroy; Override;
    Procedure   NewColor(aIndex : integer; P : TPaletteItem);
    Constructor Load(Stream : TNStream; Signature : string); overload;
    Procedure   Store(Stream : TNStream; Signature : string); overload;
    procedure   Load(DSK : TSectionStrings); overload;
    procedure   Save(DSK : TSectionStrings); overload;
  End;

implementation

{------------------- TPaletteItem --------------------------}
Constructor TPaletteItem.Create;
Begin
  Inherited Create;
  FType:=aType;
  FName:=aName; FColor:=aFG; FBkColor:=aBG;
  FSize:=aSize; FFontName:=aFontName; FFontStyles:=aFontStyles;
End;

Constructor TPaletteItem.CreateLine (aName : string; aColor : TColor);
Begin
  Create(pitLine,aName,aColor,0,0,'',[]);
End;

Constructor TPaletteItem.CreateShape(aName : string; aFG,aBG : TColor);
Begin
  Create(pitShape,aName,aFG,aBG,0,'',[]);
End;

Constructor TPaletteItem.CreateText (aName : string; aFG : TColor;
                                     aSize : integer; aFontName : string;
                                     aFontStyles : TFontStyles);
Begin
  Create(pitText,aName,aFG,0,aSize,aFontName,aFontStyles);
End;

Constructor TPaletteItem.CreateAll;
Begin
  Create(pitAll,aName,aFG,aBG,aSize,aFontName,aFontStyles);
End;

Procedure   TPaletteItem.SetBlack(F : boolean);
Begin
  if Assigned(Self) then FBlack:=F;
End;

Function    TPaletteItem.GetName     : string;
Begin
  if Assigned(Self) then Result:=FName
    else Result:='';
End;

Procedure   TPaletteItem.SetName(S : string);
Begin
  if Assigned(Self) then FName:=S;
End;

Function    TPaletteItem.GetColor    : TColor;
Begin
  if Not Assigned(Self) then Result:=clBlack
    else
  if FBlack then Result:=clBlack
    else Result:=FColor;
End;

Function    TPaletteItem.GetBkColor  : TColor;
Begin
  if Not Assigned(Self) then Result:=clWhite
    else
  if FBlack then Result:=clBlack
    else Result:=FBkColor;
End;

Function    TPaletteItem.GetSize     : integer;
Begin
  if Not Assigned(Self) then Result:=10
    else Result:=FSize;
End;

Function    TPaletteItem.GetFontName : string;
Begin
  if Not Assigned(Self) then Result:='Time Roman'
    else Result:=FFontName;
End;

Function    TPaletteItem.CopyTo : TPaletteItem;
Begin
  Result:=nil;
  if Not Assigned(Self) then Exit;
  Result:=TPaletteItem.
    Create(FType,FName,FColor,FBKColor,FSize,FFontName,FFontStyles);
End;

Function    TPaletteItem.GetType : TPaletteItemType;
Begin
  if Assigned(Self) then Result:=FType
    else Result:=pitLine;
End;

Function    TPaletteItem.GetFontStyles : TFontStyles;
Begin
  if Assigned(Self) then Result:=FFontStyles
    else Result:=[];
End;

Constructor TPaletteItem.Load(Stream : TNStream);
Var
  aName           : string;
  aColor,aBkColor : TColor;
  aSize           : integer;
  aFontName       : string;
  aFontStyles     : TFontStyles;
  aType           : TPaletteItemType;
Begin
  if Stream.ReadByte>0 then InvalidNumberVersion(0);
  Stream.Read(aType,SizeOf(aType));
  aColor     :=clWhite;
  aBkColor   :=clWhite;
  aSize      :=4;
  aFontName  :='';
  aFontStyles:=[];
  Case aType of
    pitLine :
      Begin
        aColor:=Stream.ReadInt;
      End;
    pitShape :
      Begin
        aColor  :=Stream.ReadInt;
        aBkColor:=Stream.ReadInt;
      End;
    pitText :
      Begin
        aColor   :=Stream.ReadInt;
        aSize    :=Stream.ReadInt;
        aFontName:=Stream.ReadStr;
        Stream.Read(aFontStyles,SizeOf(aFontStyles));
      End;
    pitAll :
      Begin
        aColor   :=Stream.ReadInt;
        aBkColor :=Stream.ReadInt;
        aSize    :=Stream.ReadInt;
        aFontName:=Stream.ReadStr;
        Stream.Read(aFontStyles,SizeOf(aFontStyles));
      End;
    else Abort;
  End;
  Create(aType,aName,aColor,aBkColor,aSize,aFontName,aFontStyles);
End;

Procedure   TPaletteItem.Store(Stream : TNStream);
Begin
  Stream.WriteByte(0);
  Stream.Write(FType,SizeOf(FType));
  Case FType of
    pitLine :
      Begin
        Stream.WriteInt(FColor);
      End;
    pitShape :
      Begin
        Stream.WriteInt(FColor);
        Stream.WriteInt(FBkColor);
      End;
    pitText :
      Begin
        Stream.WriteInt(FColor);
        Stream.WriteInt(FSize);
        Stream.WriteStr(FFontName);
        Stream.Write(FFontStyles,SizeOf(FFontStyles));
      End;
    pitAll :
      Begin
        Stream.WriteInt(FColor);
        Stream.WriteInt(FBkColor);
        Stream.WriteInt(FSize);
        Stream.WriteStr(FFontName);
        Stream.Write(FFontStyles,SizeOf(FFontStyles));
      End;
    else Abort;
  End;
End;

Constructor TPaletteItem.Load(Index : integer; DSK : TSectionStrings);
Var
  aName           : string;
  aColor,aBkColor : TColor;
  aSize           : integer;
  aFontName       : string;
  aFontStyles     : TFontStyles;
  aType           : TPaletteItemType;
Begin
  ASSERT(false);
{  Stream.Read(aType,SizeOf(aType));
  aColor     :=clWhite;
  aBkColor   :=clWhite;
  aSize      :=4;
  aFontName  :='';
  aFontStyles:=[];
  Case aType of
    pitLine :
      Begin
        aColor:=Stream.ReadInt;
      End;
    pitShape :
      Begin
        aColor  :=Stream.ReadInt;
        aBkColor:=Stream.ReadInt;
      End;
    pitText :
      Begin
        aColor   :=Stream.ReadInt;
        aSize    :=Stream.ReadInt;
        aFontName:=Stream.ReadStr;
        Stream.Read(aFontStyles,SizeOf(aFontStyles));
      End;
    pitAll :
      Begin
        aColor   :=Stream.ReadInt;
        aBkColor :=Stream.ReadInt;
        aSize    :=Stream.ReadInt;
        aFontName:=Stream.ReadStr;
        Stream.Read(aFontStyles,SizeOf(aFontStyles));
      End;
    else Abort;
  End;
  Create(aType,aName,aColor,aBkColor,aSize,aFontName,aFontStyles);}
End;

Procedure   TPaletteItem.Store(Index : integer; DSK : TSectionStrings);
Begin
  ASSERT(False);
{  Stream.WriteByte(0);
  Stream.Write(FType,SizeOf(FType));
  Case FType of
    pitLine :
      Begin
        Stream.WriteInt(FColor);
      End;
    pitShape :
      Begin
        Stream.WriteInt(FColor);
        Stream.WriteInt(FBkColor);
      End;
    pitText :
      Begin
        Stream.WriteInt(FColor);
        Stream.WriteInt(FSize);
        Stream.WriteStr(FFontName);
        Stream.Write(FFontStyles,SizeOf(FFontStyles));
      End;
    pitAll :
      Begin
        Stream.WriteInt(FColor);
        Stream.WriteInt(FBkColor);
        Stream.WriteInt(FSize);
        Stream.WriteStr(FFontName);
        Stream.Write(FFontStyles,SizeOf(FFontStyles));
      End;
    else Abort;
  End;}
End;

{ TPalette }
Constructor TPalette.Create;
Begin
  Inherited Create;
  FItems:=TList.Create;
End;

Destructor  TPalette.Destroy;
Var I : integer;
Begin
  For I:=0 to Count-1 do TObject(FItems[I]).Free;
  FItems.Free;
  Inherited Destroy;
End;

Function    TPalette.GetCount : integer;
Begin
  Result:=FItems.Count;
End;

Function    TPalette.GetItem(Index : integer) : TPaletteItem;
Begin
  if (Index<0) or (Index>FItems.Count-1) then Result:=nil
    else Result:=FItems[Index];
End;

Procedure   TPalette.SetItem(Index : integer; Itm : TPaletteItem);
Begin
  NewColor(Index,Itm);
End;

Procedure   TPalette.NewColor(aIndex : integer; P : TPaletteItem);
Var S : string;
Begin
  While Count<aIndex+1 do FItems.Add(nil);
  S:=Items[aIndex].Name;
  Items[aIndex].Free;
  FItems[aIndex]:=P;
  if (S<>'') and Assigned(P) then P.Name:=S;
End;

Procedure   TPalette.SetBlack(F : boolean);
Var I : integer;
Begin
  FBlack:=F;
  For I:=0 to Count-1 do Items[I].Black:=F;
End;

constructor TPalette.Load(Stream : TNStream; Signature : string);
var
  I,J : integer;
  B   : byte;
begin
  Create;
  if Stream.ReadStrOnly(Length(Signature))<>Signature then
    raise EDataFormatError.Create('');
  j := Stream.ReadInt;
  for I:=1 to j do
    begin
      B := Stream.ReadByte;
      if B = 1 then FItems.Add(TPaletteItem.Load(Stream))
        else FItems.Add(nil);
    end;
end;

Procedure   TPalette.Store(Stream : TNStream; Signature : string);
Var I : integer;
Begin
  Stream.WriteStrOnly(Signature);
  Stream.WriteInt(Count);
  For I:=0 to Count-1 do
    if Assigned(Items[I]) then
      Begin
        Stream.WriteByte(1);
        Items[I].Store(Stream);
      End
    else Stream.WriteByte(0);
End;

procedure TPalette.Load(DSK: TSectionStrings);
var
  I,J : integer;
  B   : byte;
begin
  ASSERT(false);
{  j := Stream.ReadInt;
  for i := 1 to j do
    begin
      B := Stream.ReadByte;
      if B = 1 then FItems.Add(TPaletteItem.Load(Stream))
        else FItems.Add(nil);
    end;}
end;

procedure TPalette.Save(DSK: TSectionStrings);
Var I : integer;
Begin
  assert(false);
{  Stream.WriteStrOnly(Signature);
  Stream.WriteInt(Count);
  For I:=0 to Count-1 do
    if Assigned(Items[I]) then
      Begin
        Stream.WriteByte(1);
        Items[I].Store(Stream);
      End
    else Stream.WriteByte(0);}
end;

end.
