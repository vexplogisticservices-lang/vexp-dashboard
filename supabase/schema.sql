-- VEXP Dashboard database. Run once in Supabase > SQL Editor.

-- Who may use the dashboard. role: 'editor' (can add and change) or 'viewer' (read only).
create table if not exists public.team_members (
  email text primary key,
  role  text not null default 'editor' check (role in ('editor','viewer'))
);

create or replace function public.is_team() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from team_members where lower(email) = lower(auth.jwt() ->> 'email'));
$$;

create or replace function public.can_edit() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from team_members where lower(email) = lower(auth.jwt() ->> 'email') and role = 'editor');
$$;

alter table public.team_members enable row level security;
drop policy if exists "team reads own row" on public.team_members;
create policy "team reads own row" on public.team_members
  for select to authenticated using (lower(email) = lower(auth.jwt() ->> 'email'));

-- One table per area. Each row is one record, stored as JSON.
do $$
declare t text;
begin
  foreach t in array array['trips','clients','partners','ledger','meetings'] loop
    execute format('create table if not exists public.%I (
      id text primary key,
      data jsonb not null,
      updated_at timestamptz not null default now(),
      updated_by text
    )', t);
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "team can read" on public.%I', t);
    execute format('drop policy if exists "editors can insert" on public.%I', t);
    execute format('drop policy if exists "editors can update" on public.%I', t);
    execute format('drop policy if exists "editors can delete" on public.%I', t);
    execute format('create policy "team can read" on public.%I for select to authenticated using (public.is_team())', t);
    execute format('create policy "editors can insert" on public.%I for insert to authenticated with check (public.can_edit())', t);
    execute format('create policy "editors can update" on public.%I for update to authenticated using (public.can_edit()) with check (public.can_edit())', t);
    execute format('create policy "editors can delete" on public.%I for delete to authenticated using (public.can_edit())', t);
  end loop;
end $$;

-- Live updates between team members.
do $$
declare t text;
begin
  foreach t in array array['trips','clients','partners','ledger','meetings'] loop
    begin
      execute format('alter publication supabase_realtime add table public.%I', t);
    exception when duplicate_object then null;
    end;
  end loop;
end $$;

-- Add your team (change the emails). Run again any time to add people.
-- insert into public.team_members (email, role) values
--   ('owner@example.com', 'editor'),
--   ('ernesto@example.com', 'editor'),
--   ('tristan@example.com', 'editor'),
--   ('lance@example.com', 'editor'),
--   ('edzel@example.com', 'editor')
-- on conflict (email) do update set role = excluded.role;
