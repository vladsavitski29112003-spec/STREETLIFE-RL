-- STREETLIFE RL game persistence starter (PostgreSQL / Supabase)
-- Separate from MTA built-in accounts. Never expose service-role keys in client apps.
create table if not exists public.game_characters (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  character_name text not null check (char_length(character_name) between 3 and 32),
  cash bigint not null default 2500 check (cash >= 0),
  bank bigint not null default 5000 check (bank >= 0),
  level integer not null default 1 check (level between 1 and 1000),
  experience bigint not null default 0 check (experience >= 0),
  job text not null default 'unemployed',
  faction text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(profile_id, character_name)
);

create table if not exists public.game_vehicles (
  id uuid primary key default gen_random_uuid(),
  character_id uuid not null references public.game_characters(id) on delete cascade,
  model_id integer not null check (model_id between 400 and 611),
  display_name text not null,
  plate text not null unique,
  color_primary text not null default '#FFFFFF',
  health numeric(5,2) not null default 100 check (health between 0 and 100),
  stored boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.game_transactions (
  id uuid primary key default gen_random_uuid(),
  character_id uuid not null references public.game_characters(id) on delete cascade,
  transaction_type text not null check (transaction_type in ('work','deposit','withdraw','transfer_in','transfer_out','purchase','admin_adjustment')),
  amount bigint not null check (amount > 0),
  description text not null default '',
  created_at timestamptz not null default now()
);

alter table public.game_characters enable row level security;
alter table public.game_vehicles enable row level security;
alter table public.game_transactions enable row level security;

create policy "read own characters" on public.game_characters for select to authenticated using (profile_id = auth.uid());
create policy "read own vehicles" on public.game_vehicles for select to authenticated using (
  exists (select 1 from public.game_characters c where c.id = character_id and c.profile_id = auth.uid())
);
create policy "read own transactions" on public.game_transactions for select to authenticated using (
  exists (select 1 from public.game_characters c where c.id = character_id and c.profile_id = auth.uid())
);

-- Intentionally no client-side INSERT/UPDATE policies for balances, vehicles or transactions.
-- Mutations must go through a trusted server/API that validates ownership, limits and audit logs.
