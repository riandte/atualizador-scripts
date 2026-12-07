{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 7
}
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
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_status check (status in ('A', 'P', 'C', 'F'));
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras.status is 'A. Aberta, P. Em processo, C. Cancelada, F. Finalizada';

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS_APV'}
    alter table tbl_solicitacoes_compras drop constraint chk_solicit_compras_status_apv;

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_STATUS_APV'}
    alter table tbl_solicitacoes_compras add constraint chk_solicit_compras_status_apv check (status_aprov in ('P', 'A', 'R'));

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'STATUS_APROV'}
    comment on column tbl_solicitacoes_compras.status_aprov is 'P.Pendente, A.Aprovada, R.Recusada';

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_ST'}
    alter table tbl_solicitacoes_compras_eventos drop constraint chk_solicit_compras_eventos_st;

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_ST'}
    alter table tbl_solicitacoes_compras_eventos add constraint chk_solicit_compras_eventos_st check (status in ('A', 'P', 'C', 'F'));

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_STA'}
    alter table tbl_solicitacoes_compras_eventos drop constraint chk_solicit_compras_eventos_sta;

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and RDB$CONSTRAINT_NAME = 'CHK_SOLICIT_COMPRAS_EVENTOS_STA'}
    alter table tbl_solicitacoes_compras_eventos add constraint chk_solicit_compras_eventos_sta check (status_aprov in ('P', 'A', 'R'));

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and rdb$field_name = 'TIPO'}
    comment on column tbl_solicitacoes_compras_eventos.tipo IS
'000001 - Alterar data de necessidade
000002 - Alterar data limite
000003 - Recusar solicitacao de compra
000004 - Cancelar solicitacao de compra
000005 - Aprovar solicitacao de compra
000006 - Finalizar solicitacao de compra
000007 - Estornar solicitacao de compra';

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras_eventos.status is 'A.Aberta, P.Em processo, C.Cancelada, F.Finalizada';

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_EVENTOS' and rdb$field_name = 'STATUS_APROV'}
    comment on column tbl_solicitacoes_compras_eventos.status_aprov IS 'P.Pendente, A.Aprovada, R.Recusada';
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
    alter table tbl_solicitacoes_compras_hist add constraint chk_solicit_compras_hist_status check (status in ('A', 'P', 'C', 'F'));
  {$endif}

  {$ifexists
    select rdb$field_name
    from rdb$relation_fields
    where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS_HIST' and rdb$field_name = 'STATUS'}
    comment on column tbl_solicitacoes_compras_hist.status is 'A.Aberta, P.Em processo, C.Cancelada, F.Finalizada';
  {$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 8 where ver_build = 7;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

