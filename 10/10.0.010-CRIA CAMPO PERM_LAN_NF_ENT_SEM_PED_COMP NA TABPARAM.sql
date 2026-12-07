{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 9
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'PERM_LAN_NF_SEM_PED_COMP'}
  {$ifexists domain bool_str}
    alter table tabparam add perm_lan_nf_sem_ped_comp bool_str default 'F';
  {$else}
    alter table tabparam add perm_lan_nf_sem_ped_comp boolean default 'F';
  {$endif}
{$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 10 where ver_build = 9;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

