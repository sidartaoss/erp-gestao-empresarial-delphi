object frmPedidos: TfrmPedidos
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Pedidos de venda'
  ClientHeight = 624
  ClientWidth = 960
  Color = 16381683
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 4731162
  Font.Height = -14
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  OnCloseQuery = ConfirmarSaida
  OnCreate = Iniciar
  OnShow = AoExibir
  TextHeight = 19
  object lblBusca: TLabel
    Left = 18
    Top = 10
    Width = 179
    Height = 19
    Caption = 'N'#250'mero do pedido ou cliente'
  end
  object lblFiltro: TLabel
    Left = 239
    Top = 10
    Width = 51
    Height = 19
    Caption = 'Situa'#231#227'o'
  end
  object lblDe: TLabel
    Left = 383
    Top = 10
    Width = 68
    Height = 19
    Caption = 'Emiss'#227'o de'
  end
  object lblAte: TLabel
    Left = 531
    Top = 10
    Width = 72
    Height = 19
    Caption = 'Emiss'#227'o at'#233
  end
  object Titulo: TLabel
    Left = 18
    Top = 218
    Width = 138
    Height = 23
    Caption = 'Dados do pedido'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 7823616
    Font.Height = -17
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Resumo: TLabel
    Left = 336
    Top = 220
    Width = 606
    Height = 26
    Alignment = taRightJustify
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 4731162
    Font.Height = -14
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
  end
  object lblCliente: TLabel
    Left = 18
    Top = 249
    Width = 52
    Height = 19
    Caption = 'Cliente *'
  end
  object lblEmissao: TLabel
    Left = 404
    Top = 249
    Width = 59
    Height = 19
    Caption = 'Emiss'#227'o *'
  end
  object lblObs: TLabel
    Left = 564
    Top = 249
    Width = 72
    Height = 19
    Caption = 'Observa'#231#227'o'
  end
  object lblProduto: TLabel
    Left = 18
    Top = 313
    Width = 60
    Height = 19
    Caption = 'Produto *'
  end
  object lblQtd: TLabel
    Left = 388
    Top = 313
    Width = 72
    Height = 19
    Caption = 'Quantidade'
  end
  object lblPreco: TLabel
    Left = 500
    Top = 313
    Width = 113
    Height = 19
    Caption = 'Pre'#231'o unit'#225'rio (R$)'
  end
  object Ajuda: TLabel
    Left = 18
    Top = 531
    Width = 271
    Height = 19
    Caption = 'Selecione um pedido para consultar os itens.'
  end
  object Total: TLabel
    Left = 624
    Top = 528
    Width = 318
    Height = 20
    Alignment = taRightJustify
    AutoSize = False
    Caption = 'Total   R$ 0,00'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 7823616
    Font.Height = -17
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object PainelFinanceiro: TPanel
    Left = 18
    Top = 448
    Width = 924
    Height = 76
    BevelOuter = bvNone
    ParentBackground = False
    Color = clWhite
    ShowCaption = False
    object lblVenda: TLabel
      Left = 14
      Top = 9
      Width = 186
      Height = 28
      AutoSize = False
      Caption = 'Total do pedido'
    end
    object lblRecebido: TLabel
      Left = 207
      Top = 9
      Width = 186
      Height = 28
      AutoSize = False
      Caption = 'Recebido'
    end
    object lblSaldo: TLabel
      Left = 400
      Top = 9
      Width = 186
      Height = 28
      AutoSize = False
      Caption = 'Saldo a receber'
    end
    object ValorVenda: TLabel
      Left = 14
      Top = 33
      Width = 186
      Height = 28
      AutoSize = False
      Caption = ''
      ParentFont = False
      Font.Name = 'Segoe UI'
      Font.Height = -17
      Font.Style = [fsBold]
      Font.Color = $0048311A
    end
    object ValorRecebido: TLabel
      Left = 207
      Top = 33
      Width = 186
      Height = 28
      AutoSize = False
      Caption = ''
      ParentFont = False
      Font.Name = 'Segoe UI'
      Font.Height = -17
      Font.Style = [fsBold]
      Font.Color = $00436906
    end
    object ValorSaldo: TLabel
      Left = 400
      Top = 33
      Width = 186
      Height = 28
      AutoSize = False
      Caption = ''
      ParentFont = False
      Font.Name = 'Segoe UI'
      Font.Height = -17
      Font.Style = [fsBold]
      Font.Color = $00A3580B
    end
    object ParcelasPagas: TLabel
      Left = 599
      Top = 9
      Width = 224
      Height = 28
      AutoSize = False
      Caption = ''
    end
    object PercentualPago: TLabel
      Left = 825
      Top = 9
      Width = 85
      Height = 28
      AutoSize = False
      Caption = ''
      Alignment = taRightJustify
    end
    object Progresso: TProgressBar
      Left = 599
      Top = 40
      Width = 311
      Height = 14
      Max = 10000
      Smooth = True
    end
  end
  object Busca: TEdit
    Left = 18
    Top = 32
    Width = 211
    Height = 26
    MaxLength = 100
    TabOrder = 0
    OnKeyPress = BuscaKeyPress
  end
  object Filtro: TComboBox
    Left = 239
    Top = 32
    Width = 134
    Height = 26
    Style = csDropDownList
    TabOrder = 1
  end
  object De: TDateTimePicker
    Left = 383
    Top = 32
    Width = 138
    Height = 26
    Date = 46376.000000000000000000
    Format = 'dd/MM/yyyy'
    Time = 0.487182905089866800
    ShowCheckbox = True
    Checked = False
    TabOrder = 2
  end
  object Ate: TDateTimePicker
    Left = 531
    Top = 32
    Width = 138
    Height = 26
    Date = 46376.000000000000000000
    Format = 'dd/MM/yyyy'
    Time = 0.487183020835800600
    ShowCheckbox = True
    Checked = False
    TabOrder = 3
  end
  object Buscar: TButton
    Left = 679
    Top = 28
    Width = 70
    Height = 34
    Caption = 'Buscar'
    TabOrder = 4
    OnClick = BuscarClick
  end
  object Limpar: TButton
    Left = 759
    Top = 28
    Width = 70
    Height = 34
    Caption = 'Limpar'
    TabOrder = 5
    OnClick = LimparClick
  end
  object Novo: TButton
    Left = 839
    Top = 28
    Width = 103
    Height = 34
    Caption = 'Novo pedido'
    TabOrder = 6
    OnClick = NovoClick
  end
  object Pedidos: TListView
    Left = 18
    Top = 74
    Width = 924
    Height = 134
    Columns = <>
    ColumnClick = False
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 7
    ViewStyle = vsReport
    OnCustomDrawSubItem = PintarSituacao
    OnDblClick = EditarClick
    OnSelectItem = SelecionarPedido
  end
  object Cliente: TComboBox
    Left = 18
    Top = 271
    Width = 372
    Height = 26
    Style = csDropDownList
    TabOrder = 8
  end
  object Emissao: TDateTimePicker
    Left = 404
    Top = 271
    Width = 146
    Height = 26
    Date = 46376.000000000000000000
    Format = 'dd/MM/yyyy'
    Time = 0.487185590274748400
    TabOrder = 9
  end
  object NomeCliente: TEdit
    Left = 18
    Top = 271
    Width = 372
    Height = 26
    TabStop = False
    ReadOnly = True
    TabOrder = 10
    Visible = False
  end
  object DataPedido: TEdit
    Left = 404
    Top = 271
    Width = 146
    Height = 26
    TabStop = False
    ReadOnly = True
    TabOrder = 11
    Visible = False
  end
  object Obs: TEdit
    Left = 564
    Top = 271
    Width = 378
    Height = 26
    MaxLength = 500
    TabOrder = 12
  end
  object Produto: TComboBox
    Left = 18
    Top = 335
    Width = 356
    Height = 26
    Style = csDropDownList
    TabOrder = 13
    OnChange = EscolherProduto
  end
  object Qtd: TEdit
    Left = 388
    Top = 335
    Width = 100
    Height = 26
    MaxLength = 13
    TabOrder = 14
  end
  object Preco: TEdit
    Left = 500
    Top = 335
    Width = 132
    Height = 26
    MaxLength = 16
    TabOrder = 15
  end
  object Adicionar: TButton
    Left = 644
    Top = 330
    Width = 108
    Height = 34
    Caption = 'Adicionar'
    TabOrder = 16
    OnClick = AdicionarClick
  end
  object Ajustar: TButton
    Left = 758
    Top = 330
    Width = 88
    Height = 34
    Caption = 'Alterar'
    TabOrder = 17
    OnClick = AjustarClick
  end
  object Remover: TButton
    Left = 852
    Top = 330
    Width = 90
    Height = 34
    Caption = 'Remover'
    TabOrder = 18
    OnClick = RemoverClick
  end
  object Itens: TListView
    Left = 18
    Top = 376
    Width = 924
    Height = 142
    Columns = <>
    ColumnClick = False
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 19
    ViewStyle = vsReport
    OnDblClick = AjustarClick
  end
  object Editar: TButton
    Left = 18
    Top = 572
    Width = 94
    Height = 34
    Caption = 'Editar'
    TabOrder = 20
    OnClick = EditarClick
  end
  object Confirmar: TButton
    Left = 122
    Top = 572
    Width = 148
    Height = 34
    Caption = 'Confirmar pedido'
    TabOrder = 21
    OnClick = SituacaoClick
  end
  object CancelarPedido: TButton
    Left = 280
    Top = 572
    Width = 152
    Height = 34
    Caption = 'Cancelar pedido'
    TabOrder = 22
    OnClick = SituacaoClick
  end
  object Salvar: TButton
    Left = 510
    Top = 572
    Width = 162
    Height = 34
    Caption = 'Salvar rascunho'
    TabOrder = 23
    OnClick = SalvarClick
  end
  object btnGerar: TButton
    Left = 510
    Top = 572
    Width = 162
    Height = 34
    Caption = 'Gerar financeiro'
    Visible = False
    OnClick = FinanceiroClick
  end
  object Desfazer: TButton
    Left = 682
    Top = 572
    Width = 144
    Height = 34
    Caption = 'Descartar edi'#231#227'o'
    TabOrder = 24
    OnClick = DesfazerClick
  end
  object btnTitulos: TButton
    Left = 682
    Top = 572
    Width = 144
    Height = 34
    Caption = 'Consultar t'#237'tulos'
    Visible = False
    OnClick = FinanceiroClick
  end
  object Fechar: TButton
    Left = 836
    Top = 572
    Width = 106
    Height = 34
    Caption = 'Fechar'
    TabOrder = 25
    OnClick = FecharClick
  end
end
