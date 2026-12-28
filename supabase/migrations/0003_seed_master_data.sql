-- Seed data master yang aman dijalankan berulang kali.
insert into public.roles (code, name) values
  ('super_admin','Super Admin'), ('admin_logistik','Admin Logistik'),
  ('admin_persetujuan','Admin Persetujuan'), ('karyawan_ho','Karyawan HO'),
  ('karyawan_cabang','Karyawan Cabang')
on conflict (code) do update set name = excluded.name;

insert into public.permissions (code, name) values
  ('manage_users','Mengelola pengguna'), ('approve_requests','Menyetujui permintaan'),
  ('manage_procurement','Mengelola procurement'), ('manage_inventory','Mengelola inventory'),
  ('manage_delivery','Mengelola distribusi'), ('submit_request','Mengajukan kebutuhan'),
  ('confirm_delivery','Mengonfirmasi penerimaan'), ('view_reports','Melihat laporan')
on conflict (code) do update set name = excluded.name;

insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r cross join public.permissions p
where r.code = 'super_admin' on conflict do nothing;
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r cross join public.permissions p
where r.code = 'admin_logistik' and p.code in ('approve_requests','manage_procurement','manage_inventory','manage_delivery','view_reports') on conflict do nothing;
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r cross join public.permissions p
where r.code = 'admin_persetujuan' and p.code in ('approve_requests','view_reports') on conflict do nothing;
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r cross join public.permissions p
where r.code in ('karyawan_ho','karyawan_cabang') and p.code in ('submit_request','confirm_delivery') on conflict do nothing;

insert into public.departments (name) values
  ('Logistik'), ('Keuangan'), ('Human Resources'), ('Operasional'), ('IT')
on conflict (name) do nothing;

insert into public.branches (code, name, region) values
  ('HO-BJM','Head Office Banjarmasin','Kalimantan Selatan'),
  ('CB-BJB','Cabang Banjarbaru','Kalimantan Selatan'),
  ('CB-SMP','Cabang Sampit','Kalimantan Tengah'),
  ('CB-SMD','Cabang Samarinda','Kalimantan Timur')
on conflict (code) do update set name = excluded.name, region = excluded.region;

insert into public.items (code, name, category, unit, minimum_stock) values
  ('ITM-A4-80','Kertas A4 80gsm','ATK','rim',50),
  ('ITM-TNR-136','Toner HP 136A','IT','unit',5),
  ('ITM-AM-600','Air Mineral 600ml','Operasional','dus',20)
on conflict (code) do update set name = excluded.name, category = excluded.category, unit = excluded.unit, minimum_stock = excluded.minimum_stock;

insert into public.suppliers (code, name, email, is_active) values
  ('SUP-001','PT Sumber Kertas','supplier@sumberkertas.co.id',true),
  ('SUP-002','CV Berkah Pangan','sales@berkahpangan.co.id',true),
  ('SUP-003','PT Kemasindo Jaya','info@kemasindo.co.id',true)
on conflict (code) do update set name = excluded.name, email = excluded.email, is_active = excluded.is_active;

insert into public.warehouses (code, name, is_central, is_active)
values ('WH-HO-001','Gudang Pusat HO',true,true)
on conflict (code) do update set name = excluded.name, is_central = excluded.is_central, is_active = excluded.is_active;
