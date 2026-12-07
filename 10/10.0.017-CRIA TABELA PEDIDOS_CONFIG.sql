{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 10 AND ver_minor = 0 AND ver_build = 16
}
set sql dialect 3;

{$ifnexists table pedidos_config}
create table pedidos_config (
    acodemp             char(2) not null,
    imagem_rodape_dav   blob sub_type 0 segment size 80,
    imagem_rodape_pv    blob sub_type 0 segment size 80,
    imagem_rodape_orca  blob sub_type 0 segment size 80
);
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'PEDIDOS_CONFIG' and RDB$CONSTRAINT_NAME = 'PK_PEDIDOS_CONFIG'}
  alter table pedidos_config add constraint pk_pedidos_config primary key (acodemp);
{$endif}

{$ifnexists
  select *
  from RDB$RELATION_CONSTRAINTS
  where RDB$RELATION_NAME = 'PEDIDOS_CONFIG' and RDB$CONSTRAINT_NAME = 'FK_PEDIDOS_CONFIG_CADEMP'}
alter table pedidos_config add constraint fk_pedidos_config_cademp foreign key (acodemp) references cademp (acodemp);
{$endif}

grant all on pedidos_config to sysdba;
grant all on pedidos_config to shopcash;

commit work;

  update tabparam set ver_major = 10, ver_minor = 0, ver_build = 17 where ver_build = 16;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

