-- El capataz ve de su cuadrilla solo nombre, horario, lugar, asistencia y marcas.
-- 1) La ficha completa la ve solo su dueño (antes también el capataz).
drop policy workers_self on public.workers;
create policy workers_self on public.workers for select to authenticated
  using (user_id = (select auth.uid()));

-- 2) Lista reducida de la cuadrilla para el capataz.
create function public.my_crew()
returns table (id text, data jsonb)
language sql stable security definer set search_path = ''
as $$
  select w.id, jsonb_build_object(
    'role', 'miembro', 'crew', w.crew_id, 'status', coalesce(w.data ->> 'status', 'activo'),
    'p', jsonb_build_object('name', w.data -> 'p' -> 'name'),
    'w', jsonb_build_object('start', w.data -> 'w' -> 'start', 'end', w.data -> 'w' -> 'end',
                            'days', w.data -> 'w' -> 'days', 'places', w.data -> 'w' -> 'places'))
  from public.workers w
  where auth.uid() is not null
    and w.employer_id = public.my_employer()
    and w.crew_id is not null and w.crew_id = public.my_worker()
$$;
revoke all on function public.my_crew() from public, anon;
grant execute on function public.my_crew() to authenticated;

-- 3) Pagos, papeles, gastos y mensajes: solo los propios.
alter policy payments_worker_read on public.payments
  using (employer_id = my_employer() and worker_id = my_worker());
alter policy docs_worker_read on public.docs
  using (employer_id = my_employer() and worker_id = my_worker());
alter policy expenses_worker_read on public.expenses
  using (employer_id = my_employer() and worker_id = my_worker());
alter policy expenses_worker_insert on public.expenses
  with check (employer_id = my_employer() and worker_id = my_worker());
alter policy expenses_worker_update on public.expenses
  using (employer_id = my_employer() and worker_id = my_worker())
  with check (employer_id = my_employer() and worker_id = my_worker());
alter policy messages_worker_read on public.messages
  using (employer_id = my_employer() and worker_id = my_worker());
alter policy messages_worker_insert on public.messages
  with check (employer_id = my_employer() and worker_id = my_worker());
alter policy messages_worker_update on public.messages
  using (employer_id = my_employer() and worker_id = my_worker())
  with check (employer_id = my_employer() and worker_id = my_worker());

-- 4) Historial: el propio, más las líneas que escribió el mismo capataz al marcar.
alter table public.logs add column created_by uuid default auth.uid();
alter policy logs_worker_read on public.logs
  using (employer_id = my_employer() and (worker_id = my_worker()
         or (created_by = (select auth.uid()) and in_scope(employer_id, worker_id))));
alter policy logs_worker_update on public.logs
  using (employer_id = my_employer() and (worker_id = my_worker()
         or (created_by = (select auth.uid()) and in_scope(employer_id, worker_id))))
  with check (in_scope(employer_id, worker_id));

-- 5) Fotos de boletas: solo las propias (el empleador y el supervisor siguen igual).
create or replace function public.photo_ok(path text, writing boolean)
returns boolean language plpgsql stable security definer set search_path to 'public'
as $$
declare e uuid; wid text := split_part(path, '/', 2);
begin
  begin e := split_part(path, '/', 1)::uuid; exception when others then return false; end;
  return public.is_admin(e) or coalesce(e = public.my_employer() and wid = public.my_worker(), false)
      or (not writing and public.sup_ok(e, wid));
end $$;
