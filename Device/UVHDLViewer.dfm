object VHDLViewerForm: TVHDLViewerForm
  Left = 282
  Top = 45
  Width = 516
  Height = 348
  Caption = 'VHDLViewerForm'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Scaled = False
  Visible = True
  OnClose = FormClose
  PixelsPerInch = 96
  TextHeight = 13
  object TreeView1: TTreeView
    Left = 0
    Top = 0
    Width = 508
    Height = 321
    Align = alClient
    Indent = 19
    PopupMenu = PopupMenu
    TabOrder = 0
  end
  object PopupMenu: TPopupMenu
    Left = 70
    Top = 60
    object Expandall1: TMenuItem
      Caption = 'Expand all'
      OnClick = Expandall1Click
    end
    object Collapseall1: TMenuItem
      Caption = 'Collapse all'
      OnClick = Collapseall1Click
    end
  end
end
