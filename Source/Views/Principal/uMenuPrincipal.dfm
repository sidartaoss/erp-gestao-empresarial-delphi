object frmMenuPrincipal: TfrmMenuPrincipal
  Caption = 'ERP Empresarial'
  BorderStyle = bsSingle
  BorderIcons = [biSystemMenu, biMinimize]
  ClientWidth = 960
  ClientHeight = 500
  Color = $00F9F6F3
  Font.Name = 'Segoe UI'
  Font.Height = -14
  Font.Color = $0048311A
  Position = poScreenCenter
  Menu = menu
  OnActivate = FormActivate
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 960
    Height = 106
    BevelOuter = bvNone
    ParentBackground = False
    Color = $0048311A
    ShowCaption = False
      object lblNome: TLabel
        Left = 28
        Top = 16
        Width = 160
        Height = 24
        Caption = 'ERP Empresarial'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -29
        Font.Color = clWhite
        Font.Style = [fsBold]
      end
      object lblSub: TLabel
        Left = 30
        Top = 61
        Width = 160
        Height = 24
        Caption = 'Menu principal'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -15
        Font.Color = $00E6D5BD
        Font.Style = []
      end
      object btnPedidos: TButton
        Left = 381
        Top = 34
        Width = 198
        Height = 38
        Caption = 'Pedidos de venda (F7)'
        OnClick = AbrirPedidos
      end
      object lblEmpresa: TLabel
        Left = 732
        Top = 43
        Width = 160
        Height = 24
        Caption = 'Empresa de demonstra'#231#227'o'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -15
        Font.Color = clWhite
        Font.Style = []
      end
  end
  object pnlFinanceiro: TPanel
    Left = 24
    Top = 130
    Width = 312
    Height = 300
    BevelOuter = bvNone
    ParentBackground = False
    Color = clWhite
    ShowCaption = False
      object lblFin: TLabel
        Left = 20
        Top = 15
        Width = 160
        Height = 24
        Caption = 'Financeiro'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -21
        Font.Color = $00736500
        Font.Style = [fsBold]
      end
      object btnTitulos: TButton
        Left = 18
        Top = 48
        Width = 276
        Height = 31
        Action = actTitulos
        TabOrder = 0
      end
      object btnPagar: TButton
        Left = 18
        Top = 83
        Width = 276
        Height = 31
        Action = actPagar
        TabOrder = 1
      end
      object btnReceber: TButton
        Left = 18
        Top = 118
        Width = 276
        Height = 31
        Action = actReceber
        TabOrder = 2
      end
      object btnBaixa: TButton
        Left = 18
        Top = 153
        Width = 276
        Height = 31
        Action = actBaixa
        TabOrder = 3
      end
      object btnEstorno: TButton
        Left = 18
        Top = 188
        Width = 276
        Height = 31
        Action = actEstorno
        TabOrder = 4
      end
      object btnHistoricoFin: TButton
        Left = 18
        Top = 223
        Width = 276
        Height = 31
        Action = actHistoricoFin
        TabOrder = 5
      end
      object btnBoleto: TButton
        Left = 18
        Top = 258
        Width = 276
        Height = 31
        Action = actBoleto
        TabOrder = 6
      end
  end
  object pnlCadastros: TPanel
    Left = 356
    Top = 130
    Width = 280
    Height = 300
    BevelOuter = bvNone
    ParentBackground = False
    Color = clWhite
    ShowCaption = False
      object lblCadastros: TLabel
        Left = 20
        Top = 15
        Width = 160
        Height = 24
        Caption = 'Cadastros'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -21
        Font.Color = $0048311A
        Font.Style = [fsBold]
      end
      object btnCadastro0: TButton
        Left = 18
        Top = 60
        Width = 244
        Height = 38
        Caption = 'Empresas'
        OnClick = AbrirCadastro
      end
      object btnCadastro1: TButton
        Left = 18
        Top = 106
        Width = 244
        Height = 38
        Caption = 'Clientes'
        OnClick = AbrirCadastro
      end
      object btnCadastro2: TButton
        Left = 18
        Top = 152
        Width = 244
        Height = 38
        Caption = 'Fornecedores'
        OnClick = AbrirCadastro
      end
      object btnCadastro3: TButton
        Left = 18
        Top = 198
        Width = 244
        Height = 38
        Caption = 'Produtos'
        OnClick = AbrirCatalogo
      end
      object btnCadastro4: TButton
        Left = 18
        Top = 244
        Width = 244
        Height = 38
        Caption = 'Tributa'#231#227'o'
        OnClick = AbrirCatalogo
      end
  end
  object pnlFiscal: TPanel
    Left = 656
    Top = 130
    Width = 280
    Height = 300
    BevelOuter = bvNone
    ParentBackground = False
    Color = clWhite
    ShowCaption = False
      object lblFiscal: TLabel
        Left = 20
        Top = 15
        Width = 160
        Height = 24
        Caption = 'Fiscal'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -21
        Font.Color = $0048311A
        Font.Style = [fsBold]
      end
      object lblFiscalStatus: TLabel
        Left = 20
        Top = 53
        Width = 160
        Height = 24
        Caption = 'Homologa'#231#227'o'
        ParentFont = False
        Font.Name = 'Segoe UI'
        Font.Height = -13
        Font.Color = $00776150
        Font.Style = [fsBold]
      end
      object btnFiscal: TButton
        Left = 20
        Top = 84
        Width = 240
        Height = 34
        Caption = 'Gerenciar NF-e (F8)'
        OnClick = AbrirFiscal
      end
      object btnFiscal1: TButton
        Left = 20
        Top = 124
        Width = 240
        Height = 34
        Tag = 1
        Caption = 'Consulta de NF-e (Ctrl+1)'
        OnClick = AbrirCentral
      end
      object btnFiscal2: TButton
        Left = 20
        Top = 166
        Width = 240
        Height = 34
        Tag = 2
        Caption = 'Cancelamento (Ctrl+2)'
        OnClick = AbrirCentral
      end
      object btnFiscal3: TButton
        Left = 20
        Top = 208
        Width = 240
        Height = 34
        Tag = 3
        Caption = 'DANFE (Ctrl+3)'
        OnClick = AbrirCentral
      end
      object btnFiscal4: TButton
        Left = 20
        Top = 250
        Width = 240
        Height = 34
        Tag = 4
        Caption = 'Central de rejei'#231#245'es (Ctrl+4)'
        OnClick = AbrirCentral
      end
  end
  object lblConexao: TLabel
    Left = 25
    Top = 454
    Width = 160
    Height = 24
    Caption = 'Firebird'
    ParentFont = False
    Font.Name = 'Segoe UI'
    Font.Height = -14
    Font.Color = $00736500
    Font.Style = [fsBold]
  end
  object lblVersao: TLabel
    Left = 450
    Top = 454
    Width = 160
    Height = 24
    Caption = 'v2.10.1'
    ParentFont = False
    Font.Name = 'Segoe UI'
    Font.Height = -14
    Font.Color = $00776150
    Font.Style = []
  end
  object btnSair: TButton
    Left = 820
    Top = 446
    Width = 116
    Height = 35
    Caption = '&Sair'
    OnClick = SairClick
  end
  object acoes: TActionList
    Left = 600
    Top = 24
      object actTitulos: TAction
        Caption = 'Gest'#227'o de t'#237'tulos'
        ShortCut = 113
        OnExecute = AbrirFinanceiro
      end
      object actPagar: TAction
        Caption = 'Contas a pagar'
        ShortCut = 114
        OnExecute = AbrirFinanceiro
      end
      object actReceber: TAction
        Caption = 'Contas a receber'
        ShortCut = 115
        OnExecute = AbrirFinanceiro
      end
      object actBaixa: TAction
        Caption = 'Baixa de t'#237'tulos'
        ShortCut = 116
        OnExecute = AbrirFinanceiro
      end
      object actEstorno: TAction
        Caption = 'Estorno de baixa'
        OnExecute = AbrirFinanceiro
      end
      object actHistoricoFin: TAction
        Caption = 'Hist'#243'rico financeiro'
        OnExecute = AbrirFinanceiro
      end
      object actBoleto: TAction
        Caption = 'Preparar boleto'
        ShortCut = 117
        OnExecute = AbrirFinanceiro
      end
  end
  object menu: TMainMenu
    Left = 660
    Top = 24
      object miCadastros: TMenuItem
        Caption = '&Cadastros'
          object miCadastros0: TMenuItem
            Caption = 'Empresas'
            OnClick = AbrirCadastro
          end
          object miCadastros1: TMenuItem
            Caption = 'Clientes'
            OnClick = AbrirCadastro
          end
          object miCadastros2: TMenuItem
            Caption = 'Fornecedores'
            OnClick = AbrirCadastro
          end
          object miCadastros3: TMenuItem
            Caption = 'Produtos'
            OnClick = AbrirCatalogo
          end
          object miUnidades: TMenuItem
            Caption = 'Unidades de medida'
            OnClick = AbrirCatalogo
          end
          object miGrupos: TMenuItem
            Caption = 'Grupos tribut'#225'rios'
            OnClick = AbrirCatalogo
          end
          object miCadastros4: TMenuItem
            Caption = 'Tributa'#231#227'o'
            OnClick = AbrirCatalogo
          end
      end
      object miComercial: TMenuItem
        Caption = 'Com&ercial'
          object miComercial0: TMenuItem
            Caption = 'Pedidos de venda'
            ShortCut = 118
            OnClick = AbrirPedidos
          end
      end
      object miFinanceiro: TMenuItem
        Caption = '&Financeiro'
          object miTitulos: TMenuItem
            Action = actTitulos
          end
          object miPagar: TMenuItem
            Action = actPagar
          end
          object miReceber: TMenuItem
            Action = actReceber
          end
          object miBaixa: TMenuItem
            Action = actBaixa
          end
          object miEstorno: TMenuItem
            Action = actEstorno
          end
          object miHistoricoFin: TMenuItem
            Action = actHistoricoFin
          end
          object miBoleto: TMenuItem
            Action = actBoleto
          end
      end
      object miFiscal: TMenuItem
        Caption = '&Fiscal'
          object miFiscal0: TMenuItem
            Caption = 'Gerenciar NF-e'
            ShortCut = 119
            OnClick = AbrirFiscal
          end
          object miFiscal1: TMenuItem
            Tag = 1
            Caption = 'Consulta de NF-e'
            ShortCut = 16433
            OnClick = AbrirCentral
          end
          object miFiscal2: TMenuItem
            Tag = 2
            Caption = 'Cancelamento'
            ShortCut = 16434
            OnClick = AbrirCentral
          end
          object miFiscal3: TMenuItem
            Tag = 3
            Caption = 'DANFE'
            ShortCut = 16435
            OnClick = AbrirCentral
          end
          object miFiscal4: TMenuItem
            Tag = 4
            Caption = 'Central de rejei'#231#245'es'
            ShortCut = 16436
            OnClick = AbrirCentral
          end
      end
      object miAjuda: TMenuItem
        Caption = '&Ajuda'
        object miAssistente: TMenuItem
          Caption = 'Assistente de suporte com &IA (online)'
          OnClick = AbrirAssistente
        end
      end
      object miSistema: TMenuItem
        Caption = '&Sistema'
          object miSair: TMenuItem
            Caption = '&Sair'
            OnClick = SairClick
          end
      end
  end
end
