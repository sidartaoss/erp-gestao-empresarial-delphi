unit uPreviaXML;

interface

procedure AbrirPreviaXML(const XML, PastaSchemas: string; Pedido, Emitente: Integer);

implementation

uses
  Winapi.Windows, Winapi.Messages, Winapi.ActiveX, System.Classes, System.SysUtils,
  System.IOUtils, System.Variants, System.Win.ComObj, System.RegularExpressions,
  Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.Graphics,
  Vcl.Dialogs, Vcl.Clipbrd, uTesteFiscal;

const
  NS = 'http://www.portalfiscal.inf.br/nfe';
  XSD = 'http://www.w3.org/2001/XMLSchema';
  Azul = $00503118;
  Verde = $005B6B00;

type
  TPreviaXML = class(TForm)
  private
    Original, Pasta: string;
    NumeroPedido, EmpresaID: Integer;
    Cenario: TComboBox;
    Documento: OleVariant;
    Editor: TRichEdit;
    Resultado: TMemo;
    procedure PDFDemo(Sender: TObject);
    procedure Simular(Sender: TObject);
    procedure Historico(Sender: TObject);
    procedure Gravar(const Tipo, Mensagem: string; Codigo: Integer = 0);
    procedure Copiar(Sender: TObject);
    procedure Salvar(Sender: TObject);
    procedure Validar(Sender: TObject);
    procedure Exibir;
    procedure Montar;
    function Valor(const Caminho: string): string;
  end;

function NovoDOM: OleVariant;
begin
  Result := CreateOleObject('Msxml2.DOMDocument.6.0');
  Result.async := False;
  Result.resolveExternals := False;
  Result.validateOnParse := False;
  Result.setProperty('ProhibitDTD',True);
  Result.setProperty('SelectionNamespaces','xmlns:n="'+NS+'" xmlns:xs="'+XSD+'" xmlns:ds="http://www.w3.org/2000/09/xmldsig#"');
end;

function TPreviaXML.Valor(const Caminho: string): string;
var
  No: OleVariant;
begin
  No := Documento.selectSingleNode('/n:NFe/n:infNFe/'+Caminho);
  if VarIsClear(No) or VarIsNull(No) then Result := '-'
  else Result := No.text;
end;

procedure TPreviaXML.Copiar(Sender: TObject);
begin
  Clipboard.AsText := Original;
  ShowMessage('XML original copiado, sem numeração de linhas.');
end;

procedure TPreviaXML.Salvar(Sender: TObject);
var
  D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Title := 'Salvar prévia sem assinatura';
    D.Filter := 'Documento XML (*.xml)|*.xml';
    D.DefaultExt := 'xml';
    D.Options := [ofOverwritePrompt,ofPathMustExist,ofNoChangeDir];
    D.FileName := Format('pedido-%d-previa-sem-assinatura.xml',[NumeroPedido]);
    if D.Execute then TFile.WriteAllBytes(D.FileName,TEncoding.UTF8.GetBytes(Original));
  finally
    D.Free;
  end;
end;

procedure TPreviaXML.Gravar(const Tipo, Mensagem: string; Codigo: Integer);
begin
  try
    RegistrarTeste(NumeroPedido,EmpresaID,Tipo,Mensagem,Codigo);
  except
    on E: Exception do
      ShowMessage('O histórico local não foi gravado. Confira o script 12.'+sLineBreak+E.Message);
  end;
end;

procedure TPreviaXML.Historico(Sender: TObject);
begin
  HistoricoLocal(Self,NumeroPedido);
end;

procedure TPreviaXML.PDFDemo(Sender: TObject);
var
  Caminho: string;
begin
  Screen.Cursor := crHourGlass;
  try
    Caminho := CriarDANFEDemo(Original,NumeroPedido);
  finally
    Screen.Cursor := crDefault;
  end;
  Resultado.Font.Color := Azul;
  Resultado.Text := 'DANFE de demonstração • Sem assinatura e sem valor fiscal'+sLineBreak+Caminho;
  Gravar('PDF_DEMO',ExtractFileName(Caminho));
  AbrirPDF(Caminho);
end;

procedure TPreviaXML.Simular(Sender: TObject);
const
  Codigos: array[0..2] of Integer = (203,204,539);
  Orientacoes: array[0..2] of string = (
    'Confira a habilitação do emitente para emitir NF-e na UF e no ambiente selecionado.',
    'Consulte a chave da nota e confira o protocolo antes de considerar um novo envio.',
    'Compare CNPJ, série, número e chave com a nota já registrada. Concilie a divergência antes de reenviar.');
var
  I: Integer;
begin
  I := Cenario.ItemIndex;
  if (I<0) or (I>High(Codigos)) then Exit;
  Resultado.Font.Color := clMaroon;
  Resultado.Text := 'SIMULAÇÃO LOCAL   |   '+Cenario.Items[I]+sLineBreak+Orientacoes[I];
  Gravar('SIMULACAO',Cenario.Items[I]+sLineBreak+Orientacoes[I],Codigos[I]);
end;

procedure TPreviaXML.Validar(Sender: TObject);
const
  Arquivos: array[0..3] of string = ('nfe_v4.00.xsd','tiposBasico_v4.00.xsd',
    'DFeTiposBasicos_v1.00.xsd','xmldsig-core-schema_v1.01.xsd');
  CaminhoAssinatura = '/xs:schema/xs:complexType[@name="TNFe"]/xs:sequence/xs:element[@ref="ds:Signature"]';
var
  Temp, Nome, Leiaute, Mensagem: string;
  Schema, Nos, Cache, Doc, Erro, No: OleVariant;
begin
  Resultado.Font.Color := clMaroon;
  Screen.Cursor := crHourGlass;
  try
    try
      Leiaute := TPath.Combine(Pasta,'leiauteNFe_v4.00.xsd');
      if not FileExists(Leiaute) then raise Exception.Create('Arquivo ausente: '+Leiaute);
      Schema := NovoDOM;
      if not Boolean(Schema.load(Leiaute)) then raise Exception.Create(VarToStr(Schema.parseError.reason));
      Nos := Schema.selectNodes(CaminhoAssinatura);
      if Integer(Nos.length)<>1 then raise Exception.Create('Leiaute incompatível com a prévia da NF-e 4.00.');
      // Apenas a assinatura direta de TNFe é opcional nesta cópia.
      No := Nos.item[0];
      No.setAttribute('minOccurs','0');
      Temp := TPath.Combine(TPath.GetTempPath,TPath.GetRandomFileName);
      if not CreateDir(Temp) then raise Exception.Create('Falha ao criar pasta temporária.');
      try
        for Nome in Arquivos do
          TFile.Copy(TPath.Combine(Pasta,Nome),TPath.Combine(Temp,Nome));
        Schema.save(TPath.Combine(Temp,'leiauteNFe_v4.00.xsd'));
        Cache := CreateOleObject('Msxml2.XMLSchemaCache.6.0');
        Cache.add(NS,TPath.Combine(Temp,'nfe_v4.00.xsd'));
        Doc := NovoDOM;
        if not Boolean(Doc.loadXML(Original)) then raise Exception.Create(VarToStr(Doc.parseError.reason));
        Doc.schemas := Cache;
        Erro := Doc.validate;
        if Integer(Erro.errorCode)<>0 then
        begin
          Mensagem := Trim(VarToStr(Erro.reason));
          Resultado.Text := 'Falha na estrutura XSD: '+Mensagem;
          Gravar('XSD_INVALIDO',Resultado.Text);
          Exit;
        end;
        if (Valor('n:ide/n:tpAmb')<>'2') or (Valor('n:ide/n:mod')<>'55') then
          raise Exception.Create('Esperado modelo 55 em homologação.');
        Resultado.Font.Color := Verde;
        Resultado.Text := 'Estrutura compatível com a prévia XSD 4.00 (assinatura opcional).'+sLineBreak+
          'Sem verificação criptográfica, validação tributária ou autorização da SEFAZ.';
        Gravar('XSD_OK',Resultado.Text);
      finally
        Doc := Unassigned;
        Cache := Unassigned;
        for Nome in Arquivos do
          if FileExists(TPath.Combine(Temp,Nome)) then TFile.Delete(TPath.Combine(Temp,Nome));
        if FileExists(TPath.Combine(Temp,'leiauteNFe_v4.00.xsd')) then
          TFile.Delete(TPath.Combine(Temp,'leiauteNFe_v4.00.xsd'));
        RemoveDir(Temp);
      end;
    except
      on E: Exception do
      begin
        Resultado.Font.Color := clMaroon;
        Resultado.Text := 'Validação não concluída: '+E.Message+sLineBreak+'Confira [Fiscal] Schemas em '+Pasta;
        Gravar('XSD_ERRO',E.Message);
      end;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;
procedure TPreviaXML.Exibir;
var
  Linhas: TStringList;
  I, Inicio: Integer;
  M: TMatch;
  Token: TRegEx;

  procedure Linha(Nivel: Integer; const S: string);
  begin
    Linhas.Add(Format('%.4d   ',[Linhas.Count+1])+StringOfChar(' ',Nivel*2)+S);
  end;

  procedure Visitar(const No: OleVariant; Nivel: Integer);
  var
    Filho, Atributo: OleVariant;
    J: Integer;
    Nome, Tag: string;
  begin
    if Integer(No.nodeType)<>1 then Exit;
    if Integer(No.selectNodes('*').length)=0 then
    begin
      Linha(Nivel,StringReplace(VarToStr(No.xml),' xmlns="'+NS+'"','',[]));
      Exit;
    end;
    Nome := No.nodeName;
    Tag := '<'+Nome;
    for J := 0 to Integer(No.attributes.length)-1 do
    begin
      Atributo := No.attributes.item[J];
      Tag := Tag+' '+VarToStr(Atributo.xml);
    end;
    Linha(Nivel,Tag+'>');
    for J := 0 to Integer(No.childNodes.length)-1 do
    begin
      Filho := No.childNodes.item[J];
      Visitar(Filho,Nivel+1);
    end;
    Linha(Nivel,'</'+Nome+'>');
  end;

  procedure Cor(Posicao,Tamanho: Integer; Tom: TColor);
  begin
    Editor.SelStart := Posicao;
    Editor.SelLength := Tamanho;
    Editor.SelAttributes.Color := Tom;
  end;

begin
  Linhas := TStringList.Create;
  try
    if Original.StartsWith('<?xml') then Linha(0,Copy(Original,1,Pos('?>',Original)+1));
    Visitar(Documento.documentElement,0);
    Token := TRegEx.Create('</?[\w:.-]+|\?>|/?>|<\?xml|"[^"]*"|[\w:.-]+(?==)');
    Editor.Lines.BeginUpdate;
    try
      Editor.Text := Linhas.Text;
      for I := 0 to Linhas.Count-1 do
      begin
        Inicio := Editor.Perform(EM_LINEINDEX,I,0);
        Cor(Inicio,4,$00917B69);
        for M in Token.Matches(Linhas[I]) do
          case M.Value[1] of
            '<','>','/','?': Cor(Inicio+M.Index-1,M.Length,$00A34313);
            '"': Cor(Inicio+M.Index-1,M.Length,Verde);
          else
            Cor(Inicio+M.Index-1,M.Length,$00853389);
          end;
      end;
      Editor.SelStart := 0;
      Editor.SelLength := 0;
    finally
      Editor.Lines.EndUpdate;
    end;
    Editor.Perform(WM_VSCROLL,SB_TOP,0);
    Editor.ReadOnly := True;
  finally
    Linhas.Free;
  end;
end;

procedure TPreviaXML.Montar;
var
  Cabecalho, Rodape: TPanel;
  Total: string;

  procedure Rotulo(Y: Integer; const Texto: string; Tamanho: Integer; Tom: TColor);
  var
    L: TLabel;
  begin
    L := TLabel.Create(Self);
    L.Parent := Cabecalho;
    L.AutoSize := False;
    L.SetBounds(18,Y,Cabecalho.ClientWidth-36,26);
    L.Anchors := [akLeft,akRight,akTop];
    L.ShowAccelChar := False;
    L.Font.Size := Tamanho;
    L.Font.Color := Tom;
    if Y=10 then L.Font.Style := [fsBold];
    L.Caption := Texto;
  end;

  function Botao(X,Largura: Integer; const Texto: string; Acao: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Rodape;
    Result.SetBounds(X,77,Largura,36);
    Result.Caption := Texto;
    Result.OnClick := Acao;
  end;

begin
  Documento := NovoDOM;
  if not Boolean(Documento.loadXML(Original)) then
    raise Exception.Create('XML malformado: '+VarToStr(Documento.parseError.reason));
  Caption := Format('Prévia XML da NF-e  |  Pedido %d',[NumeroPedido]);
  Position := poOwnerFormCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  ClientWidth := 930;
  ClientHeight := 618;
  Constraints.MinWidth := 856 + (Width - ClientWidth);
  Constraints.MinHeight := 425;
  Cabecalho := TPanel.Create(Self);
  Cabecalho.Parent := Self;
  Cabecalho.Align := alTop;
  Cabecalho.Height := 104;
  Cabecalho.BevelOuter := bvNone;
  Cabecalho.ParentBackground := False;
  Cabecalho.Color := Azul;
  Total := StringReplace(Valor('n:total/n:ICMSTot/n:vNF'),'.',',',[]);
  Rotulo(10,Format('Pedido %d    |    NF-e %s    |    Série %s    |    R$ %s',
    [NumeroPedido,Valor('n:ide/n:mod'),Valor('n:ide/n:serie'),Total]),12,clWhite);
  Rotulo(42,'Emitente   '+Valor('n:emit/n:xNome')+'     •     Itens   '+
    IntToStr(Integer(Documento.selectNodes('/n:NFe/n:infNFe/n:det').length)),10,clWhite);
  Rotulo(70,'HOMOLOGAÇÃO     •     SEM ASSINATURA     •     Sem valor fiscal ou reserva de número',10,$0088DAFF);
  Rodape := TPanel.Create(Self);
  Rodape.Parent := Self;
  Rodape.Align := alBottom;
  Rodape.Height := 175;
  Rodape.BevelOuter := bvNone;
  Rodape.ParentBackground := False;
  Rodape.Color := $00F8F5F2;
  Resultado := TMemo.Create(Self);
  Resultado.Parent := Rodape;
  Resultado.SetBounds(16,8,Rodape.ClientWidth-32,60);
  Resultado.Anchors := [akLeft,akTop,akRight];
  Resultado.ReadOnly := True;
  Resultado.ScrollBars := ssVertical;
  Resultado.Text := 'Estrutura ainda não verificada. A validação local dispensa a assinatura digital.'+
    sLineBreak+'Copiar e salvar usam o XML original, sem cores ou números de linha.';
  Botao(16,206,'Validar estrutura XSD',Validar).Font.Style := [fsBold];
  Botao(234,124,'Copiar XML',Copiar);
  Botao(370,124,'Salvar XML',Salvar);
  Botao(506,178,'DANFE demo (PDF)',PDFDemo);
  Botao(696,144,'Histórico local',Historico);
  Cenario := TComboBox.Create(Self);
  Cenario.Parent := Rodape;
  Cenario.Style := csDropDownList;
  Cenario.SetBounds(16,129,478,30);
  Cenario.Items.Add('203 - Emitente não habilitado');
  Cenario.Items.Add('204 - Duplicidade de NF-e');
  Cenario.Items.Add('539 - Duplicidade com chave diferente');
  Cenario.ItemIndex := 0;
  Botao(506,178,'Simular rejeição',Simular).Top := 122;
  with Botao(Rodape.ClientWidth-132,116,'Fechar',nil) do
  begin
    Top := 122;
    Anchors := [akTop,akRight];
    ModalResult := mrCancel;
    Cancel := True;
  end;
  Editor := TRichEdit.Create(Self);
  Editor.Parent := Self;
  Editor.Align := alClient;
  Editor.Font.Name := 'Consolas';
  Editor.Font.Size := 10;
  Editor.Font.Color := Azul;
  Editor.ScrollBars := ssBoth;
  Editor.WordWrap := False;
  Editor.PlainText := True;
  Editor.MaxLength := MaxInt;
  Exibir;
end;

procedure AbrirPreviaXML(const XML, PastaSchemas: string; Pedido, Emitente: Integer);
var
  Tela: TPreviaXML;
  HR: HRESULT;
begin
  HR := CoInitialize(nil);
  try
    Tela := TPreviaXML.CreateNew(Application);
    try
      Tela.Original := XML;
      Tela.Pasta := ExpandFileName(PastaSchemas);
      Tela.NumeroPedido := Pedido;
      Tela.EmpresaID := Emitente;
      Tela.Montar;
      Tela.ShowModal;
    finally
      Tela.Free;
    end;
  finally
    if HR>=0 then CoUninitialize;
  end;
end;

end.
