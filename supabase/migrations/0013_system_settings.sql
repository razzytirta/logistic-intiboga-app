create table if not exists public.system_settings (
  id uuid primary key default gen_random_uuid(),
  setting_key text not null unique,
  setting_name text not null,
  setting_value text not null default '',
  category text not null default 'general',
  is_active boolean not null default true,
  updated_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);
alter table public.system_settings enable row level security;
grant select, insert, update, delete on public.system_settings to authenticated;
drop policy if exists settings_read on public.system_settings;
create policy settings_read on public.system_settings for select to authenticated using (true);
drop policy if exists settings_manage on public.system_settings;
create policy settings_manage on public.system_settings for all to authenticated using (public.has_permission('manage_settings')) with check (public.has_permission('manage_settings'));
