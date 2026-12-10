create table if not exists public.github_app_connections (
 id uuid primary key default gen_random_uuid(),
 customer_id uuid not null references auth.users(id) on delete cascade,
 installation_id bigint not null unique,
 account_login text not null,
 account_type text not null default 'User',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists github_app_connections_customer_idx on public.github_app_connections(customer_id);
alter table public.github_app_connections enable row level security;
drop policy if exists "customers read own GitHub connections" on public.github_app_connections;
create policy "customers read own GitHub connections" on public.github_app_connections
for select to authenticated using (customer_id=(select auth.uid()) or (select public.is_vebhost_admin()));
create table if not exists public.github_app_pending_states (
 state_hash text primary key,
 customer_id uuid not null references auth.users(id) on delete cascade,
 expires_at timestamptz not null,
 created_at timestamptz not null default now()
);
alter table public.github_app_pending_states enable row level security;
-- No client write/read policies. Edge Functions only, using service-role credentials.
