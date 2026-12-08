object FormScaleDesigner: TFormScaleDesigner
  Left = 72
  Top = 127
  HelpContext = 1
  BorderStyle = bsDialog
  Caption = 'Scale'
  ClientHeight = 155
  ClientWidth = 352
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'ScaleDesigner.htm'
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  OnHelp = FormHelp
  PixelsPerInch = 96
  TextHeight = 13
  object LabelCount: TLabel
    Left = 2
    Top = 134
    Width = 28
    Height = 13
    Caption = 'Count'
  end
  object GroupColors: TGroupBox
    Left = 176
    Top = 0
    Width = 171
    Height = 102
    Caption = 'Colors'
    TabOrder = 1
    object LabelLight: TLabel
      Left = 5
      Top = 34
      Width = 23
      Height = 13
      Caption = 'Light'
    end
    object LabelDark: TLabel
      Left = 5
      Top = 56
      Width = 23
      Height = 13
      Caption = 'Dark'
    end
    object LabelBack: TLabel
      Left = 5
      Top = 78
      Width = 58
      Height = 13
      Caption = 'Background'
    end
    object ButtonRange: TSpeedButton
      Left = 142
      Top = 9
      Width = 22
      Height = 21
      Caption = '[]'
      OnClick = ButtonRangeClick
    end
    object CheckForAll: TCheckBox
      Left = 5
      Top = 15
      Width = 66
      Height = 17
      Caption = 'For all'
      TabOrder = 0
      OnClick = CheckForAllClick
    end
    object EditNumber_: TEdit
      Left = 75
      Top = 9
      Width = 51
      Height = 21
      TabOrder = 1
      Text = '1'
      OnChange = EditNumber_Change
    end
    object EditNumber: TUpDown
      Left = 126
      Top = 9
      Width = 15
      Height = 21
      Associate = EditNumber_
      Min = 1
      Position = 1
      TabOrder = 2
      Wrap = False
    end
    object ColorLight: TEditColor
      Left = 75
      Top = 30
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 3
    end
    object ColorDark: TEditColor
      Left = 75
      Top = 52
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 4
    end
    object ColorBack: TEditColor
      Left = 75
      Top = 74
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 5
    end
  end
  object GroupSize: TGroupBox
    Left = 0
    Top = 0
    Width = 171
    Height = 126
    Caption = 'Size'
    TabOrder = 0
    object LabelWidth: TLabel
      Left = 5
      Top = 15
      Width = 28
      Height = 13
      Caption = 'Width'
    end
    object LabelHeight: TLabel
      Left = 5
      Top = 36
      Width = 31
      Height = 13
      Caption = 'Height'
    end
    object LabelDistance: TLabel
      Left = 5
      Top = 57
      Width = 42
      Height = 13
      Caption = 'Distance'
    end
    object LabelShape: TLabel
      Left = 5
      Top = 77
      Width = 31
      Height = 13
      Caption = 'Shape'
    end
    object LabelAlign: TLabel
      Left = 5
      Top = 102
      Width = 23
      Height = 13
      Caption = 'Align'
    end
    object Edit1: TEdit
      Left = 105
      Top = 10
      Width = 46
      Height = 21
      TabOrder = 0
      Text = '1'
      OnChange = Edit1Change
    end
    object EditWidth: TUpDown
      Left = 151
      Top = 10
      Width = 15
      Height = 21
      Associate = Edit1
      Min = 1
      Max = 32767
      Position = 1
      TabOrder = 1
      Wrap = False
    end
    object Edit2: TEdit
      Left = 105
      Top = 31
      Width = 46
      Height = 21
      TabOrder = 2
      Text = '0'
      OnChange = Edit1Change
    end
    object EditHeight: TUpDown
      Left = 151
      Top = 31
      Width = 15
      Height = 21
      Associate = Edit2
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 3
      Wrap = False
    end
    object Edit7: TEdit
      Left = 105
      Top = 52
      Width = 46
      Height = 21
      TabOrder = 4
      Text = '0'
      OnChange = Edit1Change
    end
    object EditDistance: TUpDown
      Left = 151
      Top = 52
      Width = 15
      Height = 21
      Associate = Edit7
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 5
      Wrap = False
    end
    object EditShape: TComboBox
      Left = 83
      Top = 74
      Width = 85
      Height = 22
      Style = csOwnerDrawFixed
      ItemHeight = 16
      TabOrder = 6
      OnChange = Edit1Change
      Items.Strings = (
        'Bar'
        'Ellipse')
    end
    object EditAlign: TComboBox
      Left = 83
      Top = 99
      Width = 85
      Height = 22
      Style = csOwnerDrawFixed
      ItemHeight = 16
      TabOrder = 7
      OnChange = Edit1Change
      Items.Strings = (
        'Top'
        'Bottom'
        'Left'
        'Right')
    end
  end
  object EditCount_: TEdit
    Left = 75
    Top = 130
    Width = 46
    Height = 21
    TabOrder = 2
    Text = '1'
    OnChange = EditCount_Change
  end
  object EditCount: TUpDown
    Left = 121
    Top = 130
    Width = 15
    Height = 21
    Associate = EditCount_
    Min = 1
    Max = 32767
    Position = 1
    TabOrder = 3
    Wrap = False
  end
  object ButtonOk: TButton
    Left = 190
    Top = 130
    Width = 75
    Height = 20
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 4
  end
  object ButtonCancel: TButton
    Left = 270
    Top = 130
    Width = 75
    Height = 20
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 5
  end
  object CheckEnableLine: TCheckBox
    Left = 180
    Top = 106
    Width = 161
    Height = 17
    Caption = 'Enable line'
    TabOrder = 6
  end
end
