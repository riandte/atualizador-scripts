{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 10
}

{$ifexists trigger CP_BAIXA_TOTAL}
  drop trigger cp_baixa_total;
{$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 11 where ver_build = 10;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

