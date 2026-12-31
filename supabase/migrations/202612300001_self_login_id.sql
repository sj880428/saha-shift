-- Only the verified Edge Function may finalize this account's own rename.
begin;
create or replace function public.link_own_login_id(
  p_actor_auth_user_id uuid, p_employee_id text,
  p_old_login_id text, p_new_login_id text
) returns void
language plpgsql security invoker set search_path = ''
as $$
begin
  if p_new_login_id is null or p_new_login_id !~ '^[a-z0-9-]{4,20}$'
     or p_new_login_id = p_old_login_id then
    raise exception 'Invalid login ID' using errcode = '22023';
  end if;
  update public.employees
     set login_id = p_new_login_id
   where id = p_employee_id
     and auth_user_id = p_actor_auth_user_id
     and login_id = p_old_login_id;
  if not found then
    raise exception 'Account link changed' using errcode = '40001';
  end if;
end;
$$;
revoke all on function public.link_own_login_id(uuid,text,text,text) from public, anon, authenticated;
grant execute on function public.link_own_login_id(uuid,text,text,text) to service_role;
commit;
