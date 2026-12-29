-- Tactix authentication profiles and optional team membership.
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

-- A user can read and edit only their own profile. There is deliberately no
-- public insert policy: the security-definer trigger creates profile rows.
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

create or replace function public.handle_new_tactix_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  requested_team_id uuid;
begin
  -- Invalid optional metadata must not prevent the Auth user being created.
  begin
    requested_team_id := nullif(new.raw_user_meta_data ->> 'team_id', '')::uuid;
  exception when invalid_text_representation then
    requested_team_id := null;
  end;

  if requested_team_id is not null and not exists (
    select 1 from public.teams where teams.id = requested_team_id
  ) then
    requested_team_id := null;
  end if;

  insert into public.profiles (id, name, role, team_id)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Tactix user'
    ),
    case
      when new.raw_user_meta_data ->> 'role' = 'admin' then 'admin'
      else 'coach'
    end,
    requested_team_id
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_tactix_user();

-- Keep updated_at useful for future profile editing without granting access to
-- auth.users or any service-role credentials to the Flutter app.
create or replace function public.set_tactix_profile_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_tactix_profile_updated_at on public.profiles;
create trigger set_tactix_profile_updated_at
before update on public.profiles
for each row execute procedure public.set_tactix_profile_updated_at();
