unit UCopyForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Gauges;

type
  TCancelEvent = procedure(Sender : TObject);

  TFormCopy = class(TForm)
    ButtonCancel: TButton;
    CopyLabel: TLabel;
    CopyBar: TGauge;
    procedure FormCreate(Sender: TObject);
    procedure ButtonCancelClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    FOnCancel : TCancelEvent;
    FList     : TStringList;
    Function   GetFullName : string;
  public
    { Public declarations }
    property  OnCancel : TCancelEvent write FOnCancel;
    property  FullName : string read GetFullName;
    Procedure  Push(S : string);
    Procedure  Pop;
  end;

var
  FormCopy: TFormCopy;

Function CreateCopyForm(aShowBar : boolean; aOnCancel : TCancelEvent) : TFormCopy;

implementation

{$R *.DFM}

Uses
  uDesktop,
  ULanguage, Phrase, USystem;

Function CreateCopyForm(aShowBar : boolean; aOnCancel : TCancelEvent) : TFormCopy;
Begin
  Result:=TFormCopy.Create(nil);
  Result.CopyBar.Visible:=aShowBar;
  if Assigned(aOnCancel) then Result.OnCancel:=aOnCancel;
End;

Function   TFormCopy.GetFullName : string;
Begin
  Result:=FList.Text;
End;

Procedure  TFormCopy.Push(S : string);
Var I : integer;
Begin
  I:=FList.Count;
  if I>0 then FList[I-1]:=FList[I-1]+'\';
  FList.Add(S);
  CopyLabel.Caption:=FList.Text;
  CopyLabel.Update;
End;

Procedure  TFormCopy.Pop;
Var I : integer;
Begin
  I:=FList.Count;
  if I=0 then Exit;
  FList.Delete(I-1);
  I:=FList.Count;
  if I>0 then FList[I-1]:=Copy(FList[I-1],1,Length(FList[I-1])-1);
  CopyLabel.Caption:=FList.Text;
  CopyLabel.Update;
End;

procedure TFormCopy.FormCreate(Sender: TObject);
begin
  FList:=TStringList.Create;
  if IsLanguageLoaded then
    Begin
      Caption:=CStrToStr(Ph(phmnCopy));
      ButtonCancel.Caption:=Ph(phCancel);
    End;
  ShowWindow(Self);
end;

procedure TFormCopy.ButtonCancelClick(Sender: TObject);
begin
  if Assigned(FOnCancel) then FOnCancel(Self);
end;

procedure TFormCopy.FormDestroy(Sender: TObject);
begin
  FList.Free;
end;

end.
