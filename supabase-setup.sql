-- Moto Trail Nuevo León v0.7
-- Ejecuta TODO este archivo en Supabase > SQL Editor > New query.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  nickname text not null default '',
  city text not null default '',
  motorcycle text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'pilot' check (role in ('pilot','admin')),
  created_at timestamptz not null default now()
);
-- Impide que existan dos administradores generales.
create unique index if not exists one_general_admin_only
  on public.user_roles ((role)) where role = 'admin';

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  event_type text not null default 'Rodada',
  starts_at timestamptz not null,
  location text not null,
  municipality text,
  capacity integer check (capacity is null or capacity > 0),
  price_mxn numeric(10,2) not null default 0 check (price_mxn >= 0),
  poster_url text,
  description text not null default '',
  status text not null default 'published' check (status in ('draft','published','finished','cancelled')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, nickname, city, motorcycle)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name',''),
    coalesce(new.raw_user_meta_data ->> 'nickname',''),
    coalesce(new.raw_user_meta_data ->> 'city',''),
    coalesce(new.raw_user_meta_data ->> 'motorcycle','')
  ) on conflict (id) do nothing;
  insert into public.user_roles (user_id, role)
  values (new.id, 'pilot') on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_mtnl on auth.users;
create trigger on_auth_user_created_mtnl
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_mtnl_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role = 'admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.events enable row level security;

drop policy if exists "pilot reads own profile" on public.profiles;
create policy "pilot reads own profile" on public.profiles
for select to authenticated using (id = (select auth.uid()) or public.is_mtnl_admin());
drop policy if exists "pilot updates own profile" on public.profiles;
create policy "pilot updates own profile" on public.profiles
for update to authenticated using (id = (select auth.uid()))
with check (id = (select auth.uid()));

drop policy if exists "user reads own role" on public.user_roles;
create policy "user reads own role" on public.user_roles
for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "public reads published events" on public.events;
create policy "public reads published events" on public.events
for select to anon, authenticated using (status = 'published' or public.is_mtnl_admin());
drop policy if exists "only admin creates events" on public.events;
create policy "only admin creates events" on public.events
for insert to authenticated with check (public.is_mtnl_admin() and created_by = (select auth.uid()));
drop policy if exists "only admin updates events" on public.events;
create policy "only admin updates events" on public.events
for update to authenticated using (public.is_mtnl_admin()) with check (public.is_mtnl_admin());
drop policy if exists "only admin deletes events" on public.events;
create policy "only admin deletes events" on public.events
for delete to authenticated using (public.is_mtnl_admin());

grant usage on schema public to anon, authenticated;
grant select on public.events to anon, authenticated;
grant insert, update, delete on public.events to authenticated;
grant select on public.profiles, public.user_roles to authenticated;
grant update on public.profiles to authenticated;

-- IMPORTANTE: después de crear tu cuenta de piloto y confirmar tu correo,
-- ejecuta POR SEPARADO el bloque de asignación que viene en CONFIGURACION-SUPABASE.md.
