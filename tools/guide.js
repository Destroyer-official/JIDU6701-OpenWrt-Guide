"use strict";
document.body.classList.add("js");
const el = id => document.getElementById(id);
const chapters = [...document.querySelectorAll("main section")];
const links = [...el("contents").querySelectorAll("a")];
const search = el("search");
function updateSearch() {
  const query = search.value.trim().toLowerCase();
  const results = el("results");
  results.replaceChildren();
  el("contents").hidden = !!query;
  if (!query) return;
  const matches = chapters.filter(s => s.textContent.toLowerCase().includes(query));
  results.append(document.createTextNode(matches.length + " chapters found"));
  matches.forEach(section => {
    const link = links.find(a => a.hash === "#" + section.id).cloneNode(true);
    link.removeAttribute("aria-current");
    results.append(link);
  });
}
search.addEventListener("input", updateSearch);
search.addEventListener("keydown", e => {
  if (e.key === "Escape") {search.value = ""; updateSearch();}
});
function markChapter() {
  const id = location.hash === "#planner" ? "#basics" : location.hash || "#start";
  links.forEach(a => {
    if (a.hash === id) a.setAttribute("aria-current", "location");
    else a.removeAttribute("aria-current");
  });
}
window.addEventListener("hashchange", markChapter);
markChapter();
el("print").onclick = () => window.print();
function range(s) {
  const m = s.trim().match(/^([0-9]{1,3}(?:\.[0-9]{1,3}){3})\/(\d{1,2})$/);
  if (!m || +m[2] > 32) throw Error("Use an IPv4 address and prefix, for example 192.168.1.1/24.");
  const octets = m[1].split(".");
  if (octets.some(x => +x > 255 || String(+x) !== x)) throw Error("Use four decimal octets from 0 to 255 without leading zeros.");
  const ip = octets.reduce((total,x) => total * 256 + Number(x), 0);
  const size = 2 ** (32 - Number(m[2]));
  const first = Math.floor(ip / size) * size;
  return [first, first + size - 1];
}
const dotted = n => [24,16,8,0].map(i => (n >>> i) & 255).join(".");
function compare(e) {
  if (e) e.preventDefault();
  const out = el("answer");
  out.className = "warn";
  try {
    const a = range(el("up").value), b = range(el("lan").value);
    const overlap = a[0] <= b[1] && b[0] <= a[1];
    const result = overlap ? "Overlap. Choose a different routed LAN." : "Separate ranges. No overlap between these two networks.";
    out.textContent = result + "\n" + [a,b].map(x => x.map(dotted).join(" – ")).join("\n");
    if (!overlap) out.className = "ok";
  } catch (err) {out.textContent = err.message;}
}
el("plan").addEventListener("submit", compare);
for (const id of ["up","lan"]) el(id).addEventListener("input", () => {el("answer").textContent = "Check again to update.";});
compare();
