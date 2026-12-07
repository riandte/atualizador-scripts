{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 0 AND ver_build = 6
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PRODUTOS_UNIDADES' AND RDB$FIELD_NAME = 'QTDE_MULTIPLO'}
  alter table produtos_unidades add qtde_multiplo quant_estoq default 1 not null;
  update produtos_unidades set qtde_multiplo = 1 where qtde_multiplo is null;
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'CLIENTE' AND RDB$FIELD_NAME = 'ID_ADQUIRENTE_EQUALS'}
alter table cliente add id_adquirente_equals integer;
{$endif}
  
{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TBL_CARTOES_BANDEIRAS' AND RDB$FIELD_NAME = 'ID_EQUALS'}
alter table tbl_cartoes_bandeiras add id_equals integer;
{$endif}
  
{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TBL_RECBTO_ELETR' AND RDB$FIELD_NAME = 'ENVIADO_EQUALS'}
alter table tbl_recbto_eletr add enviado_equals bool_str;
{$endif}

CREATE OR ALTER VIEW CARTOES_BANDEIRAS (
    ID,
    CODIGO,
    DESCRICAO,
    CODIGO_BANDEIRA,
    ID_EQUALS,
    HABILITADO)
AS
select
  id, codigo, descricao, codigo_bandeira, id_equals, habilitado
from tbl_cartoes_bandeiras;

CREATE OR ALTER VIEW RECBTO_ELETR (
    ID,
    DH_LANC,
    DH_TRANSACAO,
    NUM_AUT,
    ADM_ID,
    TIPO,
    NSU,
    BANDEIRA_ID,
    VR_VENDA,
    PERC_TAXA_ADM,
    PERC_TAXA_ANTECIP,
    VR_LIQ,
    NUM_PARCELAS,
    TIPO_PARCELAMENTO,
    STATUS,
    NOTA_ID,
    PEDIDO_ID,
    CLIENTE_ID,
    CAIXA_ID,
    SESSAO_ID,
    ENVIADO_EQUALS)
AS
select
  id, dh_lanc, dh_transacao, num_aut, adm_id, tipo, nsu, bandeira_id, vr_venda, perc_taxa_adm,
  perc_taxa_antecip, vr_liq, num_parcelas, tipo_parcelamento, status, nota_id, pedido_id,
  cliente_id, caixa_id, sessao_id, enviado_equals
from tbl_recbto_eletr;


commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 7 where ver_build = 6;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

