object FormMatrixDesigner: TFormMatrixDesigner
  Left = 205
  Top = 107
  HelpContext = 1
  BorderStyle = bsDialog
  Caption = 'Matrix'
  ClientHeight = 181
  ClientWidth = 346
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'MatrixDesigner.htm'
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  OnHelp = FormHelp
  PixelsPerInch = 96
  TextHeight = 13
  object GroupSize: TGroupBox
    Left = 0
    Top = 0
    Width = 171
    Height = 161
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
    object LabelRows: TLabel
      Left = 5
      Top = 57
      Width = 27
      Height = 13
      Caption = 'Rows'
    end
    object LabelCols: TLabel
      Left = 5
      Top = 78
      Width = 40
      Height = 13
      Caption = 'Columns'
    end
    object LabelCR: TLabel
      Left = 5
      Top = 99
      Width = 73
      Height = 13
      Caption = 'Clearance rows'
    end
    object LabelShape: TLabel
      Left = 5
      Top = 139
      Width = 31
      Height = 13
      Caption = 'Shape'
    end
    object LabelCC: TLabel
      Left = 5
      Top = 119
      Width = 90
      Height = 13
      Caption = 'Clearance columns'
    end
    object Edit1: TEdit
      Left = 105
      Top = 10
      Width = 46
      Height = 21
      TabOrder = 0
      Text = '1'
      OnChange = Edit5Change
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
      OnChange = Edit5Change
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
    object Edit3: TEdit
      Left = 105
      Top = 52
      Width = 46
      Height = 21
      TabOrder = 4
      Text = '0'
      OnChange = Edit5Change
    end
    object EditRows: TUpDown
      Left = 151
      Top = 52
      Width = 15
      Height = 21
      Associate = Edit3
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 5
      Wrap = False
    end
    object Edit4: TEdit
      Left = 105
      Top = 73
      Width = 46
      Height = 21
      TabOrder = 6
      Text = '0'
      OnChange = Edit5Change
    end
    object EditCols: TUpDown
      Left = 151
      Top = 73
      Width = 15
      Height = 21
      Associate = Edit4
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 7
      Wrap = False
    end
    object Edit7: TEdit
      Left = 105
      Top = 94
      Width = 46
      Height = 21
      TabOrder = 8
      Text = '0'
      OnChange = Edit5Change
    end
    object EditCR: TUpDown
      Left = 151
      Top = 94
      Width = 15
      Height = 21
      Associate = Edit7
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 9
      Wrap = False
    end
    object EditShape: TComboBox
      Left = 83
      Top = 136
      Width = 85
      Height = 22
      Style = csOwnerDrawFixed
      ItemHeight = 16
      TabOrder = 10
      OnChange = Edit5Change
      Items.Strings = (
        'Bar'
        'Ellipse')
    end
    object Edit6: TEdit
      Left = 105
      Top = 114
      Width = 46
      Height = 21
      TabOrder = 11
      Text = '0'
      OnChange = Edit5Change
    end
    object EditCC: TUpDown
      Left = 151
      Top = 114
      Width = 15
      Height = 21
      Associate = Edit6
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 12
      Wrap = False
    end
  end
  object ButtonOk: TButton
    Left = 186
    Top = 157
    Width = 75
    Height = 20
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 1
  end
  object ButtonCancel: TButton
    Left = 270
    Top = 157
    Width = 75
    Height = 20
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 2
  end
  object GroupColors: TGroupBox
    Left = 175
    Top = 0
    Width = 171
    Height = 143
    Caption = 'Colors'
    TabOrder = 3
    object LabelLight: TLabel
      Left = 5
      Top = 58
      Width = 23
      Height = 13
      Caption = 'Light'
    end
    object LabelDark: TLabel
      Left = 5
      Top = 90
      Width = 23
      Height = 13
      Caption = 'Dark'
    end
    object LabelBack: TLabel
      Left = 5
      Top = 119
      Width = 58
      Height = 13
      Caption = 'Background'
    end
    object CheckPalette: TCheckBox
      Left = 5
      Top = 15
      Width = 66
      Height = 17
      Caption = 'Palette'
      TabOrder = 0
    end
    object EditNumber_: TEdit
      Left = 75
      Top = 31
      Width = 51
      Height = 21
      TabOrder = 1
      Text = '1'
      OnChange = EditNumber_Change
    end
    object EditNumber: TUpDown
      Left = 126
      Top = 31
      Width = 15
      Height = 21
      Associate = EditNumber_
      Min = 1
      Position = 1
      TabOrder = 2
      Wrap = False
    end
    object Edit5: TEdit
      Left = 75
      Top = 10
      Width = 76
      Height = 21
      TabOrder = 3
      Text = '1'
      OnChange = Edit5Change
    end
    object EditCount: TUpDown
      Left = 151
      Top = 10
      Width = 15
      Height = 21
      Associate = Edit5
      Min = 1
      Position = 1
      TabOrder = 4
      Wrap = False
    end
    object ColorLight: TEditColor
      Left = 75
      Top = 56
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 5
      OnChange = ColorLightChange
    end
    object ColorDark: TEditColor
      Left = 75
      Top = 84
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 6
    end
    object ColorBack: TEditColor
      Left = 74
      Top = 112
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 7
    end
  end
  object CheckEnable: TCheckBox
    Left = 4
    Top = 164
    Width = 165
    Height = 17
    Caption = 'Enable signal'
    TabOrder = 4
  end
end
