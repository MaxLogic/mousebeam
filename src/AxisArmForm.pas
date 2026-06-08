unit AxisArmForm;

interface

uses
  System.Classes, System.SysUtils,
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
    procedure EnsureTopmost;
    procedure SetTopmostBounds(const aLeft: Integer; const aTop: Integer; const aWidth: Integer;
      const aHeight: Integer);
  end;

const
  cLineSize = 10;
  cMouseSpaceTopLeft = 50;
  cMouseSpaceRightBottom = 50;

implementation

{$R *.dfm}

procedure TAxisArmForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.ExStyle := Params.ExStyle or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW;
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

procedure TAxisArmForm.SetTopmostBounds(const aLeft: Integer; const aTop: Integer; const aWidth: Integer;
  const aHeight: Integer);
var
  lHeight: Integer;
  lWidth: Integer;
begin
  lWidth := aWidth;
  if lWidth < 0 then
    lWidth := 0;

  lHeight := aHeight;
  if lHeight < 0 then
    lHeight := 0;

  SetWindowPos(Handle, HWND_TOPMOST, aLeft, aTop, lWidth, lHeight,
    SWP_NOACTIVATE or SWP_NOOWNERZORDER or SWP_SHOWWINDOW);
end;

procedure TAxisArmForm.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

end.
