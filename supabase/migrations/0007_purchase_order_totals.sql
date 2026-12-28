create or replace function public.recalculate_purchase_order_total(p_purchase_order_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_subtotal numeric(14,2); v_discount numeric(14,2); v_tax numeric(14,2);
begin
  if not public.has_permission('manage_procurement') then raise exception 'permission denied: manage_procurement required'; end if;
  select coalesce(sum(ordered_qty * unit_price),0), coalesce(sum(discount),0), coalesce(sum(tax),0)
  into v_subtotal,v_discount,v_tax from public.purchase_order_items where purchase_order_id=p_purchase_order_id;
  update public.purchase_orders set subtotal=v_subtotal,discount=v_discount,tax=v_tax,total=v_subtotal-v_discount+v_tax where id=p_purchase_order_id;
  insert into public.audit_logs(actor_id,action,entity_type,entity_id,after_data) values(auth.uid(),'recalculate_total','purchase_order',p_purchase_order_id,jsonb_build_object('subtotal',v_subtotal,'discount',v_discount,'tax',v_tax,'total',v_subtotal-v_discount+v_tax));
end; $$;
grant execute on function public.recalculate_purchase_order_total(uuid) to authenticated;
