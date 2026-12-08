object FormColorRange: TFormColorRange
  Left = 136
  Top = 317
  BorderStyle = bsDialog
  Caption = 'Color range'
  ClientHeight = 88
  ClientWidth = 234
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  PixelsPerInch = 96
  TextHeight = 13
  object LabelColor: TLabel
    Left = 5
    Top = 39
    Width = 24
    Height = 13
    Caption = 'Color'
  end
  object LabelFrom: TLabel
    Left = 5
    Top = 13
    Width = 23
    Height = 13
    Caption = 'From'
  end
  object LabelTo: TLabel
    Left = 120
    Top = 14
    Width = 13
    Height = 13
    Caption = 'To'
  end
  object EditFrom_: TEdit
    Left = 50
    Top = 9
    Width = 51
    Height = 21
    TabOrder = 0
    Text = '1'
  end
  object EditFrom: TUpDown
    Left = 101
    Top = 9
    Width = 15
    Height = 21
    Associate = EditFrom_
    Min = 1
    Max = 32767
    Position = 1
    TabOrder = 1
    Wrap = False
  end
  object ButtonCancel: TButton
    Left = 155
    Top = 65
    Width = 75
    Height = 20
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 4
  end
  object ButtonOk: TButton
    Left = 75
    Top = 65
    Width = 75
    Height = 20
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 5
  end
  object EditTo_: TEdit
    Left = 165
    Top = 10
    Width = 51
    Height = 21
    TabOrder = 2
    Text = '1'
  end
  object EditTo: TUpDown
    Left = 216
    Top = 10
    Width = 15
    Height = 21
    Associate = EditTo_
    Min = 1
    Max = 32767
    Position = 1
    TabOrder = 3
    Wrap = False
  end
  object Color: TEditColor
    Left = 51
    Top = 36
    Width = 178
    Height = 22
    DisplayNames = False
    TabOrder = 6
  end
end
