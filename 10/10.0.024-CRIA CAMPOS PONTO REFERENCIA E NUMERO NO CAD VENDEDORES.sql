{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 23
}
{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'VENDEDORES' and RDB$FIELD_NAME = 'NNUMERO'}
  alter table vendedores add nnumero integer;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'VENDEDORES' and RDB$FIELD_NAME = 'APONTO_REFERENCIA'}
  alter table vendedores add aponto_referencia varchar(45) character set iso8859_1 collate pt_br;
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 24 where ver_build = 23;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

