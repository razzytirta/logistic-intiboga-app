create extension if not exists "pgcrypto";

create table if not exists public.branches (id uuid primary key default gen_random_uuid(), code text not null unique, name text not null, region text, is_active boolean not null default true, created_at timestamptz not null default now());
create table if not exists public.departments (id uuid primary key default gen_random_uuid(), name text not null unique, is_active boolean not null default true);
create table if not exists public.roles (id uuid primary key default gen_random_uuid(), code text not null unique, name text not null);
create table if not exists public.permissions (id uuid primary key default gen_random_uuid(), code text not null unique, name text not null);
create table if not exists public.role_permissions (role_id uuid references public.roles(id) on delete cascade, permission_id uuid references public.permissions(id) on delete cascade, primary key(role_id, permission_id));
create table if not exists public.profiles (id uuid primary key references auth.users(id) on delete cascade, employee_id text unique, full_name text not null, branch_id uuid references public.branches(id), department_id uuid references public.departments(id), role_id uuid references public.roles(id), is_active boolean not null default true, created_at timestamptz not null default now());
create table if not exists public.items (id uuid primary key default gen_random_uuid(), code text not null unique, name text not null, category text, unit text not null, minimum_stock numeric(14,2) not null default 0, is_active boolean not null default true, created_at timestamptz not null default now());
create table if not exists public.suppliers (id uuid primary key default gen_random_uuid(), code text not null unique, name text not null, email text, phone text, address text, is_active boolean not null default true, created_at timestamptz not null default now());
create table if not exists public.requests (id uuid primary key default gen_random_uuid(), request_no text not null unique, requester_id uuid not null references public.profiles(id), branch_id uuid references public.branches(id), status text not null default 'draft', priority text not null default 'normal', reason text, submitted_at timestamptz, created_at timestamptz not null default now());
create table if not exists public.request_items (id uuid primary key default gen_random_uuid(), request_id uuid not null references public.requests(id) on delete cascade, item_id uuid not null references public.items(id), requested_qty numeric(14,2) not null check(requested_qty > 0), approved_qty numeric(14,2), unit text not null);
create table if not exists public.purchase_orders (id uuid primary key default gen_random_uuid(), po_no text not null unique, supplier_id uuid not null references public.suppliers(id), created_by uuid not null references public.profiles(id), status text not null default 'draft', ordered_at date not null default current_date, expected_at date, subtotal numeric(14,2) not null default 0, discount numeric(14,2) not null default 0, tax numeric(14,2) not null default 0, total numeric(14,2) not null default 0, posted_at timestamptz);
create table if not exists public.purchase_invoices (id uuid primary key default gen_random_uuid(), supplier_id uuid not null references public.suppliers(id), purchase_order_id uuid references public.purchase_orders(id), invoice_no text not null, invoice_date date not null, amount numeric(14,2) not null check(amount >= 0), invoice_status text not null default 'recorded', payment_status text not null default 'unpaid', created_at timestamptz not null default now(), unique(supplier_id, invoice_no));
create table if not exists public.stock_balances (item_id uuid primary key references public.items(id), available_qty numeric(14,2) not null default 0 check(available_qty >= 0), damaged_qty numeric(14,2) not null default 0, in_process_qty numeric(14,2) not null default 0, updated_at timestamptz not null default now());
create table if not exists public.stock_movements (id uuid primary key default gen_random_uuid(), item_id uuid not null references public.items(id), movement_type text not null, quantity numeric(14,2) not null check(quantity > 0), reference_type text not null, reference_id uuid not null, created_by uuid not null references public.profiles(id), created_at timestamptz not null default now(), unique(reference_type, reference_id, item_id, movement_type));
create table if not exists public.audit_logs (id uuid primary key default gen_random_uuid(), actor_id uuid references public.profiles(id), action text not null, entity_type text not null, entity_id uuid, before_data jsonb, after_data jsonb, created_at timestamptz not null default now());

create table if not exists public.purchase_order_items (id uuid primary key default gen_random_uuid(), purchase_order_id uuid not null references public.purchase_orders(id) on delete cascade, item_id uuid not null references public.items(id), ordered_qty numeric(14,2) not null check(ordered_qty > 0), unit_price numeric(14,2) not null check(unit_price >= 0), discount numeric(14,2) not null default 0, tax numeric(14,2) not null default 0, received_qty numeric(14,2) not null default 0 check(received_qty >= 0), damaged_qty numeric(14,2) not null default 0 check(damaged_qty >= 0));
create table if not exists public.purchase_attachments (id uuid primary key default gen_random_uuid(), purchase_order_id uuid references public.purchase_orders(id) on delete cascade, invoice_id uuid references public.purchase_invoices(id) on delete cascade, storage_path text not null, file_name text not null, mime_type text not null, uploaded_by uuid references public.profiles(id), created_at timestamptz not null default now(), check (purchase_order_id is not null or invoice_id is not null));
create table if not exists public.request_approvals (id uuid primary key default gen_random_uuid(), request_id uuid not null references public.requests(id) on delete cascade, approver_id uuid not null references public.profiles(id), decision text not null check(decision in ('approved','partially_approved','rejected','revision_requested')), note text, approved_items jsonb, created_at timestamptz not null default now());
create table if not exists public.warehouses (id uuid primary key default gen_random_uuid(), code text not null unique, name text not null, branch_id uuid references public.branches(id), is_central boolean not null default false, is_active boolean not null default true);
create table if not exists public.goods_receipts (id uuid primary key default gen_random_uuid(), receipt_no text not null unique, purchase_order_id uuid not null references public.purchase_orders(id), warehouse_id uuid not null references public.warehouses(id), received_by uuid not null references public.profiles(id), received_at timestamptz not null default now(), status text not null default 'draft', notes text);
create table if not exists public.goods_receipt_items (id uuid primary key default gen_random_uuid(), goods_receipt_id uuid not null references public.goods_receipts(id) on delete cascade, purchase_order_item_id uuid not null references public.purchase_order_items(id), ordered_qty numeric(14,2) not null, received_qty numeric(14,2) not null default 0 check(received_qty >= 0), damaged_qty numeric(14,2) not null default 0 check(damaged_qty >= 0), shortage_qty numeric(14,2) generated always as (greatest(ordered_qty - received_qty, 0)) stored);
create table if not exists public.stock_adjustments (id uuid primary key default gen_random_uuid(), item_id uuid not null references public.items(id), warehouse_id uuid not null references public.warehouses(id), quantity_delta numeric(14,2) not null, reason text not null, approved_by uuid references public.profiles(id), created_by uuid not null references public.profiles(id), created_at timestamptz not null default now());
create table if not exists public.deliveries (id uuid primary key default gen_random_uuid(), delivery_no text not null unique, request_id uuid references public.requests(id), source_warehouse_id uuid not null references public.warehouses(id), destination_branch_id uuid references public.branches(id), method text not null check(method in ('pickup','shipment')), courier text, tracking_no text, shipped_at timestamptz, status text not null default 'preparing', proof_path text, created_by uuid not null references public.profiles(id), created_at timestamptz not null default now());
create table if not exists public.delivery_items (id uuid primary key default gen_random_uuid(), delivery_id uuid not null references public.deliveries(id) on delete cascade, item_id uuid not null references public.items(id), quantity numeric(14,2) not null check(quantity > 0), stock_movement_id uuid references public.stock_movements(id));
create table if not exists public.delivery_confirmations (id uuid primary key default gen_random_uuid(), delivery_id uuid not null unique references public.deliveries(id), confirmed_by uuid not null references public.profiles(id), confirmed_at timestamptz not null default now(), note text, proof_path text);
create table if not exists public.damage_reports (id uuid primary key default gen_random_uuid(), report_no text not null unique, item_id uuid not null references public.items(id), asset_id uuid, reporter_id uuid not null references public.profiles(id), branch_id uuid references public.branches(id), severity text not null default 'medium', description text not null, status text not null default 'submitted', photo_path text, created_at timestamptz not null default now());
create table if not exists public.repair_records (id uuid primary key default gen_random_uuid(), damage_report_id uuid not null references public.damage_reports(id), action_type text not null check(action_type in ('repair','replacement','new_procurement','unrepairable')), vendor text, cost numeric(14,2) not null default 0, status text not null default 'pending', notes text, completed_at timestamptz);
create table if not exists public.assets (id uuid primary key default gen_random_uuid(), asset_code text not null unique, name text not null, category text not null, brand text, model text, serial_number text unique, purchase_date date, purchase_price numeric(14,2), supplier_id uuid references public.suppliers(id), branch_id uuid references public.branches(id), condition text not null default 'good', status text not null default 'available', photo_path text, warranty_until date, created_at timestamptz not null default now());
create table if not exists public.asset_assignments (id uuid primary key default gen_random_uuid(), asset_id uuid not null references public.assets(id) on delete cascade, assigned_to uuid references public.profiles(id), assigned_at timestamptz not null default now(), returned_at timestamptz, note text);
create table if not exists public.asset_transfers (id uuid primary key default gen_random_uuid(), asset_id uuid not null references public.assets(id), from_branch_id uuid references public.branches(id), to_branch_id uuid references public.branches(id), requested_by uuid not null references public.profiles(id), approved_by uuid references public.profiles(id), transferred_at timestamptz, status text not null default 'requested');
create table if not exists public.asset_maintenance (id uuid primary key default gen_random_uuid(), asset_id uuid not null references public.assets(id), vendor text, description text not null, cost numeric(14,2) not null default 0, started_at date, completed_at date, status text not null default 'open');
create table if not exists public.notifications (id uuid primary key default gen_random_uuid(), recipient_id uuid not null references public.profiles(id) on delete cascade, title text not null, body text not null, type text not null, reference_type text, reference_id uuid, read_at timestamptz, created_at timestamptz not null default now());

alter table public.profiles enable row level security;
alter table public.requests enable row level security;
alter table public.purchase_orders enable row level security;
alter table public.stock_balances enable row level security;
alter table public.audit_logs enable row level security;
alter table public.branches enable row level security;
alter table public.items enable row level security;
alter table public.suppliers enable row level security;
alter table public.purchase_invoices enable row level security;
alter table public.goods_receipts enable row level security;
alter table public.deliveries enable row level security;
alter table public.assets enable row level security;
alter table public.notifications enable row level security;

create index if not exists requests_status_idx on public.requests(status);
create index if not exists requests_branch_idx on public.requests(branch_id);
create index if not exists purchase_orders_status_idx on public.purchase_orders(status);
create index if not exists purchase_orders_supplier_idx on public.purchase_orders(supplier_id);
create index if not exists stock_movements_item_idx on public.stock_movements(item_id, created_at desc);
create index if not exists audit_logs_entity_idx on public.audit_logs(entity_type, entity_id, created_at desc);
create index if not exists notifications_recipient_idx on public.notifications(recipient_id, read_at, created_at desc);

-- RLS helpers. These functions read the caller's profile without exposing role logic to the browser.
create or replace function public.has_permission(permission_code text)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles p
    join public.role_permissions rp on rp.role_id = p.role_id
    join public.permissions pm on pm.id = rp.permission_id
    where p.id = auth.uid() and p.is_active = true and pm.code = permission_code
  );
$$;

create policy branches_read_authenticated on public.branches for select to authenticated using (true);
create policy items_read_authenticated on public.items for select to authenticated using (true);
create policy suppliers_logistics_read on public.suppliers for select to authenticated using (public.has_permission('manage_procurement'));
create policy requests_read_scoped on public.requests for select to authenticated using (requester_id = auth.uid() or public.has_permission('approve_requests') or public.has_permission('manage_procurement'));
create policy requests_insert_self on public.requests for insert to authenticated with check (requester_id = auth.uid() and public.has_permission('submit_request'));
create policy requests_update_approval on public.requests for update to authenticated using (public.has_permission('approve_requests')) with check (public.has_permission('approve_requests'));
create policy purchase_orders_logistics on public.purchase_orders for all to authenticated using (public.has_permission('manage_procurement')) with check (public.has_permission('manage_procurement'));
create policy invoices_logistics on public.purchase_invoices for all to authenticated using (public.has_permission('manage_procurement')) with check (public.has_permission('manage_procurement'));
create policy receipts_logistics on public.goods_receipts for all to authenticated using (public.has_permission('manage_inventory')) with check (public.has_permission('manage_inventory'));
create policy stock_read_authenticated on public.stock_balances for select to authenticated using (true);
create policy stock_write_logistics on public.stock_balances for update to authenticated using (public.has_permission('manage_inventory')) with check (public.has_permission('manage_inventory'));
create policy deliveries_scoped on public.deliveries for select to authenticated using (public.has_permission('manage_delivery') or public.has_permission('confirm_delivery'));
create policy deliveries_logistics_write on public.deliveries for all to authenticated using (public.has_permission('manage_delivery')) with check (public.has_permission('manage_delivery'));
create policy notifications_own on public.notifications for all to authenticated using (recipient_id = auth.uid()) with check (recipient_id = auth.uid());
