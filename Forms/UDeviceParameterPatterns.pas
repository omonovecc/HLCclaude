unit UDeviceParameterPatterns;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, UDeviceParameter;

type
  TFormDeviceParameterPatterns = class(TForm)
    PanelButtons: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    ListBox: TListBox;
    ButtonNew: TButton;
    ButtonChange: TButton;
    ButtonDelete: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    FParams      : TDeviceParameters;
  public
    { Public declarations }
    Constructor Create_(Var Params : TDeviceParameters);
  end;

var
  FormDeviceParameterPatterns: TFormDeviceParameterPatterns;

implementation

{$R *.DFM}
Constructor TFormDeviceParameterPatterns.Create_;
Var
  I : integer;
  P : TDeviceParameter;
Begin
  if Not Assigned(Params) then Abort;
  Create(nil);
  FParams:=Params.CopyTo;
  For I:=0 to FParams.Count-1 do
    Begin
      P:=FParams[I];
      ListBox.Items.AddObject(P.Caption,P);
    End;
  if ShowModal=mrCancel then Abort;
  SwapPtr(Pointer(FParams),Pointer(Params));
End;

procedure TFormDeviceParameterPatterns.FormCreate(Sender: TObject);
begin
  FParams:=TDeviceParameters.Create;
  ButtonOk     .Caption:=Ph(phOk                 );
  ButtonCancel .Caption:=Ph(phCancel             );
  ButtonNew    .Caption:=Ph(phNew                );
  ButtonDelete .Caption:=Ph(phDelete             );
  ButtonChange .Caption:=Ph(phEdit               );
end;

procedure TFormDeviceParameterPatterns.FormDestroy(Sender: TObject);
begin
  FParams.Free;
end;

end.
