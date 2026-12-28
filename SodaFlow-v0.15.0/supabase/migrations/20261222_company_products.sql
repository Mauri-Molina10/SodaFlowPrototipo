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
