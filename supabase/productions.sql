-- ============================================================
--  Table PRODUCTIONS — bilan de production (coût de revient + PV)
--  Outil /petrin · à contre-temps
--  À exécuter UNE FOIS dans Supabase → SQL Editor.
-- ============================================================
-- data (jsonb) = quantités produites par recette, dans l'unité de vente
--   { "<id_recette>": <quantité>, ... }
--   (quantité en kg pour les pains vendus au kilo, en pièces sinon)
-- Les coûts/PV sont recalculés côté app à partir de la table recettes.

create table if not exists public.productions (
  day        text primary key,          -- 'AAAA-MM-JJ'
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.productions enable row level security;
drop policy if exists productions_all on public.productions;
create policy productions_all on public.productions
  for all to anon, authenticated
  using (true) with check (true);
