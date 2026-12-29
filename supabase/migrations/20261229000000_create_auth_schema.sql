-- Tactix authentication profiles and optional team membership.
-- Public sign-up always creates a coach without a team. Role and team
-- assignment are restricted to service-role/admin backend operations.
-- Run this migration in the Supabase SQL editor or with `supabase db push`.

create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 120),
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 120),
  role text not null default 'coach' check (role in ('admin', 'coach')),
  team_id uuid references public.teams(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.teams enable row level security;
alter table public.profiles enable row level security;

create index if not exists profiles_team_id_idx on public.profiles(team_id);

-- A user can read only their own profile. There is deliberately no public
-- insert policy: the security-definer trigger creates profile rows.
drop policy if exists "Users can view their own profile" on public.profiles;
create policy "Users can view their own profile"
on public.profiles for select to authenticated
using ((select auth.uid()) = id);

drop policy if exists "Users can update their own profile" on public.profiles;
create policy "Users can update their own profile"
on public.profiles for update to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

-- Team rows are private by default. Team membership can be exposed later with
-- an explicit policy without opening the whole teams table.
drop policy if exists "Team members can view their team" on public.teams;
create policy "Team members can view their team"
on public.teams for select to authenticated
using (
  exists (
    select 1 from public.profiles
    where profiles.team_id = teams.id
      and profiles.id = (select auth.uid())
  )
);

-- Ignore role/team metadata from Auth sign-up. Even a direct API call cannot
-- create an administrator or assign a team through public registration.
create or replace function public.handle_new_tactix_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, name, role, team_id)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Tactix user'
    ),
    'coach',
    null
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_tactix_user();

-- Keep updated_at useful while preventing authenticated users from changing
-- ownership, role, or team membership. Service-role/postgres updates are allowed.
create or replace function public.set_tactix_profile_updated_at()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is not null and (
    new.id is distinct from old.id or
    new.role is distinct from old.role or
    new.team_id is distinct from old.team_id
  ) then
    raise exception 'profile id, role and team_id are managed by an administrator';
  end if;

  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists set_tactix_profile_updated_at on public.profiles;
create trigger set_tactix_profile_updated_at
before update on public.profiles
for each row execute procedure public.set_tactix_profile_updated_at();

-- Defense in depth: authenticated users can read profiles and update only
-- their name. They cannot insert/delete profiles or modify teams directly.
revoke all privileges on public.profiles from anon;
revoke all privileges on public.teams from anon;
revoke all privileges on public.profiles from authenticated;
revoke all privileges on public.teams from authenticated;
grant select on public.profiles to authenticated;
grant update (name) on public.profiles to authenticated;
grant select on public.teams to authenticated;
