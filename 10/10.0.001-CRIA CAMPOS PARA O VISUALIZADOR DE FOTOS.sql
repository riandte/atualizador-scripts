{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 0
}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'END_POINT_SERVIDOR_FOTOS'}
  alter table tabparam add end_point_servidor_fotos varchar(150);
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'USER_NAME_SERVIDOR_FOTOS'}
  alter table tabparam add user_name_servidor_fotos varchar(120);
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'PASSWORD_SERVIDOR_FOTOS'}
  alter table tabparam add password_servidor_fotos varchar(64);
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'COD_IDENT_SERVIDOR_FOTOS'}
  alter table tabparam add cod_ident_servidor_fotos integer default 1;
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'TABPARAM' AND RDB$FIELD_NAME = 'COD_IDENT_SERVIDOR_FOTOS'}
COMMENT ON COLUMN TABPARAM.COD_IDENT_SERVIDOR_FOTOS IS 
'Valor inteiro esperado: 0, 1 ou 2

0. SKU (Codigo do produto)
1. PART_NUMBER (Referencia)
2. GTIN14 (Codigo de barras)';
{$endif}

{$ifnexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PRODUTOS' AND RDB$FIELD_NAME = 'PRODUCT_ID'}
  alter table produtos add product_id varchar(36);
{$endif}

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 1 where ver_build = 0;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

