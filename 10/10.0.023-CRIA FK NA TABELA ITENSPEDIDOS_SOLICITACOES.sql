{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 22
}
{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'FK_ITEMSPEDIDO_SOLICIT_SC'}
  alter table itemspedido_solicitacoes add constraint fk_itemspedido_solicit_sc
  foreign key (solicitacao_compra_id) references tbl_solicitacoes_compras (id);
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'ITEMSPEDIDO_SOLICITACOES' and RDB$CONSTRAINT_NAME = 'FK_ITEMSPEDIDO_SOLICIT_PEDIDOS'}
  alter table itemspedido_solicitacoes add constraint fk_itemspedido_solicit_pedidos
  foreign key (pedido_id) references pedidos (id);
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 23 where ver_build = 22;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

