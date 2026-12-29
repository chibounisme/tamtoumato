const W = 1280,
  H = 800,
  T = 2 * Math.PI
const { round, cos, sin, abs, sqrt, atan2, exp, max, min, floor, hypot, pow } = Math
const clamp = (v, a = 0, b = 1) => max(a, min(b, v)),
  lerp = (a, b, t) => a + (b - a) * t,
  ease = (x) => x * x * (3 - 2 * x),
  ramp = (x, y, z) => clamp((x - y) / (z - y)),
  smooth = (x, y, z) => ease(ramp(x, y, z))
function rng(seed) {
  let i = seed
  return () => (i = (Math.imul(i, 1664525) + 1013904223) >>> 0) / 4294967296
}

function makeCanvas(width, height) {
  const canvas = document.createElement('canvas')
  canvas.width = width
  canvas.height = height
  return canvas
}

function renderer(context, art, settings, make = makeCanvas) {
  const { scene, origin, windows, animate, reduced } = settings
  const entrance = Entrance(context, make)
  const scenery = Scenery(context, art, entrance)
  const action = Dismissal(scene)
  const clock = { value: settings.time, previous: settings.time, flip: 1 }
  const pan = { x: 0, y: 0 },
    target = { x: 0, y: 0 }
  let progress = animate && !reduced ? 0 : 1

  function updateTime(value) {
    if (value === clock.value) return
    clock.previous = clock.value
    clock.value = value
    clock.flip = reduced ? 1 : 0
  }
  function move(x, y) {
    target.x = clamp((x - 240) * 0.018, -4.5, 4.5)
    target.y = clamp((y - 150) * 0.018, -3, 3)
    return progress >= 0.94 && action.move(x, y)
  }
  function draw(t, dt) {
    action.advance(dt)
    progress = animate && !reduced ? clamp((t * places[scene].pace) / 6.08) : 1
    const k = reduced ? 0 : 1 - exp(-2.18 * dt)
    pan.x = lerp(pan.x, target.x, k)
    pan.y = lerp(pan.y, target.y, k)
    clock.flip = min(1, clock.flip + dt / 0.23)
    context.save()
    context.imageSmoothingEnabled = false
    context.clearRect(0, 0, W, H)
    entrance.start(scene, progress, origin)
    scenery.paint(scene, reduced ? 11 : t, clock, pan, progress, action)
    entrance.light(scene, progress, origin, windows)
    if (action.done) {
      const fade = reduced ? 1 : smooth(action.leaving, 0.55, 1.72)
      context.globalCompositeOperation = 'destination-in'
      context.globalAlpha = 1 - fade
      context.fillStyle = '#000'
      context.fillRect(0, 0, W, H)
    }
    context.restore()
  }
  return {
    updateTime,
    draw,
    move,
    down: (x, y) => progress >= 0.94 && action.down(x, y),
    up: action.up,
    cancel: action.cancel,
    get finished() {
      return action.done && (reduced || action.leaving >= 1.72)
    },
  }
}
