unit UScaleDesigner;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, UExtDesigner, UExtParameterTypes, UIndicators,
  Buttons, IntTypes, uHIComps;

type
  TFormScaleDesigner = class(TForm)
    GroupColors: TGroupBox;
    LabelLight: TLabel;
    LabelDark: TLabel;
    LabelBack: TLabel;
    GroupSize: TGroupBox;
    LabelWidth: TLabel;
    LabelHeight: TLabel;
    LabelDistance: TLabel;
    Edit1: TEdit;
    EditWidth: TUpDown;
    Edit2: TEdit;
    EditHeight: TUpDown;
    Edit7: TEdit;
    EditDistance: TUpDown;
    LabelShape: TLabel;
    EditShape: TComboBox;
    LabelAlign: TLabel;
    EditAlign: TComboBox;
    CheckForAll: TCheckBox;
    EditNumber_: TEdit;
    EditNumber: TUpDown;
    LabelCount: TLabel;
    EditCount_: TEdit;
    EditCount: TUpDown;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    ButtonRange: TSpeedButton;
    CheckEnableLine: TCheckBox;
    ColorLight: TEditColor;
    ColorDark: TEditColor;
    ColorBack: TEditColor;
    procedure CheckForAllClick(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    procedure ColorLightChange(Sender: TObject);
    procedure EditCount_Change(Sender: TObject);
    procedure EditNumber_Change(Sender: TObject);
    procedure ButtonRangeClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    Data   : PIdata;
    FFresh : TNotifyEvent;
    FLanguage : string;
    Procedure   SetData;
    Procedure   GetColor;
    Procedure   SetColor;
  public
    { Public declarations }
    Constructor Create_(const Path,Language : string; Var aData : TIdata; EnableCount : boolean; aFresh : TNotifyEvent);
  end;

var
  FormScaleDesigner: TFormScaleDesigner;

implementation

{$R *.DFM}

Uses
  UExtDesignerExt, UColorRangeForm, SystemPlus;

Constructor TFormScaleDesigner.Create_;
Var
  OldData : pointer;
  OldSize : integer;
  I       : integer;
begin
  Create(nil);

  FLanguage:=Language;
  HelpFile:=Path+'Help\'+Language+'\'+HelpFile;
  if CompareText(Language,'russian')=0 then
    begin
                       Caption:='Шкала';
      GroupSize       .Caption:='Размеры';
      GroupColors     .Caption:='Цвета';
      LabelWidth      .Caption:='Ширина';
      LabelHeight     .Caption:='Высота';
      LabelDistance   .Caption:='Дистанция';
      LabelShape      .Caption:='Форма';
      LabelAlign      .Caption:='Направление';
      LabelLight      .Caption:='Светящий';
      LabelDark       .Caption:='Тусклый';
      LabelBack       .Caption:='Фон';
      LabelCount      .Caption:='Количество';
      ButtonCancel    .Caption:='Отмена';
      CheckForAll     .Caption:='Для всех';
      CheckEnableLine .Caption:='Управляющий сигнал';

      EditShape.Items.Text:='Квадрат'#13#10'Овал';
      EditAlign.Items.Text:='Сверху'#13#10'Снизу'#13#10'Слева'#13#10'Справа';
    end;

  OldSize:=0;
  SetColor;
  IDataToLine(aData,OldData,OldSize);
  try
    EditWidth   .Position :=aData.Width;
    EditHeight  .Position :=aData.Height;
    EditDistance.Position :=aData.Distance;
    EditCount   .Position :=Max(aData.Rows,aData.Cols);
    EditShape   .ItemIndex:=aData.Shape;
    I:=Integer(aData.Align)-1; if I<0 then I:=2;
    EditAlign   .ItemIndex:=I;
    CheckForAll .Checked  :=GetBtI(aData.Options,iopForAll)=1;
    CheckEnableLine.Checked:=GetBtI(aData.Options,iopEnabledLine)=1;

    EditCount_  .Visible  :=EnableCount;
    LabelCount  .Visible  :=EnableCount;
    EditCount   .Visible  :=EnableCount;
    CheckEnableLine.Visible:=EnableCount;

    ColorDark   .ColorValue:=aData.Dark;
    ColorBack   .ColorValue:=aData.Back;
    Data:=@aData;
    GetColor;

    FFresh:=aFresh;
    if ShowModal<>mrOk then InitIDataFrom(dtScale,aData,OldSize,OldData)
      else SetData;
  finally
    FreeMem(OldData);
  end;
end;

Procedure TFormScaleDesigner.SetData;
begin
  if Not Assigned(Data) then Exit;
  Data.Width        :=EditWidth   .Position;
  Data.Height       :=EditHeight  .Position;
  Data.Distance     :=EditDistance.Position;
  Data.Align        :=TAlign(EditAlign.ItemIndex+1);
  if Data.Align in [alLeft,alRight] then
    begin Data.Cols:=EditCount.Position; Data.Rows:=1; end
  else
    begin Data.Cols:=1; Data.Rows:=EditCount.Position; end;
  Data.Shape        :=EditShape   .ItemIndex;
  Data.Options:=SetBtI(Data.Options,iopForAll,Byte(CheckForAll .Checked));
  Data.Options:=SetBtI(Data.Options,iopEnabledLine,Byte(CheckEnableLine.Checked));

  Data.Light        :=ColorLight  .ColorValue;
  Data.Dark         :=ColorDark   .ColorValue;
  Data.Back         :=ColorBack   .ColorValue;

  if Assigned(FFresh) then FFresh(Self);
end;

procedure TFormScaleDesigner.CheckForAllClick(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  EditNumber.Visible:=Not CheckForAll.Checked;
  EditNumber_.Visible:=Not CheckForAll.Checked;
  GetColor;
end;

procedure TFormScaleDesigner.Edit1Change(Sender: TObject);
begin
  SetData;
end;

Procedure TFormScaleDesigner.GetColor;
begin
  if not Assigned(Data) then exit;
  if CheckForAll.Checked then
    ColorLight.ColorValue:=Data.Light
  else
    if Data.Colors.Count>=EditNumber.Position then
      ColorLight.ColorValue:=TColor(Data.Colors.List[EditNumber.Position-1])
    else
      ColorLight.ColorValue:=Data.Light;
end;

procedure TFormScaleDesigner.EditNumber_Change(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  GetColor;
end;

Procedure TFormScaleDesigner.SetColor;
begin
  if Not Assigned(Data) then Exit;
  if CheckForAll.Checked then
    Data.Light:=ColorLight.ColorValue
  else
    begin
      While Data.Colors.Count<EditNumber.Position do Data.Colors.Add(Pointer(Data.Light));
      TColor(Data.Colors.List[EditNumber.Position-1]):=ColorLight.ColorValue;
    end;
end;

procedure TFormScaleDesigner.ColorLightChange(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  SetColor;
  if Assigned(FFresh) then FFresh(Self);
end;

procedure TFormScaleDesigner.EditCount_Change(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  SetIDataCountColors(Data^,EditCount.Position);
  EditNumber.Max:=EditCount.Position;
  SetData;
end;

// External parameter editor
Procedure Scale_Designer(EP : IExtParameter); stdcall;
Var
  Data  : TIdata;
  C     : ICorpus;
  CC    : UExtDesigner.IContact;
  R     : TRect;
  I,K   : integer;
  P     : pointer;
  Strs  : TStringList;
Begin
  try
    // Get data
    InitIdataFrom(dtScale,Data,EP.GetValueSize,EP.GetValue);
     // Create designer
    Application.Handle:=EP.GetMainHandle; Strs:=nil;
    try
      Strs:=TStringList.Create;
      EP.GetCorpus(C);
      if Not Assigned(C) then Exit;
      try
        C.FindContact('D',CC);
        try
          if Assigned(CC) then I:=CC.GetDimension else I:=1;
        finally
          CC:=nil;
        end;
        if Data.Align in [alLeft,alRight] then
          begin Data.Cols:=I; Data.Rows:=1; end
        else
          begin Data.Cols:=1; Data.Rows:=I; end;
        SetIDataCountColors(Data,I);

        TFormScaleDesigner.Create_(EP.GetDLLPath,EP.GetLanguage,Data,True,nil).Release;
        Application.ProcessMessages;

        IDataToLine(Data,P,I);
        EP.SetValue(P,I);

        R:=C.GetBounds; R.Bottom:=R.Top+1;
        if GetBtI(Data.Options,iopEnabledLine)=1 then Inc(R.Bottom);
        C.SetBounds(R);

        K:=Max(Data.Rows,Data.Cols);
        if Not CheckContact(C,'D',True,True,K,mtIn,0,Strs) then Exit;
        if GetBtI(Data.Options,iopEnabledLine)=1 then
          if Not CheckContact(C,'E',True,True,1,mtIn,1,Strs) then Exit;
        CheckContacts(C,Strs);
      finally
        C:=nil;
      end;
    finally
      Application.Handle:=0; Strs.Free;
    end;
  except
    on E : EAbort do;
    on E : Exception do Application.ShowException(E);
  End;
End;

Exports
  Scale_Designer;

procedure TFormScaleDesigner.ButtonRangeClick(Sender: TObject);
begin
  TFormColorRange.Create_(FLanguage,Data^).Release;
  if Assigned(FFresh) then FFresh(Self);
  GetColor;
end;

function TFormScaleDesigner.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  Result:=True;
  SendMessage(Application.Handle,cmShowHelp,Integer(PChar(HelpFile)),0);
end;

end.