-- Ficha de adesão (90D) — correr UMA vez no Supabase: SQL Editor > New query > Run
-- A página ficha.html grava aqui o que o Cliente preenche; o sistema lê e põe no dossiê do cliente.

create table if not exists public.fichas_adesao (
  id bigserial primary key,
  token text not null unique,
  nome text,
  empresa text,
  nif text,
  telefone text,
  email text,
  instagram text,
  site text,
  assinatura text,
  aceita_condicoes boolean not null default false,
  aceita_comunicacoes boolean not null default false,
  autoriza_imagem boolean,
  produto text default '90D — Acompanhamento 3 meses',
  versao text,
  preenchida_em timestamptz not null default now(),
  user_agent text
);

alter table public.fichas_adesao enable row level security;

-- o Cliente só pode ENVIAR a ficha (e só com as condições aceites); não pode alterar nem apagar
drop policy if exists fichas_insert on public.fichas_adesao;
create policy fichas_insert on public.fichas_adesao
  for insert to anon
  with check (aceita_condicoes = true and token is not null and length(token) >= 16);

-- o sistema lê as fichas com a mesma chave que já usa nas leads
drop policy if exists fichas_select on public.fichas_adesao;
create policy fichas_select on public.fichas_adesao
  for select to anon
  using (true);

grant insert, select on public.fichas_adesao to anon;
grant usage, select on sequence public.fichas_adesao_id_seq to anon;
