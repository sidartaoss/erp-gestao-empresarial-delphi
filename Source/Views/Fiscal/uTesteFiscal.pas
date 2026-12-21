unit uTesteFiscal;

interface

uses System.Classes;

procedure RegistrarTeste(Pedido, Emitente: Integer; const Tipo, Detalhe: string; Codigo: Integer = 0);
procedure HistoricoLocal(Dono: TComponent; Pedido: Integer);
function CriarDANFEDemo(const XML: string; Pedido: Integer): string;
procedure AbrirPDF(const Caminho: string);

implementation

uses System.SysUtils, System.IOUtils, System.RegularExpressions, System.Types,
  Vcl.ExtCtrls, Vcl.Graphics, Vcl.Grids, Vcl.DBGrids, Winapi.Windows, Winapi.ShellAPI,
  Vcl.Forms, Vcl.StdCtrls, Vcl.Controls, FireDAC.Comp.Client, FireDAC.Stan.Param,
  Data.DB, uDMConexao, ACBrNFe, ACBrNFeDANFeFPDF, ACBrDFe.Conversao,
  ACBrNFe.Conversao, pcnConversao, pcnConversaoNFe;

procedure RegistrarTeste(Pedido, Emitente: Integer; const Tipo, Detalhe: string; Codigo: Integer);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := DataModule2.FDConnection1;
    Q.SQL.Text := 'insert into FISCAL_TESTES (PEDIDO_ID,EMITENTE_ID,TIPO,CODIGO,DETALHE) '+
      'values (:pedido,:empresa,:tipo,:codigo,:detalhe)';
    Q.ParamByName('pedido').AsInteger := Pedido;
    Q.ParamByName('empresa').AsInteger := Emitente;
    Q.ParamByName('tipo').AsString := Tipo;
    Q.ParamByName('codigo').DataType := ftInteger;
    if Codigo=0 then Q.ParamByName('codigo').Clear
    else Q.ParamByName('codigo').AsInteger := Codigo;
    Q.ParamByName('detalhe').AsString := Copy(Detalhe,1,1500);
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

type
  THistoricoFiscal = class(TForm)
  private
    PedidoID: Integer;
    Consulta: TFDQuery;
    Grade: TDBGrid;
    Titulo, Empresa: TLabel;
    Descricao: TMemo;
    Reabrir: TButton;
    procedure Montar(Pedido: Integer);
    procedure FormatarData(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure Selecionar(DataSet: TDataSet);
    procedure AbrirSelecionado(Sender: TObject);
    procedure Pintar(Sender: TObject; const Rect: TRect; DataCol: Integer;
      Column: TColumn; State: TGridDrawState);
    function ArquivoSelecionado: string;
  end;

function PastaDemonstracao: string;
begin
  Result := GetEnvironmentVariable('LOCALAPPDATA');
  if Result<>'' then Result := TPath.Combine(Result,'ERPFinanceiro\Homologacao\Demonstracao');
end;

function CorEvento(const Tipo: string): TColor;
begin
  if (Tipo='SIMULACAO') or (Tipo='XSD_INVALIDO') then Result := $002F249B
  else if Tipo='XSD_ERRO' then Result := $00005A8C
  else if Tipo='PDF_DEMO' then Result := $00934D13
  else Result := $004F6700;
end;

function THistoricoFiscal.ArquivoSelecionado: string;
var
  Nome, Pasta, Caminho: string;
begin
  Result := '';
  if Consulta.IsEmpty or (Consulta.FieldByName('TIPO').AsString<>'PDF_DEMO') then Exit;
  Nome := Consulta.FieldByName('DETALHE').AsString;
  // Somente arquivos locais gerados para o pedido selecionado.
  if not TRegEx.IsMatch(Nome,'^DANFE-DEMO-Pedido-'+IntToStr(PedidoID)+
    '-[0-9]{8}-[0-9]{6}-[0-9]{3}\.pdf\z') then Exit;
  Pasta := PastaDemonstracao;
  if Pasta='' then Exit;
  Caminho := TPath.Combine(Pasta,Nome);
  if FileExists(Caminho) then Result := Caminho;
end;

procedure THistoricoFiscal.Selecionar(DataSet: TDataSet);
var
  Tipo, Texto: string;
  Quebra: Integer;
begin
  if csDestroying in ComponentState then Exit;
  Reabrir.Enabled := False;
  Empresa.Caption := '';
  Descricao.Clear;
  Titulo.Font.Color := $00503118;
  if not Consulta.Active or Consulta.IsEmpty then
  begin
    Titulo.Caption := 'Nenhum teste registrado neste pedido';
    Descricao.Text := 'Abra a prévia XML para validar, simular uma rejeição ou gerar um DANFE de demonstração.';
    Exit;
  end;
  Tipo := Consulta.FieldByName('TIPO').AsString;
  Titulo.Caption := Consulta.FieldByName('OPERACAO').AsString+'   |   '+
    Consulta.FieldByName('RESULTADO').AsString;
  Titulo.Font.Color := CorEvento(Tipo);
  Empresa.Caption := 'Emitente   '+Consulta.FieldByName('NOME_RAZAO').AsString;
  Texto := Consulta.FieldByName('DETALHE').AsString;
  if Tipo='PDF_DEMO' then
  begin
    Reabrir.Enabled := ArquivoSelecionado<>'';
    if Reabrir.Enabled then Texto := 'Arquivo disponível   '+Texto+sLineBreak+
      'Use Reabrir DANFE para consultar o PDF original no leitor padrão.'
    else Texto := 'PDF indisponível   '+Texto+sLineBreak+
      'Confira a pasta de demonstração ou gere outra prévia.';
  end
  else if Tipo='SIMULACAO' then
  begin
    Quebra := Pos(#10,Texto);
    if Quebra>0 then Texto := Trim(Copy(Texto,1,Quebra-1))+sLineBreak+
      'Orientação   '+Trim(Copy(Texto,Quebra+1,MaxInt));
  end;
  Descricao.Text := Texto;
  Descricao.SelStart := 0;
end;

procedure THistoricoFiscal.AbrirSelecionado(Sender: TObject);
var
  Caminho: string;
begin
  Caminho := ArquivoSelecionado;
  if Caminho='' then
  begin
    Selecionar(Consulta);
    Exit;
  end;
  AbrirPDF(Caminho);
end;

procedure THistoricoFiscal.Pintar(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
var
  Tom: TColor;
  Meio: Integer;
  C: TCanvas;
begin
  if (Column.FieldName<>'RESULTADO') or Consulta.IsEmpty then
  begin
    Grade.DefaultDrawColumnCell(Rect,DataCol,Column,State);
    Exit;
  end;
  C := Grade.Canvas;
  Tom := CorEvento(Consulta.FieldByName('TIPO').AsString);
  Meio := (Rect.Top+Rect.Bottom) div 2;
  C.Brush.Color := clWhite;
  if gdSelected in State then C.Brush.Color := $00FFEBDD;
  C.FillRect(Rect);
  C.Font.Color := Tom;
  C.Font.Style := [fsBold];
  C.TextOut(Rect.Left+25,Meio-C.TextHeight('Ag') div 2,Column.Field.DisplayText);
  C.Pen.Color := Tom;
  C.Brush.Color := Tom;
  C.Ellipse(Rect.Left+8,Meio-5,Rect.Left+18,Meio+5);
  C.Font.Assign(Grade.Font);
  C.Brush.Color := Grade.Color;
end;

procedure THistoricoFiscal.FormatarData(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := FormatDateTime('dd/mm/yyyy hh:nn:ss',Sender.AsDateTime);
end;

procedure THistoricoFiscal.Montar(Pedido: Integer);
var
  Cab, Painel: TPanel;
  Fonte: TDataSource;
  Fechar: TButton;

  procedure Coluna(const Campo, Legenda: string; Largura: Integer);
  begin
    with Grade.Columns.Add do
    begin
      FieldName := Campo;
      Title.Caption := Legenda;
      Width := Largura;
      if Campo='CODIGO' then Alignment := taCenter;
    end;
  end;

begin
  PedidoID := Pedido;
  Caption := 'Histórico de validações fiscais';
  Position := poOwnerFormCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  ClientWidth := 850;
  ClientHeight := 510;
  Constraints.MinWidth := Width;
  Constraints.MinHeight := 440;
  Cab := TPanel.Create(Self);
  Cab.Parent := Self;
  Cab.Align := alTop;
  Cab.Height := 54;
  Cab.ParentBackground := False;
  Cab.Color := $00503118;
  Cab.BevelOuter := bvNone;
  Cab.Font.Color := clWhite;
  Cab.Font.Style := [fsBold];
  Cab.Caption := Format('Pedido %d    |    Testes locais    •    Sem comunicação com a SEFAZ',[Pedido]);
  Painel := TPanel.Create(Self);
  Painel.Parent := Self;
  Painel.Align := alBottom;
  Painel.Height := 213;
  Painel.BevelOuter := bvNone;
  Painel.ParentBackground := False;
  Painel.Color := $00F8F5F2;
  Titulo := TLabel.Create(Self);
  Titulo.Parent := Painel;
  Titulo.SetBounds(16,10,800,24);
  Titulo.Font.Style := [fsBold];
  Titulo.Font.Size := 11;
  Empresa := TLabel.Create(Self);
  Empresa.Parent := Painel;
  Empresa.ShowAccelChar := False;
  Empresa.AutoSize := False;
  Empresa.SetBounds(16,38,818,24);
  Empresa.Anchors := [akLeft,akTop,akRight];
  Descricao := TMemo.Create(Self);
  Descricao.Parent := Painel;
  Descricao.SetBounds(16,66,818,85);
  Descricao.Anchors := [akLeft,akTop,akRight];
  Descricao.ReadOnly := True;
  Descricao.ScrollBars := ssVertical;
  Reabrir := TButton.Create(Self);
  Reabrir.Parent := Painel;
  Reabrir.SetBounds(16,163,200,36);
  Reabrir.Caption := 'Reabrir DANFE (PDF)';
  Reabrir.Enabled := False;
  Reabrir.OnClick := AbrirSelecionado;
  Fechar := TButton.Create(Self);
  Fechar.Parent := Painel;
  Fechar.SetBounds(714,163,120,36);
  Fechar.Anchors := [akTop,akRight];
  Fechar.Caption := 'Fechar';
  Fechar.ModalResult := 2;
  Fechar.Cancel := True;
  Consulta := TFDQuery.Create(Self);
  Consulta.Connection := DataModule2.FDConnection1;
  Consulta.SQL.Text :=
    'select t.id,t.momento,t.tipo,t.codigo,t.detalhe,p.nome_razao, '+
    'case t.tipo when ''SIMULACAO'' then ''Simulação de rejeição'' when ''PDF_DEMO'' then ''DANFE de demonstração'' else ''Validação XSD'' end operacao, '+
    'case t.tipo when ''SIMULACAO'' then ''Rejeição simulada'' when ''PDF_DEMO'' then ''PDF gerado'' when ''XSD_OK'' then ''Compatível'' when ''XSD_INVALIDO'' then ''Inválida'' else ''Não concluída'' end resultado '+
    'from fiscal_testes t join pessoas p on p.id=t.emitente_id '+
    'where t.pedido_id=:pedido order by t.momento desc,t.id desc ';
  Consulta.ParamByName('pedido').AsInteger := Pedido;
  Consulta.Open;
  Consulta.FieldByName('MOMENTO').OnGetText := FormatarData;
  Fonte := TDataSource.Create(Self);
  Fonte.DataSet := Consulta;
  Grade := TDBGrid.Create(Self);
  Grade.Parent := Self;
  Grade.Align := alClient;
  Grade.ReadOnly := True;
  Grade.Options := [dgTitles,dgRowLines,dgRowSelect,dgAlwaysShowSelection];
  Grade.TitleFont.Style := [fsBold];
  Grade.DefaultDrawing := False;
  Grade.Columns.Clear;
  Coluna('MOMENTO','Data e hora',202);
  Coluna('OPERACAO','Operação',256);
  Coluna('CODIGO','Código',100);
  Coluna('RESULTADO','Resultado',244);
  Grade.DataSource := Fonte;
  Grade.OnDrawColumnCell := Pintar;
  Consulta.AfterScroll := Selecionar;
  Selecionar(Consulta);
  ActiveControl := Grade;
end;

procedure HistoricoLocal(Dono: TComponent; Pedido: Integer);
var
  Tela: THistoricoFiscal;
begin
  if Pedido<=0 then Exit;
  Tela := THistoricoFiscal.CreateNew(Dono);
  try
    Tela.Montar(Pedido);
    Tela.ShowModal;
  finally
    Tela.Free;
  end;
end;

function CriarDANFEDemo(const XML: string; Pedido: Integer): string;
var
  N: TACBrNFe;
  Relatorio: TACBrNFeDANFeFPDF;
  Buffer: TMemoryStream;
  Pasta: string;
  Cab: array[0..4] of AnsiChar;
begin
  Pasta := PastaDemonstracao;
  if Pasta='' then raise Exception.Create('Pasta local do usuário indisponível.');
  N := TACBrNFe.Create(nil);
  try
    N.Configuracoes.Geral.ModeloDF := moNFe;
    N.Configuracoes.Geral.VersaoDF := ve400;
    N.Configuracoes.WebServices.Ambiente := taHomologacao;
    N.Configuracoes.Arquivos.Salvar := False;
    N.Configuracoes.Geral.Salvar := False;
    if not N.NotasFiscais.LoadFromString(XML) or (N.NotasFiscais.Count<>1) then
      raise Exception.Create('XML de demonstração inválido.');
    with N.NotasFiscais.Items[0].NFe do
    begin
      if (Ide.tpAmb<>taHomologacao) or (Ide.modelo<>55) or (procNFe.nProt<>'') then
        raise Exception.Create('Use uma prévia de homologação sem protocolo.');
      InfAdic.infCpl := 'DEMONSTRACAO - SEM VALOR FISCAL - SEM ASSINATURA OU AUTORIZACAO';
    end;
    Relatorio := TACBrNFeDANFeFPDF.Create(N);
    Relatorio.Sistema := 'ERP | DEMONSTRACAO - SEM VALOR FISCAL';
    N.DANFE := Relatorio;
    Buffer := TMemoryStream.Create;
    try
      N.NotasFiscais.ImprimirPDF(Buffer);
      Buffer.Position := 0;
      if (Buffer.Read(Cab,SizeOf(Cab))<>SizeOf(Cab)) or
         not CompareMem(@Cab[0],PAnsiChar(AnsiString('%PDF-')),5) then
        raise Exception.Create('O ACBr não retornou um PDF válido.');
      TDirectory.CreateDirectory(Pasta);
      Result := TPath.Combine(Pasta,Format('DANFE-DEMO-Pedido-%d-%s.pdf',
        [Pedido,FormatDateTime('yyyymmdd-hhnnss-zzz',Now)]));
      Buffer.SaveToFile(Result);
    finally
      Buffer.Free;
    end;
  finally
    N.Free;
  end;
end;

procedure AbrirPDF(const Caminho: string);
begin
  if NativeInt(ShellExecute(0,'open',PChar(Caminho),nil,nil,SW_SHOWNORMAL))<=32 then
    raise Exception.Create('Abra o PDF salvo em '+Caminho);
end;

end.
