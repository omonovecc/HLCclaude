unit UTeach;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, OleCtrls, SHDocVw, ExtCtrls, StdCtrls, Menus;

type
  TFormTeach = class(TForm)
    PanelButton: TPanel;
    PanelMain: TPanel;
    HTML: TWebBrowser;
    ButtonPrev: TButton;
    ButtonNext: TButton;
    ButtonContents: TButton;
    PopupMenu: TPopupMenu;
    procedure ButtonNextClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure HTMLBeforeNavigate2(Sender: TObject; const pDisp: IDispatch;
      var URL, Flags, TargetFrameName, PostData, Headers: OleVariant;
      var Cancel: WordBool);
    procedure ButtonPrevClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HTMLNavigateComplete2(Sender: TObject;
      const pDisp: IDispatch; var URL: OleVariant);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ButtonContentsClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
  private
    { Private declarations }
    FContents : TStringList;
    FCIndex   : integer;
    FCPath    : string;
    FLock     : integer;
    procedure  SetCPath(S : string);
    Procedure  SetIndex(I : integer);
    procedure  SetLanguage(S : string);
    procedure  OnMenuContentsClick(Sender: TObject);

    Procedure  Fresh;
  public
    { Public declarations }
    property CPath : string read FCPath write SetCPath;
    property CIndex : integer read FCIndex write SetIndex;
    property Language : string write SetLanguage;
    
    Procedure  Go(aPath : string; aIndex : integer);
    Procedure  LoadPhrase;
  end;

var
  FormTeach: TFormTeach;

procedure StartTeach(Path : string);

implementation

{$R *.DFM}
Uses
  uDesktop,
  UMain, UHelp, Math;

procedure StartTeach(Path : string);
begin
  if not assigned(FormTeach) then FormTeach:=TFormTeach.Create(Application);
  FormTeach.Language:=MainForm.LNGName;
  ShowWindow(FormTeach);
  FormTeach.FLock:=0;
  FormTeach.Go(Path,0);
end;

Procedure  TFormTeach.LoadPhrase;
begin
  if not assigned(Self) then exit;
  Language:=MainForm.LNGName;
end;

Procedure  TFormTeach.Fresh;
begin
  if FLock<>0 then exit;
  if FCIndex<0 then exit;
  Inc(FLock);
  if FCIndex>=0 then
    begin
      Caption:=FContents[FCIndex];
      HTML.Navigate(CPath+IntToStr(FCIndex)+'.htm');
    end;
end;

procedure  TFormTeach.SetLanguage(S : string);
begin
  Fresh;
end;

procedure  TFormTeach.SetCPath(S : string);
begin
  Inc(FLock);
  try
    FCIndex:=-1;
    FCPath:=S;
    FContents.Clear;
    try FContents.LoadFromFile(FCPath+'contents.lst');
    except end;
  finally
    Dec(FLock);
  end;
  CIndex:=0;
end;

Procedure  TFormTeach.SetIndex(I : integer);
var F : boolean;
begin
  if I>=FContents.Count then I:=-1;
  FCIndex:=I;
  F:=FContents.Count>0;
  ButtonPrev.Enabled:=(I>0) and F;
  ButtonNext.Enabled:=(I+1<FContents.Count) and F;
  Fresh;
end;

Procedure  TFormTeach.Go(aPath : string; aIndex : integer);
begin
  Inc(FLock);
  try
    CPath:=aPath;
    CIndex:=aIndex;
  finally
    Dec(FLock);
  end;
  Fresh;
end;

procedure TFormTeach.ButtonNextClick(Sender: TObject);
begin
  CIndex:=CIndex+1;
end;

procedure TFormTeach.FormCreate(Sender: TObject);
begin
  MainForm.MViewTeach.Enabled:=True;
  FContents:=TStringList.Create;
  FCIndex:=-1;
  Top:=0;
  Left:=Screen.Width-Width;
  ShowWindow(Self);
end;

procedure TFormTeach.HTMLBeforeNavigate2(Sender: TObject;
  const pDisp: IDispatch; var URL, Flags, TargetFrameName, PostData,
  Headers: OleVariant; var Cancel: WordBool);
begin
  Cancel:=(FLock=0);
  if FLock=0 then StartHelp(String(URL));
end;

procedure TFormTeach.ButtonPrevClick(Sender: TObject);
begin
  CIndex:=CIndex-1;
end;

procedure TFormTeach.FormDestroy(Sender: TObject);
begin
  MainForm.MViewTeach.Enabled:=True;
  FormTeach:=nil;
  FContents.Free;
end;

procedure TFormTeach.HTMLNavigateComplete2(Sender: TObject;
  const pDisp: IDispatch; var URL: OleVariant);
begin
  Dec(FLock);
end;

procedure TFormTeach.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;
end;

procedure TFormTeach.OnMenuContentsClick(Sender: TObject);
begin
  CIndex:=TMenuItem(Sender).Tag;
end;

procedure TFormTeach.ButtonContentsClick(Sender: TObject);
var
  I : integer;
  M : TMenuItem;
  P : TPoint;
begin
  if FContents.Count=0 then exit;
  Cursor:=crHourGlass;
  try
    PopupMenu.Items.Clear;
    For I:=0 to FContents.Count-1 do
      begin
        M:=TMenuItem.Create(PopupMenu);
        PopupMenu.Items.Add(M);
        M.Caption:=IntToStr(I+1)+'. '+FContents[I];
        M.OnClick:=OnMenuContentsClick;
        M.Tag:=I;
      end;
    P.X:=ButtonContents.Left; P.Y:=ButtonContents.Top+ButtonContents.Height;
    P:=PanelButton.ClientToScreen(P);
  finally
    Cursor:=crDefault;
  end;
  PopupMenu.Popup(P.X,P.Y);
end;

procedure TFormTeach.FormResize(Sender: TObject);
var I : integer;
begin
  I:=PanelButton.ClientWidth-ButtonContents.Width;
  ButtonContents.Left:=PanelButton.ClientWidth-ButtonContents.Width;
  I:=I div 2;
  ButtonPrev.Width:=I;
  ButtonNext.Left:=I;
  ButtonNext.Width:=I;
end;

end.
