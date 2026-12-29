'use strict'
const board = document.getElementById('world')
const post = (event) => window.webkit.messageHandlers.rest.postMessage(event)
let current,
  settings,
  previous = 0,
  started = 0,
  frame = 0,
  pointer = null
window.addEventListener('error', () => post('failed'))

async function begin(options) {
  settings = options
  try {
    const art = {}
    await Promise.all(
      [...places[settings.scene].layers, 'numbers'].map(async (key) => {
        const image = new Image()
        image.src = 'art/' + key + '.png'
        await image.decode()
        art[key] = image
      }),
    )
    current = renderer(board.getContext('2d'), art, settings)
    updateTime(settings.time)
    previous = started = performance.now()
    current.draw(0, 0)
    post('ready')
    schedule()
  } catch {
    post('failed')
  }
}
function updateTime(value) {
  settings.time = value
  current?.updateTime(value)
  board.setAttribute(
    'aria-label',
    places[settings.scene].name +
      '. Break, ' +
      value +
      ' remaining. Press Return or Escape to end the break.',
  )
  if (current) schedule()
}
function schedule() {
  if (!frame) frame = requestAnimationFrame(render)
}
function render(ms) {
  frame = 0
  const delta = max(0, ms - previous)
  if (delta >= 15 || settings.reduced) {
    current.draw(max(0, (ms - started) / 1000), min(delta / 1000, 0.1))
    previous = ms
    if (current.finished) {
      post('done')
      return
    }
  }
  if (!settings.reduced || pointer !== null) schedule()
}

function position(event) {
  const bounds = board.getBoundingClientRect()
  return [
    ((event.clientX - bounds.left) * 480) / bounds.width,
    ((event.clientY - bounds.top) * 300) / bounds.height,
  ]
}
board.onpointerdown = (event) => {
  if (!current || event.button !== 0 || pointer !== null) return
  if (current.down(...position(event))) {
    pointer = event.pointerId
    board.setPointerCapture(pointer)
    previous = performance.now()
    schedule()
  }
}
board.onpointermove = (event) => {
  if (!current || (pointer !== null && event.pointerId !== pointer)) return
  board.style.cursor = current.move(...position(event)) ? 'pointer' : 'default'
  schedule()
}
board.onpointerup = (event) => {
  if (pointer !== event.pointerId) return
  current.up(...position(event))
  pointer = null
  schedule()
}
board.onpointercancel = board.onlostpointercapture = (event) => {
  if (pointer !== event.pointerId) return
  current.cancel()
  pointer = null
  schedule()
}
board.onpointerleave = () => {
  if (pointer === null) current?.move(-100, -100)
}
