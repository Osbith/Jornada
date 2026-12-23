-- 1) Cada llegada y salida guarda la hora en que la recibió la base (hora de Chile). El teléfono no puede cambiarla.
create or replace function public.protect_checkins()
returns trigger language plpgsql set search_path = ''
as $$
declare
  puede boolean;
  old_st text;
  new_st text := new.data -> 'in' ->> 'st';
  ahora text := to_char(now() at time zone 'America/Santiago', 'YYYY-MM-DD"T"HH24:MI');
  k text;
begin
  if tg_op = 'UPDATE' then puede := public.can_decide(old.employer_id, old.worker_id, old.id);
  else puede := public.can_decide(new.employer_id, new.worker_id, new.id); end if;

  if tg_op = 'UPDATE' then
    if not puede then
      old_st := old.data -> 'in' ->> 'st';
      if old_st in ('acc', 'rej')
         and not (old_st = 'rej' and coalesce(old.data -> 'in' ->> 'out', '') = 'R'
                  and (new.data -> 'in' ->> 't') is distinct from (old.data -> 'in' ->> 't')) then
        new.data := jsonb_set(new.data, '{in}', old.data -> 'in');
      elsif new_st in ('acc', 'rej') and new_st is distinct from old_st then
        new.data := jsonb_set(new.data, '{in,st}', '"pend"');
      end if;
    end if;
  elsif not puede and new_st in ('acc', 'rej') then
    new.data := jsonb_set(new.data, '{in,st}', '"pend"');
  end if;

  -- Una salida informada después la aprueba el empleador.
  if not puede and (new.data -> 'out' ->> 'fix') = 'true' and (new.data -> 'out' ->> 'st') is distinct from 'pend'
     and (tg_op = 'INSERT' or (old.data -> 'out') is distinct from (new.data -> 'out')) then
    new.data := jsonb_set(new.data, '{out,st}', '"pend"');
  end if;

  foreach k in array array['in', 'out'] loop
    if jsonb_typeof(new.data -> k) = 'object' then
      if tg_op = 'UPDATE' and old.data -> k ->> 't' = new.data -> k ->> 't' then
        if old.data -> k ? 'srv' then
          new.data := jsonb_set(new.data, array[k, 'srv'], old.data -> k -> 'srv');
        else
          new.data := new.data #- array[k, 'srv'];
        end if;
      elsif puede then
        new.data := new.data #- array[k, 'srv'];
      else
        new.data := jsonb_set(new.data, array[k, 'srv'], to_jsonb(ahora));
      end if;
    end if;
  end loop;
  new.updated_at := now();
  return new;
end $$;

-- 2) El historial no se reescribe: el trabajador agrega líneas, pero no cambia las que ya existen.
create function public.protect_logs()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if not public.is_admin(old.employer_id) then new.data := old.data; end if;
  new.employer_id := old.employer_id; new.worker_id := old.worker_id; new.created_by := old.created_by;
  return new;
end $$;
create trigger trg_logs before update on public.logs for each row execute function public.protect_logs();

-- 3) En los mensajes ya enviados, el trabajador solo puede cambiar «leído».
create function public.protect_messages()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if not public.is_admin(old.employer_id) then
    new.data := old.data || jsonb_build_object('read', coalesce(new.data -> 'read', 'false'::jsonb));
  end if;
  new.employer_id := old.employer_id; new.worker_id := old.worker_id;
  return new;
end $$;
create trigger trg_messages before update on public.messages for each row execute function public.protect_messages();
