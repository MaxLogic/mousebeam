unit AxisArmForm;

interface

uses
  System.Classes, System.SysUtils, System.Types,
  Winapi.Messages, Winapi.Windows,
  Vcl.Controls, Vcl.Forms, Vcl.Graphics;

type
  TAxisArmForm = class(TForm)
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
  public
    function DeferTopmost(const aPosInfo: HDWP): HDWP;
    function DeferTopmostBounds(const aPosInfo: HDWP; const aBounds: TRect): HDWP;
    procedure EnsureTopmost;
  end;

implementation

{$R *.dfm}

procedure TAxisArmForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.ExStyle := Params.ExStyle or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW;
end;

function TAxisArmForm.DeferTopmost(const aPosInfo: HDWP): HDWP;
begin
  Result := DeferWindowPos(aPosInfo, Handle, HWND_TOPMOST, 0, 0, 0, 0,
    SWP_NOACTIVATE or SWP_NOMOVE or SWP_NOOWNERZORDER or SWP_NOSIZE or SWP_SHOWWINDOW);
end;

function TAxisArmForm.DeferTopmostBounds(const aPosInfo: HDWP; const aBounds: TRect): HDWP;
var
  lFlags: Cardinal;
begin
  // Resizing a layered window reallocates and repaints its surface; a pure move does not.
  lFlags := SWP_NOACTIVATE or SWP_NOOWNERZORDER;
  if (aBounds.Width = Width) and (aBounds.Height = Height) then
    lFlags := lFlags or SWP_NOSIZE;
  if not IsWindowVisible(Handle) then
    lFlags := lFlags or SWP_SHOWWINDOW;

  Result := DeferWindowPos(aPosInfo, Handle, HWND_TOPMOST, aBounds.Left, aBounds.Top, aBounds.Width,
    aBounds.Height, lFlags);
end;

procedure TAxisArmForm.EnsureTopmost;
begin
  if HandleAllocated then
  begin
    SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0,
      SWP_NOACTIVATE or SWP_NOMOVE or SWP_NOOWNERZORDER or SWP_NOSIZE or SWP_SHOWWINDOW);
  end;
end;

procedure TAxisArmForm.FormActivate(Sender: TObject);
begin
  ShowWindow(Application.Handle, SW_HIDE);
end;

procedure TAxisArmForm.FormCreate(Sender: TObject);
begin
  Color := clBlack;
  FormStyle := fsStayOnTop;
  EnsureTopmost;
end;

procedure TAxisArmForm.FormDestroy(Sender: TObject);
begin
end;

procedure TAxisArmForm.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

end.
