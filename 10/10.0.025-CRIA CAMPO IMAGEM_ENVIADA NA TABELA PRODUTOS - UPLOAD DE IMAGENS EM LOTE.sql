{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 24
}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'PRODUTOS' and RDB$FIELD_NAME = 'IMAGEM_ENVIADA'}
    {$ifexists domain bool_str}
      alter table produtos add imagem_enviada bool_str default 'F';
    {$else}
      alter table produtos add imagem_enviada boolean default 'F';
    {$endif}
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 25 where ver_build = 24;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}


