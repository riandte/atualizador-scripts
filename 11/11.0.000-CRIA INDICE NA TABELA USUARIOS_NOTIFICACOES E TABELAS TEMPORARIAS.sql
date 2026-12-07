{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 28
}
{$ifnexists index IDX_USUARIOS_NOTIFICACOES}
create index idx_usuarios_notificacoes on usuarios_notificacoes (nome_notif, lido);
{$endif}

{$ifnexists table TBL_TMP_PROD_SEM_SAIDA}
create global temporary table tbl_tmp_prod_sem_saida (
  acodproduto cod_prod primary key,
  dt_ult_pedido timestamp,
  dt_ult_venda timestamp,
  dt_ult_compra timestamp
);
{$endif}

{$ifnexists index IDX_PROD_SEM_SAIDA_ULT_VDA}
create index idx_prod_sem_saida_ult_vda on tbl_tmp_prod_sem_saida (dt_ult_venda);
{$endif}

{$ifnexists index IDX_PROD_SEM_SAIDA_ULT_PED}
create index idx_prod_sem_saida_ult_ped on tbl_tmp_prod_sem_saida (dt_ult_pedido);
{$endif}

grant select, delete, insert, update on tbl_tmp_prod_sem_saida to shopcash;

{$ifnexists table tbl_tmp_resumo_vendas}
create global temporary table tbl_tmp_resumo_vendas (
  id int not null primary key,
  dt_venda date,
  hr_venda time,
  cod_cliente int,
  nome_cliente varchar(60),
  tipo_pessoa char(1),
  sexo char(1),
  cpf_cnpj varchar(14),
  uf_destino char(2),
  nome_municipio varchar(72),
  modelo_doc_fiscal char(2),
  num_doc_fiscal varchar(9),
  pedido_id int,
  tipo_pedido char(1),
  num_pedido int,
  cod_vendedor int,
  nome_vendedor varchar(60),
  cod_corretor int,
  nome_corretor varchar(60),
  forma_pgto varchar(100),
  prazo_pgto varchar(100),
  qtde_items int,
  ticket_medio moeda,
  vr_desc moeda,
  vr_liq moeda
);
{$endif}

{$ifnexists index idx_resumo_vendas_cliente}
create index idx_resumo_vendas_cliente on tbl_tmp_resumo_vendas (cod_cliente);
{$endif}
{$ifnexists index idx_resumo_vendas_vendedor}
create index idx_resumo_vendas_vendedor on tbl_tmp_resumo_vendas (cod_vendedor);
{$endif}
{$ifnexists index idx_resumo_vendas_corretor}
create index idx_resumo_vendas_corretor on tbl_tmp_resumo_vendas (cod_corretor);
{$endif}
{$ifnexists index idx_resumo_vendas_pedido }
create index idx_resumo_vendas_pedido on tbl_tmp_resumo_vendas (pedido_id);
{$endif}

grant select, delete, insert, update on tbl_tmp_resumo_vendas to shopcash;

commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 0 where ver_build = 28;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}


