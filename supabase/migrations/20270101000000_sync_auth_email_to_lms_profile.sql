begin;

create or replace function public.sync_auth_user_email_to_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    if new.email is distinct from old.email then
        update public.users as profile
        set email = new.email
        where profile.id = new.id;
    end if;
    return new;
end;
$$;

revoke all on function public.sync_auth_user_email_to_profile()
    from public, anon, authenticated;

drop trigger if exists on_auth_user_email_updated on auth.users;
create trigger on_auth_user_email_updated
after update of email on auth.users
for each row
when (old.email is distinct from new.email)
execute function public.sync_auth_user_email_to_profile();

commit;
