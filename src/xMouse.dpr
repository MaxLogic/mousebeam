program xMouse;

uses
  Winapi.Windows,
  Vcl.Forms,
  AxisArmForm in 'AxisArmForm.pas' {AxisArmForm},
  MainForm in 'MainForm.pas' {MainForm},
  SettingsForm in 'SettingsForm.pas' {SettingsForm};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := False;
  Application.ShowMainForm := False;

  Application.Title := 'xMouse';
  Application.CreateForm(TMainForm, AppMainForm);
  Application.Run;
end.
