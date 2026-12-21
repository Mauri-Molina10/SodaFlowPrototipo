-- Permite que repartidores vean únicamente el nombre/logo de su distribuidora.
-- No habilita lectura de otras configuraciones ni datos financieros.
drop policy if exists "company members read permitted records" on public.app_records;
create policy "company members read permitted records"
  on public.app_records for select to authenticated
  using (
    company_id=public.current_company_id()
    and (
      public.current_company_role() in ('owner','administrative')
      or module in ('clients','products','orders','container_movements','product_defects','vehicles','staff')
      or (module='settings' and record_key='sf-company-profile')
    )
  );

-- Habilita sincronizar altas/cambios de clientes y cobranzas operativas del repartidor.
-- El frontend solo usa estas claves para reflejar pedidos/cobros del reparto.
drop policy if exists "company members write permitted records" on public.app_records;
create policy "company members write permitted records"
  on public.app_records for all to authenticated
  using (
    company_id=public.current_company_id()
    and (
      public.current_company_role() in ('owner','administrative')
      or (public.current_company_role()='delivery' and (
        module in ('orders','container_movements','product_defects')
        or (module='transactions' and record_key in ('sf-clients','sf-transactions'))
        or (module='clients' and record_key='sf-client-directory')
      ))
    )
  )
  with check (
    company_id=public.current_company_id()
    and (
      public.current_company_role() in ('owner','administrative')
      or (public.current_company_role()='delivery' and (
        module in ('orders','container_movements','product_defects')
        or (module='transactions' and record_key in ('sf-clients','sf-transactions'))
        or (module='clients' and record_key='sf-client-directory')
      ))
    )
  );
