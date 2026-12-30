import { createBrowserClient } from '@supabase/ssr';

let toastFetchInstalled = false;
function installToastFetch() {
  if (toastFetchInstalled || typeof window === 'undefined') return;
  toastFetchInstalled = true;
  const originalFetch = window.fetch.bind(window);
  window.fetch = async (input, init) => {
    const method = (init?.method || (input instanceof Request ? input.method : 'GET')).toUpperCase();
    const response = await originalFetch(input, init);
    const url = typeof input === 'string' ? input : input instanceof Request ? input.url : input.toString();
    if (url.includes('/rest/v1/') && ['POST', 'PATCH', 'PUT', 'DELETE'].includes(method)) {
      window.dispatchEvent(new CustomEvent('app-toast', { detail: { message: response.ok ? 'Data berhasil disimpan' : 'Gagal menyimpan data', kind: response.ok ? 'success' : 'error' } }));
    }
    return response;
  };
}

export function createClient() {
  installToastFetch();
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
  );
}
