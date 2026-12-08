object FormModelPerformanceInfo: TFormModelPerformanceInfo
  Left = 237
  Top = 85
  Width = 487
  Height = 343
  HelpContext = 1
  Caption = 'Характеристики производительности'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  HelpFile = 'Windows\PeformanceViewer.htm'
  OldCreateOrder = False
  PopupMenu = PopupMenuModels
  Scaled = False
  WindowState = wsMaximized
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnHelp = FormHelp
  OnResize = FormResize
  PixelsPerInch = 96
  TextHeight = 13
  object PageControl: TPageControl
    Left = 0
    Top = 0
    Width = 479
    Height = 314
    ActivePage = TabSheetCPU
    Align = alClient
    TabOrder = 0
    object TabSheetModels: TTabSheet
      Caption = 'Модели'
      object Splitter: TSplitter
        Left = 153
        Top = 0
        Width = 3
        Height = 286
        Cursor = crHSplit
      end
      object PanelModelsInfo: TPanel
        Left = 156
        Top = 0
        Width = 315
        Height = 286
        Align = alClient
        BevelOuter = bvNone
        Caption = 'PanelModelsInfo'
        TabOrder = 0
        object DrawGridLocal: TDrawGrid
          Left = 0
          Top = 0
          Width = 315
          Height = 286
          Align = alClient
          ColCount = 10
          DefaultColWidth = 120
          DefaultRowHeight = 16
          FixedRows = 2
          Font.Charset = RUSSIAN_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Courier New'
          Font.Pitch = fpFixed
          Font.Style = []
          Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goColMoving]
          ParentFont = False
          PopupMenu = PopupMenuModels
          TabOrder = 0
          OnColumnMoved = DrawGridLocalColumnMoved
          OnDrawCell = DrawGridLocalDrawCell
          OnMouseDown = DrawGridLocalMouseDown
          OnMouseMove = DrawGridLocalMouseMove
          ColWidths = (
            120
            26
            20
            17
            23
            26
            20
            17
            21
            22)
          RowHeights = (
            16
            16
            16
            16
            16)
        end
      end
      object PanelModelsTree: TPanel
        Left = 0
        Top = 0
        Width = 153
        Height = 286
        Align = alLeft
        BevelInner = bvLowered
        BevelOuter = bvNone
        Caption = 'PanelModelsTree'
        TabOrder = 1
        object TreeViewModels: TTreeView
          Left = 1
          Top = 1
          Width = 151
          Height = 284
          Align = alClient
          BorderStyle = bsNone
          Indent = 19
          TabOrder = 0
          OnChange = TreeViewModelsChange
        end
      end
    end
    object TabSheetGeneral: TTabSheet
      Caption = 'Общие'
      ImageIndex = 3
      object PanelGeneral: TPanel
        Left = 0
        Top = 0
        Width = 471
        Height = 288
        Align = alClient
        BevelOuter = bvNone
        Caption = 'PanelGeneral'
        TabOrder = 0
        object GeneralGrid: TDrawGrid
          Left = 0
          Top = 0
          Width = 471
          Height = 288
          Align = alClient
          BorderStyle = bsNone
          ColCount = 2
          DefaultColWidth = 128
          DefaultRowHeight = 18
          DefaultDrawing = False
          FixedCols = 0
          FixedRows = 0
          Font.Charset = RUSSIAN_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Courier New'
          Font.Style = []
          GridLineWidth = 0
          ParentFont = False
          TabOrder = 0
          OnDrawCell = GeneralGridDrawCell
        end
      end
    end
    object TabSheetCPU: TTabSheet
      Caption = 'Процессоры'
      ImageIndex = 3
      object PanelCPU: TPanel
        Left = 0
        Top = 0
        Width = 471
        Height = 286
        Align = alClient
        BevelOuter = bvNone
        Caption = 'PanelCPU'
        TabOrder = 0
        object CPUInfoGrid: TStringGrid
          Left = 0
          Top = 0
          Width = 471
          Height = 286
          Align = alClient
          ColCount = 4
          DefaultColWidth = 80
          DefaultRowHeight = 18
          FixedCols = 0
          TabOrder = 0
        end
      end
    end
  end
  object PopupMenuModels: TPopupMenu
    OnPopup = PopupMenuModelsPopup
    Left = 368
    object MenuShowInternal: TMenuItem
      Caption = 'Отображать вложенные'
      ShortCut = 114
      OnClick = MenuShowInternalClick
    end
    object MenuShowAfterDot: TMenuItem
      Caption = 'Отображать дробную часть'
      ShortCut = 115
      OnClick = MenuShowAfterDotClick
    end
    object MenuShowTree: TMenuItem
      Caption = 'Отображать дерево'
      ShortCut = 122
      OnClick = MenuShowTreeClick
    end
    object N4: TMenuItem
      Caption = '-'
    end
    object MenuZoom: TMenuItem
      Caption = 'Развернуть'
      ShortCut = 116
      OnClick = MenuZoomClick
    end
    object MenuFresh: TMenuItem
      Caption = 'Обновить'
      ShortCut = 117
      OnClick = MenuFreshClick
    end
    object MenuOpenScheme: TMenuItem
      Caption = 'Открыть схему'
      OnClick = MenuOpenSchemeClick
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object M1: TMenuItem
      Caption = 'Число вызовов'
      Checked = True
      OnClick = M1Click
    end
    object M2: TMenuItem
      Tag = 1
      Caption = 'Вызовов в процентах'
      Checked = True
      OnClick = M1Click
    end
    object M3: TMenuItem
      Tag = 2
      Caption = 'Вызовов в процентах локально'
      Checked = True
      OnClick = M1Click
    end
    object M4: TMenuItem
      Tag = 3
      Caption = 'Время исполнения'
      Checked = True
      OnClick = M1Click
    end
    object M5: TMenuItem
      Tag = 4
      Caption = 'Время исполнения в процентах'
      Checked = True
      OnClick = M1Click
    end
    object M6: TMenuItem
      Tag = 5
      Caption = 'Время исполнения в процентах от сеанса'
      Checked = True
      OnClick = M1Click
    end
    object M7: TMenuItem
      Tag = 6
      Caption = 'Время исполнения в процентах локально'
      Checked = True
      OnClick = M1Click
    end
    object M8: TMenuItem
      Tag = 7
      Caption = 'Производительность вызовов/секунду'
      Checked = True
      OnClick = M1Click
    end
    object M9: TMenuItem
      Tag = 8
      Caption = 'Тип элемента'
      Checked = True
      OnClick = M1Click
    end
  end
  object Timer1: TTimer
    Interval = 300
    OnTimer = Timer1Timer
    Left = 380
    Top = 40
  end
end
