unit FluiDatePicker4D;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.DateUtils,
  System.Math,
  Winapi.Windows,
  Winapi.Messages,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ,
  Vcl.Controls,
  Vcl.Graphics,
  Vcl.Forms;

type
  TFluiDatePicker = class;

  TFluiDatePickerMode = (dpmSingle, dpmRange, dpmDateTime);
  TFluiCalendarView = (cvDays, cvMonths, cvYears);
  TFluiFirstDayOfWeek = (fdwSunday, fdwMonday);
  TFluiCalendarIconPosition = (cipLeft, cipRight);

  TFluiRangeChangeEvent = procedure(Sender: TObject; AStartDate, AEndDate: TDateTime) of object;
  TFluiDateDisabledEvent = procedure(Sender: TObject; ADate: TDateTime; var ADisabled: Boolean) of object;

  TFluiPopupHitKind = (
    phkNone,
    phkPrevBtn,
    phkNextBtn,
    phkTitleBtn,
    phkDayCell,
    phkMonthCell,
    phkYearCell,
    phkHourDec,
    phkHourInc,
    phkHourVal,
    phkMinDec,
    phkMinInc,
    phkMinVal,
    phkTodayBtn,
    phkClearBtn,
    phkApplyBtn
  );

  TFluiDatePickerPopup = class(TCustomForm)
  private
    FOwnerPicker: TFluiDatePicker;
    FView: TFluiCalendarView;
    FViewYear: Word;
    FViewMonth: Word;
    FDecadeStart: Word;

    // Pending / interactive selection state
    FPendingDate: TDateTime;
    FPendingEndDate: TDateTime;
    FPendingEmpty: Boolean;
    FPendingHour: Word;
    FPendingMinute: Word;
    FRangeSelecting: Boolean;
    FRangeAnchor: TDateTime;

    // Hover tracking
    FHoverKind: TFluiPopupHitKind;
    FHoverIndex: Integer;

    // Cached layout rects
    FPrevBtnRect: TRect;
    FNextBtnRect: TRect;
    FTitleBtnRect: TRect;
    FGridRect: TRect;
    FTimeBarRect: TRect;
    FHourDecRect: TRect;
    FHourValRect: TRect;
    FHourIncRect: TRect;
    FMinDecRect: TRect;
    FMinValRect: TRect;
    FMinIncRect: TRect;
    FFooterRect: TRect;
    FTodayBtnRect: TRect;
    FClearBtnRect: TRect;
    FApplyBtnRect: TRect;
    FDaysCells: array[0..41] of TDateTime;

    procedure UpdateWindowRegion;
    procedure ComputeLayout;
    procedure BuildDaysMatrix;
    function HitTest(X, Y: Integer; out AIndex: Integer): TFluiPopupHitKind;
    function GetDayCellRect(AIndex: Integer): TRect;
    function GetMonthYearCellRect(AIndex: Integer): TRect;
    procedure NavigatePrev;
    procedure NavigateNext;
    procedure CycleTitleView;
    procedure HandleDayClick(AIndex: Integer);
    procedure HandleMonthClick(AIndex: Integer);
    procedure HandleYearClick(AIndex: Integer);
    procedure HandleTodayClick;
    procedure HandleClearClick;
    procedure HandleApplyClick;
    procedure StepHour(ADelta: Integer);
    procedure StepMinute(ADelta: Integer);

    procedure DrawHeader(AGraphics: TGPGraphics);
    procedure DrawDaysView(AGraphics: TGPGraphics);
    procedure DrawMonthsView(AGraphics: TGPGraphics);
    procedure DrawYearsView(AGraphics: TGPGraphics);
    procedure DrawTimeBar(AGraphics: TGPGraphics);
    procedure DrawFooter(AGraphics: TGPGraphics);

    procedure WMActivate(var Message: TWMActivate); message WM_ACTIVATE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor CreatePopup(AOwnerPicker: TFluiDatePicker);
    procedure SyncFromOwner;
    function CalculatePopupHeight: Integer;
  end;

  TFluiDatePicker = class(TCustomControl)
  private
    // Mode & Value
    FMode: TFluiDatePickerMode;
    FAllowNull: Boolean;
    FIsEmpty: Boolean;
    FDate: TDateTime;
    FEndDate: TDateTime;
    FDateFormat: string;
    FDateTimeFormat: string;
    FRangeSeparator: string;
    FMinDate: TDateTime;
    FMaxDate: TDateTime;
    FDisableWeekends: Boolean;
    FFirstDayOfWeek: TFluiFirstDayOfWeek;
    FReadOnly: Boolean;

    // Trigger Appearance
    FRounding: Integer;
    FBorderWidth: Single;
    FBorderColor: TColor;
    FFocusedColor: TColor;
    FHoverColor: TColor;
    FBackgroundColor: TColor;
    FPlaceholder: string;
    FPlaceholderColor: TColor;
    FIconPosition: TFluiCalendarIconPosition;
    FIconColor: TColor;
    FShowIcon: Boolean;

    // Label & Helper Text
    FLabelCaption: string;
    FLabelFont: TFont;
    FLabelSpacing: Integer;
    FHelperText: string;
    FEnabledHelperText: Boolean;
    FHelperTextFont: TFont;
    FHelperTextAlignment: TAlignment;

    // Popup Appearance
    FPopupRounding: Integer;
    FPopupBackgroundColor: TColor;
    FPopupBorderColor: TColor;
    FAccentColor: TColor;
    FAccentTextColor: TColor;
    FRangeFillColor: TColor;
    FTodayRingColor: TColor;
    FHoverDayColor: TColor;
    FHeaderTextColor: TColor;
    FWeekdayTextColor: TColor;
    FOutsideMonthTextColor: TColor;
    FDisabledDayTextColor: TColor;

    // Runtime state
    FPopup: TFluiDatePickerPopup;
    FPopupOpen: Boolean;
    FIsHovered: Boolean;
    FIsClearHovered: Boolean;
    FIsFocused: Boolean;
    FLastCloseTick: DWORD;

    // Events
    FOnChange: TNotifyEvent;
    FOnRangeChange: TFluiRangeChangeEvent;
    FOnPopupOpen: TNotifyEvent;
    FOnPopupClose: TNotifyEvent;
    FOnDateDisabled: TFluiDateDisabledEvent;

    // Property Setters
    procedure SetMode(const Value: TFluiDatePickerMode);
    procedure SetAllowNull(const Value: Boolean);
    procedure SetIsEmpty(const Value: Boolean);
    procedure SetDate(const Value: TDateTime);
    procedure SetEndDate(const Value: TDateTime);
    procedure SetDateFormat(const Value: string);
    procedure SetDateTimeFormat(const Value: string);
    procedure SetRangeSeparator(const Value: string);
    procedure SetMinDate(const Value: TDateTime);
    procedure SetMaxDate(const Value: TDateTime);
    procedure SetDisableWeekends(const Value: Boolean);
    procedure SetFirstDayOfWeek(const Value: TFluiFirstDayOfWeek);
    procedure SetReadOnly(const Value: Boolean);

    procedure SetRounding(const Value: Integer);
    procedure SetBorderWidth(const Value: Single);
    procedure SetBorderColor(const Value: TColor);
    procedure SetFocusedColor(const Value: TColor);
    procedure SetHoverColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetPlaceholder(const Value: string);
    procedure SetPlaceholderColor(const Value: TColor);
    procedure SetIconPosition(const Value: TFluiCalendarIconPosition);
    procedure SetIconColor(const Value: TColor);
    procedure SetShowIcon(const Value: Boolean);

    procedure SetLabelCaption(const Value: string);
    procedure SetLabelFont(const Value: TFont);
    procedure SetLabelSpacing(const Value: Integer);
    procedure SetHelperText(const Value: string);
    procedure SetEnabledHelperText(const Value: Boolean);
    procedure SetHelperTextFont(const Value: TFont);
    procedure SetHelperTextAlignment(const Value: TAlignment);

    procedure SetPopupRounding(const Value: Integer);
    procedure SetPopupBackgroundColor(const Value: TColor);
    procedure SetPopupBorderColor(const Value: TColor);
    procedure SetAccentColor(const Value: TColor);
    procedure SetAccentTextColor(const Value: TColor);
    procedure SetRangeFillColor(const Value: TColor);
    procedure SetTodayRingColor(const Value: TColor);
    procedure SetHoverDayColor(const Value: TColor);
    procedure SetHeaderTextColor(const Value: TColor);
    procedure SetWeekdayTextColor(const Value: TColor);
    procedure SetOutsideMonthTextColor(const Value: TColor);
    procedure SetDisabledDayTextColor(const Value: TColor);

    procedure SubFontChanged(Sender: TObject);
    function GetLabelAreaHeight: Integer;
    function GetHelperAreaHeight: Integer;
    function GetInputBoxRect: TRect;
    function GetClearButtonRect: TRect;
    function GetCalendarIconRect: TRect;
    function HasClearButton: Boolean;
    function GetParentBgColor: TColor;

    procedure CommitSingleDate(ADate: TDateTime);
    procedure CommitRange(AStartDate, AEndDate: TDateTime);
    procedure CommitDateTime(ADateTime: TDateTime);
    procedure DoChange;
    procedure DoRangeChange;

    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
  protected
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Clear;
    procedure OpenPopup;
    procedure ClosePopup(ARestoreFocus: Boolean = False);
    function IsPopupOpen: Boolean;
    function IsDateDisabled(ADate: TDateTime): Boolean;
    function FormattedText: string;
  published
    // Behavior & Value
    property Mode: TFluiDatePickerMode read FMode write SetMode default dpmSingle;
    property AllowNull: Boolean read FAllowNull write SetAllowNull default True;
    property IsEmpty: Boolean read FIsEmpty write SetIsEmpty default True;
    property Date: TDateTime read FDate write SetDate;
    property EndDate: TDateTime read FEndDate write SetEndDate;
    property DateFormat: string read FDateFormat write SetDateFormat;
    property DateTimeFormat: string read FDateTimeFormat write SetDateTimeFormat;
    property RangeSeparator: string read FRangeSeparator write SetRangeSeparator;
    property MinDate: TDateTime read FMinDate write SetMinDate;
    property MaxDate: TDateTime read FMaxDate write SetMaxDate;
    property DisableWeekends: Boolean read FDisableWeekends write SetDisableWeekends default False;
    property FirstDayOfWeek: TFluiFirstDayOfWeek read FFirstDayOfWeek write SetFirstDayOfWeek default fdwSunday;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;

    // Trigger Styling
    property Rounding: Integer read FRounding write SetRounding default 8;
    property BorderWidth: Single read FBorderWidth write SetBorderWidth;
    property BorderColor: TColor read FBorderColor write SetBorderColor default $00E7E4E4;
    property FocusedColor: TColor read FFocusedColor write SetFocusedColor default $001B1818;
    property HoverColor: TColor read FHoverColor write SetHoverColor default $00FAFAFA;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default clWhite;
    property Placeholder: string read FPlaceholder write SetPlaceholder;
    property PlaceholderColor: TColor read FPlaceholderColor write SetPlaceholderColor default $007A7171;
    property IconPosition: TFluiCalendarIconPosition read FIconPosition write SetIconPosition default cipLeft;
    property IconColor: TColor read FIconColor write SetIconColor default $007A7171;
    property ShowIcon: Boolean read FShowIcon write SetShowIcon default True;

    // Label & Helper
    property LabelCaption: string read FLabelCaption write SetLabelCaption;
    property LabelFont: TFont read FLabelFont write SetLabelFont;
    property LabelSpacing: Integer read FLabelSpacing write SetLabelSpacing default 4;
    property HelperText: string read FHelperText write SetHelperText;
    property EnabledHelperText: Boolean read FEnabledHelperText write SetEnabledHelperText default False;
    property HelperTextFont: TFont read FHelperTextFont write SetHelperTextFont;
    property HelperTextAlignment: TAlignment read FHelperTextAlignment write SetHelperTextAlignment default taLeftJustify;

    // Popup Styling
    property PopupRounding: Integer read FPopupRounding write SetPopupRounding default 12;
    property PopupBackgroundColor: TColor read FPopupBackgroundColor write SetPopupBackgroundColor default clWhite;
    property PopupBorderColor: TColor read FPopupBorderColor write SetPopupBorderColor default $00E7E4E4;
    property AccentColor: TColor read FAccentColor write SetAccentColor default $001B1818;
    property AccentTextColor: TColor read FAccentTextColor write SetAccentTextColor default clWhite;
    property RangeFillColor: TColor read FRangeFillColor write SetRangeFillColor default $00F5F4F4;
    property TodayRingColor: TColor read FTodayRingColor write SetTodayRingColor default $00EB6325;
    property HoverDayColor: TColor read FHoverDayColor write SetHoverDayColor default $00F5F4F4;
    property HeaderTextColor: TColor read FHeaderTextColor write SetHeaderTextColor default $001B1818;
    property WeekdayTextColor: TColor read FWeekdayTextColor write SetWeekdayTextColor default $007A7171;
    property OutsideMonthTextColor: TColor read FOutsideMonthTextColor write SetOutsideMonthTextColor default $00AAA1A1;
    property DisabledDayTextColor: TColor read FDisabledDayTextColor write SetDisabledDayTextColor default $00D8D4D4;

    // Events
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnRangeChange: TFluiRangeChangeEvent read FOnRangeChange write FOnRangeChange;
    property OnPopupOpen: TNotifyEvent read FOnPopupOpen write FOnPopupOpen;
    property OnPopupClose: TNotifyEvent read FOnPopupClose write FOnPopupClose;
    property OnDateDisabled: TFluiDateDisabledEvent read FOnDateDisabled write FOnDateDisabled;

    // Standard VCL Properties
    property Align;
    property Anchors;
    property Color;
    property Constraints;
    property Enabled;
    property Font;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnClick;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
  end;

procedure Register;

implementation

const
  // FLUI Zinc & Accent palette (TColor = $00BBGGRR)
  FLUI_ZINC_900 = TColor($001B1818); // #18181B
  FLUI_ZINC_500 = TColor($007A7171); // #71717A
  FLUI_ZINC_400 = TColor($00AAA1A1); // #A1A1AA
  FLUI_ZINC_300 = TColor($00D8D4D4); // #D4D4D8
  FLUI_ZINC_200 = TColor($00E7E4E4); // #E4E4E7
  FLUI_ZINC_100 = TColor($00F5F4F4); // #F4F4F5
  FLUI_ZINC_50  = TColor($00FAFAFA); // #FAFAFA
  FLUI_BLUE_600 = TColor($00EB6325); // #2563EB

  POPUP_WIDTH       = 296;
  POPUP_PADDING     = 14;
  POPUP_HEADER_H    = 44;
  POPUP_WEEKDAY_H   = 26;
  POPUP_DAYS_GRID_H = 204; // 6 rows * 34px
  POPUP_TIME_H      = 48;
  POPUP_FOOTER_H    = 46;

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiDatePicker]);
end;

{ GDI+ Helpers }

function ColorToGP(AColor: TColor; AAlpha: Byte = 255): TGPColor;
var
  LRGB: LongInt;
begin
  LRGB := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LRGB), GetGValue(LRGB), GetBValue(LRGB));
end;

function MakeGPFontStyle(AStyles: TFontStyles): Integer;
begin
  Result := FontStyleRegular;
  if fsBold in AStyles then
    Result := Result or FontStyleBold;
  if fsItalic in AStyles then
    Result := Result or FontStyleItalic;
  if fsUnderline in AStyles then
    Result := Result or FontStyleUnderline;
  if fsStrikeOut in AStyles then
    Result := Result or FontStyleStrikeout;
end;

procedure AddRoundedRectToPath(APath: TGPGraphicsPath; const ARect: TGPRectF; ARadius: Single);
var
  LMaxR: Single;
  LDiam: Single;
begin
  if (ARect.Width <= 0) or (ARect.Height <= 0) then
    Exit;

  LMaxR := Min(ARect.Width, ARect.Height) * 0.5;
  if ARadius > LMaxR then
    ARadius := LMaxR;

  if ARadius <= 0.5 then
  begin
    APath.AddRectangle(ARect);
    Exit;
  end;

  LDiam := ARadius * 2.0;
  APath.AddArc(ARect.X, ARect.Y, LDiam, LDiam, 180, 90);
  APath.AddArc(ARect.X + ARect.Width - LDiam, ARect.Y, LDiam, LDiam, 270, 90);
  APath.AddArc(ARect.X + ARect.Width - LDiam, ARect.Y + ARect.Height - LDiam, LDiam, LDiam, 0, 90);
  APath.AddArc(ARect.X, ARect.Y + ARect.Height - LDiam, LDiam, LDiam, 90, 90);
  APath.CloseFigure;
end;

procedure FillRoundedRect(AGraphics: TGPGraphics; const ARect: TGPRectF; ARadius: Single; AColor: TGPColor);
var
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
begin
  LPath := TGPGraphicsPath.Create;
  try
    AddRoundedRectToPath(LPath, ARect, ARadius);
    LBrush := TGPSolidBrush.Create(AColor);
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
  finally
    LPath.Free;
  end;
end;

procedure DrawRoundedRect(AGraphics: TGPGraphics; const ARect: TGPRectF; ARadius: Single; AColor: TGPColor; AWidth: Single);
var
  LPath: TGPGraphicsPath;
  LPen: TGPPen;
begin
  LPath := TGPGraphicsPath.Create;
  try
    AddRoundedRectToPath(LPath, ARect, ARadius);
    LPen := TGPPen.Create(AColor, AWidth);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;
end;

procedure DrawGPText(AGraphics: TGPGraphics; const AText: string; const ARect: TGPRectF;
  const AFontName: string; AFontSizePt: Single; AFontStyle: Integer; AColor: TGPColor;
  AHAlign: TStringAlignment; AVAlign: TStringAlignment; AEllipsis: Boolean = False);
var
  LFamily: TGPFontFamily;
  LFont: TGPFont;
  LFormat: TGPStringFormat;
  LBrush: TGPSolidBrush;
begin
  if AText = '' then
    Exit;

  LFamily := TGPFontFamily.Create(AFontName);
  try
    if LFamily.GetLastStatus <> Ok then
    begin
      LFamily.Free;
      LFamily := TGPFontFamily.Create('Segoe UI');
      if LFamily.GetLastStatus <> Ok then
      begin
        LFamily.Free;
        LFamily := TGPFontFamily.GenericSansSerif;
      end;
    end;

    LFont := TGPFont.Create(LFamily, AFontSizePt, AFontStyle, UnitPoint);
    try
      LFormat := TGPStringFormat.Create;
      try
        LFormat.SetAlignment(AHAlign);
        LFormat.SetLineAlignment(AVAlign);
        LFormat.SetFormatFlags(StringFormatFlagsNoWrap);
        if AEllipsis then
          LFormat.SetTrimming(StringTrimmingEllipsisCharacter);

        LBrush := TGPSolidBrush.Create(AColor);
        try
          AGraphics.DrawString(AText, Length(AText), LFont, ARect, LFormat, LBrush);
        finally
          LBrush.Free;
        end;
      finally
        LFormat.Free;
      end;
    finally
      LFont.Free;
    end;
  finally
    LFamily.Free;
  end;
end;

procedure DrawVectorCalendarIcon(AGraphics: TGPGraphics; const ARect: TRect; AColor: TGPColor);
var
  LCx, LCy: Single;
  LS: Single;
  LBox: TGPRectF;
  LPen: TGPPen;
  LBrush: TGPSolidBrush;
  LPath: TGPGraphicsPath;
  LDotSize: Single;
begin
  LCx := (ARect.Left + ARect.Right) * 0.5;
  LCy := (ARect.Top + ARect.Bottom) * 0.5;
  LS := Min(ARect.Right - ARect.Left, ARect.Bottom - ARect.Top);
  if LS > 16 then
    LS := 16;

  LBox := MakeRect(LCx - LS * 0.5, LCy - LS * 0.42, LS, LS * 0.88);
  LPen := TGPPen.Create(AColor, 1.4);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    LPen.SetLineJoin(LineJoinRound);

    // Outer calendar rounded frame
    LPath := TGPGraphicsPath.Create;
    try
      AddRoundedRectToPath(LPath, LBox, 2.5);
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPath.Free;
    end;

    // Header separator line
    AGraphics.DrawLine(LPen, LBox.X + 0.5, LBox.Y + LBox.Height * 0.34,
      LBox.X + LBox.Width - 0.5, LBox.Y + LBox.Height * 0.34);

    // Two top binding rings
    AGraphics.DrawLine(LPen, LBox.X + LBox.Width * 0.30, LBox.Y - 2.2,
      LBox.X + LBox.Width * 0.30, LBox.Y + 1.4);
    AGraphics.DrawLine(LPen, LBox.X + LBox.Width * 0.70, LBox.Y - 2.2,
      LBox.X + LBox.Width * 0.70, LBox.Y + 1.4);
  finally
    LPen.Free;
  end;

  // Subtle day dots inside
  LDotSize := 1.8;
  LBrush := TGPSolidBrush.Create(AColor);
  try
    AGraphics.FillEllipse(LBrush, LBox.X + LBox.Width * 0.25 - LDotSize * 0.5,
      LBox.Y + LBox.Height * 0.62 - LDotSize * 0.5, LDotSize, LDotSize);
    AGraphics.FillEllipse(LBrush, LBox.X + LBox.Width * 0.50 - LDotSize * 0.5,
      LBox.Y + LBox.Height * 0.62 - LDotSize * 0.5, LDotSize, LDotSize);
    AGraphics.FillEllipse(LBrush, LBox.X + LBox.Width * 0.75 - LDotSize * 0.5,
      LBox.Y + LBox.Height * 0.62 - LDotSize * 0.5, LDotSize, LDotSize);
  finally
    LBrush.Free;
  end;
end;

procedure DrawVectorClockIcon(AGraphics: TGPGraphics; const ARect: TRect; AColor: TGPColor);
var
  LCx, LCy, LR: Single;
  LPen: TGPPen;
begin
  LCx := (ARect.Left + ARect.Right) * 0.5;
  LCy := (ARect.Top + ARect.Bottom) * 0.5;
  LR := Min(ARect.Right - ARect.Left, ARect.Bottom - ARect.Top) * 0.44;
  if LR > 7.5 then
    LR := 7.5;

  LPen := TGPPen.Create(AColor, 1.4);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    LPen.SetLineJoin(LineJoinRound);
    AGraphics.DrawEllipse(LPen, LCx - LR, LCy - LR, LR * 2, LR * 2);
    AGraphics.DrawLine(LPen, LCx, LCy - LR * 0.52, LCx, LCy);
    AGraphics.DrawLine(LPen, LCx, LCy, LCx + LR * 0.45, LCy + LR * 0.25);
  finally
    LPen.Free;
  end;
end;

procedure DrawVectorClearIcon(AGraphics: TGPGraphics; const ARect: TRect; AColor: TGPColor);
var
  LCx, LCy, LR: Single;
  LPen: TGPPen;
begin
  LCx := (ARect.Left + ARect.Right) * 0.5;
  LCy := (ARect.Top + ARect.Bottom) * 0.5;
  LR := 3.6;

  LPen := TGPPen.Create(AColor, 1.5);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    AGraphics.DrawLine(LPen, LCx - LR, LCy - LR, LCx + LR, LCy + LR);
    AGraphics.DrawLine(LPen, LCx + LR, LCy - LR, LCx - LR, LCy + LR);
  finally
    LPen.Free;
  end;
end;

procedure DrawVectorChevron(AGraphics: TGPGraphics; const ARect: TRect; APointRight: Boolean; AColor: TGPColor);
var
  LCx, LCy: Single;
  LPen: TGPPen;
  LDir: Single;
begin
  LCx := (ARect.Left + ARect.Right) * 0.5;
  LCy := (ARect.Top + ARect.Bottom) * 0.5;
  if APointRight then
    LDir := 1.0
  else
    LDir := -1.0;

  LPen := TGPPen.Create(AColor, 1.6);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    LPen.SetLineJoin(LineJoinRound);
    AGraphics.DrawLine(LPen, LCx - LDir * 2.2, LCy - 4.2, LCx + LDir * 2.2, LCy);
    AGraphics.DrawLine(LPen, LCx + LDir * 2.2, LCy, LCx - LDir * 2.2, LCy + 4.2);
  finally
    LPen.Free;
  end;
end;

procedure DrawVectorPlusMinus(AGraphics: TGPGraphics; const ARect: TRect; AIsPlus: Boolean; AColor: TGPColor);
var
  LCx, LCy, LR: Single;
  LPen: TGPPen;
begin
  LCx := (ARect.Left + ARect.Right) * 0.5;
  LCy := (ARect.Top + ARect.Bottom) * 0.5;
  LR := 3.4;

  LPen := TGPPen.Create(AColor, 1.5);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    AGraphics.DrawLine(LPen, LCx - LR, LCy, LCx + LR, LCy);
    if AIsPlus then
      AGraphics.DrawLine(LPen, LCx, LCy - LR, LCx, LCy + LR);
  finally
    LPen.Free;
  end;
end;

function TitleCaseFirst(const AText: string): string;
begin
  if AText = '' then
    Result := ''
  else
    Result := AnsiUpperCase(Copy(AText, 1, 1)) + AnsiLowerCase(Copy(AText, 2, MaxInt));
end;

function RectToGPF(const ARect: TRect): TGPRectF;
begin
  Result := MakeRect(Single(ARect.Left), Single(ARect.Top),
    Single(ARect.Right - ARect.Left), Single(ARect.Bottom - ARect.Top));
end;

{ TFluiDatePickerPopup }

constructor TFluiDatePickerPopup.CreatePopup(AOwnerPicker: TFluiDatePicker);
begin
  inherited CreateNew(nil);
  FOwnerPicker := AOwnerPicker;
  BorderStyle := bsNone;
  FormStyle := fsNormal;
  DoubleBuffered := True;
  KeyPreview := True;
  Position := poDesigned;
  Width := POPUP_WIDTH;
  Height := CalculatePopupHeight;
  FView := cvDays;
  FHoverKind := phkNone;
  FHoverIndex := -1;
  SyncFromOwner;
end;

procedure TFluiDatePickerPopup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP;
  Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST or WS_EX_TOOLWINDOW;
  if Win32MajorVersion >= 6 then
    Params.WindowClass.Style := Params.WindowClass.Style or CS_DROPSHADOW;
end;

procedure TFluiDatePickerPopup.UpdateWindowRegion;
var
  LRgn: HRGN;
  LRadius: Integer;
begin
  if not HandleAllocated then
    Exit;

  LRadius := FOwnerPicker.PopupRounding;
  if LRadius < 0 then
    LRadius := 0;

  if LRadius > 0 then
  begin
    LRgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, LRadius * 2, LRadius * 2);
    if SetWindowRgn(Handle, LRgn, True) = 0 then
      DeleteObject(LRgn);
  end
  else
    SetWindowRgn(Handle, 0, True);
end;

procedure TFluiDatePickerPopup.Resize;
begin
  inherited Resize;
  ComputeLayout;
  UpdateWindowRegion;
end;

function TFluiDatePickerPopup.CalculatePopupHeight: Integer;
begin
  Result := POPUP_PADDING + POPUP_HEADER_H + POPUP_WEEKDAY_H + POPUP_DAYS_GRID_H + POPUP_FOOTER_H + 6;
  if FOwnerPicker.Mode = dpmDateTime then
    Inc(Result, POPUP_TIME_H);
end;

procedure TFluiDatePickerPopup.SyncFromOwner;
var
  LBaseDate: TDateTime;
  LY, LM, LD: Word;
  LH, LN, LS, LMS: Word;
begin
  FView := cvDays;
  FHoverKind := phkNone;
  FHoverIndex := -1;
  FRangeSelecting := False;
  FRangeAnchor := 0;

  FPendingEmpty := FOwnerPicker.IsEmpty;
  if FPendingEmpty then
  begin
    LBaseDate := System.SysUtils.Date;
    FPendingDate := LBaseDate;
    FPendingEndDate := LBaseDate;
    DecodeTime(Now, LH, LN, LS, LMS);
    FPendingHour := LH;
    FPendingMinute := LN;
  end
  else
  begin
    FPendingDate := DateOf(FOwnerPicker.Date);
    if FOwnerPicker.Mode = dpmRange then
      FPendingEndDate := DateOf(FOwnerPicker.EndDate)
    else
      FPendingEndDate := FPendingDate;
    LBaseDate := FPendingDate;
    DecodeTime(FOwnerPicker.Date, LH, LN, LS, LMS);
    FPendingHour := LH;
    FPendingMinute := LN;
  end;

  DecodeDate(LBaseDate, LY, LM, LD);
  FViewYear := LY;
  FViewMonth := LM;
  FDecadeStart := (LY div 12) * 12;

  Height := CalculatePopupHeight;
  Width := POPUP_WIDTH;
  BuildDaysMatrix;
  ComputeLayout;
end;

procedure TFluiDatePickerPopup.BuildDaysMatrix;
var
  LFirstOfMonth: TDateTime;
  LDow: Integer;
  LOffset: Integer;
  LStartDay: TDateTime;
  I: Integer;
begin
  LFirstOfMonth := EncodeDate(FViewYear, FViewMonth, 1);
  LDow := DayOfWeek(LFirstOfMonth); // 1 = Sun .. 7 = Sat
  if FOwnerPicker.FirstDayOfWeek = fdwSunday then
    LOffset := LDow - 1
  else
    LOffset := (LDow + 5) mod 7;

  LStartDay := LFirstOfMonth - LOffset;
  for I := 0 to 41 do
    FDaysCells[I] := LStartDay + I;
end;

procedure TFluiDatePickerPopup.ComputeLayout;
var
  LInnerLeft: Integer;
  LInnerRight: Integer;
  LY: Integer;
  LBtnW: Integer;
  LRightX: Integer;
  LTimeTop: Integer;
  LTimeMidY: Integer;
  LStepH: Integer;
begin
  LInnerLeft := POPUP_PADDING;
  LInnerRight := Width - POPUP_PADDING;

  // Header
  LY := POPUP_PADDING;
  FPrevBtnRect := Rect(LInnerLeft, LY + 6, LInnerLeft + 30, LY + 36);
  FNextBtnRect := Rect(LInnerRight - 30, LY + 6, LInnerRight, LY + 36);
  FTitleBtnRect := Rect(FPrevBtnRect.Right + 8, LY + 6, FNextBtnRect.Left - 8, LY + 36);

  Inc(LY, POPUP_HEADER_H);

  // Days / Months / Years Grid area
  if FView = cvDays then
  begin
    Inc(LY, POPUP_WEEKDAY_H);
    FGridRect := Rect(LInnerLeft, LY, LInnerRight, LY + POPUP_DAYS_GRID_H);
    Inc(LY, POPUP_DAYS_GRID_H);
  end
  else
  begin
    FGridRect := Rect(LInnerLeft, LY + 4, LInnerRight, LY + POPUP_WEEKDAY_H + POPUP_DAYS_GRID_H - 4);
    Inc(LY, POPUP_WEEKDAY_H + POPUP_DAYS_GRID_H);
  end;

  // Time bar (only dpmDateTime)
  if FOwnerPicker.Mode = dpmDateTime then
  begin
    LTimeTop := LY + 2;
    FTimeBarRect := Rect(LInnerLeft, LTimeTop, LInnerRight, LTimeTop + POPUP_TIME_H - 4);
    LTimeMidY := (FTimeBarRect.Top + FTimeBarRect.Bottom) div 2;
    LStepH := 28;

    // Right-aligned [ - ][ HH ][ + ] : [ - ][ MM ][ + ]
    LRightX := LInnerRight;
    FMinIncRect := Rect(LRightX - 24, LTimeMidY - LStepH div 2, LRightX, LTimeMidY + LStepH div 2);
    Dec(LRightX, 26);
    FMinValRect := Rect(LRightX - 30, LTimeMidY - LStepH div 2, LRightX, LTimeMidY + LStepH div 2);
    Dec(LRightX, 32);
    FMinDecRect := Rect(LRightX - 24, LTimeMidY - LStepH div 2, LRightX, LTimeMidY + LStepH div 2);
    Dec(LRightX, 36); // space for ":"

    FHourIncRect := Rect(LRightX - 24, LTimeMidY - LStepH div 2, LRightX, LTimeMidY + LStepH div 2);
    Dec(LRightX, 26);
    FHourValRect := Rect(LRightX - 30, LTimeMidY - LStepH div 2, LRightX, LTimeMidY + LStepH div 2);
    Dec(LRightX, 32);
    FHourDecRect := Rect(LRightX - 24, LTimeMidY - LStepH div 2, LRightX, LTimeMidY + LStepH div 2);

    Inc(LY, POPUP_TIME_H);
  end
  else
  begin
    FTimeBarRect := Rect(0, 0, 0, 0);
    FHourDecRect := Rect(0, 0, 0, 0);
    FHourValRect := Rect(0, 0, 0, 0);
    FHourIncRect := Rect(0, 0, 0, 0);
    FMinDecRect := Rect(0, 0, 0, 0);
    FMinValRect := Rect(0, 0, 0, 0);
    FMinIncRect := Rect(0, 0, 0, 0);
  end;

  // Footer
  FFooterRect := Rect(LInnerLeft, LY + 2, LInnerRight, Height - 6);
  LBtnW := 62;
  FTodayBtnRect := Rect(LInnerLeft, FFooterRect.Top + 7, LInnerLeft + LBtnW, FFooterRect.Bottom - 5);

  if FOwnerPicker.AllowNull then
    FClearBtnRect := Rect(FTodayBtnRect.Right + 8, FFooterRect.Top + 7,
      FTodayBtnRect.Right + 8 + LBtnW, FFooterRect.Bottom - 5)
  else
    FClearBtnRect := Rect(0, 0, 0, 0);

  if FOwnerPicker.Mode = dpmDateTime then
    FApplyBtnRect := Rect(LInnerRight - 78, FFooterRect.Top + 7, LInnerRight, FFooterRect.Bottom - 5)
  else
    FApplyBtnRect := Rect(0, 0, 0, 0);
end;

function TFluiDatePickerPopup.GetDayCellRect(AIndex: Integer): TRect;
var
  LCol, LRow: Integer;
  LCellW, LCellH: Single;
  LX1, LX2, LY1, LY2: Integer;
begin
  LCol := AIndex mod 7;
  LRow := AIndex div 7;
  LCellW := (FGridRect.Right - FGridRect.Left) / 7.0;
  LCellH := (FGridRect.Bottom - FGridRect.Top) / 6.0;
  LX1 := FGridRect.Left + Round(LCol * LCellW);
  LX2 := FGridRect.Left + Round((LCol + 1) * LCellW);
  LY1 := FGridRect.Top + Round(LRow * LCellH);
  LY2 := FGridRect.Top + Round((LRow + 1) * LCellH);
  Result := Rect(LX1, LY1, LX2, LY2);
end;

function TFluiDatePickerPopup.GetMonthYearCellRect(AIndex: Integer): TRect;
var
  LCol, LRow: Integer;
  LCellW, LCellH: Single;
  LX1, LX2, LY1, LY2: Integer;
begin
  LCol := AIndex mod 3;
  LRow := AIndex div 3;
  LCellW := (FGridRect.Right - FGridRect.Left) / 3.0;
  LCellH := (FGridRect.Bottom - FGridRect.Top) / 4.0;
  LX1 := FGridRect.Left + Round(LCol * LCellW) + 4;
  LX2 := FGridRect.Left + Round((LCol + 1) * LCellW) - 4;
  LY1 := FGridRect.Top + Round(LRow * LCellH) + 6;
  LY2 := FGridRect.Top + Round((LRow + 1) * LCellH) - 6;
  Result := Rect(LX1, LY1, LX2, LY2);
end;

function TFluiDatePickerPopup.HitTest(X, Y: Integer; out AIndex: Integer): TFluiPopupHitKind;
var
  LPt: TPoint;
  I: Integer;
begin
  AIndex := -1;
  LPt := Point(X, Y);

  if PtInRect(FPrevBtnRect, LPt) then
    Exit(phkPrevBtn);
  if PtInRect(FNextBtnRect, LPt) then
    Exit(phkNextBtn);
  if PtInRect(FTitleBtnRect, LPt) then
    Exit(phkTitleBtn);

  if PtInRect(FGridRect, LPt) then
  begin
    if FView = cvDays then
    begin
      for I := 0 to 41 do
      begin
        if PtInRect(GetDayCellRect(I), LPt) then
        begin
          AIndex := I;
          Exit(phkDayCell);
        end;
      end;
    end
    else if FView = cvMonths then
    begin
      for I := 0 to 11 do
      begin
        if PtInRect(GetMonthYearCellRect(I), LPt) then
        begin
          AIndex := I;
          Exit(phkMonthCell);
        end;
      end;
    end
    else if FView = cvYears then
    begin
      for I := 0 to 11 do
      begin
        if PtInRect(GetMonthYearCellRect(I), LPt) then
        begin
          AIndex := I;
          Exit(phkYearCell);
        end;
      end;
    end;
  end;

  if FOwnerPicker.Mode = dpmDateTime then
  begin
    if PtInRect(FHourDecRect, LPt) then
      Exit(phkHourDec);
    if PtInRect(FHourIncRect, LPt) then
      Exit(phkHourInc);
    if PtInRect(FHourValRect, LPt) then
      Exit(phkHourVal);
    if PtInRect(FMinDecRect, LPt) then
      Exit(phkMinDec);
    if PtInRect(FMinIncRect, LPt) then
      Exit(phkMinInc);
    if PtInRect(FMinValRect, LPt) then
      Exit(phkMinVal);
  end;

  if PtInRect(FTodayBtnRect, LPt) then
    Exit(phkTodayBtn);
  if FOwnerPicker.AllowNull and PtInRect(FClearBtnRect, LPt) then
    Exit(phkClearBtn);
  if (FOwnerPicker.Mode = dpmDateTime) and PtInRect(FApplyBtnRect, LPt) then
    Exit(phkApplyBtn);

  Result := phkNone;
end;

procedure TFluiDatePickerPopup.NavigatePrev;
begin
  case FView of
    cvDays:
      begin
        if FViewMonth = 1 then
        begin
          if FViewYear > 1 then
          begin
            Dec(FViewYear);
            FViewMonth := 12;
          end;
        end
        else
          Dec(FViewMonth);
        BuildDaysMatrix;
      end;
    cvMonths:
      if FViewYear > 1 then
        Dec(FViewYear);
    cvYears:
      if FDecadeStart > 12 then
        Dec(FDecadeStart, 12);
  end;
  Invalidate;
end;

procedure TFluiDatePickerPopup.NavigateNext;
begin
  case FView of
    cvDays:
      begin
        if FViewMonth = 12 then
        begin
          if FViewYear < 9999 then
          begin
            Inc(FViewYear);
            FViewMonth := 1;
          end;
        end
        else
          Inc(FViewMonth);
        BuildDaysMatrix;
      end;
    cvMonths:
      if FViewYear < 9999 then
        Inc(FViewYear);
    cvYears:
      if FDecadeStart < 9980 then
        Inc(FDecadeStart, 12);
  end;
  Invalidate;
end;

procedure TFluiDatePickerPopup.CycleTitleView;
begin
  case FView of
    cvDays:
      FView := cvMonths;
    cvMonths:
      begin
        FDecadeStart := (FViewYear div 12) * 12;
        FView := cvYears;
      end;
    cvYears:
      begin
        FView := cvDays;
        BuildDaysMatrix;
      end;
  end;
  FHoverKind := phkNone;
  FHoverIndex := -1;
  ComputeLayout;
  Invalidate;
end;

procedure TFluiDatePickerPopup.HandleDayClick(AIndex: Integer);
var
  LClicked: TDateTime;
  LStart, LEnd: TDateTime;
  LY, LM, LD: Word;
begin
  if (AIndex < 0) or (AIndex > 41) then
    Exit;

  LClicked := DateOf(FDaysCells[AIndex]);
  if FOwnerPicker.IsDateDisabled(LClicked) then
    Exit;

  case FOwnerPicker.Mode of
    dpmSingle:
      begin
        FOwnerPicker.CommitSingleDate(LClicked);
        FOwnerPicker.ClosePopup(True);
      end;

    dpmRange:
      begin
        if not FRangeSelecting then
        begin
          FRangeAnchor := LClicked;
          FPendingDate := LClicked;
          FPendingEndDate := LClicked;
          FPendingEmpty := False;
          FRangeSelecting := True;
          DecodeDate(LClicked, LY, LM, LD);
          if (LY <> FViewYear) or (LM <> FViewMonth) then
          begin
            FViewYear := LY;
            FViewMonth := LM;
            BuildDaysMatrix;
          end;
          Invalidate;
        end
        else
        begin
          if LClicked < FRangeAnchor then
          begin
            LStart := LClicked;
            LEnd := FRangeAnchor;
          end
          else
          begin
            LStart := FRangeAnchor;
            LEnd := LClicked;
          end;
          FRangeSelecting := False;
          FOwnerPicker.CommitRange(LStart, LEnd);
          FOwnerPicker.ClosePopup(True);
        end;
      end;

    dpmDateTime:
      begin
        FPendingDate := LClicked;
        FPendingEndDate := LClicked;
        FPendingEmpty := False;
        DecodeDate(LClicked, LY, LM, LD);
        if (LY <> FViewYear) or (LM <> FViewMonth) then
        begin
          FViewYear := LY;
          FViewMonth := LM;
          BuildDaysMatrix;
        end;
        Invalidate;
      end;
  end;
end;

procedure TFluiDatePickerPopup.HandleMonthClick(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > 11) then
    Exit;

  FViewMonth := Word(AIndex + 1);
  FView := cvDays;
  FHoverKind := phkNone;
  FHoverIndex := -1;
  BuildDaysMatrix;
  ComputeLayout;
  Invalidate;
end;

procedure TFluiDatePickerPopup.HandleYearClick(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > 11) then
    Exit;

  FViewYear := Word(FDecadeStart + AIndex);
  FView := cvMonths;
  FHoverKind := phkNone;
  FHoverIndex := -1;
  ComputeLayout;
  Invalidate;
end;

procedure TFluiDatePickerPopup.HandleTodayClick;
var
  LToday: TDateTime;
  LY, LM, LD: Word;
  LH, LN, LS, LMS: Word;
begin
  LToday := System.SysUtils.Date;
  if FOwnerPicker.IsDateDisabled(LToday) then
  begin
    // Still jump calendar view to current month
    DecodeDate(LToday, LY, LM, LD);
    FViewYear := LY;
    FViewMonth := LM;
    FView := cvDays;
    BuildDaysMatrix;
    ComputeLayout;
    Invalidate;
    Exit;
  end;

  case FOwnerPicker.Mode of
    dpmSingle:
      begin
        FOwnerPicker.CommitSingleDate(LToday);
        FOwnerPicker.ClosePopup(True);
      end;
    dpmRange:
      begin
        FRangeSelecting := False;
        FOwnerPicker.CommitRange(LToday, LToday);
        FOwnerPicker.ClosePopup(True);
      end;
    dpmDateTime:
      begin
        DecodeDate(LToday, LY, LM, LD);
        DecodeTime(Now, LH, LN, LS, LMS);
        FViewYear := LY;
        FViewMonth := LM;
        FView := cvDays;
        FPendingDate := LToday;
        FPendingEndDate := LToday;
        FPendingEmpty := False;
        FPendingHour := LH;
        FPendingMinute := LN;
        BuildDaysMatrix;
        ComputeLayout;
        Invalidate;
      end;
  end;
end;

procedure TFluiDatePickerPopup.HandleClearClick;
begin
  if not FOwnerPicker.AllowNull then
    Exit;
  FRangeSelecting := False;
  FOwnerPicker.Clear;
  FOwnerPicker.ClosePopup(True);
end;

procedure TFluiDatePickerPopup.HandleApplyClick;
var
  LFinalDT: TDateTime;
begin
  if FPendingEmpty then
  begin
    if FOwnerPicker.IsDateDisabled(System.SysUtils.Date) then
    begin
      FOwnerPicker.ClosePopup(True);
      Exit;
    end;
    FPendingDate := System.SysUtils.Date;
    FPendingEmpty := False;
  end;

  if FOwnerPicker.IsDateDisabled(FPendingDate) then
    Exit;

  LFinalDT := DateOf(FPendingDate) + EncodeTime(FPendingHour, FPendingMinute, 0, 0);
  FOwnerPicker.CommitDateTime(LFinalDT);
  FOwnerPicker.ClosePopup(True);
end;

procedure TFluiDatePickerPopup.StepHour(ADelta: Integer);
var
  LVal: Integer;
begin
  LVal := (Integer(FPendingHour) + ADelta) mod 24;
  if LVal < 0 then
    Inc(LVal, 24);
  FPendingHour := Word(LVal);
  Invalidate;
end;

procedure TFluiDatePickerPopup.StepMinute(ADelta: Integer);
var
  LVal: Integer;
begin
  LVal := (Integer(FPendingMinute) + ADelta) mod 60;
  if LVal < 0 then
    Inc(LVal, 60);
  FPendingMinute := Word(LVal);
  Invalidate;
end;

procedure TFluiDatePickerPopup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  LKind: TFluiPopupHitKind;
  LIdx: Integer;
  LHand: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  LKind := HitTest(X, Y, LIdx);

  if (LKind <> FHoverKind) or (LIdx <> FHoverIndex) then
  begin
    FHoverKind := LKind;
    FHoverIndex := LIdx;

    LHand := LKind <> phkNone;
    if (LKind = phkDayCell) and (LIdx >= 0) and (LIdx <= 41) then
    begin
      if FOwnerPicker.IsDateDisabled(FDaysCells[LIdx]) then
        LHand := False;
    end;

    if LHand then
      Cursor := crHandPoint
    else
      Cursor := crDefault;

    Invalidate;
  end;
end;

procedure TFluiDatePickerPopup.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LKind: TFluiPopupHitKind;
  LIdx: Integer;
  LMinStep: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;

  LKind := HitTest(X, Y, LIdx);
  if ssShift in Shift then
    LMinStep := 5
  else
    LMinStep := 1;

  case LKind of
    phkPrevBtn:   NavigatePrev;
    phkNextBtn:   NavigateNext;
    phkTitleBtn:  CycleTitleView;
    phkDayCell:   HandleDayClick(LIdx);
    phkMonthCell: HandleMonthClick(LIdx);
    phkYearCell:  HandleYearClick(LIdx);
    phkHourDec:   StepHour(-1);
    phkHourInc:   StepHour(1);
    phkMinDec:    StepMinute(-LMinStep);
    phkMinInc:    StepMinute(LMinStep);
    phkTodayBtn:  HandleTodayClick;
    phkClearBtn:  HandleClearClick;
    phkApplyBtn:  HandleApplyClick;
  end;
end;

procedure TFluiDatePickerPopup.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    FOwnerPicker.ClosePopup(True);
  end
  else if (Key = VK_RETURN) and (FOwnerPicker.Mode = dpmDateTime) then
  begin
    Key := 0;
    HandleApplyClick;
  end
  else if Key = VK_PRIOR then
  begin
    Key := 0;
    NavigatePrev;
  end
  else if Key = VK_NEXT then
  begin
    Key := 0;
    NavigateNext;
  end;
end;

function TFluiDatePickerPopup.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  LClientPt: TPoint;
  LKind: TFluiPopupHitKind;
  LIdx: Integer;
  LStep: Integer;
begin
  Result := True;
  LClientPt := ScreenToClient(MousePos);
  LKind := HitTest(LClientPt.X, LClientPt.Y, LIdx);

  if FOwnerPicker.Mode = dpmDateTime then
  begin
    if LKind in [phkHourDec, phkHourVal, phkHourInc] then
    begin
      if WheelDelta > 0 then
        StepHour(1)
      else
        StepHour(-1);
      Exit;
    end;
    if LKind in [phkMinDec, phkMinVal, phkMinInc] then
    begin
      if ssShift in Shift then
        LStep := 5
      else
        LStep := 1;
      if WheelDelta > 0 then
        StepMinute(LStep)
      else
        StepMinute(-LStep);
      Exit;
    end;
  end;

  if WheelDelta > 0 then
    NavigatePrev
  else
    NavigateNext;
end;

procedure TFluiDatePickerPopup.WMActivate(var Message: TWMActivate);
begin
  inherited;
  if Message.Active = WA_INACTIVE then
  begin
    FOwnerPicker.FLastCloseTick := GetTickCount;
    FOwnerPicker.ClosePopup(False);
  end;
end;

procedure TFluiDatePickerPopup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFluiDatePickerPopup.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if (FHoverKind <> phkNone) or (FHoverIndex <> -1) then
  begin
    FHoverKind := phkNone;
    FHoverIndex := -1;
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluiDatePickerPopup.DrawHeader(AGraphics: TGPGraphics);
var
  LTitle: string;
  LFontName: string;
begin
  LFontName := FOwnerPicker.Font.Name;

  // Prev button
  if FHoverKind = phkPrevBtn then
    FillRoundedRect(AGraphics, RectToGPF(FPrevBtnRect), 7, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FPrevBtnRect), 7, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawVectorChevron(AGraphics, FPrevBtnRect, False, ColorToGP(FOwnerPicker.HeaderTextColor));

  // Next button
  if FHoverKind = phkNextBtn then
    FillRoundedRect(AGraphics, RectToGPF(FNextBtnRect), 7, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FNextBtnRect), 7, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawVectorChevron(AGraphics, FNextBtnRect, True, ColorToGP(FOwnerPicker.HeaderTextColor));

  // Title button
  if FHoverKind = phkTitleBtn then
    FillRoundedRect(AGraphics, RectToGPF(FTitleBtnRect), 7, ColorToGP(FOwnerPicker.HoverDayColor));

  case FView of
    cvDays:
      LTitle := TitleCaseFirst(FormatSettings.LongMonthNames[FViewMonth]) + ' ' + IntToStr(FViewYear);
    cvMonths:
      LTitle := IntToStr(FViewYear);
    cvYears:
      LTitle := IntToStr(FDecadeStart) + ' - ' + IntToStr(FDecadeStart + 11);
  end;

  DrawGPText(AGraphics, LTitle, RectToGPF(FTitleBtnRect), LFontName, 9.5, FontStyleBold,
    ColorToGP(FOwnerPicker.HeaderTextColor), StringAlignmentCenter, StringAlignmentCenter);
end;

procedure TFluiDatePickerPopup.DrawDaysView(AGraphics: TGPGraphics);
var
  I: Integer;
  LDayIdx: Integer;
  LDayName: string;
  LCellW: Single;
  LWkRect: TGPRectF;
  LCellRect: TRect;
  LPillRect: TGPRectF;
  LBandRect: TGPRectF;
  LCellDate: TDateTime;
  LToday: TDateTime;
  LRangeStart, LRangeEnd: TDateTime;
  LHasRange: Boolean;
  LHoverDate: TDateTime;
  LIsOutside: Boolean;
  LIsDisabled: Boolean;
  LIsToday: Boolean;
  LIsSelected: Boolean;
  LIsRangeStart: Boolean;
  LIsRangeEnd: Boolean;
  LIsInRange: Boolean;
  LIsHovered: Boolean;
  LTextColor: TGPColor;
  LFontStyle: Integer;
  LY, LM, LD: Word;
  LFontName: string;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
begin
  LFontName := FOwnerPicker.Font.Name;
  LToday := System.SysUtils.Date;

  // Localized weekday headers
  LCellW := (FGridRect.Right - FGridRect.Left) / 7.0;
  for I := 0 to 6 do
  begin
    if FOwnerPicker.FirstDayOfWeek = fdwSunday then
      LDayIdx := I + 1 // 1=Sun..7=Sat
    else
      LDayIdx := ((I + 1) mod 7) + 1; // Mon=2..Sat=7, Sun=1

    LDayName := TitleCaseFirst(Copy(FormatSettings.ShortDayNames[LDayIdx], 1, 3));
    LWkRect := MakeRect(FGridRect.Left + I * LCellW, FGridRect.Top - POPUP_WEEKDAY_H,
      LCellW, POPUP_WEEKDAY_H);
    DrawGPText(AGraphics, LDayName, LWkRect, LFontName, 8.0, FontStyleBold,
      ColorToGP(FOwnerPicker.WeekdayTextColor), StringAlignmentCenter, StringAlignmentCenter);
  end;

  // Compute active range bounds for highlighting
  LHasRange := False;
  LRangeStart := 0;
  LRangeEnd := 0;
  if FOwnerPicker.Mode = dpmRange then
  begin
    if FRangeSelecting then
    begin
      LHasRange := True;
      LRangeStart := FRangeAnchor;
      LRangeEnd := FRangeAnchor;
      if (FHoverKind = phkDayCell) and (FHoverIndex >= 0) and (FHoverIndex <= 41) then
      begin
        LHoverDate := DateOf(FDaysCells[FHoverIndex]);
        if not FOwnerPicker.IsDateDisabled(LHoverDate) then
        begin
          if LHoverDate < FRangeAnchor then
          begin
            LRangeStart := LHoverDate;
            LRangeEnd := FRangeAnchor;
          end
          else
          begin
            LRangeStart := FRangeAnchor;
            LRangeEnd := LHoverDate;
          end;
        end;
      end;
    end
    else if not FPendingEmpty then
    begin
      LHasRange := True;
      LRangeStart := DateOf(FPendingDate);
      LRangeEnd := DateOf(FPendingEndDate);
      if LRangeEnd < LRangeStart then
      begin
        LHoverDate := LRangeStart;
        LRangeStart := LRangeEnd;
        LRangeEnd := LHoverDate;
      end;
    end;
  end;

  // Draw 42 day cells
  for I := 0 to 41 do
  begin
    LCellDate := DateOf(FDaysCells[I]);
    LCellRect := GetDayCellRect(I);
    DecodeDate(LCellDate, LY, LM, LD);

    LIsOutside := (LY <> FViewYear) or (LM <> FViewMonth);
    LIsDisabled := FOwnerPicker.IsDateDisabled(LCellDate);
    LIsToday := SameDate(LCellDate, LToday);
    LIsHovered := (FHoverKind = phkDayCell) and (FHoverIndex = I) and (not LIsDisabled);

    LIsRangeStart := False;
    LIsRangeEnd := False;
    LIsInRange := False;
    LIsSelected := False;

    if FOwnerPicker.Mode = dpmRange then
    begin
      if LHasRange then
      begin
        LIsRangeStart := SameDate(LCellDate, LRangeStart);
        LIsRangeEnd := SameDate(LCellDate, LRangeEnd);
        LIsInRange := (LCellDate > LRangeStart) and (LCellDate < LRangeEnd);
        LIsSelected := LIsRangeStart or LIsRangeEnd;
      end;
    end
    else if not FPendingEmpty then
      LIsSelected := SameDate(LCellDate, FPendingDate);

    // Draw continuous range band behind start/middle/end
    if LHasRange and (LRangeStart < LRangeEnd) and (LIsInRange or LIsRangeStart or LIsRangeEnd) then
    begin
      LBrush := TGPSolidBrush.Create(ColorToGP(FOwnerPicker.RangeFillColor));
      try
        if LIsInRange then
        begin
          LBandRect := MakeRect(Single(LCellRect.Left), Single(LCellRect.Top + 3),
            Single(LCellRect.Right - LCellRect.Left), Single((LCellRect.Bottom - LCellRect.Top) - 6));
          AGraphics.FillRectangle(LBrush, LBandRect);
        end
        else if LIsRangeStart then
        begin
          LBandRect := MakeRect((LCellRect.Left + LCellRect.Right) * 0.5, LCellRect.Top + 3,
            (LCellRect.Right - LCellRect.Left) * 0.5, (LCellRect.Bottom - LCellRect.Top) - 6);
          AGraphics.FillRectangle(LBrush, LBandRect);
        end
        else if LIsRangeEnd then
        begin
          LBandRect := MakeRect(LCellRect.Left, LCellRect.Top + 3,
            (LCellRect.Right - LCellRect.Left) * 0.5, (LCellRect.Bottom - LCellRect.Top) - 6);
          AGraphics.FillRectangle(LBrush, LBandRect);
        end;
      finally
        LBrush.Free;
      end;
    end;

    // Pill rect inside cell
    LPillRect := MakeRect(Single(LCellRect.Left + 3), Single(LCellRect.Top + 3),
      Single((LCellRect.Right - LCellRect.Left) - 6), Single((LCellRect.Bottom - LCellRect.Top) - 6));

    if LIsSelected and (not LIsDisabled) then
      FillRoundedRect(AGraphics, LPillRect, 7, ColorToGP(FOwnerPicker.AccentColor))
    else if LIsHovered then
      FillRoundedRect(AGraphics, LPillRect, 7, ColorToGP(FOwnerPicker.HoverDayColor));

    // Today ring
    if LIsToday and (not LIsSelected) then
      DrawRoundedRect(AGraphics, LPillRect, 7, ColorToGP(FOwnerPicker.TodayRingColor), 1.4);

    // Determine text color & weight
    LFontStyle := FontStyleRegular;
    if LIsDisabled then
      LTextColor := ColorToGP(FOwnerPicker.DisabledDayTextColor)
    else if LIsSelected then
    begin
      LTextColor := ColorToGP(FOwnerPicker.AccentTextColor);
      LFontStyle := FontStyleBold;
    end
    else if LIsOutside then
      LTextColor := ColorToGP(FOwnerPicker.OutsideMonthTextColor)
    else
    begin
      LTextColor := ColorToGP(FOwnerPicker.HeaderTextColor);
      if LIsToday then
        LFontStyle := FontStyleBold;
    end;

    DrawGPText(AGraphics, IntToStr(LD), LPillRect, LFontName, 8.8, LFontStyle,
      LTextColor, StringAlignmentCenter, StringAlignmentCenter);

    // Subtle strike line for disabled dates
    if LIsDisabled then
    begin
      LPen := TGPPen.Create(ColorToGP(FOwnerPicker.DisabledDayTextColor, 180), 1.0);
      try
        AGraphics.DrawLine(LPen, LPillRect.X + 8, LPillRect.Y + LPillRect.Height * 0.5,
          LPillRect.X + LPillRect.Width - 8, LPillRect.Y + LPillRect.Height * 0.5);
      finally
        LPen.Free;
      end;
    end;
  end;
end;

procedure TFluiDatePickerPopup.DrawMonthsView(AGraphics: TGPGraphics);
var
  I: Integer;
  LCellRect: TRect;
  LPillRect: TGPRectF;
  LMonthName: string;
  LIsSelected: Boolean;
  LIsCurrentMonth: Boolean;
  LIsHovered: Boolean;
  LNowY, LNowM, LNowD: Word;
  LSelY, LSelM, LSelD: Word;
  LTextColor: TGPColor;
  LFontStyle: Integer;
  LFontName: string;
begin
  LFontName := FOwnerPicker.Font.Name;
  DecodeDate(System.SysUtils.Date, LNowY, LNowM, LNowD);
  if not FPendingEmpty then
    DecodeDate(FPendingDate, LSelY, LSelM, LSelD)
  else
  begin
    LSelY := 0;
    LSelM := 0;
  end;

  for I := 0 to 11 do
  begin
    LCellRect := GetMonthYearCellRect(I);
    LPillRect := RectToGPF(LCellRect);
    LMonthName := TitleCaseFirst(FormatSettings.ShortMonthNames[I + 1]);

    LIsSelected := (not FPendingEmpty) and (FViewYear = LSelY) and (Word(I + 1) = LSelM);
    LIsCurrentMonth := (FViewYear = LNowY) and (Word(I + 1) = LNowM);
    LIsHovered := (FHoverKind = phkMonthCell) and (FHoverIndex = I);

    if LIsSelected then
      FillRoundedRect(AGraphics, LPillRect, 8, ColorToGP(FOwnerPicker.AccentColor))
    else if LIsHovered then
      FillRoundedRect(AGraphics, LPillRect, 8, ColorToGP(FOwnerPicker.HoverDayColor));

    if LIsCurrentMonth and (not LIsSelected) then
      DrawRoundedRect(AGraphics, LPillRect, 8, ColorToGP(FOwnerPicker.TodayRingColor), 1.4);

    if LIsSelected then
    begin
      LTextColor := ColorToGP(FOwnerPicker.AccentTextColor);
      LFontStyle := FontStyleBold;
    end
    else
    begin
      LTextColor := ColorToGP(FOwnerPicker.HeaderTextColor);
      if LIsCurrentMonth then
        LFontStyle := FontStyleBold
      else
        LFontStyle := FontStyleRegular;
    end;

    DrawGPText(AGraphics, LMonthName, LPillRect, LFontName, 9.0, LFontStyle,
      LTextColor, StringAlignmentCenter, StringAlignmentCenter);
  end;
end;

procedure TFluiDatePickerPopup.DrawYearsView(AGraphics: TGPGraphics);
var
  I: Integer;
  LYearVal: Word;
  LCellRect: TRect;
  LPillRect: TGPRectF;
  LIsSelected: Boolean;
  LIsCurrentYear: Boolean;
  LIsHovered: Boolean;
  LNowY, LNowM, LNowD: Word;
  LSelY, LSelM, LSelD: Word;
  LTextColor: TGPColor;
  LFontStyle: Integer;
  LFontName: string;
begin
  LFontName := FOwnerPicker.Font.Name;
  DecodeDate(System.SysUtils.Date, LNowY, LNowM, LNowD);
  if not FPendingEmpty then
    DecodeDate(FPendingDate, LSelY, LSelM, LSelD)
  else
    LSelY := 0;

  for I := 0 to 11 do
  begin
    LYearVal := Word(FDecadeStart + I);
    LCellRect := GetMonthYearCellRect(I);
    LPillRect := RectToGPF(LCellRect);

    LIsSelected := (not FPendingEmpty) and (LYearVal = LSelY);
    LIsCurrentYear := LYearVal = LNowY;
    LIsHovered := (FHoverKind = phkYearCell) and (FHoverIndex = I);

    if LIsSelected then
      FillRoundedRect(AGraphics, LPillRect, 8, ColorToGP(FOwnerPicker.AccentColor))
    else if LIsHovered then
      FillRoundedRect(AGraphics, LPillRect, 8, ColorToGP(FOwnerPicker.HoverDayColor));

    if LIsCurrentYear and (not LIsSelected) then
      DrawRoundedRect(AGraphics, LPillRect, 8, ColorToGP(FOwnerPicker.TodayRingColor), 1.4);

    if LIsSelected then
    begin
      LTextColor := ColorToGP(FOwnerPicker.AccentTextColor);
      LFontStyle := FontStyleBold;
    end
    else
    begin
      LTextColor := ColorToGP(FOwnerPicker.HeaderTextColor);
      if LIsCurrentYear then
        LFontStyle := FontStyleBold
      else
        LFontStyle := FontStyleRegular;
    end;

    DrawGPText(AGraphics, IntToStr(LYearVal), LPillRect, LFontName, 9.0, LFontStyle,
      LTextColor, StringAlignmentCenter, StringAlignmentCenter);
  end;
end;

procedure TFluiDatePickerPopup.DrawTimeBar(AGraphics: TGPGraphics);
var
  LPen: TGPPen;
  LIconRect: TRect;
  LLabelRect: TGPRectF;
  LColonRect: TGPRectF;
  LFontName: string;
begin
  if FOwnerPicker.Mode <> dpmDateTime then
    Exit;

  LFontName := FOwnerPicker.Font.Name;

  // Top divider
  LPen := TGPPen.Create(ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  try
    AGraphics.DrawLine(LPen, Single(POPUP_PADDING), Single(FTimeBarRect.Top),
      Single(Width - POPUP_PADDING), Single(FTimeBarRect.Top));
  finally
    LPen.Free;
  end;

  // Clock icon + "Hora" label
  LIconRect := Rect(FTimeBarRect.Left, FTimeBarRect.Top + 12,
    FTimeBarRect.Left + 18, FTimeBarRect.Bottom - 10);
  DrawVectorClockIcon(AGraphics, LIconRect, ColorToGP(FOwnerPicker.WeekdayTextColor));

  LLabelRect := MakeRect(Single(LIconRect.Right + 6), Single(FTimeBarRect.Top + 2), 54.0,
    Single(FTimeBarRect.Bottom - FTimeBarRect.Top - 2));
  DrawGPText(AGraphics, 'Hora', LLabelRect, LFontName, 8.8, FontStyleBold,
    ColorToGP(FOwnerPicker.HeaderTextColor), StringAlignmentNear, StringAlignmentCenter);

  // Hour decrement
  if FHoverKind = phkHourDec then
    FillRoundedRect(AGraphics, RectToGPF(FHourDecRect), 6, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FHourDecRect), 6, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawVectorPlusMinus(AGraphics, FHourDecRect, False, ColorToGP(FOwnerPicker.HeaderTextColor));

  // Hour value
  FillRoundedRect(AGraphics, RectToGPF(FHourValRect), 6, ColorToGP(FLUI_ZINC_50));
  DrawRoundedRect(AGraphics, RectToGPF(FHourValRect), 6, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawGPText(AGraphics, Format('%.2d', [FPendingHour]), RectToGPF(FHourValRect),
    LFontName, 9.0, FontStyleBold, ColorToGP(FOwnerPicker.HeaderTextColor),
    StringAlignmentCenter, StringAlignmentCenter);

  // Hour increment
  if FHoverKind = phkHourInc then
    FillRoundedRect(AGraphics, RectToGPF(FHourIncRect), 6, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FHourIncRect), 6, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawVectorPlusMinus(AGraphics, FHourIncRect, True, ColorToGP(FOwnerPicker.HeaderTextColor));

  // Colon separator
  LColonRect := MakeRect(Single(FHourIncRect.Right), Single(FHourValRect.Top),
    Single(FMinDecRect.Left - FHourIncRect.Right), Single(FHourValRect.Bottom - FHourValRect.Top));
  DrawGPText(AGraphics, ':', LColonRect, LFontName, 10.0, FontStyleBold,
    ColorToGP(FOwnerPicker.HeaderTextColor), StringAlignmentCenter, StringAlignmentCenter);

  // Minute decrement
  if FHoverKind = phkMinDec then
    FillRoundedRect(AGraphics, RectToGPF(FMinDecRect), 6, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FMinDecRect), 6, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawVectorPlusMinus(AGraphics, FMinDecRect, False, ColorToGP(FOwnerPicker.HeaderTextColor));

  // Minute value
  FillRoundedRect(AGraphics, RectToGPF(FMinValRect), 6, ColorToGP(FLUI_ZINC_50));
  DrawRoundedRect(AGraphics, RectToGPF(FMinValRect), 6, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawGPText(AGraphics, Format('%.2d', [FPendingMinute]), RectToGPF(FMinValRect),
    LFontName, 9.0, FontStyleBold, ColorToGP(FOwnerPicker.HeaderTextColor),
    StringAlignmentCenter, StringAlignmentCenter);

  // Minute increment
  if FHoverKind = phkMinInc then
    FillRoundedRect(AGraphics, RectToGPF(FMinIncRect), 6, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FMinIncRect), 6, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawVectorPlusMinus(AGraphics, FMinIncRect, True, ColorToGP(FOwnerPicker.HeaderTextColor));
end;

procedure TFluiDatePickerPopup.DrawFooter(AGraphics: TGPGraphics);
var
  LPen: TGPPen;
  LFontName: string;
  LApplyAlpha: Byte;
begin
  LFontName := FOwnerPicker.Font.Name;

  // Top divider
  LPen := TGPPen.Create(ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  try
    AGraphics.DrawLine(LPen, Single(POPUP_PADDING), Single(FFooterRect.Top),
      Single(Width - POPUP_PADDING), Single(FFooterRect.Top));
  finally
    LPen.Free;
  end;

  // "Hoje" button
  if FHoverKind = phkTodayBtn then
    FillRoundedRect(AGraphics, RectToGPF(FTodayBtnRect), 7, ColorToGP(FOwnerPicker.HoverDayColor));
  DrawRoundedRect(AGraphics, RectToGPF(FTodayBtnRect), 7, ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);
  DrawGPText(AGraphics, 'Hoje', RectToGPF(FTodayBtnRect), LFontName, 8.5, FontStyleBold,
    ColorToGP(FOwnerPicker.HeaderTextColor), StringAlignmentCenter, StringAlignmentCenter);

  // "Limpar" button
  if FOwnerPicker.AllowNull then
  begin
    if FHoverKind = phkClearBtn then
      FillRoundedRect(AGraphics, RectToGPF(FClearBtnRect), 7, ColorToGP(FOwnerPicker.HoverDayColor));
    DrawGPText(AGraphics, 'Limpar', RectToGPF(FClearBtnRect), LFontName, 8.5, FontStyleRegular,
      ColorToGP(FOwnerPicker.WeekdayTextColor), StringAlignmentCenter, StringAlignmentCenter);
  end;

  // "Aplicar" button (dpmDateTime)
  if FOwnerPicker.Mode = dpmDateTime then
  begin
    if FHoverKind = phkApplyBtn then
      LApplyAlpha := 225
    else
      LApplyAlpha := 255;
    FillRoundedRect(AGraphics, RectToGPF(FApplyBtnRect), 7,
      ColorToGP(FOwnerPicker.AccentColor, LApplyAlpha));
    DrawGPText(AGraphics, 'Aplicar', RectToGPF(FApplyBtnRect), LFontName, 8.5, FontStyleBold,
      ColorToGP(FOwnerPicker.AccentTextColor), StringAlignmentCenter, StringAlignmentCenter);
  end;
end;

procedure TFluiDatePickerPopup.Paint;
var
  LGraphics: TGPGraphics;
  LOuterRect: TGPRectF;
begin
  LGraphics := TGPGraphics.Create(Canvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
    LGraphics.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);

    LOuterRect := MakeRect(0.5, 0.5, Width - 1.0, Height - 1.0);
    FillRoundedRect(LGraphics, LOuterRect, FOwnerPicker.PopupRounding,
      ColorToGP(FOwnerPicker.PopupBackgroundColor));
    DrawRoundedRect(LGraphics, LOuterRect, FOwnerPicker.PopupRounding,
      ColorToGP(FOwnerPicker.PopupBorderColor), 1.0);

    DrawHeader(LGraphics);

    case FView of
      cvDays:   DrawDaysView(LGraphics);
      cvMonths: DrawMonthsView(LGraphics);
      cvYears:  DrawYearsView(LGraphics);
    end;

    DrawTimeBar(LGraphics);
    DrawFooter(LGraphics);
  finally
    LGraphics.Free;
  end;
end;

{ TFluiDatePicker }

constructor TFluiDatePicker.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents, csCaptureMouse];
  DoubleBuffered := True;
  TabStop := True;
  Width := 260;
  Height := 40;
  Cursor := crHandPoint;

  // Defaults
  Font.Name := 'Google Sans';
  Font.Size := 9;
  Font.Color := FLUI_ZINC_900;

  FMode := dpmSingle;
  FAllowNull := True;
  FIsEmpty := True;
  FDate := 0;
  FEndDate := 0;
  FDateFormat := 'dd/mm/yyyy';
  FDateTimeFormat := 'dd/mm/yyyy hh:nn';
  FRangeSeparator := ' - ';
  FMinDate := 0;
  FMaxDate := 0;
  FDisableWeekends := False;
  FFirstDayOfWeek := fdwSunday;
  FReadOnly := False;

  FRounding := 8;
  FBorderWidth := 1.0;
  FBorderColor := FLUI_ZINC_200;
  FFocusedColor := FLUI_ZINC_900;
  FHoverColor := FLUI_ZINC_50;
  FBackgroundColor := clWhite;
  FPlaceholder := 'Selecione uma data...';
  FPlaceholderColor := FLUI_ZINC_500;
  FIconPosition := cipLeft;
  FIconColor := FLUI_ZINC_500;
  FShowIcon := True;

  FLabelCaption := '';
  FLabelSpacing := 4;
  FLabelFont := TFont.Create;
  FLabelFont.Name := 'Google Sans';
  FLabelFont.Size := 9;
  FLabelFont.Color := FLUI_ZINC_900;
  FLabelFont.Style := [fsBold];
  FLabelFont.OnChange := SubFontChanged;

  FHelperText := '';
  FEnabledHelperText := False;
  FHelperTextAlignment := taLeftJustify;
  FHelperTextFont := TFont.Create;
  FHelperTextFont.Name := 'Google Sans';
  FHelperTextFont.Size := 8;
  FHelperTextFont.Color := FLUI_ZINC_500;
  FHelperTextFont.OnChange := SubFontChanged;

  FPopupRounding := 12;
  FPopupBackgroundColor := clWhite;
  FPopupBorderColor := FLUI_ZINC_200;
  FAccentColor := FLUI_ZINC_900;
  FAccentTextColor := clWhite;
  FRangeFillColor := FLUI_ZINC_100;
  FTodayRingColor := FLUI_BLUE_600;
  FHoverDayColor := FLUI_ZINC_100;
  FHeaderTextColor := FLUI_ZINC_900;
  FWeekdayTextColor := FLUI_ZINC_500;
  FOutsideMonthTextColor := FLUI_ZINC_400;
  FDisabledDayTextColor := FLUI_ZINC_300;

  FPopup := nil;
  FPopupOpen := False;
  FIsHovered := False;
  FIsClearHovered := False;
  FIsFocused := False;
  FLastCloseTick := 0;
end;

destructor TFluiDatePicker.Destroy;
begin
  if Assigned(FPopup) then
  begin
    FPopup.Hide;
    FreeAndNil(FPopup);
  end;
  FLabelFont.Free;
  FHelperTextFont.Free;
  inherited Destroy;
end;

procedure TFluiDatePicker.Loaded;
begin
  inherited Loaded;
  if (not FAllowNull) and FIsEmpty then
  begin
    if FMode = dpmDateTime then
      FDate := Now
    else
      FDate := System.SysUtils.Date;
    FEndDate := FDate;
    FIsEmpty := False;
  end;
  Invalidate;
end;

procedure TFluiDatePicker.SubFontChanged(Sender: TObject);
begin
  Invalidate;
end;

function TFluiDatePicker.GetParentBgColor: TColor;
begin
  if ParentColor and Assigned(Parent) then
    Result := TWinControl(Parent).Brush.Color
  else
    Result := Color;
end;

function TFluiDatePicker.GetLabelAreaHeight: Integer;
begin
  if Trim(FLabelCaption) = '' then
    Result := 0
  else
    Result := Abs(FLabelFont.Height) + 6 + FLabelSpacing;
end;

function TFluiDatePicker.GetHelperAreaHeight: Integer;
begin
  if not FEnabledHelperText then
    Result := 0
  else
    Result := Abs(FHelperTextFont.Height) + 8;
end;

function TFluiDatePicker.GetInputBoxRect: TRect;
var
  LTop, LBottom: Integer;
begin
  LTop := GetLabelAreaHeight;
  LBottom := Height - GetHelperAreaHeight;
  if LBottom - LTop < 26 then
    LBottom := LTop + 26;
  if LBottom > Height then
    LBottom := Height;
  Result := Rect(0, LTop, Width, LBottom);
end;

function TFluiDatePicker.HasClearButton: Boolean;
begin
  Result := FAllowNull and (not FIsEmpty) and Enabled and (not FReadOnly);
end;

function TFluiDatePicker.GetCalendarIconRect: TRect;
var
  LBox: TRect;
  LMidY: Integer;
begin
  if not FShowIcon then
    Exit(Rect(0, 0, 0, 0));

  LBox := GetInputBoxRect;
  LMidY := (LBox.Top + LBox.Bottom) div 2;
  if FIconPosition = cipLeft then
    Result := Rect(LBox.Left + 10, LMidY - 9, LBox.Left + 28, LMidY + 9)
  else
    Result := Rect(LBox.Right - 28, LMidY - 9, LBox.Right - 10, LMidY + 9);
end;

function TFluiDatePicker.GetClearButtonRect: TRect;
var
  LBox: TRect;
  LMidY: Integer;
  LRight: Integer;
begin
  if not HasClearButton then
    Exit(Rect(0, 0, 0, 0));

  LBox := GetInputBoxRect;
  LMidY := (LBox.Top + LBox.Bottom) div 2;
  if FShowIcon and (FIconPosition = cipRight) then
    LRight := LBox.Right - 34
  else
    LRight := LBox.Right - 10;

  Result := Rect(LRight - 20, LMidY - 10, LRight, LMidY + 10);
end;

function TFluiDatePicker.IsDateDisabled(ADate: TDateTime): Boolean;
var
  LDay: TDateTime;
  LDow: Integer;
begin
  LDay := DateOf(ADate);
  Result := False;

  if (FMinDate <> 0) and (LDay < DateOf(FMinDate)) then
    Result := True
  else if (FMaxDate <> 0) and (LDay > DateOf(FMaxDate)) then
    Result := True
  else if FDisableWeekends then
  begin
    LDow := DayOfWeek(LDay); // 1 = Sun, 7 = Sat
    if (LDow = 1) or (LDow = 7) then
      Result := True;
  end;

  if Assigned(FOnDateDisabled) then
    FOnDateDisabled(Self, LDay, Result);
end;

function TFluiDatePicker.FormattedText: string;
var
  LFmt: string;
begin
  if FIsEmpty then
    Exit('');

  case FMode of
    dpmSingle:
      begin
        LFmt := FDateFormat;
        if LFmt = '' then
          LFmt := 'dd/mm/yyyy';
        Result := FormatDateTime(LFmt, FDate);
      end;

    dpmRange:
      begin
        LFmt := FDateFormat;
        if LFmt = '' then
          LFmt := 'dd/mm/yyyy';
        Result := FormatDateTime(LFmt, FDate) + FRangeSeparator + FormatDateTime(LFmt, FEndDate);
      end;

    dpmDateTime:
      begin
        LFmt := FDateTimeFormat;
        if LFmt = '' then
          LFmt := 'dd/mm/yyyy hh:nn';
        Result := FormatDateTime(LFmt, FDate);
      end;
  end;
end;

procedure TFluiDatePicker.Clear;
var
  LWasEmpty: Boolean;
begin
  if not FAllowNull then
    Exit;

  LWasEmpty := FIsEmpty;
  FIsEmpty := True;
  FDate := 0;
  FEndDate := 0;
  FIsClearHovered := False;
  Invalidate;

  if not LWasEmpty then
  begin
    DoChange;
    if FMode = dpmRange then
      DoRangeChange;
  end;
end;

procedure TFluiDatePicker.CommitSingleDate(ADate: TDateTime);
begin
  FDate := DateOf(ADate);
  FEndDate := FDate;
  FIsEmpty := False;
  Invalidate;
  DoChange;
end;

procedure TFluiDatePicker.CommitRange(AStartDate, AEndDate: TDateTime);
begin
  if AEndDate < AStartDate then
  begin
    FDate := DateOf(AEndDate);
    FEndDate := DateOf(AStartDate);
  end
  else
  begin
    FDate := DateOf(AStartDate);
    FEndDate := DateOf(AEndDate);
  end;
  FIsEmpty := False;
  Invalidate;
  DoChange;
  DoRangeChange;
end;

procedure TFluiDatePicker.CommitDateTime(ADateTime: TDateTime);
begin
  FDate := ADateTime;
  FEndDate := DateOf(ADateTime);
  FIsEmpty := False;
  Invalidate;
  DoChange;
end;

procedure TFluiDatePicker.DoChange;
begin
  if (not (csLoading in ComponentState)) and (not (csDestroying in ComponentState)) then
  begin
    if Assigned(FOnChange) then
      FOnChange(Self);
  end;
end;

procedure TFluiDatePicker.DoRangeChange;
begin
  if (not (csLoading in ComponentState)) and (not (csDestroying in ComponentState)) then
  begin
    if Assigned(FOnRangeChange) then
      FOnRangeChange(Self, FDate, FEndDate);
  end;
end;

procedure TFluiDatePicker.OpenPopup;
var
  LBox: TRect;
  LOrigin: TPoint;
  LTopPt: TPoint;
  LMonitor: TMonitor;
  LWorkArea: TRect;
  LPopupW, LPopupH: Integer;
begin
  if (csDesigning in ComponentState) or (not Enabled) or FReadOnly or FPopupOpen then
    Exit;

  if not Assigned(FPopup) then
    FPopup := TFluiDatePickerPopup.CreatePopup(Self);

  FPopup.SyncFromOwner;
  LPopupW := FPopup.Width;
  LPopupH := FPopup.Height;

  LBox := GetInputBoxRect;
  LOrigin := ClientToScreen(Point(LBox.Left, LBox.Bottom + 4));
  LTopPt := ClientToScreen(Point(LBox.Left, LBox.Top));

  LMonitor := Screen.MonitorFromWindow(Handle);
  if Assigned(LMonitor) then
    LWorkArea := LMonitor.WorkareaRect
  else
    LWorkArea := Screen.WorkAreaRect;

  // Vertical smart flip
  if LOrigin.Y + LPopupH > LWorkArea.Bottom then
  begin
    LOrigin.Y := LTopPt.Y - LPopupH - 4;
    if LOrigin.Y < LWorkArea.Top then
      LOrigin.Y := LWorkArea.Top;
  end;

  // Horizontal clamp
  if LOrigin.X + LPopupW > LWorkArea.Right then
    LOrigin.X := LWorkArea.Right - LPopupW;
  if LOrigin.X < LWorkArea.Left then
    LOrigin.X := LWorkArea.Left;

  FPopup.Left := LOrigin.X;
  FPopup.Top := LOrigin.Y;
  FPopupOpen := True;
  Invalidate;

  FPopup.Show;
  SetForegroundWindow(FPopup.Handle);
  FPopup.UpdateWindowRegion;
  FPopup.Invalidate;

  if Assigned(FOnPopupOpen) then
    FOnPopupOpen(Self);
end;

procedure TFluiDatePicker.ClosePopup(ARestoreFocus: Boolean = False);
begin
  if not FPopupOpen then
    Exit;

  FPopupOpen := False;
  if Assigned(FPopup) and FPopup.Visible then
    FPopup.Hide;

  Invalidate;

  if ARestoreFocus and CanFocus then
    SetFocus;

  if Assigned(FOnPopupClose) then
    FOnPopupClose(Self);
end;

function TFluiDatePicker.IsPopupOpen: Boolean;
begin
  Result := FPopupOpen;
end;

procedure TFluiDatePicker.Paint;
var
  LGraphics: TGPGraphics;
  LBgBrush: TGPSolidBrush;
  LBox: TRect;
  LBoxF: TGPRectF;
  LFillColor: TColor;
  LStrokeColor: TColor;
  LStrokeW: Single;
  LIconRect: TRect;
  LClearRect: TRect;
  LTextLeft, LTextRight: Integer;
  LTextRectF: TGPRectF;
  LDisplayText: string;
  LTextColor: TColor;
  LLabelRectF: TGPRectF;
  LHelperRectF: TGPRectF;
  LHelperAlign: TStringAlignment;
begin
  LGraphics := TGPGraphics.Create(Canvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
    LGraphics.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);

    // Fill outer background seamlessly with parent color
    LBgBrush := TGPSolidBrush.Create(ColorToGP(GetParentBgColor));
    try
      LGraphics.FillRectangle(LBgBrush, 0, 0, Width, Height);
    finally
      LBgBrush.Free;
    end;

    // Optional Top Label
    if Trim(FLabelCaption) <> '' then
    begin
      LLabelRectF := MakeRect(1.0, 0.0, Single(Width - 2), Single(GetLabelAreaHeight - FLabelSpacing));
      DrawGPText(LGraphics, FLabelCaption, LLabelRectF, FLabelFont.Name,
        FLabelFont.Size, MakeGPFontStyle(FLabelFont.Style),
        ColorToGP(FLabelFont.Color), StringAlignmentNear, StringAlignmentCenter, True);
    end;

    // Input Box
    LBox := GetInputBoxRect;
    if not Enabled then
    begin
      LFillColor := FLUI_ZINC_100;
      LStrokeColor := FBorderColor;
      LStrokeW := FBorderWidth;
    end
    else if FIsFocused or FPopupOpen then
    begin
      LFillColor := FBackgroundColor;
      LStrokeColor := FFocusedColor;
      LStrokeW := Max(FBorderWidth, 1.5);
    end
    else if FIsHovered then
    begin
      LFillColor := FHoverColor;
      LStrokeColor := FLUI_ZINC_300;
      LStrokeW := FBorderWidth;
    end
    else
    begin
      LFillColor := FBackgroundColor;
      LStrokeColor := FBorderColor;
      LStrokeW := FBorderWidth;
    end;

    LBoxF := MakeRect(LBox.Left + LStrokeW * 0.5, LBox.Top + LStrokeW * 0.5,
      (LBox.Right - LBox.Left) - LStrokeW, (LBox.Bottom - LBox.Top) - LStrokeW);

    FillRoundedRect(LGraphics, LBoxF, FRounding, ColorToGP(LFillColor));
    if LStrokeW > 0 then
      DrawRoundedRect(LGraphics, LBoxF, FRounding, ColorToGP(LStrokeColor), LStrokeW);

    // Calendar Vector Icon
    LIconRect := GetCalendarIconRect;
    if FShowIcon then
    begin
      if Enabled then
        DrawVectorCalendarIcon(LGraphics, LIconRect, ColorToGP(FIconColor))
      else
        DrawVectorCalendarIcon(LGraphics, LIconRect, ColorToGP(FLUI_ZINC_400));
    end;

    // Clear (X) Button
    LClearRect := GetClearButtonRect;
    if HasClearButton then
    begin
      if FIsClearHovered then
      begin
        FillRoundedRect(LGraphics, RectToGPF(LClearRect), 10, ColorToGP(FLUI_ZINC_100));
        DrawVectorClearIcon(LGraphics, LClearRect, ColorToGP(FLUI_ZINC_900));
      end
      else
        DrawVectorClearIcon(LGraphics, LClearRect, ColorToGP(FIconColor));
    end;

    // Value / Placeholder Text
    if FShowIcon and (FIconPosition = cipLeft) then
      LTextLeft := LIconRect.Right + 8
    else
      LTextLeft := LBox.Left + 12;

    if HasClearButton then
      LTextRight := LClearRect.Left - 6
    else if FShowIcon and (FIconPosition = cipRight) then
      LTextRight := LIconRect.Left - 8
    else
      LTextRight := LBox.Right - 12;

    if LTextRight < LTextLeft then
      LTextRight := LTextLeft;

    LTextRectF := MakeRect(Single(LTextLeft), Single(LBox.Top), Single(LTextRight - LTextLeft), Single(LBox.Bottom - LBox.Top));
    if FIsEmpty then
    begin
      LDisplayText := FPlaceholder;
      LTextColor := FPlaceholderColor;
    end
    else
    begin
      LDisplayText := FormattedText;
      if Enabled then
        LTextColor := Font.Color
      else
        LTextColor := FLUI_ZINC_500;
    end;

    DrawGPText(LGraphics, LDisplayText, LTextRectF, Font.Name, Font.Size,
      MakeGPFontStyle(Font.Style), ColorToGP(LTextColor),
      StringAlignmentNear, StringAlignmentCenter, True);

    // Optional Helper Text
    if FEnabledHelperText and (Trim(FHelperText) <> '') then
    begin
      case FHelperTextAlignment of
        taCenter:       LHelperAlign := StringAlignmentCenter;
        taRightJustify: LHelperAlign := StringAlignmentFar;
      else
        LHelperAlign := StringAlignmentNear;
      end;

      LHelperRectF := MakeRect(2.0, Single(LBox.Bottom + 3), Single(Width - 4), Single(Height - LBox.Bottom - 3));
      DrawGPText(LGraphics, FHelperText, LHelperRectF, FHelperTextFont.Name,
        FHelperTextFont.Size, MakeGPFontStyle(FHelperTextFont.Style),
        ColorToGP(FHelperTextFont.Color), LHelperAlign, StringAlignmentCenter, True);
    end;
  finally
    LGraphics.Free;
  end;
end;

procedure TFluiDatePicker.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  LPt: TPoint;
  LInClear: Boolean;
  LInBox: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  LPt := Point(X, Y);
  LInBox := PtInRect(GetInputBoxRect, LPt);
  LInClear := HasClearButton and PtInRect(GetClearButtonRect, LPt);

  if Enabled and (not FReadOnly) and (LInBox or LInClear) then
    Cursor := crHandPoint
  else
    Cursor := crDefault;

  if LInClear <> FIsClearHovered then
  begin
    FIsClearHovered := LInClear;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LPt: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or (not Enabled) then
    Exit;

  if CanFocus then
    SetFocus;

  if csDesigning in ComponentState then
    Exit;

  LPt := Point(X, Y);

  // Clear button click takes priority and does not open popup
  if HasClearButton and PtInRect(GetClearButtonRect, LPt) then
  begin
    ClosePopup(False);
    Clear;
    Exit;
  end;

  if FReadOnly or (not PtInRect(GetInputBoxRect, LPt)) then
    Exit;

  // Prevent immediate bounce-reopen when clicking trigger to dismiss active popup
  if FPopupOpen then
    ClosePopup(False)
  else if DWORD(GetTickCount - FLastCloseTick) > 180 then
    OpenPopup;
end;

procedure TFluiDatePicker.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (not Enabled) or FReadOnly then
    Exit;

  if (Key = VK_SPACE) or (Key = VK_RETURN) or ((Key = VK_DOWN) and (ssAlt in Shift)) then
  begin
    Key := 0;
    if FPopupOpen then
      ClosePopup(True)
    else
      OpenPopup;
  end
  else if Key = VK_ESCAPE then
  begin
    if FPopupOpen then
    begin
      Key := 0;
      ClosePopup(True);
    end;
  end
  else if (Key = VK_DELETE) or (Key = VK_BACK) then
  begin
    if FAllowNull and (not FIsEmpty) then
    begin
      Key := 0;
      Clear;
    end;
  end;
end;

procedure TFluiDatePicker.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FIsHovered := True;
  Invalidate;
end;

procedure TFluiDatePicker.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FIsHovered := False;
  FIsClearHovered := False;
  Invalidate;
end;

procedure TFluiDatePicker.CMFontChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiDatePicker.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  if not Enabled then
  begin
    ClosePopup(False);
    Cursor := crDefault;
  end
  else
    Cursor := crHandPoint;
  Invalidate;
end;

procedure TFluiDatePicker.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  FIsFocused := True;
  Invalidate;
end;

procedure TFluiDatePicker.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  FIsFocused := False;
  Invalidate;
end;

procedure TFluiDatePicker.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFluiDatePicker.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS;
end;

{ Property Setters }

procedure TFluiDatePicker.SetMode(const Value: TFluiDatePickerMode);
begin
  if FMode <> Value then
  begin
    ClosePopup(False);
    FMode := Value;
    if (FMode = dpmRange) and (not FIsEmpty) and (FEndDate < FDate) then
      FEndDate := FDate;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetAllowNull(const Value: Boolean);
begin
  if FAllowNull <> Value then
  begin
    FAllowNull := Value;
    if (not FAllowNull) and FIsEmpty and (not (csLoading in ComponentState)) then
    begin
      if FMode = dpmDateTime then
        FDate := Now
      else
        FDate := System.SysUtils.Date;
      FEndDate := FDate;
      FIsEmpty := False;
    end;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetIsEmpty(const Value: Boolean);
begin
  if Value and (not FAllowNull) and (not (csLoading in ComponentState)) then
    Exit;

  if FIsEmpty <> Value then
  begin
    FIsEmpty := Value;
    if FIsEmpty then
    begin
      FDate := 0;
      FEndDate := 0;
    end
    else if FDate = 0 then
    begin
      if FMode = dpmDateTime then
        FDate := Now
      else
        FDate := System.SysUtils.Date;
      FEndDate := FDate;
    end;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetDate(const Value: TDateTime);
begin
  if FMode = dpmDateTime then
    FDate := Value
  else
    FDate := DateOf(Value);

  if Value <> 0 then
  begin
    FIsEmpty := False;
    if (FMode = dpmRange) and (FEndDate < DateOf(FDate)) then
      FEndDate := DateOf(FDate);
  end
  else if FAllowNull then
    FIsEmpty := True;

  Invalidate;
end;

procedure TFluiDatePicker.SetEndDate(const Value: TDateTime);
begin
  FEndDate := DateOf(Value);
  if (Value <> 0) and (not FIsEmpty) and (FEndDate < DateOf(FDate)) then
    FDate := FEndDate;
  Invalidate;
end;

procedure TFluiDatePicker.SetDateFormat(const Value: string);
begin
  if FDateFormat <> Value then
  begin
    FDateFormat := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetDateTimeFormat(const Value: string);
begin
  if FDateTimeFormat <> Value then
  begin
    FDateTimeFormat := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetRangeSeparator(const Value: string);
begin
  if FRangeSeparator <> Value then
  begin
    FRangeSeparator := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetMinDate(const Value: TDateTime);
begin
  if FMinDate <> Value then
  begin
    if Value = 0 then
      FMinDate := 0
    else
      FMinDate := DateOf(Value);
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetMaxDate(const Value: TDateTime);
begin
  if FMaxDate <> Value then
  begin
    if Value = 0 then
      FMaxDate := 0
    else
      FMaxDate := DateOf(Value);
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetDisableWeekends(const Value: Boolean);
begin
  if FDisableWeekends <> Value then
  begin
    FDisableWeekends := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetFirstDayOfWeek(const Value: TFluiFirstDayOfWeek);
begin
  if FFirstDayOfWeek <> Value then
  begin
    FFirstDayOfWeek := Value;
    if Assigned(FPopup) and FPopupOpen then
    begin
      FPopup.BuildDaysMatrix;
      FPopup.Invalidate;
    end;
  end;
end;

procedure TFluiDatePicker.SetReadOnly(const Value: Boolean);
begin
  if FReadOnly <> Value then
  begin
    FReadOnly := Value;
    if FReadOnly then
      ClosePopup(False);
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetRounding(const Value: Integer);
begin
  if FRounding <> Value then
  begin
    if Value < 0 then
      FRounding := 0
    else
      FRounding := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetBorderWidth(const Value: Single);
begin
  if FBorderWidth <> Value then
  begin
    if Value < 0 then
      FBorderWidth := 0
    else
      FBorderWidth := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetBorderColor(const Value: TColor);
begin
  if FBorderColor <> Value then
  begin
    FBorderColor := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetFocusedColor(const Value: TColor);
begin
  if FFocusedColor <> Value then
  begin
    FFocusedColor := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetHoverColor(const Value: TColor);
begin
  if FHoverColor <> Value then
  begin
    FHoverColor := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetBackgroundColor(const Value: TColor);
begin
  if FBackgroundColor <> Value then
  begin
    FBackgroundColor := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetPlaceholder(const Value: string);
begin
  if FPlaceholder <> Value then
  begin
    FPlaceholder := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetPlaceholderColor(const Value: TColor);
begin
  if FPlaceholderColor <> Value then
  begin
    FPlaceholderColor := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetIconPosition(const Value: TFluiCalendarIconPosition);
begin
  if FIconPosition <> Value then
  begin
    FIconPosition := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetIconColor(const Value: TColor);
begin
  if FIconColor <> Value then
  begin
    FIconColor := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetShowIcon(const Value: Boolean);
begin
  if FShowIcon <> Value then
  begin
    FShowIcon := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetLabelCaption(const Value: string);
begin
  if FLabelCaption <> Value then
  begin
    FLabelCaption := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetLabelFont(const Value: TFont);
begin
  FLabelFont.Assign(Value);
end;

procedure TFluiDatePicker.SetLabelSpacing(const Value: Integer);
begin
  if FLabelSpacing <> Value then
  begin
    if Value < 0 then
      FLabelSpacing := 0
    else
      FLabelSpacing := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetHelperText(const Value: string);
begin
  if FHelperText <> Value then
  begin
    FHelperText := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetEnabledHelperText(const Value: Boolean);
begin
  if FEnabledHelperText <> Value then
  begin
    FEnabledHelperText := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetHelperTextFont(const Value: TFont);
begin
  FHelperTextFont.Assign(Value);
end;

procedure TFluiDatePicker.SetHelperTextAlignment(const Value: TAlignment);
begin
  if FHelperTextAlignment <> Value then
  begin
    FHelperTextAlignment := Value;
    Invalidate;
  end;
end;

procedure TFluiDatePicker.SetPopupRounding(const Value: Integer);
begin
  if FPopupRounding <> Value then
  begin
    if Value < 0 then
      FPopupRounding := 0
    else
      FPopupRounding := Value;
    if Assigned(FPopup) and FPopupOpen then
    begin
      FPopup.UpdateWindowRegion;
      FPopup.Invalidate;
    end;
  end;
end;

procedure TFluiDatePicker.SetPopupBackgroundColor(const Value: TColor);
begin
  if FPopupBackgroundColor <> Value then
  begin
    FPopupBackgroundColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetPopupBorderColor(const Value: TColor);
begin
  if FPopupBorderColor <> Value then
  begin
    FPopupBorderColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetAccentColor(const Value: TColor);
begin
  if FAccentColor <> Value then
  begin
    FAccentColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetAccentTextColor(const Value: TColor);
begin
  if FAccentTextColor <> Value then
  begin
    FAccentTextColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetRangeFillColor(const Value: TColor);
begin
  if FRangeFillColor <> Value then
  begin
    FRangeFillColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetTodayRingColor(const Value: TColor);
begin
  if FTodayRingColor <> Value then
  begin
    FTodayRingColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetHoverDayColor(const Value: TColor);
begin
  if FHoverDayColor <> Value then
  begin
    FHoverDayColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetHeaderTextColor(const Value: TColor);
begin
  if FHeaderTextColor <> Value then
  begin
    FHeaderTextColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetWeekdayTextColor(const Value: TColor);
begin
  if FWeekdayTextColor <> Value then
  begin
    FWeekdayTextColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetOutsideMonthTextColor(const Value: TColor);
begin
  if FOutsideMonthTextColor <> Value then
  begin
    FOutsideMonthTextColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

procedure TFluiDatePicker.SetDisabledDayTextColor(const Value: TColor);
begin
  if FDisabledDayTextColor <> Value then
  begin
    FDisabledDayTextColor := Value;
    if Assigned(FPopup) and FPopupOpen then
      FPopup.Invalidate;
  end;
end;

end.
