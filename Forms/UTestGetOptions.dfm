object FormTestOptions: TFormTestOptions
  Left = 262
  Top = 127
  HelpContext = 1
  BorderStyle = bsDialog
  Caption = 'Test options'
  ClientHeight = 336
  ClientWidth = 291
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'Windows\Scenario.htm'
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  OnHelp = FormHelp
  PixelsPerInch = 96
  TextHeight = 13
  object LabelProject: TLabel
    Left = 5
    Top = 5
    Width = 41
    Height = 13
    Caption = 'Projects:'
  end
  object LabelDirectory: TLabel
    Left = 5
    Top = 142
    Width = 48
    Height = 13
    Caption = 'Output file'
  end
  object LabelVHDLTester: TLabel
    Left = 5
    Top = 267
    Width = 59
    Height = 13
    Caption = 'VHDLTester'
  end
  object LabelStatist: TLabel
    Left = 5
    Top = 293
    Width = 29
    Height = 13
    Caption = 'Statist'
  end
  object CheckDLInfo: TCheckBox
    Left = 5
    Top = 165
    Width = 141
    Height = 17
    Caption = 'Build DL info'
    TabOrder = 1
  end
  object CheckModeling: TCheckBox
    Left = 5
    Top = 185
    Width = 141
    Height = 17
    Caption = 'Modeling'
    Checked = True
    State = cbChecked
    TabOrder = 2
  end
  object CheckVHDL: TCheckBox
    Left = 5
    Top = 205
    Width = 141
    Height = 17
    Caption = 'VHDL modeling'
    TabOrder = 3
  end
  object ButtonOk: TButton
    Left = 100
    Top = 315
    Width = 91
    Height = 21
    Caption = 'Ok'
    Default = True
    ModalResult = 1
    TabOrder = 11
  end
  object ButtonCancel: TButton
    Left = 195
    Top = 315
    Width = 91
    Height = 21
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 12
  end
  object CheckAutoStart: TCheckBox
    Left = 150
    Top = 165
    Width = 136
    Height = 17
    Caption = 'Auto start'
    TabOrder = 6
  end
  object CheckStatist: TCheckBox
    Left = 150
    Top = 185
    Width = 136
    Height = 17
    Caption = 'Build statistics'
    Checked = True
    State = cbChecked
    TabOrder = 7
  end
  object CheckVHDLExt: TCheckBox
    Left = 5
    Top = 225
    Width = 166
    Height = 17
    Caption = 'External VHDL modeling'
    TabOrder = 4
  end
  object CheckFullOutputTesting: TCheckBox
    Left = 150
    Top = 205
    Width = 136
    Height = 17
    Caption = 'Full output testing'
    Checked = True
    State = cbChecked
    TabOrder = 8
  end
  object EditVHDLTester: TEditFileName
    Left = 80
    Top = 264
    Width = 205
    Height = 21
    BorderStyle = bsSingle
    Enabled = True
    TabOrder = 9
    Filter = 'All files (*.*)|*.*'
  end
  object EditStatist: TEditFileName
    Left = 80
    Top = 288
    Width = 205
    Height = 21
    BorderStyle = bsSingle
    Enabled = True
    TabOrder = 10
  end
  object CheckProjects: TCheckListBox
    Left = 4
    Top = 24
    Width = 281
    Height = 115
    ItemHeight = 13
    TabOrder = 0
  end
  object CheckUniICS: TCheckBox
    Left = 5
    Top = 245
    Width = 166
    Height = 17
    Caption = 'Testing through UniICS'
    TabOrder = 5
  end
  object EditFile: TEditFileName
    Left = 72
    Top = 141
    Width = 213
    Height = 20
    BorderStyle = bsSingle
    Enabled = True
    TabOrder = 13
  end
end
