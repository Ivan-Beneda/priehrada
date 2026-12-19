import {createServer} from 'node:http';
import {readFile,readdir} from 'node:fs/promises';
import {fileURLToPath,pathToFileURL} from 'node:url';
import {join} from 'node:path';

const root = fileURLToPath(new URL('./dist/www/', import.meta.url));
const types = {
  html:'text/html;charset=utf-8',js:'text/javascript;charset=utf-8',css:'text/css;charset=utf-8',
  woff2:'font/woff2',svg:'image/svg+xml',webp:'image/webp',bin:'application/octet-stream',
  txt:'text/plain;charset=utf-8'
};
const allowed = new Map((await readdir(root,{withFileTypes:true}))
  .filter(entry=>entry.isFile() && Object.hasOwn(types,entry.name.split('.').at(-1)))
  .map(entry=>[entry.name,types[entry.name.split('.').at(-1)]]));

export function serve(port = 0) {
  const app = createServer(async (req,res)=>{
    if (!['GET','HEAD'].includes(req.method)) return res.writeHead(405).end();
    try {
      const path = new URL(req.url,'http://127.0.0.1/').pathname;
      const prefix = '/play/priehrada/';
      const file = (path.startsWith(prefix) ? path.slice(prefix.length) : path.slice(1)) || 'index.html';
      if (!allowed.has(file)) return res.writeHead(404).end();
      const body = await readFile(join(root,file));
      res.writeHead(200,{
        'Content-Type':allowed.get(file),'Content-Length':body.length,'X-Content-Type-Options':'nosniff',
        'Cache-Control':'no-cache','Referrer-Policy':'no-referrer'
      });
      return res.end(req.method==='HEAD' ? undefined : body);
    } catch { return res.writeHead(400).end(); }
  });
  return new Promise((ok,fail)=>{
    app.once('error',fail);
    app.listen(port,'127.0.0.1',()=>ok(app));
  });
}
if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  const server = await serve(Number(process.env.PORT ?? '4237'));
  console.log('http://127.0.0.1:'+server.address().port+'/play/priehrada/?lang=sk');
}
