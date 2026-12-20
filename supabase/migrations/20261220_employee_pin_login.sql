-- Acceso seguro de empleados por DNI + PIN.
-- El PIN nunca se almacena en texto plano: Supabase Auth conserva el hash de la contraseña derivada.
create table if not exists public.employee_login_credentials (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null unique references auth.users(id) on delete cascade,
  dni text not null check (dni ~ '^[0-9]{7,8}$'),
  display_name text not null,
  role text not null check (role in ('administrative','delivery')),
  employee_name text,
  active boolean not null default true,
  must_change_pin boolean not null default true,
  created_at timestamptz not null default now(),
  pin_changed_at timestamptz,
  unique(company_id,dni),
  unique(dni)
);
alter table public.employee_login_credentials enable row level security;
drop policy if exists "owners manage employee credentials" on public.employee_login_credentials;
create policy "owners manage employee credentials" on public.employee_login_credentials
 for all to authenticated
 using (company_id=public.current_company_id() and public.current_company_role()='owner')
 with check (company_id=public.current_company_id() and public.current_company_role()='owner');
grant select,insert,update,delete on public.employee_login_credentials to authenticated;

-- Los usuarios creados por el alta de empleados no deben disparar el alta automática de otra empresa.
create or replace function public.create_company_for_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
declare new_company_id uuid; company_name text;
begin
  if coalesce(new.raw_user_meta_data->>'account_type','')='employee' then return new; end if;
  company_name := coalesce(nullif(trim(new.raw_user_meta_data->>'company_name'),''), 'Mi distribuidora');
  insert into public.companies(name) values(company_name) returning id into new_company_id;
  insert into public.company_members(company_id,user_id,role) values(new_company_id,new.id,'owner');
  return new;
end; $$;

drop policy if exists "owners manage employee memberships" on public.company_members;
create policy "owners manage employee memberships" on public.company_members
 for update to authenticated
 using (company_id=public.current_company_id() and public.current_company_role()='owner')
 with check (company_id=public.current_company_id() and role in ('administrative','delivery'));

-- Protección básica contra intentos repetidos de PIN.
create table if not exists public.employee_login_attempts (
  dni text primary key,
  attempts integer not null default 0,
  locked_until timestamptz,
  updated_at timestamptz not null default now()
);
alter table public.employee_login_attempts enable row level security;
revoke all on public.employee_login_attempts from anon, authenticated;
create or replace function public.register_employee_login_failure(p_dni text)
returns timestamptz language plpgsql security definer set search_path=public as $$
declare current_attempts integer; new_lock timestamptz;
begin
 insert into public.employee_login_attempts(dni,attempts,updated_at) values(p_dni,1,now())
 on conflict(dni) do update set attempts=case when employee_login_attempts.locked_until is not null and employee_login_attempts.locked_until < now() then 1 else employee_login_attempts.attempts+1 end, updated_at=now()
 returning attempts into current_attempts;
 if current_attempts>=5 then new_lock:=now()+interval '15 minutes'; update public.employee_login_attempts set locked_until=new_lock where dni=p_dni; end if;
 return new_lock;
end; $$;
create or replace function public.clear_employee_login_attempts(p_dni text)
returns void language sql security definer set search_path=public as $$
 delete from public.employee_login_attempts where dni=p_dni;
$$;
revoke all on function public.register_employee_login_failure(text) from public, anon, authenticated;
revoke all on function public.clear_employee_login_attempts(text) from public, anon, authenticated;
grant execute on function public.register_employee_login_failure(text) to service_role;
grant execute on function public.clear_employee_login_attempts(text) to service_role;
drop policy if exists "owners read company memberships" on public.company_members;
create policy "owners read company memberships" on public.company_members
 for select to authenticated
 using (company_id=public.current_company_id() and public.current_company_role()='owner');
