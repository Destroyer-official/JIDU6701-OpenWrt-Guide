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
const layouts = {
  hotspot: ["Phone hotspot", "hotspot", "Check the IDU has joined the phone on the client radio."],
  gateway: ["Ethernet gateway", "gateway", "Confirm a separate, electrically verified WAN port and upstream lease."],
  bridge: ["Bridged AP", "access-point", "Ensure a single upstream DHCP server and a unique AP management address."]
};
const worksheet = document.createElement("div");
worksheet.className = "worksheet";
worksheet.id = "worksheet";
worksheet.innerHTML = '<h2>My field test</h2><p>Choose a layout. Record only checks you performed. No data is sent or stored. Reloading clears your draft.</p><label>Network layout <select id="profile"></select></label><div id="checks"></div><output id="progress" aria-live="polite"></output><button id="draft" type="button">Save text report</button>';
el("verification").querySelector("small").after(worksheet);
for (const [key, value] of Object.entries(layouts)) el("profile").add(new Option(value[0],key));
const states = {};
function summary() {
  const answers = [...el("checks").querySelectorAll("select")].map(s => s.value);
  const pending = answers.filter(s => s === "Untested").length;
  const failures = answers.filter(s => s === "Failed").length;
  const status = failures ? "Failed" : pending ? "Incomplete" : "Passed";
  el("progress").className = status === "Passed" ? "ok" : "warn";
  el("progress").textContent = status + " · " + pending + " untested · " + failures + " failed";
}
function drawChecks() {
  const key = el("profile").value;
  const items = ["Confirm model and compatible OpenWrt release.", "Verify a private backup.", layouts[key][2],
    "Run the network check and review all results.", "Browse over Ethernet without alternate internet paths.",
    "Browse on a Wi-Fi client with mobile data off.", "Confirm reconnection after an uplink restart."];
  if (!states[key]) states[key] = items.map(() => "Untested");
  const link = document.createElement("a");
  link.href = "#" + layouts[key][1];
  link.textContent = "Open this setup guide";
  el("checks").replaceChildren(link);
  items.forEach((item,i) => {
    const label = document.createElement("label");
    const control = document.createElement("select");
    for (const status of ["Untested","Passed","Failed"]) control.add(new Option(status,status));
    control.value = states[key][i];
    control.onchange = () => {states[key][i] = control.value; summary();};
    label.append(item, control);
    el("checks").append(label);
  });
  summary();
}
el("profile").onchange = drawChecks;
el("draft").onclick = () => {
  const lines = ["JIDU6701 / Guide 2.5 / Self-reported field test", layouts[el("profile").value][0],
    el("progress").textContent, ...[...el("checks").querySelectorAll("label")].map(label =>
    label.querySelector("select").value + " - " + label.firstChild.textContent)];
  const link = document.createElement("a");
  link.href = URL.createObjectURL(new Blob([lines.join("\n")],{type:"text/plain;charset=utf-8"}));
  link.download = "JIDU6701-field-test.txt";
  link.click();
  setTimeout(() => URL.revokeObjectURL(link.href), 2000);
};
drawChecks();
