create or replace function public.post_delivery(p_delivery_id uuid, p_actor_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare line record; current_stock numeric;
begin
  if not public.has_permission('manage_delivery') then raise exception 'permission denied: manage_delivery required'; end if;
  if exists(select 1 from public.deliveries where id=p_delivery_id and status in ('shipped','delivered','completed')) then raise exception 'delivery already posted'; end if;
  for line in select di.item_id, di.quantity from public.delivery_items di where di.delivery_id=p_delivery_id loop
    insert into public.stock_balances(item_id,available_qty,damaged_qty,in_process_qty) values(line.item_id,0,0,0) on conflict(item_id) do nothing;
    select available_qty into current_stock from public.stock_balances where item_id=line.item_id for update;
    if current_stock < line.quantity then raise exception 'insufficient stock for item %', line.item_id; end if;
    insert into public.stock_movements(item_id,movement_type,quantity,reference_type,reference_id,created_by) values(line.item_id,'delivery_out',line.quantity,'delivery',p_delivery_id,p_actor_id) on conflict(reference_type,reference_id,item_id,movement_type) do nothing;
    update public.stock_balances set available_qty=available_qty-line.quantity,updated_at=now() where item_id=line.item_id;
  end loop;
  update public.deliveries set status='shipped',shipped_at=coalesce(shipped_at,now()) where id=p_delivery_id;
  insert into public.audit_logs(actor_id,action,entity_type,entity_id,after_data) values(p_actor_id,'post_delivery','delivery',p_delivery_id,jsonb_build_object('status','shipped'));
end; $$;
grant execute on function public.post_delivery(uuid,uuid) to authenticated;
