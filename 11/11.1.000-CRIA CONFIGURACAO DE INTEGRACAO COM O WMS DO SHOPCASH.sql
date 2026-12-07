{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 11 and ver_minor = 0 and ver_build = 8
}
{$ifnexists generator gen_itens_sepacao_id}
create sequence gen_itens_sepacao_id;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'TEM_INTEGRACAO_WMS'}
    {$ifexists domain bool_str}
      alter table tabparam add tem_integracao_wms bool_str default 'F';
    {$else}
      alter table tabparam add tem_integracao_wms boolean default 'F';
    {$endif}
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'END_POINT_WMS'}
  alter table tabparam add end_point_wms varchar(150);
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'API_KEY_WMS'}
  alter table tabparam add api_key_wms varchar(70);
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'PRODUTOS' and RDB$FIELD_NAME = 'AOBS_CONFERENCIA'}
  alter table produtos add aobs_conferencia varchar(100);
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'PEDIDOS' and RDB$FIELD_NAME = 'DH_ULT_CONFERENCIA'}
  alter table pedidos add dh_ult_conferencia timestamp;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'TEM_SEPARACAO_MERCADORIAS_WMS'}
    {$ifexists domain bool_str}
      alter table tabparam add tem_separacao_mercadorias_wms bool_str default 'F';
    {$else}
      alter table tabparam add tem_separacao_mercadorias_wms boolean default 'F';
    {$endif}
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'TEM_CONFERENCIA_MERCADORIAS_WMS'}
    {$ifexists domain bool_str}
      alter table tabparam add tem_conferencia_mercadorias_wms bool_str default 'F';
    {$else}
      alter table tabparam add tem_conferencia_mercadorias_wms boolean default 'F';
    {$endif}
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'USA_FOTOS_SERVIDOR_WMS'}
    {$ifexists domain bool_str}
      alter table tabparam add usa_fotos_servidor_wms bool_str default 'F';
    {$else}
      alter table tabparam add usa_fotos_servidor_wms boolean default 'F';
    {$endif}
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'PEDIDOS' and RDB$FIELD_NAME = 'ORDER_ID_WMS'}
    alter table pedidos add order_id_wms varchar(36);
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'ITEMSPEDIDO' and RDB$FIELD_NAME = 'MOTIVO_CANCELAMENTO'}
    alter table itemspedido add motivo_cancelamento varchar(80);
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'ITEMSPEDIDO' and RDB$FIELD_NAME = 'CONFERENCIA_ID_ENT_WMS'}
    alter table itemspedido add conferencia_id_ent_wms varchar(36);
{$endif}

{$ifnexists index idx_itemspedido_conf_id_ent}
create index idx_itemspedido_conf_id_ent on itemspedido (conferencia_id_ent_wms);
{$endif}

{$ifexists domain status_item_ped}
  alter domain status_item_ped drop constraint;
{$endif}

{$ifnexists domain status_item_ped}
  alter domain status_item_ped add check (value in ('E', 'C', 'F'));
{$endif}

{$ifexists domain status_item_ped}
comment on column itemspedido.status is
'E. Emitido
C. Cancelado
F. Ag. Conferência';
{$endif}

set sql dialect 3;

{$ifnexists table tbl_itens_separacao}
create table tbl_itens_separacao (
    id                  id not null,
    dh_event            timestamp default current_timestamp not null,
    pedido_id           integer not null,
    item_id             integer,
    acodproduto         cod_prod, /* cod_prod = varchar(14) */
    status              status_item_ped,
    tipo                char(1) not null,
    op_type             char(1) not null,
    qtde                quant_estoq, /* quant_estoq = numeric(15,3) default 0 not null */
    processado          bool_str,
    status_wms          char(1)
);
{$endif}

set term ^ ;

create or alter trigger tbl_itens_separacao_bi0 for tbl_itens_separacao
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_itens_sepacao_id,1);
end^

set term ; ^

{$ifexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$FIELD_NAME = 'STATUS'}
comment on column tbl_itens_separacao.status is
'E. Emitido
C. Cancelado
F. Ag. Conferência';
{$endif}

{$ifexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$FIELD_NAME = 'TIPO'}
comment on column tbl_itens_separacao.tipo is
'Tipo de Movimento
E. Entrada
S. Saída';
{$endif}

{$ifexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$FIELD_NAME = 'OP_TYPE'}
comment on column tbl_itens_separacao.op_type is 
'Tipo de Operação
N. Novo Pedido
I. Inclusão
U. Alteração
D. Exclusão';
{$endif}

{$ifexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$FIELD_NAME = 'STATUS'}
comment on column tbl_itens_separacao.status is
'Status do item do pedido
E. Emitido
C. Cancelado
F. Ag. Conferência';
{$endif}

{$ifexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$FIELD_NAME = 'STATUS_WMS'}
comment on column tbl_itens_separacao.status_wms is
'Status no Servidor WMS
S. Separado
C. Conferido
A. Armazenado';
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$CONSTRAINT_NAME = 'CHK_TBL_ITENS_SEPAR_OP_TYPE'}
alter table tbl_itens_separacao add constraint chk_tbl_itens_separ_op_type check (op_type in ('N', 'I', 'U', 'D'));
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$CONSTRAINT_NAME = 'CHK_TBL_ITENS_SEPAR_TIPO'}
alter table tbl_itens_separacao add constraint chk_tbl_itens_separ_tipo check (tipo in ('E','S'));
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$CONSTRAINT_NAME = 'FK_TBL_ITENS_SEP_PROD'}
alter table tbl_itens_separacao add constraint fk_tbl_itens_sep_prod foreign key (acodproduto) references produtos(acodproduto);
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$CONSTRAINT_NAME = 'PK_TBL_ITENS_SEPARACAO'}
alter table tbl_itens_separacao add constraint pk_tbl_itens_separacao primary key (id);
{$endif}

{$ifnexists index idx_tbl_itens_separacao_1}
create index idx_tbl_itens_separacao_1 on tbl_itens_separacao (dh_event,op_type,processado);
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$CONSTRAINT_NAME = 'CHK_TBL_ITENS_SEPAR_STATUS'}
alter table tbl_itens_separacao add constraint chk_tbl_itens_separ_status check (status in ('E','C','F'));
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_ITENS_SEPARACAO' and RDB$CONSTRAINT_NAME = 'CHK_TBL_ITENS_SEPAR_STATUS_WMS'}
alter table tbl_itens_separacao add constraint chk_tbl_itens_separ_status_wms check (status_wms in ('S','C','A'));
{$endif}

grant select, delete, insert, update on tbl_itens_separacao to SYSDBA;
grant select, delete, insert, update on tbl_itens_separacao to SHOPCASH;
grant usage on sequence gen_itens_sepacao_id to sysdba with grant option;
grant usage on sequence gen_itens_sepacao_id to shopcash with grant option;

commit work;

  update tabparam set ver_major = 11, ver_minor = 1, ver_build = 0;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}
