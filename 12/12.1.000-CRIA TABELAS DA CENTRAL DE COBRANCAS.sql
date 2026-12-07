{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 0 and ver_build = 0
}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'DULT_ATLZ_COBRANCAS'}
alter table tabparam add dult_atlz_cobrancas data_hora;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'AFILIADO_REDE_ANCORA'}
alter table tabparam add afiliado_rede_ancora bool_str;
{$endif}

{$ifnexists domain cod_cna_rede_ancora}
create domain cod_cna_rede_ancora varchar(20);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'PRODUTOS' and rdb$field_name = 'COD_CNA_REDE_ANCORA'}
alter table produtos add cod_cna_rede_ancora cod_cna_rede_ancora;
{$endif}

  /******************************************************************************/
  /****      FUNÇÕES PARA CÁLCULO DE JUROS, MULTA E VALOR DEVEDOR            ****/
  /******************************************************************************/

set term ^ ;

-- Função CALCULAR_JUROS
create or alter function CALCULAR_JUROS(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2),
    data_vencto_real date,
    njurosmora decimal(10,4)
) returns double precision
as
  declare variable dias_atraso integer;
  declare variable juros double precision;
  declare variable valor_liquido double precision;
begin
  dias_atraso = datediff(day from data_vencto_real to current_date);
  valor_liquido = cast(valor_nominal - vr_abatimento as double precision);
  
  if (dias_atraso > 0) then
      juros = valor_liquido * cast(njurosmora as double precision) * 0.01 * dias_atraso / 30;
  else
      juros = 0;
      
  return coalesce(juros, 0);
end
^

-- Função CALCULAR_MULTA
create or alter function CALCULAR_MULTA(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2),
    data_vencto_real date,
    multa_existente decimal(15,2),
    npercmulta decimal(10,4)
) returns double precision
as
  declare variable dias_atraso integer;
  declare variable multa double precision;
  declare variable valor_liquido double precision;
begin
  dias_atraso = datediff(day from data_vencto_real to current_date);
  valor_liquido = cast(valor_nominal - vr_abatimento as double precision);
  
  if (dias_atraso > 0 and coalesce(multa_existente, 0) = 0) then
      multa = valor_liquido * cast(npercmulta as double precision) * 0.01;
  else
      multa = coalesce(multa_existente, 0);
      
  return multa;
end
^

-- Função CALCULAR_VALOR_DEVEDOR
create or alter function CALCULAR_VALOR_DEVEDOR(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2),
    desconto decimal(15,2),
    multa decimal(15,2),
    data_vencto_real date,
    njurosmora decimal(10,4),
    npercmulta decimal(10,4)
) returns double precision
as
  declare variable vr_juros double precision;
  declare variable vr_multa double precision;
  declare variable vr_devedor double precision;
  declare variable valor_liquido double precision;
begin
  valor_liquido = cast(valor_nominal - vr_abatimento as double precision);
  
  -- Calcula juros
  vr_juros = CALCULAR_JUROS(valor_nominal, vr_abatimento, data_vencto_real, njurosmora);
  
  -- Calcula multa
  vr_multa = CALCULAR_MULTA(valor_nominal, vr_abatimento, data_vencto_real, multa, npercmulta);
  
  -- Calcula valor total devedor
  vr_devedor = valor_liquido + vr_juros + vr_multa - coalesce(desconto, 0);
  
  return vr_devedor;
end
^

-- Função CALCULAR_DIAS_ATRASO
create or alter function CALCULAR_DIAS_ATRASO(
    data_vencto_real date
) returns integer
as
begin
    return datediff(day from data_vencto_real to current_date);
end
^

-- Função CALCULAR_VALOR_LIQUIDO
create or alter function CALCULAR_VALOR_LIQUIDO(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2)
) returns double precision
as
begin
  return cast(valor_nominal - coalesce(vr_abatimento, 0) as double precision);
end
^

-- Função CALCULAR_ENCARGOS_TOTAIS
create or alter function CALCULAR_ENCARGOS_TOTAIS(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2),
    data_vencto_real date,
    multa_existente decimal(15,2),
    njurosmora decimal(10,4),
    npercmulta decimal(10,4)
) returns double precision
as
  declare variable vr_juros double precision;
  declare variable vr_multa double precision;
begin
  -- Calcula juros
  vr_juros = CALCULAR_JUROS(valor_nominal, vr_abatimento, data_vencto_real, njurosmora);
  
  -- Calcula multa
  vr_multa = CALCULAR_MULTA(valor_nominal, vr_abatimento, data_vencto_real, multa_existente, npercmulta);
  
  return vr_juros + vr_multa;
end
^

-- Função CALCULAR_JUROS_DETALHADO (com mais precisão)
create or alter function CALCULAR_JUROS_DETALHADO(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2),
    data_vencto_real date,
    njurosmora decimal(10,4)
) returns double precision
as
  declare variable dias_atraso integer;
  declare variable juros double precision;
begin
  dias_atraso = datediff(day from data_vencto_real to current_date);
  
  if (dias_atraso > 0) then
      juros = cast((valor_nominal - vr_abatimento) as double precision) 
              * cast(njurosmora as double precision) 
              * 0.01 
              * dias_atraso / 30;
  else
      juros = 0;
      
  return coalesce(juros, 0);
end
^

-- Função CALCULAR_MULTA_DETALHADO (com mais precisão)
create or alter function CALCULAR_MULTA_DETALHADO(
    valor_nominal decimal(15,2),
    vr_abatimento decimal(15,2),
    data_vencto_real date,
    multa_existente decimal(15,2),
    npercmulta decimal(10,4)
) returns double precision
as
  declare variable dias_atraso integer;
  declare variable multa double precision;
begin
  dias_atraso = datediff(day from data_vencto_real to current_date);
  
  if (dias_atraso > 0 and coalesce(multa_existente, 0) = 0) then
      multa = cast((valor_nominal - vr_abatimento) as double precision) 
              * cast(npercmulta as double precision) 
              * 0.01;
  else
      multa = coalesce(multa_existente, 0);
      
  return multa;
end
^

set term ; ^

  /******************************************************************************/
  /****                      COMENTÁRIOS DAS FUNÇÕES                         ****/
  /******************************************************************************/

comment on function CALCULAR_JUROS is 
'Calcula juros por atraso usando DOUBLE PRECISION para evitar arredondamento.
Parâmetros:
- valor_nominal: Valor original da conta
- vr_abatimento: Valor do abatimento/desconto já aplicado
- data_vencto_real: Data real de vencimento
- njurosmora: Percentual de juros ao mês';

comment on function CALCULAR_MULTA is 
'Calcula multa por atraso usando DOUBLE PRECISION para evitar arredondamento.
Parâmetros:
- valor_nominal: Valor original da conta
- vr_abatimento: Valor do abatimento/desconto já aplicado
- data_vencto_real: Data real de vencimento
- multa_existente: Valor de multa já cadastrado (se houver)
- npercmulta: Percentual de multa';

comment on function CALCULAR_VALOR_DEVEDOR is 
'Calcula o valor total devedor incluindo principal, juros, multa e descontos usando DOUBLE PRECISION.
Parâmetros:
- valor_nominal: Valor original da conta
- vr_abatimento: Valor do abatimento
- desconto: Valor de desconto adicional
- multa: Valor de multa já cadastrado
- data_vencto_real: Data real de vencimento
- njurosmora: Percentual de juros ao mês
- npercmulta: Percentual de multa';

comment on function CALCULAR_JUROS_DETALHADO is 
'Calcula juros por atraso com fórmula idêntica ao código original usando DOUBLE PRECISION.
Parâmetros:
- valor_nominal: Valor original da conta
- vr_abatimento: Valor do abatimento/desconto já aplicado
- data_vencto_real: Data real de vencimento
- njurosmora: Percentual de juros ao mês';

/******************************************************************************/
/****                   CRIA TABELA TBL_MOTIVOS_COBRANCA                  ****/
/******************************************************************************/

{$ifnexists generator gen_motivos_cobranca_id}
create generator gen_motivos_cobranca_id;
{$endif}

{$ifnexists table tbl_motivos_cobranca}
create table tbl_motivos_cobranca (
  id                     integer not null constraint pk_motivos_cobranca primary key,
  descricao              varchar(100) character set iso8859_1 not null,
  tipo                   char(1) default 'G' not null constraint chk_motivos_cobranca_tipo check (tipo in ('G', 'C', 'F', 'P')), -- G.Geral, C.Cancelamento, F.Finalizacao, P.Pausa
  ativo                  bool_str,
  dh_criacao             data_hora not null,
  attachment_id          id constraint fk_motivos_cobranca_atch references mon_attachments (mon_attachment_id),
  acodempresa            varchar(2) default '1' not null constraint fk_motivos_cobranca_emp references cademp (acodemp)
);
{$endif}

{$ifexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_MOTIVOS_COBRANCA' and rdb$field_name = 'TIPO'}
comment on column tbl_motivos_cobranca.tipo is 'G.Geral, C.Cancelamento, F.Finalizacao, P.Pausa';
{$endif}


set term ^ ;

create or alter trigger tg_motivos_cobranca_bi1 for tbl_motivos_cobranca
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_motivos_cobranca_id,1);
end
^

create or alter trigger tg_motivos_cobranca_bi2 for tbl_motivos_cobranca
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
  if (new.dh_criacao is null) then
    new.dh_criacao = current_timestamp;
end
^

set term ; ^


/******************************************************************************/
/****                   CRIA TABELA CATEGORIAS_COBRANCA                ****/
/******************************************************************************/

{$ifnexists generator gen_categorias_cobranca_id}
create generator gen_categorias_cobranca_id;
{$endif}

{$ifnexists table tbl_categorias_cobranca}
create table tbl_categorias_cobranca (
  id integer not null constraint pk_tbl_categorias_cobranca primary key,
  descricao varchar(60) character set iso8859_1 not null collate pt_br
);
{$endif}

set term ^ ;

create or alter trigger tg_categorias_cobranca_bi1 for tbl_categorias_cobranca
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_categorias_cobranca_id,1);
end
^

set term ; ^

create or alter view categorias_cobranca (
  id,
  descricao
) as
select id, descricao
from tbl_categorias_cobranca;


/******************************************************************************/
/****                   CRIA TABELA COBRANCAS                         ****/
/******************************************************************************/

{$ifnexists generator gen_cobrancas_id}
create generator gen_cobrancas_id;
{$endif}

{$ifnexists domain status_cobranca}
create domain status_cobranca as varchar(30) character set iso8859_1 not null check (value in (
  'stcPendente',
  'stcEmAndamento',
  'stcFinalizada',
  'stcPausada',
  'stcCancelada'
)) collate pt_br;
{$endif}

{$ifnexists domain situacao_finalizacao_cobranca}
create domain situacao_finalizacao_cobranca as varchar(30) character set iso8859_1 check (value in (
  'sfcNaoFinalizada',
  'sfcLiquidacaoTotal',
  'sfcPerdaoParcial',
  'sfcPerdaoTotal',
  'sfcFalecimento',
  'sfcPrescricao',
  'sfcRecuperacaoJudicial'
)) collate pt_br;
{$endif}

{$ifnexists table tbl_cobrancas}
create table tbl_cobrancas (
  id                     integer not null constraint pk_cobrancas primary key,
  cod_cliente            integer not null constraint fk_cobrancas_cliente references cliente (acodcliente),
  cod_cobrador           integer not null constraint fk_cobrancas_cobrador references usuarios (acodusuario),
  cod_categoria_cobranca integer not null constraint fk_cobrancas_categoria references tbl_categorias_cobranca (id),
  status                 status_cobranca,
  dh_criacao             data_hora not null,
  dh_inicio              data_hora,
  dh_finalizacao         data_hora,
  dh_cancelamento        data_hora,
  dt_promessa_pgto       data,
  motivo_cancelamento    integer constraint fk_cobrancas_motivo_canc references tbl_motivos_cobranca (id),
  situacao_finalizacao   situacao_finalizacao_cobranca,
  obs_cancelamento       varchar(500),
  obs_finalizacao        varchar(500),
  attachment_id          id constraint fk_cobrancas_atch references mon_attachments (mon_attachment_id),
  acodempresa            varchar(2) default '1' not null constraint fk_cobrancas_emp references cademp (acodemp)
);
{$endif}

{$ifexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_COBRANCAS' and rdb$field_name = 'STATUS'}
  comment on column tbl_cobrancas.status is
  'A.Pendente, E.Em Andamento, P.Pausada, F.Finalizada, C.Cancelada';
{$endif}


set term ^ ;

create or alter trigger tg_cobrancas_bi1 for tbl_cobrancas
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_cobrancas_id,1);
end
^

create or alter trigger tg_cobrancas_bi2 for tbl_cobrancas
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
  if (new.dh_criacao is null) then
    new.dh_criacao = current_timestamp;
end
^

set term ; ^

/******************************************************************************/
/****                   CRIA TABELA TBL_COBRANCAS_HIST                     ****/
/******************************************************************************/

{$ifnexists generator gen_cobrancas_hist_id}
create generator gen_cobrancas_hist_id;
{$endif}

{$ifnexists domain origem_evento_cobranca}
create domain origem_evento_cobranca char(1) character set iso8859_1 check (value in ('U','S')) collate pt_br;
{$endif}

{$ifnexists table tbl_cobrancas_hist}
create table tbl_cobrancas_hist (
  id                     integer not null constraint pk_cobrancas_hist primary key,
  cobranca_id            integer not null constraint fk_cobrancas_hist_cob references tbl_cobrancas (id),
  seq_id                 integer not null,
  cod_usuario            integer not null constraint fk_cobrancas_hist_usu references usuarios (acodusuario),
  dh_criacao             data_hora not null,
  tipo                   integer not null,
  descricao              varchar(500) not null,
  info_adic              varchar(1000),
  origem                 origem_evento_cobranca,
  attachment_id          id constraint fk_cobrancas_hist_atch references mon_attachments (mon_attachment_id),
  acodempresa            varchar(2) default '1' not null constraint fk_cobrancas_hist_emp references cademp (acodemp)
);
{$endif}

set term ^ ;

create or alter trigger tg_cobrancas_hist_bi1 for tbl_cobrancas_hist
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_cobrancas_hist_id,1);
end
^

set term ; ^

set term ^ ;

create or alter trigger tg_cobrancas_hist_bi2 for tbl_cobrancas_hist
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
  if (new.dh_criacao is null) then
    new.dh_criacao = current_timestamp;
end
^

set term ; ^

  /******************************************************************************/
  /****                   CRIA VIEWS                                        ****/
  /******************************************************************************/

create or alter view cobrancas (
  id,
  cod_cliente,
  cod_cobrador,
  cod_categoria_cobranca,
  status,
  dh_criacao,
  dh_inicio,
  dh_finalizacao,
  dh_cancelamento,
  dt_promessa_pgto,
  motivo_cancelamento,
  situacao_finalizacao,
  obs_cancelamento,
  obs_finalizacao,
  attachment_id,
  acodempresa
) as
select id, cod_cliente, cod_cobrador, cod_categoria_cobranca, status, dh_criacao, dh_inicio,
  dh_finalizacao, dh_cancelamento, dt_promessa_pgto, motivo_cancelamento, situacao_finalizacao,
  obs_cancelamento, obs_finalizacao, attachment_id, acodempresa
from tbl_cobrancas;

create or alter view motivos_cobranca (
  id,
  descricao,
  tipo,
  ativo,
  dh_criacao,
  attachment_id,
  acodempresa
) as
select id, descricao, tipo, ativo, dh_criacao, attachment_id, acodempresa
from tbl_motivos_cobranca;

create or alter view cobrancas_hist (
  id,
  cobranca_id,
  seq_id,
  cod_usuario,
  dh_criacao,
  tipo,
  descricao,
  info_adic,
  attachment_id,
  acodempresa
) as
select id, cobranca_id, seq_id, cod_usuario, dh_criacao, tipo, descricao, info_adic,
  attachment_id, acodempresa
from tbl_cobrancas_hist;

{$ifnexists table tbl_tmp_clientes_inadimplentes}
create global temporary table tbl_tmp_clientes_inadimplentes (
    selecionado bool_str,
    acodcliente integer,
    anome varchar(60),
    aendereco varchar(60),
    abairro varchar(72),
    acidade varchar(72),
    auf varchar(2),
    acep varchar(8),
    nnumero integer,
    aemail varchar(60),
    afone varchar(20),
    tipo_pessoa varchar(1),
    descr_tipo_pessoa varchar(8),
    cpf_cnpj varchar(18),
    bloqueada varchar(1),
    descr_bloqueada varchar(3),
    motivo varchar(50),
    fone varchar(20),
    whatsapp varchar(15),
    sexo varchar(1),
    forma_tratamento varchar(80),
    vr_nominal_liquido moeda,
    vr_juros_calculado moeda,
    vr_multa_calculado moeda,
    vr_desconto moeda,
    vr_devedor_final moeda,
    dias_atraso_minimo integer,
    qtde_titulos integer
);
{$endif}

{$ifnexists index IDX_CONTASRECEBER_STATUS_DT_VENCTO}
create index idx_contasreceber_status_dt_vencto on contasreceber (status, data_vencto_real);
{$endif}

{$ifnexists domain razao_contato}
create domain razao_contato as varchar(30) character set iso8859_1 not null check (value in (
  -- Cobrança
  'rcCobrancaVencida',
  'rcCobrancaPreventiva',
  'rcAcompanhamentoPromessa',
  'rcRenegociacaoDivida',
  'rcSegundaViaBoleto',
  'rcAvisoNegativacao',
  
  -- Vendas
  'rcNovoProduto',
  'rcPromocao',
  'rcRecuperacaoCliente',
  'rcVendaCruzada',
  'rcUpgradePlano',
  
  -- Suporte
  'rcAtendimentoSolicitado',
  'rcAcompanhamentoChamado',
  'rcTreinamento',
  'rcOnboarding',
  
  -- Relacionamento
  'rcPesquisaSatisfacao',
  'rcAniversario',
  'rcNPS',
  'rcFidelizacao',
  
  -- Operacional
  'rcConfirmacaoDados',
  'rcVerificacaoSeguranca',
  'rcAgendamento',

  -- Urgente
  'rcFalhaCritica',
  'rcAvisoSeguranca',
  'rcSuspensaoServico',

  -- Regulatório
  'rcLGPD',
  'rcAlteracaoContratual',
  'rcAuditoria'
)) collate pt_br;
{$endif}

{$ifnexists domain status_tarefa_interacao}
create domain status_tarefa_interacao as varchar(30) character set iso8859_1 not null check (value in ('stPendente', 'stExecutada', 'stCancelada', 'stCanceladaPorQuitacao')) collate pt_br;
{$endif}

{$ifnexists generator gen_tarefas_interacao_id}
create generator gen_tarefas_interacao_id;
{$endif}

{$ifnexists domain status_contato}
create domain status_contato as varchar(30) character set iso8859_1 not null check (value in (
  'scNaoEfetuado',
  'scContatoEstabelecido',
  'scTentativaSemSucesso',
  'scPromessaRecebida',
  'scAcordoRealizado',
  'scRecusouContato'
)) collate pt_br;
{$endif}

{$ifnexists domain meio_contato}
create domain meio_contato as varchar(30) character set iso8859_1 not null check (value in (
  'mcNenhum',
  'mcLigacaoTelefonica',
  'mcWhatsApp',
  'mcSMS',
  'mcEmail',
  'mcChat',
  'mcVisita',
  'mcReuniaoVirtual',
  'mcCarta',
  'mcNotificacaoApp',
  'mcPortalCliente'
)) collate pt_br;
{$endif}

{$ifnexists table TBL_TAREFAS_INTERACAO}
create table tbl_tarefas_interacao (
  id int not null constraint pk_tarefas_interacao primary key,
  usuario_criador_id int not null constraint fk_tarefas_interacao_usuario_criador references usuarios (acodusuario),
  usuario_responsavel_id int not null constraint fk_tarefas_interacao_usuario_resp references usuarios (acodusuario),
  cliente_id int not null constraint fk_tarefas_interacao_clientes references cliente (acodcliente),
  razao_contato razao_contato,
  dh_criacao data_hora not null,
  dh_agendamento data_hora not null,
  dh_conclusao data_hora,
  titulo varchar(120) character set iso8859_1 collate pt_br,
  instrucoes varchar(1024) character set iso8859_1 collate pt_br,
  status status_tarefa_interacao,
  status_contato status_contato,
  meio_contato meio_contato,
  relatorio_conclusao varchar(1024) character set iso8859_1 collate pt_br
);
{$endif}


set term ^ ;

create or alter trigger tg_tarefas_interacao_bi0 for tbl_tarefas_interacao
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_tarefas_interacao_id,1);
end
^

set term ; ^

{$ifnexists index IDX_TAREFAS_INTERACAO_DH_CRIACAO}
create index idx_tarefas_interacao_dh_criacao on tbl_tarefas_interacao (dh_criacao);
{$endif}

{$ifnexists index IDX_TAREFAS_INTERACAO_dh_conclusao}
create index idx_tarefas_interacao_dh_conclusao on tbl_tarefas_interacao (dh_conclusao, status);
{$endif}

{$ifnexists index IDX_TAREFAS_INTERACAO_DH_AGENDAMENTO}
create index idx_tarefas_interacao_dh_agendamento on tbl_tarefas_interacao (dh_agendamento, razao_contato, status);
{$endif}

{$ifnexists index IDX_TAREFAS_INTERACAO_RAZAO_CONTATO}
create index idx_tarefas_interacao_razao_contato on tbl_tarefas_interacao (razao_contato);
{$endif}

{$ifnexists index IDX_TAREFAS_INTERACAO_STATUS_CONTATO}
create index idx_tarefas_interacao_status_contato on tbl_tarefas_interacao (status_contato);
{$endif}

{$ifnexists index IDX_TAREFAS_INTERACAO_MEIO_CONTATO}
create index idx_tarefas_interacao_meio_contato on tbl_tarefas_interacao (meio_contato);
{$endif}

create or alter view tarefas_interacao (
  id,
  usuario_criador_id,
  usuario_responsavel_id,
  cliente_id,
  razao_contato,
  dh_criacao,
  dh_agendamento,
  dh_conclusao,
  titulo,
  instrucoes,
  status_contato,
  meio_contato,
  relatorio_conclusao,
  status
)
as
select ti.id, ti.usuario_criador_id, ti.usuario_responsavel_id, ti.cliente_id, ti.razao_contato, ti.dh_criacao, ti.dh_agendamento, ti.dh_conclusao,
  ti.titulo, ti.instrucoes, ti.status_contato, ti.meio_contato, ti.relatorio_conclusao, ti.status
from tbl_tarefas_interacao ti;

{$ifnexists table TBL_TAREFAS_COBRANCA}
create table tbl_tarefas_cobranca (
  id int not null constraint fk_tarefas_cobranca_tarefas_interacao references tbl_tarefas_interacao (id),
  cobranca_id int not null constraint fk_tarefas_cobranca_cobrancas references tbl_cobrancas (id)
);
{$endif}

create or alter view tarefas_cobranca (
  id,
  usuario_criador_id,
  usuario_responsavel_id,
  cliente_id,
  razao_contato,
  dh_criacao,
  dh_agendamento,
  dh_conclusao,
  titulo,
  instrucoes,
  status,
  status_contato,
  meio_contato,
  relatorio_conclusao,
  cobranca_id
)
as
select ti.id, ti.usuario_criador_id, ti.usuario_responsavel_id, ti.cliente_id, ti.razao_contato, ti.dh_criacao, ti.dh_agendamento, ti.dh_conclusao,
  ti.titulo, ti.instrucoes, ti.status, ti.status_contato, ti.meio_contato, ti.relatorio_conclusao, tc.cobranca_id
from tbl_tarefas_interacao ti inner join tbl_tarefas_cobranca tc on (ti.id = tc.id);

set term ^;

create or alter trigger tg_tarefas_cobranca_biu0 for tarefas_cobranca active before insert or update position 0
as
begin
  update or insert into tbl_tarefas_interacao
  (id, usuario_criador_id, usuario_responsavel_id, cliente_id, razao_contato, dh_criacao, dh_agendamento, dh_conclusao,
   titulo, instrucoes, status, status_contato, meio_contato, relatorio_conclusao)
  values
  (new.id, new.usuario_criador_id, new.usuario_responsavel_id, new.cliente_id, new.razao_contato, new.dh_criacao, new.dh_agendamento, new.dh_conclusao,
   new.titulo, new.instrucoes, new.status, new.status_contato, new.meio_contato, new.relatorio_conclusao)
  matching (id);

  update or insert into tbl_tarefas_cobranca
  (id, cobranca_id)
  values
  (new.id, new.cobranca_id)
  matching (id);
end^

create or alter trigger tg_tarefas_cobranca_bd0 for tarefas_cobranca active before delete position 0
as
begin
  delete from tbl_tarefas_cobranca where id = old.id;
  delete from tbl_tarefas_interacao where id = old.id;
end^

create or alter trigger tarefas_interacao_ai0 for tbl_tarefas_interacao
active after insert position 0
as
begin
  post_event 'TAREFA_EVENT';
end
^
set term ;^

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'TEM_INTEGRACAO_EQUALS'}
alter table tabparam add tem_integracao_equals bool_str;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_RECBTO_ELETR' and rdb$field_name = 'NOTA_PGTO_ID'}
alter table tbl_recbto_eletr
  add nota_pgto_id int constraint fk_recbto_eletr_notas_pgtos references notas_pgtos (id),
  add adiantamento_pgto_id int constraint fk_recbto_eletr_adiantamentos_pgtos references tbl_adiantamentos_pgtos (id);
{$endif}


CREATE OR ALTER VIEW RECBTO_ELETR(
    ID,
    DH_LANC,
    DH_TRANSACAO,
    NUM_AUT,
    ADM_ID,
    TIPO,
    NSU,
    BANDEIRA_ID,
    VR_VENDA,
    PERC_TAXA_ADM,
    PERC_TAXA_ANTECIP,
    VR_LIQ,
    NUM_PARCELAS,
    TIPO_PARCELAMENTO,
    STATUS,
    NOTA_ID,
    PEDIDO_ID,
    CLIENTE_ID,
    CAIXA_ID,
    SESSAO_ID,
    ENVIADO_EQUALS,
    NOTA_PGTO_ID,
    ADIANTAMENTO_PGTO_ID)
AS
select
  id, dh_lanc, dh_transacao, num_aut, adm_id, tipo, nsu, bandeira_id, vr_venda, perc_taxa_adm,
  perc_taxa_antecip, vr_liq, num_parcelas, tipo_parcelamento, status, nota_id, pedido_id,
  cliente_id, caixa_id, sessao_id, enviado_equals, nota_pgto_id, adiantamento_pgto_id
from tbl_recbto_eletr
;

set term ^;

execute block
as
  declare variable adiantamento_pgto_id int;
  declare variable recbto_eletr_id int;
begin
  for select ap.id, r.id
  from adiantamentos a
    inner join adiantamentos_pgtos ap on (a.id = ap.adiantamento_id)
    inner join recbto_eletr r on (ap.valor = r.vr_venda and ap.nsu = r.nsu and ap.num_aut = r.num_aut and r.nota_id is null and r.pedido_id is null and a.cliente_id = r.cliente_id)
  into :adiantamento_pgto_id, :recbto_eletr_id
  do
  begin
    update recbto_eletr set adiantamento_pgto_id = :adiantamento_pgto_id where id = :recbto_eletr_id;
  end
end^

set term ;^

-- Corrige problema de registro de pagamentos com número de NSU e NUM_AUT sem ser cartão
merge into adiantamentos_pgtos d
using (select ap.id
  from adiantamentos_pgtos ap
    inner join formas_pgto fp on (ap.pgto_id = fp.codigo)
  where fp.cartao = 'F' and fp.pix = 'F' and ((nsu is not null) or (num_aut is not null))) s on (d.id = s.id)
when matched then update set nsu = null,
                             num_aut = null,
                             rede_adq = null,
                             nome_cartao = null,
                             pos_id = null,
                             dono_cartao = null,
                             dig_ini_cartao = null,
                             dig_fin_cartao = null;


merge into notas_pgtos d
using (select np.id
  from notas_pgtos np
    inner join formas_pgto fp on (np.pgto_id = fp.codigo)
  where fp.cartao = 'F' and fp.pix = 'F' and ((nsu is not null) or (num_aut is not null))) s on (d.id = s.id)
when matched then update set nsu = null,
                             num_aut = null,
                             rede_adq = null,
                             nome_cartao = null,
                             pos_id = null,
                             dono_cartao = null,
                             dig_ini_cartao = null,
                             dig_fin_cartao = null;

merge into pedidos_pgtos d
using (select pp.id
  from pedidos_pgtos pp
    inner join formas_pgto fp on (pp.pgto_id = fp.codigo)
  where fp.cartao = 'F' and fp.pix = 'F' and ((nsu is not null) or (num_aut is not null))) s on (d.id = s.id)
when matched then update set nsu = null,
                             num_aut = null,
                             rede_adq = null,
                             nome_cartao = null,
                             pos_id = null,
                             dono_cartao = null,
                             dig_ini_cartao = null,
                             dig_fin_cartao = null;

merge into caixa_sessao_rec_pgtos d
using (select rp.id
  from caixa_sessao_rec_pgtos rp
    inner join formas_pgto fp on (rp.cod_fp = fp.codigo)
  where fp.cartao = 'F' and fp.pix = 'F' and ((nsu is not null) or (num_aut is not null))) s on (d.id = s.id)
when matched then update set nsu = null,
                             num_aut = null,
                             rede_adq = null,
                             nome_cartao = null,
                             pos_id = null,
                             dono_cartao = null,
                             dig_ini_cartao = null,
                             dig_fin_cartao = null;

{$ifnexists domain status_transacao_venda_equals}
create domain status_transacao_venda_equals as char(1) check (value in ('E','A','P','E','X'));

comment on domain status_transacao_venda_equals is
'E = Enviado
A = Aguardando processamento
P = Processado com Sucesso
E = Erro no processamento
X = eXcluído';
{$endif}

{$ifnexists domain status_conciliacao_venda_equals}
create domain status_conciliacao_venda_equals as char(2) check (value in ('VA','VD','CA','CM','VJ'));

comment on domain status_conciliacao_venda_equals is
'VA = Venda em Aberto
VD = Venda Divergente
CA = Conciliada Automaticamente
CM = Conciliada Manualmente
VJ = Venda Jutificada';
{$endif}

{$ifnexists table tbl_transacoes_venda_equals}
create table tbl_transacoes_venda_equals (
  id int generated by default as identity constraint pk_transacoes_venda_equals primary key,
  dh_envio timestamp not null,
  recbto_eletr_id int not null constraint fk_transacoes_venda_equals_recbto_eletr references tbl_recbto_eletr(id),
  venda_id int not null constraint fk_transacoes_venda_equals_notas references notas (id),
  status status_transacao_venda_equals not null,
  status_conciliacao status_conciliacao_venda_equals
);
{$endif}

{$ifnexists view transacoes_venda_equals}
create view transacoes_venda_equals (
  id,
  dh_envio,
  recbto_eletr_id,
  venda_id,
  status,
  status_conciliacao
)
as
select id, dh_envio, recbto_eletr_id, venda_id, status, status_conciliacao
from tbl_transacoes_venda_equals;
{$endif}

grant select, delete, insert, update on tbl_transacoes_venda_equals to shopcash;
grant select, delete, insert, update on transacoes_venda_equals to shopcash;

{$ifnexists table tbl_equals_remessa}
create table tbl_equals_remessa (
  id int generated by default as identity constraint pk_equals_remessa primary key,
  id_remoto varchar(20) not null,
  tipo_remessa varchar(80) character set iso8859_1 collate pt_br,
  situacao varchar(30) character set iso8859_1 collate pt_br,
  quantidade_paginas integer,
  id_mov_finan_cfg integer,
  dt_mov_ini date,
  dt_mov_fim date,
  dh_geracao timestamp default current_timestamp,
  dh_criacao timestamp default current_timestamp,
  dh_atualizacao timestamp
);

comment on table tbl_equals_remessa is 'Cabeçalho da remessa financeira gerada na Equals.';
comment on column tbl_equals_remessa.id is 'Identificador interno (PK).';
comment on column tbl_equals_remessa.id_remoto is 'Identificador da remessa na Equals.';
comment on column tbl_equals_remessa.tipo_remessa is 'Nome do tipo de remessa informado pela Equals.';
comment on column tbl_equals_remessa.situacao is 'Situação da remessa (ex.: CONCLUIDO, ERRO).';
comment on column tbl_equals_remessa.quantidade_paginas is 'Quantidade de páginas disponíveis para download.';
comment on column tbl_equals_remessa.id_mov_finan_cfg is 'Código da configuração de movimentação financeira na Equals.';
comment on column tbl_equals_remessa.dt_mov_ini is 'Data inicial do período solicitado.';
comment on column tbl_equals_remessa.dt_mov_fim is 'Data final do período solicitado.';
comment on column tbl_equals_remessa.dh_geracao is 'Data/hora de geração registrada localmente.';
comment on column tbl_equals_remessa.dh_criacao is 'Data/hora de criação do registro.';
comment on column tbl_equals_remessa.dh_atualizacao is 'Data/hora da última atualização do registro.';
{$endif}

{$ifnexists index ux_equals_remessa_id_remoto}
create unique index ux_equals_remessa_id_remoto on tbl_equals_remessa (id_remoto);
{$endif}

{$ifnexists table tbl_equals_remessa_item}
create table tbl_equals_remessa_item (
  id int generated by default as identity constraint pk_equals_remessa_item primary key,
  remessa_id int not null constraint fk_equals_remessa_item_remessa references tbl_equals_remessa(id),
  pagina integer not null,
  nsr integer,
  estabelecimento varchar(120) character set iso8859_1 collate pt_br,
  movimento varchar(60) character set iso8859_1 collate pt_br,
  bandeira varchar(60) character set iso8859_1 collate pt_br,
  conta varchar(40) character set iso8859_1 collate pt_br,
  sinal_diferenca varchar(10) character set iso8859_1 collate pt_br,
  banco varchar(20) character set iso8859_1 collate pt_br,
  dt_vencimento date,
  terminal varchar(20) character set iso8859_1 collate pt_br,
  lote_unico varchar(30) character set iso8859_1 collate pt_br,
  nsu varchar(30) character set iso8859_1 collate pt_br,
  dt_venda date,
  vl_liquido numeric(15,2),
  motivo_anula varchar(120) character set iso8859_1 collate pt_br,
  id_produto integer,
  cliente_nome varchar(120) character set iso8859_1 collate pt_br,
  produto varchar(120) character set iso8859_1 collate pt_br,
  id_movimento varchar(10) character set iso8859_1 collate pt_br,
  cliente_codigo varchar(40) character set iso8859_1 collate pt_br,
  nr_pedido varchar(80) character set iso8859_1 collate pt_br,
  autorizacao varchar(20) character set iso8859_1 collate pt_br,
  vl_comissao numeric(15,2),
  hr_venda integer,
  adquirente varchar(60) character set iso8859_1 collate pt_br,
  lote varchar(30) character set iso8859_1 collate pt_br,
  filiacao varchar(30) character set iso8859_1 collate pt_br,
  vl_bruto numeric(15,2),
  id_bandeira integer,
  id_unico_negocio varchar(80) character set iso8859_1 collate pt_br,
  vda_conc integer,
  sinal varchar(10) character set iso8859_1 collate pt_br,
  id_adquirente integer,
  id_unico_erp varchar(80) character set iso8859_1 collate pt_br,
  id_mov_finan bigint,
  vda_status integer,
  agencia varchar(20) character set iso8859_1 collate pt_br,
  estabelecimento_erp varchar(30) character set iso8859_1 collate pt_br,
  parcela integer,
  tid varchar(100) character set iso8859_1 collate pt_br,
  cartao varchar(40) character set iso8859_1 collate pt_br,
  dt_movimento date,
  vl_diferenca numeric(15,2),
  parcelas integer,
  dh_criacao timestamp default current_timestamp,
  recbto_eletr_id int constraint fk_equals_remessa_item_recbto_eletr references tbl_recbto_eletr (id)
);

comment on table tbl_equals_remessa_item is 'Itens/linhas da remessa financeira baixada da Equals.';
comment on column tbl_equals_remessa_item.id is 'Identificador interno (PK).';
comment on column tbl_equals_remessa_item.remessa_id is 'Referência à remessa (FK).';
comment on column tbl_equals_remessa_item.pagina is 'Número da página de onde o item foi obtido.';
comment on column tbl_equals_remessa_item.nsr is 'Número sequencial do registro na remessa.';
comment on column tbl_equals_remessa_item.estabelecimento is 'Nome do estabelecimento informado pela Equals.';
comment on column tbl_equals_remessa_item.movimento is 'Tipo de movimento financeiro (ex.: Venda em Aberto).';
comment on column tbl_equals_remessa_item.bandeira is 'Nome da bandeira do cartão.';
comment on column tbl_equals_remessa_item.conta is 'Conta informada pela Equals (quando aplicável).';
comment on column tbl_equals_remessa_item.sinal_diferenca is 'Indicador de diferença/ajuste (quando aplicável).';
comment on column tbl_equals_remessa_item.banco is 'Banco informado pela Equals.';
comment on column tbl_equals_remessa_item.dt_vencimento is 'Data de vencimento do recebível.';
comment on column tbl_equals_remessa_item.terminal is 'Identificação do terminal/captura.';
comment on column tbl_equals_remessa_item.lote_unico is 'Identificador de lote único.';
comment on column tbl_equals_remessa_item.nsu is 'NSU da transação.';
comment on column tbl_equals_remessa_item.dt_venda is 'Data da venda.';
comment on column tbl_equals_remessa_item.vl_liquido is 'Valor líquido do item.';
comment on column tbl_equals_remessa_item.motivo_anula is 'Motivo de anulação/estorno.';
comment on column tbl_equals_remessa_item.id_produto is 'Identificador de produto na Equals.';
comment on column tbl_equals_remessa_item.cliente_nome is 'Nome do cliente (se informado).';
comment on column tbl_equals_remessa_item.produto is 'Descrição do produto na Equals.';
comment on column tbl_equals_remessa_item.id_movimento is 'Código do movimento financeiro.';
comment on column tbl_equals_remessa_item.cliente_codigo is 'Código do cliente (se informado).';
comment on column tbl_equals_remessa_item.nr_pedido is 'Número do pedido (se informado).';
comment on column tbl_equals_remessa_item.autorizacao is 'Código de autorização da transação.';
comment on column tbl_equals_remessa_item.vl_comissao is 'Valor de comissão/taxa.';
comment on column tbl_equals_remessa_item.hr_venda is 'Hora da venda (formato HHMMSS).';
comment on column tbl_equals_remessa_item.adquirente is 'Nome da adquirente.';
comment on column tbl_equals_remessa_item.lote is 'Lote da transação.';
comment on column tbl_equals_remessa_item.filiacao is 'Filiação/estabelecimento na adquirente.';
comment on column tbl_equals_remessa_item.vl_bruto is 'Valor bruto da transação.';
comment on column tbl_equals_remessa_item.id_bandeira is 'Identificador da bandeira na Equals.';
comment on column tbl_equals_remessa_item.id_unico_negocio is 'Identificador único do negócio (se informado).';
comment on column tbl_equals_remessa_item.vda_conc is 'Indicador de conciliação da venda.';
comment on column tbl_equals_remessa_item.sinal is 'Sinal/indicador adicional do item.';
comment on column tbl_equals_remessa_item.id_adquirente is 'Identificador da adquirente na Equals.';
comment on column tbl_equals_remessa_item.id_unico_erp is 'Identificador único da venda no ERP.';
comment on column tbl_equals_remessa_item.id_mov_finan is 'Identificador da remessa/execução na Equals.';
comment on column tbl_equals_remessa_item.vda_status is 'Status da venda na Equals.';
comment on column tbl_equals_remessa_item.agencia is 'Agência bancária (quando aplicável).';
comment on column tbl_equals_remessa_item.estabelecimento_erp is 'Código do estabelecimento no ERP.';
comment on column tbl_equals_remessa_item.parcela is 'Número da parcela.';
comment on column tbl_equals_remessa_item.tid is 'TID da transação (e-commerce).';
comment on column tbl_equals_remessa_item.cartao is 'Número do cartão mascarado.';
comment on column tbl_equals_remessa_item.dt_movimento is 'Data de movimentação financeira.';
comment on column tbl_equals_remessa_item.vl_diferenca is 'Diferença de valor apurada.';
comment on column tbl_equals_remessa_item.parcelas is 'Quantidade total de parcelas.';
comment on column tbl_equals_remessa_item.dh_criacao is 'Data/hora de criação do registro.';
{$endif}

{$ifnexists index ux_equals_remessa_item}
create unique index ux_equals_remessa_item on tbl_equals_remessa_item (remessa_id, pagina, nsr);
{$endif}

{$ifnexists index ix_equals_remessa_item_id_unico_erp}
create index ix_equals_remessa_item_id_unico_erp on tbl_equals_remessa_item (id_unico_erp);
{$endif}
{$ifnexists index ix_equals_remessa_item_nsu}
create index ix_equals_remessa_item_nsu on tbl_equals_remessa_item (nsu);
{$endif}
{$ifnexists index ix_equals_remessa_item_autorizacao}
create index ix_equals_remessa_item_autorizacao on tbl_equals_remessa_item (autorizacao);
{$endif}
{$ifnexists index ix_equals_remessa_item_dt_movimento}
create index ix_equals_remessa_item_dt_movimento on tbl_equals_remessa_item (dt_movimento);
{$endif}

{$ifnexists view equals_remessa}
create view equals_remessa as
select
  id,
  id_remoto,
  tipo_remessa,
  situacao,
  quantidade_paginas,
  id_mov_finan_cfg,
  dt_mov_ini,
  dt_mov_fim,
  dh_geracao,
  dh_criacao,
  dh_atualizacao
from tbl_equals_remessa;
{$endif}

{$ifnexists view equals_remessa_item}
create or alter view equals_remessa_item as
select
  id,
  remessa_id,
  pagina,
  nsr,
  estabelecimento,
  movimento,
  bandeira,
  conta,
  sinal_diferenca,
  banco,
  dt_vencimento,
  terminal,
  lote_unico,
  nsu,
  dt_venda,
  vl_liquido,
  motivo_anula,
  id_produto,
  cliente_nome,
  produto,
  id_movimento,
  cliente_codigo,
  nr_pedido,
  autorizacao,
  vl_comissao,
  hr_venda,
  adquirente,
  lote,
  filiacao,
  vl_bruto,
  id_bandeira,
  id_unico_negocio,
  vda_conc,
  sinal,
  id_adquirente,
  id_unico_erp,
  id_mov_finan,
  vda_status,
  agencia,
  estabelecimento_erp,
  parcela,
  tid,
  cartao,
  dt_movimento,
  vl_diferenca,
  parcelas,
  dh_criacao,
  recbto_eletr_id
from tbl_equals_remessa_item;
{$endif}

grant select, insert, update, delete on tbl_equals_remessa to shopcash;
grant select, insert, update, delete on tbl_equals_remessa_item to shopcash;
grant select on equals_remessa to shopcash;
grant select on equals_remessa_item to shopcash;

  /******************************************************************************/
  /****                   GRANTS                                            ****/
  /******************************************************************************/

  grant all on tbl_cobrancas to shopcash;
  grant all on tbl_cobrancas to sysdba;
  grant all on cobrancas to shopcash;
  grant all on cobrancas to sysdba;
  grant usage on sequence gen_cobrancas_id to shopcash;
  grant usage on sequence gen_cobrancas_id to sysdba;

  grant all on tbl_motivos_cobranca to shopcash;
  grant all on tbl_motivos_cobranca to sysdba;
  grant all on motivos_cobranca to shopcash;
  grant all on motivos_cobranca to sysdba;
  grant usage on sequence gen_motivos_cobranca_id to shopcash;
  grant usage on sequence gen_motivos_cobranca_id to sysdba;

  grant all on tbl_categorias_cobranca to shopcash;
  grant all on tbl_categorias_cobranca to sysdba;
  grant all on categorias_cobranca to shopcash;
  grant all on categorias_cobranca to sysdba;
  grant usage on sequence gen_categorias_cobranca_id to shopcash;
  grant usage on sequence gen_categorias_cobranca_id to sysdba;

  grant all on tbl_cobrancas_hist to shopcash;
  grant all on tbl_cobrancas_hist to sysdba;
  grant all on cobrancas_hist to shopcash;
  grant all on cobrancas_hist to sysdba;
  grant usage on sequence gen_cobrancas_hist_id to shopcash;
  grant usage on sequence gen_cobrancas_hist_id to sysdba;
  grant select, delete, insert, update on tbl_tmp_clientes_inadimplentes to shopcash;
  grant execute on function calcular_dias_atraso to sysdba;
  grant execute on function calcular_dias_atraso to shopcash;
  grant execute on function calcular_encargos_totais to sysdba;
  grant execute on function calcular_encargos_totais to shopcash;
  grant execute on function calcular_juros to sysdba;
  grant execute on function calcular_juros to shopcash;
  grant execute on function calcular_juros_detalhado to sysdba;
  grant execute on function calcular_juros_detalhado to shopcash;
  grant execute on function calcular_multa to sysdba;
  grant execute on function calcular_multa to shopcash;
  grant execute on function calcular_multa_detalhado to sysdba;
  grant execute on function calcular_multa_detalhado to shopcash;
  grant execute on function calcular_valor_devedor to sysdba;
  grant execute on function calcular_valor_devedor to shopcash;
  grant execute on function calcular_valor_liquido to sysdba;
  grant execute on function calcular_valor_liquido to shopcash;

  grant usage on sequence gen_tarefas_interacao_id to shopcash;
  grant select, delete, insert, update on tbl_tarefas_interacao to shopcash;
  grant select, delete, insert, update on tbl_tarefas_cobranca to shopcash;
  grant select, delete, insert, update on tarefas_interacao to shopcash;
  grant select, delete, insert, update on tarefas_cobranca to shopcash;
  /******************************************************************************/
  /****                   ATUALIZA VERSAO                                   ****/
  /******************************************************************************/

  update tabparam set ver_major = 12, ver_minor = 1, ver_build = 0 where ver_major = 12 and ver_minor = 0 and ver_build = 0;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}
