unit UDialog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Math, ImgList;

type
  TDialogForm = class(TForm)
    PanelButton: TPanel;
    PanelText: TPanel;
    ImageList: TImageList;
    PanelHelp: TPanel;
    ButtonHelp: TButton;
    PanelYes: TPanel;
    ButtonYes: TButton;
    PanelAbort: TPanel;
    ButtonAbort: TButton;
    PanelRetry: TPanel;
    ButtonRetry: TButton;
    PanelAll: TPanel;
    ButtonAll: TButton;
    PanelIgnore: TPanel;
    ButtonIgnore: TButton;
    PanelOk: TPanel;
    ButtonOk: TButton;
    PanelCancel: TPanel;
    ButtonCancel: TButton;
    PanelNo: TPanel;
    ButtonNo: TButton;
    PanelMemo: TPanel;
    Panel2: TPanel;
    PanelShow: TPanel;
    CheckShow: TCheckBox;
    Text: TMemo;
    PanelImage: TPanel;
    Image: TImage;
    PanelTextTop: TPanel;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DialogForm: TDialogForm;

Function MyMessageDlg(const Msg: string; aType: TMsgDlgType;
           aButtons: TMsgDlgButtons; HelpCtx: Longint = 0): Word; overload;
Function MyMessageDlg(const Msg: string; aType: TMsgDlgType;
           aButtons: TMsgDlgButtons; HelpCtx: Longint; Var ShowAgain : boolean): Word; overload;
Function MyMessageDlg(const Msg: string; aType: TMsgDlgType;
           aButtons: TMsgDlgButtons; RegName_Again : string): Word; overload;

implementation

{$R *.DFM}
Uses
  Phrase, ULanguage, UMath, Keys;

Function MyMessageDlg(const Msg: string; aType: TMsgDlgType;
           aButtons: TMsgDlgButtons; RegName_Again : string): Word;
var
  b : boolean;
begin
  b := GetRegBoolean(RegName_Again, True, True);
  if not b then
    begin result := mrCancel; exit; end;
  result := MyMessageDlg(Msg, aType, aButtons, 0, b);
  SetRegBoolean(RegName_Again, b);
end;

Function MyMessageDlg(const Msg: string; aType: TMsgDlgType;
           aButtons: TMsgDlgButtons; HelpCtx: Longint): Word;
var F : boolean;
begin
  F:=False;
  Result:=MyMessageDlg(Msg,aType,aButtons,HelpCtx,F);
end;

Function MyMessageDlg(const Msg: string; aType: TMsgDlgType;
           aButtons: TMsgDlgButtons; HelpCtx: Longint; Var ShowAgain : boolean): Word;
Var I : integer;
Begin
{  Result:=MessageDlg(Msg,aType,aButtons,HelpCtx);
  exit;}
  if (aButtons=[]) or (aButtons=[mbHelp]) then Abort;
  With TDialogForm.Create(nil) do
    try
      Caption:=Msg;
      if not ShowAgain then PanelShow.Visible:=False
        else CheckShow.Caption:=Ph(phDontShowAgain);
      Case aType of
        mtWarning      :
          Begin
            Caption:=Ph(phdlgWarning);
            ImageList.GetBitmap(0,Image.Picture.Bitmap);
          End;
        mtError	       :
          Begin
            Caption:=Ph(phdlgError);
            ImageList.GetBitmap(1,Image.Picture.Bitmap);
          End;
        mtInformation  :
          Begin
            Caption:=Ph(phdlgInformation);
            ImageList.GetBitmap(2,Image.Picture.Bitmap);
          End;
        mtConfirmation :
          Begin
            Caption:=Ph(phdlgConfirmation);
            ImageList.GetBitmap(3,Image.Picture.Bitmap);
          End;
        else Image.Width:=0;
      End;
      PanelHelp  .Visible:=(mbHelp   in aButtons);
      PanelAll   .Visible:=(mbAll    in aButtons);
      PanelIgnore.Visible:=(mbIgnore in aButtons);
      PanelRetry .Visible:=(mbRetry  in aButtons);
      PanelAbort .Visible:=(mbAbort  in aButtons);
      PanelCancel.Visible:=(mbCancel in aButtons);
      PanelOk    .Visible:=(mbOk     in aButtons);
      PanelNo    .Visible:=(mbNo     in aButtons);
      PanelYes   .Visible:=(mbYes    in aButtons);
      if mbOk     in aButtons then ButtonOk.Default:=True else
      if mbYes    in aButtons then ButtonOk.Default:=True else
      if mbAbort  in aButtons then ButtonOk.Default:=True else
      if mbRetry  in aButtons then ButtonOk.Default:=True else
      if mbIgnore in aButtons then ButtonOk.Default:=True else
      if mbNo     in aButtons then ButtonOk.Default:=True else
      if mbAll    in aButtons then ButtonOk.Default:=True else
      if mbCancel in aButtons then ButtonOk.Default:=True;

      ButtonYes   .Caption:=Ph(phYes   );
      ButtonNo    .Caption:=Ph(phNo    );
      ButtonOk    .Caption:=Ph(phOk    );
      ButtonCancel.Caption:=Ph(phCancel);
      ButtonAbort .Caption:=Ph(phAbort );
      ButtonRetry .Caption:=Ph(phRetry );
      ButtonIgnore.Caption:=Ph(phIgnore);
      ButtonAll   .Caption:=Ph(phAll   );
      ButtonHelp  .Caption:=Ph(phHelp  );
      I:=0;
      if PanelHelp  .Visible then Inc(I);
      if PanelAll   .Visible then Inc(I);
      if PanelIgnore.Visible then Inc(I);
      if PanelRetry .Visible then Inc(I);
      if PanelAbort .Visible then Inc(I);
      if PanelCancel.Visible then Inc(I);
      if PanelOk    .Visible then Inc(I);
      if PanelNo    .Visible then Inc(I);
      if PanelYes   .Visible then Inc(I);
      if I=0 then
        Begin
          Height:=Height-PanelButton.Height;
          PanelButton.Height:=0;
        End;
      Width:=Max(350,I*90);
      HelpContext:=HelpCtx;

      Text.Lines.Text:=Msg;
      I:=Text.Lines.Count;
      if I>16 then begin I:=16; Text.ScrollBars:=ssVertical; end;
      ClientHeight:=Max( (I+2)*Canvas.TextHeight('W')+PanelTextTop.Top,PanelImage.Height)
        +PanelShow.Height+PanelButton.Height;

      Result:=ShowModal;
      if Result<>mrCancel then
        ShowAgain:=not CheckShow.Checked;
    finally
      Free;
    End;
End;

end.
