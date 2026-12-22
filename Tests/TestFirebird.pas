unit TestFirebird;

interface

uses
  System.SysUtils, DUnitX.TestFramework, FireDAC.Comp.Client,
  uLancamentoFinanceiro, uContratosFinanceiros, uLancamentoFinanceiroRepository,
  uParcela, uPessoa, uEnderecos, uPedido;

type
  [TestFixture]
  TTestFirebird = class
  private
    A, B: TFDConnection;
    Q: TFDQuery;
    Lista: TEnderecos;
    Arquivo: string;
    Pessoa: TPessoa;
    Pedido: TPedido;
    Plano: TPlanoVenda;
    procedure RecusarManual(const D: TLancamentoManual; const Acao, Motivo, Erro: string);
    procedure PrepararVenda(Confirmar: Boolean);
    procedure GerarVenda(C: TFDConnection; const Erro: string);
    procedure Abrir(var C: TFDConnection);
    procedure SalvarPedido;
    function Numero(const SQL: string): Integer;
    function UltimaBaixa(ID: Integer): Integer;
    procedure RecusarPagamento(Versao: Integer; Juros, Valor: Currency);
    procedure RecusarEstorno(ID, Origem: Integer; const Motivo: string);
  public
    [Test] procedure FiltroNomeCliente;
    [Test] procedure FiltroNomeFornecedor;
    [Test] procedure FiltroCombinado;
    [Test] procedure FiltroOcultaCancelados;
    [Test] procedure FiltroApenasCancelados;
    [Test] procedure FiltroSaldoParcial;
    [Test] procedure FiltroMantemLinha;
    [Test] procedure FiltroSeparaOperacoes;
    [Test] procedure ManualLegados;
    [Test] procedure ManualPagar;
    [Test] procedure ManualResiduo;
    [Test] procedure ManualFiltro;
    [Test] procedure ManualPerfil;
    [Test] procedure ManualInativo;
    [Test] procedure ManualDuplicado;
    [Test] procedure ManualRollback;
    [Test] procedure ManualAlterar;
    [Test] procedure ManualAuditar;
    [Test] procedure ManualConcorrencia;
    [Test] procedure ManualQuantidadeFixa;
    [Test] procedure ManualMotivo;
    [Test] procedure ManualCancelar;
    [Test] procedure ManualGrupoComBaixa;
    [Test] procedure ManualNaoAlteraVenda;
    [Test] procedure EstadoExatoAposEstorno;
    [Test] procedure ReabertoAceitaNovaBaixa;
    [Test] procedure PreservaSegundaLinha;
    [Test] procedure QuitadoSaiDoFiltro;
    [Test] procedure EstornoEsvaziaFiltro;
    [Test] procedure PreviaEstornoComplementar;
    [Test] procedure HistoricoInicial;
    [Test] procedure EstornoReceber;
    [Test] procedure EstornoPagar;
    [Test] procedure HistoricoJuros;
    [Test] procedure EstornoAberto;
    [Test] procedure EstornoSemMotivo;
    [Test] procedure EstornoDuplicado;
    [Test] procedure EstornoObsoleto;
    [Test] procedure EstornoRollback;
    [Test] procedure HistoricoImutavel;
    [Test] procedure EstornoLiberaPedido;
    [Test] procedure EstornoMantemOutraBaixa;
    [Test] procedure ParcialReceber;
    [Test] procedure ParcialPagar;
    [Test] procedure AcumulaPagamentos;
    [Test] procedure QuitaRestante;
    [Test] procedure CentavoRestante;
    [Test] procedure PagamentoObsoleto;
    [Test] procedure ExcedeRestante;
    [Test] procedure JuroDivergente;
    [Test] procedure MantemJuros;
    [Test] procedure ComplementaJuros;
    [Test] procedure EstornoForaDeOrdem;
    [Test] procedure DesfazDuasBaixas;
    [Test] procedure ParcialRollback;
    [Test] procedure FiltraParcial;
    [Test] procedure PedidoParcial;
    [Test] procedure ParcialImpedeCancelamento;
    [Test] procedure VendaParcelada;
    [Test] procedure VendaVista;
    [Test] procedure VendaRascunho;
    [Test] procedure VendaCancelada;
    [Test] procedure VendaDuplicada;
    [Test] procedure VendaTotalDivergente;
    [Test] procedure VendaRollback;
    [Test] procedure VendaCancelaTitulos;
    [Test] procedure VendaBaixadaBloqueia;
    [Test] procedure VendaFiltraOrigem;
    [Setup] procedure Preparar;
    [TearDown] procedure Liberar;
    [Test] procedure CommitVisivelEmOutraConexao;
    [Test] procedure RollbackDescartaAlteracao;
    [Test] procedure ChaveEstrangeiraInvalida;
    [Test] procedure ClienteComEndereco;
    [Test] procedure FalhaEnderecoRevertePessoa;
    [Test] procedure DocumentoDuplicado;
    [Test] procedure EdicaoConcorrente;
    [Test] procedure InativarCliente;
    [Test] procedure UnidadeComAlteracao;
    [Test] procedure ConsultaDeProduto;
    [Test] procedure PedidoComSubtotal;
    [Test] procedure FiltroDeEmissao;
    [Test] procedure SegundoItemRevertePedido;
    [Test] procedure ConfirmacaoBloqueiaItens;
    [Test] procedure CancelamentoPreservaItens;
    [Test] procedure BaixaFinanceira;
    [Test] procedure ImpedirSegundaBaixa;
    [Test] procedure HistoricoFiscalLocal;
    [Test] procedure CentralFiltraSimulacao;
    [Test] procedure CentralPeriodoInclusivo;
    [Test] procedure CentralRejeicaoHistorica;
    [Test] procedure CentralRecusaPeriodoInvertido;
  end;

procedure ConfigurarFirebird;

implementation

uses
  Winapi.Windows, System.IOUtils, System.Variants, Data.DB,
  FireDAC.Stan.Def, FireDAC.Stan.Async, FireDAC.Stan.Error, FireDAC.Stan.Intf,
  FireDAC.Phys, FireDAC.Phys.FB, FireDAC.Phys.FBDef, FireDAC.DApt,
  FireDAC.UI.Intf, FireDAC.ConsoleUI.Wait,
  uMovimentoFinanceiro, uMovimentoFinanceiroRepository,
  uPessoaRepository, uEnderecoRepository, uProduto, uProdutoRepository,
  uPedidoFinanceiroRepository, uParcelamentoService, uPedidoRepository, uFinanceiroRepository, uFiscalRepository, uItemVenda;

var
  Pasta, Modelo, Token: string;
  Driver: TFDPhysFBDriverLink;

procedure ConfigurarFirebird;
var
  Motor, Manifesto: string;
  Verificacao: TTestFirebird;
  C: Char;
begin
  Pasta := IncludeTrailingPathDelimiter(ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\Firebird'));
  Manifesto := Pasta + 'ambiente.txt';
  if not FileExists(Manifesto) then
    raise Exception.Create('Execute Tests\PrepararIntegracao.ps1 antes dos testes.');
  Token := Trim(TFile.ReadAllText(Manifesto, TEncoding.UTF8));
  if Length(Token) <> 32 then raise Exception.Create('Identificador de teste inválido.');
  for C in Token do
    if not CharInSet(C, ['0'..'9','a'..'f']) then raise Exception.Create('Identificador inválido.');
  Modelo := Pasta + 'Modelo-' + Token + '.fdb';
  Motor := Pasta + 'Engine-' + Token;
  if not FileExists(Modelo) or not FileExists(Motor + '\plugins\engine12.dll') or
     not FileExists(Motor + '\fbclient.dll') then
    raise Exception.Create('Base ou mecanismo incompleto. Repita a preparação.');
  Win32Check(SetEnvironmentVariable('FIREBIRD', PChar(Motor)));
  Win32Check(SetEnvironmentVariable('FIREBIRD_LOCK', PChar(Motor)));
  Win32Check(SetEnvironmentVariable('PATH', PChar(Motor + ';' + System.SysUtils.GetEnvironmentVariable('PATH'))));
  Driver := TFDPhysFBDriverLink.Create(nil);
  Driver.Embedded := True;
  Driver.VendorLib := Motor + '\fbclient.dll';

  // Antes do DUnitX, valide as duas conexões em uma cópia descartável.
  Verificacao := TTestFirebird.Create;
  try
    Writeln('Firebird embarcado: ', Driver.VendorLib);
    Verificacao.Preparar;
    Verificacao.Liberar;
    Writeln('Base de teste verificada com duas conexoes.');
  finally
    Verificacao.Free;
  end;
end;

procedure TTestFirebird.Abrir(var C: TFDConnection);
begin
  C := TFDConnection.Create(nil);
  C.LoginPrompt := False;
  C.Params.Values['DriverID'] := 'FB';
  // O mecanismo embarcado recebe somente o caminho absoluto, sem servidor ou protocolo.
  C.Params.Values['Database'] := Arquivo;
  C.Params.Values['User_Name'] := 'SYSDBA';
  C.Params.Values['CharacterSet'] := 'UTF8';
  try
    C.Connected := True;
  except
    on E: Exception do
      raise Exception.CreateFmt('Erro ao abrir a copia de teste %s: %s', [Arquivo, E.Message]);
  end;
  if not SameText(VarToStr(C.ExecSQLScalar('select mon$database_name from mon$database')), Arquivo)
     or (VarToStr(C.ExecSQLScalar('select token from erp_dunitx')) <> Token) then
    raise Exception.Create('A conexão não aponta para a cópia de teste.');
end;

procedure TTestFirebird.Preparar;
var
  G: TGUID;
  Destino: string;
begin
  CreateGUID(G);
  Destino := Pasta + 'Caso-' + GUIDToString(G) + '.fdb';
  TFile.Copy(Modelo, Destino, False);
  Arquivo := Destino;
  try
    Abrir(A);
    Abrir(B);
    A.ExecSQL('update lancamentos_financeiros set data_vencimento=current_date+10 where pedido_id is null');
    Q := TFDQuery.Create(nil);
    Q.Connection := B;
    Lista := TEnderecos.Create(True);
    Pessoa := Default(TPessoa);
    Pessoa.Tipo := tcCliente;
    Pessoa.Nome := 'Cliente de integração';
    Pessoa.Documento := '52998224725';
    Pedido := Default(TPedido);
    Pedido.ClienteID := Numero('select id from pessoas where tipo=''C''');
    Pedido.Emissao := EncodeDate(2026, 3, 15);
    SetLength(Pedido.Itens, 1);
    Pedido.Itens[0].ProdutoID := Numero('select id from produtos where codigo=''PROD001''');
    Pedido.Itens[0].Quantidade := 2;
    Pedido.Itens[0].Unitario := 150;
  except
    Liberar;
    raise;
  end;
end;

procedure TTestFirebird.Liberar;
begin
  FreeAndNil(Q);
  FreeAndNil(Lista);
  FreeAndNil(B);
  FreeAndNil(A);
  if Arquivo <> '' then TFile.Delete(Arquivo);
  Arquivo := '';
end;

function TTestFirebird.Numero(const SQL: string): Integer;
begin
  Result := B.ExecSQLScalar(SQL);
end;

procedure TTestFirebird.SalvarPedido;
begin
  Pedido.ID := GravarPedido(A, Pedido, 'RASCUNHO');
  Pedido.Versao := Numero('select versao from pedidos_venda where id=' + IntToStr(Pedido.ID));
end;

procedure TTestFirebird.CommitVisivelEmOutraConexao;
begin
  A.StartTransaction;
  try
    A.ExecSQL('insert into unidades(sigla,descricao) values (''IT'',''Teste'')');
    Assert.AreEqual(0, Numero('select count(*) from unidades where sigla=''IT'''));
    A.Commit;
  finally
    if A.InTransaction then A.Rollback;
  end;
  Assert.AreEqual(1, Numero('select count(*) from unidades where sigla=''IT'''));
end;

procedure TTestFirebird.RollbackDescartaAlteracao;
begin
  A.StartTransaction;
  try
    A.ExecSQL('update produtos set preco=42 where codigo=''PROD001''');
    Assert.IsTrue(VarAsType(A.ExecSQLScalar('select preco from produtos where codigo=''PROD001'''), varCurrency) = 42);
  finally
    A.Rollback;
  end;
  Assert.AreEqual(150, Numero('select preco from produtos where codigo=''PROD001'''));
end;

procedure TTestFirebird.ChaveEstrangeiraInvalida;
begin
  try
    A.ExecSQL('update lancamentos_financeiros set id_pessoa=-1 where numero_documento=''NF-1001''');
    Assert.Fail('A chave estrangeira deveria impedir a alteração.');
  except
    on E: EFDDBEngineException do
      Assert.IsTrue(Pos('FK_LANC_PESSOA', UpperCase(E.Message)) > 0, E.Message);
  end;
  Assert.AreEqual(0, Numero('select count(*) from lancamentos_financeiros where id_pessoa=-1'));
end;

procedure TTestFirebird.ClienteComEndereco;
var
  E: TEndereco;
begin
  E := TEndereco.Create;
  Lista.Add(E);
  E.Finalidade := 'G';
  E.Rua := 'Rua de teste';
  Pessoa.ID := GravarPessoa(A, Pessoa, Lista, False);
  CarregarEnderecos(B, Pessoa.ID, Lista);
  Assert.AreEqual<NativeInt>(1, Lista.Count);
  Assert.AreEqual('Rua de teste', Lista[0].Rua);
  ConsultarPessoas(Q, tcCliente, 1, Pessoa.Documento);
  Assert.AreEqual(Pessoa.Nome, Q.FieldByName('NOME_RAZAO').AsString);
end;

procedure TTestFirebird.FalhaEnderecoRevertePessoa;
begin
  Lista.Add(TEndereco.Create);
  Lista[0].Finalidade := 'X';
  try
    GravarPessoa(A, Pessoa, Lista, False);
    Assert.Fail('Finalidade inválida aceita.');
  except
    on E: EFDDBEngineException do
      Assert.IsTrue(Pos('ENDERECOS', UpperCase(E.Message)) > 0, E.Message);
  end;
  Assert.IsFalse(A.InTransaction);
  Assert.AreEqual(0, Numero('select count(*) from pessoas where cpf_cnpj=''52998224725'''));
end;

procedure TTestFirebird.DocumentoDuplicado;
begin
  GravarPessoa(A, Pessoa, Lista, False);
  try
    GravarPessoa(B, Pessoa, Lista, False);
    Assert.Fail('CPF duplicado aceito.');
  except
    on E: EArgumentException do Assert.IsTrue(Pos('Documento', E.Message) > 0);
  end;
  Assert.AreEqual(1, Numero('select count(*) from pessoas where cpf_cnpj=''52998224725'''));
end;

procedure TTestFirebird.EdicaoConcorrente;
var
  Antiga: TPessoa;
begin
  Pessoa.ID := GravarPessoa(A, Pessoa, Lista, False);
  Antiga := Pessoa;
  Antiga.Versao := Numero('select versao from pessoas where id=' + IntToStr(Pessoa.ID));
  Pessoa.Nome := 'Edicao vencedora';
  GravarPessoa(A, Pessoa, Lista, False);
  try
    GravarPessoa(B, Antiga, Lista, False);
    Assert.Fail('Versão obsoleta aceita.');
  except
    on E: Exception do
      if Pos('Cadastro alterado', E.Message) = 0 then raise;
  end;
  Assert.IsFalse(B.InTransaction);
  Assert.AreEqual(Pessoa.Nome, VarToStr(B.ExecSQLScalar('select nome_razao from pessoas where id=' + IntToStr(Pessoa.ID))));
end;

procedure TTestFirebird.InativarCliente;
begin
  Pessoa.ID := GravarPessoa(A, Pessoa, Lista, False);
  GravarPessoa(A, Pessoa, Lista, True);
  ConsultarPessoas(Q, tcCliente, 2, Pessoa.Documento);
  Assert.AreEqual(Pessoa.ID, Q.FieldByName('ID').AsInteger);
end;

procedure TTestFirebird.UnidadeComAlteracao;
var
  D: TRegistroCatalogo;
begin
  D := Default(TRegistroCatalogo);
  D.Tipo := tcUnidade;
  D.Sigla := 'TSTCX';
  D.Descricao := 'Caixa';
  D.ID := GravarCatalogo(A, D);
  D.Descricao := 'Caixa grande';
  GravarCatalogo(A, D);
  ConsultarCatalogo(Q, tcUnidade, D.Sigla);
  Assert.IsTrue(Q.Locate('ID', D.ID, []), 'Unidade criada ausente na consulta.');
  Assert.AreEqual(D.Sigla, Q.FieldByName('SIGLA').AsString);
  Assert.AreEqual(D.Versao + 1, Q.FieldByName('VERSAO').AsInteger);
  Assert.AreEqual(D.Descricao, Q.FieldByName('DESCRICAO').AsString);
end;

procedure TTestFirebird.ConsultaDeProduto;
begin
  ConsultarCatalogo(Q, tcProduto, 'PROD001');
  Assert.AreEqual('PROD001', Q.FieldByName('CODIGO').AsString);
  Assert.IsTrue(Q.FieldByName('PRECO').AsCurrency = 150);
end;

procedure TTestFirebird.PedidoComSubtotal;
begin
  SalvarPedido;
  Assert.AreEqual(300, Numero('select total from vw_pedidos_venda where id=' + IntToStr(Pedido.ID)));
end;

procedure TTestFirebird.FiltroDeEmissao;
begin
  SalvarPedido;
  ListarPedidos(Q, '', 'RASCUNHO', True, True, True, Pedido.Emissao, Pedido.Emissao);
  Assert.AreEqual(Pedido.ID, Q.FieldByName('ID').AsInteger);
  Q.Close;
  ListarPedidos(Q, '', '', False, True, False, Pedido.Emissao + 1, 0);
  Assert.IsTrue(Q.IsEmpty);
end;

procedure TTestFirebird.SegundoItemRevertePedido;
begin
  SetLength(Pedido.Itens, 2);
  Pedido.Itens[1] := Pedido.Itens[0];
  Pedido.Itens[1].ProdutoID := -1;
  try
    SalvarPedido;
    Assert.Fail('Produto inexistente aceito.');
  except
    on E: EFDDBEngineException do
      Assert.IsTrue(Pos('EX_PEDIDO_PRODUTO', UpperCase(E.Message)) > 0, E.Message);
  end;
  Assert.IsFalse(A.InTransaction);
  Assert.AreEqual(0, Numero('select count(*) from pedidos_venda'));
  Assert.AreEqual(0, Numero('select count(*) from pedidos_venda_itens'));
end;

procedure TTestFirebird.ConfirmacaoBloqueiaItens;
begin
  SalvarPedido;
  GravarPedido(A, Pedido, 'CONFIRMADO');
  try
    A.ExecSQL('update pedidos_venda_itens set quantidade=5 where pedido_id=' + IntToStr(Pedido.ID));
    Assert.Fail('Alteração indevida de item.');
  except
    on E: EFDDBEngineException do
      Assert.IsTrue(Pos('EX_PEDIDO_ESTADO', UpperCase(E.Message)) > 0, E.Message);
  end;
  Assert.AreEqual(2, Numero('select quantidade from pedidos_venda_itens'));
end;

procedure TTestFirebird.CancelamentoPreservaItens;
begin
  SalvarPedido;
  GravarPedido(A, Pedido, 'CANCELADO');
  Assert.AreEqual(1, Numero('select count(*) from pedidos_venda where situacao=''CANCELADO'''));
  Assert.AreEqual(1, Numero('select count(*) from pedidos_venda_itens'));
end;

procedure TTestFirebird.BaixaFinanceira;
begin
  A.ExecSQL('update lancamentos_financeiros set data_vencimento=current_date-5 where id=1');
  BaixarTitulo(A, Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001'''), 24.75, 1524.75,0);
  Assert.AreEqual(1, Numero('select count(*) from lancamentos_financeiros where status=''BAIXADO'' ' +
    'and valor_juros=24.75 and valor_pago=1524.75 and data_pagamento is not null'));
end;

procedure TTestFirebird.ImpedirSegundaBaixa;
var
  ID: Integer;
begin
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  BaixarTitulo(A, ID, 0, 1500,0);
  try
    BaixarTitulo(B, ID, 10, 1510,0);
    Assert.Fail('Segunda baixa aceita.');
  except
    on E: Exception do
      if Pos('Atualize a consulta', E.Message) = 0 then raise;
  end;
  Assert.IsFalse(B.InTransaction);
  Assert.AreEqual(1500, Numero('select valor_pago from lancamentos_financeiros where id=' + IntToStr(ID)));
end;

procedure TTestFirebird.HistoricoFiscalLocal;
begin
  SalvarPedido;
  InserirTeste(A, Pedido.ID, Numero('select id from pessoas where tipo=''E'''), 'SIMULACAO', 'Teste local', 203);
  ConsultarTestes(Q, Pedido.ID);
  Assert.AreEqual(203, Q.FieldByName('CODIGO').AsInteger);
  Assert.AreEqual('Teste local', Q.FieldByName('DETALHE').AsString);
end;

procedure TTestFirebird.CentralFiltraSimulacao;
var
  Empresa: Integer;
begin
  SalvarPedido;
  Empresa := Numero('select id from pessoas where tipo=''E''');
  InserirTeste(A, Pedido.ID, Empresa, 'SIMULACAO', 'Duplicidade', 539);
  InserirTeste(A, Pedido.ID, Empresa, 'SIMULACAO', 'Outro', 203);
  InserirTeste(A, Pedido.ID, Empresa, 'PDF_DEMO', 'demo.pdf', 0);
  ConsultarCentral(Q, True, False, '539', 'LOCAL', 0, 0);
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual('Duplicidade', Q.FieldByName('MOTIVO').AsString);
  Q.Next;
  Assert.IsTrue(Q.Eof);
  ConsultarCentral(Q, True, False, '', 'HOMOLOGACAO', 0, 0);
  Assert.IsTrue(Q.IsEmpty);
end;

procedure TTestFirebird.CentralPeriodoInclusivo;
begin
  Pedido.Observacao := '[DEMO-NFE-001] Integração';
  SalvarPedido;
  ConsultarCentral(Q, False, True, '', '', 0, 0);
  Assert.IsTrue(Q.IsEmpty);
  GravarPedido(A, Pedido, 'CONFIRMADO');
  ConsultarCentral(Q, False, True, IntToStr(Pedido.ID), 'DEMO', Pedido.Emissao, Pedido.Emissao);
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual('LOCAL', Q.FieldByName('ORIGEM').AsString);
  ConsultarCentral(Q, False, False, '', '', Pedido.Emissao+1, 0);
  Assert.IsTrue(Q.IsEmpty);
end;

procedure TTestFirebird.CentralRejeicaoHistorica;
begin
  SalvarPedido;
  GravarPedido(A, Pedido, 'CONFIRMADO');
  A.ExecSQL('insert into nfe_homologacao(pedido_id,emitente_id,serie,numero,chave,situacao,xml_nfe) '+
    'select '+IntToStr(Pedido.ID)+',id,1,77,''1234'',''PENDENTE'',''<teste/>'' from pessoas where tipo=''E''');
  A.ExecSQL('insert into nfe_historico(pedido_id,chave,situacao,cstat,motivo) '+
    'select pedido_id,chave,situacao,204,''Duplicidade'' from nfe_homologacao');
  ConsultarCentral(Q, True, False, '204', 'HOMOLOGACAO', 0, 0);
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual('PENDENTE', Q.FieldByName('ESTADO').AsString);
  ConsultarCentral(Q, False, True, '', '', 0, 0);
  Assert.IsTrue(Q.IsEmpty);
  ConsultarCentral(Q, False, False, '77', 'PENDENTE', 0, 0);
  Assert.AreEqual(Pedido.ID, Q.FieldByName('ID').AsInteger);
end;

procedure TTestFirebird.CentralRecusaPeriodoInvertido;
begin
  try
    ConsultarCentral(Q, False, False, '', '', Date+1, Date);
    Assert.Fail('Período invertido aceito.');
  except
    on E: Exception do
      if Pos('data inicial', E.Message) = 0 then raise;
  end;
  Assert.IsFalse(Q.Active);
end;

procedure TTestFirebird.PrepararVenda(Confirmar: Boolean);
begin
  SalvarPedido;
  if Confirmar then
  begin
    GravarPedido(A,Pedido,'CONFIRMADO');
    Pedido.Versao := Numero('select versao from pedidos_venda where id='+IntToStr(Pedido.ID));
  end;
  Plano.Pedido := Pedido.ID;
  Plano.Emissao := Pedido.Emissao;
  Plano.Total := 300;
  Plano.Quantidade := 3;
  Plano.Primeiro := Date+30;
  if Plano.Primeiro<Pedido.Emissao then Plano.Primeiro := Pedido.Emissao+30;
  Plano.Intervalo := 30;
end;

procedure TTestFirebird.GerarVenda(C: TFDConnection; const Erro: string);
var
  Servico: IPedidoFinanceiroService;
begin
  Servico := TPedidoFinanceiroService.Create(TPedidoFinanceiroRepository.Create(C));
  try
    Servico.Gerar(Plano);
  except
    on E: EFDDBEngineException do
    begin
      if (Erro='') or (Pos(Erro,UpperCase(E.Message))=0) then raise;
      Assert.IsFalse(C.InTransaction);
      Exit;
    end;
  end;
  if Erro<>'' then Assert.Fail('Operação deveria falhar: '+Erro);
end;

procedure TTestFirebird.VendaParcelada;
begin
  PrepararVenda(True);
  Plano.Quantidade := 7;
  GerarVenda(A,'');
  Assert.AreEqual(7,Numero('select count(*) from lancamentos_financeiros where pedido_id is not null'));
  Assert.AreEqual(30000,Numero('select sum(valor_original)*100 from lancamentos_financeiros where pedido_id is not null'));
  Assert.AreEqual(4290,Numero('select valor_original*100 from lancamentos_financeiros where parcela=7'));
  Assert.IsTrue(VendaAPrazo(B,Pedido.ID));
end;

procedure TTestFirebird.VendaVista;
begin
  PrepararVenda(True);
  Plano.Quantidade := 1;
  Plano.Primeiro := Plano.Emissao;
  GerarVenda(A,'');
  Assert.IsFalse(VendaAPrazo(B,Pedido.ID));
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where parcela=1 and data_vencimento=data_emissao and status=''ABERTO'''));
end;

procedure TTestFirebird.VendaRascunho;
begin
  PrepararVenda(False);
  GerarVenda(A,'EX_FIN_PEDIDO');
end;

procedure TTestFirebird.VendaCancelada;
begin
  PrepararVenda(True);
  GravarPedido(A,Pedido,'CANCELADO');
  GerarVenda(A,'EX_FIN_PEDIDO');
end;

procedure TTestFirebird.VendaDuplicada;
begin
  PrepararVenda(True);
  GerarVenda(A,'');
  GerarVenda(B,'EX_FIN_DUPLO');
  Assert.AreEqual(3,Numero('select count(*) from lancamentos_financeiros where pedido_id is not null'));
end;

procedure TTestFirebird.VendaTotalDivergente;
begin
  PrepararVenda(True);
  Plano.Total := 301;
  GerarVenda(A,'EX_FIN_PEDIDO');
  Assert.AreEqual(0,Numero('select count(*) from lancamentos_financeiros where pedido_id is not null'));
end;

procedure TTestFirebird.VendaRollback;
var
  Repo: IPedidoFinanceiroRepository;
  Linhas: TParcelas;
begin
  PrepararVenda(True);
  Repo := TPedidoFinanceiroRepository.Create(A);
  Linhas := Parcelar(Plano);
  Linhas[2].Valor := 99;
  try
    Repo.Persistir(Plano,Linhas);
    Assert.Fail('Prévia divergente aceita.');
  except
    on E: Exception do
      if Pos('Parcelas divergentes',E.Message)=0 then raise;
  end;
  Assert.IsFalse(A.InTransaction);
  Assert.AreEqual(0,Numero('select count(*) from lancamentos_financeiros where pedido_id is not null'));
end;

procedure TTestFirebird.VendaCancelaTitulos;
begin
  PrepararVenda(True);
  GerarVenda(A,'');
  GravarPedido(A,Pedido,'CANCELADO');
  Assert.AreEqual(3,Numero('select count(*) from lancamentos_financeiros where pedido_id is not null and status=''CANCELADO'''));
  Assert.AreEqual(0,Numero('select count(*) from lancamentos_financeiros where pedido_id is null and status=''CANCELADO'''));
end;

procedure TTestFirebird.VendaBaixadaBloqueia;
var
  Repo: IPedidoFinanceiroRepository;
  Dados: TResumoRecebiveis;
begin
  PrepararVenda(True);
  GerarVenda(A,'');
  Repo := TPedidoFinanceiroRepository.Create(A);
  Dados := Repo.Resumo(Pedido.ID);
  Assert.IsFalse(Dados.TemBaixa);
  Assert.AreEqual<Currency>(300,Dados.Saldo);
  BaixarTitulo(B,Numero('select id from lancamentos_financeiros where parcela=1'),0,100,0);
  Dados := Repo.Resumo(Pedido.ID);
  Assert.IsTrue(Dados.TemBaixa);
  Assert.AreEqual<Currency>(100,Dados.Recebido);
  Assert.AreEqual<Currency>(200,Dados.Saldo);
  Assert.IsTrue(Round(Dados.Percentual*100)=3333);
  ListarPedidos(Q,'','CONFIRMADO',True,False,False,0,0);
  Assert.AreEqual(3,Q.FieldByName('FIN_QTD').AsInteger);
  Assert.AreEqual(1,Q.FieldByName('FIN_BAIXAS').AsInteger);
  Q.Close;
  try
    GravarPedido(A,Pedido,'CANCELADO');
    Assert.Fail('Cancelamento indevido.');
  except
    on E: EFDDBEngineException do
      if Pos('EX_FIN_BAIXA',UpperCase(E.Message))=0 then raise;
  end;
  Assert.AreEqual(2,Numero('select count(*) from lancamentos_financeiros where pedido_id is not null and status=''ABERTO'''));
  Assert.AreEqual(1,Numero('select count(*) from pedidos_venda where situacao=''CONFIRMADO'''));
end;

procedure TTestFirebird.VendaFiltraOrigem;
begin
  PrepararVenda(True);
  GerarVenda(A,'');
  ConsultarTitulos(Q,2,1,False,False,0,0,2,Pedido.ID);
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual('1/3',Q.FieldByName('PARCELAMENTO').AsString);
  Assert.AreEqual(Pedido.ID,Q.FieldByName('PEDIDO_ID').AsInteger);
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0);
  Assert.IsFalse(Q.IsEmpty);
  while not Q.Eof do
  begin
    Assert.IsTrue(Q.FieldByName('PEDIDO_ID').IsNull);
    Q.Next;
  end;
end;

function TTestFirebird.UltimaBaixa(ID: Integer): Integer;
begin
  Result := Numero('select max(id) from movimentos_financeiros where lancamento_id='+IntToStr(ID));
end;

procedure TTestFirebird.RecusarEstorno(ID, Origem: Integer; const Motivo: string);
var
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(B);
  try
    Repo.Estornar(ID,Origem,Motivo);
    Assert.Fail('Estorno indevido');
  except
    on E: EFDDBEngineException do
      if Pos('EX_ESTORNO',UpperCase(E.Message))=0 then raise;
  end;
  Assert.IsFalse(B.InTransaction);
end;

procedure TTestFirebird.HistoricoInicial;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
  ListaMov: TMovimentos;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  ListaMov := Repo.Historico(ID);
  Assert.IsTrue(Length(ListaMov)=1);
  Assert.AreEqual('MIGRACAO',ListaMov[0].Tipo);
  Assert.AreEqual('Saldo inicial - ABERTO',ListaMov[0].Motivo);
end;

procedure TTestFirebird.EstornoReceber;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  A.ExecSQL('update lancamentos_financeiros set data_vencimento=current_date-5 where id=1');
  BaixarTitulo(A,ID,24.75,1524.75,0);
  Repo.Estornar(ID,UltimaBaixa(ID),'Pagamento incorreto');
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where id='+IntToStr(ID)+
    ' and status=''ABERTO'' and data_pagamento is null and valor_juros=0 and valor_pago=0'));
end;

procedure TTestFirebird.EstornoPagar;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where tipo=''P''');
  BaixarTitulo(A,ID,0,850.50,0);
  Repo.Estornar(ID,UltimaBaixa(ID),'Fornecedor errado');
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where tipo=''P'' and status=''ABERTO'''));
end;

procedure TTestFirebird.HistoricoJuros;
var
  ID: Integer;
  Origem: Integer;
  Repo: IMovimentoFinanceiroRepository;
  ListaMov: TMovimentos;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  A.ExecSQL('update lancamentos_financeiros set data_vencimento=current_date-5 where id=1');
  BaixarTitulo(A,ID,24.75,1524.75,0);
  Origem := UltimaBaixa(ID);
  Repo.Estornar(ID,Origem,'Correção');
  ListaMov := Repo.Historico(ID);
  Assert.IsTrue(Length(ListaMov)=3);
  Assert.AreEqual('ESTORNO',ListaMov[0].Tipo);
  Assert.AreEqual('Correção',ListaMov[0].Motivo);
  Assert.AreEqual(Origem,ListaMov[0].Origem);
  Assert.AreEqual('BAIXA',ListaMov[1].Tipo);
  Assert.AreEqual<Currency>(1524.75,ListaMov[0].Valor);
  Assert.AreEqual<Currency>(24.75,ListaMov[1].Juros);
end;

procedure TTestFirebird.EstornoAberto;
var
  ID: Integer;
begin
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  RecusarEstorno(ID,UltimaBaixa(ID),'Indevido');
end;

procedure TTestFirebird.EstornoSemMotivo;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  BaixarTitulo(A,ID,0,1500,0);
  RecusarEstorno(ID,UltimaBaixa(ID),'   ');
  Assert.IsTrue(Length(Repo.Historico(ID))=2);
end;

procedure TTestFirebird.EstornoDuplicado;
var
  ID: Integer;
  Origem: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  BaixarTitulo(A,ID,0,1500,0);
  Origem := UltimaBaixa(ID);
  Repo.Estornar(ID,Origem,'Duplicidade');
  RecusarEstorno(ID,Origem,'Repetido');
  Assert.IsTrue(Length(Repo.Historico(ID))=3);
end;

procedure TTestFirebird.EstornoObsoleto;
var
  ID: Integer;
  Origem: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  BaixarTitulo(A,ID,0,1500,0);
  Origem := UltimaBaixa(ID);
  Repo.Estornar(ID,Origem,'Erro');
  BaixarTitulo(B,ID,0,1500,2);
  RecusarEstorno(ID,Origem,'Tela desatualizada');
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where valor_pago=1500 and status=''BAIXADO'''));
end;

procedure TTestFirebird.EstornoRollback;
var
  ID: Integer;
  Origem: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  BaixarTitulo(A,ID,0,1500,0);
  Origem := UltimaBaixa(ID);
  A.StartTransaction;
  try
    A.ExecSQL('execute procedure ESTORNAR_BAIXA(:id,:origem,:motivo)',[ID,Origem,'Teste']);
    Assert.IsTrue(Length(Repo.Historico(ID))=3);
  finally
    A.Rollback;
  end;
  Assert.AreEqual(Origem,UltimaBaixa(ID));
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where status=''BAIXADO'''));
end;

procedure TTestFirebird.HistoricoImutavel;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  try
    A.ExecSQL('delete from movimentos_financeiros where lancamento_id=:id',[ID]);
    Assert.Fail('Exclusão indevida');
  except
    on E: EFDDBEngineException do
      if Pos('EX_MOV_FIXO',UpperCase(E.Message))=0 then raise;
  end;
  Assert.IsTrue(Length(Repo.Historico(ID))=1);
end;

procedure TTestFirebird.EstornoLiberaPedido;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
  ListaMov: TMovimentos;
  PedidosRepo: IPedidoFinanceiroRepository;
  Dados: TResumoRecebiveis;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  PrepararVenda(True);
  GerarVenda(A,'');
  ID := Numero('select id from lancamentos_financeiros where parcela=1');
  BaixarTitulo(A,ID,0,100,0);
  Repo.Estornar(ID,UltimaBaixa(ID),'Correção');
  PedidosRepo := TPedidoFinanceiroRepository.Create(B);
  Dados := PedidosRepo.Resumo(Pedido.ID);
  Assert.IsFalse(Dados.TemBaixa);
  Assert.AreEqual<Currency>(300,Dados.Saldo);
  GravarPedido(A,Pedido,'CANCELADO');
  ListaMov := Repo.Historico(ID);
  Assert.AreEqual('CANCELAMENTO',ListaMov[0].Tipo);
  Assert.AreEqual('GERACAO',ListaMov[3].Tipo);
end;

procedure TTestFirebird.EstornoMantemOutraBaixa;
var
  ID: Integer;
  Repo: IMovimentoFinanceiroRepository;
  PedidosRepo: IPedidoFinanceiroRepository;
  Dados: TResumoRecebiveis;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  PrepararVenda(True);
  GerarVenda(A,'');
  ID := Numero('select id from lancamentos_financeiros where parcela=1');
  BaixarTitulo(A,ID,0,100,0);
  BaixarTitulo(A,Numero('select id from lancamentos_financeiros where parcela=2'),0,100,0);
  Repo.Estornar(ID,UltimaBaixa(ID),'Parcela errada');
  PedidosRepo := TPedidoFinanceiroRepository.Create(B);
  Dados := PedidosRepo.Resumo(Pedido.ID);
  Assert.IsTrue(Dados.TemBaixa);
  Assert.AreEqual<Currency>(200,Dados.Saldo);
end;

procedure TTestFirebird.RecusarPagamento(Versao: Integer; Juros, Valor: Currency);
begin
  try
    BaixarTitulo(B,1,Juros,Valor,Versao);
    Assert.Fail('Pagamento indevido');
  except
    on E: EFDDBEngineException do
      if Pos('EX_PAGAMENTO',UpperCase(E.Message))=0 then raise;
  end;
  Assert.IsFalse(B.InTransaction);
end;

procedure TTestFirebird.ParcialReceber;
begin
  BaixarTitulo(A,1,0,40,0);
  Assert.AreEqual(1460,Numero('select saldo_principal from lancamentos_financeiros where id=1 and status=''PARCIAL'''));
end;

procedure TTestFirebird.ParcialPagar;
begin
  BaixarTitulo(A,2,0,0.50,0);
  Assert.AreEqual(850,Numero('select saldo_principal from lancamentos_financeiros where id=2'));
end;

procedure TTestFirebird.AcumulaPagamentos;
begin
  BaixarTitulo(A,1,0,40,0);
  BaixarTitulo(B,1,0,60,1);
  Assert.AreEqual(100,Numero('select valor_pago from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.QuitaRestante;
begin
  BaixarTitulo(A,1,0,40,0);
  BaixarTitulo(B,1,0,1460,1);
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where id=1 and status=''BAIXADO'' and saldo_principal=0'));
end;

procedure TTestFirebird.CentavoRestante;
begin
  BaixarTitulo(A,1,0,1499.99,0);
  Assert.AreEqual(1,Numero('select saldo_principal*100 from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.PagamentoObsoleto;
begin
  BaixarTitulo(A,1,0,40,0);
  RecusarPagamento(0,0,20);
  Assert.AreEqual(1,Numero('select versao from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.ExcedeRestante;
begin
  BaixarTitulo(A,1,0,40,0);
  RecusarPagamento(1,0,1460.01);
  Assert.AreEqual(1460,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.JuroDivergente;
begin
  RecusarPagamento(0,1,40);
  Assert.AreEqual(0,Numero('select versao from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.MantemJuros;
begin
  A.ExecSQL('update lancamentos_financeiros set data_vencimento=current_date-5 where id=1');
  BaixarTitulo(A,1,24.75,10,0);
  Assert.AreEqual(1475,Numero('select juros_pendentes*100 from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.ComplementaJuros;
begin
  A.ExecSQL('update lancamentos_financeiros set data_vencimento=current_date-5 where id=1');
  BaixarTitulo(A,1,24.75,10,0);
  BaixarTitulo(B,1,14.75,114.75,1);
  Assert.AreEqual(1400,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.EstornoForaDeOrdem;
var
  Origem: Integer;
begin
  BaixarTitulo(A,1,0,40,0);
  Origem := UltimaBaixa(1);
  BaixarTitulo(B,1,0,60,1);
  RecusarEstorno(1,Origem,'Fora de ordem');
  Assert.AreEqual(1400,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.DesfazDuasBaixas;
var
  Repo: IMovimentoFinanceiroRepository;
begin
  BaixarTitulo(A,1,0,40,0);
  BaixarTitulo(B,1,0,60,1);
  Repo := TMovimentoFinanceiroRepository.Create(A);
  Repo.Estornar(1,UltimaBaixa(1),'Segunda');
  Assert.AreEqual(1460,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
  Repo.Estornar(1,Numero('select baixa_ativa from lancamentos_financeiros where id=1'),'Primeira');
  Assert.AreEqual(1500,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.ParcialRollback;
begin
  A.StartTransaction;
  try
    A.ExecSQL('execute procedure baixar_titulo(1,0,40,0)');
  finally
    A.Rollback;
  end;
  Assert.AreEqual(0,Numero('select count(*) from movimentos_financeiros where tipo_movimento=''BAIXA'''));
  Assert.AreEqual(1500,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.FiltraParcial;
begin
  BaixarTitulo(A,1,0,40,0);
  ConsultarTitulos(Q,2,7,False,False,0,0);
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual<Currency>(1460,Q.FieldByName('SALDO_PRINCIPAL').AsCurrency);
  Q.Next;
  Assert.IsTrue(Q.Eof);
end;

procedure TTestFirebird.PedidoParcial;
var
  PedidosRepo: IPedidoFinanceiroRepository;
  Dados: TResumoRecebiveis;
begin
  PrepararVenda(True);
  GerarVenda(A,'');
  BaixarTitulo(B,Numero('select id from lancamentos_financeiros where parcela=1'),0,40,0);
  PedidosRepo := TPedidoFinanceiroRepository.Create(A);
  Dados := PedidosRepo.Resumo(Pedido.ID);
  Assert.IsTrue(Dados.TemBaixa);
  Assert.AreEqual<Currency>(40,Dados.Recebido);
  Assert.AreEqual<Currency>(260,Dados.Saldo);
end;

procedure TTestFirebird.ParcialImpedeCancelamento;
begin
  PrepararVenda(True);
  GerarVenda(A,'');
  BaixarTitulo(B,Numero('select id from lancamentos_financeiros where parcela=1'),0,40,0);
  try
    GravarPedido(A,Pedido,'CANCELADO');
    Assert.Fail('Pedido cancelado com baixa parcial');
  except
    on E: EFDDBEngineException do
      if Pos('EX_FIN_BAIXA',UpperCase(E.Message))=0 then raise;
  end;
end;

procedure TTestFirebird.EstadoExatoAposEstorno;
var
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  BaixarTitulo(A,1,0,40,0);
  Repo.Estornar(1,UltimaBaixa(1),'Reabrir');
  Assert.AreEqual(6,Numero('select char_length(status) from lancamentos_financeiros where id=1'));
  ConsultarTitulos(Q,2,4,False,False,0,0);
  Assert.AreEqual('ABERTO',Q.FieldByName('STATUS').AsString);
end;

procedure TTestFirebird.ReabertoAceitaNovaBaixa;
var
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  BaixarTitulo(A,1,0,40,0);
  Repo.Estornar(1,UltimaBaixa(1),'Reabrir');
  BaixarTitulo(B,1,0,100,2);
  Assert.AreEqual(1400,Numero('select saldo_principal from lancamentos_financeiros where id=1'));
end;

procedure TTestFirebird.PreservaSegundaLinha;
begin
  BaixarTitulo(A,2,0,40,0);
  ConsultarTitulos(Q,0,1,False,False,0,0);
  Assert.IsTrue(ReposicionarTitulo(Q,2));
  Assert.AreEqual<Currency>(810.50,Q.FieldByName('SALDO_PRINCIPAL').AsCurrency);
end;

procedure TTestFirebird.QuitadoSaiDoFiltro;
begin
  BaixarTitulo(A,2,0,850.50,0);
  ConsultarTitulos(Q,0,1,False,False,0,0);
  Assert.IsFalse(ReposicionarTitulo(Q,2));
  Assert.AreEqual(1,Q.FieldByName('ID').AsInteger);
end;

procedure TTestFirebird.EstornoEsvaziaFiltro;
var
  Repo: IMovimentoFinanceiroRepository;
begin
  Repo := TMovimentoFinanceiroRepository.Create(A);
  BaixarTitulo(A,1,0,40,0);
  Repo.Estornar(1,UltimaBaixa(1),'Reabrir');
  ConsultarTitulos(Q,0,8,False,False,0,0);
  Assert.IsTrue(Q.IsEmpty);
  Assert.IsFalse(ReposicionarTitulo(Q,1));
end;

procedure TTestFirebird.PreviaEstornoComplementar;
begin
  BaixarTitulo(A,1,0,40,0);
  BaixarTitulo(A,1,0,1460,1);
  ConsultarTitulos(Q,2,8,False,False,0,0);
  Assert.IsFalse(Q.FieldByName('BAIXA_ANTERIOR').IsNull);
  Assert.AreEqual<Currency>(1460,Q.FieldByName('SALDO_RESTAURADO').AsCurrency);
end;

procedure TTestFirebird.RecusarManual(const D: TLancamentoManual; const Acao, Motivo, Erro: string);
var
  Repo: IRepositorioManual;
begin
  Repo := TRepositorioManual.Create(B);
  try
    Repo.Persistir(D,Acao,Motivo);
    Assert.Fail('Operação indevida');
  except
    on E: EFDDBEngineException do
      if Pos(Erro,UpperCase(E.Message))=0 then raise;
  end;
  Assert.IsFalse(B.InTransaction);
end;

function DadosManuais: TLancamentoManual;
begin
  Result := Default(TLancamentoManual);
  Result.Pessoa := 1;
  Result.Operacao := 'R';
  Result.Documento := 'MAN';
  Result.Descricao := 'Inicial';
  Result.Plano.Emissao := Date;
  Result.Plano.Primeiro := Date+10;
  Result.Plano.Total := 100;
  Result.Plano.Quantidade := 3;
  Result.Plano.Intervalo := 30;
end;

procedure TTestFirebird.ManualLegados;
begin
  Assert.AreEqual(2,Numero('select count(*) from lancamentos_financeiros where qtd_manual=1 and documento_base=numero_documento and grupo_manual is not null'));
end;

procedure TTestFirebird.ManualPagar;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.Pessoa := 2;
  D.Operacao := 'P';
  D.Plano.Quantidade := 1;
  D.ID := R.Persistir(D,'N','');
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where numero_documento=''MAN'' and tipo=''P'' and saldo_principal=100'));
end;

procedure TTestFirebird.ManualResiduo;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  Assert.AreEqual(1,Numero('select count(*) from lancamentos_financeiros where numero_documento=''MAN-003'' and valor_original=33.34 and data_vencimento=current_date+70'));
end;

procedure TTestFirebird.ManualFiltro;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  ConsultarTitulos(Q,2,0,False,False,0,0,1,0,'man-002');
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual<Currency>(100,Q.FieldByName('TOTAL_GRUPO').AsCurrency);
  Q.Next;
  Assert.IsTrue(Q.Eof);
end;

procedure TTestFirebird.ManualPerfil;
var
  D: TLancamentoManual;
begin
  D := DadosManuais;
  D.Pessoa := 2;
  RecusarManual(D,'N','teste','EX_MANUAL');
end;

procedure TTestFirebird.ManualInativo;
var
  D: TLancamentoManual;
begin
  D := DadosManuais;
  A.ExecSQL('update pessoas set ativo=''N'' where id=1');
  RecusarManual(D,'N','teste','EX_MANUAL');
end;

procedure TTestFirebird.ManualDuplicado;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  D.ID := 0;
  D.Documento := ' man ';
  RecusarManual(D,'N','teste','UX_MAN_');
end;

procedure TTestFirebird.ManualRollback;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.Documento := 'MAN-002';
  D.Plano.Quantidade := 1;
  R.Persistir(D,'N','');
  D.Documento := 'MAN';
  D.Plano.Quantidade := 3;
  RecusarManual(D,'N','teste','UX_MAN_');
  Assert.AreEqual(0,Numero('select count(*) from lancamentos_financeiros where numero_documento=''MAN-001'''));
  Assert.AreEqual(1,Numero('select count(*) from movimentos_financeiros where tipo_movimento=''GERACAO'''));
end;

procedure TTestFirebird.ManualAlterar;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  D.Plano.Total := 150;
  R.Persistir(D,'E','');
  Assert.AreEqual(3,Numero('select count(*) from lancamentos_financeiros where documento_base=''MAN'' and saldo_principal=50 and versao=1'));
end;

procedure TTestFirebird.ManualAuditar;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  D.Descricao := 'Revisado';
  R.Persistir(D,'E','');
  Assert.AreEqual(3,Numero('select count(*) from movimentos_financeiros where tipo_movimento=''ALTERACAO'' and detalhes_manuais containing ''Inicial'' and detalhes_manuais containing ''Revisado'''));
end;

procedure TTestFirebird.ManualConcorrencia;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  R.Persistir(D,'E','');
  RecusarManual(D,'E','teste','EX_MANUAL_ESTADO');
end;

procedure TTestFirebird.ManualQuantidadeFixa;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  D.Plano.Quantidade := 2;
  RecusarManual(D,'E','teste','EX_MANUAL_ESTADO');
end;

procedure TTestFirebird.ManualMotivo;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  RecusarManual(D,'C',' ','EX_MANUAL_MOTIVO');
end;

procedure TTestFirebird.ManualCancelar;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  R.Persistir(D,'C','Correção');
  Assert.AreEqual(3,Numero('select count(*) from lancamentos_financeiros where status=''CANCELADO'' and saldo_principal=0'));
  Assert.AreEqual(3,Numero('select count(*) from movimentos_financeiros where tipo_movimento=''CANCELAMENTO'' and justificativa=''Correção'''));
end;

procedure TTestFirebird.ManualGrupoComBaixa;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  BaixarTitulo(A,D.ID,0,10,0);
  D.ID := Numero('select id from lancamentos_financeiros where numero_documento=''MAN-002''');
  D.Revisao := 1;
  RecusarManual(D,'E','teste','EX_MANUAL_ESTADO');
  RecusarManual(D,'C','teste','EX_MANUAL_ESTADO');
end;

procedure TTestFirebird.ManualNaoAlteraVenda;
var
  D: TLancamentoManual;
begin
  D := DadosManuais;
  PrepararVenda(True);
  GerarVenda(A,'');
  D.ID := Numero('select min(id) from lancamentos_financeiros where pedido_id is not null');
  RecusarManual(D,'E','teste','EX_MANUAL_ESTADO');
  RecusarManual(D,'C','teste','EX_MANUAL_ESTADO');
end;

procedure TTestFirebird.FiltroNomeCliente;
var
  T: TTotaisConsulta;
begin
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'',' exemplo ',False);
  T := ConsolidarTitulos(Q);
  Assert.AreEqual(1,T.Receber.Parcelas);
  Assert.AreEqual(0,T.Pagar.Parcelas);
end;

procedure TTestFirebird.FiltroNomeFornecedor;
var
  T: TTotaisConsulta;
begin
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'','fornecedor',False);
  T := ConsolidarTitulos(Q);
  Assert.AreEqual<Currency>(850.50,T.Pagar.Original);
  Assert.AreEqual(0,T.Receber.Parcelas);
end;

procedure TTestFirebird.FiltroCombinado;
var
  T: TTotaisConsulta;
begin
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'FAT-502','exemplo',False);
  T := ConsolidarTitulos(Q);
  Assert.IsTrue(Q.IsEmpty);
  Assert.AreEqual(0,T.Pagar.Parcelas);
end;

procedure TTestFirebird.FiltroOcultaCancelados;
var
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  R.Persistir(D,'C','Correção');
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'MAN','',True);
  Assert.IsTrue(Q.IsEmpty);
end;

procedure TTestFirebird.FiltroApenasCancelados;
var
  T: TTotaisConsulta;
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  R.Persistir(D,'C','Correção');
  ConsultarTitulos(Q,0,6,False,False,0,0,1,0,'MAN','',True);
  T := ConsolidarTitulos(Q);
  Assert.IsFalse(Q.IsEmpty);
  Assert.AreEqual(0,T.Receber.Parcelas);
  Assert.AreEqual<Currency>(0,T.Receber.Original);
end;

procedure TTestFirebird.FiltroSaldoParcial;
var
  T: TTotaisConsulta;
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  BaixarTitulo(A,D.ID,0,10,0);
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'MAN','exemplo',False);
  T := ConsolidarTitulos(Q);
  Assert.AreEqual<Currency>(100,T.Receber.Original);
  Assert.AreEqual<Currency>(10,T.Receber.Pago);
  Assert.AreEqual<Currency>(90,T.Receber.Saldo);
end;

procedure TTestFirebird.FiltroMantemLinha;
var
  T: TTotaisConsulta;
  D: TLancamentoManual;
  R: IRepositorioManual;
begin
  D := DadosManuais;
  R := TRepositorioManual.Create(A);
  D.ID := R.Persistir(D,'N','');
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'MAN','',False);
  Q.Next;
  T := ConsolidarTitulos(Q);
  Assert.AreEqual(3,T.Receber.Parcelas);
  Assert.AreEqual('MAN-002',Q.FieldByName('NUMERO_DOCUMENTO').AsString);
end;

procedure TTestFirebird.FiltroSeparaOperacoes;
var
  T: TTotaisConsulta;
begin
  ConsultarTitulos(Q,0,0,False,False,0,0,1,0,'','',False);
  T := ConsolidarTitulos(Q);
  Assert.AreEqual<Currency>(1500,T.Receber.Saldo);
  Assert.AreEqual<Currency>(850.50,T.Pagar.Saldo);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestFirebird);
finalization
  Driver.Free;
end.
