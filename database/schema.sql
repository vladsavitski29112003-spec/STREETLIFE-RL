-- STREETLIFE RL forum database foundation (PostgreSQL)
-- Apply only to a new project database after reviewing access policies.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null unique check (char_length(nickname) between 3 and 32),
  role text not null default 'user' check (role in ('user','moderator','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  description text not null default '',
  sort_order integer not null default 0
);

create table if not exists public.threads (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id),
  author_id uuid not null references public.profiles(id),
  title text not null check (char_length(title) between 5 and 140),
  body text not null check (char_length(body) between 10 and 12000),
  status text not null default 'open' check (status in ('open','closed','hidden')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.threads(id) on delete cascade,
  author_id uuid not null references public.profiles(id),
  body text not null check (char_length(body) between 1 and 12000),
  created_at timestamptz not null default now(),
  edited_at timestamptz
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id),
  accused_nickname text not null,
  category text not null check (category in ('player','faction','leader','admin','appeal')),
  incident_date date,
  description text not null check (char_length(description) between 20 and 12000),
  evidence_url text,
  status text not null default 'pending' check (status in ('pending','reviewing','accepted','rejected')),
  moderator_note text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.threads enable row level security;
alter table public.posts enable row level security;
alter table public.reports enable row level security;

-- Public can read visible categories and open threads/posts.
create policy "categories are readable" on public.categories for select using (true);
create policy "visible threads are readable" on public.threads for select using (status = 'open');
create policy "posts on open threads are readable" on public.posts for select using (
  exists (select 1 from public.threads t where t.id = thread_id and t.status = 'open')
);
-- Authenticated users can create their own profile, threads, posts and reports.
create policy "users create own profile" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "users update own profile" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy "users create threads" on public.threads for insert to authenticated with check (author_id = auth.uid());
create policy "users create posts" on public.posts for insert to authenticated with check (author_id = auth.uid());
create policy "users create reports" on public.reports for insert to authenticated with check (author_id = auth.uid());
-- Reports are private by default; moderation read/update policies must be added
-- only after assigning trusted moderator accounts and reviewing the security model.
