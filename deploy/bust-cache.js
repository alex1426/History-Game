const fs = require("fs");
const p = "c:/Users/JDK/Documents/Game History/build/web/index.html";
let h = fs.readFileSync(p, "utf8");
const v = Date.now();
h = h.replaceAll("index.pck", "index.pck?v=" + v);
h = h.replaceAll("index.wasm", "index.wasm?v=" + v);
if (!h.includes("no-store")) {
	h = h.replace("<head>", "<head>\n\t\t<meta http-equiv=\"Cache-Control\" content=\"no-store\">");
}
fs.writeFileSync(p, h);
console.log("patched", v);
