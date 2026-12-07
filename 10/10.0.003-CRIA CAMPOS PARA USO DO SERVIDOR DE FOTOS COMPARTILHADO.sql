{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 2
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PRODUTOS' AND RDB$FIELD_NAME = 'ACODPRODUTO_MATRIZ'}
  alter table produtos add acodproduto_matriz cod_prod;
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PRODUTOS' AND RDB$FIELD_NAME = 'ACODPRODUTO_MATRIZ'}
COMMENT ON COLUMN PRODUTOS.ACODPRODUTO_MATRIZ IS 
'Código correspondente ao mesmo produto no banco de dados de fotos (Loja Matriz)';
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'USA_SERVIDOR_FOTOS_COMPART'}
  {$ifexists domain bool_str}
    alter table tabparam add usa_servidor_fotos_compart bool_str default 'F';
  {$else}
    alter table tabparam add usa_servidor_fotos_compart boolean default 'F';
  {$endif}
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 3 where ver_build = 2;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

