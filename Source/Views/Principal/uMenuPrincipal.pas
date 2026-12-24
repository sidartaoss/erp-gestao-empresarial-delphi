unit uMenuPrincipal;

interface

uses
  System.Classes, System.Actions, Vcl.ActnList, Vcl.Forms, Vcl.Controls,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Menus;

type
  TfrmMenuPrincipal = class(TForm)
    pnlTopo: TPanel;
    lblNome: TLabel;
    lblSub: TLabel;
    lblEmpresa: TLabel;
    pnlFinanceiro: TPanel;
    lblFin: TLabel;
    btnTitulos: TButton;
    btnPagar: TButton;
    btnReceber: TButton;
    btnBaixa: TButton;
    btnEstorno: TButton;
    btnHistoricoFin: TButton;
    btnBoleto: TButton;
    pnlCadastros: TPanel;
    lblCadastros: TLabel;
    btnCadastro0: TButton;
    btnCadastro1: TButton;
    btnCadastro2: TButton;
    btnCadastro3: TButton;
    btnCadastro4: TButton;
    pnlFiscal: TPanel;
    lblFiscal: TLabel;
    lblFiscalStatus: TLabel;
    btnFiscal: TButton;
    btnFiscal1: TButton;
    miFiscal1: TMenuItem;
    btnFiscal2: TButton;
    miFiscal2: TMenuItem;
    btnFiscal3: TButton;
    miFiscal3: TMenuItem;
    btnFiscal4: TButton;
    miFiscal4: TMenuItem;
    lblConexao: TLabel;
    lblVersao: TLabel;
    btnPedidos: TButton;
    btnSair: TButton;
    acoes: TActionList;
    actTitulos: TAction;
    actPagar: TAction;
    actReceber: TAction;
    actBaixa: TAction;
    actEstorno: TAction;
    actHistoricoFin: TAction;
    actBoleto: TAction;
    menu: TMainMenu;
    miCadastros: TMenuItem;
    miCadastros0: TMenuItem;
    miCadastros1: TMenuItem;
    miCadastros2: TMenuItem;
    miCadastros3: TMenuItem;
    miCadastros4: TMenuItem;
    miUnidades: TMenuItem;
    miGrupos: TMenuItem;
    miComercial: TMenuItem;
    miComercial0: TMenuItem;
    miFinanceiro: TMenuItem;
    miTitulos: TMenuItem;
    miPagar: TMenuItem;
    miReceber: TMenuItem;
    miBaixa: TMenuItem;
    miEstorno: TMenuItem;
    miHistoricoFin: TMenuItem;
    miBoleto: TMenuItem;
    miFiscal: TMenuItem;
    miFiscal0: TMenuItem;
    miAjuda: TMenuItem;
    miAssistente: TMenuItem;
    miSistema: TMenuItem;
    miSair: TMenuItem;
    procedure AbrirAssistente(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure AbrirFinanceiro(Sender: TObject);
    procedure AbrirCadastro(Sender: TObject);
    procedure AbrirCatalogo(Sender: TObject);
    procedure AbrirCentral(Sender: TObject);
    procedure AbrirFiscal(Sender: TObject);
    procedure AbrirPedidos(Sender: TObject);
    procedure SairClick(Sender: TObject);
  end;

var
  frmMenuPrincipal: TfrmMenuPrincipal;

implementation

uses Winapi.Windows, Winapi.ShellAPI, Vcl.Dialogs, uConfiguracao, uLancamentoFinanceiroRepository, uLancamentoFinanceiroService, uEstornoFinanceiroService, uMovimentoFinanceiroRepository, uPedidoFinanceiroRepository, uParcelamentoService, uGravacaoFireDAC, uCadastroService, uTributacaoService, uPedidoService, uFinanceiroService, uNFeService,
  uPessoa, uProduto, uDMConexao, uGestaoTitulos, uCadastro, uCatalogo, uPedidos, uFiscal, uCentralFiscal;

{$R *.dfm}

procedure TfrmMenuPrincipal.AbrirAssistente(Sender: TObject);
begin
  if NativeInt(ShellExecute(Handle, 'open', PChar(URLAssistente), nil, nil, SW_SHOWNORMAL)) <= 32 then
    ShowMessage('Abra o assistente no navegador: ' + URLAssistente);
end;

procedure TfrmMenuPrincipal.FormActivate(Sender: TObject);
begin
  lblVersao.Caption := 'v' + VersaoERP;
  if ModoDemo then
  begin
    Caption := 'ERP Empresarial | DEMONSTRAÇÃO | Use somente dados fictícios';
    lblNome.Caption := 'ERP Empresarial • DEMO';
    lblFiscalStatus.Caption := 'Somente prévia local';
    lblConexao.Caption := 'Firebird Embedded • Base de demonstração';
    actBoleto.Enabled := False;
    Exit;
  end;
  if DataModule2.FDConnection1.Connected then
    lblConexao.Caption := 'Firebird conectado'
  else
    lblConexao.Caption := 'Firebird desconectado';
end;

procedure TfrmMenuPrincipal.AbrirFinanceiro(Sender: TObject);
var
  Tela: TfrmGestaoTitulos;
begin
  Tela := TfrmGestaoTitulos.Create(Self);
  try
    Tela.Movimentos := TEstornoFinanceiroService.Create(
      TMovimentoFinanceiroRepository.Create(DataModule2.FDConnection1));
    Tela.Servico := TFinanceiroService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));
    if Sender = actPagar then
      Tela.cbOperacao.ItemIndex := 1
    else if (Sender = actReceber) or (Sender = actBoleto) then
      Tela.cbOperacao.ItemIndex := 2;

    if (Sender = actBaixa) or (Sender = actBoleto) then
      Tela.cbSituacao.ItemIndex := 1;

    if Sender = actEstorno then
    begin
      Tela.Caption := 'Estorno de baixa - selecione o título e clique em Estornar baixa';
      Tela.cbSituacao.ItemIndex := 8;
    end;
    if Sender = actHistoricoFin then
    begin
      Tela.Caption := 'Histórico financeiro - selecione o título e clique em Histórico';
      Tela.SomenteHistorico := True;
    end;
    if (Sender<>actBaixa) and (Sender<>actBoleto) and (Sender<>actEstorno) and
       (Sender<>actHistoricoFin) then
      Tela.Manuais := TServicoManual.Create(TRepositorioManual.Create(DataModule2.FDConnection1));
    Tela.ShowModal;
  finally
    Tela.Manuais.Free;
    Tela.Free;
  end;
end;

procedure TfrmMenuPrincipal.AbrirCadastro(Sender: TObject);
var
  Tela: TfrmCadastro;
begin
  Tela := TfrmCadastro.Create(Self);
  try
    Tela.Servico := TCadastroService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));
    if (Sender = btnCadastro0) or (Sender = miCadastros0) then
      Tela.Preparar(tcEmpresa)
    else if (Sender = btnCadastro1) or (Sender = miCadastros1) then
      Tela.Preparar(tcCliente)
    else
      Tela.Preparar(tcFornecedor);
    Tela.ShowModal;
  finally
    Tela.Free;
  end;
end;

procedure TfrmMenuPrincipal.AbrirCatalogo(Sender: TObject);
var
  Tela: TfrmCatalogo;
begin
  Tela := TfrmCatalogo.Create(Self);
  try
    Tela.Servico := TTributacaoService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));
    if (Sender = btnCadastro3) or (Sender = miCadastros3) then
      Tela.Preparar(tcProduto)
    else if Sender = miUnidades then
      Tela.Preparar(tcUnidade)
    else if Sender = miGrupos then
      Tela.Preparar(tcGrupo)
    else
      Tela.Preparar(tcRegra);
    Tela.ShowModal;
  finally
    Tela.Free;
  end;
end;

procedure TfrmMenuPrincipal.AbrirPedidos(Sender: TObject);
var
  Tela: TfrmPedidos;
begin
  Tela := TfrmPedidos.Create(Self);
  try
    Tela.Financeiro := TPedidoFinanceiroService.Create(TPedidoFinanceiroRepository.Create(DataModule2.FDConnection1));
    Tela.Movimentos := TEstornoFinanceiroService.Create(
      TMovimentoFinanceiroRepository.Create(DataModule2.FDConnection1));
    Tela.Titulos := TFinanceiroService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));
    Tela.Servico := TPedidoService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));
    Tela.ShowModal;
  finally
    Tela.Free;
  end;
end;

procedure TfrmMenuPrincipal.AbrirCentral(Sender: TObject);
begin
  AbrirCentralFiscal(Self, TModoCentral(TComponent(Sender).Tag), DataModule2.FDConnection1,
    TNFeService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1)));
end;

procedure TfrmMenuPrincipal.AbrirFiscal(Sender: TObject);
var
  Tela: TfrmFiscal;
begin
  Tela := TfrmFiscal.Create(Self);
  try
    Tela.Servico := TNFeService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));
    Tela.ShowModal;
  finally
    Tela.Free;
  end;
end;

procedure TfrmMenuPrincipal.SairClick(Sender: TObject);
begin
  Close;
end;

end.
