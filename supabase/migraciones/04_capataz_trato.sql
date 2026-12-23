-- El capataz recibe también qué se cuenta en el trato de su cuadrilla (caja, pallet…), pero no los precios.
create or replace function public.my_crew()
returns table (id text, data jsonb)
language sql stable security definer set search_path = ''
as $$
  select w.id, jsonb_build_object(
    'role', 'miembro', 'crew', w.crew_id, 'status', coalesce(w.data ->> 'status', 'activo'),
    'p', jsonb_build_object('name', w.data -> 'p' -> 'name'),
    'w', jsonb_build_object('start', w.data -> 'w' -> 'start', 'end', w.data -> 'w' -> 'end',
                            'days', w.data -> 'w' -> 'days', 'places', w.data -> 'w' -> 'places')
      || case when w.data -> 'w' ->> 'modality' = 'Por trato' then jsonb_build_object('modality', 'Por trato',
           'tr', jsonb_build_object('units', (select coalesce(jsonb_agg(jsonb_build_object('id', u -> 'id', 'n', u -> 'n')), '[]'::jsonb)
                                              from jsonb_array_elements(coalesce(w.data -> 'w' -> 'tr' -> 'units', '[]'::jsonb)) u)))
         else '{}'::jsonb end)
  from public.workers w
  where auth.uid() is not null
    and w.employer_id = public.my_employer()
    and w.crew_id is not null and w.crew_id = public.my_worker()
$$;
