unit uVCLExt;

interface

uses
  Windows, Classes, Controls, Graphics, ImgList;

type
  TImageListNamed = class
  private
    fNames : TStringList;
    fImages : TImageList;
    function GetBitmap(const Name : string; NeedLoad : boolean = True) : TBitmap;
    function AddBitmapFrom(const Name: string; B: TBitmap): integer;
  public
    property Names : TStringList read fNames;
    property Images : TImageList read fImages;
    function GetImage(Name: string; NeedLoad : boolean = True): integer;
    function AddImage(const Name : string; const MergeName : string = ''; CopyMode : TCopyMode = cmMergeCopy) : integer;
    constructor Create(Width,Height : integer);
    destructor  Destroy; override;
  end;

implementation

{ TImageListNamed }

function TImageListNamed.GetImage(Name : string; NeedLoad : boolean = True) : integer;
var
  B : TBitmap;
begin
  if Names=nil then fNames:=TStringList.Create;
  Result:=Names.IndexOf(Name);
  if not NeedLoad then exit;
  if Result>=0 then exit;
  B:=TBitmap.Create;
  try
    B.Handle:=LoadBitmap(HInstance,PChar(Name));
  except exit end;
  if B.Empty then exit;
  B.Transparent:=True;
  B.TransparentColor:=B.Canvas.Pixels[0,0];
  try
    Result:=Images.AddMasked(B,B.Canvas.Pixels[0,0]);
  except exit; end;
  fNames.Add(Name);
end;

function TImageListNamed.GetBitmap(const Name : string; NeedLoad : boolean = True) : TBitmap;
begin
  Result:=TBitmap.Create;
  try
    Images.GetBitmap(GetImage(Name,NeedLoad),Result);
  except
    Result.Free; raise;
  end;
end;

function TImageListNamed.AddBitmapFrom(const Name : string; B : TBitmap) : integer;
begin
  Names.Add(Name);
  B.Transparent:=True;
  B.TransparentColor:=B.Canvas.Pixels[0,0];
  try
    Result:=Images.AddMasked(B,B.Canvas.Pixels[0,0]);
  except Result:=-1; end;
end;

function TImageListNamed.AddImage(const Name : string; const MergeName : string = ''; CopyMode : TCopyMode = cmMergeCopy) : integer;
var
  B1,B2 : TBitmap;
begin
  B1:=nil; B2:=nil;
  if MergeName<>'' then
    begin
      Result:=GetImage(Name+'+'+MergeName,False);
      if Result>=0 then exit;

      try
        Images.BkColor:=clFuchsia;
        B1:=GetBitmap(Name);
        B2:=GetBitmap(MergeName);


        B2.Transparent:=True;
        B2.TransparentColor:=B2.Canvas.Pixels[0,0];

        B1.Canvas.CopyMode:=CopyMode;
        B1.Canvas.Draw(0,0,B2);
                        
        Result:=AddBitmapFrom(Name+'+'+MergeName,B1);
      finally
        Images.BkColor:=clNone;
        B1.Free; B2.Free;
      end;
    end
  else
    Result:=GetImage(Name);
end;

destructor TImageListNamed.Destroy;
begin
  fNames.Free;
  fImages.Free;
  inherited;
end;

constructor TImageListNamed.Create(Width, Height: integer);
begin
  if Images=nil then fImages:=TImageList.Create(nil);
  Images.Width:=Width;
  Images.Height:=Height;
//  Images.BkColor:=clFuchsia;
//  Images.BlendColor:=clFuchsia;
end;

end.
