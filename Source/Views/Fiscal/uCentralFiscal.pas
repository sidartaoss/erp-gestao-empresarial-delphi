unit uCentralFiscal;

interface

uses System.Classes, FireDAC.Comp.Client, uNFeService;

type
  TModoCentral = (mcConsulta = 1, mcCancelamento, mcDanfe, mcRejeicoes);

procedure AbrirCentralFiscal(Dono: TComponent; Modo: TModoCentral;
  Conexao: TFDConnection; const Servico: INFeService);

implementation

uses System.SysUtils, Data.DB, Vcl.Forms, Vcl.Controls, Vcl.Graphics,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.DBGrids, Vcl.Dialogs,
  uFiscalRepository, uFiscal, uTesteFiscal, uConfirmacao, uConfiguracao;

type
  TCentralFiscal = class(TForm)
  private
    Modo: TModoCentral;
    Servico: INFeService;
    Q: TFDQuery;
    Busca: TEdit;
    Filtro: TComboBox;
    Inicio, Fim: TDateTimePicker;
    Resumo: TLabel;
    Detalhe: TMemo;
    Acao, Gerenciar, Limpar: TButton;
    procedure Montar;
    procedure Atualizar(Sender: TObject);
    procedure Selecionar(DataSet: TDataSet);
    procedure Executar(Sender: TObject);
    function Campo(const Nome: string): string;
  end;

procedure TCentralFiscal.Montar;
const
  Titulos: array[TModoCentral] of string = ('Consulta de NF-e', 'Cancelamento de NF-e',
    'DANFE em PDF', 'Central de rejeições');
var
  Grade: TDBGrid;
  Fonte: TDataSource;
  Faixa: TPanel;

  procedure Posicionar(C: TControl; X,Y,W,H: Integer);
  begin
    C.Parent := Self;
    C.SetBounds(X,Y,W,H);
  end;

  function Rotulo(const Texto: string; X,Y: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := X;
    Result.Top := Y;
    Result.Caption := Texto;
  end;

  function Botao(const Texto: string; X,Y,W: Integer; Evento: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Posicionar(Result,X,Y,W,34);
    Result.Caption := Texto;
    Result.OnClick := Evento;
  end;

  function DataFiltro(X: Integer): TDateTimePicker;
  begin
    Result := TDateTimePicker.Create(Self);
    Posicionar(Result,X,78,142,28);
    Result.Date := Date;
    Result.ShowCheckbox := True;
    Result.Checked := False;
  end;

  procedure Coluna(const Nome, Titulo: string; Largura: Integer);
  begin
    with Grade.Columns.Add do
    begin
      FieldName := Nome;
      Title.Caption := Titulo;
      Width := Largura;
    end;
  end;

begin
  Caption := Titulos[Modo];
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  Font.Name := 'Segoe UI';
  Font.Height := -14;
  Color := $00F8F6F3;
  ClientWidth := 936;
  ClientHeight := 535;
  Faixa := TPanel.Create(Self);
  Posicionar(Faixa,0,0,936,44);
  Faixa.ParentBackground := False;
  Faixa.Color := $00503118;
  Faixa.Font.Color := clWhite;
  Faixa.Font.Style := [fsBold];
  Faixa.Caption := Caption + '    |    HOMOLOGAÇÃO    •    Sem valor fiscal';
  Busca := TEdit.Create(Self);
  Posicionar(Busca,16,78,244,28);
  Busca.MaxLength := 44;
  Filtro := TComboBox.Create(Self);
  Posicionar(Filtro,270,78,157,28);
  Filtro.Style := csDropDownList;
  Filtro.Items.Add('Todas');
  if Modo = mcRejeicoes then
  begin
    Rotulo('Código da rejeição',16,53);
    Busca.NumbersOnly := True;
    Busca.MaxLength := 4;
    Rotulo('Origem',270,53);
    Filtro.Items.Add('LOCAL');
    Filtro.Items.Add('HOMOLOGACAO');
    Rotulo('Evento de',438,53);
  end
  else
  begin
    Rotulo('Pedido, cliente, NF-e ou chave',16,53);
    Rotulo('Situação',270,53);
    Filtro.Items.Add('DEMO');
    Filtro.Items.Add('AUTORIZADA');
    if Modo = mcConsulta then
    begin
      Filtro.Items.Add('VALIDADA');
      Filtro.Items.Add('PENDENTE');
      Filtro.Items.Add('REJEITADA');
      Filtro.Items.Add('CANCELANDO');
      Filtro.Items.Add('CANCELADA');
    end;
    Rotulo('Pedido de',438,53);
  end;
  Filtro.ItemIndex := 0;
  Rotulo('Até',590,53);
  Inicio := DataFiltro(438);
  Fim := DataFiltro(590);
  Botao('Buscar',744,75,84,Atualizar).Default := True;
  Limpar := Botao('Limpar',838,75,82,Atualizar);
  Fonte := TDataSource.Create(Self);
  Fonte.DataSet := Q;
  Grade := TDBGrid.Create(Self);
  Posicionar(Grade,16,122,904,190);
  Grade.ReadOnly := True;
  Grade.Options := [dgTitles,dgRowSelect,dgAlwaysShowSelection,dgColLines,dgRowLines,dgColumnResize];
  Grade.DataSource := Fonte;
  Coluna('ID','Pedido',60);
  if Modo = mcRejeicoes then Coluna('MOMENTO','Evento',153)
  else Coluna('MOMENTO','Emissão pedido',153);
  Coluna('CLIENTE','Cliente',209);
  Coluna('NUMERO','NF-e',87);
  Coluna('SERIE','Série',47);
  Coluna('ESTADO','Situação',118);
  Coluna('CODIGO','Código',60);
  Coluna('ORIGEM','Origem',119);
  Resumo := Rotulo('',16,322);
  Resumo.Font.Style := [fsBold];
  Detalhe := TMemo.Create(Self);
  Posicionar(Detalhe,16,350,904,116);
  Detalhe.ReadOnly := True;
  Detalhe.ScrollBars := ssVertical;
  Acao := Botao('',16,484,246,Executar);
  Gerenciar := Botao('Gerenciar NF-e',274,484,170,Executar);
  with Botao('Fechar',808,484,112,nil) do
  begin
    Cancel := True;
    ModalResult := mrCancel;
  end;
  Q.AfterScroll := Selecionar;
  Atualizar(Self);
end;

function TCentralFiscal.Campo(const Nome: string): string;
begin
  Result := Trim(Q.FieldByName(Nome).AsString);
end;

procedure TCentralFiscal.Atualizar(Sender: TObject);
var
  De, Ate: TDateTime;
  Valor: string;
begin
  if Sender = Limpar then
  begin
    Busca.Clear;
    Filtro.ItemIndex := 0;
    Inicio.Checked := False;
    Fim.Checked := False;
  end;
  De := 0;
  Ate := 0;
  Valor := '';
  if Inicio.Checked then De := Trunc(Inicio.Date);
  if Fim.Checked then Ate := Trunc(Fim.Date);
  if Filtro.ItemIndex > 0 then Valor := Filtro.Text;
  try
    ConsultarCentral(Q,Modo=mcRejeicoes,Modo in [mcCancelamento,mcDanfe],
      Trim(Busca.Text),Valor,De,Ate);
  finally
    Selecionar(Q);
  end;
end;

procedure TCentralFiscal.Selecionar(DataSet: TDataSet);
var
  Local, Demo: Boolean;
  Estado: string;
begin
  if csDestroying in ComponentState then Exit;
  Gerenciar.Enabled := Q.Active and not Q.IsEmpty;
  Acao.Enabled := Gerenciar.Enabled;
  Acao.Visible := True;
  Acao.Caption := 'Selecione um registro';
  Detalhe.Clear;
  Resumo.Font.Color := $00503118;
  Resumo.Caption := 'Nenhum resultado. Confira os filtros ou use F8 para iniciar uma prévia.';
  if not Gerenciar.Enabled then Exit;
  Local := Campo('ORIGEM') = 'LOCAL';
  Estado := Campo('ESTADO');
  Demo := Estado = 'DEMO';
  Resumo.Caption := 'Pedido '+Campo('ID')+'    |    '+Campo('ORIGEM')+'    |    '+Estado;
  if Modo = mcRejeicoes then Resumo.Font.Color := clMaroon
  else if Estado = 'AUTORIZADA' then Resumo.Font.Color := clGreen
  else if Estado = 'REJEITADA' then Resumo.Font.Color := clMaroon;
  if Local then Detalhe.Lines.Add('Simulação local sem assinatura, transmissão ou alteração da NF-e.')
  else Detalhe.Lines.Add('Chave  '+Campo('CHAVE')+'    Protocolo  '+Campo('PROTOCOLO'));
  if Local and (Modo = mcRejeicoes) then
    // A prévia grava código, motivo e orientação juntos no histórico local.
    Detalhe.Lines.Add(Campo('MOTIVO'))
  else if Campo('MOTIVO') <> '' then
    Detalhe.Lines.Add(Campo('CODIGO')+'  '+Campo('MOTIVO'));
  case Modo of
    mcConsulta:
      if Demo then Acao.Caption := 'Prévia XML e simulações'
      else
      begin
        Acao.Caption := 'Consultar na SEFAZ';
        Acao.Enabled := AcoesNFe(Estado,True,True).Consultar;
      end;
    mcCancelamento:
      if Demo then Acao.Caption := 'Simular cancelamento'
      else Acao.Caption := 'Cancelar na SEFAZ...';
    mcDanfe:
      if Demo then Acao.Caption := 'Abrir DANFE demo (PDF)'
      else Acao.Caption := 'Gerar DANFE (PDF)';
    mcRejeicoes:
      begin
        if not Local then Detalhe.Lines.Add(OrientacaoCentral(Q.FieldByName('CODIGO').AsInteger));
        Acao.Caption := 'Histórico local';
        Acao.Visible := Local;
      end;
  end;
  if ModoDemo and not Local then
  begin
    Acao.Enabled := False;
    Detalhe.Lines.Add('DEMO permite apenas simulações locais.');
    Exit;
  end;
  if not Local and (Modo in [mcConsulta,mcCancelamento]) and
     (Trim(LerFiscal.NumeroSerie) = '') then
  begin
    Acao.Enabled := False;
    Detalhe.Lines.Add('Configure o certificado para operações na SEFAZ de homologação.');
  end;
end;

procedure TCentralFiscal.Executar(Sender: TObject);
var
  Tela: TfrmFiscal;
  Operacao: TAcaoCentral;
  Pedido: Integer;
  Texto: string;
begin
  if not Q.Active or Q.IsEmpty then Exit;
  Pedido := Q.FieldByName('ID').AsInteger;
  Operacao := acGerenciar;
  if Sender = Acao then
    case Modo of
      mcRejeicoes:
        begin
          HistoricoLocal(Self,Pedido);
          Exit;
        end;
      mcConsulta:
        if Campo('ESTADO') = 'DEMO' then Operacao := acPrevia else Operacao := acConsultar;
      mcDanfe:
        if Campo('ESTADO') = 'DEMO' then Operacao := acPDFDemo else Operacao := acDanfe;
      mcCancelamento:
        if Campo('ESTADO') = 'DEMO' then
        begin
          Texto := '';
          if not InputQuery('Simulação local','Justificativa (15 a 255 caracteres)',Texto) then Exit;
          if not PodeSimularCancelamento(Campo('ESTADO'),Campo('ORIGEM'),Texto) then
            raise Exception.Create('Informe uma justificativa de 15 a 255 caracteres.');
          if ConfirmarAcao('Simulação local','Simular cancelamento da NF-e do pedido '+IntToStr(Pedido)+' sem transmissão?') then
            ShowMessage('Cancelamento simulado. Pedido e nota permanecem inalterados.');
          Exit;
        end
        else Operacao := acCancelar;
    end;
  Tela := TfrmFiscal.Create(Self);
  try
    Tela.Servico := Servico;
    Tela.ExecutarCentral(Pedido,Q.FieldByName('EMITENTE_ID').AsInteger,
      Campo('CHAVE'),Campo('ESTADO'),Operacao);
  finally
    Tela.Free;
    Atualizar(Self);
  end;
end;

procedure AbrirCentralFiscal(Dono: TComponent; Modo: TModoCentral;
  Conexao: TFDConnection; const Servico: INFeService);
var
  Tela: TCentralFiscal;
begin
  Tela := TCentralFiscal.CreateNew(Dono);
  try
    Tela.Modo := Modo;
    Tela.Servico := Servico;
    Tela.Q := TFDQuery.Create(Tela);
    Tela.Q.Connection := Conexao;
    Tela.Montar;
    Tela.ShowModal;
  finally
    Tela.Free;
  end;
end;

end.
