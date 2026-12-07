{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 11 and ver_minor = 1 and ver_build = 3
}
  alter domain fin_nfe drop constraint;
  alter domain fin_nfe add constraint check (value in ('1','2','3','4','5','6'));

  {$ifnexists domain cod_ncm}
  create domain cod_ncm as varchar(10) character set none collate none;
  {$endif}

{$ifnexists domain TIPO_ALIQ_IBS_CBS}
  create domain tipo_aliq_ibs_cbs as char(2) character set iso8859_1 not null collate pt_br;

comment on domain tipo_aliq_ibs_cbs is
'00 - Sem Al�quota
01 - Padr�o
02 - Fixa
03 - Uniforme Nacional
04 - Uniforme Setorial';
{$endif}

{$ifnexists table TBL_CST_IBS_CBS}
  create table tbl_cst_ibs_cbs (
    codigo varchar(3) character set iso8859_1 collate pt_br,
    descricao varchar(60) character set iso8859_1 collate pt_br,
    finalidade varchar(100) character set iso8859_1 collate pt_br,
    constraint pk_cst_ibs_cbs primary key (codigo)
  );
{$endif}

create or alter view cst_ibs_cbs (
  codigo,
  descricao,
  finalidade
)
as
select codigo, descricao, finalidade
from tbl_cst_ibs_cbs;

update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('000', 'Tributa��o integral', 'Tributa��o geral com al�quota integral') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('010', 'Al�quotas uniformes � FGTS', 'Opera��es financeiras relacionadas ao FGTS') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('011', 'Al�quotas uniformes', 'Regimes espec�ficos e opera��es com al�quotas uniformes') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('200', 'Al�quota reduzida', 'Redu��es entre 30% e 100%') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('210', 'Redutor de base de c�lculo', 'Opera��es com bens im�veis e ajustes sociais') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('220', 'Al�quota fixa', 'Incid�ncia sobre receita mensal com im�veis') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('221', 'Al�quota fixa proporcional', 'C�lculo proporcional ao valor da opera��o') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('400', 'Isen��o', 'Transporte p�blico coletivo') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('410', 'Imunidade e n�o incid�ncia', 'Bens e servi�os com imunidade tribut�ria') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('510', 'Diferimento', 'Insumos agropecu�rios e energia el�trica') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('550', 'Suspens�o', 'Opera��es com tributa��o suspensa') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('620', 'Monof�sica', 'Combust�veis') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('800', 'Transfer�ncia de cr�dito', 'Cr�ditos em cooperativas') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('810', 'Ajustes', 'Cr�ditos presumidos da Zona Franca de Manaus') matching (codigo);
update or insert into cst_ibs_cbs (codigo, descricao, finalidade) values ('820', 'Regime espec�fico', 'Documentos com regimes especiais') matching (codigo);

commit work;

{$ifnexists table TBL_CLASS_TRIB_IBS_CBS}
  create table tbl_class_trib_ibs_cbs (
    codigo varchar(6) character set iso8859_1 collate pt_br,
    cst varchar(3) character set iso8859_1 collate pt_br,
    descricao varchar(120) character set iso8859_1 collate pt_br,
    descricao_completa blob sub_type 1 character set iso8859_1 collate pt_br,
    perc_red_ibs percentual,
    perc_red_cbs percentual,
    ind_trib_regular bool_str,
    ind_cred_pres bool_str,
    ind_estorno_cred bool_str,
    tipo_aliq tipo_aliq_ibs_cbs,
    anexo varchar(20),
    ind_NFe bool_str,
    ind_NFCe bool_str,
    ind_CTe bool_str,
    ind_CTeOS bool_str,
    ind_BPe bool_str,
    ind_NF3e bool_str,
    ind_NFCom bool_str,
    ind_NFSE bool_str,
    ind_BPeTM bool_str,
    ind_BPeTA bool_str,
    ind_NFAg bool_str,
    ind_NFSVIA bool_str,
    ind_NFABI bool_str,
    ind_NFGas bool_str,
    ind_DERE bool_str,

    constraint pk_class_trib_ibs_cbs primary key (codigo),
    constraint fk_class_trib_ibs_cbs_cst_ibs_cbs foreign key (cst) references tbl_cst_ibs_cbs (codigo)
  );
{$endif}

create or alter view class_trib_ibs_cbs(
  codigo,
  descricao,
  descricao_completa,
  perc_red_ibs,
  perc_red_cbs,
  ind_trib_regular,
  ind_cred_pres,
  ind_estorno_cred,
  tipo_aliq,
  anexo,
  ind_NFe,
  ind_NFCe,
  ind_CTe,
  ind_CTeOS,
  ind_BPe,
  ind_NF3e,
  ind_NFCom,
  ind_NFSE,
  ind_BPeTM,
  ind_BPeTA,
  ind_NFAg,
  ind_NFSVIA,
  ind_NFABI,
  ind_NFGas,
  ind_DERE
)
as
select codigo, descricao, descricao_completa, perc_red_ibs, perc_red_cbs,
  ind_trib_regular, ind_cred_pres, ind_estorno_cred,
  tipo_aliq, anexo, ind_NFe, ind_NFCe, ind_CTe, ind_CTeOS, ind_BPe, ind_NF3e,
  ind_NFCom, ind_NFSE, ind_BPeTM, ind_BPeTA, ind_NFAg, ind_NFSVIA, ind_NFABI,
  ind_NFGas, ind_DERE
from tbl_class_trib_ibs_cbs;

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'NOTAS' and RDB$FIELD_NAME = 'VR_BASE_IS'}
  alter table notas
    add vr_base_is money,
    add vr_is money,
    add vr_base_ibs_cbs money,
    add vr_ibs_uf money,
    add vr_ibs_mun money,
    add vr_cbs money,
    add vr_nf_tot money;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'NOTAS_ITEMS' and RDB$FIELD_NAME = 'CST_IS'}
  alter table notas_items
    add cst_is char(3) character set iso8859_1 collate pt_br,
    add class_trib_is varchar(6) character set iso8859_1 collate pt_br,
    add vr_base_is money,
    add perc_is percentual,
    add vr_is money,
    add cst_ibs_cbs varchar(3) character set iso8859_1 collate pt_br,
    add class_trib_ibs_cbs varchar(6) character set iso8859_1 collate pt_br,
    add vr_base_ibs_cbs money,
    add perc_ibs_uf percentual,
    add vr_ibs_uf money,
    add perc_ibs_mun percentual,
    add vr_ibs_mun money,
    add perc_cbs percentual,
    add vr_cbs money,
    add ind_doacao bool_str;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABELA_NCM' and RDB$FIELD_NAME = 'CST_IBS_CBS'}
  alter table tabela_ncm
    add cst_ibs_cbs varchar(3) character set iso8859_1 collate pt_br,
    add class_trib_ibs_cbs varchar(6) character set iso8859_1 collate pt_br,
    add constraint fk_tabela_ncm_cst_ibs foreign key (cst_ibs_cbs) references tbl_cst_ibs_cbs (codigo) on delete set null,
    add constraint fk_tabela_ncm_class_trib_cst_ibs foreign key (class_trib_ibs_cbs) references tbl_class_trib_ibs_cbs (codigo) on delete set null;
{$endif}

{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TIPOS_NOTA' and RDB$FIELD_NAME = 'CST_IBS_CBS'}
  alter table tipos_nota
    add cst_ibs_cbs varchar(3) character set iso8859_1 collate pt_br,
    add class_trib_ibs_cbs varchar(6) character set iso8859_1 collate pt_br,
    add prioridade bool_str,
    add cod_cred_pres varchar(2),
    add atualizar bool_str,
    add emergencia_nacional bool_str,
    add desc_mod_operacao varchar(100);
{$endif}

--{$ifnexists
--  select *
--  from RDB$RELATION_CONSTRAINTS
--  where RDB$RELATION_NAME = 'TIPOS_NOTA' and RDB$CONSTRAINT_NAME = 'FK_TIPOS_NOTA_CODIGO'}
--  alter table tipos_nota add constraint fk_tipos_nota_codigo foreign key (class_trib_ibs_cbs) references tbl_class_trib_ibs_cbs(codigo);
--{$endif}

commit work;

update tipos_nota set cst_ibs_cbs = '000', class_trib_ibs_cbs = '000001' where atipo = '01'; --venda
update tipos_nota set cst_ibs_cbs = '000', class_trib_ibs_cbs = '000001' where atipo = '03'; --devolu��o
update tipos_nota set cst_ibs_cbs = '410', class_trib_ibs_cbs = '410002' where atipo = '05'; --transfer�ncia
--update tipos_nota set cst_ibs_cbs = '410', class_trib_ibscbs = '410002' where atipo = '05'; --transfer�ncia


{$ifnexists
  select RDB$FIELD_NAME
  from RDB$RELATION_FIELDS
  where RDB$RELATION_NAME = 'TABPARAM' and RDB$FIELD_NAME = 'ALIQ_BASE_IBS_UF'}
  alter table tabparam
    add aliq_base_ibs_uf percentual default 0.1,
    add aliq_base_ibs_mun percentual default 0.0,
    add aliq_base_cbs percentual default 0.9;
{$endif}

{$ifnexists generator GEN_TABELA_NCM_ANEXOS_ID}
  create generator GEN_TABELA_NCM_ANEXOS_ID;
{$endif}

{$ifnexists table TBL_TABELA_NCM_ANEXOS}
  create table tbl_tabela_ncm_anexos (
    id int not null constraint pk_tabela_ncm_anexos primary key,
    cod_ncm cod_ncm not null constraint fk_tabela_ncm_anexos_tabela_ncm references tabela_ncm (codigo),
    descricao varchar(100) character set iso8859_1 collate pt_br,
    anexo varchar(10) character set iso8859_1 collate pt_br,
    cst_ibs_cbs char(3) character set iso8859_1 collate pt_br,
    class_trib_ibs_cbs varchar(6) character set iso8859_1 collate pt_br,
    constraint uq_tabela_ncm_anexos unique (cod_ncm, anexo)
  );
{$endif}

set term ^;

create or alter trigger tbl_tabela_ncm_anexos_bi for tbl_tabela_ncm_anexos
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_tabela_ncm_anexos_id,1);
end
^

set term ;^

create or alter view tabela_ncm_anexos (
  id,
  cod_ncm,
  descricao,
  anexo,
  cst_ibs_cbs,
  class_trib_ibs_cbs
) as
select id, cod_ncm, descricao, anexo, cst_ibs_cbs, class_trib_ibs_cbs
from tbl_tabela_ncm_anexos;

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'COD_BANCO_PADRAO'}
alter table tabparam
  add cod_banco_padrao varchar(4) constraint fk_tabparam_bancos references bancos (acodbanco) on delete set null,
  add categoria_id_compras int constraint fk_tabparam_categorias_cpr references categoria (acodcategoria) on delete set null on update cascade;
{$endif}

grant select, delete, insert, update on tbl_cst_ibs_cbs to shopcash;
grant select, delete, insert, update on tbl_class_trib_ibs_cbs to shopcash;
grant select, delete, insert, update on cst_ibs_cbs to shopcash;
grant select, delete, insert, update on class_trib_ibs_cbs to shopcash;
grant select, delete, insert, update on tbl_tabela_ncm_anexos to shopcash;
grant select, delete, insert, update on tabela_ncm_anexos to shopcash;

grant usage on generator gen_tabela_ncm_anexos_id to shopcash;

  update tabparam set ver_major = 12, ver_minor = 0, ver_build = 0 where ver_major = 11 and ver_minor = 1 and ver_build = 3;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}
