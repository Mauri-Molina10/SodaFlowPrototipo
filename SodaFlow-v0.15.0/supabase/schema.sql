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
 module text not null check (module in ('clients','products','orders','container_movements','product_defects','transactions','staff','vehicles','suppliers','settings','app_state')),
 record_key text,
 payload jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.companies enable row level security;
alter table public.company_members enable row level security;
create unique index if not exists app_records_company_module_key_uidx on public.app_records(company_id,module,record_key);
create index if not exists app_records_company_module_idx on public.app_records(company_id,module);
create or replace function public.current_company_role() returns text
language sql stable security definer set search_path=public as $$
 select role from public.company_members where user_id=auth.uid() limit 1;
$$;
alter table public.app_records enable row level security;
drop policy if exists "members read own company" on public.companies;
create policy "members read own company" on public.companies for select using (id=public.current_company_id());
drop policy if exists "members read own membership" on public.company_members;
create policy "members read own membership" on public.company_members for select using (user_id=auth.uid());
drop policy if exists "members manage own company records" on public.app_records;
drop policy if exists "company members read permitted records" on public.app_records;
drop policy if exists "company members write permitted records" on public.app_records;
create policy "company members read permitted records" on public.app_records for select to authenticated
using (company_id=public.current_company_id() and (public.current_company_role() in ('owner','administrative') or module in ('clients','products','orders','container_movements','product_defects','vehicles','staff')));
create policy "company members write permitted records" on public.app_records for all to authenticated
using (company_id=public.current_company_id() and (public.current_company_role() in ('owner','administrative') or (public.current_company_role()='delivery' and module in ('orders','container_movements','product_defects'))))
with check (company_id=public.current_company_id() and (public.current_company_role() in ('owner','administrative') or (public.current_company_role()='delivery' and module in ('orders','container_movements','product_defects'))));
grant select on public.companies, public.company_members to authenticated;
grant select,insert,update,delete on public.app_records to authenticated;
grant execute on function public.current_company_role() to authenticated;


-- Catálogo único por distribuidora: dueño/admin gestionan, todos los miembros pueden leer.
create table if not exists public.company_products (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id text not null,
  name text not null,
  detail text not null default '',
  price numeric(14,2) not null default 0,
  cost_price numeric(14,2) not null default 0,
  supplier text not null default '',
  stock numeric(14,2) not null default 0,
  unit text not null default 'unidades',
  color text not null default 'blue',
  image text not null default '',
  category text not null default 'General',
  active boolean not null default true,
  updated_at timestamptz not null default now(),
  unique(company_id, product_id)
);

alter table public.company_products add column if not exists returnable boolean not null default false;

create index if not exists company_products_company_active_idx
  on public.company_products(company_id, active, name);

alter table public.company_products enable row level security;

drop policy if exists "company members read company products" on public.company_products;
create policy "company members read company products"
  on public.company_products for select to authenticated
  using (company_id = public.current_company_id());

drop policy if exists "owners manage company products" on public.company_products;
create policy "owners manage company products"
  on public.company_products for all to authenticated
  using (company_id = public.current_company_id()
    and public.current_company_role() in ('owner','administrative'))
  with check (company_id = public.current_company_id()
    and public.current_company_role() in ('owner','administrative'));

grant select on public.company_products to authenticated;
grant insert, update, delete on public.company_products to authenticated;

-- Activar actualizaciones en tiempo real si la tabla todavía no está publicada.
do $$
begin
  alter publication supabase_realtime add table public.company_products;
exception
  when duplicate_object then null;
  when undefined_object then null;
end $$;
