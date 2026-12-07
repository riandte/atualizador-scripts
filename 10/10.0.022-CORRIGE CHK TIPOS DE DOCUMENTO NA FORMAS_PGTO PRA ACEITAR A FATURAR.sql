{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 21
}
{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'FORMAS_PGTO' and RDB$CONSTRAINT_NAME = 'CHK_FORMAS_PGTO_TIPO_DOC'}
  alter table formas_pgto drop constraint chk_formas_pgto_tipo_doc;
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'FORMAS_PGTO' and RDB$CONSTRAINT_NAME = 'CHK_FORMAS_PGTO_TIPO_DOC'}
  alter table formas_pgto add constraint chk_formas_pgto_tipo_doc
  check (tipo_doc in ('C','D','T','B','P','E','V','L','O','F','0','1','2','3','4','H','N','X'));
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 22 where ver_build = 21;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

