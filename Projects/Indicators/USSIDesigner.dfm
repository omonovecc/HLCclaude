object FormSIIDesigner: TFormSIIDesigner
  Left = 251
  Top = 185
  HelpContext = 1
  BorderStyle = bsDialog
  Caption = 'SSI'
  ClientHeight = 164
  ClientWidth = 347
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'SSIDesigner.htm'
  OldCreateOrder = False
  Position = poScreenCenter
  PrintScale = poNone
  Scaled = False
  OnHelp = FormHelp
  PixelsPerInch = 96
  TextHeight = 13
  object LabelCount: TLabel
    Left = 177
    Top = 119
    Width = 28
    Height = 13
    Caption = 'Count'
  end
  object Edit20: TEdit
    Left = 270
    Top = 115
    Width = 46
    Height = 21
    TabOrder = 0
    Text = '1'
  end
  object EditCount: TUpDown
    Left = 316
    Top = 115
    Width = 15
    Height = 21
    Associate = Edit20
    Min = 1
    Max = 32767
    Position = 1
    TabOrder = 1
    Wrap = False
  end
  object GroupSize: TGroupBox
    Left = 0
    Top = 0
    Width = 171
    Height = 162
    Caption = 'Size'
    TabOrder = 2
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
    object LabelHW: TLabel
      Left = 5
      Top = 57
      Width = 45
      Height = 13
      Caption = 'Hor width'
    end
    object LabelHH: TLabel
      Left = 5
      Top = 78
      Width = 49
      Height = 13
      Caption = 'Hor height'
    end
    object LabelVW: TLabel
      Left = 5
      Top = 99
      Width = 44
      Height = 13
      Caption = 'Ver width'
    end
    object LabelVH: TLabel
      Left = 5
      Top = 120
      Width = 48
      Height = 13
      Caption = 'Ver height'
    end
    object LabelDistance: TLabel
      Left = 5
      Top = 141
      Width = 42
      Height = 13
      Caption = 'Distance'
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
    object Edit3: TEdit
      Left = 105
      Top = 52
      Width = 46
      Height = 21
      TabOrder = 4
      Text = '0'
      OnChange = ColorLightChange
    end
    object EditHW: TUpDown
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
      OnChange = ColorLightChange
    end
    object EditHH: TUpDown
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
    object Edit5: TEdit
      Left = 105
      Top = 94
      Width = 46
      Height = 21
      TabOrder = 8
      Text = '0'
      OnChange = ColorLightChange
    end
    object EditVW: TUpDown
      Left = 151
      Top = 94
      Width = 15
      Height = 21
      Associate = Edit5
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 9
      Wrap = False
    end
    object Edit6: TEdit
      Left = 105
      Top = 115
      Width = 46
      Height = 21
      TabOrder = 10
      Text = '0'
      OnChange = ColorLightChange
    end
    object EditVH: TUpDown
      Left = 151
      Top = 115
      Width = 15
      Height = 21
      Associate = Edit6
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 11
      Wrap = False
    end
    object Edit7: TEdit
      Left = 105
      Top = 136
      Width = 46
      Height = 21
      TabOrder = 12
      Text = '0'
      OnChange = ColorLightChange
    end
    object EditDistance: TUpDown
      Left = 151
      Top = 136
      Width = 15
      Height = 21
      Associate = Edit7
      Min = 0
      Max = 32767
      Position = 0
      TabOrder = 13
      Wrap = False
    end
  end
  object GroupColors: TGroupBox
    Left = 175
    Top = 0
    Width = 171
    Height = 91
    Caption = 'Colors'
    TabOrder = 3
    object LabelLight: TLabel
      Left = 5
      Top = 19
      Width = 23
      Height = 13
      Caption = 'Light'
    end
    object LabelDark: TLabel
      Left = 5
      Top = 41
      Width = 23
      Height = 13
      Caption = 'Dark'
    end
    object LabelBack: TLabel
      Left = 5
      Top = 64
      Width = 58
      Height = 13
      Caption = 'Background'
    end
    object ColorLight: TEditColor
      Left = 76
      Top = 12
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 0
    end
    object ColorDark: TEditColor
      Left = 76
      Top = 36
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 1
    end
    object ColorBack: TEditColor
      Left = 76
      Top = 60
      Width = 89
      Height = 22
      DisplayNames = False
      TabOrder = 2
    end
  end
  object ButtonOk: TButton
    Left = 190
    Top = 140
    Width = 75
    Height = 20
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 4
  end
  object ButtonCancel: TButton
    Left = 270
    Top = 140
    Width = 75
    Height = 20
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 5
  end
  object CheckEnableLine: TCheckBox
    Left = 180
    Top = 95
    Width = 161
    Height = 17
    Caption = 'Enable line'
    TabOrder = 6
  end
end
