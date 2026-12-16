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
  Vcl.ComCtrls,
  Vcl.Imaging.pngimage,
  FluiDatePicker4D;

type
  TFormDemo = class(TForm)
    imgFlui: TImage;
    lbTitleSettings: TLabel;
    ScrollBox1: TScrollBox;
    gbBasico: TGroupBox;
    lblMode: TLabel;
    cbbMode: TComboBox;
    lbTitleRounding: TLabel;
    tbarRounding: TTrackBar;
    lbTitlePopupRounding: TLabel;
    tbarPopupRounding: TTrackBar;
    lblFirstDay: TLabel;
    cbbFirstDay: TComboBox;
    lblIconPos: TLabel;
    cbbIconPos: TComboBox;
    chkShowIcon: TCheckBox;
    gbCores: TGroupBox;
    lblTheme: TLabel;
    cbbTheme: TComboBox;
    lblBgColor: TLabel;
    cbBgColor: TColorBox;
    lblBorderColor: TLabel;
    cbBorderColor: TColorBox;
    lblFocusedColor: TLabel;
    cbFocusedColor: TColorBox;
    lblAccentColor: TLabel;
    cbAccentColor: TColorBox;
    gbRestricoes: TGroupBox;
    chkDisableWeekends: TCheckBox;
    chkMinMax: TCheckBox;
    chkCustomDisable15: TCheckBox;
    chkAllowNull: TCheckBox;
    chkReadOnly: TCheckBox;
    gbTextos: TGroupBox;
    lblLabelCaption: TLabel;
    edtLabelCaption: TEdit;
    lblPlaceholder: TLabel;
    edtPlaceholder: TEdit;
    chkHelperVisible: TCheckBox;
    edtHelperText: TEdit;
    lblHelperAlign: TLabel;
    cbbHelperAlign: TComboBox;
    gbAcoes: TGroupBox;
    btnSetToday: TButton;
    btnClearAll: TButton;
    btnOpenPopup: TButton;
    pnlPreviewContainer: TPanel;
    lblPreviewTitle: TLabel;
    lblShowcaseTitle: TLabel;
    lblLogTitle: TLabel;
    btnClearLog: TButton;
    MemoLog: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure cbbModeChange(Sender: TObject);
    procedure tbarRoundingChange(Sender: TObject);
    procedure tbarPopupRoundingChange(Sender: TObject);
    procedure cbbFirstDayChange(Sender: TObject);
    procedure IconConfigChange(Sender: TObject);
    procedure cbbThemeChange(Sender: TObject);
    procedure ColorConfigChange(Sender: TObject);
    procedure RestrictionsChange(Sender: TObject);
    procedure TextConfigChange(Sender: TObject);
    procedure btnSetTodayClick(Sender: TObject);
    procedure btnClearAllClick(Sender: TObject);
    procedure btnOpenPopupClick(Sender: TObject);
    procedure btnClearLogClick(Sender: TObject);
  private
    FLoadedFontPath: string;
    FUpdatingControls: Boolean;
    FFluiDatePickerPREVIEW: TFluiDatePicker;
    FPickerRangeQuick: TFluiDatePicker;
    FPickerDateTimeQuick: TFluiDatePicker;

    procedure RegisterGoogleSansFont;
    procedure UnregisterGoogleSansFont;
    procedure LoadFluiLogo;
    procedure CreatePreviewPickers;
    procedure SyncControlsFromPreview;
    procedure ApplyThemePreset(AIndex: Integer);
    procedure ApplyFontRecursive(AParent: TWinControl; const AFontName: string);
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

  GOOGLE_SANS_FILE = 'GoogleSans-VariableFont_GRAD,opsz,wght.ttf';

procedure TFormDemo.RegisterGoogleSansFont;
var
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  FLoadedFontPath := '';
  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'fonts-style\' + GOOGLE_SANS_FILE;
  LCandidates[1] := ExpandFileName(LBaseDir + '..\fonts-style\' + GOOGLE_SANS_FILE);
  LCandidates[2] := ExpandFileName(LBaseDir + '..\..\fonts-style\' + GOOGLE_SANS_FILE);
  LCandidates[3] := ExpandFileName(LBaseDir + '..\..\..\fonts-style\' + GOOGLE_SANS_FILE);

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      if AddFontResourceEx(PChar(LCandidates[I]), FR_PRIVATE, nil) > 0 then
      begin
        FLoadedFontPath := LCandidates[I];
        Break;
      end;
    end;
  end;
end;

procedure TFormDemo.UnregisterGoogleSansFont;
begin
  if FLoadedFontPath <> '' then
  begin
    RemoveFontResourceEx(PChar(FLoadedFontPath), FR_PRIVATE, nil);
    FLoadedFontPath := '';
  end;
end;

procedure TFormDemo.LoadFluiLogo;
var
  LStream: TResourceStream;
  LPng: TPngImage;
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  // Prioriza o recurso RCDATA embutido no executável
  if FindResource(HInstance, 'FLUI_LOGO', RT_RCDATA) <> 0 then
  begin
    LStream := TResourceStream.Create(HInstance, 'FLUI_LOGO', RT_RCDATA);
    try
      LPng := TPngImage.Create;
      try
        LPng.LoadFromStream(LStream);
        imgFlui.Picture.Assign(LPng);
        Exit;
      finally
        LPng.Free;
      end;
    finally
      LStream.Free;
    end;
  end;

  // Fallback para arquivo em disco
  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'assets\FLUI-logo.png';
  LCandidates[1] := ExpandFileName(LBaseDir + '..\assets\FLUI-logo.png');
  LCandidates[2] := ExpandFileName(LBaseDir + '..\..\assets\FLUI-logo.png');
  LCandidates[3] := ExpandFileName(LBaseDir + '..\..\..\assets\FLUI-logo.png');

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      imgFlui.Picture.LoadFromFile(LCandidates[I]);
      Exit;
    end;
  end;
end;

type
  TControlAccess = class(TControl);

procedure TFormDemo.ApplyFontRecursive(AParent: TWinControl; const AFontName: string);
var
  I: Integer;
  LCtrl: TControl;
begin
  for I := 0 to AParent.ControlCount - 1 do
  begin
    LCtrl := AParent.Controls[I];
    if LCtrl = MemoLog then
      Continue;
    if LCtrl is TWinControl then
      ApplyFontRecursive(TWinControl(LCtrl), AFontName);
  end;
  if (AParent <> MemoLog) and (TControlAccess(AParent).Font.Name <> AFontName) then
    TControlAccess(AParent).Font.Name := AFontName;
end;

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  FUpdatingControls := True;
  try
    RegisterGoogleSansFont;
    LoadFluiLogo;

    Font.Name := 'Google Sans';
    ApplyFontRecursive(Self, 'Google Sans');

    CreatePreviewPickers;
    SyncControlsFromPreview;
  finally
    FUpdatingControls := False;
  end;

  LogEvent('Demo FluiDatePicker4D pronta. Ajuste as propriedades à esquerda e teste a pré-visualização.');
end;

procedure TFormDemo.FormDestroy(Sender: TObject);
begin
  UnregisterGoogleSansFont;
end;

procedure TFormDemo.CreatePreviewPickers;
begin
  // Componente principal de pré-visualização (controlado pelas props da barra lateral)
  FFluiDatePickerPREVIEW := TFluiDatePicker.Create(Self);
  FFluiDatePickerPREVIEW.Parent := pnlPreviewContainer;
  FFluiDatePickerPREVIEW.Name := 'FluiDatePickerPREVIEW';
  FFluiDatePickerPREVIEW.SetBounds(40, 62, 410, 88);
  FFluiDatePickerPREVIEW.Anchors := [akLeft, akTop, akRight];
  FFluiDatePickerPREVIEW.ParentColor := True;
  FFluiDatePickerPREVIEW.Font.Name := 'Google Sans';
  FFluiDatePickerPREVIEW.Font.Size := 10;
  FFluiDatePickerPREVIEW.LabelFont.Name := 'Google Sans';
  FFluiDatePickerPREVIEW.LabelFont.Size := 9;
  FFluiDatePickerPREVIEW.LabelFont.Style := [fsBold];
  FFluiDatePickerPREVIEW.HelperTextFont.Name := 'Google Sans';
  FFluiDatePickerPREVIEW.HelperTextFont.Size := 8;
  FFluiDatePickerPREVIEW.Mode := dpmSingle;
  FFluiDatePickerPREVIEW.LabelCaption := 'Data de Agendamento';
  FFluiDatePickerPREVIEW.Placeholder := 'Selecione uma data...';
  FFluiDatePickerPREVIEW.EnabledHelperText := True;
  FFluiDatePickerPREVIEW.HelperText := 'Clique no mês/ano do calendário para navegação rápida.';
  FFluiDatePickerPREVIEW.IconPosition := cipLeft;
  FFluiDatePickerPREVIEW.AllowNull := True;
  FFluiDatePickerPREVIEW.OnChange := PickerChange;
  FFluiDatePickerPREVIEW.OnRangeChange := PickerRangeChange;
  FFluiDatePickerPREVIEW.OnPopupOpen := PickerPopupOpen;
  FFluiDatePickerPREVIEW.OnPopupClose := PickerPopupClose;
  FFluiDatePickerPREVIEW.OnDateDisabled := PickerDateDisabled;

  // Demonstração rápida: Modo Período (dpmRange)
  FPickerRangeQuick := TFluiDatePicker.Create(Self);
  FPickerRangeQuick.Parent := pnlPreviewContainer;
  FPickerRangeQuick.Name := 'PickerRangeQuick';
  FPickerRangeQuick.SetBounds(40, 212, 410, 84);
  FPickerRangeQuick.Anchors := [akLeft, akTop, akRight];
  FPickerRangeQuick.ParentColor := True;
  FPickerRangeQuick.Font.Name := 'Google Sans';
  FPickerRangeQuick.Font.Size := 9;
  FPickerRangeQuick.LabelFont.Name := 'Google Sans';
  FPickerRangeQuick.HelperTextFont.Name := 'Google Sans';
  FPickerRangeQuick.Mode := dpmRange;
  FPickerRangeQuick.LabelCaption := 'Período da Reserva (dpmRange)';
  FPickerRangeQuick.Placeholder := 'Data inicial - Data final';
  FPickerRangeQuick.EnabledHelperText := True;
  FPickerRangeQuick.HelperText := 'Selecione duas datas para formar o intervalo com faixa suave.';
  FPickerRangeQuick.IconPosition := cipRight;
  FPickerRangeQuick.FocusedColor := COLOR_BLUE_600;
  FPickerRangeQuick.AccentColor := COLOR_BLUE_600;
  FPickerRangeQuick.RangeFillColor := COLOR_BLUE_50;
  FPickerRangeQuick.TodayRingColor := COLOR_BLUE_600;
  FPickerRangeQuick.OnChange := PickerChange;
  FPickerRangeQuick.OnRangeChange := PickerRangeChange;
  FPickerRangeQuick.OnPopupOpen := PickerPopupOpen;
  FPickerRangeQuick.OnPopupClose := PickerPopupClose;
  FPickerRangeQuick.OnDateDisabled := PickerDateDisabled;

  // Demonstração rápida: Modo Data e Hora (dpmDateTime)
  FPickerDateTimeQuick := TFluiDatePicker.Create(Self);
  FPickerDateTimeQuick.Parent := pnlPreviewContainer;
  FPickerDateTimeQuick.Name := 'PickerDateTimeQuick';
  FPickerDateTimeQuick.SetBounds(40, 312, 410, 84);
  FPickerDateTimeQuick.Anchors := [akLeft, akTop, akRight];
  FPickerDateTimeQuick.ParentColor := True;
  FPickerDateTimeQuick.Font.Name := 'Google Sans';
  FPickerDateTimeQuick.Font.Size := 9;
  FPickerDateTimeQuick.LabelFont.Name := 'Google Sans';
  FPickerDateTimeQuick.HelperTextFont.Name := 'Google Sans';
  FPickerDateTimeQuick.Mode := dpmDateTime;
  FPickerDateTimeQuick.LabelCaption := 'Compromisso com Horário (dpmDateTime)';
  FPickerDateTimeQuick.Placeholder := 'Selecione data e horário...';
  FPickerDateTimeQuick.EnabledHelperText := True;
  FPickerDateTimeQuick.HelperText := 'Ajuste hora e minuto com +/- ou scroll do mouse e clique em Aplicar.';
  FPickerDateTimeQuick.IconPosition := cipLeft;
  FPickerDateTimeQuick.FirstDayOfWeek := fdwMonday;
  FPickerDateTimeQuick.FocusedColor := COLOR_EMERALD;
  FPickerDateTimeQuick.AccentColor := COLOR_EMERALD;
  FPickerDateTimeQuick.TodayRingColor := COLOR_EMERALD;
  FPickerDateTimeQuick.Date := Now;
  FPickerDateTimeQuick.OnChange := PickerChange;
  FPickerDateTimeQuick.OnPopupOpen := PickerPopupOpen;
  FPickerDateTimeQuick.OnPopupClose := PickerPopupClose;
  FPickerDateTimeQuick.OnDateDisabled := PickerDateDisabled;
end;

procedure TFormDemo.SyncControlsFromPreview;
begin
  cbbMode.ItemIndex := Integer(FFluiDatePickerPREVIEW.Mode);
  tbarRounding.Position := FFluiDatePickerPREVIEW.Rounding;
  lbTitleRounding.Caption := 'Arredondamento: ' + IntToStr(FFluiDatePickerPREVIEW.Rounding);
  tbarPopupRounding.Position := FFluiDatePickerPREVIEW.PopupRounding;
  lbTitlePopupRounding.Caption := 'Arredondamento Popup: ' + IntToStr(FFluiDatePickerPREVIEW.PopupRounding);
  cbbFirstDay.ItemIndex := Integer(FFluiDatePickerPREVIEW.FirstDayOfWeek);
  cbbIconPos.ItemIndex := Integer(FFluiDatePickerPREVIEW.IconPosition);
  chkShowIcon.Checked := FFluiDatePickerPREVIEW.ShowIcon;

  cbbTheme.ItemIndex := 0;
  cbBgColor.Selected := FFluiDatePickerPREVIEW.BackgroundColor;
  cbBorderColor.Selected := FFluiDatePickerPREVIEW.BorderColor;
  cbFocusedColor.Selected := FFluiDatePickerPREVIEW.FocusedColor;
  cbAccentColor.Selected := FFluiDatePickerPREVIEW.AccentColor;

  chkDisableWeekends.Checked := FFluiDatePickerPREVIEW.DisableWeekends;
  chkMinMax.Checked := False;
  chkCustomDisable15.Checked := False;
  chkAllowNull.Checked := FFluiDatePickerPREVIEW.AllowNull;
  chkReadOnly.Checked := FFluiDatePickerPREVIEW.ReadOnly;

  edtLabelCaption.Text := FFluiDatePickerPREVIEW.LabelCaption;
  edtPlaceholder.Text := FFluiDatePickerPREVIEW.Placeholder;
  chkHelperVisible.Checked := FFluiDatePickerPREVIEW.EnabledHelperText;
  edtHelperText.Text := FFluiDatePickerPREVIEW.HelperText;
  cbbHelperAlign.ItemIndex := Integer(FFluiDatePickerPREVIEW.HelperTextAlignment);
end;

procedure TFormDemo.ApplyThemePreset(AIndex: Integer);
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

  FUpdatingControls := True;
  try
    cbFocusedColor.Selected := LAccent;
    cbAccentColor.Selected := LAccent;
  finally
    FUpdatingControls := False;
  end;

  FFluiDatePickerPREVIEW.AccentColor := LAccent;
  FFluiDatePickerPREVIEW.FocusedColor := LAccent;
  FFluiDatePickerPREVIEW.RangeFillColor := LRangeFill;
  FFluiDatePickerPREVIEW.TodayRingColor := LTodayRing;

  LogEvent('Paleta aplicada no preview: ' + cbbTheme.Text);
end;

procedure TFormDemo.LogEvent(const AText: string);
begin
  MemoLog.Lines.Add(Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), AText]));
end;

procedure TFormDemo.cbbModeChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  FFluiDatePickerPREVIEW.Mode := TFluiDatePickerMode(cbbMode.ItemIndex);
  LogEvent('Modo do preview alterado para: ' + cbbMode.Text);
end;

procedure TFormDemo.tbarRoundingChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  lbTitleRounding.Caption := 'Arredondamento: ' + IntToStr(tbarRounding.Position);
  FFluiDatePickerPREVIEW.Rounding := tbarRounding.Position;
end;

procedure TFormDemo.tbarPopupRoundingChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  lbTitlePopupRounding.Caption := 'Arredondamento Popup: ' + IntToStr(tbarPopupRounding.Position);
  FFluiDatePickerPREVIEW.PopupRounding := tbarPopupRounding.Position;
end;

procedure TFormDemo.cbbFirstDayChange(Sender: TObject);
var
  LFirst: TFluiFirstDayOfWeek;
begin
  if FUpdatingControls then
    Exit;

  LFirst := TFluiFirstDayOfWeek(cbbFirstDay.ItemIndex);
  FFluiDatePickerPREVIEW.FirstDayOfWeek := LFirst;
  FPickerRangeQuick.FirstDayOfWeek := LFirst;
  FPickerDateTimeQuick.FirstDayOfWeek := LFirst;
  LogEvent('Primeiro dia da semana: ' + cbbFirstDay.Text);
end;

procedure TFormDemo.IconConfigChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  FFluiDatePickerPREVIEW.ShowIcon := chkShowIcon.Checked;
  FFluiDatePickerPREVIEW.IconPosition := TFluiCalendarIconPosition(cbbIconPos.ItemIndex);
  cbbIconPos.Enabled := chkShowIcon.Checked;
end;

procedure TFormDemo.cbbThemeChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  ApplyThemePreset(cbbTheme.ItemIndex);
end;

procedure TFormDemo.ColorConfigChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  FFluiDatePickerPREVIEW.BackgroundColor := cbBgColor.Selected;
  FFluiDatePickerPREVIEW.BorderColor := cbBorderColor.Selected;
  FFluiDatePickerPREVIEW.FocusedColor := cbFocusedColor.Selected;
  FFluiDatePickerPREVIEW.AccentColor := cbAccentColor.Selected;
end;

procedure TFormDemo.RestrictionsChange(Sender: TObject);
var
  LMin, LMax: TDateTime;
begin
  if FUpdatingControls then
    Exit;

  if chkMinMax.Checked then
  begin
    LMin := Date - 7;
    LMax := Date + 30;
  end
  else
  begin
    LMin := 0;
    LMax := 0;
  end;

  FFluiDatePickerPREVIEW.DisableWeekends := chkDisableWeekends.Checked;
  FFluiDatePickerPREVIEW.MinDate := LMin;
  FFluiDatePickerPREVIEW.MaxDate := LMax;
  FFluiDatePickerPREVIEW.AllowNull := chkAllowNull.Checked;
  FFluiDatePickerPREVIEW.ReadOnly := chkReadOnly.Checked;

  FPickerRangeQuick.DisableWeekends := chkDisableWeekends.Checked;
  FPickerRangeQuick.MinDate := LMin;
  FPickerRangeQuick.MaxDate := LMax;
  FPickerRangeQuick.AllowNull := chkAllowNull.Checked;

  FPickerDateTimeQuick.DisableWeekends := chkDisableWeekends.Checked;
  FPickerDateTimeQuick.MinDate := LMin;
  FPickerDateTimeQuick.MaxDate := LMax;
  FPickerDateTimeQuick.AllowNull := chkAllowNull.Checked;

  LogEvent('Restrições atualizadas (Finais de semana=' +
    BoolToStr(chkDisableWeekends.Checked, True) + ', Mín/Máx=' +
    BoolToStr(chkMinMax.Checked, True) + ', Dia 15=' +
    BoolToStr(chkCustomDisable15.Checked, True) + ').');
end;

procedure TFormDemo.TextConfigChange(Sender: TObject);
begin
  if FUpdatingControls then
    Exit;

  FFluiDatePickerPREVIEW.LabelCaption := edtLabelCaption.Text;
  FFluiDatePickerPREVIEW.Placeholder := edtPlaceholder.Text;
  FFluiDatePickerPREVIEW.EnabledHelperText := chkHelperVisible.Checked;
  FFluiDatePickerPREVIEW.HelperText := edtHelperText.Text;
  FFluiDatePickerPREVIEW.HelperTextAlignment := TAlignment(cbbHelperAlign.ItemIndex);

  edtHelperText.Enabled := chkHelperVisible.Checked;
  cbbHelperAlign.Enabled := chkHelperVisible.Checked;
end;

procedure TFormDemo.btnSetTodayClick(Sender: TObject);
begin
  if FFluiDatePickerPREVIEW.Mode = dpmDateTime then
    FFluiDatePickerPREVIEW.Date := Now
  else if FFluiDatePickerPREVIEW.Mode = dpmRange then
  begin
    FFluiDatePickerPREVIEW.Date := Date;
    FFluiDatePickerPREVIEW.EndDate := Date + 5;
  end
  else
    FFluiDatePickerPREVIEW.Date := Date;

  FPickerRangeQuick.Date := Date;
  FPickerRangeQuick.EndDate := Date + 7;
  FPickerDateTimeQuick.Date := Now;
  LogEvent('Datas preenchidas com a data atual (Hoje / Hoje+7 / Agora).');
end;

procedure TFormDemo.btnClearAllClick(Sender: TObject);
begin
  FFluiDatePickerPREVIEW.Clear;
  FPickerRangeQuick.Clear;
  FPickerDateTimeQuick.Clear;
end;

procedure TFormDemo.btnOpenPopupClick(Sender: TObject);
begin
  FFluiDatePickerPREVIEW.OpenPopup;
end;

procedure TFormDemo.btnClearLogClick(Sender: TObject);
begin
  MemoLog.Clear;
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
    LogEvent(Format('OnRangeChange (%s): %s até %s (%d dia(s))', [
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
  if chkCustomDisable15.Checked and (DayOf(ADate) = 15) then
    ADisabled := True;
end;

end.
