object SettingsForm: TSettingsForm
  Left = 0
  Top = 0
  AlphaBlendValue = 128
  BorderStyle = bsDialog
  Caption = 'xMouse Settings'
  ClientHeight = 252
  ClientWidth = 180
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  OldCreateOrder = False
  Padding.Left = 8
  Padding.Top = 8
  Padding.Right = 8
  Padding.Bottom = 8
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 17
  object fColorBox: TColorListBox
    AlignWithMargins = True
    Left = 8
    Top = 8
    Width = 164
    Height = 194
    Margins.Left = 0
    Margins.Top = 0
    Margins.Right = 0
    Margins.Bottom = 8
    Align = alClient
    Style = [cbStandardColors, cbExtendedColors, cbPrettyNames, cbCustomColors]
    ItemHeight = 16
    TabOrder = 0
  end
  object fOkButton: TBitBtn
    AlignWithMargins = True
    Left = 8
    Top = 210
    Width = 164
    Height = 34
    Margins.Left = 0
    Margins.Top = 0
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alBottom
    TabOrder = 1
    Kind = bkOK
  end
end
