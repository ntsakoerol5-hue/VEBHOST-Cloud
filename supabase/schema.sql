-- VEBHOST Cloud database foundation
-- Target: Supabase PostgreSQL. Review and run in a new Supabase project's SQL Editor.
-- This schema does NOT make services live or process payments.

create extension if not exists pgcrypto;

-- Roles are held in Supabase Auth app_metadata (not user-editable user_metadata).
create or replace function public.is_vebhost_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin', false);
$$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.service_catalog (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  description text not null default '',
  category text not null,
  status text not null default 'planned'
    check (status in ('planned','development','available','paused')),
  is_public boolean not null default true,
  price_amount integer,
  currency char(3) not null default 'ZAR',
  billing_period text check (billing_period in ('once','monthly','annually') or billing_period is null),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (price_amount is null or price_amount >= 0)
);

create table if not exists public.customer_orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete restrict,
  service_id uuid not null references public.service_catalog(id) on delete restrict,
  service_name_snapshot text not null,
  amount_snapshot integer,
  currency char(3) not null default 'ZAR',
  status text not null default 'requested'
    check (status in ('requested','under_review','approved','rejected','cancelled','fulfilled')),
  customer_note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (amount_snapshot is null or amount_snapshot >= 0)
);

create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete restrict,
  subject text not null check (char_length(subject) between 4 and 160),
  message text not null check (char_length(message) between 10 and 5000),
  status text not null default 'open' check (status in ('open','in_progress','waiting_customer','resolved','closed')),
  priority text not null default 'normal' check (priority in ('low','normal','high')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists customer_orders_customer_created_idx
  on public.customer_orders(customer_id, created_at desc);
create index if not exists support_tickets_customer_created_idx
  on public.support_tickets(customer_id, created_at desc);
create index if not exists service_catalog_public_idx
  on public.service_catalog(is_public, status);

-- Create a basic profile when a new Auth user registers.
create or replace function public.handle_new_vebhost_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_vebhost_auth_user_created on auth.users;
create trigger on_vebhost_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_vebhost_user();

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at before update on public.profiles
for each row execute procedure public.set_updated_at();
drop trigger if exists services_set_updated_at on public.service_catalog;
create trigger services_set_updated_at before update on public.service_catalog
for each row execute procedure public.set_updated_at();
drop trigger if exists orders_set_updated_at on public.customer_orders;
create trigger orders_set_updated_at before update on public.customer_orders
for each row execute procedure public.set_updated_at();
drop trigger if exists tickets_set_updated_at on public.support_tickets;
create trigger tickets_set_updated_at before update on public.support_tickets
for each row execute procedure public.set_updated_at();

-- Customer-facing RPCs: users cannot choose their own customer_id or order status.
create or replace function public.request_service_order(p_service_id uuid, p_customer_note text default '')
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_service public.service_catalog%rowtype;
  v_order_id uuid;
begin
  if v_user_id is null then
    raise exception 'Sign in is required';
  end if;
  if char_length(coalesce(p_customer_note, '')) > 2000 then
    raise exception 'Note is too long';
  end if;

  select * into v_service
  from public.service_catalog
  where id = p_service_id and is_public = true and status = 'available';

  if not found then
    raise exception 'This service is not currently available for ordering';
  end if;

  insert into public.customer_orders
    (customer_id, service_id, service_name_snapshot, amount_snapshot, currency, customer_note)
  values
    (v_user_id, v_service.id, v_service.name, v_service.price_amount, v_service.currency,
     coalesce(p_customer_note, ''))
  returning id into v_order_id;

  return v_order_id;
end;
$$;

create or replace function public.open_support_ticket(p_subject text, p_message text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_ticket_id uuid;
begin
  if v_user_id is null then
    raise exception 'Sign in is required';
  end if;
  insert into public.support_tickets(customer_id, subject, message)
  values (v_user_id, trim(p_subject), trim(p_message))
  returning id into v_ticket_id;
  return v_ticket_id;
end;
$$;

revoke all on function public.request_service_order(uuid, text) from public;
revoke all on function public.open_support_ticket(text, text) from public;
grant execute on function public.request_service_order(uuid, text) to authenticated;
grant execute on function public.open_support_ticket(text, text) to authenticated;
grant execute on function public.is_vebhost_admin() to anon, authenticated;

-- Row Level Security: enabled on every application table.
alter table public.profiles enable row level security;
alter table public.service_catalog enable row level security;
alter table public.customer_orders enable row level security;
alter table public.support_tickets enable row level security;

drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin" on public.profiles
for select to authenticated
using (id = (select auth.uid()) or (select public.is_vebhost_admin()));

drop policy if exists "profile update own or admin" on public.profiles;
create policy "profile update own or admin" on public.profiles
for update to authenticated
using (id = (select auth.uid()) or (select public.is_vebhost_admin()))
with check (id = (select auth.uid()) or (select public.is_vebhost_admin()));

drop policy if exists "public sees public catalogue" on public.service_catalog;
create policy "public sees public catalogue" on public.service_catalog
for select to anon, authenticated
using (is_public = true or (select public.is_vebhost_admin()));

drop policy if exists "admins manage catalogue" on public.service_catalog;
create policy "admins manage catalogue" on public.service_catalog
for all to authenticated
using ((select public.is_vebhost_admin()))
with check ((select public.is_vebhost_admin()));

drop policy if exists "customers read own orders or admins all" on public.customer_orders;
create policy "customers read own orders or admins all" on public.customer_orders
for select to authenticated
using (customer_id = (select auth.uid()) or (select public.is_vebhost_admin()));

drop policy if exists "admins update orders" on public.customer_orders;
create policy "admins update orders" on public.customer_orders
for update to authenticated
using ((select public.is_vebhost_admin()))
with check ((select public.is_vebhost_admin()));

drop policy if exists "customers read own tickets or admins all" on public.support_tickets;
create policy "customers read own tickets or admins all" on public.support_tickets
for select to authenticated
using (customer_id = (select auth.uid()) or (select public.is_vebhost_admin()));

drop policy if exists "admins update tickets" on public.support_tickets;
create policy "admins update tickets" on public.support_tickets
for update to authenticated
using ((select public.is_vebhost_admin()))
with check ((select public.is_vebhost_admin()));

-- No direct client inserts/deletes for orders or tickets. Use the RPCs above.
-- No client-side delete policies. Use a trusted server-side admin process for deletion.

-- Initial catalogue entries are intentionally not orderable.
insert into public.service_catalog (code, name, description, category, status, is_public)
values
 ('domains', 'VEBHOST Domains', 'Domain search and registration through an authorised registrar partner.', 'Domains', 'planned', true),
 ('web-hosting', 'VEBHOST Web Hosting', 'Website hosting and deployment for businesses and creators.', 'Hosting', 'development', true),
 ('cloud-compute', 'VEBHOST Cloud Compute', 'Virtual compute resources and cloud management.', 'Cloud', 'planned', true),
 ('cloud-storage', 'VEBHOST Storage', 'File storage and backup services.', 'Storage', 'planned', true),
 ('business-email', 'VEBHOST Business Email', 'Professional email services for organisations.', 'Email', 'planned', true),
 ('security', 'VEBHOST Security', 'Account protection and security services.', 'Security', 'planned', true)
on conflict (code) do nothing;
