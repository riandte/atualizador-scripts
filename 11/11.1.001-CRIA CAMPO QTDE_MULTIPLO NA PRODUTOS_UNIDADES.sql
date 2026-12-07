{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 11 and ver_minor = 1 and ver_build = 0
}
{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PRODUTOS_UNIDADES' AND RDB$FIELD_NAME = 'QTDE_MULTIPLO'}
  alter table produtos_unidades add qtde_multiplo quant_estoq default 1 not null;
  update produtos_unidades set qtde_multiplo = 1 where qtde_multiplo is null;
{$endif}

commit work;

  update tabparam set ver_major = 11, ver_build = 1;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}
