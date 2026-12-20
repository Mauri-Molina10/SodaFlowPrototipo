-- SodaFlow v0.10.0: persistencia multiempresa para todos los módulos.
-- Ejecutar en Supabase SQL Editor. No elimina tablas ni registros existentes.

alter table public.app_records drop constraint if exists app_records_module_check;
alter table public.app_records add constraint app_records_module_check
  check (module in ('clients','products','orders','container_movements','product_defects','transactions','staff','vehicles','suppliers','settings','app_state'));

create unique index if not exists app_records_company_module_key_uidx
  on public.app_records(company_id,module,record_key);
create index if not exists app_records_company_module_idx
  on public.app_records(company_id,module);

create or replace function public.current_company_role()
returns text language sql stable security definer set search_path=public as $$
  select role from public.company_members where user_id=auth.uid() limit 1;
$$;

alter table public.app_records enable row level security;
drop policy if exists "members manage own company records" on public.app_records;
drop policy if exists "company members read permitted records" on public.app_records;
drop policy if exists "company members write permitted records" on public.app_records;

create policy "company members read permitted records"
  on public.app_records for select to authenticated
  using (
    company_id=public.current_company_id()
    and (
      public.current_company_role() in ('owner','administrative')
      or module in ('clients','products','orders','container_movements','product_defects','vehicles','staff')
    )
  );

create policy "company members write permitted records"
  on public.app_records for all to authenticated
  using (
    company_id=public.current_company_id()
    and (
      public.current_company_role() in ('owner','administrative')
      or (public.current_company_role()='delivery' and module in ('orders','container_movements','product_defects'))
    )
  )
  with check (
    company_id=public.current_company_id()
    and (
      public.current_company_role() in ('owner','administrative')
      or (public.current_company_role()='delivery' and module in ('orders','container_movements','product_defects'))
    )
  );

grant select,insert,update,delete on public.app_records to authenticated;
grant execute on function public.current_company_role() to authenticated;
