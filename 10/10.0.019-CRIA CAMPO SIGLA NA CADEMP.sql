{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 18
}

set sql dialect 3;

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'CADEMP' and RDB$FIELD_NAME = 'SIGLA'}
  alter table cademp add sigla varchar(10);
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 19 where ver_build = 18;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

