unit USSIDesigner;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, UExtParameterTypes, UExtDesigner,
  UIndicators, IntTypes, uHIComps;

type
  TFormSIIDesigner = class(TForm)
    LabelCount: TLabel;
    Edit20: TEdit;
    EditCount: TUpDown;
    GroupSize: TGroupBox;
    LabelWidth: TLabel;
    Edit1: TEdit;
    EditWidth: TUpDown;
    LabelHeight: TLabel;
    Edit2: TEdit;
    EditHeight: TUpDown;
    LabelHW: TLabel;
    Edit3: TEdit;
    EditHW: TUpDown;
    LabelHH: TLabel;
    Edit4: TEdit;
    EditHH: TUpDown;
    LabelVW: TLabel;
    Edit5: TEdit;
    EditVW: TUpDown;
    LabelVH: TLabel;
    Edit6: TEdit;
    EditVH: TUpDown;
    LabelDistance: TLabel;
    Edit7: TEdit;
    EditDistance: TUpDown;
    GroupColors: TGroupBox;
    LabelLight: TLabel;
    LabelDark: TLabel;
    LabelBack: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    CheckEnableLine: TCheckBox;
    ColorLight: TEditColor;
    ColorDark: TEditColor;
    ColorBack: TEditColor;
    procedure ColorLightChange(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    Data   : PIdata;
    FFresh : TNotifyEvent;
  public
    { Public declarations }
    Constructor Create_(const Path,Language : string; Var aData : TIdata; EnableCount : boolean; aFresh : TNotifyEvent);
    Procedure   SetData;
  end;

var
  FormSIIDesigner: TFormSIIDesigner;

implementation

{$R *.DFM}

Uses
  UExtDesignerExt, SystemPlus;

Constructor TFormSIIDesigner.Create_;
Var
  OldData : pointer;
  OldSize : integer;
begin
  inherited Create(nil);

  HelpFile:=Path+'Help\'+Language+'\'+HelpFile;
  if CompareText(Language,'russian')=0 then
    begin
      GroupSize       .Caption:='Размеры';
      GroupColors     .Caption:='Цвета';
      LabelWidth      .Caption:='Ширина';
      LabelHeight     .Caption:='Высота';
      LabelHW         .Caption:='Гор. ширина';
      LabelHH         .Caption:='Гор. высота';
      LabelVW         .Caption:='Верт. ширина';
      LabelVH         .Caption:='Верт. высота';
      LabelDistance   .Caption:='Дистанция';
      LabelLight      .Caption:='Светящий';
      LabelDark       .Caption:='Тусклый';
      LabelBack       .Caption:='Фон';
      LabelCount      .Caption:='Количество';
      CheckEnableLine .Caption:='Управляющий сигнал';
      ButtonCancel    .Caption:='Отмена';
    end;

  Data:=@aData;
  IDataToLine(aData,OldData,OldSize);
  try
    EditWidth   .Position:=Data.Width;
    EditHeight  .Position:=Data.Height;
    EditHW      .Position:=Data.HW;
    EditHH      .Position:=Data.HH;
    EditVW      .Position:=Data.VW;
    EditVH      .Position:=Data.VH;
    EditDistance.Position:=Data.Distance;
    EditCount   .Position:=Max(Data.Rows,Data.Cols);
    CheckEnableLine.Checked:=GetBtI(Data.Options,iopEnabledLine)=1;

    Edit20      .Visible :=EnableCount;
    LabelCount  .Visible :=EnableCount;
    EditCount   .Visible :=EnableCount;

    ColorLight  .ColorValue:=Data.Light;
    ColorDark   .ColorValue:=Data.Dark;
    ColorBack   .ColorValue:=Data.Back;

    FFresh:=aFresh;
    if ShowModal<>mrOk then InitIDataFrom(dtScale,aData,OldSize,OldData)
      else SetData;
  finally
    FreeMem(OldData);
  end;
end;

Procedure TFormSIIDesigner.SetData;
begin
  Data.Width        :=EditWidth   .Position;
  Data.Height       :=EditHeight  .Position;
  Data.HW           :=EditHW      .Position;
  Data.HH           :=EditHH      .Position;
  Data.VW           :=EditVW      .Position;
  Data.VH           :=EditVH      .Position;
  Data.Distance     :=EditDistance.Position;
  Data.Options:=SetBtI(Data.Options,iopEnabledLine,Byte(CheckEnableLine.Checked));

  Data.Light        :=ColorLight  .ColorValue;
  Data.Dark         :=ColorDark   .ColorValue;
  Data.Back         :=ColorBack   .ColorValue;

  if Data.Align in [alLeft,alRight] then
    begin Data.Cols:=EditCount.Position; Data.Rows:=1; end
  else
    begin Data.Cols:=1; Data.Rows:=EditCount.Position; end;
end;

procedure TFormSIIDesigner.ColorLightChange(Sender: TObject);
begin
  if Assigned(FFresh) then begin SetData; FFresh(nil); end;
end;

procedure TFormSIIDesigner.Edit1Change(Sender: TObject);
begin
  if Assigned(FFresh) then begin SetData; FFresh(Self); end;
  EditHW      .Max:=EditWidth.Position;
  EditHH      .Max:=EditHeight.Position;
  EditVW      .Max:=EditWidth.Position;
  EditVH      .Max:=EditHeight.Position;
end;

// External parameter editor
Procedure SII_Designer(EP : IExtParameter); stdcall;
Var
  Data  : TIdata;
  C     : ICorpus;
  R     : TRect;
  I,K,J : integer;
  FEL   : boolean;
  P     : pointer;
  Strs  : TStringList;
Begin
  try
  try
    // Get data
    InitIdataFrom(dtSegments,Data,EP.GetValueSize,EP.GetValue);
     // Create designer
    Application.Handle:=EP.GetMainHandle; Strs:=nil;
    try
      Strs:=TStringList.Create;
      EP.GetCorpus(C);
      if Not Assigned(C) then Exit;
      try
        TFormSIIDesigner.Create_(EP.GetDLLPath,EP.GetLanguage,Data,True,nil).Release;
        Application.ProcessMessages;

        IDataToLine(Data,P,I);
        EP.SetValue(P,I);

        FEL:=GetBtI(Data.Options,iopEnabledLine)=1;
        K:=Max(Data.Rows,Data.Cols); J:=K;

        R:=C.GetBounds; R.Bottom:=R.Top+K;
        if FEL then Inc(R.Bottom);
        C.SetBounds(R);
        For I:=1 to J do
          if Not CheckContact(C,'I'+IntToStr(I),True,True,8,mtIn,I-1,Strs) then Exit;
        if FEL then
          if Not CheckContact(C,'E',True,True,K,mtIn,K,Strs) then Exit;
        CheckContacts(C,Strs);
      finally
        C:=nil;
      end;
    finally
      Strs.Free;
      Application.Handle:=0;
    end;
  finally
    FreeIData(Data);
  end;
  except
    on E : EAbort do;
    on E : Exception do Application.ShowException(E);
  End;
End;

Exports
  SII_Designer;

function TFormSIIDesigner.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  Result:=True;
  SendMessage(Application.Handle,cmShowHelp,Integer(PChar(HelpFile)),0);
end;

end.