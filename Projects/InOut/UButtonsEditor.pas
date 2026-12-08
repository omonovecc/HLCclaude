unit UButtonsEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls,
  UButtons,
  IntTypes, IntTypesExt, UExtDesigner, UExtDesignerExt, UExtParameterTypes;

type
  TFormButtonsEditor = class(TForm)
    LabelWidth: TLabel;
    Edit1: TEdit;
    EditWidth: TUpDown;
    LabelHeight: TLabel;
    Edit2: TEdit;
    EditHeight: TUpDown;
    LabelInterval: TLabel;
    Edit3: TEdit;
    Editinterval: TUpDown;
    EditColumns: TUpDown;
    Edit5: TEdit;
    LabelColumns: TLabel;
    EditLines: TUpDown;
    Edit6: TEdit;
    LabelLines: TLabel;
    EditNames: TMemo;
    LabelNames: TLabel;
    ButtonCancel: TButton;
    ButtonOk: TButton;
    EditFlat: TCheckBox;
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
    Procedure LoadPhrase(const Language : string);
    Procedure SetData(var BI : RButtonsInfo);
    Procedure GetData(var BI : RButtonsInfo);
  end;

var
  FormButtonsEditor: TFormButtonsEditor;

Function EditButtonsInfo(const Path,Language : string; var BI : RButtonsInfo) : boolean;

implementation

{$R *.DFM}
Procedure TFormButtonsEditor.SetData(var BI : RButtonsInfo);
begin
  EditWidth   .Position  :=BI.Button.X;
  EditHeight  .Position  :=BI.Button.Y;
  EditInterval.Position  :=BI.Distance.X;
  EditColumns .Position  :=BI.Size.X;
  EditLines   .Position  :=BI.Size.Y;
  EditNames   .Lines.Text:=BI.Names;
  EditFlat    .Checked   :=BI.Flat;
end;

Procedure TFormButtonsEditor.GetData(var BI : RButtonsInfo);
begin
  BI.Button.X  :=EditWidth  .Position;
  BI.Button.Y  :=EditHeight .Position;
  BI.Distance.X:=EditInterval.Position;
  BI.Size.X    :=EditColumns.Position;
  BI.Size.Y    :=EditLines  .Position;
  BI.Names     :=EditNames  .Lines.Text;
  BI.Flat      :=EditFlat   .Checked;
end;

Procedure TFormButtonsEditor.LoadPhrase(const Language : string);
begin
  if CompareText(Language,'russian')=0 then
    begin
      Caption:='Редактор кнопочной панели';
      LabelWidth    .Caption:='Ширина';
      LabelHeight   .Caption:='Высота';
      LabelInterval .Caption:='Интервал';
      LabelColumns  .Caption:='Столбцов';
      LabelLines    .Caption:='Строк';
      LabelNames    .Caption:='Названия';
      EditFlat      .Caption:='Всплывающие';
      ButtonCancel  .Caption:='Отмена';
    end;
end;

Function EditButtonsInfo(const Path,Language : string; var BI : RButtonsInfo) : boolean;
var
  F : TFormButtonsEditor;
begin
  F:=TFormButtonsEditor.Create(nil);
  try
    F.HelpFile:=Path+'Help\'+Language+'\'+F.HelpFile;
    F.LoadPhrase(Language);
    F.SetData(BI);
    Result:=F.ShowModal=mrOk;
    if Result then F.GetData(BI);
  finally
    F.Release;
  end;
end;

function TFormButtonsEditor.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  Result:=True;
  SendMessage(Application.Handle,cmShowHelp,Integer(PChar(HelpFile)),0);
end;

// External parameter editor
Procedure ButtonsInput_Designer(EP : IExtParameter); stdcall;
Var
  BI    : RButtonsInfo;
  C     : ICorpus;
  R     : TRect;
  I     : integer;
  P     : PByte;
  Strs  : TStringList;
Begin
  try
    // Get data
    SetButtonsInfoFrom(BI,EP.GetValue,EP.GetValueSize);
     // Create designer
    Application.Handle:=EP.GetMainHandle; Strs:=nil;
    try
      Strs:=TStringList.Create;
      EP.GetCorpus(C);
      if Not Assigned(C) then Exit;
      try
        if EditButtonsInfo(EP.GetDLLPath,EP.GetLanguage,BI) then
          begin
            SetButtonsInfoTo(BI,P,I);
            EP.SetValue(P,I);
          end;
        Application.ProcessMessages;

        R:=C.GetBounds; R.Bottom:=R.Top+1;
        C.SetBounds(R);
        if Not CheckContactExt(C,'B',True,True,BI.Size.X+BI.Size.Y,ctBus,mtBI,ptZ,drLeft,0,Strs) then Exit;
        CheckContacts(C,Strs);
      finally
        C:=nil;
      end;
    finally
      Strs.Free;
      Application.Handle:=0;
    end;
  except
    on E : EAbort do;
    on E : Exception do Application.ShowException(E);
  End;
End;

Exports
  ButtonsInput_Designer;

end.