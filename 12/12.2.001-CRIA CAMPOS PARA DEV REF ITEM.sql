{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 2 and ver_build = 0
}
  
{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'NOTAS_ITEMS' and rdb$field_name = 'NOTA_ID_DFE_REF'}
alter table notas_items
  add nota_id_dfe_ref id,
  add num_item_dfe_ref integer,
  add chave_acesso_dfe_ref varchar(44) character set iso8859_1,
  add constraint fk_notas_items_notas_items2 foreign key (nota_id_dfe_ref, num_item_dfe_ref) references notas_items (nota_id, item_id);
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_DEVOLUCOES_ITEMS' and rdb$field_name = 'NUM_ITEM_DFE_REF'}
alter table tbl_devolucoes_items add num_item_dfe_ref id;
{$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_DEVOLUCOES_ITEMS' and rdb$field_name = 'CHAVE_ACESSO_DFE_REF'}
alter table tbl_devolucoes_items add chave_acesso_dfe_ref varchar(44) character set iso8859_1;
{$endif}

/* View: DEVOLUCOES_ITEMS */
CREATE OR ALTER VIEW DEVOLUCOES_ITEMS(
    ID,
    DEVOLUCAO_ID,
    ITEM_ID,
    NOTA_ID,
    NOTA_ITEM_ID,
    ACODPRODUTO,
    NQTDE,
    AUNIDADE,
    NPRECO,
    NPERCDESC,
    NVALORDESC,
    NSUBTOTAL,
    VR_COMISSAO_VEND,
    VR_COMISSAO_CORR,
    OBSERVACOES,
    NUM_ITEM_DFE_REF,
    CHAVE_ACESSO_DFE_REF)
AS
select
  id, devolucao_id, item_id, nota_id, nota_item_id, acodproduto, nqtde, aunidade, npreco, npercdesc,
  nvalordesc, nsubtotal, vr_comissao_vend, vr_comissao_corr, observacoes, num_item_dfe_ref,
  chave_acesso_dfe_ref
from tbl_devolucoes_items
;

  /******************************************************************************/
  /****                   GRANTS                                            ****/
  /******************************************************************************/
  grant select, insert, update, delete on devolucoes_items to shopcash;
  grant select on tbl_devolucoes_items to shopcash;

  update tabparam set ver_major = 12, ver_minor = 2, ver_build = 1 where ver_major = 12 and ver_minor = 2 and ver_build = 0;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

