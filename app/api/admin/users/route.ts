import {NextResponse} from 'next/server';
import {createServerSupabaseClient} from '../../../../lib/supabase/server';
import {createClient} from '@supabase/supabase-js';

export async function POST(request:Request){
 try{
  const session=await createServerSupabaseClient(); const {data:{user}}=await session.auth.getUser();
  if(!user)return NextResponse.json({error:'Sesi login tidak ditemukan'},{status:401});
  const {data:profile}=await session.from('profiles').select('roles(code)').eq('id',user.id).single();
  const role=(profile?.roles as {code?:string}|null)?.code; if(!['admin','super_admin'].includes(role||''))return NextResponse.json({error:'Hanya admin yang dapat membuat user'},{status:403});
  const body=await request.json(); const {email,password,full_name,employee_id,role_id,branch_id,department_id}=body;
  if(!email||!password||!full_name)return NextResponse.json({error:'Email, password, dan nama wajib diisi'},{status:400});
  if(password.length<8)return NextResponse.json({error:'Password minimal 8 karakter'},{status:400});
  const admin=createClient(process.env.NEXT_PUBLIC_SUPABASE_URL!,process.env.SUPABASE_SERVICE_ROLE_KEY!,{auth:{autoRefreshToken:false,persistSession:false}});
  if(!process.env.SUPABASE_SERVICE_ROLE_KEY)return NextResponse.json({error:'SUPABASE_SERVICE_ROLE_KEY belum diatur di server'},{status:500});
  const created=await admin.auth.admin.createUser({email,password,email_confirm:true}); if(created.error)throw created.error;
  const result=await admin.from('profiles').upsert({id:created.data.user.id,full_name,employee_id:employee_id||null,role_id:role_id||null,branch_id:branch_id||null,department_id:department_id||null,is_active:true});
  if(result.error){await admin.auth.admin.deleteUser(created.data.user.id);throw result.error}
  return NextResponse.json({id:created.data.user.id});
 }catch(error){return NextResponse.json({error:error instanceof Error?error.message:'Gagal membuat user'},{status:400})}
}
