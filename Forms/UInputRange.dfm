object FormInputTimeRange: TFormInputTimeRange
  Left = 235
  Top = 107
  BorderStyle = bsDialog
  ClientHeight = 82
  ClientWidth = 221
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 13
  object LabelFrom: TLabel
    Left = 4
    Top = 12
    Width = 23
    Height = 13
    Caption = 'From'
    FocusControl = EditFrom
  end
  object LabelTo: TLabel
    Left = 4
    Top = 40
    Width = 13
    Height = 13
    Caption = 'To'
    FocusControl = EditTo
  end
  object EditFrom: TEditDelay
    Left = 36
    Top = 8
    Width = 181
    Height = 22
    MaxLength = 20
    MaxValue = 0
    MinValue = 0
    TabOrder = 0
    Value = 0
    ItemIndex = -1
    Text = '0'
    Filter = False
    Editing = False
  end
  object EditTo: TEditDelay
    Left = 36
    Top = 36
    Width = 181
    Height = 22
    MaxLength = 20
    MaxValue = 0
    MinValue = 0
    TabOrder = 1
    Value = 0
    ItemIndex = -1
    Text = '0'
    Filter = False
    Editing = False
  end
  object ButtonOK: TButton
    Left = 60
    Top = 64
    Width = 75
    Height = 17
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 2
  end
  object ButtonCancel: TButton
    Left = 140
    Top = 64
    Width = 75
    Height = 17
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 3
  end
end
