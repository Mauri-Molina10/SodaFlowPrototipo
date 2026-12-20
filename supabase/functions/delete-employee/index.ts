import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { corsHeaders } from '../_shared/cors.ts';
const json=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...corsHeaders,'Content-Type':'application/json'}});
Deno.serve(async req=>{
  if(req.method==='OPTIONS')return new Response('ok',{headers:corsHeaders});
  try{
    const url=Deno.env.get('SUPABASE_URL')!,anon=Deno.env.get('SUPABASE_ANON_KEY')!,service=Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const auth=req.headers.get('Authorization')||'';
    const caller=createClient(url,anon,{global:{headers:{Authorization:auth}}});
    const {data:{user},error}=await caller.auth.getUser();
    if(error||!user)return json({error:'Sesión no válida.'},401);
    const admin=createClient(url,service);
    const {data:membership}=await admin.from('company_members').select('company_id,role').eq('user_id',user.id).maybeSingle();
    if(!membership||membership.role!=='owner')return json({error:'Solo el dueño puede eliminar usuarios.'},403);
    const body=await req.json();
    const targetId=String(body.user_id||'');
    if(!targetId||targetId===user.id)return json({error:'No podés eliminar tu propia cuenta desde esta opción.'},400);
    const {data:credential}=await admin.from('employee_login_credentials').select('user_id,company_id').eq('user_id',targetId).eq('company_id',membership.company_id).maybeSingle();
    if(!credential)return json({error:'No se encontró ese empleado en tu distribuidora.'},404);
    const {error:memberDeleteError}=await admin.from('company_members').delete().eq('company_id',membership.company_id).eq('user_id',targetId);
    if(memberDeleteError)return json({error:memberDeleteError.message},400);
    const {error:authDeleteError}=await admin.auth.admin.deleteUser(targetId);
    if(authDeleteError)return json({error:authDeleteError.message},400);
    return json({ok:true});
  }catch(e){return json({error:e.message||'No se pudo eliminar el usuario.'},500)}
});
