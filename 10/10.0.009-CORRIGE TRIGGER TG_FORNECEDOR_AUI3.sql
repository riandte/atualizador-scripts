{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 8
}

SET TERM ^ ;

CREATE OR ALTER trigger tg_fornecedor_aiu3 for fornecedor
active after insert or update position 3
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
    if (new.aemail <> '' and new.aemail is not null and new.acgc is not null) then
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
end^

SET TERM ; ^


  ALTER TABLE TBL_COTACAO_FORN ALTER COLUMN QTDE_DISPONIVEL TYPE NUMERIC(15,3);

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'CHK_COTACAO_FORN_QTD_DISP'}
    ALTER TABLE TBL_COTACAO_FORN DROP CONSTRAINT CHK_COTACAO_FORN_QTD_DISP;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'CHK_COTACAO_FORN_QTD_DISP'}
    ALTER TABLE TBL_COTACAO_FORN ADD CONSTRAINT CHK_COTACAO_FORN_QTD_DISP CHECK (QTDE_DISPONIVEL IS NULL OR QTDE_DISPONIVEL >= 0);
  {$endif}

  ALTER TABLE TBL_COTACAO_FORN ALTER COLUMN VR_UNIT TYPE NUMERIC(18,4);

  {$ifexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'CHK_COTACAO_FORN_VR_UNIT'}
    ALTER TABLE TBL_COTACAO_FORN DROP CONSTRAINT CHK_COTACAO_FORN_VR_UNIT;
  {$endif}

  {$ifnexists
    select *
    from RDB$RELATION_CONSTRAINTS
    where RDB$RELATION_NAME = 'TBL_COTACAO_FORN' and RDB$CONSTRAINT_NAME = 'CHK_COTACAO_FORN_VR_UNIT'}
    ALTER TABLE TBL_COTACAO_FORN ADD CONSTRAINT CHK_COTACAO_FORN_VR_UNIT CHECK (VR_UNIT IS NULL OR VR_UNIT >= 0);
  {$endif}

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 9 where ver_build = 8;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

