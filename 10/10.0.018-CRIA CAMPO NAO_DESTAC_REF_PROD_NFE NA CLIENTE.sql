{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 17
}

set sql dialect 3;

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'CLIENTE' and RDB$FIELD_NAME = 'NAO_DESTAC_REF_PROD_NFE'}
    {$ifexists domain bool_str}
      alter table cliente add nao_destac_ref_prod_nfe bool_str default 'T';
    {$else}
      alter table cliente add nao_destac_ref_prod_nfe boolean default 'T';
    {$endif}
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 18 where ver_build = 17;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

