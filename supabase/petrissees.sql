-- Historique des pétrissées (le "passif") — une ligne par pétrissée enregistrée.
-- data   = { qty:{ recetteId:{ format:nb } }, plf, souche }
-- totals = instantané au moment de l'enregistrement (prix/recettes figés) :
--          { pieces, poidsPate, poidsCuit, ca, revient, levain:{ble,epeautre,seigle} }
create table if not exists petrissees (
  id         bigint generated always as identity primary key,
  date       date not null default current_date,
  label      text default '',
  data       jsonb not null default '{}',
  totals     jsonb default '{}',
  created_at timestamptz default now()
);

alter table petrissees enable row level security;

drop policy if exists petrissees_all on petrissees;
create policy petrissees_all on petrissees
  for all to anon, authenticated
  using (true) with check (true);

create index if not exists petrissees_date_idx on petrissees (date desc, created_at desc);
