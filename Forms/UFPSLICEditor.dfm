object FormFPSLICEditor: TFormFPSLICEditor
  Left = 130
  Top = 118
  BorderStyle = bsDialog
  Caption = 'Select ports'
  ClientHeight = 377
  ClientWidth = 605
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
  object Button1: TSpeedButton
    Left = 512
    Top = 36
    Width = 89
    Height = 22
    Hint = 'I/O Select lines from AVR'
    GroupIndex = 1
    Down = True
    Caption = 'AVRIoSelects'
    Flat = True
    OnClick = Button1Click
  end
  object Button2: TSpeedButton
    Tag = 1
    Left = 512
    Top = 58
    Width = 89
    Height = 22
    Hint = 'FPGA Interrupts to AVR'
    GroupIndex = 1
    Caption = 'FPGAInterrupts'
    Flat = True
    OnClick = Button1Click
  end
  object Button3: TSpeedButton
    Tag = 2
    Left = 512
    Top = 80
    Width = 89
    Height = 22
    Hint = 'Data lines from AVR'
    GroupIndex = 1
    Caption = 'DataFromAVR'
    Flat = True
    OnClick = Button1Click
  end
  object Button5: TSpeedButton
    Tag = 4
    Left = 512
    Top = 124
    Width = 89
    Height = 22
    Hint = 'AVR control signals'
    GroupIndex = 1
    Caption = 'AVRControls'
    Flat = True
    OnClick = Button1Click
  end
  object Button6: TSpeedButton
    Tag = 5
    Left = 512
    Top = 146
    Width = 89
    Height = 22
    Hint = 'SRAM Address line to Data SRAM'
    GroupIndex = 1
    Caption = 'SRAMAddress'
    Flat = True
    OnClick = Button1Click
  end
  object Button7: TSpeedButton
    Tag = 6
    Left = 512
    Top = 168
    Width = 89
    Height = 22
    Hint = 'Data lines from Data SRAM'
    GroupIndex = 1
    Caption = 'DataFromSRAM'
    Flat = True
    OnClick = Button1Click
  end
  object Button8: TSpeedButton
    Tag = 7
    Left = 512
    Top = 190
    Width = 89
    Height = 22
    Hint = 'Data lines to Data SRAM'
    GroupIndex = 1
    Caption = 'DataToSRAM'
    Flat = True
    OnClick = Button1Click
  end
  object Button9: TSpeedButton
    Tag = 8
    Left = 512
    Top = 212
    Width = 89
    Height = 22
    Hint = 'SRAM control signals'
    GroupIndex = 1
    Caption = 'SRAMControls'
    Flat = True
    OnClick = Button1Click
  end
  object Button10: TSpeedButton
    Tag = 9
    Left = 512
    Top = 234
    Width = 89
    Height = 22
    Hint = 'FPGA Clocks from AVR'
    GroupIndex = 1
    Caption = 'FPGAClocks'
    Flat = True
    OnClick = Button1Click
  end
  object Button4: TSpeedButton
    Tag = 3
    Left = 512
    Top = 102
    Width = 89
    Height = 22
    Hint = 'Data lines to AVR'
    GroupIndex = 1
    Caption = 'DataToAVR'
    Flat = True
    OnClick = Button1Click
  end
  object LabelPort: TLabel
    Left = 4
    Top = 20
    Width = 84
    Height = 13
    Caption = 'Input design ports'
  end
  object LabelLink: TLabel
    Left = 328
    Top = 20
    Width = 84
    Height = 13
    Caption = 'Input design ports'
  end
  object PanelButtons: TPanel
    Left = 192
    Top = 36
    Width = 133
    Height = 245
    BevelOuter = bvNone
    TabOrder = 0
    object Button11: TButton
      Left = 4
      Top = 8
      Width = 125
      Height = 25
      Caption = '<< Connect >>'
      TabOrder = 0
      OnClick = Button11Click
    end
    object Button12: TButton
      Left = 4
      Top = 44
      Width = 125
      Height = 25
      Caption = '<< Disconnect'
      TabOrder = 1
      OnClick = Button12Click
    end
    object Button13: TButton
      Left = 4
      Top = 180
      Width = 125
      Height = 25
      Cancel = True
      Caption = 'Cancel'
      ModalResult = 2
      TabOrder = 2
    end
    object Button14: TButton
      Left = 4
      Top = 216
      Width = 125
      Height = 25
      Caption = 'Ok'
      ModalResult = 1
      TabOrder = 3
    end
    object Button15: TButton
      Left = 4
      Top = 76
      Width = 125
      Height = 25
      Caption = 'Disconnect >>'
      TabOrder = 4
      OnClick = Button15Click
    end
    object Button16: TButton
      Left = 4
      Top = 128
      Width = 125
      Height = 25
      Cancel = True
      Caption = 'Export to .ict File'
      ModalResult = 2
      TabOrder = 5
      OnClick = Button16Click
    end
  end
  object PortList: TListBox
    Left = 4
    Top = 36
    Width = 185
    Height = 245
    ItemHeight = 13
    TabOrder = 1
  end
  object LinkList: TListBox
    Left = 328
    Top = 36
    Width = 185
    Height = 245
    ItemHeight = 13
    TabOrder = 2
  end
end
