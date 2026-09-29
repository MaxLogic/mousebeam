unit Crosshair;

interface

uses
  System.Types,
  Winapi.Windows,
  AxisArmForm;

type
  TArmSide = (asLeft, asTop, asRight, asBottom);

  // Owns the four arm windows that draw the crosshair around the mouse cursor: their geometry, z-order and color.
  TCrosshair = class
  private
    fArms: array[TArmSide] of TAxisArmForm;
    fLastCursorPos: TPoint;

    function ArmsAreTopmost: Boolean;
    procedure EnsureArmsTopmost;
    function IsArm(const aWnd: HWND): Boolean;
    function OverlapsArm(const aWnd: HWND): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Hide;
    procedure RefreshColor;
    procedure Show;
    procedure UpdatePosition;
  end;

const
  cLineSize = 10;
  cMouseSpaceTopLeft = 50;
  cMouseSpaceRightBottom = 50;

implementation

uses
  System.Win.Registry,
  Winapi.DwmApi,
  Vcl.Controls, Vcl.Forms, Vcl.Graphics;

constructor TCrosshair.Create;
var
  lSide: TArmSide;
begin
  inherited Create;
  fLastCursorPos := Point(-1, -1);
  for lSide := Low(TArmSide) to High(TArmSide) do
    fArms[lSide] := TAxisArmForm.Create(nil);
end;

destructor TCrosshair.Destroy;
var
  lArm: TAxisArmForm;
begin
  for lArm in fArms do
    lArm.Free;
  inherited;
end;

function TCrosshair.ArmsAreTopmost: Boolean;
var
  lCloaked: BOOL;
  lSeen: Integer;
  lWnd: HWND;
begin
  // Walks the z-order from the top without sending messages, so it is cheap enough for every tick. Only
  // windows that could cover an arm count; hidden helpers, minimized and cloaked windows are ignored.
  lSeen := 0;
  lWnd := GetTopWindow(0);
  while lWnd <> 0 do
  begin
    if IsArm(lWnd) then
    begin
      if not IsWindowVisible(lWnd) then
        Exit(False);
      Inc(lSeen);
      if lSeen = Length(fArms) then
        Exit(True);
    end
    else if IsWindowVisible(lWnd) and not IsIconic(lWnd) and OverlapsArm(lWnd) then
    begin
      lCloaked := False;
      if Failed(DwmGetWindowAttribute(lWnd, DWMWA_CLOAKED, @lCloaked, SizeOf(lCloaked))) or not lCloaked then
        Exit(False);
    end;
    lWnd := GetWindow(lWnd, GW_HWNDNEXT);
  end;
  Result := False;
end;

procedure TCrosshair.EnsureArmsTopmost;
var
  lArm: TAxisArmForm;
  lPosInfo: HDWP;
begin
  lPosInfo := BeginDeferWindowPos(Length(fArms));
  for lArm in fArms do
  begin
    if lPosInfo <> 0 then
      lPosInfo := lArm.DeferTopmost(lPosInfo);
  end;
  if lPosInfo <> 0 then
    EndDeferWindowPos(lPosInfo);
end;

procedure TCrosshair.Hide;
var
  lArm: TAxisArmForm;
begin
  // The arms are shown with SetWindowPos, which VCL's Visible does not track, so TForm.Hide would be a no-op.
  for lArm in fArms do
    ShowWindow(lArm.Handle, SW_HIDE);
end;

function TCrosshair.IsArm(const aWnd: HWND): Boolean;
var
  lArm: TAxisArmForm;
begin
  for lArm in fArms do
  begin
    if lArm.HandleAllocated and (lArm.Handle = aWnd) then
      Exit(True);
  end;
  Result := False;
end;

function TCrosshair.OverlapsArm(const aWnd: HWND): Boolean;
var
  lArm: TAxisArmForm;
  lRect: TRect;
begin
  if not GetWindowRect(aWnd, lRect) then
    Exit(True);

  for lArm in fArms do
  begin
    if lRect.IntersectsWith(lArm.BoundsRect) then
      Exit(True);
  end;
  Result := False;
end;

procedure TCrosshair.RefreshColor;
var
  lArm: TAxisArmForm;
  lColor: TColor;
  lRegistry: TRegistry;
begin
  // Windows color filtering (e.g. inverted colors) turns white arms black, so compensate for it.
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

        for lArm in fArms do
        begin
          if lArm.Color <> lColor then
            lArm.Color := lColor;
        end;
      finally
        lRegistry.CloseKey;
      end;
    end;
  finally
    lRegistry.Free;
  end;
end;

procedure TCrosshair.Show;
begin
  fLastCursorPos := Point(-1, -1);
  UpdatePosition;
end;

procedure TCrosshair.UpdatePosition;
var
  lBounds: array[TArmSide] of TRect;
  lDesktopRect: TRect;
  lPoint: TPoint;
  lPosInfo: HDWP;
  lSide: TArmSide;
begin
  lPoint := Mouse.CursorPos;
  if lPoint = fLastCursorPos then
  begin
    if not ArmsAreTopmost then
      EnsureArmsTopmost;
    Exit;
  end;

  // Each arm spans the whole desktop and only its position follows the cursor, so moving the mouse never
  // resizes the layered windows. The parts beyond the desktop edge are off screen.
  lDesktopRect := Screen.DesktopRect;
  lBounds[asLeft] := Bounds(lPoint.X - cMouseSpaceTopLeft - lDesktopRect.Width, lPoint.Y,
    lDesktopRect.Width, cLineSize);
  lBounds[asRight] := Bounds(lPoint.X + cMouseSpaceRightBottom, lPoint.Y, lDesktopRect.Width, cLineSize);
  lBounds[asTop] := Bounds(lPoint.X, lPoint.Y - cMouseSpaceTopLeft - lDesktopRect.Height, cLineSize,
    lDesktopRect.Height);
  lBounds[asBottom] := Bounds(lPoint.X, lPoint.Y + cMouseSpaceRightBottom, cLineSize, lDesktopRect.Height);

  lPosInfo := BeginDeferWindowPos(Length(fArms));
  for lSide := Low(TArmSide) to High(TArmSide) do
  begin
    if lPosInfo <> 0 then
      lPosInfo := fArms[lSide].DeferTopmostBounds(lPosInfo, lBounds[lSide]);
  end;

  if (lPosInfo <> 0) and EndDeferWindowPos(lPosInfo) then
    fLastCursorPos := lPoint;
end;

end.
