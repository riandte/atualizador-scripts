{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 3
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'ENVIAR_SOLIC_CMP_AUTO_COTACAO'}
  {$ifexists domain bool_str}
    alter table tabparam add enviar_solic_cmp_auto_cotacao bool_str default 'F';
  {$else}
    alter table tabparam add enviar_solic_cmp_auto_cotacao boolean default 'F';
  {$endif}
{$endif}

{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS'}
  alter table tbl_solicitacoes_compras drop constraint chk_solicit_compras_status;
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS'}
  ALTER TABLE TBL_SOLICITACOES_COMPRAS ADD CONSTRAINT CHK_SOLICIT_COMPRAS_STATUS check (status in ('A', 'X', 'R', 'C', 'F'));
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' AND RDB$FIELD_NAME = 'STATUS'}
  COMMENT ON COLUMN TBL_SOLICITACOES_COMPRAS.STATUS IS
  'A.Aberta, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada';
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'INC_IT_EST_MIN_AUTO_COTACAO'}
  alter table tabparam drop inc_it_est_min_auto_cotacao;
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'SUGERIR_QTDE_COMPRA_PELA_VENDA'}
  alter table tabparam drop sugerir_qtde_compra_pela_venda;
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'GERAR_COT_ITENS_ABAIXO_MIN'}
  alter table tabparam drop gerar_cot_itens_abaixo_min;
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'ENV_COTACAO_INCLUIR_PROD'}
  alter table tabparam drop env_cotacao_incluir_prod;
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'DIAS_SUGEST_COMPRA_PELA_VENDA'}
  alter table tabparam drop dias_sugest_compra_pela_venda;
{$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 4 where ver_build = 3;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

