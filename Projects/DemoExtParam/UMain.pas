unit UMain;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons,
  UExtParameterTypes, UExtDesigner;

type
  // Form for input information
  TFormMain = class(TForm)
    LabelText: TLabel;
    CheckBox: TCheckBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    Edit: TEdit;
  private
    { Private declarations }
    EP  : IExtParameter;
    Procedure SetLanguage(LNGName : string);
  public
    { Public declarations }
    Constructor Create_(aEP : IExtParameter);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.DFM}

// Change phrase
Procedure TFormMain.SetLanguage(LNGName : string);
Begin
  if UpperCase(LNGName)='RUSSIAN' then
    Begin
                    Caption:='Демо "Редактор внешних параметров"';
      LabelText    .Caption:='Текст';
      CheckBox     .Caption:='Флаг';
      ButtonCancel .Caption:='Отменить';
    End;
End;

Constructor TFormMain.Create_(aEP : IExtParameter);
Type
  // Data structure
  PMyData = ^TMyData;
  TMyData = record
    CheckStop : boolean;
    Text      : string[45];
  End;
Var
  PMD : PMyData;
  MD  : TMyData;
  PP  : ^TPoint;
  P   : TPoint;
Begin
  EP:=aEP;
  Create(nil);
  // Set language
  SetLanguage(EP.GetLanguage);
  // Get data
  if EP.GetDataSize=SizeOf(TPoint) then
    Begin
      PP:=EP.GetData;
      Left:=PP^.X; Top:=PP^.Y;
    End;
  // Get value
  if EP.GetValueSize=SizeOf(TMyData) then
    Begin
      PMD:=EP.GetValue;
      CheckBox.Checked:=PMD.CheckStop;
      Edit.Text:=PMD.Text;
    End;

  // Do edit
  if ShowModal<>mrOk then raise Exception.Create('');

  // Set data
  P.X:=Left; P.Y:=Top;
  EP.SetData(@P,SizeOf(P));
  // Set value
  MD.CheckStop:=CheckBox.Checked;
  MD.Text:=Copy(Edit.Text,1,40);
  EP.SetValue(@MD,SizeOf(MD));
End;

// External parameter editor
Procedure DemoExtParam_Editor(aEP : IExtParameter); stdcall;
Begin
  try
    // Create designer
    TFormMain.Create_(aEP).Release;
    Application.ProcessMessages;
  except
    on E : Exception do
      if Length(E.Message)>0 then Application.ShowException(E);
  End;
End;

Procedure DemoExtParam_CreateNOT(aEP : IExtParameter); stdcall;
Var
  C  : ICorpus;
  CC : IContact;
  S  : IScheme;
  R  : TRect;
  Procedure MoveRectTo(dx,dy : integer);
  Begin
    R.Right :=dx+(R.Right-R.Left);
    R.Bottom:=dy+(R.Bottom-R.Top);
    R.Left  :=dx;
    R.Top   :=dy;
  End;
Begin
  try
    // Create NOT corpus
    aEP.GetCorpus(C);
    if Not Assigned(C) then Exit;
    // New corpus
    C.ClearBlocks; C.ClearContacts; C.ClearTexts;
    R:=C.GetBounds; R.Right:=R.Left+1; R.Bottom:=R.Top+1;
    C.SetBounds(R);
    C.SetModelType(dmScheme);
    // Add contacts
    C.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('');
    CC.SetName('I');
    CC.SetCType(ctLine);
    CC.SetMType(mtIN);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(drLeft,0));
    CC.SetDimension(1);

    C.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('');
    CC.SetName('O');
    CC.SetCType(ctDOT);
    CC.SetMType(mtOUT);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(drRight,0));
    CC.SetDimension(1);

    C.GetScheme(S);
    if Not Assigned(S) then Exit;
    S.ClearAll;

    S.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('I');
    CC.SetName('I');
    CC.SetCType(ctLine);
    CC.SetMType(mtIN);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(1,3));
    CC.SetDimension(1);
    CC.SetWidth(2);
    CC.SetSide(drLeft);
    CC.SetLinkName('A');

    S.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('O');
    CC.SetName('O');
    CC.SetCType(ctDOT);
    CC.SetMType(mtOUT);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(1,3));
    CC.SetDimension(1);
    CC.SetWidth(2);
    CC.SetSide(drRight);
    CC.SetLinkName('B');

    S.AddCorpus('Standard.prj','Logic\Not\not',C);
    if Not Assigned(C) then Exit;
    R:=C.GetBounds; MoveRectTo(7,3); C.SetBounds(R);

    C.FindContact('I',CC);
    if Assigned(CC) then CC.SetLinkName('A');
    C.FindContact('O',CC);
    if Assigned(CC) then CC.SetLinkName('B');

    S.Save;
  except
    on E : Exception do
      if Length(E.Message)>0 then Application.ShowException(E);
  End;
End;


Procedure DemoExtParam_CreateAND(aEP : IExtParameter); stdcall;
Var
  C  : ICorpus;
  CC : IContact;
  S  : IScheme;
  R  : TRect;
  Procedure MoveRectTo(dx,dy : integer);
  Begin
    R.Right :=dx+(R.Right-R.Left);
    R.Bottom:=dy+(R.Bottom-R.Top);
    R.Left  :=dx;
    R.Top   :=dy;
  End;
Begin
  try
    // Create NOT corpus
    aEP.GetCorpus(C);
    // New corpus
    C.ClearBlocks; C.ClearContacts; C.ClearTexts;
    R:=C.GetBounds; R.Right:=R.Left+1; R.Bottom:=R.Top+2;
    C.SetBounds(R);

    // Add contacts
    C.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('');
    CC.SetName('A');
    CC.SetCType(ctLine);
    CC.SetMType(mtIN);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(drLeft,0));
    CC.SetDimension(1);

    C.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('');
    CC.SetName('B');
    CC.SetCType(ctLine);
    CC.SetMType(mtIN);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(drLeft,1));
    CC.SetDimension(1);

    C.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('');
    CC.SetName('O');
    CC.SetCType(ctDOT);
    CC.SetMType(mtOUT);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(drRight,0));
    CC.SetDimension(1);

    C.GetScheme(S);
    if Not Assigned(S) then Exit;
    S.ClearAll;

    S.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('A');
    CC.SetName('A');
    CC.SetCType(ctLine);
    CC.SetMType(mtIN);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(1,3));
    CC.SetDimension(1);
    CC.SetWidth(2);
    CC.SetSide(drLeft);
    CC.SetLinkName('In1');

    S.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('B');
    CC.SetName('B');
    CC.SetCType(ctLine);
    CC.SetMType(mtIN);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(1,5));
    CC.SetDimension(1);
    CC.SetWidth(2);
    CC.SetSide(drLeft);
    CC.SetLinkName('In2');

    C.NewContact(CC);
    if Not Assigned(CC) then Exit;
    CC.SetCaption('O');
    CC.SetName('O');
    CC.SetCType(ctDOT);
    CC.SetMType(mtOUT);
    CC.SetPType(ptNone);
    CC.SetPosition(Point(15,3));
    CC.SetDimension(1);
    CC.SetWidth(2);
    CC.SetSide(drRight);
    CC.SetLinkName('Out');

    S.AddCorpus('Standard.prj','Logic\AND\and2',C);
    if Not Assigned(C) then Exit;
    R:=C.GetBounds; MoveRectTo(7,3); C.SetBounds(R);

    C.FindContact('A',CC);
    if Assigned(CC) then CC.SetLinkName('In1');
    C.FindContact('B',CC);
    if Assigned(CC) then CC.SetLinkName('In2');
    C.FindContact('O',CC);
    if Assigned(CC) then CC.SetLinkName('Out');

    S.Save;
  except
    on E : Exception do
      if Length(E.Message)>0 then Application.ShowException(E);
  End;
End;

// Erase scheme
Procedure DemoExtParam_EraseScheme(aEP : IExtParameter); stdcall;
Var C : ICorpus;
Begin
  try
    aEP.GetCorpus(C);
    if Not Assigned(C) then Exit;
    C.EraseScheme;
  except
    on E : Exception do
      if Length(E.Message)>0 then Application.ShowException(E);
  End;
End;

Exports
  DemoExtParam_Editor,
  DemoExtParam_CreateNOT,
  DemoExtParam_CreateAND,
  DemoExtParam_EraseScheme;

end.