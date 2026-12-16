object FormDemo: TFormDemo
  Left = 0
  Top = 0
  Caption = 'FluiDatePicker4D - Demo Interativa'
  ClientHeight = 730
  ClientWidth = 940
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Google Sans'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object imgFlui: TImage
    Left = 20
    Top = 8
    Width = 179
    Height = 74
    Center = True
    Proportional = True
  end
  object lbTitleSettings: TLabel
    Left = 208
    Top = 27
    Width = 212
    Height = 30
    Caption = 'Configura'#231#245'es | Props'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1775640
    Font.Height = -21
    Font.Name = 'Google Sans'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object ScrollBox1: TScrollBox
    Left = 0
    Top = 88
    Width = 430
    Height = 642
    Anchors = [akLeft, akTop, akBottom]
    BevelInner = bvNone
    BevelOuter = bvNone
    BorderStyle = bsNone
    Color = clWhite
    ParentColor = False
    TabOrder = 0
    object gbBasico: TGroupBox
      Left = 10
      Top = 6
      Width = 394
      Height = 200
      Caption = ' Configura'#231#227'o B'#225'sica '
      TabOrder = 0
      object lblMode: TLabel
        Left = 14
        Top = 22
        Width = 95
        Height = 15
        Caption = 'Modo de Sele'#231#227'o:'
      end
      object lbTitleRounding: TLabel
        Left = 14
        Top = 74
        Width = 115
        Height = 15
        Caption = 'Arredondamento: 8'
      end
      object lbTitlePopupRounding: TLabel
        Left = 204
        Top = 74
        Width = 154
        Height = 15
        Caption = 'Arredondamento Popup: 12'
      end
      object lblFirstDay: TLabel
        Left = 14
        Top = 136
        Width = 102
        Height = 15
        Caption = 'In'#237'cio da Semana:'
      end
      object lblIconPos: TLabel
        Left = 204
        Top = 136
        Width = 98
        Height = 15
        Caption = 'Posi'#231#227'o do '#205'cone:'
      end
      object cbbMode: TComboBox
        Left = 14
        Top = 41
        Width = 364
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 0
        Text = 'Sele'#231#227'o '#218'nica (dpmSingle)'
        OnChange = cbbModeChange
        Items.Strings = (
          'Sele'#231#227'o '#218'nica (dpmSingle)'
          'Intervalo de Datas (dpmRange)'
          'Data e Hora (dpmDateTime)')
      end
      object tbarRounding: TTrackBar
        Left = 10
        Top = 94
        Width = 180
        Height = 30
        Max = 20
        Position = 8
        TabOrder = 1
        OnChange = tbarRoundingChange
      end
      object tbarPopupRounding: TTrackBar
        Left = 200
        Top = 94
        Width = 180
        Height = 30
        Max = 20
        Position = 12
        TabOrder = 2
        OnChange = tbarPopupRoundingChange
      end
      object cbbFirstDay: TComboBox
        Left = 14
        Top = 156
        Width = 176
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 3
        Text = 'Domingo (fdwSunday)'
        OnChange = cbbFirstDayChange
        Items.Strings = (
          'Domingo (fdwSunday)'
          'Segunda-feira (fdwMonday)')
      end
      object cbbIconPos: TComboBox
        Left = 204
        Top = 156
        Width = 102
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 4
        Text = 'Esquerda'
        OnChange = IconConfigChange
        Items.Strings = (
          'Esquerda'
          'Direita')
      end
      object chkShowIcon: TCheckBox
        Left = 314
        Top = 159
        Width = 68
        Height = 17
        Caption = #205'cone'
        Checked = True
        State = cbChecked
        TabOrder = 5
        OnClick = IconConfigChange
      end
    end
    object gbCores: TGroupBox
      Left = 10
      Top = 214
      Width = 394
      Height = 178
      Caption = ' Cores e Apar'#234'ncia '
      TabOrder = 1
      object lblTheme: TLabel
        Left = 14
        Top = 22
        Width = 108
        Height = 15
        Caption = 'Paleta Pr'#233'-definida:'
      end
      object lblBgColor: TLabel
        Left = 14
        Top = 74
        Width = 76
        Height = 15
        Caption = 'Cor de Fundo:'
      end
      object lblBorderColor: TLabel
        Left = 204
        Top = 74
        Width = 74
        Height = 15
        Caption = 'Cor da Borda:'
      end
      object lblFocusedColor: TLabel
        Left = 14
        Top = 124
        Width = 70
        Height = 15
        Caption = 'Cor de Foco:'
      end
      object lblAccentColor: TLabel
        Left = 204
        Top = 124
        Width = 96
        Height = 15
        Caption = 'Cor de Destaque:'
      end
      object cbbTheme: TComboBox
        Left = 14
        Top = 41
        Width = 364
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 0
        Text = 'Zinc Dark (Padr'#227'o UIAble)'
        OnChange = cbbThemeChange
        Items.Strings = (
          'Zinc Dark (Padr'#227'o UIAble)'
          'Ocean Blue'
          'Emerald Green'
          'Violet Accent')
      end
      object cbBgColor: TColorBox
        Left = 14
        Top = 92
        Width = 174
        Height = 22
        Selected = clWhite
        TabOrder = 1
        OnChange = ColorConfigChange
      end
      object cbBorderColor: TColorBox
        Left = 204
        Top = 92
        Width = 174
        Height = 22
        Selected = 15197412
        TabOrder = 2
        OnChange = ColorConfigChange
      end
      object cbFocusedColor: TColorBox
        Left = 14
        Top = 142
        Width = 174
        Height = 22
        Selected = 1775640
        TabOrder = 3
        OnChange = ColorConfigChange
      end
      object cbAccentColor: TColorBox
        Left = 204
        Top = 142
        Width = 174
        Height = 22
        Selected = 1775640
        TabOrder = 4
        OnChange = ColorConfigChange
      end
    end
    object gbRestricoes: TGroupBox
      Left = 10
      Top = 400
      Width = 394
      Height = 150
      Caption = ' Restri'#231#245'es e Comportamento '
      TabOrder = 2
      object chkDisableWeekends: TCheckBox
        Left = 14
        Top = 24
        Width = 360
        Height = 19
        Caption = 'Desabilitar finais de semana (DisableWeekends)'
        TabOrder = 0
        OnClick = RestrictionsChange
      end
      object chkMinMax: TCheckBox
        Left = 14
        Top = 48
        Width = 360
        Height = 19
        Caption = 'Restringir M'#237'n (-7 dias) e M'#225'x (+30 dias)'
        TabOrder = 1
        OnClick = RestrictionsChange
      end
      object chkCustomDisable15: TCheckBox
        Left = 14
        Top = 72
        Width = 360
        Height = 19
        Caption = 'Bloquear todo dia 15 via OnDateDisabled'
        TabOrder = 2
        OnClick = RestrictionsChange
      end
      object chkAllowNull: TCheckBox
        Left = 14
        Top = 96
        Width = 360
        Height = 19
        Caption = 'Permitir valor nulo e bot'#227'o limpar (AllowNull)'
        Checked = True
        State = cbChecked
        TabOrder = 3
        OnClick = RestrictionsChange
      end
      object chkReadOnly: TCheckBox
        Left = 14
        Top = 120
        Width = 360
        Height = 19
        Caption = 'Somente leitura (ReadOnly)'
        TabOrder = 4
        OnClick = RestrictionsChange
      end
    end
    object gbTextos: TGroupBox
      Left = 10
      Top = 558
      Width = 394
      Height = 170
      Caption = ' R'#243'tulo, Placeholder e Ajuda '
      TabOrder = 3
      object lblLabelCaption: TLabel
        Left = 14
        Top = 22
        Width = 90
        Height = 15
        Caption = 'R'#243'tulo Superior:'
      end
      object lblPlaceholder: TLabel
        Left = 204
        Top = 22
        Width = 68
        Height = 15
        Caption = 'Placeholder:'
      end
      object lblHelperAlign: TLabel
        Left = 258
        Top = 100
        Width = 76
        Height = 15
        Caption = 'Alinhamento:'
      end
      object edtLabelCaption: TEdit
        Left = 14
        Top = 41
        Width = 176
        Height = 23
        TabOrder = 0
        Text = 'Data de Agendamento'
        OnChange = TextConfigChange
      end
      object edtPlaceholder: TEdit
        Left = 204
        Top = 41
        Width = 174
        Height = 23
        TabOrder = 1
        Text = 'Selecione uma data...'
        OnChange = TextConfigChange
      end
      object chkHelperVisible: TCheckBox
        Left = 14
        Top = 74
        Width = 220
        Height = 19
        Caption = 'Exibir texto de ajuda (HelperText)'
        Checked = True
        State = cbChecked
        TabOrder = 2
        OnClick = TextConfigChange
      end
      object edtHelperText: TEdit
        Left = 14
        Top = 120
        Width = 232
        Height = 23
        TabOrder = 3
        Text = 'Clique no m'#234's/ano do calend'#225'rio para navega'#231#227'o r'#225'pida.'
        OnChange = TextConfigChange
      end
      object cbbHelperAlign: TComboBox
        Left = 258
        Top = 120
        Width = 120
        Height = 23
        Style = csDropDownList
        ItemIndex = 0
        TabOrder = 4
        Text = 'Esquerda'
        OnChange = TextConfigChange
        Items.Strings = (
          'Esquerda'
          'Centro'
          'Direita')
      end
    end
    object gbAcoes: TGroupBox
      Left = 10
      Top = 736
      Width = 394
      Height = 68
      Caption = ' A'#231#245'es R'#225'pidas '
      TabOrder = 4
      object btnSetToday: TButton
        Left = 14
        Top = 24
        Width = 112
        Height = 30
        Caption = 'Definir Hoje'
        TabOrder = 0
        OnClick = btnSetTodayClick
      end
      object btnClearAll: TButton
        Left = 136
        Top = 24
        Width = 112
        Height = 30
        Caption = 'Limpar Todos'
        TabOrder = 1
        OnClick = btnClearAllClick
      end
      object btnOpenPopup: TButton
        Left = 258
        Top = 24
        Width = 120
        Height = 30
        Caption = 'Abrir Calend'#225'rio'
        TabOrder = 2
        OnClick = btnOpenPopupClick
      end
    end
  end
  object pnlPreviewContainer: TPanel
    Left = 430
    Top = 0
    Width = 510
    Height = 730
    Anchors = [akLeft, akTop, akRight, akBottom]
    BevelOuter = bvNone
    Color = 16316664
    ParentBackground = False
    TabOrder = 1
    object lblPreviewTitle: TLabel
      Left = 40
      Top = 24
      Width = 228
      Height = 25
      Caption = 'Pr'#233'-visualiza'#231#227'o Interativa'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1775640
      Font.Height = -18
      Font.Name = 'Google Sans'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblShowcaseTitle: TLabel
      Left = 40
      Top = 176
      Width = 264
      Height = 19
      Caption = 'Outros Modos Prontos para Teste'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 7434609
      Font.Height = -14
      Font.Name = 'Google Sans'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblLogTitle: TLabel
      Left = 40
      Top = 424
      Width = 104
      Height = 19
      Caption = 'Log de Eventos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1775640
      Font.Height = -14
      Font.Name = 'Google Sans'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object btnClearLog: TButton
      Left = 344
      Top = 418
      Width = 106
      Height = 26
      Anchors = [akTop, akRight]
      Caption = 'Limpar Log'
      TabOrder = 0
      OnClick = btnClearLogClick
    end
    object MemoLog: TMemo
      Left = 40
      Top = 452
      Width = 410
      Height = 254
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
