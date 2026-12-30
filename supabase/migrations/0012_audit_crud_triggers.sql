-- Audit otomatis untuk perubahan data utama.
create or replace function public.audit_row_change()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.audit_logs(actor_id, action, entity_type, entity_id, before_data, after_data)
  values (auth.uid(), TG_OP, TG_TABLE_NAME,
    case when TG_OP = 'DELETE' then OLD.id else NEW.id end,
    case when TG_OP in ('UPDATE','DELETE') then to_jsonb(OLD) else null end,
    case when TG_OP in ('INSERT','UPDATE') then to_jsonb(NEW) else null end);
  return case when TG_OP = 'DELETE' then OLD else NEW end;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['branches','departments','items','suppliers','requests','purchase_orders','purchase_invoices','goods_receipts','deliveries','assets','damage_reports'] loop
    execute format('drop trigger if exists audit_%I on public.%I', t, t);
    execute format('create trigger audit_%I after insert or update or delete on public.%I for each row execute function public.audit_row_change()', t, t);
  end loop;
end $$;
