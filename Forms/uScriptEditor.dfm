object FormScriptEditor: TFormScriptEditor
  Left = 263
  Top = 119
  Width = 394
  Height = 288
  HelpContext = 1
  Caption = 'Script editor'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -14
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'Windows\ScriptEditor.htm'
  OldCreateOrder = False
  OnClose = FormClose
  OnCreate = FormCreate
  OnHelp = FormHelp
  OnResize = FormResize
  PixelsPerInch = 120
  TextHeight = 16
  object Splitter1: TSplitter
    Left = 233
    Top = 36
    Width = 5
    Height = 219
    Cursor = crHSplit
  end
  object TreeView: TITreeView
    Left = 0
    Top = 36
    Width = 233
    Height = 219
    Align = alLeft
    DragMode = dmAutomatic
    Indent = 20
    ShowButtons = False
    ShowRoot = False
    TabOrder = 0
  end
  object PanelButtons: TPanel
    Left = 0
    Top = 0
    Width = 386
    Height = 36
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object ButtonClose: TButton
      Left = 0
      Top = 5
      Width = 92
      Height = 26
      Caption = 'Close'
      ModalResult = 1
      TabOrder = 0
    end
  end
  object PanelEditor: TPanel
    Left = 238
    Top = 36
    Width = 148
    Height = 219
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
  end
end
