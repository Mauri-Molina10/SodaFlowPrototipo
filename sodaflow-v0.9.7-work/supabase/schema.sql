-- SodaFlow: multi-tenant foundation for Supabase (PostgreSQL)
create extension if not exists pgcrypto;
create table if not exists public.companies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.company_members (
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner','administrative','delivery')),
  created_at timestamptz not null default now(),
  primary key(company_id,user_id), unique(user_id)
);
create or replace function public.create_company_for_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
declare new_company_id uuid; company_name text;
begin
  company_name := coalesce(nullif(trim(new.raw_user_meta_data->>'company_name'),''), 'Mi distribuidora');
  insert into public.companies(name) values(company_name) returning id into new_company_id;
  insert into public.company_members(company_id,user_id,role) values(new_company_id,new.id,'owner');
  return new;
end; $$;
drop trigger if exists on_auth_user_created_company on auth.users;
create trigger on_auth_user_created_company after insert on auth.users
for each row execute procedure public.create_company_for_new_user();
create or replace function public.current_company_id() returns uuid
language sql stable security definer set search_path=public as $$
 select company_id from public.company_members where user_id=auth.uid() limit 1;
$$;
-- Flexible tenant-scoped records. Application modules can migrate incrementally.
create table if not exists public.app_records (
 id uuid primary key default gen_random_uuid(),
 company_id uuid not null default public.current_company_id() references public.companies(id) on delete cascade,
 module text not null check (module in ('clients','products','orders','container_movements','product_defects','transactions','staff','vehicles','suppliers','settings')),
 record_key text,
 payload jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.companies enable row level security;
alter table public.company_members enable row level security;
alter table public.app_records enable row level security;
drop policy if exists "members read own company" on public.companies;
create policy "members read own company" on public.companies for select using (id=public.current_company_id());
drop policy if exists "members read own membership" on public.company_members;
create policy "members read own membership" on public.company_members for select using (user_id=auth.uid());
drop policy if exists "members manage own company records" on public.app_records;
create policy "members manage own company records" on public.app_records for all using (company_id=public.current_company_id()) with check (company_id=public.current_company_id());
grant select on public.companies, public.company_members to authenticated;
grant select,insert,update,delete on public.app_records to authenticated;
