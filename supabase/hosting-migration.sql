-- VEBHOST Hosting milestone: customer website project requests
-- Run this migration in Supabase SQL Editor after the original schema.sql.
-- This records projects and onboarding status; it does not provision hosting automatically.

create table if not exists public.hosting_projects (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete restrict,
  project_name text not null check (char_length(project_name) between 2 and 100),
  repository_url text not null check (repository_url ~ '^https://github\\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/?$'),
  website_url text,
  status text not null default 'requested'
    check (status in ('requested','setup_required','live','paused','rejected')),
  admin_note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists hosting_projects_customer_created_idx
  on public.hosting_projects(customer_id, created_at desc);

drop trigger if exists hosting_projects_set_updated_at on public.hosting_projects;
create trigger hosting_projects_set_updated_at before update on public.hosting_projects
for each row execute procedure public.set_updated_at();

alter table public.hosting_projects enable row level security;

drop policy if exists "customers read own hosting projects or admins all" on public.hosting_projects;
create policy "customers read own hosting projects or admins all"
on public.hosting_projects for select to authenticated
using (customer_id = (select auth.uid()) or (select public.is_vebhost_admin()));

drop policy if exists "admins update hosting projects" on public.hosting_projects;
create policy "admins update hosting projects"
on public.hosting_projects for update to authenticated
using ((select public.is_vebhost_admin()))
with check ((select public.is_vebhost_admin()));

create or replace function public.request_hosting_project(
  p_project_name text,
  p_repository_url text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_project_id uuid;
  v_name text := trim(coalesce(p_project_name, ''));
  v_repo text := trim(coalesce(p_repository_url, ''));
begin
  if v_user_id is null then
    raise exception 'Sign in is required';
  end if;
  if char_length(v_name) not between 2 and 100 then
    raise exception 'Project name must be between 2 and 100 characters';
  end if;
  if v_repo !~ '^https://github\\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/?$' then
    raise exception 'Enter a valid public GitHub repository URL';
  end if;

  insert into public.hosting_projects(customer_id, project_name, repository_url)
  values (v_user_id, v_name, rtrim(v_repo, '/'))
  returning id into v_project_id;
  return v_project_id;
end;
$$;

revoke all on function public.request_hosting_project(text, text) from public;
grant execute on function public.request_hosting_project(text, text) to authenticated;
