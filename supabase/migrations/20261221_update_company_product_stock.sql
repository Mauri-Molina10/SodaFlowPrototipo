-- Permite que los repartidores descuenten únicamente existencias al confirmar entregas.
-- No concede permisos para modificar nombres, precios, costos ni configuración de productos.
create or replace function public.update_company_product_stock(p_updates jsonb)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_company_id uuid;
  v_role text;
  v_item jsonb;
begin
  select cm.company_id, cm.role
    into v_company_id, v_role
  from public.company_members cm
  where cm.user_id = auth.uid()
  limit 1;

  if v_company_id is null or v_role not in ('owner', 'administrative', 'delivery') then
    raise exception 'No tenés permisos para actualizar el stock.' using errcode = '42501';
  end if;

  if jsonb_typeof(p_updates) <> 'array' then
    raise exception 'Formato de actualización inválido.' using errcode = '22023';
  end if;

  for v_item in select value from jsonb_array_elements(p_updates)
  loop
    update public.company_products
       set stock = greatest(0, coalesce((v_item->>'stock')::numeric, 0)),
           updated_at = now()
     where company_id = v_company_id
       and product_id = v_item->>'product_id';
  end loop;
end;
$$;

revoke all on function public.update_company_product_stock(jsonb) from public;
grant execute on function public.update_company_product_stock(jsonb) to authenticated;
