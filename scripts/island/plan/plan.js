const el = id => document.getElementById(id)
const select = el('place')
const locations = [...select.options].map(option => {
  const name = option.textContent
  const site = option.dataset
  option.textContent = site.id + ' · ' + name
  const view = site.z > 3000 ? 'port' : Math.abs(site.x) < 400 ? 'city' : 'island'
  return {...site, name, view}
})
const views = {
  city: [63, -22, 615, 385, 50, 'S12'],
  port: [440, 3425, 455, 502, 100, 'S04'],
  island: [0, -1170, 9000, 12600, 2000, 'U01']
}
let current = 'city'
let chosen = locations.find(s => s.id === 'S12')
const fmt = value => String(value).replace('.', ',').replace('-', '−')
const tone = s => s.id.startsWith('S') ? 'var(--town)' : 'var(--rare)'

function svg(tag, attributes, group) {
  const node = document.createElementNS('http://www.w3.org/2000/svg', tag)
  for (const [k,v] of Object.entries(attributes)) node.setAttribute(k, v)
  el(group).append(node)
}

function choose(id, view) {
  chosen = locations.find(s => s.id === id)
  const s = chosen
  current = view || s.view
  select.value = s.id
  el('map').dataset.view = current
  for (const tab of document.querySelectorAll('nav button')) {
    tab.setAttribute('aria-pressed', tab.dataset.view === current)
  }
  el('name').textContent = s.id + ' · ' + s.name
  el('type').textContent = [s.area, s.kind, 'Vorschlag ' + s.phase].join(' · ')
  el('scene').textContent = s.rooms + '. ' + s.scene
  el('coords').textContent = fmt(s.x) + ' / ' + fmt(s.z)
  el('size').textContent = s.w + ' × ' + s.d + ' m'
  el('rise').textContent = fmt(s.rise) + ' m'
  el('angle').textContent = fmt(s.yaw) + '°'
  el('issue').textContent = 'Issue #' + s.issue + ' ↗'
  el('issue').href = 'https://github.com/frankhildebrandt/roleplaycity/issues/' + s.issue
  draw()
}

function draw() {
  const [cx,cz,w,d,bar] = views[current]
  const width = el('map').clientWidth, height = el('map').clientHeight
  const scale = Math.min((width-28)/w, (height-28)/d)
  const left = width/2 - cx*scale, top = height/2 - cz*scale
  el('land').setAttribute('transform', 'translate(' + left + ' ' + top + ') scale(' + scale + ')')
  const meters = bar * scale < 36 ? 2 * bar : bar
  el('scale').textContent = meters >= 1000 ? meters/1000 + ' km' : meters + ' m'
  el('scale').style.width = (meters * scale) + 'px'
  for (const id of ['markers','boxes','leaders','labels']) el(id).replaceChildren()
  const used = []

  function label(x, z, title, angle = 0) {
    const node = document.createElementNS('http://www.w3.org/2000/svg', 'text')
    node.textContent = title
    node.setAttribute('transform','translate(' + (left+x*scale) + ' ' + (top+z*scale) + ') rotate(' + angle + ')')
    el('labels').append(node)
  }
  if (current === 'city') {
    label(6,-42,'Alter Markt')
    if (width > 520) label(-108,-56,'Stadtring West',-90)
    if (width > 520) label(254,14,'Osttor',-11)
  } else if (current === 'port') {
    label(336,3470,'Kaiweg')
    label(420,3395,'Am Fährkai',-90)
  } else {
    label(-1360,-3760,'Hochwald')
    label(-2050,1470,'Westküste')
    label(1390,1700,'Salzmarsch')
  }

  function marker(x, y, label, title, action, point, shift = 0) {
    const active = point === chosen
    const button = document.createElement('button')
    button.className = point ? point.id.startsWith('U') ? 'rare' : '' : 'cluster'
    button.textContent = label
    button.title = button.ariaLabel = title
    button.setAttribute('aria-pressed', active)
    button.onclick = action
    el('markers').append(button)
    const bw = button.offsetWidth/2, bh = button.offsetHeight/2
    const px = left + x*scale, py = top + y*scale
    const bx = Math.max(bw+5, Math.min(width-bw-5, px+shift))
    let by
    for (const dy of [-22,22,-50,50,-78,78,0]) {
      by = Math.max(bh+5, Math.min(height-bh-5, py+dy))
      if (used.every(p => Math.abs(p.x-bx) > p.w+bw+6 || Math.abs(p.y-by) > p.h+bh+6)) break
    }
    used.push({x:bx, y:by, w:bw, h:bh})
    button.style.left = bx + 'px'
    button.style.top = by + 'px'
    svg('line', {x1:px,y1:py,x2:bx,y2:by}, 'leaders')
    svg('circle', {cx:px,cy:py,r:active?5:3, fill:point?tone(point):'#183f3b',stroke:'#fff'}, 'leaders')
  }

  if (current === 'island') {
    marker(15,0,'Altstadt · 13','Zur Altstadt', () => choose('S12'), null,54)
    marker(430,3440,'Hafen · 3','Zum Südhafen', () => choose('S04'), null,44)
  }
  for (const s of locations.filter(s => s.view === current)) {
    const transform = 'translate(' + s.x + ' ' + s.z + ') rotate(' + -s.yaw + ')'
    svg('rect',{x:-s.w/2,y:-s.d,width:s.w,height:s.d,transform,fill:tone(s),
      opacity:s === chosen?1:.6}, 'boxes')
    const shift = s.id === 'U03' ? -32 : s.id === 'U08' ? 26 : 0
    marker(s.x,s.z,s.id,s.id + ' · ' + s.name, () => {
      choose(s.id)
      el('markers').querySelector('[aria-pressed=true]').focus({preventScroll:true})
    },s,shift)
  }
}

select.onchange = () => choose(select.value)
el('prev').onclick = () => choose(locations[(select.selectedIndex+locations.length-1)%locations.length].id)
el('next').onclick = () => choose(locations[(select.selectedIndex+1)%locations.length].id)
for (const tab of document.querySelectorAll('nav button')) {
  tab.onclick = () => choose(views[tab.dataset.view][5])
}
choose(chosen.id)
new ResizeObserver(draw).observe(el('map'))
