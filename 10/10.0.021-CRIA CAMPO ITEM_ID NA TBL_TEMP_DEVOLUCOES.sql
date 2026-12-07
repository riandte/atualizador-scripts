{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 20
}
{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TBL_TEMP_DEVOLUCOES' and RDB$FIELD_NAME = 'ITEM_ID'}
  alter table tbl_temp_devolucoes add item_id integer;
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 21 where ver_build = 20;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

