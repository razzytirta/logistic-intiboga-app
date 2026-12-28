-- Atomic posting function for confirmed goods receipts.
create or replace function public.post_goods_receipt(p_receipt_id uuid, p_actor_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  receipt_status text;
  line record;
  item_uuid uuid;
begin
  if not public.has_permission('manage_inventory') then
    raise exception 'permission denied: manage_inventory required';
  end if;
  select status into receipt_status from public.goods_receipts where id = p_receipt_id for update;
  if receipt_status is null then raise exception 'goods receipt not found'; end if;
  if receipt_status = 'posted' then raise exception 'goods receipt already posted'; end if;
  for line in
    select gri.id, gri.received_qty, gri.damaged_qty, poi.item_id
    from public.goods_receipt_items gri
    join public.purchase_order_items poi on poi.id = gri.purchase_order_item_id
    where gri.goods_receipt_id = p_receipt_id
  loop
    item_uuid := line.item_id;
    insert into public.stock_balances(item_id, available_qty, damaged_qty, in_process_qty)
    values (item_uuid, 0, 0, 0) on conflict (item_id) do nothing;
    perform 1 from public.stock_balances where item_id = item_uuid for update;
    if line.received_qty > 0 then
      insert into public.stock_movements(item_id,movement_type,quantity,reference_type,reference_id,created_by)
      values(item_uuid,'purchase_receipt',line.received_qty,'goods_receipt',p_receipt_id,p_actor_id)
      on conflict (reference_type,reference_id,item_id,movement_type) do nothing;
      update public.stock_balances set available_qty = available_qty + line.received_qty, damaged_qty = damaged_qty + coalesce(line.damaged_qty,0), updated_at = now() where item_id = item_uuid;
    end if;
  end loop;
  update public.goods_receipts set status = 'posted' where id = p_receipt_id;
  insert into public.audit_logs(actor_id,action,entity_type,entity_id,after_data) values(p_actor_id,'post_goods_receipt','goods_receipt',p_receipt_id,jsonb_build_object('status','posted'));
end; $$;
grant execute on function public.post_goods_receipt(uuid,uuid) to authenticated;
