create or replace function public.validate_receipt_item_quantities()
returns trigger language plpgsql as $$
declare ordered numeric(14,2);
begin
  select poi.ordered_qty into ordered from public.purchase_order_items poi where poi.id = new.purchase_order_item_id;
  if ordered is null then raise exception 'purchase order item not found'; end if;
  if new.received_qty < 0 or new.damaged_qty < 0 then raise exception 'received and damaged quantity cannot be negative'; end if;
  if new.received_qty + new.damaged_qty > ordered then raise exception 'received plus damaged quantity exceeds ordered quantity'; end if;
  new.ordered_qty := ordered;
  return new;
end; $$;

drop trigger if exists validate_goods_receipt_item_quantities on public.goods_receipt_items;
create trigger validate_goods_receipt_item_quantities
before insert or update on public.goods_receipt_items
for each row execute function public.validate_receipt_item_quantities();
