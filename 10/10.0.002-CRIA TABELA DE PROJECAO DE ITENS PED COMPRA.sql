{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 1
}

{$ifexists table tbl_tmp_proj_itens_ped_compra}
drop table tbl_tmp_proj_itens_ped_compra;
{$endif}

{$ifnexists table tbl_tmp_proj_itens_ped_compra}
create global temporary table tbl_tmp_proj_itens_ped_compra (
  acodproduto cod_prod constraint PK_proj_itens_ped_compra primary key,
  quant quant_estoq
) on commit delete rows;
{$endif}

grant select, delete, insert, update on tbl_tmp_proj_itens_ped_compra to SHOPCASH;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 2 where ver_build = 1;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}
