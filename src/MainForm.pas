unit MainForm;

interface

uses
  System.Classes, System.SysUtils,
  System.Types,
  System.Win.Registry,
  Winapi.Messages, Winapi.Windows,
  Vcl.Controls, Vcl.ExtCtrls, Vcl.Forms, Vcl.Graphics, Vcl.Menus,
  AxisArmForm;

type
  TMainForm = class(TForm)
    fShapingTimer: TTimer;
    fTray: TTrayIcon;
    fPopMenu: TPopupMenu;
    fMnuExit: TMenuItem;
    fMnuActive: TMenuItem;
    fSeparatorMenuItem: TMenuItem;
    fMnuSettings: TMenuItem;
    fEvery3SecTimer: TTimer;
    procedure ShapingTimerTimer(Sender: TObject);
    procedure MnuExitClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure MnuActiveClick(Sender: TObject);
    procedure MnuSettingsClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
    procedure Every3SecTimerTimer(Sender: TObject);
  private
    fActive: Boolean;
    fLastCursorPos: TPoint;
    fLeft: TAxisArmForm;
    fTop: TAxisArmForm;
    fRight: TAxisArmForm;
    fBottom: TAxisArmForm;

    procedure CheckDesktopMainColorAndResetAxisColors;
    procedure EnsureArmsTopmost;
    procedure SetActive(const aValue: Boolean);
    procedure UpdateCrosshairPosition;

    property Active: Boolean read fActive write SetActive;
  public
  end;

var
  AppMainForm: TMainForm;

implementation

uses
  SettingsForm;

{$R *.dfm}

procedure TMainForm.CheckDesktopMainColorAndResetAxisColors;
var
  lColor: TColor;
  lRegistry: TRegistry;
begin
  lRegistry := TRegistry.Create;
  try
    lRegistry.RootKey := HKEY_CURRENT_USER;
    if lRegistry.OpenKeyReadOnly('\Software\Microsoft\ColorFiltering') then
    begin
      try
        if lRegistry.ReadInteger('Active') = 1 then
          lColor := clBlack
        else
        begin
          lColor := clWhite;
        end;

        if fLeft.Color <> lColor then
        begin
          fLeft.Color := lColor;
          fRight.Color := lColor;
          fTop.Color := lColor;
          fBottom.Color := lColor;
        end;
      finally
        lRegistry.CloseKey;
      end;
    end;
  finally
    lRegistry.Free;
  end;
end;

procedure TMainForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.ExStyle := Params.ExStyle or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW;
end;

procedure TMainForm.EnsureArmsTopmost;
begin
  fLeft.EnsureTopmost;
  fTop.EnsureTopmost;
  fRight.EnsureTopmost;
  fBottom.EnsureTopmost;
end;

procedure TMainForm.FormActivate(Sender: TObject);
begin
  ShowWindow(Application.Handle, SW_HIDE);
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  fLastCursorPos := Point(-1, -1);

  fLeft := TAxisArmForm.Create(Self);
  fTop := TAxisArmForm.Create(Self);
  fRight := TAxisArmForm.Create(Self);
  fBottom := TAxisArmForm.Create(Self);

  Color := clWhite;
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;

  fActive := True;
  fMnuActive.Checked := True;
  fShapingTimer.Enabled := True;
  UpdateCrosshairPosition;
  EnsureArmsTopmost;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  fShapingTimer.Enabled := False;
  fEvery3SecTimer.Enabled := False;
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

procedure TMainForm.SetActive(const aValue: Boolean);
begin
  fActive := aValue;
  fShapingTimer.Enabled := aValue;

  if aValue then
  begin
    UpdateCrosshairPosition;
    EnsureArmsTopmost;
  end
  else
  begin
    fLeft.Hide;
    fRight.Hide;
    fTop.Hide;
    fBottom.Hide;
  end;
end;

procedure TMainForm.ShapingTimerTimer(Sender: TObject);
begin
  UpdateCrosshairPosition;
end;

procedure TMainForm.Every3SecTimerTimer(Sender: TObject);
begin
  if fActive then
  begin
    CheckDesktopMainColorAndResetAxisColors;
    EnsureArmsTopmost;
  end;
end;

procedure TMainForm.UpdateCrosshairPosition;
var
  lDesktopRect: TRect;
  lHeight: Integer;
  lLeft: Integer;
  lPoint: TPoint;
  lTop: Integer;
  lWidth: Integer;
begin
  lPoint := Mouse.CursorPos;
  if lPoint = fLastCursorPos then
  begin
    EnsureArmsTopmost;
    Exit;
  end;

  lDesktopRect := Screen.DesktopRect;

  fLeft.SetTopmostBounds(lDesktopRect.Left, lPoint.Y, lPoint.X - cMouseSpaceTopLeft - lDesktopRect.Left,
    cLineSize);

  lLeft := lPoint.X + cMouseSpaceRightBottom;
  lWidth := lDesktopRect.Right - lLeft;
  fRight.SetTopmostBounds(lLeft, lPoint.Y, lWidth, cLineSize);

  fTop.SetTopmostBounds(lPoint.X, lDesktopRect.Top, cLineSize, lPoint.Y - cMouseSpaceTopLeft -
    lDesktopRect.Top);

  lTop := lPoint.Y + cMouseSpaceRightBottom;
  lHeight := lDesktopRect.Bottom - lTop;
  fBottom.SetTopmostBounds(lPoint.X, lTop, cLineSize, lHeight);

  fLastCursorPos := lPoint;
end;

procedure TMainForm.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

end.
