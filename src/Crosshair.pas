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
    procedure RefreshColor(const aSwapColors: Boolean);
    procedure Show;
    procedure UpdatePosition;
  end;

const
  cLineSize = 10;
  cMouseSpaceTopLeft = 50;
  cMouseSpaceRightBottom = 50;

implementation

uses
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

function ReadDwordOrDefault(const aKey: HKEY; const aName: string; const aDefault: DWORD): DWORD;
var
  lData, lDataSize, lDataType: DWORD;
begin
  lData := 0;
  lDataSize := SizeOf(lData);
  if (RegQueryValueEx(aKey, PChar(aName), nil, @lDataType, @lData, @lDataSize) = ERROR_SUCCESS) and
    (lDataType = REG_DWORD) and (lDataSize = SizeOf(lData)) then
    Result := lData
  else
    Result := aDefault;
end;

function ChooseArmColor(const aFilterActive, aFilterType: DWORD; const aHighContrast: Boolean;
  const aWindowColor: COLORREF; const aSwapColors: Boolean): TColor;
const
  cFilterInverted = 1;
  cFilterGrayscaleInverted = 2;
begin
  if aHighContrast then
  begin
    // Contrast against the unfiltered HC window background. Inverting both colors preserves contrast.
    if (299 * GetRValue(aWindowColor) + 587 * GetGValue(aWindowColor) +
      114 * GetBValue(aWindowColor)) >= 128000 then
      Result := clBlack
    else
      Result := clWhite;
  end

  // Grayscale and color-vision correction filters preserve black/white; only inversion swaps them.
  else if (aFilterActive = 1) and
    ((aFilterType = cFilterInverted) or (aFilterType = cFilterGrayscaleInverted)) then
    Result := clBlack
  else
    Result := clWhite;
  if aSwapColors then
  begin
    if Result = clWhite then
      Result := clBlack
    else
      Result := clWhite;
  end;
end;

procedure TCrosshair.RefreshColor(const aSwapColors: Boolean);
var
  lArm: TAxisArmForm;
  lColor: TColor;
  lFilterActive, lFilterType: DWORD;
  lHighContrast: HIGHCONTRAST;
  lHighContrastOn: Boolean;
  lKey: HKEY;
begin
  // Missing, unreadable or malformed values mean no known inversion; always apply a color.
  lFilterActive := 0;
  lFilterType := 0;
  if RegOpenKeyEx(HKEY_CURRENT_USER, 'Software\Microsoft\ColorFiltering', 0, KEY_QUERY_VALUE, lKey) =
    ERROR_SUCCESS then
  begin
    try
      lFilterActive := ReadDwordOrDefault(lKey, 'Active', 0);
      lFilterType := ReadDwordOrDefault(lKey, 'FilterType', 0);
    finally
      RegCloseKey(lKey);
    end;
  end;

  lHighContrast := Default(HIGHCONTRAST);
  lHighContrast.cbSize := SizeOf(lHighContrast);
  lHighContrastOn := SystemParametersInfo(SPI_GETHIGHCONTRAST, SizeOf(lHighContrast), @lHighContrast, 0) and
    ((lHighContrast.dwFlags and HCF_HIGHCONTRASTON) <> 0);
  lColor := ChooseArmColor(lFilterActive, lFilterType, lHighContrastOn, GetSysColor(COLOR_WINDOW), aSwapColors);
  for lArm in fArms do
  begin
    if lArm.Color <> lColor then
      lArm.Color := lColor;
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
