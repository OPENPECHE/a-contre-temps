-- Stockage des photos produits (téléversement direct depuis le back-office)
-- À exécuter une seule fois dans Supabase → SQL Editor.

-- 1) Bucket public "product-photos"
insert into storage.buckets (id, name, public)
values ('product-photos', 'product-photos', true)
on conflict (id) do update set public = true;

-- 2) Politiques : lecture publique + envoi/maj avec la clé publique (anon),
--    limitées au seul bucket product-photos.
do $$
begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='prodphotos_read') then
    create policy prodphotos_read on storage.objects
      for select using (bucket_id = 'product-photos');
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='prodphotos_insert') then
    create policy prodphotos_insert on storage.objects
      for insert with check (bucket_id = 'product-photos');
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='prodphotos_update') then
    create policy prodphotos_update on storage.objects
      for update using (bucket_id = 'product-photos') with check (bucket_id = 'product-photos');
  end if;
end $$;
