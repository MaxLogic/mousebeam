unit SettingsForm;

interface

uses
  System.Classes, System.SysUtils,
  Winapi.Windows,
  Vcl.Buttons, Vcl.Controls, Vcl.ExtCtrls, Vcl.Forms, Vcl.StdCtrls;

type
  TSettingsForm = class(TForm)
    fColorBox: TColorListBox;
    fOkButton: TBitBtn;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  public
    class procedure Execute;
  end;

implementation

uses
  MainForm;

{$R *.dfm}

procedure TSettingsForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST;
  Params.WndParent := GetDesktopWindow;
end;

class procedure TSettingsForm.Execute;
var
  lForm: TSettingsForm;
begin
  lForm := TSettingsForm.Create(nil);
  try
    lForm.fColorBox.Selected := AppMainForm.Color;
    if lForm.ShowModal <> mrCancel then
      AppMainForm.Color := lForm.fColorBox.Selected;
    AppMainForm.Repaint;
  finally
    lForm.Free;
  end;
end;

end.
