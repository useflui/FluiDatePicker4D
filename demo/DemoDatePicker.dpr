program DemoDatePicker;

uses
  Vcl.Forms,
  UFormDemo in 'UFormDemo.pas' {FormDemo};

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'FluiDatePicker4D - Demo Interativa';
  Application.CreateForm(TFormDemo, FormDemo);
  Application.Run;
end.
