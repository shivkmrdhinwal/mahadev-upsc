import { createClient } from '@supabase/supabase-js';
export function json(data,status=200){return new Response(JSON.stringify(data),{status,headers:{'content-type':'application/json','cache-control':'no-store'}})}
export async function clients(request,env){
 const token=(request.headers.get('authorization')||'').replace(/^Bearer\s+/i,'');
 if(!token) throw Object.assign(new Error('Sign in required'),{status:401});
 const userClient=createClient(env.SUPABASE_URL,env.SUPABASE_ANON_KEY,{global:{headers:{Authorization:`Bearer ${token}`}}});
 const {data:{user},error}=await userClient.auth.getUser(token);
 if(error||!user) throw Object.assign(new Error('Invalid session'),{status:401});
 const admin=createClient(env.SUPABASE_URL,env.SUPABASE_SERVICE_ROLE_KEY);
 return {user,userClient,admin};
}
export async function requireAdmin(user,admin){const {data,error}=await admin.from('admin_users').select('user_id').eq('user_id',user.id).maybeSingle();if(error||!data)throw Object.assign(new Error('Admin access required'),{status:403});}
export function basic(env){return 'Basic '+btoa(`${env.RAZORPAY_KEY_ID}:${env.RAZORPAY_KEY_SECRET}`)}
