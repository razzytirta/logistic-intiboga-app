alter table public.goods_receipts add column if not exists photo_path text;
alter table public.deliveries add column if not exists proof_path text;
alter table public.assets add column if not exists photo_path text;
alter table public.damage_reports add column if not exists photo_path text;

insert into public.audit_logs(actor_id, action, entity_type, after_data)
values (auth.uid(), 'prepare_transaction_media_paths', 'system', jsonb_build_object('migration','0010'));
