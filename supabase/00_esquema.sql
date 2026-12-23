-- Esquema de Jornada antes de las migraciones de diciembre de 2026 (tablas, funciones, permisos).

set check_function_bodies = off;

create table public.admin_invites (
  "token" text not null,
  "employer_id" uuid not null,
  "created_by" uuid default auth.uid(),
  "created_at" timestamp with time zone default now() not null,
  "used_by" uuid,
  "used_at" timestamp with time zone,
  "role" text default 'admin'::text not null,
  "branches" text[] default '{}'::text[] not null
);
alter table public.admin_invites enable row level security;
grant select, insert, update, delete on public.admin_invites to authenticated;

create table public.admin_requests (
  "employer_id" uuid not null,
  "user_id" uuid not null,
  "name" text,
  "email" text,
  "role" text default 'admin'::text not null,
  "branches" text[] default '{}'::text[] not null,
  "token" text,
  "created_at" timestamp with time zone default now() not null
);
alter table public.admin_requests enable row level security;
grant select, insert, update, delete on public.admin_requests to authenticated;

create table public.attendance (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.attendance enable row level security;
grant select, insert, update, delete on public.attendance to authenticated;

create table public.checkins (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.checkins enable row level security;
grant select, insert, update, delete on public.checkins to authenticated;

create table public.docs (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.docs enable row level security;
grant select, insert, update, delete on public.docs to authenticated;

create table public.employer_members (
  "employer_id" uuid not null,
  "user_id" uuid not null,
  "name" text,
  "email" text,
  "added_at" timestamp with time zone default now() not null,
  "role" text default 'admin'::text not null,
  "branches" text[] default '{}'::text[] not null
);
alter table public.employer_members enable row level security;
grant select, insert, update, delete on public.employer_members to authenticated;

create table public.employers (
  "id" uuid default auth.uid() not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.employers enable row level security;
grant select, insert, update, delete on public.employers to authenticated;

create table public.expenses (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.expenses enable row level security;
grant select, insert, update, delete on public.expenses to authenticated;

create table public.logs (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.logs enable row level security;
grant select, insert, update, delete on public.logs to authenticated;

create table public.messages (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.messages enable row level security;
grant select, insert, update, delete on public.messages to authenticated;

create table public.notifs (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.notifs enable row level security;
grant select, insert, update, delete on public.notifs to authenticated;

create table public.payments (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.payments enable row level security;
grant select, insert, update, delete on public.payments to authenticated;

create table public.requests (
  "employer_id" uuid not null,
  "id" text not null,
  "worker_id" text not null,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.requests enable row level security;
grant select, insert, update, delete on public.requests to authenticated;

create table public.workers (
  "employer_id" uuid not null,
  "id" text not null,
  "user_id" uuid,
  "invite_token" text,
  "invite_used" timestamp with time zone,
  "crew_id" text,
  "data" jsonb default '{}'::jsonb not null,
  "updated_at" timestamp with time zone default now() not null
);
alter table public.workers enable row level security;
grant select, insert, update, delete on public.workers to authenticated;

alter table public.admin_invites add constraint "admin_invites_pkey" PRIMARY KEY (token);

alter table public.admin_requests add constraint "admin_requests_pkey" PRIMARY KEY (employer_id, user_id);

alter table public.admin_requests add constraint "admin_requests_role_check" CHECK ((role = ANY (ARRAY['admin'::text, 'sup'::text])));

alter table public.attendance add constraint "attendance_pkey" PRIMARY KEY (employer_id, id);

alter table public.checkins add constraint "checkins_pkey" PRIMARY KEY (employer_id, id);

alter table public.docs add constraint "docs_pkey" PRIMARY KEY (employer_id, id);

alter table public.employer_members add constraint "employer_members_pkey" PRIMARY KEY (employer_id, user_id);

alter table public.employers add constraint "employers_pkey" PRIMARY KEY (id);

alter table public.expenses add constraint "expenses_pkey" PRIMARY KEY (employer_id, id);

alter table public.logs add constraint "logs_pkey" PRIMARY KEY (employer_id, id);

alter table public.messages add constraint "messages_pkey" PRIMARY KEY (employer_id, id);

alter table public.notifs add constraint "notifs_pkey" PRIMARY KEY (employer_id, id);

alter table public.payments add constraint "payments_pkey" PRIMARY KEY (employer_id, id);

alter table public.requests add constraint "requests_pkey" PRIMARY KEY (employer_id, id);

alter table public.workers add constraint "workers_invite_token_key" UNIQUE (invite_token);

alter table public.workers add constraint "workers_pkey" PRIMARY KEY (employer_id, id);

alter table public.workers add constraint "workers_user_id_key" UNIQUE (user_id);

CREATE OR REPLACE FUNCTION public.my_worker()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select id from workers where user_id = auth.uid() limit 1
$function$
;

CREATE OR REPLACE FUNCTION public.my_employer()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select employer_id from workers where user_id = auth.uid() limit 1
$function$
;

CREATE OR REPLACE FUNCTION public.in_scope(e uuid, wid text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(e = my_employer() and (
           wid = my_worker()
           or exists (select 1 from workers w
                      where w.employer_id = e and w.id = wid
                        and w.crew_id is not null and w.crew_id = my_worker())
         ), false)
$function$
;

CREATE OR REPLACE FUNCTION public.touch()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin new.updated_at := now(); return new; end $function$
;

CREATE OR REPLACE FUNCTION public.protect_workers()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if current_user in ('authenticated', 'anon') then
    if tg_op = 'INSERT' then
      new.user_id := null; new.invite_used := null;
    elsif new.invite_token is distinct from old.invite_token then
      new.user_id := null; new.invite_used := null;
    else
      new.user_id := old.user_id; new.invite_used := old.invite_used;
    end if;
  end if;
  new.updated_at := now();
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.protect_payments()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if not public.is_admin(old.employer_id) then
    new.data := old.data || jsonb_build_object('recv', new.data -> 'recv');
    new.employer_id := old.employer_id; new.worker_id := old.worker_id; new.id := old.id;
  end if;
  new.updated_at := now();
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.protect_checkins()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
declare
  old_st text;
  new_st text := new.data -> 'in' ->> 'st';
begin
  if tg_op = 'UPDATE' then
    if not public.can_decide(old.employer_id, old.worker_id, old.id) then
      old_st := old.data -> 'in' ->> 'st';
      if old_st in ('acc', 'rej')
         and not (old_st = 'rej' and coalesce(old.data -> 'in' ->> 'out', '') = 'R'
                  and (new.data -> 'in' ->> 't') is distinct from (old.data -> 'in' ->> 't')) then
        new.data := jsonb_set(new.data, '{in}', old.data -> 'in');
      elsif new_st in ('acc', 'rej') and new_st is distinct from old_st then
        new.data := jsonb_set(new.data, '{in,st}', '"pend"');
      end if;
    end if;
  elsif not public.can_decide(new.employer_id, new.worker_id, new.id) and new_st in ('acc', 'rej') then
    new.data := jsonb_set(new.data, '{in,st}', '"pend"');
  end if;
  new.updated_at := now();
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.redeem_invite(tok text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  w workers%rowtype;
  me uuid := auth.uid();
  nid text := 'n' || substr(md5(random()::text), 1, 12);
begin
  if me is null then raise exception 'no_auth'; end if;
  select * into w from workers where invite_token = lower(trim(tok)) limit 1;
  if not found or coalesce(w.data ->> 'status', 'activo') <> 'activo' then
    raise exception 'invalid';
  end if;
  if w.user_id is not null and w.user_id <> me then raise exception 'used'; end if;

  update workers set user_id = null
   where user_id = me and not (employer_id = w.employer_id and id = w.id);
  update workers set user_id = me, invite_used = coalesce(invite_used, now())
   where employer_id = w.employer_id and id = w.id;

  if w.user_id is null then
    insert into notifs (employer_id, id, worker_id, data) values (
      w.employer_id, nid, 'e',
      jsonb_build_object(
        'id', nid, 'to', 'e', 'read', false,
        'text', split_part(coalesce(w.data -> 'p' ->> 'name', 'Un trabajador'), ' ', 1) || ' activó su app en su teléfono',
        'date', to_char(now() at time zone 'America/Santiago', 'YYYY-MM-DD'),
        't', to_char(now() at time zone 'America/Santiago', 'HH24:MI')));
  end if;
  return json_build_object('worker_id', w.id, 'employer_id', w.employer_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.is_admin(e uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select e = auth.uid()
      or exists (select 1 from employer_members m
                 where m.employer_id = e and m.user_id = auth.uid() and m.role = 'admin')
$function$
;

CREATE OR REPLACE FUNCTION public.my_team()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (select employer_id from employer_members
      where user_id = auth.uid() and employer_id <> auth.uid()
      order by added_at limit 1),
    auth.uid())
$function$
;

CREATE OR REPLACE FUNCTION public.redeem_admin(tok text, nm text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  i admin_invites%rowtype;
  me uuid := auth.uid();
  nid text := 'n' || substr(md5(random()::text), 1, 12);
  who text;
begin
  if me is null then raise exception 'no_auth'; end if;
  if coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then raise exception 'anon'; end if;
  select * into i from admin_invites where token = lower(trim(tok));
  if not found then raise exception 'invalid'; end if;
  if i.used_by is not null and i.used_by <> me then raise exception 'used'; end if;
  if i.used_by is null and i.created_at < now() - interval '24 hours' then raise exception 'expired'; end if;
  if i.employer_id = me then raise exception 'own'; end if;
  if exists (select 1 from employer_members
             where user_id = me and employer_id <> i.employer_id and employer_id <> me)
     or exists (select 1 from admin_requests where user_id = me and employer_id <> i.employer_id) then
    raise exception 'other_team';
  end if;
  if exists (select 1 from workers where employer_id = me) then raise exception 'has_team'; end if;
  if exists (select 1 from employer_members where employer_id = i.employer_id and user_id = me) then
    return i.employer_id;
  end if;

  update admin_invites set used_by = me, used_at = coalesce(used_at, now()) where token = i.token;
  insert into admin_requests (employer_id, user_id, name, email, role, branches, token)
  values (i.employer_id, me, nullif(trim(nm), ''), auth.jwt() ->> 'email',
          case when i.role = 'sup' then 'sup' else 'admin' end, coalesce(i.branches, '{}'), i.token)
  on conflict (employer_id, user_id) do update set name = coalesce(excluded.name, admin_requests.name);

  who := coalesce(nullif(split_part(trim(nm), ' ', 1), ''), auth.jwt() ->> 'email', 'Alguien');
  insert into notifs (employer_id, id, worker_id, data) values (
    i.employer_id, nid, 'e',
    jsonb_build_object('id', nid, 'to', 'e', 'read', false,
      'text', who || ' pide unirse como ' || case when i.role = 'sup' then 'supervisor' else 'administrador' end
              || '. El dueño de la cuenta debe aprobarlo en Mi cuenta.',
      'date', to_char(now() at time zone 'America/Santiago', 'YYYY-MM-DD'),
      't', to_char(now() at time zone 'America/Santiago', 'HH24:MI')));
  return i.employer_id;
end $function$
;

CREATE OR REPLACE FUNCTION public.is_member(e uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select e = auth.uid()
      or exists (select 1 from employer_members m where m.employer_id = e and m.user_id = auth.uid())
$function$
;

CREATE OR REPLACE FUNCTION public.sup_ok(e uuid, wid text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from employer_members m join workers w on w.employer_id = m.employer_id
    where m.employer_id = e and m.user_id = auth.uid() and m.role = 'sup'
      and w.id = wid and coalesce(nullif(w.data ->> 'branch', ''), 'main') = any (m.branches))
$function$
;

CREATE OR REPLACE FUNCTION public.today_cl()
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$ select to_char(now() at time zone 'America/Santiago', 'YYYY-MM-DD') $function$
;

CREATE OR REPLACE FUNCTION public.can_decide(e uuid, wid text, rid text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.is_admin(e) or (public.sup_ok(e, wid) and split_part(rid, '|', 2) = public.today_cl())
$function$
;

CREATE OR REPLACE FUNCTION public.protect_expenses()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if not public.is_admin(coalesce(new.employer_id, old.employer_id)) then
    if tg_op = 'INSERT' then
      if coalesce(new.data ->> 'kind', 'exp') <> 'exp' then raise exception 'not_allowed'; end if;
      new.data := ((new.data || '{"st":"pend"}'::jsonb) - 'dec') - 'reimb';
    else
      if coalesce(old.data ->> 'st', 'pend') <> 'pend' or coalesce(old.data ->> 'kind', 'exp') <> 'exp' then
        new.data := old.data;
      else
        new.data := ((new.data || '{"st":"pend","kind":"exp"}'::jsonb) - 'dec') - 'reimb';
      end if;
      new.employer_id := old.employer_id; new.worker_id := old.worker_id; new.id := old.id;
    end if;
  end if;
  new.updated_at := now();
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.protect_members()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if not public.is_admin(old.employer_id) then
    new.role := old.role; new.branches := old.branches;
  end if;
  new.employer_id := old.employer_id; new.user_id := old.user_id;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.photo_ok(path text, writing boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare e uuid; wid text := split_part(path, '/', 2);
begin
  begin e := split_part(path, '/', 1)::uuid; exception when others then return false; end;
  return public.is_admin(e) or public.in_scope(e, wid) or (not writing and public.sup_ok(e, wid));
end $function$
;

CREATE OR REPLACE FUNCTION public.decide_admin_request(uid uuid, ok boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  r admin_requests%rowtype;
  me uuid := auth.uid();
  nid text := 'n' || substr(md5(random()::text), 1, 12);
begin
  if me is null then raise exception 'no_auth'; end if;
  select * into r from admin_requests where employer_id = me and user_id = uid;
  if not found then raise exception 'not_found'; end if;
  if ok then
    insert into employer_members (employer_id, user_id, name, email, role, branches)
    values (r.employer_id, r.user_id, r.name, r.email, r.role, r.branches)
    on conflict (employer_id, user_id) do update set role = excluded.role, branches = excluded.branches;
    insert into notifs (employer_id, id, worker_id, data) values (
      r.employer_id, nid, 'e',
      jsonb_build_object('id', nid, 'to', 'e', 'read', false,
        'text', coalesce(nullif(split_part(r.name, ' ', 1), ''), r.email, 'Alguien') || ' se unió como '
                || case when r.role = 'sup' then 'supervisor' else 'administrador' end,
        'date', to_char(now() at time zone 'America/Santiago', 'YYYY-MM-DD'),
        't', to_char(now() at time zone 'America/Santiago', 'HH24:MI')));
  end if;
  delete from admin_requests where employer_id = me and user_id = uid;
end $function$
;

CREATE TRIGGER trg_workers BEFORE INSERT OR UPDATE ON public.workers FOR EACH ROW EXECUTE FUNCTION protect_workers();

CREATE TRIGGER trg_payments BEFORE UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION protect_payments();

CREATE TRIGGER trg_checkins BEFORE INSERT OR UPDATE ON public.checkins FOR EACH ROW EXECUTE FUNCTION protect_checkins();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.employers FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.attendance FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.docs FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.messages FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.notifs FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.logs FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_touch BEFORE UPDATE ON public.requests FOR EACH ROW EXECUTE FUNCTION touch();

CREATE TRIGGER trg_expenses BEFORE INSERT OR UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION protect_expenses();

CREATE TRIGGER trg_members BEFORE UPDATE ON public.employer_members FOR EACH ROW EXECUTE FUNCTION protect_members();

create policy "employers_worker_read" on public.employers for SELECT to authenticated using ((id = my_employer()));

create policy "workers_self" on public.workers for SELECT to authenticated using (((user_id = auth.uid()) OR ((crew_id IS NOT NULL) AND (employer_id = my_employer()) AND (crew_id = my_worker()))));

create policy "attendance_worker_read" on public.attendance for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "checkins_worker_read" on public.checkins for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "payments_worker_read" on public.payments for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "docs_worker_read" on public.docs for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "messages_worker_read" on public.messages for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "logs_worker_read" on public.logs for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "notifs_worker_read" on public.notifs for SELECT to authenticated using (((employer_id = my_employer()) AND (worker_id = my_worker())));

create policy "checkins_worker_insert" on public.checkins for INSERT to authenticated with check (in_scope(employer_id, worker_id));

create policy "checkins_worker_update" on public.checkins for UPDATE to authenticated using (in_scope(employer_id, worker_id)) with check (in_scope(employer_id, worker_id));

create policy "messages_worker_insert" on public.messages for INSERT to authenticated with check (in_scope(employer_id, worker_id));

create policy "messages_worker_update" on public.messages for UPDATE to authenticated using (in_scope(employer_id, worker_id)) with check (in_scope(employer_id, worker_id));

create policy "logs_worker_insert" on public.logs for INSERT to authenticated with check (in_scope(employer_id, worker_id));

create policy "logs_worker_update" on public.logs for UPDATE to authenticated using (in_scope(employer_id, worker_id)) with check (in_scope(employer_id, worker_id));

create policy "payments_worker_update" on public.payments for UPDATE to authenticated using (((employer_id = my_employer()) AND (worker_id = my_worker()))) with check (((employer_id = my_employer()) AND (worker_id = my_worker())));

create policy "notifs_worker_insert" on public.notifs for INSERT to authenticated with check (((employer_id = my_employer()) AND (worker_id = 'e'::text)));

create policy "payments_employer" on public.payments for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "notifs_worker_update" on public.notifs for UPDATE to authenticated using (((employer_id = my_employer()) AND (worker_id = ANY (ARRAY['e'::text, my_worker()])))) with check (((employer_id = my_employer()) AND (worker_id = ANY (ARRAY['e'::text, my_worker()]))));

create policy "attendance_worker_insert" on public.attendance for INSERT to authenticated with check ((in_scope(employer_id, worker_id) AND (worker_id <> my_worker())));

create policy "attendance_worker_update" on public.attendance for UPDATE to authenticated using ((in_scope(employer_id, worker_id) AND (worker_id <> my_worker()))) with check ((in_scope(employer_id, worker_id) AND (worker_id <> my_worker())));

create policy "employers_own" on public.employers for ALL to authenticated using (is_admin(id)) with check (is_admin(id));

create policy "workers_employer" on public.workers for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "attendance_employer" on public.attendance for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "checkins_employer" on public.checkins for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "docs_employer" on public.docs for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "messages_employer" on public.messages for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "notifs_employer" on public.notifs for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "logs_employer" on public.logs for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "members_self_insert" on public.employer_members for INSERT to authenticated with check (((user_id = auth.uid()) AND is_admin(employer_id)));

create policy "members_self_update" on public.employer_members for UPDATE to authenticated using ((user_id = auth.uid())) with check (((user_id = auth.uid()) AND is_admin(employer_id)));

create policy "invites_read" on public.admin_invites for SELECT to authenticated using (is_admin(employer_id));

create policy "expenses_employer" on public.expenses for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "requests_employer" on public.requests for ALL to authenticated using (is_admin(employer_id)) with check (is_admin(employer_id));

create policy "employers_member_read" on public.employers for SELECT to authenticated using (is_member(id));

create policy "workers_sup_read" on public.workers for SELECT to authenticated using (sup_ok(employer_id, id));

create policy "attendance_sup_read" on public.attendance for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "checkins_sup_read" on public.checkins for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "payments_sup_read" on public.payments for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "docs_sup_read" on public.docs for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "messages_sup_read" on public.messages for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "logs_sup_read" on public.logs for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "expenses_sup_read" on public.expenses for SELECT to authenticated using (sup_ok(employer_id, worker_id));

create policy "attendance_sup_ins" on public.attendance for INSERT to authenticated with check ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl())));

create policy "members_admin_delete" on public.employer_members for DELETE to authenticated using ((is_admin(employer_id) AND (role = 'sup'::text)));

create policy "attendance_sup_upd" on public.attendance for UPDATE to authenticated using ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl()))) with check ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl())));

create policy "attendance_sup_del" on public.attendance for DELETE to authenticated using ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl())));

create policy "checkins_sup_ins" on public.checkins for INSERT to authenticated with check ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl())));

create policy "checkins_sup_upd" on public.checkins for UPDATE to authenticated using ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl()))) with check ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl())));

create policy "checkins_sup_del" on public.checkins for DELETE to authenticated using ((sup_ok(employer_id, worker_id) AND (split_part(id, '|'::text, 2) = today_cl())));

create policy "messages_sup_ins" on public.messages for INSERT to authenticated with check (sup_ok(employer_id, worker_id));

create policy "messages_sup_upd" on public.messages for UPDATE to authenticated using (sup_ok(employer_id, worker_id)) with check (sup_ok(employer_id, worker_id));

create policy "logs_sup_ins" on public.logs for INSERT to authenticated with check (sup_ok(employer_id, worker_id));

create policy "logs_sup_upd" on public.logs for UPDATE to authenticated using (sup_ok(employer_id, worker_id)) with check (sup_ok(employer_id, worker_id));

create policy "notifs_sup" on public.notifs for ALL to authenticated using (sup_ok(employer_id,
CASE
    WHEN (worker_id = 'e'::text) THEN (data ->> 'wid'::text)
    ELSE worker_id
END)) with check (sup_ok(employer_id,
CASE
    WHEN (worker_id = 'e'::text) THEN (data ->> 'wid'::text)
    ELSE worker_id
END));

create policy "requests_sup_ins" on public.requests for INSERT to authenticated with check ((is_member(employer_id) AND ((data ->> 'by'::text) = (auth.uid())::text) AND ((data ->> 'st'::text) = 'pend'::text)));

create policy "requests_sup_read" on public.requests for SELECT to authenticated using ((is_member(employer_id) AND ((data ->> 'by'::text) = (auth.uid())::text)));

create policy "expenses_worker_read" on public.expenses for SELECT to authenticated using (in_scope(employer_id, worker_id));

create policy "expenses_worker_insert" on public.expenses for INSERT to authenticated with check (in_scope(employer_id, worker_id));

create policy "expenses_worker_update" on public.expenses for UPDATE to authenticated using (in_scope(employer_id, worker_id)) with check (in_scope(employer_id, worker_id));

create policy "members_read" on public.employer_members for SELECT to authenticated using (is_member(employer_id));

create policy "members_admin_update" on public.employer_members for UPDATE to authenticated using ((is_admin(employer_id) AND (role = 'sup'::text))) with check ((is_admin(employer_id) AND (role = 'sup'::text)));

create policy "invites_create" on public.admin_invites for INSERT to authenticated with check ((is_admin(employer_id) AND (created_by = auth.uid()) AND (used_by IS NULL) AND (role = ANY (ARRAY['admin'::text, 'sup'::text]))));

create policy "gastos_insert" on storage.objects for INSERT to authenticated with check (((bucket_id = 'gastos'::text) AND photo_ok(name, true)));

create policy "gastos_read" on storage.objects for SELECT to authenticated using (((bucket_id = 'gastos'::text) AND photo_ok(name, false)));

create policy "admin_requests_owner_read" on public.admin_requests for SELECT to public using ((employer_id = auth.uid()));

create policy "admin_requests_self_read" on public.admin_requests for SELECT to public using ((user_id = auth.uid()));
