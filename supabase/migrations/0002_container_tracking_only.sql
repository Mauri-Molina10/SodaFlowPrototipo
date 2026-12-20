-- SodaFlow: envases retornables sin depósito ni garantía.
-- Este módulo registra cantidades físicas y nunca crea movimientos financieros.

-- Quitar el concepto económico del tipo de envase.
alter table if exists container_types
  drop column if exists deposit_value;

-- Movimientos explícitos para que el saldo sea auditable.
alter table if exists container_movements
  drop constraint if exists container_movements_movement_type_check;

alter table if exists container_movements
  add constraint container_movements_movement_type_check
  check (movement_type in (
    'delivered_to_customer',
    'returned_by_customer',
    'adjustment_in',
    'adjustment_out',
    'broken',
    'lost',
    'initial_balance'
  ));

-- Saldo físico por cliente y tipo de envase.
-- Entregado / saldo inicial / ajuste positivo suman.
-- Devuelto / ajuste negativo / roto / perdido descuentan el saldo del cliente.
create or replace view customer_container_balances as
select
  organization_id,
  customer_id,
  container_type_id,
  sum(case
    when movement_type in ('delivered_to_customer','initial_balance','adjustment_in') then quantity
    when movement_type in ('returned_by_customer','adjustment_out','broken','lost') then -quantity
    else 0
  end)::bigint as quantity_in_customer_possession
from container_movements
group by organization_id, customer_id, container_type_id;

create index if not exists container_movements_org_type_date_idx
  on container_movements (organization_id, container_type_id, created_at desc);

comment on table container_movements is
  'Registro físico de envases retornables. No representa dinero, depósitos ni garantías.';
comment on view customer_container_balances is
  'Saldo de unidades físicas por cliente y tipo de envase; no tiene efecto financiero.';
