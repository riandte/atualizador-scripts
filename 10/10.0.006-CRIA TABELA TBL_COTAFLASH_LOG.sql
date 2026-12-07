{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 5
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'MODELO_TELA_SOLICITACAO_COMPRA'}
  alter table tabparam add modelo_tela_solicitacao_compra smallint default 0 not null check (modelo_tela_solicitacao_compra between 0 and 1) ;
  
  comment on column tabparam.modelo_tela_solicitacao_compra is
'0. Padrão
1. Simplificada';
{$endif}

{$ifnexists generator gen_cotaflash_log_id}
create generator gen_cotaflash_log_id;
{$endif}

{$ifnexists table tbl_cotaflash_log}
create table tbl_cotaflash_log (
  id int not null constraint PK_cotaflash_log primary key,
  dh_event timestamp default current_timestamp not null,
  tablename varchar(63) not null,
  op_type char(1) not null,
  log_data varchar(2048) not null
);
{$endif}

set term ^;

create or alter trigger TG_cotaflash_log_BI0 for tbl_cotaflash_log before insert
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_cotaflash_log_id, 1);
end
^

create or alter trigger TG_produtos_AI3 for produtos after insert or update position 3
as
  declare variable json varchar(2048) character set iso8859_1;
begin
  if (not updating or (updating
    and (
      (new.acodproduto is distinct from old.acodproduto)
      or (new.adescricao is distinct from old.adescricao)
      or (new.areferencia is distinct from old.areferencia)
      or (new.acodbarras is distinct from old.acodbarras)
      or (new.aclasse is distinct from old.aclasse)
      or (new.marca_id is distinct from old.marca_id)
    ))) then
  begin
    select
      '{' ||
        '"id": "' || new.id || '"' ||
        ',"acodproduto": ' || iif(new.acodproduto is null, 'null', '"' || replace(cast(new.acodproduto as varchar(14) character set iso8859_1), '"', '\"') || '"') ||
        ',"adescricao": ' || iif(new.adescricao is null, 'null', '"' || replace(replace(cast(new.adescricao as varchar(100) character set iso8859_1), '\', '\\'), '"', '\"') || '"') ||
        ',"areferencia": ' || iif(new.areferencia is null, 'null', '"' || replace(replace(cast(new.areferencia as varchar(120) character set iso8859_1), '\', '\\'), '"', '\"') || '"') ||
        ',"acodbarras": ' || iif(new.acodbarras is null, 'null', '"' || replace(cast(new.acodbarras as varchar(14) character set iso8859_1), '"', '\"') || '"') ||
        ',"desc_classe": ' || iif(c.adescricao is null, 'null', '"' || replace(cast(c.adescricao as varchar(100) character set iso8859_1), '"', '\"') || '"') ||
        ',"desc_marca": ' || iif(m.descricao is null, 'null', '"' || replace(cast(m.descricao as varchar(100) character set iso8859_1), '"', '\"') || '"') ||
      '}'
    from produtos p
      left join classes c on (p.aclasse = c.acodclasse)
      left join marcas m on (p.marca_id = m.id)
    where p.acodproduto = new.acodproduto
    into :json;
  
    if (json is not null) then
    begin
      insert into tbl_cotaflash_log
      (dh_event, tablename, op_type, log_data)
      values
      (current_timestamp, 'PRODUTOS', iif(updating, 'U', 'I'), :json);
    end
  end
end
^

create or alter trigger TG_produtos_BD3 for produtos before delete position 3
as
  declare variable json varchar(2048) character set iso8859_1;
begin
  json = '{"acodproduto": "' || old.acodproduto || '"}';

  insert into tbl_cotaflash_log
  (dh_event, tablename, op_type, log_data)
  values
  (current_timestamp, 'PRODUTOS', 'D', :json);
end
^

create or alter trigger TG_fornecedor_AIU3 for fornecedor after insert or update position 3
as
  declare variable json varchar(2048) character set iso8859_1;
begin
  if (not updating or (updating
    and (
      (new.acodfornecedor is distinct from old.acodfornecedor)
      or (new.arazaosocial is distinct from old.arazaosocial)
      or (new.afantasia is distinct from old.afantasia)
      or (new.aemail is distinct from old.aemail)
      or (new.acgc is distinct from old.acgc)
     ))) then
  begin
    json =
     '{"acodfornecedor": ' || new.acodfornecedor || ',' ||
      '"arazaosocial": "' || coalesce(replace(cast(new.arazaosocial as varchar(100) character set iso8859_1), '"', '\"'), '') || '",' ||
      '"afantasia": "' || coalesce(replace(cast(new.afantasia as varchar(100) character set iso8859_1), '"', '\"'), '') || '",' ||
      '"aemail": "' || coalesce(replace(cast(new.aemail as varchar(100) character set iso8859_1), '"', '\"'), '') || '",' ||
      '"acgc": ' || iif(new.acgc is null, 'null', '"' || new.acgc || '"') || '}';

    insert into tbl_cotaflash_log
    (dh_event, tablename, op_type, log_data)
    values
    (current_timestamp, 'FORNECEDOR', iif(updating, 'U', 'I'), :json);
  end
end
^

create or alter trigger TG_fornecedor_BD3 for fornecedor before delete position 3
as
  declare variable json varchar(2048) character set iso8859_1;
begin
  json = '{"acodfornecedor": ' || old.acodfornecedor || ', "acgc": "' || old.acgc || '"}';

  insert into tbl_cotaflash_log
  (dh_event, tablename, op_type, log_data)
  values
  (current_timestamp, 'FORNECEDOR', 'D', :json);
end
^

CREATE OR ALTER TRIGGER TBL_COTACAO_FORN_AU0 FOR TBL_COTACAO_FORN
ACTIVE AFTER UPDATE POSITION 0
AS
begin
  if (current_user = 'COTAFLASH') then
    POST_EVENT 'ITEM_PRICE_CHANGED';
end
^

SET TERM ; ^
{$ifnexists
  SELECT *
  FROM sec$users U
  WHERE U.sec$user_name = 'COTAFLASH'}
  CREATE OR ALTER USER COTAFLASH PASSWORD '2j736MN9MLc1' FIRSTNAME 'Cotaflash' ACTIVE;
{$endif}

GRANT SELECT, INSERT, UPDATE ON FORNECEDOR TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON PRODUTOS TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON COTACAO TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON COTACAO_ITENS TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON COTACAO_FORN TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON TBL_COTACAO TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON TBL_COTACAO_ITENS TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE ON TBL_COTACAO_FORN TO COTAFLASH;
GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES ON TBL_COTAFLASH_LOG TO COTAFLASH;
GRANT USAGE ON SEQUENCE GEN_TBL_COTACAO_ID TO COTAFLASH;
GRANT USAGE ON SEQUENCE GEN_TBL_COTACAO_ITENS_ID TO COTAFLASH;
GRANT USAGE ON SEQUENCE GEN_TBL_COTACAO_FORN_ID TO COTAFLASH;

GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES ON TBL_COTAFLASH_LOG TO SHOPCASH;
GRANT USAGE ON SEQUENCE GEN_COTAFLASH_LOG_ID TO SHOPCASH;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 6 where ver_build = 5;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}


