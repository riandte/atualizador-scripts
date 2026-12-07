{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 9 and ver_minor = 0 and ver_build = 42
}
  set sql dialect 3;

  /******************************************************************************/
  /****                   CRIA TABELA TBL_SOLICITACOES_COMPRAS               ****/
  /******************************************************************************/

  {$ifnexists generator gen_solicitacoes_compras_id}
  create generator gen_solicitacoes_compras_id;
  {$endif}

  {$ifnexists table tbl_solicitacoes_compras}
  create table tbl_solicitacoes_compras (
      id                     integer not null,
      codigo                 integer not null,
      descricao              varchar(100) character set iso8859_1 not null,
      dh_criacao             data_hora not null /* data_hora = timestamp */,
      dh_necessidade         data_hora not null /* data_hora = timestamp */,
      dh_limite              data_hora not null /* data_hora = timestamp */,
      nome_solicitador       varchar(45) character set iso8859_1,
      tipo                   char(1) default 'R' not null, -- R.Rotineira, E.Emergencial, N.Nova
      origem                 char(1) default 'L' not null, -- L.Livre, R.Ordem de Serviço, P.Pedido, V.Pre-Venda
      status                 char(1) default 'A' not null, -- A.Aberta, E.Em cotação, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada
      status_aprov           char(1) default 'P' not null, -- P.Pendente, A.Aprovada
      observacoes            memo,
      codigo_produto         cod_prod,
      referencia_produto     varchar(100),
      cod_barras_produto     cod_prod,
      descricao_produto      varchar(45) not null,
      unidade_produto        unidade not null,
      qtde                   quant_estoq not null,
      detalhes_produto       memo,
      pedido_id              integer,
      pedido_compra_id       integer,
      usuario_id             integer not null,
      acodempresa            varchar(2) not null,
      cotacao_item_id        id,
      attachment_id          id
  );
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras.status is
    'A.Aberta, E.Em cotação, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada';
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'STATUS_APROV'}
    comment on column tbl_solicitacoes_compras.status_aprov is
    'P.Pendente, A.Aprovada';
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'TIPO'}
    comment on column tbl_solicitacoes_compras.tipo is
    'R.Rotineira, E.Emergencial, N.Nova';
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'ORIGEM'}
    comment on column tbl_solicitacoes_compras.origem is
    'L.Livre, R.Ordem de Serviço, P.Pedido, V.Pré-Venda';
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'PK_SOLICIT_COMPRAS'}
    alter table tbl_solicitacoes_compras add constraint pk_solicit_compras primary key (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'UQ_SOLICIT_COMPRAS_COD'}
    alter table tbl_solicitacoes_compras add constraint uq_solicit_compras_cod unique (codigo);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_QTD'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_qtd check (qtde > 0);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_TIPO'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_tipo check (tipo in ('R', 'E', 'N'));
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_status check (status in ('A', 'E', 'X', 'R', 'C', 'F'));
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS_APV'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_status_apv check (status_aprov in ('P', 'A'));
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_ORIGEM'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_origem check (origem in ('L', 'R', 'P', 'V'));
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_PROD'}
    alter table tbl_solicitacoes_compras add constraint fk_solicit_compras_prod foreign key (codigo_produto) references produtos (acodproduto);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_USU'}
    alter table tbl_solicitacoes_compras add constraint fk_solicit_compras_usu foreign key (usuario_id) references usuarios (acodusuario);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_PED'}
    alter table tbl_solicitacoes_compras add constraint fk_solicit_compras_ped foreign key (pedido_id) references pedidos (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_PED_CPA'}
    alter table tbl_solicitacoes_compras add constraint fk_solicit_compras_ped_cpa foreign key (pedido_compra_id) references pedidos (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_EMP'}
    alter table tbl_solicitacoes_compras add constraint fk_solicit_compras_emp foreign key (acodempresa) references cademp (acodemp);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_COTACAO'}
    alter table tbl_solicitacoes_compras add constraint fk_solicit_compras_cotacao foreign key (cotacao_item_id) references tbl_cotacao_itens(row_id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICITACOES_COMPRAS_ATCH'}
    alter table tbl_solicitacoes_compras add constraint fk_solicitacoes_compras_atch foreign key (attachment_id) references mon_attachments (mon_attachment_id);
  {$endif}

set term ^ ;

create or alter trigger tg_solicitacoes_compras_bi1 for tbl_solicitacoes_compras
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_solicitacoes_compras_id,1);
end
^

set term ; ^

set term ^ ;

create or alter trigger tg_solicitacoes_compras_bi2 for tbl_solicitacoes_compras
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
end
^

set term ; ^

create or alter view solicitacoes_compras (
  id,
  codigo,
  descricao,
  dh_criacao,
  dh_necessidade,
  dh_limite,
  nome_solicitador,
  tipo,
  origem,
  status,
  status_aprov,
  observacoes,
  codigo_produto,
  referencia_produto,
  cod_barras_produto,
  descricao_produto,
  unidade_produto,
  qtde,
  detalhes_produto,
  pedido_id,
  pedido_compra_id,
  usuario_id,
  acodempresa,
  cotacao_item_id,
  attachment_id
) as
select id, codigo, descricao, dh_criacao, dh_necessidade, dh_limite, nome_solicitador, tipo,
  origem, status, status_aprov, observacoes, codigo_produto, referencia_produto,
  cod_barras_produto, descricao_produto, unidade_produto, qtde, detalhes_produto,
  pedido_id, pedido_compra_id, usuario_id, acodempresa, cotacao_item_id, attachment_id
from tbl_solicitacoes_compras;

  grant all on tbl_solicitacoes_compras to shopcash;
  grant all on tbl_solicitacoes_compras to sysdba;
  grant all on solicitacoes_compras to shopcash;
  grant all on solicitacoes_compras to sysdba;
  grant usage on sequence gen_solicitacoes_compras_id to shopcash;
  grant usage on sequence gen_solicitacoes_compras_id to sysdba;

  /******************************************************************************/
  /****                   CRIA TABELA TBL_SOLICIT_COMPRAS_HIST               ****/
  /******************************************************************************/

  {$ifnexists generator gen_solicit_compras_hist_id}
  create generator gen_solicit_compras_hist_id;
  {$endif}

  {$ifnexists table tbl_solicitacoes_compras_hist}
  create table tbl_solicitacoes_compras_hist (
      id                     integer not null,
      solicitacao_compra_id  integer,
      dh_criacao             data_hora not null /* data_hora = timestamp */,
      observacoes            memo not null /* memo = blob sub_type 1 segment size 80 */,
      status                 char(1) not null,
      usuario_id             integer not null,
      attachment_id          id
  );
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_HIST' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras_hist.status is
    'A.Aberta, E.Em cotação, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada';
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'PK_SOLICIT_COMPRAS_HIST'}
    alter table tbl_solicitacoes_compras_hist add constraint pk_solicit_compras_hist primary key (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_HIST_SC'}
    alter table tbl_solicitacoes_compras_hist add constraint fk_solicit_compras_hist_sc foreign key (solicitacao_compra_id) references tbl_solicitacoes_compras (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_HIST_USU'}
    alter table tbl_solicitacoes_compras_hist add constraint fk_solicit_compras_hist_usu foreign key (usuario_id) references usuarios (acodusuario);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_HIST_ATCH'}
    alter table tbl_solicitacoes_compras_hist add constraint fk_solicit_compras_hist_atch foreign key (attachment_id) references mon_attachments (mon_attachment_id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_HIST_STATUS'}
    alter table tbl_solicitacoes_compras_hist add constraint chk_solicit_compras_hist_status check (status in ('A', 'E', 'R', 'C', 'F'));
  {$endif}

set term ^ ;

create or alter trigger tg_solicitacoes_compras_hist_bi1 for tbl_solicitacoes_compras_hist
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_solicit_compras_hist_id,1);
end
^

set term ; ^

set term ^ ;

create or alter trigger tg_solicitacoes_compras_hist_bi2 for tbl_solicitacoes_compras_hist
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
end
^

set term ; ^

create or alter view solicitacoes_compras_hist (
  id,
  solicitacao_compra_id,
  dh_criacao,
  observacoes,
  status,
  usuario_id,
  attachment_id
) as
select id, solicitacao_compra_id, dh_criacao, observacoes, status, usuario_id, attachment_id
from tbl_solicitacoes_compras_hist;

  grant all on tbl_solicitacoes_compras_hist to shopcash;
  grant all on tbl_solicitacoes_compras_hist to sysdba;
  grant all on solicitacoes_compras_hist to shopcash;
  grant all on solicitacoes_compras_hist to sysdba;
  grant usage on sequence gen_solicit_compras_hist_id to shopcash;
  grant usage on sequence gen_solicit_compras_hist_id to sysdba;

  /******************************************************************************/
  /****                   CRIA TABELA TBL_SOLICIT_COMPAS_ANEXOS              ****/
  /******************************************************************************/

  {$ifnexists generator gen_solicit_compras_anexos_id}
   create generator gen_solicit_compras_anexos_id;
  {$endif}

  {$ifnexists table tbl_solicitacoes_compras_anexos}
   create table tbl_solicitacoes_compras_anexos (
       id                    id not null,
       solicitacao_compra_id id not null,
       descricao             varchar(100) character set iso8859_1 not null,
       conteudo              blob sub_type 0 segment size 80 not null,
       nome_arquivo          varchar(100) character set iso8859_1 not null,
       dh_criacao            data_hora not null,
       usuario_id            id not null,
       attachment_id         id
   );
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_ANEXOS' and RDB$CONSTRAINT_NAME = 'PK_SOLICIT_COMPRAS_ANEXOS'}
    alter table tbl_solicitacoes_compras_anexos add constraint pk_solicit_compras_anexos primary key (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_ANEXOS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_ANEXOS_SC'}
    alter table tbl_solicitacoes_compras_anexos add constraint fk_solicit_compras_anexos_sc foreign key (solicitacao_compra_id) references tbl_solicitacoes_compras (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_ANEXOS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_ANEXOS_USU'}
    alter table tbl_solicitacoes_compras_anexos add constraint fk_solicit_compras_anexos_usu foreign key (usuario_id) references usuarios (acodusuario);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_ANEXOS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_ANEXOS_ATCH'}
    alter table tbl_solicitacoes_compras_anexos add constraint fk_solicit_compras_anexos_atch foreign key (attachment_id) references mon_attachments (mon_attachment_id);
  {$endif}

set term ^ ;

create or alter trigger tg_solicit_compras_anexos_bi1 for tbl_solicitacoes_compras_anexos
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_solicit_compras_anexos_id,1);
end
^

set term ; ^

set term ^ ;

create or alter trigger tg_solicit_compras_anexos_bi2 for tbl_solicitacoes_compras_anexos
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
end
^

set term ; ^

create or alter view solicitacoes_compras_anexos (
   id,
   solicitacao_compra_id,
   descricao,
   conteudo,
   nome_arquivo,
   dh_criacao,
   usuario_id,
   attachment_id
) as
select id, solicitacao_compra_id, descricao, conteudo, nome_arquivo, dh_criacao, usuario_id, attachment_id
from tbl_solicitacoes_compras_anexos;

  grant all on tbl_solicitacoes_compras_anexos to shopcash;
  grant all on tbl_solicitacoes_compras_anexos to sysdba;
  grant all on solicitacoes_compras_anexos to shopcash;
  grant all on solicitacoes_compras_anexos to sysdba;
  grant usage on sequence gen_solicit_compras_anexos_id to shopcash;
  grant usage on sequence gen_solicit_compras_anexos_id to sysdba;

/******************************************************************************/
/****                 CRIA TABELA TBL_MOTIVOS_SOLICITACOES                 ****/
/******************************************************************************/

  {$ifnexists generator gen_solicit_compras_eventos_id}
  create generator gen_solicit_compras_eventos_id;
  {$endif}

  {$ifnexists table tbl_solicitacoes_compras_eventos}
  create table tbl_solicitacoes_compras_eventos (
      id                    id not null /* id = integer */,
      solicitacao_compra_id integer not null,
      sequencial            integer not null,
      tipo                  varchar(6) not null,
      dh_criacao            data_hora not null,
      descricao             memo,
      status                char(1) not null,
      status_aprov          char(1),
      attachment_id         id,
      acodempresa           varchar(2) default '1' not null
    );
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras_eventos.status is
    'A.Aberta, E.Em cotação, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada';
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and rdb$field_name = 'STATUS_APROV'}
    comment on column tbl_solicitacoes_compras_eventos.status_aprov is
    'P.Pendente, A.Aprovada';
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_ST'}
    alter table tbl_solicitacoes_compras_eventos add constraint chk_solicit_compras_eventos_st check (status in ('A', 'E', 'X', 'R', 'C', 'F'));
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACoes_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_STA'}
    alter table tbl_solicitacoes_compras_eventos add constraint chk_solicit_compras_eventos_sta check (status_aprov in ('P', 'A'));
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'UQ_SOLICIT_COMPRAS_EVENTOS'}
    alter table tbl_solicitacoes_compras_eventos add constraint uq_solicit_compras_eventos unique (solicitacao_compra_id, sequencial);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'PK_SOLICITACAO_COMPRAS_EVENTOS'}
    alter table tbl_solicitacoes_compras_eventos add constraint pk_solicitacao_compras_eventos primary key (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_EVENTOS_EMP'}
    alter table tbl_solicitacoes_compras_eventos add constraint fk_solicit_compras_eventos_emp foreign key (acodempresa) references cademp (acodemp);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_EVENTOS_SC'}
    alter table tbl_solicitacoes_compras_eventos add constraint fk_solicit_compras_eventos_sc foreign key (solicitacao_compra_id) references tbl_solicitacoes_compras (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_EVENTOS_ATCH'}
    alter table tbl_solicitacoes_compras_eventos add constraint fk_solicit_compras_eventos_atch foreign key (attachment_id) references mon_attachments (mon_attachment_id);
  {$endif}

set term ^ ;

create or alter trigger tg_solicit_compras_eventos_bi1 for tbl_solicitacoes_compras_eventos
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_solicit_compras_eventos_id,1);
end
^

set term ; ^

set term ^ ;

create or alter trigger tg_solicit_compras_eventos_bi2 for tbl_solicitacoes_compras_eventos
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
end
^

set term ; ^

create or alter view solicitacoes_compras_eventos (
  id,
  solicitacao_compra_id,
  sequencial,
  tipo,
  dh_criacao,
  descricao,
  status,
  status_aprov,
  attachment_id,
  acodempresa
) as
select id, solicitacao_compra_id, sequencial, tipo, dh_criacao,
  descricao, status, status_aprov, attachment_id, acodempresa
from tbl_solicitacoes_compras_eventos;


  grant all on tbl_solicitacoes_compras_eventos to shopcash;
  grant all on tbl_solicitacoes_compras_eventos to sysdba;
  grant all on solicitacoes_compras_eventos to shopcash;
  grant all on solicitacoes_compras_eventos to sysdba;
  grant usage on sequence gen_solicit_compras_eventos_id to shopcash;
  grant usage on sequence gen_solicit_compras_eventos_id to sysdba;

  /******************************************************************************/
  /****                   CRIA CAMPOS NA COTACAO                             ****/
  /******************************************************************************/

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO' and rdb$field_name = 'GANHADORES_DEFINIDOS'}
    {$ifexists domain bool_str}
      alter table tbl_cotacao add ganhadores_definidos bool_str;
    {$else}
      alter table tbl_cotacao add ganhadores_definidos boolean;
   {$endif}
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO' and rdb$field_name = 'REMOTE_ID'}
    alter table tbl_cotacao add remote_id varchar(36) character set iso8859_1;
  {$endif}

create or alter view cotacao(
  row_id,
  codigo,
  descricao,
  datahora,
  status,
  data_termino,
  ganhadores_definidos,
  remote_id,
  acodempresa)
as
select
 row_id, codigo, descricao, datahora, status, data_termino,
 ganhadores_definidos, remote_id, acodempresa
from tbl_cotacao;

  /******************************************************************************/
  /****                   CRIA CAMPOS NA COTACAO_ITENS                       ****/
  /******************************************************************************/

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_ITENS' and rdb$field_name = 'NUM_ITEM'}
    alter table tbl_cotacao_itens add num_item integer;
  {$endif}

create or alter view cotacao_itens(
  row_id,
  cotacao_id,
  num_item, 
  acodproduto,
  adescricao,
  areferencia,
  qtde,
  aunidade,
  acodbarras,
  solicitador,
  aobservacao)
as
select row_id, cotacao_id, num_item, acodproduto, adescricao, areferencia, qtde,
  aunidade, acodbarras, solicitador, aobservacao
from tbl_cotacao_itens;

  grant all on tbl_cotacao_itens to shopcash;
  grant all on tbl_cotacao_itens to sysdba;
  grant all on cotacao_itens to shopcash;
  grant all on cotacao_itens to sysdba;

set term ^ ;

create or alter procedure preenche_cotacao_itens_num_item
as
  declare variable contador integer;
  declare variable row_id integer;
  declare variable controlador_id integer;
  declare variable cotacao_id integer;
begin
  contador = 0;
  controlador_id = -1;

  for
  select distinct ci.row_id, ci.cotacao_id
  from cotacao_itens ci
  where num_item is null
  order by ci.cotacao_id, ci.row_id
  into :row_id, :cotacao_id
  do
  begin
    if (cotacao_id <> controlador_id) then
    begin
      contador = 0;
      controlador_id = cotacao_id;
    end
    contador = contador + 1;
    update cotacao_itens set num_item = :contador where row_id = :row_id and num_item is null;
  end
end^

set term ; ^

  grant select,update on cotacao_itens to procedure preenche_cotacao_itens_num_item;
  grant execute on procedure preenche_cotacao_itens_num_item to sysdba;

  {$ifexists procedure preenche_cotacao_itens_num_item}
    execute procedure preenche_cotacao_itens_num_item;
  {$endif}

  {$ifexists procedure preenche_cotacao_itens_num_item}
    drop procedure preenche_cotacao_itens_num_item;
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_ITENS' and rdb$field_name = 'NUM_ITEM'}
    alter table tbl_cotacao_itens alter column num_item set not null;
  {$endif}

  {$ifnexists
    select *
    from rdb$relation_constraints
    where rdb$relation_name = 'TBL_COTACAO_ITENS' and RDB$CONSTRAINT_NAME = 'UNQ_TBL_COTACAO_ITENS_NUM_ITEM'}
    alter table tbl_cotacao_itens add constraint unq_tbl_cotacao_itens_num_item unique (cotacao_id, num_item);
  {$endif}


  /******************************************************************************/
  /****                   CRIA CAMPOS NA COTACAO_FORN                        ****/
  /******************************************************************************/

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_FORN' and rdb$field_name = 'VR_UNIT'}
    alter table tbl_cotacao_forn add vr_unit moeda_positiva;
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_FORN' and rdb$field_name = 'QTDE_DISPONIVEL'}
    alter table tbl_cotacao_forn add qtde_disponivel quant_estoq;
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_FORN' and rdb$field_name = 'OBSERVACAO'}
    alter table tbl_cotacao_forn add observacao varchar(60);
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_FORN' and rdb$field_name = 'GANHADOR'}
    {$ifexists domain bool_str}
      alter table tbl_cotacao_forn add ganhador bool_str;
    {$else}
      alter table tbl_cotacao_forn add ganhador boolean;
   {$endif}
  {$endif}

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'FK_TBL_COTACAO_FORN_ITEM'}
    alter table tbl_cotacao_forn drop constraint fk_tbl_cotacao_forn_item;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'FK_TBL_COTACAO_FORN_ITEM'}
    alter table tbl_cotacao_forn add constraint fk_tbl_cotacao_forn_item foreign key (cotacao_item_id) references tbl_cotacao_itens(row_id) on delete cascade on update cascade using index fk_tbl_cotacao_forn_item;
  {$endif}

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'FK_TBL_COTACAO_FORN_MARCA'}
    alter table tbl_cotacao_forn drop constraint fk_tbl_cotacao_forn_marca;
  {$endif}

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'FK_TBL_COTACAO_FORN_SC'}
    alter table tbl_cotacao_forn drop constraint fk_tbl_cotacao_forn_sc;
  {$endif}

create or alter view cotacao_forn(
    row_id,
    cotacao_item_id,
    cod_fornecedor,
    vr_unit,
    qtde_disponivel,
    observacao,
    ganhador)
as
select
 row_id, cotacao_item_id, cod_fornecedor, vr_unit, qtde_disponivel, observacao, ganhador
from tbl_cotacao_forn;

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_FORN' and rdb$field_name = 'COD_MARCA'}
    alter table tbl_cotacao_forn drop cod_marca;
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_COTACAO_FORN' and rdb$field_name = 'COTACAO_ID'}
    alter table tbl_cotacao_forn drop cotacao_id;
  {$endif}

  /******************************************************************************/
  /****                   CRIA CAMPOS NA PEDIDOS                             ****/
  /******************************************************************************/

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'PEDIDOS' and rdb$field_name = 'COTACAO_ID'}
    alter table pedidos add cotacao_id integer;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'PEDIDOS' and RDB$CONSTRAINT_NAME = 'FK_COTACAO_ROW_ID'}
    alter table pedidos add constraint fk_cotacao_row_id foreign key (cotacao_id) references tbl_cotacao (row_id);
  {$endif}

  /******************************************************************************/
  /****                   CRIA CAMPOS NA ITEMSPEDIDO                         ****/
  /******************************************************************************/

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'ITEMSPEDIDO' and rdb$field_name = 'SOLICITACAO_COMPRA_ID'}
    alter table itemspedido add solicitacao_compra_id integer;
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'ITEMSPEDIDO' and rdb$field_name = 'COTACAO_ITEM_ID'}
    alter table itemspedido add cotacao_item_id integer;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'ITEMSPEDIDO' and RDB$CONSTRAINT_NAME = 'FK_COTACAO_ITENS_ROW_ID'}
    alter table itemspedido add constraint fk_cotacao_itens_row_id foreign key (cotacao_item_id) references tbl_cotacao_itens (row_id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'ITEMSPEDIDO' and RDB$CONSTRAINT_NAME = 'FK_SOLICITACAO_COMPRA_ID'}
    alter table itemspedido add constraint fk_solicitacao_compra_id foreign key (solicitacao_compra_id) references tbl_solicitacoes_compras (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'ITEMSPEDIDO' and RDB$CONSTRAINT_NAME = 'FK_COTACAO_ITENS_ROW_ID'}
    alter table itemspedido add constraint fk_cotacao_itens_row_id foreign key (cotacao_item_id) references tbl_cotacao_itens (row_id);
  {$endif}

  /******************************************************************************/
  /****                   CRIA TABELA ITEMSPEDIDO_SOLICITACOES               ****/
  /******************************************************************************/

  {$ifnexists generator gen_itemspedido_solicitacoes_id}
  create generator gen_itemspedido_solicitacoes_id;
  {$endif}

  {$ifnexists table itemspedido_solicitacoes}
  create table itemspedido_solicitacoes (
      id                    integer not null,
      pedido_id             integer not null,
      acodproduto           cod_prod not null,
      solicitacao_compra_id integer not null
  );
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'PK_ITEMSPEDIDO_SOLICITACOES'}
    alter table itemspedido_solicitacoes add constraint pk_itemspedido_solicitacoes primary key (id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'UQ_ITEMSPEDIDO_SOLICITACOES'}
    alter table itemspedido_solicitacoes add constraint uq_itemspedido_solicitacoes unique (acodproduto, solicitacao_compra_id);
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'FK_ITEMSPEDIDO_SOLICIT_PROD'}
    alter table itemspedido_solicitacoes add constraint fk_itemspedido_solicit_prod foreign key (acodproduto) references produtos (acodproduto);
  {$endif}

grant all on itemspedido_solicitacoes to shopcash;
grant all on itemspedido_solicitacoes to sysdba;
grant usage on sequence gen_itemspedido_solicitacoes_id to shopcash;
grant usage on sequence gen_itemspedido_solicitacoes_id to sysdba;

  /******************************************************************************/
  /****                   CRIA INDICES PARA MELHORAR O DESEMPENHO            ****/
  /******************************************************************************/

  {$ifnexists index idx_contasreceber_dataemissao}
  create index idx_contasreceber_dataemissao on contasreceber (data_emissao);
  {$endif}
  
  {$ifnexists index idx_produtos_nestoqatual}
  create index idx_produtos_nestoqatual on produtos (nestoqatual);
  {$endif}
  
  /******************************************************************************/
  /****                   CRIA CAMPOS NA TABPARAM                            ****/
  /******************************************************************************/

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'TIPO_ALERTA_FALTA_ESTOQUE'}
    alter table tabparam add tipo_alerta_falta_estoque integer default 0;
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'TIPO_ALERTA_FALTA_ESTOQUE'}
    comment on column tabparam.tipo_alerta_falta_estoque is
    '0.Nao alertar, 1.Quando estoque ficar menor que o minimo, 2.Quando estoque ficar menos ou igual ao minimo ou ressuprimento';
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TABPARAM' and RDB$CONSTRAINT_NAME = 'CHK_TIPO_ALERTA_FALTA_ESTOQUE'}
    alter table tabparam add constraint chk_tipo_alerta_falta_estoque check (tipo_alerta_falta_estoque in (0, 1, 2));
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'TIPO_INC_FORN_AUTO_COTACAO'}
    alter table tabparam add tipo_inc_forn_auto_cotacao integer;
  {$endif}

  {$ifnexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'APROVAR_SOLICIT_COMPRA_AUTO'}
    {$ifexists domain bool_str}
      alter table tabparam add aprovar_solicit_compra_auto bool_str;
    {$else}
      alter table tabparam add aprovar_solicit_compra_auto boolean;
   {$endif}
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'ALERTAR_EST_MIN_VENDA'}
    -- se tiver configurado pra nao alertar, entao seta pra 0.Nao alertar
    update tabparam set tipo_alerta_falta_estoque = 0 where alertar_est_min_venda = 'F';
  
    -- se for economica seta pra (1.Quando estoque ficar menor que o minimo)
    update tabparam set tipo_alerta_falta_estoque = 1 where alertar_est_min_venda = 'T' and cod_cliente = 39;
  
    -- se for economica seta pra (1.Quando estoque ficar menor ou igual ao minimo ou ressuprimento)
    update tabparam set tipo_alerta_falta_estoque = 2 where alertar_est_min_venda = 'T' and cod_cliente <> 39;

    alter table tabparam drop alertar_est_min_venda;
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'TIPO_INC_FORN_AUTO_COTACAO'}
comment on column tabparam.tipo_inc_forn_auto_cotacao is 
'0. Não adicionar nenhum fornecedor
1. Adicionar apenas o último fornecedor do produto
2. Adicionar os fornecedor vinculados ao produto
3. Adicionar o último fornecedor e os fornecedores vinculados ao produto
4. Adicionar os fornecedores vinculados aos grupos e subgrupos dos produtos
5. Adicionar o último fornecedor e os fornecedores vinculados aos grupos e subgrupos dos produtos
6. Adicionar os fornecedores vinculados as marcas dos produtos
7. Adicionar o último fornecedor e os fornecedores vinculados as marcas dos produtos';
  {$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 0 where ver_major = 9 and ver_build = 42;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}
