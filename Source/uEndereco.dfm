object frmEndereco: TfrmEndereco
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Endere'#231'o'
  ClientHeight = 370
  ClientWidth = 660
  Color = 16381683
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 4731162
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnDestroy = FormDestroy
  TextHeight = 17
  object lblTipo: TLabel
    Left = 20
    Top = 18
    Width = 59
    Height = 17
    Caption = 'Finalidade'
  end
  object lblCEP: TLabel
    Left = 236
    Top = 18
    Width = 22
    Height = 17
    Caption = 'CEP'
  end
  object lblRua: TLabel
    Left = 20
    Top = 82
    Width = 70
    Height = 17
    Caption = 'Logradouro'
  end
  object lblNumero: TLabel
    Left = 510
    Top = 82
    Width = 48
    Height = 17
    Caption = 'N'#250'mero'
  end
  object lblComplemento: TLabel
    Left = 20
    Top = 146
    Width = 82
    Height = 17
    Caption = 'Complemento'
  end
  object lblBairro: TLabel
    Left = 332
    Top = 146
    Width = 35
    Height = 17
    Caption = 'Bairro'
  end
  object lblMunicipio: TLabel
    Left = 20
    Top = 210
    Width = 66
    Height = 17
    Caption = 'Munic'#237'pio *'
  end
  object lblUF: TLabel
    Left = 368
    Top = 210
    Width = 24
    Height = 17
    Caption = 'UF *'
  end
  object lblIBGE: TLabel
    Left = 468
    Top = 210
    Width = 73
    Height = 17
    Caption = 'C'#243'digo IBGE'
  end
  object lblAviso: TLabel
    Left = 20
    Top = 273
    Width = 620
    Height = 31
    AutoSize = False
    Caption = 
      'Informe oito d'#237'gitos para consultar o ViaCEP ou preencha manualm' +
      'ente.'
    WordWrap = True
  end
  object cbTipo: TComboBox
    Left = 20
    Top = 39
    Width = 200
    Height = 25
    Style = csDropDownList
    TabOrder = 0
  end
  object edCEP: TEdit
    Left = 236
    Top = 39
    Width = 190
    Height = 25
    MaxLength = 9
    TabOrder = 1
  end
  object edRua: TEdit
    Left = 20
    Top = 103
    Width = 476
    Height = 25
    MaxLength = 120
    TabOrder = 2
  end
  object edNumero: TEdit
    Left = 510
    Top = 103
    Width = 130
    Height = 25
    MaxLength = 12
    TabOrder = 3
  end
  object edComplemento: TEdit
    Left = 20
    Top = 167
    Width = 296
    Height = 25
    MaxLength = 60
    TabOrder = 4
  end
  object edBairro: TEdit
    Left = 332
    Top = 167
    Width = 308
    Height = 25
    MaxLength = 60
    TabOrder = 5
  end
  object edMunicipio: TEdit
    Left = 20
    Top = 231
    Width = 332
    Height = 25
    MaxLength = 80
    TabOrder = 6
  end
  object edUF: TEdit
    Left = 368
    Top = 231
    Width = 84
    Height = 25
    CharCase = ecUpperCase
    MaxLength = 2
    TabOrder = 7
  end
  object edIBGE: TEdit
    Left = 468
    Top = 231
    Width = 172
    Height = 25
    MaxLength = 7
    TabOrder = 8
  end
  object btnConsultar: TButton
    Left = 440
    Top = 35
    Width = 200
    Height = 32
    Caption = 'Consultar CEP'
    TabOrder = 9
    OnClick = Consultar
  end
  object btnAplicar: TButton
    Left = 366
    Top = 320
    Width = 132
    Height = 32
    Caption = 'Aplicar'
    TabOrder = 10
    OnClick = Aplicar
  end
  object btnCancelar: TButton
    Left = 508
    Top = 320
    Width = 132
    Height = 32
    Cancel = True
    Caption = 'Cancelar'
    ModalResult = 2
    TabOrder = 11
  end
  object espera: TTimer
    Enabled = False
    Interval = 450
    OnTimer = Consultar
    Left = 20
    Top = 310
  end
end
