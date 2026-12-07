{$ifexists
  SELECT ver_minor
  FROM tabparam
  WHERE ver_major = 11 AND ver_minor = 0 AND ver_build = 4
}

{$ifnexists table tbl_media_vendas_prod}
create table tbl_media_vendas_prod (
  acodproduto cod_prod not null,
  m_01 quant_estoq,
  m_02 quant_estoq,
  m_03 quant_estoq,
  m_04 quant_estoq,
  media quant_estoq,
  constraint uq_media_vendas_prod_acodproduto unique (acodproduto)
);

grant select, delete, insert, update on tbl_media_vendas_prod to shopcash;

insert into tbl_media_vendas_prod
(acodproduto, m_04, m_03, m_02, m_01, media)
select
 acodproduto,
 sum(case when mes = -1 then ni.nqtde else 0 end) m_04,
 sum(case when mes = -2 then ni.nqtde else 0 end) m_03,
 sum(case when mes = -3 then ni.nqtde else 0 end) m_02,
 sum(case when mes = -4 then ni.nqtde else 0 end) m_01,
(sum(case when mes = -1 then ni.nqtde else 0 end) +
 sum(case when mes = -2 then ni.nqtde else 0 end) +
 sum(case when mes = -3 then ni.nqtde else 0 end) +
 sum(case when mes = -4 then ni.nqtde else 0 end)) / 4 media
from
  notas_items ni
  inner join (
    select n.id, n.astatus, n.tipo, n.tipo_nota_id, datediff(month from current_date to dvenda) mes
    from notas n
      inner join tipos_nota tn on (tn.id = n.tipo_nota_id)
    where n.dvenda >= '2025-03-01'
      and n.astatus in ('E','T')
      and n.tipo = 'S'
      and atipo = '01'
    order by dvenda
  ) n on (n.id = ni.nota_id)
where ni.acodempresa = '1' and ni.astatus = 'E'
group by 1;

commit work;
{$endif}

SET TERM ^ ;

CREATE OR ALTER trigger tg_produtos_ai3 for produtos
active after insert or update position 3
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
    where p.acodproduto = new.acodproduto and p.tipoproduto = '1' and nullif(trim(p.areferencia), '') is not null
    into :json;
  
    if (json is not null) then
    begin
      insert into tbl_cotaflash_log
      (dh_event, tablename, op_type, log_data)
      values
      (current_timestamp, 'PRODUTOS', iif(updating, 'U', 'I'), :json);
    end
  end
end^

SET TERM ; ^

commit work;

  update tabparam set ver_major = 11, ver_minor = 0, ver_build = 5 where ver_build = 4;

  commit work;
{$else}
  Erro: Script fora de ordem
{$endif}

