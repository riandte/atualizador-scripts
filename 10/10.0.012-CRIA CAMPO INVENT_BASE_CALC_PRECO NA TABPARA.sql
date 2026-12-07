{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 11
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'INVENT_BASE_CALC_PRECO'}
  alter table tabparam add invent_base_calc_preco integer;
{$endif}

{$ifnexists index idx_contasreceber_dataemissao}
create index idx_contasreceber_dataemissao on contasreceber (data_emissao);
{$endif}

{$ifnexists index idx_produtos_nestoqatual}
create index idx_produtos_nestoqatual on produtos (nestoqatual);
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 12 where ver_build = 11;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

