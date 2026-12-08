unit ULineParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, UExtDesigner, 
  UHelp, IntTypes,
  UNet, USystem, UMessageWindow;

type
  TLineParametersForm = class(TForm)
    EditLName: TEdit;
    LabelLName: TLabel;
    EditRName: TEdit;
    LabelRName: TLabel;
    LabelType: TLabel;
    ComboBoxLineType: TComboBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    ButtonDelete: TButton;
    procedure ButtonOkClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(C : TConnect);
    Procedure   SetData(C : TConnect);
    Procedure   GetData(C : TConnect);
    Procedure   LoadPhrase;
  end;

var
  LineParametersForm: TLineParametersForm;

Procedure ValidLineName(Var Name : string);

implementation

Uses
  UConsts, ULanguage, Phrase;

{$R *.DFM}
Constructor TLineParametersForm.Create_(C : TConnect);
Begin
  Create(nil);
  LoadPhrase;
  SetData(C);
  Case ShowModal of
    mrOk    : GetData(C);
    mrAbort : C.Disconnect;
    else Abort;
  End;
End;

Procedure TLineParametersForm.SetData(C : TConnect);
Begin
  EditLName.Text:=C.LName;
  EditRName.Text:=C.RName;
  if C.LType=ltLine then
    ComboBoxLineType.ItemIndex:=0 else ComboBoxLineType.ItemIndex:=1;
 if C.Direct in [drUp,drDown] then
   Begin
     LabelLName.Caption:=Ph(phlpUpName   );
     LabelRName.Caption:=Ph(phlpDownName );
   End
 else
   Begin
     LabelLName.Caption:=Ph(phlpLeftName );
     LabelRName.Caption:=Ph(phlpRightName);
   End;
End;

Procedure TLineParametersForm.GetData(C : TConnect);
Begin
  C.LName:=EditLName.Text;
  C.RName:=EditRName.Text;
  if ComboBoxLineType.ItemIndex=0 then
    C.LType:=ltLine else C.LType:=ltBus;
End;

Procedure ValidLineName(Var Name : string);
{ Режим сканирования }
Type
  TScanRegime = (
    srUnder,srFirstChar,srName,srFirstNumber,srSecondNumber,srPoint,
    srFirstNumberAlways);
Var
  S : string;
  Pos,I : integer;
  State : TScanRegime;
Begin
  { Удалим пробелы }
  S:='';
  For I:=1 to Length(Name) do
    if Not (Name[I] in [' ','?']) then S:=S+Name[I];
  if S='' then Exit;
  Name:=S; Pos:=1; State:=srUnder;
  While Pos<=Length(Name) do
    Begin
      Case State of
        srUnder :
          Begin
            if Name[Pos]<>'^' then Dec(Pos);
            State:=srFirstChar;
          End;
        srFirstChar    :
          if Not (Name[Pos] in NameChar) then
            raise ECompileError.Create(erWarning,
              Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12)
          else State:=srName;
        srName         :
          Case Name[Pos] of
            '['        : State:=srFirstNumberAlways;
            ','        : State:=srUnder;
            else
              if Not (Name[Pos] in NameChar) then
                raise ECompileError.Create(erWarning,
                  Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12);
          End;
        srFirstNumberAlways  :
          if Name[Pos] in NumberChar then
            State:=srFirstNumber
              else
            raise ECompileError.Create(erWarning,
              Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12);
        srFirstNumber  :
          Case Name[Pos] of
            ']'        : State:=srPoint;
            ','        : State:=srFirstNumber;
            '-'        : State:=srSecondNumber;
            else
              if Not (Name[Pos] in NumberChar) then
                raise ECompileError.Create(erWarning,
                  Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12);
          End;
        srSecondNumber :
          Case Name[Pos] of
            ']'        : State:=srPoint;
            ','        : State:=srFirstNumberAlways;
            else
              if Not (Name[Pos] in NumberChar) then
                raise ECompileError.Create(erWarning,
                  Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12);
          End;
        srPoint        :
          Case Name[Pos] of
            ','        : State:=srUnder;
            else
              raise ECompileError.Create(erWarning,
                Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12);
          End;
      End;
      Inc(Pos);
    End;
  if Not (State in [srName,srFirstChar,srPoint]) then
    raise ECompileError.Create(erWarning,
      Ph(pherErrorNeedAnotherChar),'','','',Point(Pos,0),12);
  if Name[Length(Name)]=',' then Name:=Copy(Name,1,Length(Name)-1);
End;

procedure TLineParametersForm.ButtonOkClick(Sender: TObject);
//Var S : string;

  Function aValid(Var S : string) : boolean;
  Begin
    try
      ValidLineName(S);
    except
      on E : ECompileError do
        Begin
          S:=Copy(S,1,E.Position.X)+'?'+Copy(S,E.Position.X+1,Length(S));
          ErrorBox(E.Message,E.HelpCtx);
          Result:=False;
          Exit;
        End;
      else raise;
    End;
    Result:=True;
  End;

begin
{  S:=EditLName.Text;
  if Not aValid(S) then
    Begin
      EditLName.Text:=S;
      ActiveControl:=EditLName;
      ModalResult:=mrNone;
    End;
  S:=EditRName.Text;
  if Not AValid(S) then
    Begin
      EditRName.Text:=S;
      ActiveControl:=EditRName;
      ModalResult:=mrNone;
    End;}
end;

Procedure TLineParametersForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phLineParametersForm);

  LabelLName           .Caption:=Ph(phlpLeftName           );
  LabelRName           .Caption:=Ph(phlpRightName          );
  LabelType            .Caption:=Ph(phlpType               );
  ButtonDelete         .Caption:=Ph(phlpDelete             );

  ButtonOk           .Caption:=Ph(phOk    );
  ButtonCancel       .Caption:=Ph(phCancel);
End;

function TLineParametersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

end.
