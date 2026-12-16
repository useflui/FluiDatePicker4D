unit UFormDemo;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.UITypes,
  System.DateUtils,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  FluiDatePicker4D;

type
  TFormDemo = class(TForm)
    PanelHeader: TPanel;
    LblTitle: TLabel;
    LblSubtitle: TLabel;
    PanelLeft: TPanel;
    PanelRight: TPanel;
    GroupOptions: TGroupBox;
    ChkDisableWeekends: TCheckBox;
    ChkMinMax: TCheckBox;
    ChkCustomDisable15: TCheckBox;
    ChkStartMonday: TCheckBox;
    ChkAllowNull: TCheckBox;
    LblTheme: TLabel;
    CmbTheme: TComboBox;
    BtnSetToday: TButton;
    BtnClearAll: TButton;
    BtnClearLog: TButton;
    LblLogTitle: TLabel;
    MemoLog: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure ChkDisableWeekendsClick(Sender: TObject);
    procedure ChkMinMaxClick(Sender: TObject);
    procedure ChkCustomDisable15Click(Sender: TObject);
    procedure ChkStartMondayClick(Sender: TObject);
    procedure ChkAllowNullClick(Sender: TObject);
    procedure CmbThemeChange(Sender: TObject);
    procedure BtnSetTodayClick(Sender: TObject);
    procedure BtnClearAllClick(Sender: TObject);
    procedure BtnClearLogClick(Sender: TObject);
  private
    FPickerSingle: TFluiDatePicker;
    FPickerRange: TFluiDatePicker;
    FPickerDateTime: TFluiDatePicker;
    procedure CreatePickers;
    procedure ApplyTheme(AIndex: Integer);
    procedure LogEvent(const AText: string);
    procedure PickerChange(Sender: TObject);
    procedure PickerRangeChange(Sender: TObject; AStartDate, AEndDate: TDateTime);
    procedure PickerPopupOpen(Sender: TObject);
    procedure PickerPopupClose(Sender: TObject);
    procedure PickerDateDisabled(Sender: TObject; ADate: TDateTime; var ADisabled: Boolean);
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

const
  COLOR_ZINC_900   = TColor($001B1818);
  COLOR_ZINC_500   = TColor($007A7171);
  COLOR_ZINC_200   = TColor($00E7E4E4);
  COLOR_ZINC_100   = TColor($00F5F4F4);
  COLOR_BLUE_600   = TColor($00EB6325);
  COLOR_BLUE_50    = TColor($00FFF6EF);
  COLOR_EMERALD    = TColor($00699605);
  COLOR_EMERALD_50 = TColor($00F0FDF4);
  COLOR_VIOLET_600 = TColor($00ED3A7C);
  COLOR_VIOLET_50  = TColor($00FFF5F5);

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  Color := TColor($00FAFAFA);
  PanelLeft.Color := clWhite;
  PanelRight.Color := TColor($00FAFAFA);
  PanelHeader.Color := COLOR_ZINC_900;
  LblTitle.Font.Color := clWhite;
  LblSubtitle.Font.Color := TColor($00D8D4D4);

  CmbTheme.Items.Clear;
  CmbTheme.Items.Add('Zinc Dark (UIAble Padrão)');
  CmbTheme.Items.Add('Ocean Blue');
  CmbTheme.Items.Add('Emerald Green');
  CmbTheme.Items.Add('Violet Accent');
  CmbTheme.ItemIndex := 0;

  CreatePickers;
  LogEvent('Demo FluiDatePicker4D inicializada. Teste os 3 modos ao lado.');
end;

procedure TFormDemo.CreatePickers;
begin
  // 1. Single Mode
  FPickerSingle := TFluiDatePicker.Create(Self);
  FPickerSingle.Parent := PanelLeft;
  FPickerSingle.Name := 'PickerSingle';
  FPickerSingle.SetBounds(28, 28, 340, 82);
  FPickerSingle.Mode := dpmSingle;
  FPickerSingle.LabelCaption := '1. Seleção Única (dpmSingle)';
  FPickerSingle.Placeholder := 'Selecione uma data...';
  FPickerSingle.EnabledHelperText := True;
  FPickerSingle.HelperText := 'Clique no título do mês/ano para navegação rápida.';
  FPickerSingle.IconPosition := cipLeft;
  FPickerSingle.AllowNull := True;
  FPickerSingle.OnChange := PickerChange;
  FPickerSingle.OnPopupOpen := PickerPopupOpen;
  FPickerSingle.OnPopupClose := PickerPopupClose;
  FPickerSingle.OnDateDisabled := PickerDateDisabled;

  // 2. Range Mode
  FPickerRange := TFluiDatePicker.Create(Self);
  FPickerRange.Parent := PanelLeft;
  FPickerRange.Name := 'PickerRange';
  FPickerRange.SetBounds(28, 134, 340, 82);
  FPickerRange.Mode := dpmRange;
  FPickerRange.LabelCaption := '2. Intervalo de Datas (dpmRange)';
  FPickerRange.Placeholder := 'Data inicial - Data final';
  FPickerRange.EnabledHelperText := True;
  FPickerRange.HelperText := 'Dois cliques: primeiro início, depois fim do período.';
  FPickerRange.IconPosition := cipRight;
  FPickerRange.AllowNull := True;
  FPickerRange.FocusedColor := COLOR_BLUE_600;
  FPickerRange.AccentColor := COLOR_BLUE_600;
  FPickerRange.RangeFillColor := COLOR_BLUE_50;
  FPickerRange.OnChange := PickerChange;
  FPickerRange.OnRangeChange := PickerRangeChange;
  FPickerRange.OnPopupOpen := PickerPopupOpen;
  FPickerRange.OnPopupClose := PickerPopupClose;
  FPickerRange.OnDateDisabled := PickerDateDisabled;

  // 3. DateTime Mode
  FPickerDateTime := TFluiDatePicker.Create(Self);
  FPickerDateTime.Parent := PanelLeft;
  FPickerDateTime.Name := 'PickerDateTime';
  FPickerDateTime.SetBounds(28, 240, 340, 82);
  FPickerDateTime.Mode := dpmDateTime;
  FPickerDateTime.LabelCaption := '3. Data e Hora (dpmDateTime)';
  FPickerDateTime.Placeholder := 'Selecione data e horário...';
  FPickerDateTime.EnabledHelperText := True;
  FPickerDateTime.HelperText := 'Use +/- ou scroll do mouse na hora/minuto e clique em Aplicar.';
  FPickerDateTime.IconPosition := cipLeft;
  FPickerDateTime.AllowNull := True;
  FPickerDateTime.FocusedColor := COLOR_EMERALD;
  FPickerDateTime.AccentColor := COLOR_EMERALD;
  FPickerDateTime.TodayRingColor := COLOR_EMERALD;
  FPickerDateTime.Date := Now;
  FPickerDateTime.OnChange := PickerChange;
  FPickerDateTime.OnPopupOpen := PickerPopupOpen;
  FPickerDateTime.OnPopupClose := PickerPopupClose;
  FPickerDateTime.OnDateDisabled := PickerDateDisabled;
end;

procedure TFormDemo.ApplyTheme(AIndex: Integer);
var
  LAccent: TColor;
  LRangeFill: TColor;
  LTodayRing: TColor;
begin
  case AIndex of
    1:
      begin
        LAccent := COLOR_BLUE_600;
        LRangeFill := COLOR_BLUE_50;
        LTodayRing := COLOR_BLUE_600;
      end;
    2:
      begin
        LAccent := COLOR_EMERALD;
        LRangeFill := COLOR_EMERALD_50;
        LTodayRing := COLOR_EMERALD;
      end;
    3:
      begin
        LAccent := COLOR_VIOLET_600;
        LRangeFill := COLOR_VIOLET_50;
        LTodayRing := COLOR_VIOLET_600;
      end;
  else
    begin
      LAccent := COLOR_ZINC_900;
      LRangeFill := COLOR_ZINC_100;
      LTodayRing := COLOR_BLUE_600;
    end;
  end;

  FPickerSingle.AccentColor := LAccent;
  FPickerSingle.FocusedColor := LAccent;
  FPickerSingle.RangeFillColor := LRangeFill;
  FPickerSingle.TodayRingColor := LTodayRing;

  FPickerRange.AccentColor := LAccent;
  FPickerRange.FocusedColor := LAccent;
  FPickerRange.RangeFillColor := LRangeFill;
  FPickerRange.TodayRingColor := LTodayRing;

  FPickerDateTime.AccentColor := LAccent;
  FPickerDateTime.FocusedColor := LAccent;
  FPickerDateTime.RangeFillColor := LRangeFill;
  FPickerDateTime.TodayRingColor := LTodayRing;

  LogEvent('Tema aplicado: ' + CmbTheme.Text);
end;

procedure TFormDemo.LogEvent(const AText: string);
begin
  MemoLog.Lines.Add(Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), AText]));
end;

procedure TFormDemo.PickerChange(Sender: TObject);
var
  LPicker: TFluiDatePicker;
  LVal: string;
begin
  LPicker := TFluiDatePicker(Sender);
  if LPicker.IsEmpty then
    LVal := '<vazio>'
  else
    LVal := LPicker.FormattedText;
  LogEvent(Format('OnChange (%s): %s', [LPicker.Name, LVal]));
end;

procedure TFormDemo.PickerRangeChange(Sender: TObject; AStartDate, AEndDate: TDateTime);
var
  LPicker: TFluiDatePicker;
begin
  LPicker := TFluiDatePicker(Sender);
  if LPicker.IsEmpty then
    LogEvent(Format('OnRangeChange (%s): <limpo>', [LPicker.Name]))
  else
    LogEvent(Format('OnRangeChange (%s): %s ate %s (%d dia(s))', [
      LPicker.Name,
      FormatDateTime('dd/mm/yyyy', AStartDate),
      FormatDateTime('dd/mm/yyyy', AEndDate),
      DaysBetween(AStartDate, AEndDate) + 1
    ]));
end;

procedure TFormDemo.PickerPopupOpen(Sender: TObject);
begin
  LogEvent('OnPopupOpen: ' + TFluiDatePicker(Sender).Name);
end;

procedure TFormDemo.PickerPopupClose(Sender: TObject);
begin
  LogEvent('OnPopupClose: ' + TFluiDatePicker(Sender).Name);
end;

procedure TFormDemo.PickerDateDisabled(Sender: TObject; ADate: TDateTime; var ADisabled: Boolean);
begin
  if ChkCustomDisable15.Checked and (DayOf(ADate) = 15) then
    ADisabled := True;
end;

procedure TFormDemo.ChkDisableWeekendsClick(Sender: TObject);
begin
  FPickerSingle.DisableWeekends := ChkDisableWeekends.Checked;
  FPickerRange.DisableWeekends := ChkDisableWeekends.Checked;
  FPickerDateTime.DisableWeekends := ChkDisableWeekends.Checked;
  LogEvent('DisableWeekends = ' + BoolToStr(ChkDisableWeekends.Checked, True));
end;

procedure TFormDemo.ChkMinMaxClick(Sender: TObject);
var
  LMin, LMax: TDateTime;
begin
  if ChkMinMax.Checked then
  begin
    LMin := Date - 7;
    LMax := Date + 30;
    LogEvent(Format('MinDate=%s, MaxDate=%s', [
      FormatDateTime('dd/mm/yyyy', LMin),
      FormatDateTime('dd/mm/yyyy', LMax)
    ]));
  end
  else
  begin
    LMin := 0;
    LMax := 0;
    LogEvent('Limites MinDate/MaxDate removidos');
  end;

  FPickerSingle.MinDate := LMin;
  FPickerSingle.MaxDate := LMax;
  FPickerRange.MinDate := LMin;
  FPickerRange.MaxDate := LMax;
  FPickerDateTime.MinDate := LMin;
  FPickerDateTime.MaxDate := LMax;
end;

procedure TFormDemo.ChkCustomDisable15Click(Sender: TObject);
begin
  LogEvent('OnDateDisabled (bloquear dia 15) = ' + BoolToStr(ChkCustomDisable15.Checked, True));
end;

procedure TFormDemo.ChkStartMondayClick(Sender: TObject);
var
  LFirst: TFluiFirstDayOfWeek;
begin
  if ChkStartMonday.Checked then
    LFirst := fdwMonday
  else
    LFirst := fdwSunday;

  FPickerSingle.FirstDayOfWeek := LFirst;
  FPickerRange.FirstDayOfWeek := LFirst;
  FPickerDateTime.FirstDayOfWeek := LFirst;
  LogEvent('FirstDayOfWeek atualizado');
end;

procedure TFormDemo.ChkAllowNullClick(Sender: TObject);
begin
  FPickerSingle.AllowNull := ChkAllowNull.Checked;
  FPickerRange.AllowNull := ChkAllowNull.Checked;
  FPickerDateTime.AllowNull := ChkAllowNull.Checked;
  LogEvent('AllowNull = ' + BoolToStr(ChkAllowNull.Checked, True));
end;

procedure TFormDemo.CmbThemeChange(Sender: TObject);
begin
  ApplyTheme(CmbTheme.ItemIndex);
end;

procedure TFormDemo.BtnSetTodayClick(Sender: TObject);
begin
  FPickerSingle.Date := Date;
  FPickerRange.Date := Date;
  FPickerRange.EndDate := Date + 5;
  FPickerDateTime.Date := Now;
  LogEvent('Datas definidas para Hoje / Hoje+5 / Agora');
end;

procedure TFormDemo.BtnClearAllClick(Sender: TObject);
begin
  FPickerSingle.Clear;
  FPickerRange.Clear;
  FPickerDateTime.Clear;
end;

procedure TFormDemo.BtnClearLogClick(Sender: TObject);
begin
  MemoLog.Clear;
end;

end.
