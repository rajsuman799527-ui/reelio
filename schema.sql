-- Run this once in Supabase: SQL Editor > New query > Run

create table posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  title text not null,
  caption text,
  video_path text,
  platforms text[] not null default '{}',
  scheduled_at timestamptz,
  status text not null default 'draft', -- draft | scheduled | published
  created_at timestamptz default now()
);

create table connections (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  platform text not null,
  handle text,
  primary key (user_id, platform)
);

alter table posts enable row level security;
alter table connections enable row level security;

create policy "own posts" on posts for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own connections" on connections for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- private bucket for videos
insert into storage.buckets (id, name, public) values ('videos', 'videos', false)
on conflict do nothing;

create policy "videos insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'videos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "videos select" on storage.objects for select to authenticated
  using (bucket_id = 'videos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "videos delete" on storage.objects for delete to authenticated
  using (bucket_id = 'videos' and (storage.foldername(name))[1] = auth.uid()::text);
