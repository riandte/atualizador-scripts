{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 4
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'MODELO_CARNE'}
  alter table tabparam add modelo_carne smallint default 0 not null check (modelo_carne between 0 and 1) ;
  
  comment on column tabparam.modelo_carne is
'0. Padrão
1. Bobina Térmica';
{$endif}

{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS'}
  alter table tbl_solicitacoes_compras drop constraint chk_solicit_compras_status;
{$endif}


  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 5 where ver_build = 4;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

