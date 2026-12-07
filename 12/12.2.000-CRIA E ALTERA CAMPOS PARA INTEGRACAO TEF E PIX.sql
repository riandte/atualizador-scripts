{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 1 and ver_build = 1
}
{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'ESTACOES' and rdb$field_name = 'TRANSACOES_TEF'}
alter table estacoes add transacoes_tef memo;
{$endif}

{$ifnexists domain num_aut}
create domain num_aut varchar(32);
{$endif}

{$ifnexists domain nsu}
create domain nsu varchar(40);
{$endif}

{$ifnexists domain end_to_end_id}
create domain end_to_end_id varchar(32);
{$endif}

{$ifnexists domain id_term_pag}
create domain id_term_pag varchar(40);
{$endif}

alter table notas_pgtos alter num_aut type num_aut;
alter table notas_pgtos alter nsu type nsu;
alter table pedidos_pgtos alter num_aut type num_aut;
alter table pedidos_pgtos alter nsu type nsu;
alter table tbl_recbto_eletr alter num_aut type num_aut;

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'NOTAS_PGTOS' and rdb$field_name = 'END_TO_END_ID'}
alter table notas_pgtos add end_to_end_id end_to_end_id;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'NOTAS_PGTOS' and rdb$field_name = 'ID_TERM_PAG'}
alter table notas_pgtos add id_term_pag id_term_pag;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'NOTAS_PGTOS' and rdb$field_name = 'CNPJ_ADQ'}
alter table notas_pgtos add cnpj_adq cnpj;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'PEDIDOS_PGTOS' and rdb$field_name = 'END_TO_END_ID'}
alter table pedidos_pgtos add end_to_end_id end_to_end_id;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'PEDIDOS_PGTOS' and rdb$field_name = 'ID_TERM_PAG'}
alter table pedidos_pgtos add id_term_pag id_term_pag;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'PEDIDOS_PGTOS' and rdb$field_name = 'CNPJ_ADQ'}
alter table pedidos_pgtos add cnpj_adq cnpj;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TABPARAM' and rdb$field_name = 'TEF_HOUSE'}
alter table tabparam add tef_house varchar(15) character set iso8859_1 collate pt_br;
{$endif}

{$ifnexists domain nullable_bool_str}
create domain nullable_bool_str char(1) check (value is null or (value in ('T', 'F')));
{$endif}

{$ifnexists table tbl_transacoes_tef}
create table tbl_transacoes_tef (
  id          int not null primary key,
  tipo_op     varchar(15) not null,
  attachment_id int not null constraint fk_transacoes_tef_attachment references mon_attachments (mon_attachment_id),
  dh_req      data_hora,
  req         memo,
  dh_resp     data_hora,
  resp        memo,
  aprovada    nullable_bool_str,
  confirmada  nullable_bool_str,
  cancelada   nullable_bool_str
);
{$endif}

{$ifnexists index idx_transacoes_tef_tipo_op}
create index idx_transacoes_tef_tipo_op on tbl_transacoes_tef (tipo_op);
{$endif}

{$ifnexists index idx_transacoes_tef_dh_req}
create index idx_transacoes_tef_dh_req on tbl_transacoes_tef (dh_req);
{$endif}

{$ifnexists index idx_transacoes_tef_dh_resp}
create index idx_transacoes_tef_dh_resp on tbl_transacoes_tef (dh_resp);
{$endif}


set term ^ ;

create or alter trigger tg_transacoes_tef_bi1 for tbl_transacoes_tef
active before insert position 1
as
begin
  new.attachment_id = rdb$get_context('USER_SESSION', 'ATTACHMENT_ID');
end
^

set term ; ^

create or alter view transacoes_tef
as
select * from tbl_transacoes_tef;

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'NOTAS_PGTOS' and rdb$field_name = 'TRANSACAO_TEF_ID'}
alter table notas_pgtos add transacao_tef_id int constraint fk_notas_pgtos_transacao_tef references tbl_transacoes_tef(id);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'PEDIDOS_PGTOS' and rdb$field_name = 'TRANSACAO_TEF_ID'}
alter table pedidos_pgtos add transacao_tef_id int constraint fk_pedidos_pgtos_transacoes_tef references tbl_transacoes_tef(id);
{$endif}

grant select, delete, insert, update on tbl_transacoes_tef to shopcash;
grant select, delete, insert, update on transacoes_tef to shopcash;

{$ifexists view recbto_eletr}
drop view recbto_eletr;
{$endif}

{$ifexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_RECBTO_ELETR' and rdb$field_name = 'NOTA_PGTO_ID'}
alter table tbl_recbto_eletr drop nota_pgto_id, drop adiantamento_pgto_id;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'NOTAS_PGTOS' and rdb$field_name = 'RECBTO_ELETR_ID'}
alter table notas_pgtos add recbto_eletr_id int constraint fk_notas_pgtos_recbto_eletr references tbl_recbto_eletr(id);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'PEDIDOS_PGTOS' and rdb$field_name = 'RECBTO_ELETR_ID'}
alter table pedidos_pgtos add recbto_eletr_id int constraint fk_pedidos_pgtos_recbto_eletr references tbl_recbto_eletr(id);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_ADIANTAMENTOS_PGTOS' and rdb$field_name = 'RECBTO_ELETR_ID'}
alter table tbl_adiantamentos_pgtos add recbto_eletr_id int constraint fk_adiantamentos_pgtos_recbto_eletr references tbl_recbto_eletr(id);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_CAIXA_SESSAO_REC_PGTOS' and rdb$field_name = 'RECBTO_ELETR_ID'}
alter table tbl_caixa_sessao_rec_pgtos add recbto_eletr_id int constraint fk_caixa_sessao_rec_pgtos_recbto_eletr references tbl_recbto_eletr(id);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_RECBTO_ELETR' and rdb$field_name = 'VINCULADO'}
alter table tbl_recbto_eletr add vinculado bool_str default 'F';
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_RECBTO_ELETR' and rdb$field_name = 'TEF'}
alter table tbl_recbto_eletr add tef bool_str default 'F';
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_RECBTO_ELETR' and rdb$field_name = 'POS_ID'}
alter table tbl_recbto_eletr add pos_id int constraint fk_recbto_eletr_pos references pos (id);
{$endif}

alter view adiantamentos_pgtos
as
select *
from tbl_adiantamentos_pgtos;

alter view caixa_sessao_rec_pgtos
as
select *
from tbl_caixa_sessao_rec_pgtos;

create or alter view recbto_eletr (
    id, dh_lanc, dh_transacao, num_aut, adm_id, tipo, nsu, bandeira_id, vr_venda,
    perc_taxa_adm, perc_taxa_antecip, vr_liq, num_parcelas, tipo_parcelamento,
    status, nota_id, pedido_id, cliente_id, caixa_id, sessao_id, pos_id, enviado_equals, tef, vinculado)
as
select
  id, dh_lanc, dh_transacao, num_aut, adm_id, tipo, nsu, bandeira_id, vr_venda,
  perc_taxa_adm, perc_taxa_antecip, vr_liq, num_parcelas, tipo_parcelamento,
  status, nota_id, pedido_id, cliente_id, caixa_id, sessao_id, pos_id, enviado_equals, tef, vinculado
from tbl_recbto_eletr;

grant select, delete, insert, update on recbto_eletr to shopcash;

execute block
as
  declare variable np_id int;
  declare variable pp_id int;
  declare variable re_id int;
begin
  for select np.id, re.id
  from notas_pgtos np
    inner join tbl_recbto_eletr re on (np.nota_id = re.nota_id
                                       and np.nsu = re.nsu
                                       and np.num_aut = re.num_aut
                                       and np.valor = re.vr_venda)
  into :np_id, :re_id
  do
  begin
    update notas_pgtos set recbto_eletr_id = :re_id where id = :np_id;
  end

  for select pp.id, re.id
  from pedidos_pgtos pp
    inner join tbl_recbto_eletr re on (pp.pedido_id = re.pedido_id
                                       and pp.nsu = re.nsu
                                       and pp.num_aut = re.num_aut
                                       and pp.valor = re.vr_venda)
  into :pp_id, :re_id
  do
  begin
    update pedidos_pgtos set recbto_eletr_id = :re_id where id = :pp_id;
  end
end;

execute block
as
  declare variable pos_id int;
  declare variable pp_id int;
  declare variable re_id int;
begin
  for select np.pos_id, re.id
  from notas_pgtos np
    inner join tbl_recbto_eletr re on (np.nota_id = re.nota_id
                                       and np.nsu = re.nsu
                                       and np.num_aut = re.num_aut
                                       and np.valor = re.vr_venda)
  into :pos_id, :re_id
  do
  begin
    update recbto_eletr set pos_id = :pos_id where id = :re_id;
  end

  for select pp.pos_id, re.id
  from pedidos_pgtos pp
    inner join tbl_recbto_eletr re on (pp.pedido_id = re.pedido_id
                                       and pp.nsu = re.nsu
                                       and pp.num_aut = re.num_aut
                                       and pp.valor = re.vr_venda)
  into :pos_id, :re_id
  do
  begin
    update recbto_eletr set pos_id = :pos_id where id = :re_id and pos_id is null;
  end
end;

  /******************************************************************************/
  /****                   ATUALIZA VERSAO                                   ****/
  /******************************************************************************/

  update tabparam set ver_major = 12, ver_minor = 2, ver_build = 0 where ver_major = 12 and ver_minor = 1 and ver_build = 1;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

