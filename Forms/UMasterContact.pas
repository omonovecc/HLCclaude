unit UMasterContact;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Spin, UCorpus, UExtDesigner, Math 
  {$IFNDEF NoAndrew}
  , UHelp
  {$ENDIF};

type
  TMasterContactForm = class(TForm)
    PanelMain: TPanel;
    GroupContactParameters: TGroupBox;
    LabelName: TLabel;
    LabelDimension: TLabel;
    LabelCaption: TLabel;
    EditName: TEdit;
    EditDimension: TSpinEdit;
    EditMType: TComboBox;
    EditCType: TComboBox;
    ButtonOutParameters: TButton;
    EditCaption: TEdit;
    GroupAddParameters: TGroupBox;
    LabelAddCount: TLabel;
    EditAddCount: TSpinEdit;
    LabelAddFrom: TLabel;
    EditAddFrom: TSpinEdit;
    GroupStyle: TGroupBox;
    CheckDownDivider: TCheckBox;
    CheckUpDivider: TCheckBox;
    GroupTextParameters: TGroupBox;
    CheckNumberToName: TCheckBox;
    LabelStartValue: TLabel;
    EditStartValue: TSpinEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    EditAddSide: TComboBox;
    LabelAddSide: TLabel;
    EditPType: TComboBox;
    procedure FormCreate(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
    Procedure MakeContacts(Corpus : TCorpus);
    Procedure LoadPhrase;
  end;

var
  MasterContactForm: TMasterContactForm;

implementation

{$R *.DFM}
Uses
  UMath, UConsts, Phrase, ULanguage;

Procedure TMasterContactForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
                         Caption:=Ph(phMasterContactForm         );
  ButtonOk              .Caption:=Ph(phOk                        );
  ButtonCancel          .Caption:=Ph(phCancel                    );
  GroupAddParameters    .Caption:=Ph(phmctAddParameters          );
  LabelAddCount         .Caption:=Ph(phmctAddCount               );
  LabelAddFrom          .Caption:=Ph(phmctAddFrom                );
  GroupStyle            .Caption:=Ph(phmctStyle                  );
  CheckUpDivider        .Caption:=Ph(phmctUpDivider              );
  CheckDownDivider      .Caption:=Ph(phmctDownDivider            );
  GroupTextParameters   .Caption:=Ph(phmctTextParameters         );
  CheckNumberToName     .Caption:=Ph(phmctNumberToName           );
  LabelStartValue       .Caption:=Ph(phmctStartValue             );
  GroupContactParameters.Caption:=Ph(phmctContactParameters      );
  LabelCaption          .Caption:=Ph(phmctCaption                );
  LabelName             .Caption:=Ph(phmctName                   );
  LabelDimension        .Caption:=Ph(phmctDimension              );
  LabelAddSide          .Caption:=Ph(phmctSide                   );
  ButtonOutParameters   .Caption:=Ph(phmctOutParameters          );
End;

procedure TMasterContactForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  EditMType  .ItemIndex:=0;
  EditCType  .ItemIndex:=0;
  EditAddSide.ItemIndex:=0;
end;

Procedure TMasterContactForm.MakeContacts(Corpus : TCorpus);
  Function aTextToDir(I : integer) : byte;
  Begin
    Case I of
      0 : Result:=drLeft;
      1 : Result:=drRight;
      2 : Result:=drUp;
      else Result:=drDown;
    End;
  End;
Var
  S       : string;
  Size    : TPoint;
  C,CC    : TContact;
  I       : integer;
  R       : TRect;
  Side    : byte;
  INumber : boolean;
  NCount,ICount,Pos : integer;
Begin
  if Not Assigned(Corpus) then Exit;
  Side:=aTextToDir(EditAddSide.ItemIndex);
  NCount :=EditAddCount.Value;  // Need add
  ICount :=0;                   // Was add
  Pos    :=EditAddFrom.Value-1; // Add to
  INumber:=CheckNumberToName.Checked;

  C:=TContact.Create(EditName.Text,Side,
    EditAddFrom.Value,EditCType.ItemIndex,EditMType.ItemIndex,
    EditDimension.Value,Corpus);
  C.PType:=EditPType.ItemIndex;
  C.Caption:=EditCaption.Text;
  try
    While ICount<NCount do
      Begin
        // Delete old contact
        Corpus.FContact.FreeItem(Corpus.GetContactAt(Side,Pos));
        CC:=C.CopyTo;                       // Create new contact
        try
          CC.Y:=Pos;                        // Set position
          if INumber then                   // Insert number to name
            Begin
              S:=IntToStr(ICount+EditStartValue.Value);
              CC.Name:=CC.Name+S; CC.Caption:=CC.Caption+S;
            End;
          Corpus.FContact.Add(CC);         // Insert contact
        except
          CC.Free; raise;
        End;
        // Clear divider
        I:=Corpus.IndexOfBlock(Side,Pos);
        if I>=0 then Corpus.SetBlock(Side,Pos);
        Inc(Pos); Inc(ICount);
      End;
  finally
    C.Free;
  End;
  // Set divider
  if Side in [drLeft,drRight] then
    Begin
      if CheckUpDivider.Checked then
        Begin
          Pos:=EditAddFrom.Value-1;
          if Pos>0 then
            Begin
              I:=Corpus.IndexOfBlock(Side,Pos);
              if I<0 then Corpus.SetBlock(Side,Pos);
            End;
        End;
      if CheckDownDivider.Checked then
        Begin
          Pos:=EditAddFrom.Value+EditAddCount.Value-2;
          if Pos>=0 then
            Begin
              I:=Corpus.IndexOfBlock(Side,Pos);
              if I<0 then Corpus.SetBlock(Side,Pos);
            End;
        End;
    End;
  Size.X:=2; Size.Y:=1;
  For I:=0 to Corpus.CountContact-1 do
    With Corpus.Contact[I] do
      if Side in [drLeft,drRight] then Size.Y:=Max(Size.Y,Y)
        else Size.X:=Max(Size.X,Y);
  Size.X:=Size.X*Step; Size.Y:=Size.Y*Step;
  Size.X:=Max(Size.X,Corpus.GetSideWidth(drLeft)+
    Corpus.GetSideWidth(drRight))+Step;
  Size.Y:=Max(Size.Y,Corpus.GetSideWidth(drUp)+
    Corpus.GetSideWidth(drDown))+Step;
  PointToGrid(Size,Step);
  R:=Corpus.Bounds;
  R.Right :=R.Left+Size.X;
  R.Bottom:=R.Top +Size.Y;
  Corpus.Bounds:=R;
End;



function TMasterContactForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;


end.
