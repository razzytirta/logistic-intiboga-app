insert into storage.buckets (id, name, public)
values
  ('purchase-attachments','purchase-attachments',false),
  ('goods-receipts','goods-receipts',false),
  ('damage-reports','damage-reports',false),
  ('delivery-proofs','delivery-proofs',false),
  ('asset-photos','asset-photos',false)
on conflict (id) do update set public = false;

drop policy if exists storage_read_authenticated on storage.objects;
create policy storage_read_authenticated on storage.objects
for select to authenticated
using (bucket_id in ('purchase-attachments','goods-receipts','damage-reports','delivery-proofs','asset-photos'));

drop policy if exists storage_upload_authenticated on storage.objects;
create policy storage_upload_authenticated on storage.objects
for insert to authenticated
with check (
  bucket_id in ('purchase-attachments','goods-receipts','damage-reports','delivery-proofs','asset-photos')
  and (public.has_permission('manage_procurement') or public.has_permission('manage_inventory') or public.has_permission('manage_delivery') or public.has_permission('submit_request'))
);

drop policy if exists storage_delete_logistics on storage.objects;
create policy storage_delete_logistics on storage.objects
for delete to authenticated
using (public.has_permission('manage_procurement') or public.has_permission('manage_inventory'));
