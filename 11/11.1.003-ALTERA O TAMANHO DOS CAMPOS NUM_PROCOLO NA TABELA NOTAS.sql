{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 1 AND ver_build = 2
}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'NOTAS' AND RDB$FIELD_NAME = 'NUM_PROTOCOLO'}
  alter table notas alter num_protocolo type varchar(17);
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'NOTAS' AND RDB$FIELD_NAME = 'NUM_PROTOCOLO_CANC'}
  alter table notas alter num_protocolo_canc type varchar(17);
{$endif}

{$ifexists domain crt_nsu}
  alter domain crt_nsu type varchar(40);
{$endif}

{$ifexists domain crt_num_autz}
  alter domain crt_num_autz type varchar(15);
{$endif}

{$ifexists domain crt_nome_adm}
  alter domain crt_nome_adm type varchar(20);
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'NOTAS_PGTOS' AND RDB$FIELD_NAME = 'NSU'}
  alter table notas_pgtos alter nsu type varchar(40);
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PEDIDOS_PGTOS' AND RDB$FIELD_NAME = 'NSU'}
  alter table pedidos_pgtos alter nsu type varchar(40);
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'NOTAS_PGTOS' AND RDB$FIELD_NAME = 'NUM_AUT'}
  alter table notas_pgtos alter num_aut type varchar(15);
{$endif}

{$ifexists
  SELECT RDB$FIELD_NAME
  FROM RDB$RELATION_FIELDS
  WHERE RDB$RELATION_NAME = 'PEDIDOS_PGTOS' AND RDB$FIELD_NAME = 'NUM_AUT'}
  alter table pedidos_pgtos alter num_aut type varchar(15);
{$endif}

  update tabparam set ver_major = 11, ver_minor = 1, ver_build = 3 where ver_major = 11 and ver_minor = 1 and ver_build = 2;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}


