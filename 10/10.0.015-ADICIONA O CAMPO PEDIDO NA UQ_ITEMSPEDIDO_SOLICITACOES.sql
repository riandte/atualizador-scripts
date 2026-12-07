{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 14
}

{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'UQ_ITEMSPEDIDO_SOLICITACOES'}
  alter table itemspedido_solicitacoes drop constraint uq_itemspedido_solicitacoes;
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'UQ_ITEMSPEDIDO_SOLICITACOES'}
  alter table itemspedido_solicitacoes add constraint uq_itemspedido_solicitacoes unique (pedido_id, acodproduto, solicitacao_compra_id);
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 15 where ver_build = 14;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

