{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 0 AND ver_build = 1
}

{$ifnexists table tbl_tmp_vendas_por_classe}
create global temporary table tbl_tmp_vendas_por_classe (
  acodclasse integer,
  acodproduto cod_prod,
  adescricao varchar(60),
  nestoqatual quant_estoq, 
  nprecocusto moeda, 
  vr_custo moeda, 
  vr_venda moeda,
  qt_venda quant_estoq, 
  pr_venda moeda,
  vr_compra moeda,
  qt_compra quant_estoq,
  pr_compra moeda
) on commit delete rows;
grant select, delete, insert, update on tbl_tmp_vendas_por_classe to shopcash;
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_TMP_VENDAS_POR_CLASSE' and RDB$CONSTRAINT_NAME = 'UQ_TMP_VENDAS_POR_CLASSE'}
  alter table tbl_tmp_vendas_por_classe add constraint uq_tmp_vendas_por_classe unique (acodclasse, acodproduto);
{$endif}

commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 2 where ver_build = 1;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

