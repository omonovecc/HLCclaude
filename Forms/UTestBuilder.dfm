object FormTestBuilder: TFormTestBuilder
  Left = 232
  Top = 147
  BorderStyle = bsDialog
  Caption = 'Test Builder Options'
  ClientHeight = 174
  ClientWidth = 230
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  PrintScale = poNone
  Scaled = False
  PixelsPerInch = 96
  TextHeight = 13
  object LabelTimeFrom: TLabel
    Left = 8
    Top = 20
    Width = 73
    Height = 13
    AutoSize = False
    Caption = 'TimeFrom'
    FocusControl = EditTimeFrom
  end
  object LabelTimeTo: TLabel
    Left = 8
    Top = 48
    Width = 73
    Height = 13
    AutoSize = False
    Caption = 'TimeFrom'
    FocusControl = EditTimeTo
  end
  object EditTimeFrom: TEditDelay
    Left = 88
    Top = 16
    Width = 137
    Height = 22
    MaxLength = 20
    MaxValue = 0
    MinValue = 0
    TabOrder = 0
    Value = 0
    ItemIndex = 0
    Text = '0'
    Filter = False
    Editing = False
  end
  object EditTimeTo: TEditDelay
    Left = 88
    Top = 44
    Width = 137
    Height = 22
    MaxLength = 20
    MaxValue = 0
    MinValue = 0
    TabOrder = 1
    Value = 0
    ItemIndex = 0
    Text = '0'
    Filter = False
    Editing = False
  end
  object Group1: TGroupBox
    Left = 0
    Top = 85
    Width = 229
    Height = 64
    TabOrder = 2
    object LabelTimeBefore: TLabel
      Left = 8
      Top = 12
      Width = 73
      Height = 13
      AutoSize = False
      Caption = 'Time before'
      FocusControl = EditTimeBefore
    end
    object LabelTimeAfter: TLabel
      Left = 8
      Top = 40
      Width = 73
      Height = 13
      AutoSize = False
      Caption = 'Time after'
      FocusControl = EditTimeAfter
    end
    object EditTimeBefore: TEditDelay
      Left = 88
      Top = 8
      Width = 137
      Height = 22
      MaxLength = 20
      MaxValue = 0
      MinValue = 0
      TabOrder = 0
      Value = 0
      ItemIndex = 0
      Text = '0'
      Filter = False
      Editing = False
    end
    object EditTimeAfter: TEditDelay
      Left = 88
      Top = 36
      Width = 137
      Height = 22
      MaxLength = 20
      MaxValue = 0
      MinValue = 0
      TabOrder = 1
      Value = 0
      ItemIndex = 0
      Text = '0'
      Filter = False
      Editing = False
    end
  end
  object CheckCorrectBIStates: TCheckBox
    Left = 0
    Top = 74
    Width = 229
    Height = 17
    BiDiMode = bdLeftToRight
    Caption = 'Correct BI states'
    ParentBiDiMode = False
    TabOrder = 3
  end
  object ButtonOk: TButton
    Left = 72
    Top = 152
    Width = 75
    Height = 21
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 4
  end
  object ButtonCancel: TButton
    Left = 152
    Top = 152
    Width = 75
    Height = 21
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 5
  end
end
