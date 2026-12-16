-- Centre Bellevue : à coller dans Supabase > SQL Editor > Run (une seule fois)

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  nom text not null default '',
  email text not null,
  role text not null default 'Salarié' check (role in ('Administrateur','Staff','Salarié')),
  ok boolean not null default false,
  acces jsonb not null default '{}',
  created_at timestamptz not null default now()
);

create table public.records (
  coll text not null,
  id text not null,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (coll, id)
);

-- Fonctions de droits (exécutées côté serveur)
create function public.is_admin() returns boolean language sql security definer stable set search_path = public as
$$ select exists(select 1 from profiles where id = auth.uid() and ok and role = 'Administrateur') $$;

create function public.is_staff() returns boolean language sql security definer stable set search_path = public as
$$ select exists(select 1 from profiles where id = auth.uid() and ok and role in ('Administrateur','Staff')) $$;

create function public.can_access(c text) returns boolean language sql security definer stable set search_path = public as
$$ select exists(select 1 from profiles p where p.id = auth.uid() and p.ok and (
     p.role in ('Administrateur','Staff')
     or c in ('cfg','pieces')
     or (c = 'articles' and (p.acces ? 'inv' or p.acces ? 'locs'))
     or (c = 'interventions' and p.acces ? 'inter')
     or (c = 'locations' and p.acces ? 'locs')
     or (c in ('pts','encours') and p.acces ? 'heures'))) $$;

-- Création automatique du profil : le 1er compte créé devient Administrateur
create function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$
declare premier boolean;
begin
  select not exists(select 1 from profiles) into premier;
  insert into profiles(id, nom, email, role, ok, acces)
  values (new.id, coalesce(new.raw_user_meta_data->>'nom', split_part(new.email,'@',1)), new.email,
          case when premier then 'Administrateur' else 'Salarié' end, premier,
          case when premier then '{"inter":true,"inv":true,"locs":true,"heures":true}'::jsonb else '{}'::jsonb end);
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

-- Sécurité ligne par ligne
alter table public.profiles enable row level security;
alter table public.records  enable row level security;

create policy profils_lecture on profiles for select to authenticated using (id = auth.uid() or exists(select 1 from profiles p where p.id = auth.uid() and p.ok));
create policy profils_modif   on profiles for update to authenticated using (is_admin()) with check (is_admin());
create policy profils_suppr   on profiles for delete to authenticated using (is_admin());

-- Un salarié ne voit et n'écrit que ses propres pointages ; staff/admin : tous
create policy rec_lecture on records for select to authenticated using (
  can_access(coll) and (is_staff() or (coll = 'pts' and data->>'sal' = auth.uid()::text) or (coll = 'encours' and id = auth.uid()::text) or coll not in ('pts','encours')));
create policy rec_ajout on records for insert to authenticated with check (
  can_access(coll) and (is_staff() or (coll = 'pts' and data->>'sal' = auth.uid()::text) or (coll = 'encours' and id = auth.uid()::text) or coll not in ('pts','encours')));
create policy rec_modif on records for update to authenticated using (
  can_access(coll) and (is_staff() or (coll = 'pts' and data->>'sal' = auth.uid()::text) or (coll = 'encours' and id = auth.uid()::text) or coll not in ('pts','encours')))
  with check (can_access(coll));
create policy rec_suppr on records for delete to authenticated using (
  can_access(coll) and (is_staff() or (coll = 'encours' and id = auth.uid()::text) or coll not in ('pts','encours')));

-- Synchronisation en temps réel
alter publication supabase_realtime add table public.records, public.profiles;
