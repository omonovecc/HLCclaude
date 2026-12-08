object FormEditText: TFormEditText
  Left = 253
  Top = 132
  ActiveControl = EditText
  BorderStyle = bsDialog
  Caption = 'Text'
  ClientHeight = 348
  ClientWidth = 336
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  Scaled = False
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 336
    Height = 145
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object LabelColor: TLabel
      Left = 7
      Top = 19
      Width = 24
      Height = 13
      Caption = 'Color'
    end
    object LabelSize: TLabel
      Left = 7
      Top = 75
      Width = 20
      Height = 13
      Caption = 'Size'
    end
    object LabelHorizontal: TLabel
      Left = 7
      Top = 103
      Width = 47
      Height = 13
      Caption = 'Horizontal'
    end
    object LabelBkColor: TLabel
      Left = 7
      Top = 47
      Width = 40
      Height = 13
      Caption = 'Bk Color'
    end
    object EditColor: TEditColor
      Left = 80
      Top = 16
      Width = 97
      Height = 22
      TabOrder = 0
    end
    object EditSize_: TEdit
      Left = 80
      Top = 72
      Width = 82
      Height = 21
      TabOrder = 2
      Text = '0'
    end
    object EditSize: TUpDown
      Left = 162
      Top = 72
      Width = 14
      Height = 21
      Associate = EditSize_
      Min = 0
      Position = 0
      TabOrder = 3
      Wrap = False
    end
    object GroupBoxStyle: TGroupBox
      Left = 192
      Top = 8
      Width = 137
      Height = 121
      Caption = '&Style'
      TabOrder = 5
      object EditBold: TCheckBox
        Left = 8
        Top = 16
        Width = 121
        Height = 17
        Caption = '&Bold'
        TabOrder = 0
      end
      object EditItalic: TCheckBox
        Left = 8
        Top = 36
        Width = 121
        Height = 17
        Caption = '&Italic'
        TabOrder = 1
      end
      object EditStrikeOut: TCheckBox
        Left = 8
        Top = 74
        Width = 121
        Height = 17
        Caption = 'Stri&keout'
        TabOrder = 3
      end
      object EditUnderline: TCheckBox
        Left = 8
        Top = 55
        Width = 121
        Height = 17
        Caption = '&Underline'
        TabOrder = 2
      end
      object EditWordBreak: TCheckBox
        Left = 8
        Top = 94
        Width = 121
        Height = 17
        Caption = 'Word break'
        TabOrder = 4
      end
    end
    object EditHorAlign: TComboBox
      Left = 80
      Top = 99
      Width = 97
      Height = 21
      Style = csDropDownList
      ItemHeight = 13
      TabOrder = 4
      Items.Strings = (
        'Left'
        'Right'
        'Center')
    end
    object EditBkColor: TEditColor
      Left = 80
      Top = 44
      Width = 97
      Height = 22
      TabOrder = 1
    end
    object EditTransparent: TCheckBox
      Left = 8
      Top = 126
      Width = 169
      Height = 17
      Caption = 'Transparent'
      TabOrder = 6
    end
  end
  object EditText: TMemo
    Left = 0
    Top = 145
    Width = 336
    Height = 170
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -17
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssBoth
    TabOrder = 1
  end
  object Panel2: TPanel
    Left = 0
    Top = 315
    Width = 336
    Height = 33
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object ButtonOk: TButton
      Left = 159
      Top = 5
      Width = 81
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Ok'
      ModalResult = 1
      TabOrder = 0
    end
    object ButtonCancel: TButton
      Left = 251
      Top = 5
      Width = 81
      Height = 25
      Anchors = [akTop, akRight]
      Cancel = True
      Caption = 'Cancel'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
