object frmGestaoTitulos: TfrmGestaoTitulos
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Gest'#227'o de Contas a Pagar e a Receber'
  ClientHeight = 480
  ClientWidth = 960
  Color = 16447734
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 4665627
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 17
  object lblOperacao: TLabel
    Left = 20
    Top = 12
    Width = 58
    Height = 17
    Caption = 'Opera'#231#227'o'
  end
  object lblSituacao: TLabel
    Left = 205
    Top = 12
    Width = 49
    Height = 17
    Caption = 'Situa'#231#227'o'
  end
  object lblInicio: TLabel
    Left = 390
    Top = 12
    Width = 86
    Height = 17
    Caption = 'Vencimento de'
  end
  object lblFim: TLabel
    Left = 580
    Top = 12
    Width = 89
    Height = 17
    Caption = 'Vencimento at'#233
  end
  object lblOriginal: TLabel
    Left = 22
    Top = 325
    Width = 175
    Height = 18
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = 'Valor original'
    ShowHint = True
  end
  object valorOriginal: TLabel
    Left = 22
    Top = 345
    Width = 175
    Height = 25
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = '-'
    ShowHint = True
    Font.Color = 4665627
    Font.Name = 'Segoe UI'
    Font.Height = -17
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblPago: TLabel
    Left = 206
    Top = 325
    Width = 175
    Height = 18
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = 'Pago acumulado'
    ShowHint = True
  end
  object valorPago: TLabel
    Left = 206
    Top = 345
    Width = 175
    Height = 25
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = '-'
    ShowHint = True
    Font.Color = 5207808
    Font.Name = 'Segoe UI'
    Font.Height = -17
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblJuros: TLabel
    Left = 390
    Top = 325
    Width = 175
    Height = 18
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = 'Juros pendentes'
    ShowHint = True
  end
  object valorJuros: TLabel
    Left = 390
    Top = 345
    Width = 175
    Height = 25
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = '-'
    ShowHint = True
    Font.Color = 4665627
    Font.Name = 'Segoe UI'
    Font.Height = -17
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblSaldo: TLabel
    Left = 574
    Top = 325
    Width = 175
    Height = 18
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = 'Saldo principal'
    ShowHint = True
  end
  object valorSaldo: TLabel
    Left = 574
    Top = 345
    Width = 175
    Height = 25
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = '-'
    ShowHint = True
    Font.Color = 11162880
    Font.Name = 'Segoe UI'
    Font.Height = -17
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblTotal: TLabel
    Left = 758
    Top = 325
    Width = 175
    Height = 18
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = 'Total em aberto'
    ShowHint = True
  end
  object valorTotal: TLabel
    Left = 758
    Top = 345
    Width = 175
    Height = 25
    AutoSize = False
    EllipsisPosition = epEndEllipsis
    Caption = '-'
    ShowHint = True
    Font.Color = 4665627
    Font.Name = 'Segoe UI'
    Font.Height = -17
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblProgresso: TLabel
    Left = 22
    Top = 376
    Caption = 'Principal quitado'
  end
  object barraPrincipal: TProgressBar
    Left = 22
    Top = 398
    Width = 916
    Height = 12
    Max = 10000
    TabStop = False
  end
  object cbOperacao: TComboBox
    Left = 20
    Top = 34
    Width = 168
    Height = 25
    Style = csDropDownList
    TabOrder = 0
    Items.Strings = (
      'Todas'
      'A pagar'
      'A receber')
  end
  object cbSituacao: TComboBox
    Left = 205
    Top = 34
    Width = 168
    Height = 25
    Style = csDropDownList
    TabOrder = 1
    Items.Strings = (
      'Todas'
      'Em aberto'
      'Vencido'
      'Vence hoje'
      'A vencer'
      'Baixado'
      'Cancelado'
      'Parcial'
      'Com baixa ativa')
  end
  object dtInicio: TDateTimePicker
    Left = 390
    Top = 34
    Width = 173
    Height = 25
    Date = 46374.000000000000000000
    Format = 'dd/MM/yyyy'
    Time = 0.835671400462160800
    ShowCheckbox = True
    Checked = False
    TabOrder = 2
  end
  object dtFim: TDateTimePicker
    Left = 580
    Top = 34
    Width = 173
    Height = 25
    Date = 46374.000000000000000000
    Format = 'dd/MM/yyyy'
    Time = 0.835671435183030600
    ShowCheckbox = True
    Checked = False
    TabOrder = 3
  end
  object btnBuscar: TButton
    Left = 780
    Top = 30
    Width = 160
    Height = 32
    Caption = '&Buscar'
    TabOrder = 4
    OnClick = btnBuscarClick
  end
  object lblOrigem: TLabel
    Left = 20
    Top = 80
    Caption = 'Origem'
  end
  object cbOrigem: TComboBox
    Left = 84
    Top = 76
    Width = 180
    Style = csDropDownList
    Items.Strings = (
      'Todas'
      'Manual'
      'Pedido de venda')
  end
  object lblPedido: TLabel
    Left = 285
    Top = 80
    Caption = 'Pedido'
  end
  object edPedido: TEdit
    Left = 346
    Top = 76
    Width = 130
    NumbersOnly = True
    MaxLength = 10
  end
  object gridTitulos: TDBGrid
    Left = 20
    Top = 116
    Width = 920
    Height = 200
    DataSource = dsLancamentos
    Options = [dgTitles, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgAlwaysShowSelection, dgTitleClick]
    ReadOnly = True
    TabOrder = 5
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = 4665627
    TitleFont.Height = -13
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    OnDrawColumnCell = gridTitulosDrawColumnCell
    Columns = <
      item
        FieldName = 'ORIGEM'
        Title.Caption = 'Origem'
        Width = 51
        Visible = True
      end
      item
        FieldName = 'PEDIDO_ID'
        Title.Caption = 'Pedido'
        Width = 48
        Visible = True
      end
      item
        FieldName = 'PARCELAMENTO'
        Title.Caption = 'Parcela'
        Width = 50
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'NUMERO_DOCUMENTO'
        Title.Caption = 'Documento'
        Width = 101
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'TIPO'
        Title.Caption = 'Opera'#231#227'o'
        Width = 68
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PESSOA'
        Title.Caption = 'Cliente / Fornecedor'
        Width = 131
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DATA_VENCIMENTO'
        Title.Caption = 'Vencimento'
        Width = 81
        Visible = True
      end
      item
        Alignment = taRightJustify
        Expanded = False
        FieldName = 'VALOR_ORIGINAL'
        Title.Caption = 'Original'
        Width = 82
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'VALOR_PAGO'
        Title.Caption = 'Pago'
        Width = 80
        Visible = True
      end
      item
        FieldName = 'SALDO_PRINCIPAL'
        Title.Caption = 'Saldo'
        Width = 80
        Visible = True
      end
      item
        FieldName = 'STATUS'
        Title.Caption = 'Situa'#231#227'o'
        Width = 103
        Visible = True
      end>
  end
  object btnBaixar: TButton
    Left = 20
    Top = 428
    Width = 160
    Height = 32
    Caption = 'Baixar &t'#237'tulo'
    TabOrder = 6
    OnClick = btnBaixarClick
  end
  object btnValidarBoleto: TButton
    Left = 192
    Top = 428
    Width = 160
    Height = 32
    Caption = 'Preparar b&oleto'
    TabOrder = 7
    OnClick = btnValidarBoletoClick
  end
  object btnEstorno: TButton
    Left = 364
    Top = 428
    Width = 160
    Height = 32
    Caption = '&Estornar baixa'
    TabOrder = 8
    OnClick = EstornoClick
  end
  object btnHistorico: TButton
    Left = 536
    Top = 428
    Width = 160
    Height = 32
    Caption = '&Hist'#243'rico'
    TabOrder = 9
    OnClick = HistoricoClick
  end
  object btnFechar: TButton
    Left = 812
    Top = 428
    Width = 128
    Height = 32
    Cancel = True
    Caption = '&Fechar'
    ModalResult = 2
    TabOrder = 10
  end
  object qryLancamentos: TFDQuery
    Connection = DataModule2.FDConnection1
    Left = 680
    Top = 246
  end
  object dsLancamentos: TDataSource
    DataSet = qryLancamentos
    OnDataChange = dsLancamentosDataChange
    Left = 784
    Top = 246
  end
  object ACBrValidador1: TACBrValidador
    IgnorarChar = './-'
    Left = 488
    Top = 246
  end
  object ACBrBoleto1: TACBrBoleto
    Banco.TamanhoMaximoNossoNum = 10
    Banco.TipoCobranca = cobNenhum
    Banco.LayoutVersaoArquivo = 0
    Banco.LayoutVersaoLote = 0
    Banco.CasasDecimaisMoraJuros = 2
    Cedente.TipoInscricao = pJuridica
    Cedente.PIX.TipoChavePIX = tchNenhuma
    Cedente.IntegradoraBoleto = tibNenhum
    NumeroArquivo = 0
    Configuracoes.Arquivos.LogNivel = logNenhum
    Configuracoes.WebService.SSLHttpLib = httpOpenSSL
    Configuracoes.WebService.StoreName = 'My'
    Configuracoes.WebService.Ambiente = tawsHomologacao
    Configuracoes.WebService.Operacao = tpInclui
    Configuracoes.WebService.VersaoDF = '1.2'
    Left = 592
    Top = 246
  end
end
