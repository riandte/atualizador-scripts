{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 27
}

  alter table pedidos alter nomecliente type varchar(60);

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 28 where ver_build = 27;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

