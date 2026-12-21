unit TestFirebird;

interface

uses
  System.SysUtils, DUnitX.TestFramework, FireDAC.Comp.Client,
  uPessoa, uEnderecos, uPedido;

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
    procedure Abrir(var C: TFDConnection);
    procedure SalvarPedido;
    function Numero(const SQL: string): Integer;
  public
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
  uPessoaRepository, uEnderecoRepository, uProduto, uProdutoRepository,
  uPedidoRepository, uFinanceiroRepository, uFiscalRepository, uItemVenda;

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
  BaixarTitulo(A, Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001'''), 15, 1515);
  Assert.AreEqual(1, Numero('select count(*) from lancamentos_financeiros where status=''BAIXADO'' ' +
    'and valor_juros=15 and valor_pago=1515 and data_pagamento is not null'));
end;

procedure TTestFirebird.ImpedirSegundaBaixa;
var
  ID: Integer;
begin
  ID := Numero('select id from lancamentos_financeiros where numero_documento=''NF-1001''');
  BaixarTitulo(A, ID, 0, 1500);
  try
    BaixarTitulo(B, ID, 10, 1510);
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

initialization
  TDUnitX.RegisterTestFixture(TTestFirebird);
finalization
  Driver.Free;
end.
