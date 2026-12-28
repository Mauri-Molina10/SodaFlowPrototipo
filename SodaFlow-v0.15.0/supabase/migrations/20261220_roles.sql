-- SodaFlow: migración de roles de usuarios
-- Ejecutar en Supabase SQL Editor después de respaldar la base.
alter table public.company_members drop constraint if exists company_members_role_check;
update public.company_members set role = case role when 'admin' then 'owner' when 'employee' then 'delivery' else role end;
alter table public.company_members alter column role set default 'owner';
alter table public.company_members add constraint company_members_role_check check (role in ('owner','administrative','delivery'));

create or replace function public.current_company_role() returns text
language sql stable security definer set search_path=public as $$
 select role from public.company_members where user_id=auth.uid() limit 1;
$$;
