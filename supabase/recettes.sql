-- ============================================================
--  Table RECETTES — gestionnaire de recettes & coût de revient
--  Outil /petrin · à contre-temps (Fournil vivant)
--  À exécuter UNE FOIS dans Supabase → SQL Editor.
-- ============================================================

create table if not exists public.recettes (
  id         text primary key,
  nom        text not null,
  famille    text not null default 'pain',   -- pain | vienn | biscuiterie | granola | confiture | autre
  actif      boolean not null default true,
  position   int not null default 0,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- data (jsonb) attendu :
-- {
--   "pv": 5.80,                 -- prix de vente
--   "pv_unite": "kg",           -- "kg" (pains) | "piece" (sachet, pot, pièce…)
--   "lot": 2020,                -- taille d'un lot de production (g de pâte, ou nb de pièces)
--   "lot_unite": "g",           -- "g" | "piece"
--   "loss": 0.82,               -- rendement cuisson pour "kg" (poids cuit = cru × loss) ; 1 sinon
--   "rendement": 12,            -- nb d'unités vendables par lot (familles "piece")
--   "charges": null,            -- taux charges variables spécifique ; sinon défaut famille / 10%
--   "levain": {"g":250,"type":"ble"},
--   "ingredients": [ {"n":"Farine blé T65","g":1000}, ... ]
-- }

-- Index pour trier/filtrer
create index if not exists recettes_famille_idx on public.recettes (famille, position, nom);

-- RLS : outil interne protégé par PIN côté app (comme petrin_days)
alter table public.recettes enable row level security;
drop policy if exists recettes_all on public.recettes;
create policy recettes_all on public.recettes
  for all to anon, authenticated
  using (true) with check (true);

-- ============================================================
--  SEED : migration des 8 pains (depuis le code actuel)
--  Ré-exécutable : ON CONFLICT DO NOTHING (ne réécrit pas ce que vous avez modifié)
-- ============================================================
insert into public.recettes (id, nom, famille, position, data) values
('le-tradition','LE TRADITION','pain',10,'{"pv":5.80,"pv_unite":"kg","lot":2020,"lot_unite":"g","loss":0.82,"levain":{"g":250,"type":"ble"},"ingredients":[{"n":"Farine blé T65","g":1000},{"n":"Eau (TB 70°C)","g":750},{"n":"Sel","g":20},{"n":"Levain blé","g":250}]}'),
('le-classique-levain','LE CLASSIQUE LEVAIN','pain',20,'{"pv":6.20,"pv_unite":"kg","lot":2040,"lot_unite":"g","loss":0.82,"levain":{"g":250,"type":"ble"},"ingredients":[{"n":"Farine blé T65","g":700},{"n":"Farine seigle T130","g":100},{"n":"Farine blé T80","g":200},{"n":"Eau (TB 70°C)","g":770},{"n":"Sel","g":20},{"n":"Levain blé","g":250}]}'),
('le-fruite','LE FRUITE','pain',30,'{"pv":15.00,"pv_unite":"kg","lot":3434,"lot_unite":"g","loss":0.82,"levain":{"g":250,"type":"ble"},"ingredients":[{"n":"Farine blé T65","g":1000},{"n":"Eau (TB 70°C)","g":750},{"n":"Eau bassinage fruits","g":202},{"n":"Sel","g":20},{"n":"Mélange fruits","g":1212},{"n":"Levain blé","g":250}]}'),
('le-graines-toastees','LE GRAINES TOASTEES','pain',40,'{"pv":7.50,"pv_unite":"kg","lot":2340,"lot_unite":"g","loss":0.82,"levain":{"g":250,"type":"ble"},"ingredients":[{"n":"Farine blé T65","g":700},{"n":"Farine seigle T130","g":100},{"n":"Farine blé T80","g":200},{"n":"Eau (TB 70°C)","g":770},{"n":"Sel","g":20},{"n":"Mélange graines torréfiées","g":150},{"n":"Eau trempage graines","g":150},{"n":"Levain blé","g":250}]}'),
('l-integral','L''INTEGRAL','pain',50,'{"pv":6.20,"pv_unite":"kg","lot":6084,"lot_unite":"g","loss":0.82,"levain":{"g":30,"type":"ble"},"ingredients":[{"n":"Farine blé intégrale T150","g":3000},{"n":"Eau (30°C)","g":3000},{"n":"Levure","g":6},{"n":"Sel","g":48},{"n":"Levain blé","g":30}]}'),
('lin-verse','LIN''VERSE','pain',60,'{"pv":7.80,"pv_unite":"kg","lot":4442,"lot_unite":"g","loss":0.82,"levain":{"g":5,"type":"ble"},"ingredients":[{"n":"Farine blé T65","g":2000},{"n":"Eau (30°C)","g":2020},{"n":"Levure","g":1},{"n":"Graines de lin","g":180},{"n":"B1","g":200},{"n":"Sel","g":36},{"n":"Levain blé","g":5}]}'),
('l-engrain','L''ENGRAIN','pain',70,'{"pv":12.70,"pv_unite":"kg","lot":2420,"lot_unite":"g","loss":0.82,"levain":{"g":500,"type":"epeautre"},"ingredients":[{"n":"Farine engrain","g":1000},{"n":"Eau tiède","g":900},{"n":"Sel","g":20},{"n":"Levain petit épeautre","g":500}]}'),
('l-origine','L''ORIGINE','pain',80,'{"pv":7.00,"pv_unite":"kg","lot":1720,"lot_unite":"g","loss":0.82,"levain":{"g":4,"type":"ble"},"ingredients":[{"n":"Farine blé T65","g":300},{"n":"Farine meule T80","g":700},{"n":"Eau (TB 70°C)","g":700},{"n":"Sel","g":16},{"n":"Levain blé","g":4}]}')
on conflict (id) do nothing;
