// Dates from the Central Bank's annual calendars. The last column marks mercantile holidays.
const dates = [
  [103,122,"Duruthu"], [115,115,"Tamil Thai Pongal Day",1],
  [201,220,"Navam"], [204,204,"Independence Day",1],
  [215,306,"Mahasivarathri Day"], [302,322,"Medin"],
  [321,310,"Eid al-Fitr (Ramazan Festival)"], [401,420,"Bak"],
  [403,326,"Good Friday"], [413,413,"Sinhala & Tamil New Year’s Eve",1],
  [414,414,"Sinhala & Tamil New Year",1], [501,519,"Vesak"],
  [501,501,"May Day",1], [502,520,"Day after Vesak",1],
  [528,517,"Eid al-Adha (Hadji Festival)"], [530,null,"Adhi Poson"],
  [629,618,"Poson"], [729,718,"Esala"], [826,815,"Milad-Un-Nabi",1],
  [827,816,"Nikini"], [926,915,"Binara"], [1025,1015,"Vap"],
  [1108,1028,"Deepawali Festival"], [1124,1113,"Ill"],
  [1223,1213,"Unduwap"], [1225,1225,"Christmas Day",1]
];
function offline(year) {
  if (year !== 2026 && year !== 2027) return [];
  return dates.filter(row => row[year-2026]).map(row => {
    const n = row[year-2026];
    const poya = !row[2].includes(" ") || row[2] === "Adhi Poson";
    return {month:Math.floor(n/100),day:n%100,name:row[2]+(poya?" Full Moon Poya Day":""),
      types:"Public Holiday · Bank Holiday"+(row[3]?" · Mercantile Holiday":"")};
  });
}
const now = new Date(Date.now()+19800000);
const app = Elm.Main.init({node:document.querySelector("#app"),flags:{
  year:now.getUTCFullYear(),month:now.getUTCMonth()+1,day:now.getUTCDate(),
  dark:localStorage.theme === "dark"
}});
app.ports.theme.subscribe(dark => localStorage.theme = dark?"dark":"light");
app.ports.close.subscribe(() => window.__TAURI__ ? window.__TAURI__.window.getCurrentWindow().close() : window.close());
let pending;
app.ports.loadYear.subscribe(async year => {
  pending?.abort();
  const request = pending = new AbortController();
  const timer = setTimeout(()=>request.abort(),8000);
  const key = "holidays-"+year;
  let holidays = JSON.parse(localStorage.getItem(key)) || offline(year);
  function show(status) {
    if (request === pending) app.ports.loaded.send({year,holidays,status});
  }
  show("Refreshing…");
  try {
    const res = await fetch("https://nivadu.sandaru.one/v1/"+year,{signal:request.signal,cache:"no-store"});
    if (!res.ok) throw Error();
    const data = await res.json();
    if (!data.holidays?.length) throw Error();
    holidays = data.holidays.map(h=>{
      const [y,month,day] = h.date.split("-").map(Number);
      if (year!==y || !(month>=1 && month<=12 && day>=1 && day<=31) ||
          typeof h.name!=="string" || !h.gazette.length) throw Error();
      return {month,day,name:h.name+(h.tentative?" (tentative)":""),
        types:h.gazette.map(t=>t[0].toUpperCase()+t.slice(1)+" Holiday").join(" · ")};
    });
    localStorage.setItem(key,JSON.stringify(holidays));
    show("Holidays updated");
  } catch {
    show(holidays.length?"Offline · Saved holidays":"Holiday data unavailable");
  } finally { clearTimeout(timer); }
});
setInterval(()=>{if(new Date(Date.now()+19800000).getUTCDate()!==now.getUTCDate()) location.reload()},60000);
