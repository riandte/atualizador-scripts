{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 26
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'ITEMSPEDIDO' AND RDB$FIELD_NAME = 'NUM_PED_CPR'}
  alter table itemspedido add num_ped_cpr varchar(15);
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'ITEMSPEDIDO' AND RDB$FIELD_NAME = 'NUM_IT_PED_CPR'}
  alter table itemspedido add num_it_ped_cpr integer;
{$endif}

{$ifnexists generator gen_tmp_inventarios_items_id}
create generator gen_tmp_inventarios_items_id;
{$endif}

set term ^ ;
create or alter trigger tg_tmp_inventarios_items_bi1 for tbl_tmp_inventarios_items
active before insert position 0
as
begin
  if (new.id is null) then
    new.id = gen_id(gen_tmp_inventarios_items_id,1);
end
^
set term ; ^

grant all on tbl_tmp_inventarios_items to sysdba;
grant all on tbl_tmp_inventarios_items to shopcash;
grant usage on sequence gen_tmp_inventarios_items_id to sysdba;
grant usage on sequence gen_tmp_inventarios_items_id to shopcash;

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 27 where ver_build = 26;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

