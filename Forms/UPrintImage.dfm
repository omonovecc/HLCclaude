object Form2: TForm2
  Left = 229
  Top = 110
  Width = 657
  Height = 468
  Caption = 'Form2'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Scaled = False
  OnCreate = FormCreate
  PixelsPerInch = 120
  TextHeight = 13
  object QuickRep1: TQuickRep
    Left = 40
    Top = 172
    Width = 421
    Height = 298
    Frame.Color = clBlack
    Frame.DrawTop = False
    Frame.DrawBottom = False
    Frame.DrawLeft = False
    Frame.DrawRight = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    Functions.Strings = (
      'PAGENUMBER'
      'COLUMNNUMBER'
      'REPORTTITLE'
      'QRSTRINGSBAND1')
    Functions.DATA = (
      '0'
      '0'
      #39#39
      #39#39)
    Options = [FirstPageHeader, LastPageFooter]
    Page.Columns = 1
    Page.Orientation = poLandscape
    Page.PaperSize = A4
    Page.Values = (
      10
      2100
      100
      2970
      100
      100
      0)
    PrinterSettings.Copies = 1
    PrinterSettings.Duplex = False
    PrinterSettings.FirstPage = 0
    PrinterSettings.LastPage = 0
    PrinterSettings.OutputBin = Auto
    PrintIfEmpty = True
    SnapToGrid = True
    Units = MM
    Zoom = 30
    object QRImage1: TQRImage
      Left = 50
      Top = 65
      Width = 126
      Height = 151
      Frame.Color = clBlack
      Frame.DrawTop = False
      Frame.DrawBottom = False
      Frame.DrawLeft = False
      Frame.DrawRight = False
      Size.Values = (
        1067.15277777778
        352.777777777778
        458.611111111111
        890.763888888889)
    end
  end
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 629
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object GroupBox1: TGroupBox
      Left = 52
      Top = 4
      Width = 109
      Height = 53
      Caption = 'Orientation'
      TabOrder = 0
      object RadioButton1: TRadioButton
        Left = 8
        Top = 16
        Width = 93
        Height = 17
        Caption = 'Landscape'
        TabOrder = 0
      end
      object RadioButton2: TRadioButton
        Left = 8
        Top = 33
        Width = 97
        Height = 17
        Caption = 'Portrait'
        TabOrder = 1
      end
    end
  end
  object Panel1: TPanel
    Left = 88
    Top = 108
    Width = 185
    Height = 97
    Caption = 'Panel1'
    TabOrder = 2
    Visible = False
    OnMouseMove = Image1MouseMove
  end
end
