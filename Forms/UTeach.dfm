object FormTeach: TFormTeach
  Left = 490
  Top = 206
  Width = 273
  Height = 253
  Caption = 'Tech'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Scaled = False
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnResize = FormResize
  PixelsPerInch = 96
  TextHeight = 13
  object PanelButton: TPanel
    Left = 0
    Top = 206
    Width = 265
    Height = 18
    Align = alBottom
    BevelInner = bvLowered
    BevelOuter = bvNone
    TabOrder = 0
    object ButtonPrev: TButton
      Left = 1
      Top = 1
      Width = 137
      Height = 17
      Caption = '<<'
      TabOrder = 0
      OnClick = ButtonPrevClick
    end
    object ButtonNext: TButton
      Left = 137
      Top = 1
      Width = 96
      Height = 17
      Caption = '>>'
      TabOrder = 1
      OnClick = ButtonNextClick
    end
    object ButtonContents: TButton
      Left = 232
      Top = 1
      Width = 33
      Height = 17
      Caption = '='
      TabOrder = 2
      OnClick = ButtonContentsClick
    end
  end
  object PanelMain: TPanel
    Left = 0
    Top = 0
    Width = 265
    Height = 206
    Align = alClient
    BevelOuter = bvNone
    BevelWidth = 10
    TabOrder = 1
    object HTML: TWebBrowser
      Left = 0
      Top = 0
      Width = 265
      Height = 206
      Align = alClient
      TabOrder = 0
      OnBeforeNavigate2 = HTMLBeforeNavigate2
      OnNavigateComplete2 = HTMLNavigateComplete2
      ControlData = {
        4C000000631B00004A1500000000000000000000000000000000000000000000
        000000004C000000000000000000000001000000E0D057007335CF11AE690800
        2B2E126202000000000000004C0000000114020000000000C000000000000046
        8000000000000000000000000000000000000000000000000000000000000000
        00000000000000000100000000000000000000000000000000000000}
    end
  end
  object PopupMenu: TPopupMenu
    Left = 280
    Top = 112
  end
end
