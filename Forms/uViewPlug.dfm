object FormViewPlug: TFormViewPlug
  Left = 160
  Top = 87
  Width = 544
  Height = 375
  Caption = 'FormViewPlug'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  Menu = MainMenu1
  OldCreateOrder = False
  OnClose = FormClose
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object Image1: TImage
    Left = 296
    Top = 64
    Width = 229
    Height = 249
  end
  object OleContainer1: TOleContainer
    Left = 92
    Top = 64
    Width = 201
    Height = 253
    AllowActiveDoc = False
    BorderStyle = bsNone
    Caption = 'OleContainer1'
    CopyOnSave = False
    TabOrder = 0
  end
  object Button1: TButton
    Left = 20
    Top = 16
    Width = 75
    Height = 25
    Caption = 'Button1'
    TabOrder = 1
    OnClick = Button1Click
  end
  object Edit1: TEdit
    Left = 172
    Top = 20
    Width = 121
    Height = 21
    TabOrder = 2
    Text = 'Edit1'
  end
  object Edit2: TEdit
    Left = 296
    Top = 20
    Width = 121
    Height = 21
    TabOrder = 3
    Text = 'Edit2'
  end
  object Button2: TButton
    Left = 424
    Top = 20
    Width = 75
    Height = 25
    Caption = 'Button2'
    TabOrder = 4
    OnClick = Button2Click
  end
  object MainMenu1: TMainMenu
    Left = 32
    Top = 68
    object File1: TMenuItem
      Caption = 'File'
    end
  end
end
