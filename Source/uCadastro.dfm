object frmCadastro: TfrmCadastro
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Cadastros'
  ClientHeight = 638
  ClientWidth = 940
  Color = 16381683
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 4731162
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  OnDestroy = FormDestroy
  TextHeight = 17
  object pnlLista: TPanel
    Left = 0
    Top = 0
    Width = 940
    Height = 255
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    ShowCaption = False
    TabOrder = 0
    object lblBusca: TLabel
      Left = 20
      Top = 12
      Width = 116
      Height = 17
      Caption = 'Nome, CPF ou CNPJ'
    end
    object lblSituacao: TLabel
      Left = 434
      Top = 12
      Width = 49
      Height = 17
      Caption = 'Situa'#231#227'o'
    end
    object edBusca: TEdit
      Left = 20
      Top = 34
      Width = 400
      Height = 25
      MaxLength = 100
      TabOrder = 0
      OnKeyPress = BuscaKeyPress
    end
    object cbSituacao: TComboBox
      Left = 434
      Top = 34
      Width = 142
      Height = 25
      Style = csDropDownList
      TabOrder = 1
      Items.Strings = (
        'Todos'
        'Ativos'
        'Inativos')
    end
    object btnBuscar: TButton
      Left = 588
      Top = 30
      Width = 98
      Height = 32
      Caption = '&Buscar'
      TabOrder = 2
      OnClick = BuscarClick
    end
    object btnNovo: TButton
      Left = 802
      Top = 30
      Width = 118
      Height = 32
      Caption = '&Novo'
      TabOrder = 3
      OnClick = NovoClick
    end
    object grid: TDBGrid
      Left = 20
      Top = 74
      Width = 900
      Height = 166
      DataSource = dsPessoas
      Options = [dgTitles, dgColLines, dgRowLines, dgRowSelect, dgAlwaysShowSelection]
      ReadOnly = True
      TabOrder = 4
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = 4731162
      TitleFont.Height = -13
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
      OnDblClick = EditarClick
      Columns = <
        item
          Expanded = False
          FieldName = 'NOME_RAZAO'
          Title.Caption = 'Nome / Raz'#227'o social'
          Width = 302
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'CPF_CNPJ'
          Title.Caption = 'CPF / CNPJ'
          Width = 172
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'MUNICIPIO'
          Title.Caption = 'Munic'#237'pio'
          Width = 208
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'UF'
          Width = 52
          Visible = True
        end
        item
          Expanded = False
          FieldName = 'SITUACAO'
          Title.Caption = 'Situa'#231#227'o'
          Width = 118
          Visible = True
        end>
    end
  end
  object pnlDetalhes: TPanel
    Left = 0
    Top = 268
    Width = 940
    Height = 290
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    ShowCaption = False
    TabOrder = 1
    object lblDados: TLabel
      Left = 20
      Top = 9
      Width = 128
      Height = 21
      Caption = 'Dados cadastrais'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 7562496
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblNome: TLabel
      Left = 20
      Top = 42
      Width = 131
      Height = 17
      Caption = 'Nome / Raz'#227'o social *'
    end
    object lblFantasia: TLabel
      Left = 384
      Top = 42
      Width = 85
      Height = 17
      Caption = 'Nome fantasia'
    end
    object lblDoc: TLabel
      Left = 592
      Top = 42
      Width = 72
      Height = 17
      Caption = 'CPF / CNPJ *'
    end
    object lblIE: TLabel
      Left = 776
      Top = 42
      Width = 104
      Height = 17
      Caption = 'Inscri'#231#227'o estadual'
    end
    object lblTelefone: TLabel
      Left = 20
      Top = 101
      Width = 49
      Height = 17
      Caption = 'Telefone'
    end
    object lblEmail: TLabel
      Left = 208
      Top = 101
      Width = 36
      Height = 17
      Caption = 'E-mail'
    end
    object lblEnderecos: TLabel
      Left = 20
      Top = 159
      Width = 61
      Height = 17
      Caption = 'Endere'#231'os'
    end
    object edNome: TEdit
      Left = 20
      Top = 63
      Width = 350
      Height = 25
      MaxLength = 100
      TabOrder = 0
    end
    object edFantasia: TEdit
      Left = 384
      Top = 63
      Width = 194
      Height = 25
      MaxLength = 100
      TabOrder = 1
    end
    object edDoc: TEdit
      Left = 592
      Top = 63
      Width = 170
      Height = 25
      CharCase = ecUpperCase
      MaxLength = 18
      TabOrder = 2
    end
    object edIE: TEdit
      Left = 776
      Top = 63
      Width = 144
      Height = 25
      MaxLength = 20
      TabOrder = 3
    end
    object edTelefone: TEdit
      Left = 20
      Top = 122
      Width = 174
      Height = 25
      MaxLength = 20
      TabOrder = 4
    end
    object edEmail: TEdit
      Left = 208
      Top = 122
      Width = 370
      Height = 25
      MaxLength = 120
      TabOrder = 5
    end
    object lstEnderecos: TListBox
      Left = 20
      Top = 182
      Width = 900
      Height = 86
      ItemHeight = 17
      TabOrder = 6
      OnClick = SelecionarEndereco
      OnDblClick = AlterarEndereco
    end
    object btnAdicionar: TButton
      Left = 354
      Top = 149
      Width = 110
      Height = 28
      Caption = 'Adicionar'
      TabOrder = 7
      OnClick = AdicionarEndereco
    end
    object btnAlterar: TButton
      Left = 474
      Top = 149
      Width = 110
      Height = 28
      Caption = 'Alterar'
      TabOrder = 8
      OnClick = AlterarEndereco
    end
    object btnPrincipal: TButton
      Left = 594
      Top = 149
      Width = 188
      Height = 28
      Caption = 'Tornar principal'
      TabOrder = 9
      OnClick = PrincipalEndereco
    end
    object btnRemover: TButton
      Left = 792
      Top = 149
      Width = 128
      Height = 28
      Caption = 'Remover'
      TabOrder = 10
      OnClick = RemoverEndereco
    end
  end
  object btnEditar: TButton
    Left = 20
    Top = 578
    Width = 116
    Height = 32
    Caption = '&Editar'
    TabOrder = 2
    OnClick = EditarClick
  end
  object btnAtivo: TButton
    Left = 148
    Top = 578
    Width = 120
    Height = 32
    Caption = '&Inativar'
    TabOrder = 3
    OnClick = AtivoClick
  end
  object btnSalvar: TButton
    Left = 548
    Top = 578
    Width = 116
    Height = 32
    Caption = '&Salvar'
    TabOrder = 4
    OnClick = SalvarClick
  end
  object btnCancelar: TButton
    Left = 676
    Top = 578
    Width = 116
    Height = 32
    Caption = '&Cancelar'
    TabOrder = 5
    OnClick = CancelarClick
  end
  object btnFechar: TButton
    Left = 804
    Top = 578
    Width = 116
    Height = 32
    Caption = '&Fechar'
    TabOrder = 6
    OnClick = FecharClick
  end
  object qry: TFDQuery
    Left = 716
    Top = 16
  end
  object dsPessoas: TDataSource
    DataSet = qry
    OnDataChange = MudouRegistro
    Left = 752
    Top = 16
  end
end
