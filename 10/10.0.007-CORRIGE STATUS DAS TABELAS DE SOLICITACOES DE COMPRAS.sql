{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 6
}
  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_status check (status in ('A', 'X', 'R', 'C', 'F'));
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras.status is 'A. Aberta, X. Ag. chegada, R. Rejeitada, C. Cancelada, F. Finalizada';
  {$endif}

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_HIST_STATUS'}
    alter table tbl_solicitacoes_compras_hist drop constraint chk_solicit_compras_hist_status;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_HIST' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_HIST_STATUS'}
    alter table tbl_solicitacoes_compras_hist add constraint chk_solicit_compras_hist_status check (status in ('A', 'X', 'R', 'C', 'F'));
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_HIST' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras_hist.status is 'A.Aberta, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada';
  {$endif}

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_ST'}
    alter table tbl_solicitacoes_compras_eventos drop constraint chk_solicit_compras_eventos_st;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_ST'}
    alter table tbl_solicitacoes_compras_eventos add constraint chk_solicit_compras_eventos_st check (status in ('A', 'X', 'R', 'C', 'F'));
  {$endif}

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_ST'}
    comment on column tbl_solicitacoes_compras_eventos.status is 'A.Aberta, X.Ag. Chegada, R.Rejeitada, C.Cancelada, F.Finalizada';
  {$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 7 where ver_build = 6;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

