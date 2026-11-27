-- CHRISTMAS – FINDING MASTER GAME
-- Run this once in Supabase SQL Editor.
-- This adds only the announcement table and a read-only profile lookup function.
-- It does not modify your existing participants, game_masters, master_assignments or mini_games data.

create table if not exists public.game_announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  message text not null,
  audience text not null default 'all' check (audience in ('all','master','player')),
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.game_announcements enable row level security;

drop policy if exists "Published announcements are visible to everyone" on public.game_announcements;
create policy "Published announcements are visible to everyone"
on public.game_announcements for select
to anon, authenticated
using (is_published = true);

drop policy if exists "Admins manage announcements" on public.game_announcements;
create policy "Admins manage announcements"
on public.game_announcements for all
to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

-- Employee lookup: only returns the requesting employee's public game information.
-- Employee ID is an identifier, not a password. Do not expose private employee data here.
create or replace function public.lookup_game_profile(p_employee_id text)
returns table (
  full_name text,
  assigned_role text,
  game_name text,
  game_location text,
  game_instructions text
)
language sql
security definer
stable
set search_path = ''
as $$
  select
    p.full_name::text,
    p.assigned_role::text,
    mg.game_name::text,
    null::text as game_location,
    mg.instructions::text as game_instructions
  from public.participants p
  left join public.game_masters gm
    on gm.participant_id = p.id
  left join public.master_assignments ma
    on ma.master_id = gm.id
  left join public.mini_games mg
    on mg.id = ma.mini_game_id
  where p.employee_id = p_employee_id
    and p.is_active = true
  limit 1;
$$;

revoke all on function public.lookup_game_profile(text) from public;
grant execute on function public.lookup_game_profile(text) to anon, authenticated;

-- IMPORTANT:
-- The lookup function relies on the existing column names:
-- participants(id, employee_id, full_name, assigned_role, is_active)
-- game_masters(id, participant_id)
-- master_assignments(master_id, mini_game_id)
-- mini_games(id, game_name, instructions)
-- If your existing mini_games table uses a different instruction column name,
-- adjust only "mg.instructions" above to the exact column name in your table.
