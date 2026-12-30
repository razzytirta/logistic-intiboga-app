-- Prevent a requester from approving their own request at database level.
create or replace function public.prevent_self_approval()
returns trigger language plpgsql security definer set search_path = public as $$
declare requester uuid;
begin
  select requester_id into requester from public.requests where id = new.request_id;
  if requester = new.approver_id then
    raise exception 'Pemohon tidak boleh menyetujui permintaannya sendiri';
  end if;
  return new;
end;
$$;

drop trigger if exists request_approval_no_self on public.request_approvals;
create trigger request_approval_no_self
before insert or update on public.request_approvals
for each row execute function public.prevent_self_approval();
