{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 0 AND ver_build = 5
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TBL_EMPRESAS_END_REMOTO' AND RDB$FIELD_NAME = 'API_VERSION'}
alter table tbl_empresas_end_remoto add api_version varchar(10);

CREATE OR ALTER VIEW EMPRESAS_END_REMOTO(
    ID,
    NOME,
    END_POINT,
    USUARIO,
    SENHA,
    INATIVO,
    API_VERSION)
AS
select id, nome, end_point, usuario, senha, inativo, api_version
from tbl_empresas_end_remoto;
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'DULT_ATLZ_MED_VDA'}
alter table tabparam add dult_atlz_med_vda data_hora;
{$endif}

SET TERM ^ ;

CREATE OR ALTER procedure SP_GET_AUDITORIA_ESTOQUE (
    COD_PRODUTO varchar(14),
    COD_EMPRESA varchar(2),
    DT_INI timestamp,
    DT_FIN timestamp)
returns (
    ACODPRODUTO varchar(14),
    ACODEMPRESA varchar(2),
    SETOR_ID integer,
    DIMPLANTACAO timestamp,
    QUANT_INI numeric(15,3),
    QUANT_ENT numeric(15,3),
    QUANT_SAI numeric(15,3),
    QUANT_FIN numeric(15,3),
    AOBSERVACAO varchar(100),
    DOCUMENTO varchar(10),
    AG_MARC_PRECO char(1),
    PARTICIPANTE varchar(80),
    NUM_PEDIDO varchar(14),
    CFOP varchar(4),
    USUARIO_ID integer)
as
declare variable ID_INI integer;
begin
  acodproduto = :cod_produto;
  acodempresa = :cod_empresa;

  for select s.id, coalesce(max(m.icontador), 0)
  from setores_emp s left join movestoq m on (s.id = m.setor_id and atipomov = 'I' and
      m.acodproduto = :acodproduto and
      m.acodempresa = :acodempresa)
--  where s.id in (select setor_id from movestoq where acodproduto = :acodproduto and ((atipomov = 'I' and nqtdemov <> 0) or (atipomov <> 'I')) )
  group by 1
  order by 1
  into :setor_id, :id_ini
  do begin
    quant_ini = 0;

    select coalesce(sum(m.nqtdemov), 0)
    from movestoq m
    where
        m.acodproduto = :acodproduto and
        m.acodempresa = :acodempresa and
        m.setor_id = :setor_id and
        m.icontador >= :id_ini and
        m.dimplantacao < :dt_ini
    into :quant_ini;

    for select m.dimplantacao,
      case when atipomov in ('E', 'I') then m.nqtdemov else 0 end,
      case when atipomov = 'S' then -m.nqtdemov else 0 end,
      m.aobservacao,
      n.documento,
      n.ag_marc_preco,
      lpad(coalesce(coalesce(n.acodcliente, n.acodfornecedor), ''), 5, 0)||'-'|| n.anomecliente,
      case ped.tipo
        when 'V' then 'DAV'||''|| lpad(ped.numero, 10, 0)
        when 'P' then 'PV'||''|| LPAD(ped.numero, 10, 0)
        when 'S' then 'OS'||''|| LPAD(ped.numero, 10, 0)
        when 'O' then 'ORC'||''|| LPAD(ped.numero, 10, 0)
      end num_pedido, n.cfop, m.acodusuario
    from movestoq m
      left join notas n on (m.anumnota = n.id)
      left join pedidos ped on (n.pedido_id = ped.id)
    where
      m.dimplantacao between :dt_ini and :dt_fin and
      m.acodproduto = :acodproduto and
      m.acodempresa = :acodempresa and
      m.setor_id = :setor_id
    order by m.dimplantacao, m.icontador
    into :dimplantacao, :quant_ent, :quant_sai, :aobservacao, :documento, :ag_marc_preco, :participante, :num_pedido, :cfop, :usuario_id
    do
    begin
      quant_fin = quant_ini + quant_ent - quant_sai;
      suspend;
      quant_ini = quant_fin;
    end
  end
end^

SET TERM ; ^

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'APP_CONFIG'}
alter table tabparam add app_config memo default '';
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TBL_COTACAO_FORN' AND RDB$FIELD_NAME = 'OBSERVACAO'}
alter table tbl_cotacao_forn alter column observacao type varchar(120);
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'FERIADOS' AND RDB$FIELD_NAME = 'PESO_DIA'}
alter table feriados add peso_dia numeric(15,2) default 0 not null; -- esse campo deve aceitar valores entre 0 e 1
update feriados set peso_dia = 0;
{$endif}

commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 6 where ver_build = 5;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

