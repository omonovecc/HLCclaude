unit USelectDeviceParameter;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls,
  UDeviceParameter, UDeviceParameters;

type
  TFormSelectDeviceParameter = class(TForm)
    PanelButtons: TPanel;
    ListBox: TListBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    ButtonUp: TButton;
    ButtonDown: TButton;
    procedure ButtonUpClick(Sender: TObject);
    procedure ButtonDownClick(Sender: TObject);
    procedure ListBoxDblClick(Sender: TObject);
  private
    { Private declarations }
    FDP : TDeviceParameters;
  public
    { Public declarations }
    Function GetActive : integer;
    Function GetActiveParameter : TDeviceParameter;
    Constructor Create_(PS : TDeviceParameters; NeedSort : boolean);
  end;

var
  FormSelectDeviceParameter: TFormSelectDeviceParameter;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase;

Constructor TFormSelectDeviceParameter.Create_(PS : TDeviceParameters; NeedSort : boolean);
Var
  I,J : integer;
  L   : TList;
Begin
  if PS.Count=0 then Abort;
  Create(nil);

  FDP:=PS;

  if NeedSort then Caption:=Ph(phdprParameterOrder)
    else Caption:=Ph(phdprSelectParameter);
  ButtonOk    .Caption:=Ph(phOk     );
  ButtonCancel.Caption:=Ph(phCancel );
  ButtonUp    .Caption:=Ph(phUp     );
  ButtonDown  .Caption:=Ph(phDown   );

  ButtonUp    .Visible:=NeedSort;
  ButtonDown  .Visible:=NeedSort;

  For I:=0 to PS.Count-1 do
    ListBox.Items.AddObject(PS.Params[I].Caption,Pointer(I));

  if ShowModal<>mrOk then Abort;
  L:=TList.Create;
  try
    L.Count:=PS.Count;
    For I:=0 to PS.Count-1 do
      Begin
        J:=Integer(ListBox.Items.Objects[I]);
        L.List[I]:=PS.List[J];
      End;
    Move(L.List^,PS.List^,SizeOf(Pointer)*PS.Count);
  finally
    L.Free;
  End;
End;

Function   TFormSelectDeviceParameter.GetActive : integer;
Begin
  Result:=ListBox.ItemIndex;
  if Result<0 then
    Begin
      ListBox.ItemIndex:=0;
      Result:=0;
    End;
End;

Function  TFormSelectDeviceParameter.GetActiveParameter : TDeviceParameter;
Var I : integer;
Begin
  I:=GetActive;
  if I>=0 then Result:=Pointer(FDP[Integer(ListBox.Items.Objects[I])])
    else Result:=nil;
End;

procedure TFormSelectDeviceParameter.ButtonUpClick(Sender: TObject);
Var I : integer;
begin
  I:=GetActive;
  if I=0 then Exit;
  ListBox.Items.Exchange(I-1,I);
  ListBox.ItemIndex:=I-1;
end;

procedure TFormSelectDeviceParameter.ButtonDownClick(Sender: TObject);
Var I : integer;
begin
  I:=GetActive;
  if I>=ListBox.Items.Count-1 then Exit;
  ListBox.Items.Exchange(I,I+1);
  ListBox.ItemIndex:=I+1;
end;

procedure TFormSelectDeviceParameter.ListBoxDblClick(Sender: TObject);
begin
  ModalResult:=mrOk;
end;

end.
