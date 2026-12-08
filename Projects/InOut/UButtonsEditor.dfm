object FormButtonsEditor: TFormButtonsEditor
  Left = 298
  Top = 166
  HelpContext = 1
  BorderStyle = bsDialog
  Caption = 'Editor'
  ClientHeight = 148
  ClientWidth = 312
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'InOut.htm#ButtonsDesigner'
  OldCreateOrder = False
  Scaled = False
  OnHelp = FormHelp
  PixelsPerInch = 96
  TextHeight = 13
  object LabelWidth: TLabel
    Left = 8
    Top = 8
    Width = 59
    Height = 13
    Caption = 'Button width'
  end
  object LabelHeight: TLabel
    Left = 8
    Top = 32
    Width = 63
    Height = 13
    Caption = 'Button height'
  end
  object LabelInterval: TLabel
    Left = 8
    Top = 56
    Width = 35
    Height = 13
    Caption = 'Interval'
  end
  object LabelColumns: TLabel
    Left = 8
    Top = 80
    Width = 66
    Height = 13
    Caption = 'LabelColumns'
  end
  object LabelLines: TLabel
    Left = 8
    Top = 104
    Width = 51
    Height = 13
    Caption = 'LabelLines'
  end
  object LabelNames: TLabel
    Left = 152
    Top = 8
    Width = 33
    Height = 13
    Caption = 'Names'
  end
  object Edit1: TEdit
    Left = 80
    Top = 6
    Width = 49
    Height = 21
    TabOrder = 0
    Text = '0'
  end
  object EditWidth: TUpDown
    Left = 129
    Top = 6
    Width = 15
    Height = 21
    Associate = Edit1
    Min = 0
    Position = 0
    TabOrder = 1
    Wrap = False
  end
  object Edit2: TEdit
    Left = 80
    Top = 30
    Width = 49
    Height = 21
    TabOrder = 2
    Text = '0'
  end
  object EditHeight: TUpDown
    Left = 129
    Top = 30
    Width = 15
    Height = 21
    Associate = Edit2
    Min = 0
    Position = 0
    TabOrder = 3
    Wrap = False
  end
  object Edit3: TEdit
    Left = 80
    Top = 54
    Width = 49
    Height = 21
    TabOrder = 4
    Text = '0'
  end
  object Editinterval: TUpDown
    Left = 129
    Top = 54
    Width = 15
    Height = 21
    Associate = Edit3
    Min = 0
    Position = 0
    TabOrder = 5
    Wrap = False
  end
  object EditColumns: TUpDown
    Left = 129
    Top = 78
    Width = 15
    Height = 21
    Associate = Edit5
    Min = 0
    Position = 0
    TabOrder = 6
    Wrap = False
  end
  object Edit5: TEdit
    Left = 80
    Top = 78
    Width = 49
    Height = 21
    TabOrder = 7
    Text = '0'
  end
  object EditLines: TUpDown
    Left = 129
    Top = 102
    Width = 15
    Height = 21
    Associate = Edit6
    Min = 0
    Position = 0
    TabOrder = 8
    Wrap = False
  end
  object Edit6: TEdit
    Left = 80
    Top = 102
    Width = 49
    Height = 21
    TabOrder = 9
    Text = '0'
  end
  object EditNames: TMemo
    Left = 152
    Top = 24
    Width = 156
    Height = 97
    TabOrder = 10
  end
  object ButtonCancel: TButton
    Left = 232
    Top = 128
    Width = 75
    Height = 17
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 11
  end
  object ButtonOk: TButton
    Left = 149
    Top = 128
    Width = 75
    Height = 17
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 12
  end
  object EditFlat: TCheckBox
    Left = 8
    Top = 128
    Width = 97
    Height = 17
    Caption = 'Flat'
    TabOrder = 13
  end
end
