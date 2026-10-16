unit MainForm;

interface

uses
  System.Classes, System.SysUtils,
  Winapi.Messages, Winapi.Windows,
  Vcl.Controls, Vcl.ExtCtrls, Vcl.Forms, Vcl.Graphics, Vcl.Menus,
  Crosshair;

type
  TMainForm = class(TForm)
    fShapingTimer: TTimer;
    fTray: TTrayIcon;
    fPopMenu: TPopupMenu;
    fMnuExit: TMenuItem;
    fMnuActive: TMenuItem;
    fSeparatorMenuItem: TMenuItem;
    fMnuSettings: TMenuItem;
    fMnuSwapArmColors: TMenuItem;
    fEvery3SecTimer: TTimer;
    procedure ShapingTimerTimer(Sender: TObject);
    procedure MnuExitClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure MnuActiveClick(Sender: TObject);
    procedure MnuSettingsClick(Sender: TObject);
    procedure MnuSwapArmColorsClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
    procedure Every3SecTimerTimer(Sender: TObject);
  private
    fActive: Boolean;
    fCrosshair: TCrosshair;

    procedure SetActive(const aValue: Boolean);

    property Active: Boolean read fActive write SetActive;
  public
  end;

var
  AppMainForm: TMainForm;

implementation

uses
  SettingsForm;

{$R *.dfm}

procedure TMainForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.ExStyle := Params.ExStyle or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW;
end;

procedure TMainForm.FormActivate(Sender: TObject);
begin
  ShowWindow(Application.Handle, SW_HIDE);
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  fCrosshair := TCrosshair.Create;

  Color := clWhite;
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;

  fActive := True;
  fMnuActive.Checked := True;
  fShapingTimer.Enabled := True;
  fCrosshair.RefreshColor(fMnuSwapArmColors.Checked);
  fCrosshair.Show;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  fShapingTimer.Enabled := False;
  fEvery3SecTimer.Enabled := False;
  FreeAndNil(fCrosshair);
end;

procedure TMainForm.FormShow(Sender: TObject);
begin
  ShowWindow(Application.Handle, SW_HIDE);
end;

procedure TMainForm.MnuActiveClick(Sender: TObject);
begin
  Active := fMnuActive.Checked;
end;

procedure TMainForm.MnuExitClick(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.MnuSettingsClick(Sender: TObject);
var
  lWasActive: Boolean;
begin
  lWasActive := Active;
  Active := False;
  try
    TSettingsForm.Execute;
  finally
    Active := lWasActive;
  end;
end;

procedure TMainForm.MnuSwapArmColorsClick(Sender: TObject);
begin
  fCrosshair.RefreshColor(fMnuSwapArmColors.Checked);
end;

procedure TMainForm.SetActive(const aValue: Boolean);
begin
  fActive := aValue;
  fShapingTimer.Enabled := aValue;

  if aValue then
    fCrosshair.Show
  else
    fCrosshair.Hide;
end;

procedure TMainForm.ShapingTimerTimer(Sender: TObject);
begin
  fCrosshair.UpdatePosition;
end;

procedure TMainForm.Every3SecTimerTimer(Sender: TObject);
begin
  if fActive then
    fCrosshair.RefreshColor(fMnuSwapArmColors.Checked);
end;

procedure TMainForm.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

end.
