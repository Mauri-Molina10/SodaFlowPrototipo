-- SodaFlow initial data model (Supabase / PostgreSQL)
-- Apply only after reviewing business rules and configuring Supabase Auth.
create extension if not exists pgcrypto;

create table if not exists organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  legal_name text,
  tax_id text,
  currency char(3) not null default 'ARS',
  created_at timestamptz not null default now()
);

create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  organization_id uuid not null references organizations(id),
  full_name text not null,
  role text not null default 'operator' check (role in ('owner','admin','sales','warehouse','dispatcher','cashier','viewer')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists customers (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  code text,
  name text not null,
  phone text,
  email text,
  tax_id text,
  address text,
  zone text,
  notes text,
  credit_limit numeric(14,2) not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (organization_id, code)
);

create table if not exists products (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  sku text,
  name text not null,
  product_type text not null check (product_type in ('soda','water_20l','ice','other')),
  description text,
  unit text not null default 'unidad',
  sale_price numeric(14,2) not null default 0 check (sale_price >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (organization_id, sku)
);

create table if not exists orders (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  order_number bigint not null,
  customer_id uuid not null references customers(id),
  status text not null default 'pending' check (status in ('pending','prepared','on_route','delivered','failed','cancelled')),
  scheduled_for timestamptz,
  delivery_address text,
  notes text,
  subtotal numeric(14,2) not null default 0,
  discount numeric(14,2) not null default 0,
  total numeric(14,2) not null default 0,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now(),
  unique (organization_id, order_number)
);

create table if not exists order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders(id) on delete cascade,
  product_id uuid not null references products(id),
  quantity numeric(12,3) not null check (quantity > 0),
  unit_price numeric(14,2) not null check (unit_price >= 0),
  line_total numeric(14,2) not null
);

create table if not exists container_types (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  name text not null,
  active boolean not null default true,
  unique (organization_id, name)
);

create table if not exists container_movements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  customer_id uuid references customers(id),
  container_type_id uuid not null references container_types(id),
  order_id uuid references orders(id),
  movement_type text not null check (movement_type in ('delivered_to_customer','returned_by_customer','broken','lost','initial_balance','adjustment_in','adjustment_out')),
  quantity integer not null check (quantity > 0),
  notes text,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists payments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  customer_id uuid not null references customers(id),
  order_id uuid references orders(id),
  amount numeric(14,2) not null check (amount > 0),
  method text not null check (method in ('cash','bank_transfer','debit_card','credit_card','other')),
  reference text,
  received_at timestamptz not null default now(),
  received_by uuid references profiles(id)
);

create table if not exists stock_movements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  product_id uuid not null references products(id),
  movement_type text not null check (movement_type in ('purchase','sale','load_to_vehicle','return_from_vehicle','adjustment','waste')),
  quantity numeric(12,3) not null check (quantity > 0),
  reference_type text,
  reference_id uuid,
  notes text,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists cash_sessions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  opened_by uuid not null references profiles(id),
  opened_at timestamptz not null default now(),
  opening_amount numeric(14,2) not null default 0,
  closed_by uuid references profiles(id),
  closed_at timestamptz,
  counted_amount numeric(14,2),
  notes text
);

create table if not exists cash_movements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id),
  cash_session_id uuid not null references cash_sessions(id),
  movement_type text not null check (movement_type in ('income','expense','withdrawal','deposit')),
  category text,
  amount numeric(14,2) not null check (amount > 0),
  payment_id uuid references payments(id),
  description text,
  created_by uuid references profiles(id),
  created_at timestamptz not null default now()
);

create index if not exists customers_org_name_idx on customers (organization_id, name);
create index if not exists orders_org_status_date_idx on orders (organization_id, status, created_at desc);
create index if not exists container_movements_customer_idx on container_movements (organization_id, customer_id, created_at desc);
create index if not exists payments_customer_date_idx on payments (organization_id, customer_id, received_at desc);
create index if not exists stock_movements_product_date_idx on stock_movements (organization_id, product_id, created_at desc);

-- SECURITY NOTE:
-- Before production, enable RLS on every tenant table and add policies that
-- scope reads/writes to the organization_id of auth.uid()'s profile.
-- Never expose the Supabase service-role key in the browser.
