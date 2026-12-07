{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 0 AND ver_build = 3
}

{$ifnexists table tbl_tmp_qtde_prod}
create global temporary table tbl_tmp_qtde_prod (
  acodproduto cod_prod,
  qtde quant_estoq,
  constraint UQ_qtde_prod_acodproduto unique (acodproduto)
);

grant select, delete, insert, update on tbl_tmp_qtde_prod to SHOPCASH;
{$endif}

  alter table pedidos alter nomecliente type varchar(60);


commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 4 where ver_build = 3;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

