{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 13
}

SET SQL DIALECT 3;

{$ifexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'TBL_SOLICITACOES_COMPRAS' and RDB$CONSTRAINT_NAME = 'FK_SOLICIT_COMPRAS_COTACAO'}
  alter table tbl_solicitacoes_compras drop constraint fk_solicit_compras_cotacao;
{$endif}

/* view: solicitacoes_compras */
create or alter view solicitacoes_compras(
    id,
    codigo,
    descricao,
    dh_criacao,
    dh_necessidade,
    dh_limite,
    nome_solicitador,
    tipo,
    origem,
    status,
    status_aprov,
    observacoes,
    codigo_produto,
    referencia_produto,
    cod_barras_produto,
    descricao_produto,
    unidade_produto,
    qtde,
    detalhes_produto,
    pedido_id,
    pedido_compra_id,
    usuario_id,
    acodempresa,
    attachment_id)
as
select id, codigo, descricao, dh_criacao, dh_necessidade, dh_limite, nome_solicitador, tipo,
  origem, status, status_aprov, observacoes, codigo_produto, referencia_produto,
  cod_barras_produto, descricao_produto, unidade_produto, qtde, detalhes_produto,
  pedido_id, pedido_compra_id, usuario_id, acodempresa, attachment_id
from tbl_solicitacoes_compras;

{$ifexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_SOLICITACOES_COMPRAS' and rdb$field_name = 'COTACAO_ITEM_ID'}
  alter table tbl_solicitacoes_compras drop cotacao_item_id;
{$endif}

{$ifexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_MOTIVOS_DEVOLUCOES' and rdb$field_name = 'CANCELA_SOLICIT_COMPRA'}
/* view: motivos_devolucoes */
  create or alter view motivos_devolucoes(
      id,
      codigo,
      descricao,
      tipo_nota_id,
      emite_nfe,
      cfop_dentro_trib,
      cfop_dentro_subst,
      cfop_fora_trib,
      cfop_fora_subst,
      setor_id,
      gera_credito,
      exige_rma,
      estorna_comissao,
      cancela_solicit_compra,
      acodempresa)
  as
  select
    id, codigo, descricao, tipo_nota_id, emite_nfe, cfop_dentro_trib, cfop_dentro_subst,
    cfop_fora_trib, cfop_fora_subst, setor_id, gera_credito, exige_rma, estorna_comissao,
    cancela_solicit_compra, acodempresa
  from tbl_motivos_devolucoes;
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 14 where ver_build = 13;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

