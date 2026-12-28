grant usage on schema public to authenticated;
grant select, insert, update, delete on public.branches, public.departments, public.items, public.suppliers, public.warehouses to authenticated;

drop policy if exists branches_read_authenticated on public.branches;
create policy branches_read_authenticated on public.branches for select to authenticated using (true);
drop policy if exists branches_write_admin on public.branches;
create policy branches_write_admin on public.branches for all to authenticated using (public.has_permission('manage_users')) with check (public.has_permission('manage_users'));

drop policy if exists departments_read_authenticated on public.departments;
create policy departments_read_authenticated on public.departments for select to authenticated using (true);
drop policy if exists departments_write_admin on public.departments;
create policy departments_write_admin on public.departments for all to authenticated using (public.has_permission('manage_users')) with check (public.has_permission('manage_users'));

drop policy if exists items_read_authenticated on public.items;
create policy items_read_authenticated on public.items for select to authenticated using (true);
drop policy if exists items_write_logistics on public.items;
create policy items_write_logistics on public.items for all to authenticated using (public.has_permission('manage_inventory')) with check (public.has_permission('manage_inventory'));

drop policy if exists suppliers_read_authenticated on public.suppliers;
create policy suppliers_read_authenticated on public.suppliers for select to authenticated using (true);
drop policy if exists suppliers_write_logistics on public.suppliers;
create policy suppliers_write_logistics on public.suppliers for all to authenticated using (public.has_permission('manage_procurement')) with check (public.has_permission('manage_procurement'));

drop policy if exists warehouses_read_authenticated on public.warehouses;
create policy warehouses_read_authenticated on public.warehouses for select to authenticated using (true);
drop policy if exists warehouses_write_logistics on public.warehouses;
create policy warehouses_write_logistics on public.warehouses for all to authenticated using (public.has_permission('manage_inventory')) with check (public.has_permission('manage_inventory'));
