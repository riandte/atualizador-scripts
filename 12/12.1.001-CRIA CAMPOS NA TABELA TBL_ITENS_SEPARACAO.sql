{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 1 and ver_build = 0
}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_ITENS_SEPARACAO' and rdb$field_name = 'QTDE_ANT'}
alter table tbl_itens_separacao add qtde_ant quant_estoq;
update tbl_itens_separacao set qtde_ant = 0;
 {$endif}

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_ITENS_SEPARACAO' and rdb$field_name = 'QTDE_MOV'}
alter table tbl_itens_separacao add qtde_mov quant_estoq;
update tbl_itens_separacao set qtde_ant = 0;
{$endif}

  /******************************************************************************/
  /****                   GRANTS                                            ****/
  /******************************************************************************/
  grant select, insert, update, delete on tbl_itens_separacao to shopcash;
  grant select on tbl_itens_separacao to shopcash;

  /******************************************************************************/
  /****                   ATUALIZA VERSAO                                   ****/
  /******************************************************************************/

  update tabparam set ver_major = 12, ver_minor = 1, ver_build = 1 where ver_major = 12 and ver_minor = 1 and ver_build = 0;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

