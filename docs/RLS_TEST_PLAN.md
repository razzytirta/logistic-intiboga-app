# RLS smoke test

Jalankan pengujian ini menggunakan akun berbeda setelah migration `0006_master_rls_policies.sql` diterapkan.

## Super Admin

- Dapat membaca dan mengubah profiles, branches, departments, items, suppliers.
- Dapat membaca seluruh requests, purchase orders, receipts, stock, deliveries, assets, repairs, audit logs.

## Admin Logistik

- Dapat mengelola suppliers, items, warehouses, purchase orders, invoices, receipts, deliveries.
- Tidak boleh mengubah role user kecuali permission `manage_users` diberikan.
- Tidak boleh melihat data yang dibatasi bila branch scope diterapkan.

## Admin Persetujuan

- Dapat membaca requests.
- Dapat membuat keputusan approval.
- Tidak dapat membuat purchase order atau mengubah stok.

## Karyawan HO/Cabang

- Dapat membuat request atas identitas sendiri.
- Dapat membaca request sesuai scope user.
- Dapat membaca notifikasi miliknya sendiri.
- Tidak dapat membuat PO, invoice, receipt, stock movement, atau delivery.

## Security checks

- User tanpa login tidak dapat membaca tabel protected.
- User cabang A tidak dapat membaca data cabang B.
- Pemohon tidak dapat menyetujui request miliknya sendiri.
- Stock posting tanpa permission ditolak.
- Duplicate supplier invoice ditolak oleh unique constraint.
- Posting receipt/delivery kedua kali ditolak oleh idempotency constraint.
