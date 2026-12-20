object frmCatalogo: TfrmCatalogo
  Caption = 'Produtos e tributa'#231#227'o'
  Position = poMainFormCenter
  BorderStyle = bsDialog
  ClientWidth = 954
  ClientHeight = 602
  Color = $00F9F6F3
  Font.Name = 'Segoe UI'
  Font.Height = -14
  Font.Color = $0048311A
  OnCreate = Iniciar
  OnCloseQuery = ConfirmarSaida
  object lbl1: TLabel
    Left = 20
    Top = 12
    Width = 100
    Height = 18
    Caption = 'Cadastro'
  end
  object Modo: TComboBox
    Left = 20
    Top = 35
    Width = 228
    Height = 26
    Style = csDropDownList
    OnChange = Trocar
  end
  object lbl2: TLabel
    Left = 264
    Top = 12
    Width = 100
    Height = 18
    Caption = 'Pesquisa'
  end
  object Busca: TEdit
    Left = 264
    Top = 35
    Width = 408
    Height = 26
    MaxLength = 120
    OnKeyPress = TeclaBusca
  end
  object Buscar: TButton
    Left = 688
    Top = 31
    Width = 112
    Height = 34
    Caption = 'Buscar'
    OnClick = Consultar
  end
  object Novo: TButton
    Left = 820
    Top = 31
    Width = 114
    Height = 34
    Caption = 'Novo'
    OnClick = Incluir
  end
  object Grade: TDBGrid
    Left = 20
    Top = 82
    Width = 914
    Height = 235
    ReadOnly = True
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgAlwaysShowSelection]
    OnDblClick = Alterar
  end
  object Produto: TPanel
    Left = 20
    Top = 334
    Width = 914
    Height = 194
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    ShowCaption = False
    object lbl3: TLabel
      Left = 14
      Top = 8
      Width = 100
      Height = 18
      Caption = 'C'#243'digo *'
    end
    object Codigo: TEdit
      Left = 14
      Top = 31
      Width = 156
      Height = 26
      MaxLength = 30
    end
    object lbl4: TLabel
      Left = 184
      Top = 8
      Width = 100
      Height = 18
      Caption = 'Descri'#231#227'o *'
    end
    object Descricao: TEdit
      Left = 184
      Top = 31
      Width = 476
      Height = 26
      MaxLength = 120
    end
    object lbl5: TLabel
      Left = 674
      Top = 8
      Width = 100
      Height = 18
      Caption = 'GTIN'
    end
    object GTIN: TEdit
      Left = 674
      Top = 31
      Width = 222
      Height = 26
      MaxLength = 14
    end
    object lbl6: TLabel
      Left = 14
      Top = 68
      Width = 100
      Height = 18
      Caption = 'Unidade *'
    end
    object Unidade: TComboBox
      Left = 14
      Top = 91
      Width = 156
      Height = 26
      Style = csDropDownList
    end
    object lbl7: TLabel
      Left = 184
      Top = 68
      Width = 100
      Height = 18
      Caption = 'Grupo tribut'#225'rio *'
    end
    object Grupo: TComboBox
      Left = 184
      Top = 91
      Width = 300
      Height = 26
      Style = csDropDownList
    end
    object lbl8: TLabel
      Left = 498
      Top = 68
      Width = 100
      Height = 18
      Caption = 'Pre'#231'o de venda (R$) *'
    end
    object Preco: TEdit
      Left = 498
      Top = 91
      Width = 162
      Height = 26
      MaxLength = 16
    end
    object lbl9: TLabel
      Left = 674
      Top = 68
      Width = 100
      Height = 18
      Caption = 'Situa'#231#227'o'
    end
    object Situacao: TComboBox
      Left = 674
      Top = 91
      Width = 222
      Height = 26
      Style = csDropDownList
    end
    object lbl10: TLabel
      Left = 14
      Top = 128
      Width = 100
      Height = 18
      Caption = 'NCM *'
    end
    object NCM: TEdit
      Left = 14
      Top = 151
      Width = 156
      Height = 26
      MaxLength = 8
    end
    object lbl11: TLabel
      Left = 184
      Top = 128
      Width = 100
      Height = 18
      Caption = 'CEST'
    end
    object CEST: TEdit
      Left = 184
      Top = 151
      Width = 156
      Height = 26
      MaxLength = 7
    end
    object lbl12: TLabel
      Left = 354
      Top = 128
      Width = 100
      Height = 18
      Caption = 'Origem da mercadoria *'
    end
    object Origem: TComboBox
      Left = 354
      Top = 151
      Width = 542
      Height = 26
      Style = csDropDownList
    end
  end
  object Auxiliar: TPanel
    Left = 20
    Top = 334
    Width = 914
    Height = 194
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    ShowCaption = False
    object lbl13: TLabel
      Left = 14
      Top = 16
      Width = 100
      Height = 18
      Caption = 'Descri'#231#227'o *'
    end
    object Nome: TEdit
      Left = 14
      Top = 39
      Width = 560
      Height = 26
      MaxLength = 60
    end
    object lbl14: TLabel
      Left = 594
      Top = 16
      Width = 100
      Height = 18
      Caption = 'Sigla *'
    end
    object Sigla: TEdit
      Left = 594
      Top = 39
      Width = 150
      Height = 26
      MaxLength = 6
    end
  end
  object Regra: TPanel
    Left = 20
    Top = 334
    Width = 914
    Height = 194
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    ShowCaption = False
    object lbl15: TLabel
      Left = 14
      Top = 8
      Width = 100
      Height = 18
      Caption = 'Grupo tribut'#225'rio *'
    end
    object GrupoRegra: TComboBox
      Left = 14
      Top = 31
      Width = 316
      Height = 26
      Style = csDropDownList
    end
    object lbl16: TLabel
      Left = 346
      Top = 8
      Width = 100
      Height = 18
      Caption = 'Regime *'
    end
    object Regime: TComboBox
      Left = 346
      Top = 31
      Width = 200
      Height = 26
      Style = csDropDownList
      OnChange = MudarRegime
    end
    object lbl17: TLabel
      Left = 562
      Top = 8
      Width = 100
      Height = 18
      Caption = 'Opera'#231#227'o *'
    end
    object Operacao: TComboBox
      Left = 562
      Top = 31
      Width = 334
      Height = 26
      Style = csDropDownList
    end
    object lbl18: TLabel
      Left = 14
      Top = 68
      Width = 100
      Height = 18
      Caption = 'UF origem *'
    end
    object UFOrigem: TComboBox
      Left = 14
      Top = 91
      Width = 146
      Height = 26
      Style = csDropDownList
    end
    object lbl19: TLabel
      Left = 176
      Top = 68
      Width = 100
      Height = 18
      Caption = 'UF destino *'
    end
    object UFDestino: TComboBox
      Left = 176
      Top = 91
      Width = 146
      Height = 26
      Style = csDropDownList
    end
    object lbl20: TLabel
      Left = 338
      Top = 68
      Width = 100
      Height = 18
      Caption = 'In'#237'cio (dd/mm/aaaa) *'
    end
    object Inicio: TEdit
      Left = 338
      Top = 91
      Width = 222
      Height = 26
      MaxLength = 10
    end
    object lbl21: TLabel
      Left = 576
      Top = 68
      Width = 100
      Height = 18
      Caption = 'Fim (vazio = sem t'#233'rmino)'
    end
    object Fim: TEdit
      Left = 576
      Top = 91
      Width = 320
      Height = 26
      MaxLength = 10
    end
    object lbl22: TLabel
      Left = 14
      Top = 128
      Width = 100
      Height = 18
      Caption = 'CFOP *'
    end
    object CFOP: TEdit
      Left = 14
      Top = 151
      Width = 146
      Height = 26
      MaxLength = 4
    end
    object lbl23: TLabel
      Left = 176
      Top = 128
      Width = 100
      Height = 18
      Caption = 'CST'
    end
    object CST: TEdit
      Left = 176
      Top = 151
      Width = 146
      Height = 26
      MaxLength = 2
    end
    object lbl24: TLabel
      Left = 338
      Top = 128
      Width = 100
      Height = 18
      Caption = 'CSOSN'
    end
    object CSOSN: TEdit
      Left = 338
      Top = 151
      Width = 146
      Height = 26
      MaxLength = 3
    end
    object lbl25: TLabel
      Left = 500
      Top = 128
      Width = 100
      Height = 18
      Caption = 'Al'#237'quota de ICMS (%) *'
    end
    object Aliquota: TEdit
      Left = 500
      Top = 151
      Width = 224
      Height = 26
      MaxLength = 6
    end
  end
  object Editar: TButton
    Left = 20
    Top = 548
    Width = 114
    Height = 34
    Caption = 'Editar'
    OnClick = Alterar
  end
  object Salvar: TButton
    Left = 556
    Top = 548
    Width = 114
    Height = 34
    Caption = 'Salvar'
    OnClick = Gravar
  end
  object Cancelar: TButton
    Left = 688
    Top = 548
    Width = 112
    Height = 34
    Caption = 'Cancelar'
    OnClick = Desfazer
  end
  object Fechar: TButton
    Left = 820
    Top = 548
    Width = 114
    Height = 34
    Caption = 'Fechar'
    OnClick = Encerrar
  end
end
