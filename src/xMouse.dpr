program xMouse;

uses
  Winapi.Windows,
  Vcl.Forms,
  AxisArmForm in 'AxisArmForm.pas' {AxisArmForm},
  Crosshair in 'Crosshair.pas',
  MainForm in 'MainForm.pas' {MainForm},
  SettingsForm in 'SettingsForm.pas' {SettingsForm};

{$R *.res}

const
  // Two instances would fight each other for the top of the z-order and keep reasserting it.
  cSingleInstanceMutexName = 'MaxLogic.MouseBeam.xMouse.SingleInstance';

begin
  CreateMutex(nil, True, cSingleInstanceMutexName);
  if GetLastError = ERROR_ALREADY_EXISTS then
    Exit;

  Application.Initialize;
  Application.MainFormOnTaskbar := False;
  Application.ShowMainForm := False;

  Application.Title := 'xMouse';
  Application.CreateForm(TMainForm, AppMainForm);
  Application.Run;
end.
