object FormWizardEnvironment: TFormWizardEnvironment
  Left = 222
  Top = 154
  Width = 574
  Height = 428
  BorderIcons = [biSystemMenu, biMaximize]
  Caption = 'Environment Wizard '
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -14
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 120
  TextHeight = 16
  object WebBrowser: TWebBrowser
    Left = 0
    Top = 0
    Width = 566
    Height = 367
    Align = alClient
    TabOrder = 0
    OnBeforeNavigate2 = WebBrowserBeforeNavigate2
    ControlData = {
      4C000000CC2E0000581E00000000000000000000000000000000000000000000
      000000004C000000000000000000000001000000E0D057007335CF11AE690800
      2B2E126202000000000000004C0000000114020000000000C000000000000046
      8000000000000000000000000000000000000000000000000000000000000000
      00000000000000000100000000000000000000000000000000000000}
  end
  object PanelOptions: TPanel
    Left = 0
    Top = 367
    Width = 566
    Height = 28
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object CheckDntShow: TCheckBox
      Left = 10
      Top = 5
      Width = 395
      Height = 17
      Caption = 'Don'#39't show this window again'
      TabOrder = 0
    end
  end
end
