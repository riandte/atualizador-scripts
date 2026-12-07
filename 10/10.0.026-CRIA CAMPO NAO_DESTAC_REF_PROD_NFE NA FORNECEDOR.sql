{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 25
}

set sql dialect 3;

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'FORNECEDOR' and RDB$FIELD_NAME = 'NAO_DESTAC_REF_PROD_NFE'}
    {$ifexists domain bool_str}
      alter table fornecedor add nao_destac_ref_prod_nfe bool_str default 'T';
    {$else}
      alter table fornecedor add nao_destac_ref_prod_nfe boolean default 'T';
    {$endif}
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 26 where ver_build = 25;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

