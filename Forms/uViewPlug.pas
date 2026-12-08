unit uViewPlug;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ActiveX, OleCtnrs, StdCtrls, Menus, ExtCtrls, axctrls;

type
  TFormViewPlug = class(TForm)
    OleContainer1: TOleContainer;
    Button1: TButton;
    Edit1: TEdit;
    Edit2: TEdit;
    Button2: TButton;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    Image1: TImage;
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormViewPlug: TFormViewPlug;

implementation

{$R *.DFM}
Uses
  uViewItems_TLB;

Type
  TViewPlugin = class
  private
  public
    Lib : integer;
    List : TStringList;
    Factory : IClassFactory;
    constructor Create(PlugFile : string);
    destructor  Destroy; override;
  end;

{ TViewPlugin }

constructor TViewPlugin.Create(PlugFile: string);
Type
  THLCCAD_GetFactory = function(var P : IClassFactory) : HResult; stdcall;
var
  I,J : integer;
  Proc : THLCCAD_GetFactory;
  E : IViewEnum;
  S1 : PChar;
  ID : TGUID;
begin
  inherited Create;
  Lib:=LoadLibrary(PChar(PlugFile));
  if Lib=0 then abort;

  Proc:=GetProcAddress(Lib,'HLCCAD_GetFactory');
  if not Assigned(Proc) then abort;
  if Proc(Factory)<>s_Ok then abort;
  if Factory=nil then abort;

  if Factory.CreateInstance(nil,IID_IViewEnum,E)<>s_Ok then abort;

  E.GetCount(J);
  for I:=0 to J-1 do
    begin
      E.GetDescribe(I,S1,ID);

    end;
end;

destructor TViewPlugin.Destroy;
begin
  FreeLibrary(Lib);
  inherited;

end;

procedure TFormViewPlug.Button1Click(Sender: TObject);
begin
  OleContainer1.InsertObjectDialog;
end;

procedure TFormViewPlug.FormCreate(Sender: TObject);
var
  F : TFileStream;
begin
  F := TFileStream.Create('D:\1.ole',fmOpenRead);
  OleContainer1.LoadFromStream(F);
  F.Free;
  Show;
end;

procedure TFormViewPlug.FormClose(Sender: TObject;
  var Action: TCloseAction);
var
  F : TFileStream;
begin
  F := TFileStream.Create('D:\1.ole',fmCreate);
  OleContainer1.SaveToStream(F);
  F.Free;
  Action:=caFree;
end;

procedure TFormViewPlug.Button2Click(Sender: TObject);
var
  M : TMetafile;
  MC : TMetafileCanvas;
  G : TOLEGraphic;
  H : HGlobal;
  V : IViewObject;
  D : IDataObject;
  medium: TStgMedium;
  F : TFormatEtc;
begin
  Image1.Picture:=nil;
  D:=OleContainer1.OleObjectInterface as IDataObject;
  F.cfFormat:=TYMED_MFPICT;
  F.ptd:=nil;
  F.dwAspect:=DVASPECT_CONTENT;
  F.lindex:=-1;
  F.tymed:=TYMED_MFPICT;

  D.GetData(F,medium);

  M:=TMetafile.Create;
  M.Handle:=medium.hEnhMetaFile;
  Image1.Canvas.Draw(0,0,M);
  exit;

  V:=OleContainer1.OleObjectInterface as IViewObject;
  OleDraw(OleContainer1.OleObjectInterface,DVASPECT_CONTENT,
    Image1.Canvas.Handle,Rect(0,0,Image1.Width,Image1.Height));
  exit;

  M:=TMetafile.Create;
  G := TOLEGraphic.Create;

  M.LoadFromClipboardFormat(CF_ENHMETAFILE, 0, 0);
  Image1.Canvas.Draw(0,0,M);

  MC := TMetafileCanvas.Create(M,OleContainer1.GetIconMetaPict);
end;

end.
