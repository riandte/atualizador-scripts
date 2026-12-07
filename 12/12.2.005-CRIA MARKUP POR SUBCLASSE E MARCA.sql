{$ifexists
  select ver_minor
  from tabparam
  where ver_major = 12 and ver_minor = 2 and ver_build = 4
}

/* ============================================================ */
/* 1. SUBCLASSES: markup padrao (percentual sobre o custo)      */
/* ============================================================ */
/* Nulo = subclasse sem regra de markup. */
{$ifnexists
  select rdb$field_name
  from rdb$relation_fields
  where rdb$relation_name = 'SUBCLASSES' and rdb$field_name = 'MARKUP_VAREJO'}
alter table subclasses
  add markup_varejo double precision,
  add markup_a double precision,
  add markup_b double precision,
  add markup_atacado double precision;
{$endif}

comment on column subclasses.markup_varejo is 'Markup padrao (%) sobre o custo para o preco de varejo. Nulo = sem regra.';
comment on column subclasses.markup_a is 'Markup padrao (%) sobre o custo para o preco A. Nulo = sem regra.';
comment on column subclasses.markup_b is 'Markup padrao (%) sobre o custo para o preco B. Nulo = sem regra.';
comment on column subclasses.markup_atacado is 'Markup padrao (%) sobre o custo para o preco de atacado. Nulo = sem regra.';

/* ============================================================ */
/* 2. SUBCLASSES_MARCAS_MARKUP: excecao por marca na subclasse  */
/* ============================================================ */
/* MARCAS nao possui PK, por isso nao ha FK para marca_id. */
{$ifnexists
  select rdb$relation_name
  from rdb$relations
  where rdb$relation_name = 'SUBCLASSES_MARCAS_MARKUP'}
create table subclasses_marcas_markup (
  subclasse_id integer not null,
  marca_id id not null,
  markup_varejo double precision,
  markup_a double precision,
  markup_b double precision,
  markup_atacado double precision,
  constraint pk_subclasses_marcas_markup primary key (subclasse_id, marca_id),
  constraint fk_subclasses_marcas_markup_sub foreign key (subclasse_id) references subclasses (acodsubclasse) on delete cascade
);
{$endif}

comment on table subclasses_marcas_markup is 'Excecao de markup por marca dentro da subclasse. Campo nulo herda o da subclasse.';

grant select, insert, update, delete on subclasses_marcas_markup to shopcash;

/* ============================================================ */
/* 3. ATUALIZA VERSAO                                          */
/* ============================================================ */

update tabparam set ver_major = 12, ver_minor = 2, ver_build = 5 where ver_major = 12 and ver_minor = 2 and ver_build = 4;

commit work;

{$else}
  Erro: Script fora de ordem
{$endif}
