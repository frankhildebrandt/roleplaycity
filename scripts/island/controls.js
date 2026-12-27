(() => {
  "use strict";
  const byId = id => document.getElementById(id);
  const all = selector => [...document.querySelectorAll(selector)];
  const map = byId("map");
  const bounds = map.getAttribute("viewBox").split(" ").map(Number);
  const home = {x: bounds[0] + bounds[2] / 2, z: bounds[1] + bounds[3] / 2, zoom: 1};
  const markers = new Map(all(".marker").map(item => [item.dataset.key, item]));
  const layers = all("fieldset input");
  const tabs = all("[data-group]");
  const rows = all("[data-target]");
  const parcels = all("[data-lot]");
  const clamp = (v, min, max) => Math.min(max, Math.max(min, v));
  let view = {...home}, scale = 1, selected = "", drag = null, printView = null;

  function draw() {
    const {width, height} = map.getBoundingClientRect();
    if (!width || !height) return;
    scale = Math.min(width / bounds[2], height / bounds[3]) * view.zoom;
    const w = width / scale, h = height / scale;
    const dx = Math.max(0, (bounds[2] - w) / 2), dz = Math.max(0, (bounds[3] - h) / 2);
    view.x = clamp(view.x, home.x - dx, home.x + dx);
    view.z = clamp(view.z, home.z - dz, home.z + dz);
    map.setAttribute("viewBox", [view.x - w / 2, view.z - h / 2, w, h].join(" "));
    map.classList.toggle("movable", view.zoom > 1);
    map.style.setProperty("--primary", Math.max(3.8, scale * 8.6) + "px");
    map.style.setProperty("--secondary", Math.max(1.7, scale * 6.4) + "px");
    const size = clamp(width / 520, .81, 1) / scale;
    for (const item of markers.values()) {
      const {x, z} = item.dataset;
      item.setAttribute("transform", "translate(" + x + " " + z + ") scale(" + size + ")");
      const visible = Math.abs(x - view.x) <= w / 2 && Math.abs(z - view.z) <= h / 2;
      item.setAttribute("tabindex", visible ? "0" : "-1");
    }
    const meters = [2000, 1000, 500, 250, 100, 50, 25, 10].find(m => m * scale <= 100) || 10;
    byId("scale").firstElementChild.textContent = meters >= 1000 ? meters / 1000 + " km" : meters + " m";
    byId("scale").lastElementChild.style.width = meters * scale + "px";
    byId("plus").disabled = view.zoom >= 32;
    byId("minus").disabled = view.zoom <= 1;
  }

  function zoom(factor, offsetX = 0, offsetZ = 0) {
    const next = clamp(view.zoom * factor, 1, 32);
    view.x += offsetX * (1 - view.zoom / next) / scale;
    view.z += offsetZ * (1 - view.zoom / next) / scale;
    view.zoom = next;
    draw();
  }

  function group(key) {
    for (const tab of tabs) {
      const active = tab.dataset.group === key;
      tab.setAttribute("aria-pressed", active);
      byId("list-" + tab.dataset.group).hidden = !active;
    }
  }

  function choose(key, focus = false) {
    selected = key;
    const item = markers.get(key);
    byId("summary").hidden = !!item;
    byId("detail").hidden = !item;
    byId("picker").value = key;
    for (const marker of markers.values()) marker.setAttribute("aria-pressed", marker === item);
    for (const row of rows) row.setAttribute("aria-pressed", key === row.dataset.target);
    for (const lot of parcels) lot.classList.toggle("active", lot.dataset.lot === key);
    if (item) {
      const data = item.dataset;
      const layer = data.size ? "plots" : "stops";
      group(layer);
      layers.find(box => box.value === layer).checked = true;
      byId(layer).style.display = "";
      byId("kind").textContent = data.size ? key + " · " + data.size : "Ort · " + data.terrain;
      byId("name").textContent = data.name;
      byId("description").textContent = (data.size ? "Nutzungsvorschlag · " : "") + data.desc;
      byId("height").textContent = data.height + " ü. Meer" + (data.size ? " · " + data.terrain : "");
      if (focus || view.zoom > 1) {
        view.x = Number(data.x);
        view.z = Number(data.z);
        if (focus) view.zoom = data.size ? 22 : 9.5;
      }
    }
    draw();
  }

  function reset() {
    view = {...home};
    choose("");
  }

  for (const [key, item] of markers) {
    item.onclick = () => choose(key);
    item.onkeydown = event => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        choose(key);
      }
    };
  }
  for (const tab of tabs) tab.onclick = () => group(tab.dataset.group);
  for (const row of rows) row.onclick = () => choose(row.dataset.target);
  for (const lot of parcels) lot.onclick = () => choose(lot.dataset.lot);
  for (const box of layers) {
    box.onchange = () => {
      const layer = byId(box.value);
      layer.style.display = box.checked ? "" : "none";
      if (!box.checked && selected && layer.contains(markers.get(selected))) choose("");
    };
  }
  byId("picker").onchange = event => choose(event.target.value);
  byId("focus").onclick = () => choose(selected, true);
  byId("back").onclick = byId("home").onclick = reset;
  byId("plus").onclick = () => zoom(2);
  byId("minus").onclick = () => zoom(.5);
  byId("city").onclick = () => choose("kai", true);
  map.onkeydown = event => {
    const motion = {ArrowLeft:[-1, 0], ArrowRight:[1, 0], ArrowUp:[0, -1], ArrowDown:[0, 1]}[event.key];
    if (motion) {
      event.preventDefault();
      view.x += motion[0] * 100 / scale;
      view.z += motion[1] * 100 / scale;
      draw();
    } else if (event.key === "+" || event.key === "=") zoom(2);
    else if (event.key === "-") zoom(.5);
    else if (event.key === "Home") reset();
  };
  window.addEventListener("keydown", event => { if (event.key === "Escape") reset(); });
  map.addEventListener("wheel", event => {
    if (!event.ctrlKey && !map.contains(document.activeElement)) return;
    event.preventDefault();
    const box = map.getBoundingClientRect();
    zoom(Math.exp(-event.deltaY * .002), event.clientX - box.left - box.width / 2,
      event.clientY - box.top - box.height / 2);
  }, {passive:false});
  map.onpointerdown = event => {
    if (view.zoom === 1 || event.button || event.target.closest(".marker,[data-lot]")) return;
    drag = {id:event.pointerId, x:event.clientX, z:event.clientY, origin:{...view}};
    map.setPointerCapture(event.pointerId);
    map.classList.add("dragging");
  };
  map.onpointermove = event => {
    if (!drag || drag.id !== event.pointerId) return;
    view.x = drag.origin.x + (drag.x - event.clientX) / scale;
    view.z = drag.origin.z + (drag.z - event.clientY) / scale;
    draw();
  };
  map.onlostpointercapture = () => {
    drag = null;
    map.classList.remove("dragging");
  };
  window.addEventListener("beforeprint", () => {
    printView = {...view};
    view = {...home};
    for (const layer of layers) byId(layer.value).style.display = "";
    draw();
  });
  window.addEventListener("afterprint", () => {
    view = printView || view;
    for (const layer of layers) byId(layer.value).style.display = layer.checked ? "" : "none";
    draw();
  });
  new ResizeObserver(draw).observe(map);
  draw();
})();
