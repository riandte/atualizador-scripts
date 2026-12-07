{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 12
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TBL_MOTIVOS_DEVOLUCOES' AND RDB$FIELD_NAME = 'CANCELAR_SOLICIT_COMPRA'}
  {$ifexists domain bool_str}
  alter table tbl_motivos_devolucoes add cancelar_solicit_compra bool_str;
  {$else}
  alter table tbl_motivos_devolucoes add cancelar_solicit_compra boolean;
  {$endif}
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 13 where ver_build = 12;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

