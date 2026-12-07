create table public.study_companion_turns (
  id uuid primary key,
  owner uuid not null references auth.users(id) on delete cascade,
  user_text text not null check (char_length(user_text) between 1 and 1000),
  assistant_text text check (char_length(assistant_text) <= 3000),
  state text not null check (state in ('pending','complete','failed')),
  day date not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (state <> 'complete' or assistant_text is not null)
);
create index study_companion_daily_usage on public.study_companion_turns(owner,day,state);
alter table public.study_companion_turns enable row level security;
revoke all on public.study_companion_turns from public,anon,authenticated;
grant select on public.study_companion_turns to authenticated;
grant select,insert,update on public.study_companion_turns to service_role;
create policy companion_owner_reads on public.study_companion_turns for select to authenticated
using (owner=(select auth.uid()) and exists (
  select 1 from public.defter_profilleri where sahip=(select auth.uid()) and kullanici_adi='berfin9'
));
create function public.reserve_study_companion_turn(p_owner uuid,p_id uuid,p_message text)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  today date := (now() at time zone 'Europe/Istanbul')::date;
  existing public.study_companion_turns%rowtype;
  used integer;
begin
  if not exists(select 1 from public.defter_profilleri where sahip=p_owner and kullanici_adi='berfin9') then
    raise exception 'companion_access_denied';
  end if;
  if char_length(btrim(p_message)) not between 1 and 1000 then
    raise exception 'invalid_message';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('study-companion:'||p_owner::text||':'||today::text,0));
  update public.study_companion_turns set state='failed',updated_at=now()
    where owner=p_owner and state='pending' and updated_at<now()-interval '5 minutes';
  select * into existing from public.study_companion_turns where id=p_id;
  if found then
    if existing.owner<>p_owner or existing.user_text<>p_message then
      return jsonb_build_object('status','mismatch');
    end if;
    if existing.state='complete' then
      select count(*) into used from public.study_companion_turns
        where owner=p_owner and day=today and state in ('pending','complete');
      return jsonb_build_object('status','complete','reply',existing.assistant_text,'remaining',greatest(0,20-used));
    end if;
    if existing.state='pending' then
      return jsonb_build_object('status','pending');
    end if;
  end if;
  select count(*) into used from public.study_companion_turns
    where owner=p_owner and day=today and state in ('pending','complete');
  if used>=20 then
    return jsonb_build_object('status','limit','remaining',0);
  end if;
  insert into public.study_companion_turns(id,owner,user_text,state,day)
    values(p_id,p_owner,p_message,'pending',today)
    on conflict(id) do update set state='pending',day=today,assistant_text=null,updated_at=now()
    where public.study_companion_turns.state='failed' and public.study_companion_turns.owner=p_owner;
  return jsonb_build_object('status','reserved','remaining',19-used);
end;
$$;
revoke all on function public.reserve_study_companion_turn(uuid,uuid,text) from public,anon,authenticated;
grant execute on function public.reserve_study_companion_turn(uuid,uuid,text) to service_role;
