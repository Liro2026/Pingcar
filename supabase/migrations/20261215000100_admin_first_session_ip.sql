-- Expose only each user's first recorded session IP to the named PingCar admin.
-- This reads auth.sessions without changing or copying existing user records.
create or replace function public.admin_user_session_ips()
returns table (
  user_id uuid,
  ip inet,
  session_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) <> 'lirim.salihu2017@gmail.com' then
    raise exception 'Administrator access required'
      using errcode = '42501';
  end if;

  return query
  select distinct on (s.user_id)
    s.user_id,
    s.ip,
    s.created_at
  from auth.sessions as s
  where s.ip is not null
  order by s.user_id, s.created_at asc;
end;
$$;

revoke all on function public.admin_user_session_ips() from public;
revoke all on function public.admin_user_session_ips() from anon;
grant execute on function public.admin_user_session_ips() to authenticated;

notify pgrst, 'reload schema';
