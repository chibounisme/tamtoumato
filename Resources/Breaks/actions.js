'use strict'
const gestures = [
  { hint: 'SPIN THE WINDMILL', points: [[102, 132, 37]] },
  { hint: 'PUNCH THE TICKET', points: [[240, 228, 39, 16]] },
  {
    hint: 'CONNECT THE STARS',
    points: [
      [182, 190, 17],
      [241, 168, 17],
      [298, 193, 17],
    ],
  },
  {
    hint: 'CLOSE BOTH SHUTTERS',
    points: [
      [183, 159, 22],
      [297, 159, 22],
    ],
  },
  { hint: 'HOLD THE CENTRE', points: [[240, 133, 89]] },
  { hint: 'RELEASE THE LANTERN', points: [[240, 207, 22]] },
  {
    hint: 'POP THREE BUBBLES',
    points: [
      [177, 216, 20],
      [242, 207, 17],
      [302, 221, 21],
    ],
  },
  { hint: 'RING THE BELL', points: [[79, 118, 21, 30]] },
]
function Dismissal(id) {
  const spec = gestures[id],
    marks = spec.points.map(() => -1),
    order = []
  let now = 0,
    ended = -1,
    hold = 0,
    pressed = -1,
    hover = -1
  function hit(x, y) {
    return spec.points.findIndex(([u, v, w, h], j) => {
      if (marks[j] >= 0) return false
      return h ? abs(x - u) <= w && abs(y - v) <= h : hypot(x - u, y - v) <= w
    })
  }
  function mark(j) {
    if (j < 0 || ended >= 0 || marks[j] >= 0) return
    marks[j] = now
    order.push(j)
    if (order.length === marks.length) ended = now
  }
  function move(x, y) {
    hover = hit(x, y)
    if (pressed >= 0) {
      if (id === 2 || id === 6) mark(hover)
      if (id === 4 && hover < 0) cancel()
    }
    return hover >= 0
  }
  function down(x, y) {
    if (ended >= 0 || pressed >= 0 || !move(x, y)) return false
    pressed = hover
    if (id === 2 || id === 6) mark(pressed)
    return true
  }
  function cancel() {
    pressed = -1
    hold = 0
  }
  function up(x, y) {
    if (pressed >= 0 && id !== 4 && hit(x, y) === pressed) mark(pressed)
    cancel()
  }
  function advance(seconds) {
    now += seconds
    if (id === 4 && pressed === 0 && ended < 0) {
      hold = min(1, hold + seconds / 0.86)
      if (hold >= 1) mark(0)
    }
  }
  return {
    down,
    move,
    up,
    advance,
    cancel,
    marks,
    order,
    age: (j) => (marks[j] < 0 ? -1 : now - marks[j]),
    get hover() {
      return hover
    },
    get hold() {
      return hold
    },
    get done() {
      return ended >= 0
    },
    get leaving() {
      return ended >= 0 ? now - ended : -1
    },
  }
}
