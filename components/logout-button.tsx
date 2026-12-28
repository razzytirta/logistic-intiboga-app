'use client';
import { LogOut } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { createClient } from '../lib/supabase/client';
export function LogoutButton(){const router=useRouter(); return <button onClick={async()=>{await createClient().auth.signOut(); router.replace('/login');}} className="mt-5 flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm text-slate-500 hover:bg-red-50 hover:text-red-600"><LogOut size={17}/>Keluar</button>}
