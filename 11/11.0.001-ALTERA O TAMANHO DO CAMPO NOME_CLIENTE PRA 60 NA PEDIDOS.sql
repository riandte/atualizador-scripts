{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 0 AND ver_build = 0
}

set sql dialect 3;

{$ifnexists domain nome_cliente}
  create domain nome_cliente as varchar(60) character set iso8859_1 collate pt_br;
{$else}
  alter domain nome_cliente type varchar(60) character set iso8859_1;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'PEDIDOS' and RDB$FIELD_NAME = 'NOME_CLIENTE'}
  alter table pedidos alter nomecliente type nome_cliente;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'CLIENTE' and RDB$FIELD_NAME = 'NOME_CLIENTE'}
  alter table cliente alter anome type nome_cliente;
{$endif}

commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 1 where ver_build = 0;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

