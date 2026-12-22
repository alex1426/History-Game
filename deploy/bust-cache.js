const fs = require("fs");
const p = "c:/Users/JDK/Documents/Game History/build/web/index.html";
let h = fs.readFileSync(p, "utf8");
const v = Date.now();
h = h.replaceAll("index.pck", "index.pck?v=" + v);
h = h.replaceAll("index.wasm", "index.wasm?v=" + v);
if (!h.includes("no-store")) {
	h = h.replace("<head>", "<head>\n\t\t<meta http-equiv=\"Cache-Control\" content=\"no-store\">");
}
h = h.replace("<title>Memoria de Fuego</title>", "<title>Memoria de Fuego v" + v + "</title>");
const fsBtn = `
<style>
#mdf-fs{position:fixed;z-index:2147483647;left:8px;bottom:8px;padding:8px 12px;font:14px/1.2 sans-serif;background:#1a1814;color:#f0d070;border:1px solid #c9a24a;border-radius:6px;}
#mdf-fs:active{background:#3a3428;}
</style>
<button id="mdf-fs" type="button">Pantalla completa</button>
<script>
(function(){
  var b=document.getElementById("mdf-fs");
  if(!b)return;
  function label(){b.textContent=document.fullscreenElement?"Salir":"Pantalla completa";}
  document.addEventListener("fullscreenchange",label);
  b.addEventListener("click",function(e){
    e.preventDefault();
    e.stopPropagation();
    var el=document.documentElement;
    try{
      if(!document.fullscreenElement){
        var req=el.requestFullscreen||el.webkitRequestFullscreen;
        if(req)req.call(el);
        if(screen.orientation&&screen.orientation.lock)screen.orientation.lock("landscape").catch(function(){});
      }else{
        var ex=document.exitFullscreen||document.webkitExitFullscreen;
        if(ex)ex.call(document);
      }
    }catch(err){}
    setTimeout(label,200);
  },{passive:false});
})();
</script>
`;
if (!h.includes('id="mdf-fs"')) {
	h = h.replace("</body>", fsBtn + "\n</body>");
}
fs.writeFileSync(p, h);
console.log("patched", v);
