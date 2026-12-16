object FormDemo: TFormDemo
  Left = 0
  Top = 0
  Caption = 'FluiDatePicker4D - Demo Interativa'
  ClientHeight = 610
  ClientWidth = 900
  Color = 16448250
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 15
  object PanelHeader: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 76
    Align = alTop
    BevelOuter = bvNone
    Color = 1775640
    ParentBackground = False
    TabOrder = 0
    object LblTitle: TLabel
      Left = 24
      Top = 14
      Width = 221
      Height = 28
      Caption = 'FluiDatePicker4D Demo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -20
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblSubtitle: TLabel
      Left = 24
      Top = 44
      Width = 534
      Height = 15
      Caption = 'Componente VCL GDI+ com modos Single, Range e DateTime, restri'#231#245'es e personaliza'#231#227'o visual'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 14210260
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object PanelLeft: TPanel
    Left = 0
    Top = 76
    Width = 405
    Height = 534
    Align = alLeft
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 1
  end
  object PanelRight: TPanel
    Left = 405
    Top = 76
    Width = 495
    Height = 534
    Align = alClient
    BevelOuter = bvNone
    Color = 16448250
    ParentBackground = False
    TabOrder = 2
    object LblLogTitle: TLabel
      Left = 20
      Top = 266
      Width = 104
      Height = 15
      Caption = 'Log de Eventos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1775640
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object GroupOptions: TGroupBox
      Left = 20
      Top = 16
      Width = 455
      Height = 236
      Anchors = [akLeft, akTop, akRight]
      Caption = ' Configura'#231#245'es em Tempo de Execu'#231#227'o '
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1775640
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      object LblTheme: TLabel
        Left = 16
        Top = 148
        Width = 98
        Height = 15
        Caption = 'Paleta / Destaque:'
      end
      object ChkDisableWeekends: TCheckBox
        Left = 16
        Top = 26
        Width = 310
        Height = 19
        Caption = 'Desabilitar finais de semana (DisableWeekends)'
        TabOrder = 0
        OnClick = ChkDisableWeekendsClick
      end
      object ChkMinMax: TCheckBox
        Left = 16
        Top = 50
        Width = 340
        Height = 19
        Caption = 'Restringir MinDate (-7 dias) e MaxDate (+30 dias)'
        TabOrder = 1
        OnClick = ChkMinMaxClick
      end
      object ChkCustomDisable15: TCheckBox
        Left = 16
        Top = 74
        Width = 340
        Height = 19
        Caption = 'Bloquear todo dia 15 via evento OnDateDisabled'
        TabOrder = 2
        OnClick = ChkCustomDisable15Click
      end
      object ChkStartMonday: TCheckBox
        Left = 16
        Top = 98
        Width = 340
        Height = 19
        Caption = 'Iniciar semana na Segunda-feira (fdwMonday)'
        TabOrder = 3
        OnClick = ChkStartMondayClick
      end
      object ChkAllowNull: TCheckBox
        Left = 16
        Top = 122
        Width = 340
        Height = 19
        Caption = 'Permitir valor nulo e bot'#227'o limpar (AllowNull)'
        Checked = True
        State = cbChecked
        TabOrder = 4
        OnClick = ChkAllowNullClick
      end
      object CmbTheme: TComboBox
        Left = 124
        Top = 144
        Width = 310
        Height = 23
        Style = csDropDownList
        TabOrder = 5
        OnChange = CmbThemeChange
      end
      object BtnSetToday: TButton
        Left = 16
        Top = 186
        Width = 126
        Height = 32
        Caption = 'Definir Hoje'
        TabOrder = 6
        OnClick = BtnSetTodayClick
      end
      object BtnClearAll: TButton
        Left = 152
        Top = 186
        Width = 136
        Height = 32
        Caption = 'Limpar Todos'
        TabOrder = 7
        OnClick = BtnClearAllClick
      end
      object BtnClearLog: TButton
        Left = 298
        Top = 186
        Width = 136
        Height = 32
        Caption = 'Limpar Log'
        TabOrder = 8
        OnClick = BtnClearLogClick
      end
    end
    object MemoLog: TMemo
      Left = 20
      Top = 287
      Width = 455
      Height = 227
      Anchors = [akLeft, akTop, akRight, akBottom]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1775640
      Font.Height = -11
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 1
    end
  end
end
