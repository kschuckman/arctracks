-- arcTracks database setup. Paste all of this into Supabase → SQL Editor → New query, then Run.
-- Before running, replace YOUR_EMAIL_HERE (near the bottom) with the email you'll use to sign in as admin.

create table if not exists public.arcs (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.responses (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_emails (
  email text primary key
);

alter table public.arcs enable row level security;
alter table public.responses enable row level security;
alter table public.admin_emails enable row level security;  -- no policies: not readable through the app

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admin_emails
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- Arcs: everyone can read; only admins can create, edit or delete.
drop policy if exists "arcs read" on public.arcs;
create policy "arcs read" on public.arcs for select to anon, authenticated using (true);
drop policy if exists "arcs admin insert" on public.arcs;
create policy "arcs admin insert" on public.arcs for insert to authenticated with check (public.is_admin());
drop policy if exists "arcs admin update" on public.arcs;
create policy "arcs admin update" on public.arcs for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "arcs admin delete" on public.arcs;
create policy "arcs admin delete" on public.arcs for delete to authenticated using (public.is_admin());

-- Responses: signed-in testers (including anonymous ones) read all for community stats,
-- and write only their own row.
drop policy if exists "responses read" on public.responses;
create policy "responses read" on public.responses for select to authenticated using (true);
drop policy if exists "responses insert own" on public.responses;
create policy "responses insert own" on public.responses for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "responses update own" on public.responses;
create policy "responses update own" on public.responses for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "responses delete own or admin" on public.responses;
create policy "responses delete own or admin" on public.responses for delete to authenticated using (auth.uid() = user_id or public.is_admin());

-- Table access for the app (newer Supabase projects don't grant this automatically).
grant usage on schema public to anon, authenticated;
grant select on public.arcs to anon, authenticated;
grant insert, update, delete on public.arcs to authenticated;
grant select, insert, update, delete on public.responses to authenticated;

-- Live updates for community stats.
do $$ begin
  alter publication supabase_realtime add table public.arcs, public.responses;
exception when duplicate_object then null; end $$;

-- Your admin email (change this!).
insert into public.admin_emails (email) values ('YOUR_EMAIL_HERE') on conflict do nothing;
