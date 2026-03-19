create extension if not exists "pgcrypto";

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  is_completed boolean not null default false,
  category text not null default 'More',
  files jsonb not null default '[]'::jsonb,
  due_time timestamptz,
  created_at timestamptz not null default now()
);

alter table public.tasks enable row level security;

create policy "tasks_select_public" on public.tasks
for select
to anon, authenticated
using (true);

create policy "tasks_insert_public" on public.tasks
for insert
to anon, authenticated
with check (true);

create policy "tasks_update_public" on public.tasks
for update
to anon, authenticated
using (true)
with check (true);

create policy "tasks_delete_public" on public.tasks
for delete
to anon, authenticated
using (true);

create index if not exists tasks_due_time_idx on public.tasks (due_time);
create index if not exists tasks_created_at_idx on public.tasks (created_at);
