import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const cors={ "Access-Control-Allow-Origin":Deno.env.get("VEBHOST_PORTAL_ORIGIN")??"https://ntsakoerol5-hue.github.io","Access-Control-Allow-Headers":"authorization, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json" };
const json=(status:number,body:unknown)=>new Response(JSON.stringify(body),{status,headers:cors});
function pemBytes(pem:string){const body=pem.replace(/-----BEGIN PRIVATE KEY-----|-----END PRIVATE KEY-----|\s/g,"");const raw=atob(body);return Uint8Array.from(raw,c=>c.charCodeAt(0))}
function b64url(value:string|Uint8Array){const bytes=typeof value==="string"?new TextEncoder().encode(value):value;let binary="";bytes.forEach(b=>binary+=String.fromCharCode(b));return btoa(binary).replace(/\+/g,"-").replace(/\//g,"_").replace(/=+$/g,"")}
async function appJwt(appId:string,privateKey:string){const now=Math.floor(Date.now()/1000),head=b64url(JSON.stringify({alg:"RS256",typ:"JWT"})),body=b64url(JSON.stringify({iat:now-30,exp:now+480,iss:appId})),input=head+"."+body;const key=await crypto.subtle.importKey("pkcs8",pemBytes(privateKey),{name:"RSASSA-PKCS1-v1_5",hash:"SHA-256"},false,["sign"]);const sig=new Uint8Array(await crypto.subtle.sign("RSASSA-PKCS1-v1_5",key,new TextEncoder().encode(input)));return input+"."+b64url(sig)}
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return json(405,{error:"Method not allowed"});
 const auth=req.headers.get("Authorization");if(!auth?.startsWith("Bearer "))return json(401,{error:"Sign in to VEBHOST first."});
 const url=Deno.env.get("SUPABASE_URL")!,anon=Deno.env.get("SUPABASE_ANON_KEY")!,service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,appId=Deno.env.get("GITHUB_APP_ID"),privateKey=Deno.env.get("GITHUB_APP_PRIVATE_KEY");
 if(!appId||!privateKey||!url||!anon||!service)return json(503,{error:"GitHub connection is not configured yet."});
 const userClient=createClient(url,anon,{global:{headers:{Authorization:auth}}});
 const {data:{user},error:userError}=await userClient.auth.getUser();if(userError||!user)return json(401,{error:"Your VEBHOST session has expired."});
 let body:{installation_id?:number;state?:string};try{body=await req.json()}catch{return json(400,{error:"Invalid callback data."})}
 const id=Number(body.installation_id),state=String(body.state??"");
 if(!Number.isSafeInteger(id)||id<=0||!/^[a-f0-9]{64}$/.test(state))return json(400,{error:"Invalid GitHub installation response."});
 const digest=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(state)),hash=[...new Uint8Array(digest)].map(b=>b.toString(16).padStart(2,"0")).join("");
 const admin=createClient(url,service);
 const {data:pending}=await admin.from("github_app_pending_states").select("customer_id,expires_at").eq("state_hash",hash).eq("customer_id",user.id).maybeSingle();
 if(!pending||new Date(pending.expires_at).getTime()<Date.now())return json(400,{error:"Connection request expired or does not match your account. Start again."});
 const jwt=await appJwt(appId,privateKey);
 const response=await fetch("https://api.github.com/app/installations/"+id,{headers:{Authorization:"Bearer "+jwt,Accept:"application/vnd.github+json","X-GitHub-Api-Version":"2022-11-28","User-Agent":"VEBHOST-Cloud"}});
 if(!response.ok)return json(403,{error:"Could not verify this installation for VEBHOST."});
 const installation=await response.json(),login=installation?.account?.login,type=installation?.account?.type??"User";
 if(!login||Number(installation.id)!==id)return json(400,{error:"GitHub returned incomplete installation details."});
 const {error}=await admin.from("github_app_connections").upsert({customer_id:user.id,installation_id:id,account_login:login,account_type:type,updated_at:new Date().toISOString()},{onConflict:"installation_id"});
 if(error)return json(500,{error:"Installation verified but could not be saved."});
 await admin.from("github_app_pending_states").delete().eq("state_hash",hash);
 return json(200,{connected:true,account_login:login,account_type:type});
});
