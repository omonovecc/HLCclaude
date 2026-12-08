object LogViewForm: TLogViewForm
  Left = 288
  Top = 116
  Width = 394
  Height = 296
  Caption = 'Log'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  FormStyle = fsStayOnTop
  Menu = MainMenu1
  OldCreateOrder = False
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object ListBox: TListBox
    Left = 0
    Top = 0
    Width = 386
    Height = 250
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Courier'
    Font.Style = []
    ItemHeight = 13
    ParentFont = False
    TabOrder = 0
  end
  object MainMenu1: TMainMenu
    Left = 64
    Top = 32
    object N1: TMenuItem
      Caption = 'Общие'
      object N2: TMenuItem
        Caption = 'Поверх других'
        Checked = True
        OnClick = N2Click
      end
      object N3: TMenuItem
        Caption = 'Очистить'
        Enabled = False
        ShortCut = 16430
        OnClick = N3Click
      end
    end
  end
end
