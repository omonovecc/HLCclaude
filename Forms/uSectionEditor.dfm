object FormSectionEditor: TFormSectionEditor
  Left = 245
  Top = 112
  Width = 551
  Height = 334
  HelpContext = 1
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'windows\SectionEditor.htm'
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  OnHelp = FormHelp
  PixelsPerInch = 96
  TextHeight = 13
  object Splitter1: TSplitter
    Left = 366
    Top = 0
    Width = 4
    Height = 305
    Cursor = crHSplit
    Align = alRight
  end
  object Panel1: TPanel
    Left = 370
    Top = 0
    Width = 173
    Height = 305
    Align = alRight
    BevelOuter = bvNone
    BorderWidth = 2
    TabOrder = 0
    object List: TListBox
      Left = 0
      Top = 40
      Width = 172
      Height = 225
      Anchors = [akLeft, akTop, akRight, akBottom]
      ItemHeight = 13
      TabOrder = 0
      OnClick = ListClick
    end
    object btnOk: TButton
      Left = 8
      Top = 274
      Width = 75
      Height = 25
      Anchors = [akRight, akBottom]
      Caption = 'Ok'
      ModalResult = 1
      TabOrder = 1
    end
    object btnCancel: TButton
      Left = 96
      Top = 274
      Width = 75
      Height = 25
      Anchors = [akRight, akBottom]
      Cancel = True
      Caption = 'Cancel'
      ModalResult = 2
      TabOrder = 2
    end
    object btnNew: TButton
      Left = 8
      Top = 8
      Width = 75
      Height = 25
      Caption = 'New'
      TabOrder = 3
      OnClick = btnNewClick
    end
    object btnDelete: TButton
      Left = 88
      Top = 8
      Width = 75
      Height = 25
      Caption = 'Delete'
      TabOrder = 4
      OnClick = btnDeleteClick
    end
  end
  object Panel2: TPanel
    Left = 0
    Top = 0
    Width = 366
    Height = 305
    Align = alClient
    BevelOuter = bvNone
    BorderWidth = 2
    TabOrder = 1
    object Memo: TMemo
      Left = 2
      Top = 2
      Width = 362
      Height = 180
      Align = alClient
      TabOrder = 0
    end
    object HidablePanel1: THidablePanel
      Left = 2
      Top = 182
      Width = 362
      Height = 121
      Minimized = False
      Align = alBottom
      BevelInner = bvLowered
      BevelOuter = bvNone
      TabOrder = 1
      object MemoPreview: TMemo
        Left = 1
        Top = 9
        Width = 360
        Height = 111
        Align = alClient
        BorderStyle = bsNone
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 0
      end
    end
  end
end
