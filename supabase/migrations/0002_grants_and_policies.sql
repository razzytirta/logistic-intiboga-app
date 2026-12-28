-- Apply after 0001_foundation.sql.
grant usage on schema public to authenticated;
grant select on public.branches, public.departments, public.roles, public.permissions, public.role_permissions, public.profiles, public.items, public.suppliers, public.warehouses, public.stock_balances, public.notifications to authenticated;
grant select, insert, update, delete on public.requests, public.request_items, public.request_approvals to authenticated;
grant select, insert, update, delete on public.purchase_orders, public.purchase_order_items, public.purchase_invoices, public.purchase_attachments to authenticated;
grant select, insert, update, delete on public.goods_receipts, public.goods_receipt_items, public.stock_movements, public.stock_adjustments to authenticated;
grant select, insert, update, delete on public.deliveries, public.delivery_items, public.delivery_confirmations to authenticated;
grant select, insert, update, delete on public.damage_reports, public.repair_records, public.assets, public.asset_assignments, public.asset_transfers, public.asset_maintenance, public.audit_logs to authenticated;
grant execute on function public.has_permission(text) to authenticated;

drop policy if exists suppliers_logistics_write on public.suppliers;
create policy suppliers_logistics_write on public.suppliers for all to authenticated using (public.has_permission('manage_procurement')) with check (public.has_permission('manage_procurement'));

drop policy if exists items_logistics_write on public.items;
create policy items_logistics_write on public.items for all to authenticated using (public.has_permission('manage_inventory')) with check (public.has_permission('manage_inventory'));

drop policy if exists profiles_self_read on public.profiles;
create policy profiles_self_read on public.profiles for select to authenticated using (id = auth.uid() or public.has_permission('manage_users'));
