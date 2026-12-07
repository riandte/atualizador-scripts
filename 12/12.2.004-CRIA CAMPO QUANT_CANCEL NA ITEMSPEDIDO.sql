{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 2 and ver_build = 3
}

/* ============================================================ */
/* 1. ITEMSPEDIDO.QUANT_CANCEL                                  */
/* ============================================================ */
/* Quantidade do item cancelada (cancelamento parcial ou total do saldo do pedido de compra). */
/* Saldo do item = qtde - quant_atend - quant_cancel. O pedido so e baixado quando o saldo de todos os itens e zero. */
{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'ITEMSPEDIDO' and rdb$field_name = 'QUANT_CANCEL'}
alter table itemspedido add quant_cancel quant_estoq;
{$endif}

comment on column itemspedido.quant_cancel is
'Quantidade cancelada do item (pedido de compra: saldo que o fornecedor nao vai entregar). Saldo = qtde - quant_atend - quant_cancel.';

/* ============================================================ */
/* 2. ATUALIZA VERSAO                                           */
/* ============================================================ */

update tabparam set ver_major = 12, ver_minor = 2, ver_build = 4 where ver_major = 12 and ver_minor = 2 and ver_build = 3;

commit work;

{$else}
  Erro: Script fora de ordem
{$endif}
