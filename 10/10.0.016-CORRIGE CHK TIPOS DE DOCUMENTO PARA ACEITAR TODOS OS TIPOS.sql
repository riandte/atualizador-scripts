{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 15
}
{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'CONTASRECEBER' and RDB$CONSTRAINT_NAME = 'CHK_CONTASRECEBER_TIPO_DOC'}
  alter table contasreceber drop constraint chk_contasreceber_tipo_doc;
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'CONTASRECEBER' and RDB$CONSTRAINT_NAME = 'CHK_CONTASRECEBER_TIPO_DOC'}
  alter table contasreceber add constraint chk_contasreceber_tipo_doc
  check (tipo_doc in ('C','D','T','B','P','E','V','L','O','0','1','2','3','4','H','N','X'));
{$endif}

{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'CONTASPAGAR' and RDB$CONSTRAINT_NAME = 'CHK_CONTASPAGAR_TIPO_DOC'}
  alter table contaspagar drop constraint chk_contaspagar_tipo_doc;
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'CONTASPAGAR' and RDB$CONSTRAINT_NAME = 'CHK_CONTASPAGAR_TIPO_DOC'}
  alter table contaspagar
  add constraint chk_contaspagar_tipo_doc
  check (tipo_doc in ('C','D','T','B','P','E','V','L','O','0','1','2','3','4','H','N','X'));
{$endif}

commit work;


  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 16 where ver_build = 15;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

