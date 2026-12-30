# Checklist Production Logistic Intiboga

## 1. Migrasi Supabase

Jalankan berurutan: `0001` sampai `0013` di Supabase SQL Editor. Pastikan migrasi `0011_prevent_self_approval.sql`, `0012_audit_crud_triggers.sql`, dan `0013_system_settings.sql` ikut dijalankan.

## 2. Role dan RLS

Uji minimal role Admin, Procurement, Warehouse, Approver, dan User biasa. Pastikan user hanya melihat cabangnya, approver tidak dapat menyetujui permintaan sendiri, dan user tanpa permission mendapat error `permission denied`.

## 3. Stok

Uji penerimaan penuh, partial receiving, barang rusak, posting ulang penerimaan, distribusi keluar, stok tidak cukup, dan posting distribusi dua kali. Posting kedua harus ditolak dan tidak membuat movement tambahan.

## 4. Storage

Uji upload invoice, foto penerimaan, foto kerusakan, foto aset, dan bukti distribusi. Pastikan file private dan hanya dapat dibuka melalui signed URL.

## 5. Vercel

Isi `NEXT_PUBLIC_SUPABASE_URL` dan `NEXT_PUBLIC_SUPABASE_ANON_KEY`, deploy dari branch utama, lalu buka `/api/health`. Setelah itu lakukan login dan smoke test semua menu.

## 6. Dependency

Upgrade Next.js major dilakukan terpisah setelah backup branch dan pengujian regresi. Jangan menjalankan `npm audit fix --force` langsung di production.
