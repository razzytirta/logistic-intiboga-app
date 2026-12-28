export type Role = 'super_admin' | 'admin_logistik' | 'admin_persetujuan' | 'karyawan_ho' | 'karyawan_cabang';
export type Permission = 'manage_users' | 'approve_requests' | 'manage_procurement' | 'manage_inventory' | 'manage_delivery' | 'submit_request' | 'confirm_delivery' | 'view_reports';

export const ROLE_PERMISSIONS: Record<Role, Permission[]> = {
  super_admin: ['manage_users','approve_requests','manage_procurement','manage_inventory','manage_delivery','submit_request','confirm_delivery','view_reports'],
  admin_logistik: ['approve_requests','manage_procurement','manage_inventory','manage_delivery','view_reports'],
  admin_persetujuan: ['approve_requests','view_reports'],
  karyawan_ho: ['submit_request','confirm_delivery'],
  karyawan_cabang: ['submit_request','confirm_delivery'],
};

export function can(role: Role, permission: Permission) { return ROLE_PERMISSIONS[role]?.includes(permission) ?? false; }
