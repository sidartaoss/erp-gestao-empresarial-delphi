object frmFiscal: TfrmFiscal
  Caption = 'Emiss'#227'o e acompanhamento de NF-e'
  BorderStyle = bsDialog
  Position = poMainFormCenter
  ClientWidth = 968
  ClientHeight = 584
  Font.Name = 'Segoe UI'
  Font.Height = -14
  Color = $00F8F5F2
  OnShow = Recarregar
  object aviso: TPanel
    Left = 0
    Top = 0
    Width = 968
    Height = 44
    Caption = 'HOMOLOGA'#199#195'O     |     NF-e modelo 55     '#8226'     Sem valor fiscal'
    BevelOuter = bvNone
    ParentBackground = False
    Color = $00503118
    Font.Color = clWhite
    Font.Style = [fsBold]
  end
  object le: TLabel
    Left = 18
    Top = 55
    Width = 320
    Height = 22
    Caption = 'Empresa emitente'
    AutoSize = False
    Font.Style = [fsBold]
    Font.Color = $00503118
  end
  object cert: TLabel
    Left = 365
    Top = 55
    Width = 580
    Height = 22
    Caption = 'Certificado'
    AutoSize = False
    Font.Style = [fsBold]
    Font.Color = $00503118
  end
  object empresa: TComboBox
    Left = 18
    Top = 78
    Width = 560
    Height = 30
    Style = csDropDownList
    OnChange = Exibir
  end
  object atualizar: TButton
    Left = 590
    Top = 74
    Width = 150
    Height = 34
    Caption = 'Atualizar'
    OnClick = Recarregar
  end
  object status: TButton
    Left = 750
    Top = 74
    Width = 200
    Height = 34
    Caption = 'Status da SEFAZ'
    OnClick = Executar
  end
  object lista: TFDQuery
    Left = 860
    Top = 8
    AfterScroll = Navegar
  end
  object origem: TDataSource
    Left = 904
    Top = 8
    DataSet = lista
  end
  object pedidos: TDBGrid
    Left = 18
    Top = 122
    Width = 932
    Height = 142
    DataSource = origem
    ReadOnly = True
    Options = [dgTitles, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgAlwaysShowSelection]
    Columns = <
      item
        FieldName = 'ID'
        Title.Caption = 'Pedido'
        Width = 72
      end
      item
        FieldName = 'EMISSAO'
        Title.Caption = 'Emiss'#227'o'
        Width = 105
      end
      item
        FieldName = 'CLIENTE'
        Title.Caption = 'Cliente'
        Width = 320
      end
      item
        FieldName = 'TOTAL'
        Title.Caption = 'Total (R$)'
        Width = 125
      end
      item
        FieldName = 'NUMERO'
        Title.Caption = 'NF-e'
        Width = 78
      end
      item
        FieldName = 'ESTADO'
        Title.Caption = 'Situa'#231#227'o fiscal'
        Width = 173
      end>
  end
  object situacao: TLabel
    Left = 18
    Top = 279
    Width = 240
    Height = 22
    Caption = 'Sem nota'
    AutoSize = False
    Font.Style = [fsBold]
    Font.Color = $00503118
  end
  object dados: TLabel
    Left = 270
    Top = 279
    Width = 680
    Height = 22
    Caption = 'N'#250'mero, s'#233'rie e protocolo'
    AutoSize = False
    Font.Style = [fsBold]
    Font.Color = $00503118
  end
  object chaveAcesso: TEdit
    Left = 18
    Top = 306
    Width = 932
    Height = 29
    ReadOnly = True
    TabStop = False
  end
  object requisitos: TLabel
    Left = 18
    Top = 349
    Width = 930
    Height = 22
    Caption = 'Pr'#233'-requisitos'
    AutoSize = False
    Font.Style = [fsBold]
    Font.Color = $00503118
  end
  object lh: TLabel
    Left = 18
    Top = 378
    Width = 690
    Height = 22
    Caption = 'Hist'#243'rico da NF-e    '#8226'    '#218'ltimos retornos primeiro'
    AutoSize = False
    Font.Style = [fsBold]
    Font.Color = $00503118
  end
  object btnTestes: TButton
    Left = 742
    Top = 370
    Width = 208
    Height = 30
    Caption = 'Hist'#243'rico de testes locais'
    OnClick = Executar
  end
  object detalhes: TMemo
    Left = 18
    Top = 403
    Width = 932
    Height = 103
    ReadOnly = True
    ScrollBars = ssVertical
  end
  object previa: TButton
    Left = 18
    Top = 528
    Width = 112
    Height = 34
    Caption = 'Pr'#233'via XML'
    OnClick = Executar
    Font.Style = [fsBold]
  end
  object gerar: TButton
    Left = 138
    Top = 528
    Width = 130
    Height = 34
    Caption = 'Gerar e validar'
    OnClick = Executar
  end
  object enviar: TButton
    Left = 276
    Top = 528
    Width = 115
    Height = 34
    Caption = 'Enviar NF-e'
    OnClick = Executar
    Font.Style = [fsBold]
  end
  object consultar: TButton
    Left = 399
    Top = 528
    Width = 100
    Height = 34
    Caption = 'Consultar'
    OnClick = Executar
  end
  object exportar: TButton
    Left = 507
    Top = 528
    Width = 116
    Height = 34
    Caption = 'Exportar XML'
    OnClick = Executar
  end
  object danfe: TButton
    Left = 631
    Top = 528
    Width = 108
    Height = 34
    Caption = 'DANFE PDF'
    OnClick = Executar
  end
  object cancelar: TButton
    Left = 747
    Top = 528
    Width = 116
    Height = 34
    Caption = 'Cancelar NF-e'
    OnClick = Executar
  end
  object fechar: TButton
    Left = 871
    Top = 528
    Width = 79
    Height = 34
    Caption = 'Fechar'
    Cancel = True
    ModalResult = 2
  end
end
