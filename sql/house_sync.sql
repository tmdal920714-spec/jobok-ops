-- 조복이네 하우스 · 실시간 공유 테이블
create table if not exists public.house_sync (
  room_key   text primary key,
  state      jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by text
);

comment on table public.house_sync is '조복이네 하우스 OPS 실시간 공유 상태 (방 코드별 1행)';

-- RLS
alter table public.house_sync enable row level security;

grant select, insert, update on public.house_sync to anon, authenticated;

drop policy if exists house_sync_read   on public.house_sync;
drop policy if exists house_sync_insert on public.house_sync;
drop policy if exists house_sync_update on public.house_sync;

create policy house_sync_read on public.house_sync
  for select to anon, authenticated
  using (room_key = 'jobok-2026-sj94k2');

create policy house_sync_insert on public.house_sync
  for insert to anon, authenticated
  with check (room_key = 'jobok-2026-sj94k2');

create policy house_sync_update on public.house_sync
  for update to anon, authenticated
  using (room_key = 'jobok-2026-sj94k2')
  with check (room_key = 'jobok-2026-sj94k2');

-- Realtime (postgres_changes)
alter table public.house_sync replica identity full;
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'house_sync'
  ) then
    alter publication supabase_realtime add table public.house_sync;
  end if;
end $$;
