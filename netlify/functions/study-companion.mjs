import {handler} from '../lib/study-companion.cjs';
export default async request=>{
  const result=await handler({
    httpMethod:request.method,
    headers:Object.fromEntries(request.headers),
    body:request.method==='POST' ? await request.text() : ''
  });
  return new Response(result.statusCode===204 ? null : result.body,{status:result.statusCode,headers:result.headers});
};
