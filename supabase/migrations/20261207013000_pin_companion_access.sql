-- Entitlement stays with the account even if a username is later reused.
create table public.study_companion_accounts (
  owner uuid primary key references auth.users(id) on delete cascade
);
alter table public.study_companion_accounts enable row level security;
revoke all on public.study_companion_accounts from public,anon,authenticated;
grant select on public.study_companion_accounts to authenticated;
grant all on public.study_companion_accounts to service_role;
create policy own_companion_access on public.study_companion_accounts
  for select to authenticated using (owner=(select auth.uid()));
insert into public.study_companion_accounts(owner)
  select sahip from public.defter_profilleri where kullanici_adi='berfin9'
  on conflict do nothing;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
  values('study-companion','study-companion',false,6291456,array['image/png','application/json'])
  on conflict(id) do nothing;
drop policy if exists berfin9_companion_read on storage.objects;
create policy berfin9_companion_read on storage.objects for select to authenticated
using (bucket_id='study-companion'
  and exists(select 1 from public.study_companion_accounts where owner=(select auth.uid()))
  and (storage.foldername(name))[1]='berfin9');
