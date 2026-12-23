-- Eliminar mi cuenta: borra la cuenta y, si es el dueño, todos los datos de su equipo.
create function public.delete_my_account()
returns void language plpgsql security definer set search_path = ''
as $$
declare
  yo uuid := auth.uid();
  telefonos uuid[];
begin
  if yo is null then raise exception 'no_auth'; end if;
  if coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then raise exception 'anon'; end if;
  if exists (select 1 from storage.objects where bucket_id = 'gastos' and split_part(name, '/', 1) = yo::text) then
    raise exception 'quedan_fotos';
  end if;
  select coalesce(array_agg(w.user_id), '{}') into telefonos
    from public.workers w where w.employer_id = yo and w.user_id is not null;

  delete from public.attendance where employer_id = yo;
  delete from public.checkins where employer_id = yo;
  delete from public.payments where employer_id = yo;
  delete from public.docs where employer_id = yo;
  delete from public.messages where employer_id = yo;
  delete from public.notifs where employer_id = yo;
  delete from public.logs where employer_id = yo;
  delete from public.expenses where employer_id = yo;
  delete from public.requests where employer_id = yo;
  delete from public.workers where employer_id = yo;
  delete from public.admin_requests where employer_id = yo or user_id = yo;
  delete from public.admin_invites where employer_id = yo;
  delete from public.employer_members where employer_id = yo or user_id = yo;
  delete from public.employers where id = yo;
  -- accesos anónimos de los teléfonos de sus trabajadores
  delete from auth.users u where u.id = any (telefonos) and u.is_anonymous;
  delete from auth.users u where u.id = yo;
end $$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- El dueño puede borrar las fotos de boletas de su propio equipo.
create policy gastos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'gastos' and split_part(name, '/', 1) = (select auth.uid())::text);
