{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 2 and ver_build = 2
}

/* ============================================================ */
/* 1. ADIÇÃO DAS COLUNAS EM TBL_CARTOES_PARCELAS                */
/* ============================================================ */

{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'TBL_CARTOES_PARCELAS' and rdb$field_name = 'METODO_CALCULO_PARCELAS'}
alter table tbl_cartoes_parcelas add metodo_calculo_parcelas smallint default 0 not null
  constraint ck_cartoes_parcelas_metodo
  check (metodo_calculo_parcelas in (0, 1, 2));
{$endif}

comment on column tbl_cartoes_parcelas.metodo_calculo_parcelas is
'0 = Taxa sobre o total da venda; 1 = Taxa sobre cada parcela; 2 = Rateio separado do bruto e da taxa, truncados com residuos na primeira (credito parcelado pela loja, sem antecipacao).';

{$ifnexists
  select rdb$field_name from rdb$relation_fields
  where rdb$relation_name = 'TBL_CARTOES_PARCELAS' and rdb$field_name = 'DIVISAO_PARCELAS'}
alter table tbl_cartoes_parcelas add divisao_parcelas smallint default 0 not null
  constraint ck_cp_divisao_parcelas check (divisao_parcelas in (0, 1));
{$endif}

comment on column tbl_cartoes_parcelas.divisao_parcelas is
'0 = Arredondar divisao (meio centavo para cima); 1 = Truncar divisao.';

{$ifnexists
  select rdb$field_name from rdb$relation_fields
  where rdb$relation_name = 'TBL_CARTOES_PARCELAS' and rdb$field_name = 'DESTINO_RESIDUO'}
alter table tbl_cartoes_parcelas add destino_residuo smallint default 0 not null
  constraint ck_cp_destino_residuo check (destino_residuo in (0, 1));
{$endif}

comment on column tbl_cartoes_parcelas.destino_residuo is
'0 = Primeira parcela; 1 = Ultima parcela.';

{$ifnexists
  select rdb$field_name from rdb$relation_fields
  where rdb$relation_name = 'TBL_CARTOES_PARCELAS' and rdb$field_name = 'REGRA_VENCIMENTOS'}
alter table tbl_cartoes_parcelas add regra_vencimentos smallint default 0 not null;
{$endif}

/* Corrige tambem cadastros que receberam o codigo 6 para a regra Cielo. */
{$ifexists
  select rdb$constraint_name from rdb$relation_constraints
  where rdb$relation_name = 'TBL_CARTOES_PARCELAS'
    and rdb$constraint_name = 'CK_CP_REGRA_VENCIMENTOS'}
alter table tbl_cartoes_parcelas drop constraint ck_cp_regra_vencimentos;
{$endif}
commit work;
update tbl_cartoes_parcelas set regra_vencimentos = 4 where regra_vencimentos = 6;
commit work;
{$ifnexists
  select rdb$constraint_name from rdb$relation_constraints
  where rdb$relation_name = 'TBL_CARTOES_PARCELAS'
    and rdb$constraint_name = 'CK_CP_REGRA_VENCIMENTOS'}
alter table tbl_cartoes_parcelas add constraint ck_cp_regra_vencimentos
  check (regra_vencimentos in (0, 1, 2, 3, 4));
{$endif}
comment on column tbl_cartoes_parcelas.regra_vencimentos is
'0 = Mensal a partir da venda; 1 = A cada 30 dias; 2 = Primeira em 31 dias e demais a cada 30 dias; 3 = Primeira em 31 dias e demais mensais pela primeira data original, com ajuste individual para dia util; 4 = Apresentacao mensal + 31 dias (Cielo Visa/Elo).';

/* ============================================================ */
/* 2. RECRIAÇÃO DA VIEW                                         */
/* ============================================================ */

create or alter view cartoes_parcelas (
  id, codigo, descricao, adm_id, bandeira_id, dt_ini, metodo_calculo_parcelas,
  divisao_parcelas, destino_residuo, regra_vencimentos
)
as
select id, codigo, descricao, adm_id, bandeira_id, dt_ini, metodo_calculo_parcelas,
  divisao_parcelas, destino_residuo, regra_vencimentos
from tbl_cartoes_parcelas;

/* ============================================================ */
/* 3. DOMAIN CALENDARIO_BANCARIO_CARTAO                         */
/* ============================================================ */

{$ifnexists domain CALENDARIO_BANCARIO_CARTAO}
create domain calendario_bancario_cartao as char(1) default '2' check (value in ('0','1','2','T','F'));
{$endif}

commit work;

/* ============================================================ */
/* 4. MIGRAÇÃO DOS VALORES DO DOMAIN                            */
/* ============================================================ */

/* Aceita os valores antigos apenas durante a migracao. */
{$ifexists
  select rdb$field_name from rdb$fields
  where rdb$field_name = 'CALENDARIO_BANCARIO_CARTAO'
    and rdb$validation_source is not null}
alter domain calendario_bancario_cartao drop constraint;
{$endif}

{$ifexists domain CALENDARIO_BANCARIO_CARTAO}
alter domain calendario_bancario_cartao add check (value in ('0','1','2','T','F'));
{$endif}

/* Altera o tipo da coluna apenas se ela ainda não for do domain correto */
{$ifnexists
  select rdb$field_name from rdb$relation_fields
  where rdb$relation_name = 'CLIENTE'
    and rdb$field_name = 'CONSIDERA_FERIADO_FEBRABAN'
    and rdb$field_source = 'CALENDARIO_BANCARIO_CARTAO'}
alter table cliente alter considera_feriado_febraban type calendario_bancario_cartao;
{$endif}

alter table cliente alter considera_feriado_febraban set default '2';

commit;

/* Migração dos valores antigos para os novos */
update cliente set considera_feriado_febraban = '0' where considera_feriado_febraban = 'F';
update cliente set considera_feriado_febraban = '2' where considera_feriado_febraban = 'T';
update cliente set considera_feriado_febraban = '2' where considera_feriado_febraban is null and tipo_cadastro = 'A';

commit;

/* ============================================================ */
/* 5. RESTRIÇÃO FINAL DO DOMAIN                                 */
/* ============================================================ */

{$ifexists
  select rdb$field_name from rdb$fields
  where rdb$field_name = 'CALENDARIO_BANCARIO_CARTAO'
    and rdb$validation_source is not null}
alter domain calendario_bancario_cartao drop constraint;
{$endif}

{$ifexists domain CALENDARIO_BANCARIO_CARTAO}
alter domain calendario_bancario_cartao add check (value in ('0','1','2'));
{$endif}

comment on column cliente.considera_feriado_febraban is
 '0. Nenhuma data bancaria adicional; 1. Dias sem operacao bancaria (B); 2. Inclui expediente interno (B/X). Nacionais e fins de semana sempre considerados.';

/* ============================================================ */
/* 6. DOMAIN TIPO_FERIADO                                       */
/* ============================================================ */

{$ifexists
  select rdb$field_name from rdb$fields
  where rdb$field_name = 'TIPO_FERIADO'
    and rdb$validation_source is not null}
alter domain tipo_feriado drop constraint;
{$endif}

{$ifexists domain TIPO_FERIADO}
alter domain tipo_feriado add check (value in ('N','B','E','M','X'));
{$endif}

commit;

/* Apenas 31/12 anteriormente B. Nao altera feriados nacionais ou locais. */
update feriados set tipo_feriado = 'X' where tipo_feriado = 'B' and extract(month from data)=12 and extract(day from data)=31;

commit;

/* ============================================================ */
/* 7. ATUALIZA VERSAO                                           */
/* ============================================================ */

update tabparam set ver_major = 12, ver_minor = 2, ver_build = 3 where ver_major = 12 and ver_minor = 2 and ver_build = 2;

commit work;

{$else}
  Erro: Script fora de ordem
{$endif}
