'use strict'
const places = [
  {
    name: 'Cloudbreak',
    layers: ['clouds', 'fields', 'grass'],
    base: '#173857',
    accent: '#88dffa',
    fg: '#fffbe5',
    time: 97,
    size: 1.18,
    pace: 0.88,
  },
  {
    name: 'Last train',
    layers: ['city', 'platform', 'neon'],
    base: '#121e2a',
    accent: '#70e9c0',
    fg: '#c5ffdd',
    time: 99,
    size: 1,
    pace: 0.86,
  },
  {
    name: 'Violet orbit',
    layers: ['nebula', 'saturn', 'port'],
    base: '#221d43',
    accent: '#e094ff',
    fg: '#ffe6ff',
    time: 119,
    size: 1,
    pace: 0.8,
  },
  {
    name: 'Moss hollow',
    layers: ['ridge', 'lodge', 'wood'],
    base: '#432738',
    accent: '#fbc36b',
    fg: '#ffe2a9',
    time: 111,
    size: 0.87,
    pace: 0.87,
  },
  {
    name: 'Event horizon',
    layers: ['deep', 'lens', 'rocks'],
    base: '#1f1220',
    accent: '#ff9545',
    fg: '#ffe7ad',
    time: 139,
    size: 0.89,
    pace: 0.79,
  },
  {
    name: 'Lantern bay',
    layers: ['dusk', 'islands', 'blossom'],
    base: '#481f40',
    accent: '#ff9b69',
    fg: '#ffe8c5',
    time: 108,
    size: 1,
    pace: 0.78,
  },
  {
    name: 'Blue hour',
    layers: ['blue', 'ruins', 'coral'],
    base: '#092741',
    accent: '#62e6da',
    fg: '#bcfff6',
    time: 110,
    size: 1.02,
    pace: 0.77,
  },
  {
    name: 'Sky gardens',
    layers: ['heaven', 'castle', 'mist'],
    base: '#412647',
    accent: '#ffcd88',
    fg: '#fff0d0',
    time: 106,
    size: 1.02,
    pace: 0.76,
  },
]
const type = {
  A: [14, 17, 17, 31, 17, 17, 17],
  B: [30, 17, 17, 30, 17, 17, 30],
  C: [15, 16, 16, 16, 16, 16, 15],
  D: [30, 17, 17, 17, 17, 17, 30],
  E: [31, 16, 16, 30, 16, 16, 31],
  F: [31, 16, 16, 30, 16, 16, 16],
  G: [15, 16, 16, 23, 17, 17, 15],
  H: [17, 17, 17, 31, 17, 17, 17],
  I: [31, 4, 4, 4, 4, 4, 31],
  J: [7, 2, 2, 2, 18, 18, 12],
  K: [17, 18, 20, 24, 20, 18, 17],
  L: [16, 16, 16, 16, 16, 16, 31],
  M: [17, 27, 21, 17, 17, 17, 17],
  N: [17, 25, 25, 21, 19, 19, 17],
  O: [14, 17, 17, 17, 17, 17, 14],
  P: [30, 17, 17, 30, 16, 16, 16],
  Q: [14, 17, 17, 17, 21, 18, 13],
  R: [30, 17, 17, 30, 20, 18, 17],
  S: [15, 16, 16, 14, 1, 1, 30],
  T: [31, 4, 4, 4, 4, 4, 4],
  U: [17, 17, 17, 17, 17, 17, 14],
  V: [17, 17, 17, 17, 17, 10, 4],
  W: [17, 17, 17, 17, 21, 27, 17],
  X: [17, 17, 10, 4, 10, 17, 17],
  Y: [17, 17, 10, 4, 4, 4, 4],
  Z: [31, 1, 2, 4, 8, 16, 31],
}
function Scenery(g, art, entrance) {
  let u, action, left
  const age = (j) => action?.age(j) ?? -1
  function layer(a, b, draw) {
    if (u <= a) return
    g.save()
    g.globalAlpha *= smooth(u, a, b)
    draw()
    g.restore()
  }
  function sky(key, dx, dy) {
    track(key, dx, dy)
    if (u < 0.74) entrance.atmosphere()
  }
  const R = (x, y, w, h, c) => {
    g.fillStyle = c
    g.fillRect(round(x), round(y), round(w), round(h))
  }
  const p = (x, y, c) => R(x, y, 1, 1, c)
  const D = (x, y, w, h, c) => {
    for (let j = -round(h); j <= round(h); j++) {
      let b = floor(w * sqrt(max(0, 1 - (j * j) / max(1, round(h) ** 2))))
      R(x - b, y + j, b * 2 + 1, 1, c)
    }
  }
  const L = (x, y, X, Y, c, k = 1) => {
    let n = max(1, ceilX(max(abs(x - X), abs(y - Y))))
    for (let i = 0; i <= n; i++) R(x + ((X - x) * i) / n, y + ((Y - y) * i) / n, k, k, c)
  }
  const ceilX = Math.ceil
  function hue(x, y, r, c, q) {
    g.save()
    g.globalAlpha *= clamp(q)
    g.globalCompositeOperation = 'lighter'
    let v = g.createRadialGradient(x, y, 0, x, y, r)
    v.addColorStop(0, c)
    v.addColorStop(1, c + '00')
    R(x - r, y - r, 2 * r, 2 * r, v)
    g.restore()
  }
  function label(msg, x, y, col, space = 6, scale = 1) {
    let w = 5 + (msg.length - 1) * space
    for (let n = 0; n < msg.length; n++) {
      const a = type[msg[n]]
      if (!a) continue
      for (let j = 0; j < 7; j++)
        for (let i = 0; i < 5; i++)
          if (a[j] & (16 >> i))
            R(x + (i + n * space - w / 2) * scale, y + (j - 3) * scale, scale, scale, col)
    }
  }
  function border(x, y, w, h, a, b, c, r = 3) {
    R(x + r, y, w - 2 * r, h, a)
    R(x, y + r, w, h - 2 * r, a)
    R(x + r, y + 1, w - 2 * r, h - 2, b)
    R(x + 1, y + r, w - 2, h - 2 * r, b)
    R(x + r, y + 1, w - 2 * r, 1, c)
  }
  const rand = rng(11989),
    table = Array.from({ length: 1024 }, () => rand())
  const h = (i, k = 1) => table[(i * 13 + 173 * k + 25) % 1024]
  const star = (x, y, w, c) => {
    R(x - w, y, w * 2 + 1, 1, c)
    R(x, y - w, 1, w * 2 + 1, c)
  }
  const frac = (v) => v - floor(v)
  function track(layer, dx = 0, dy = 0) {
    g.drawImage(art[layer], dx - 12, dy - 8, 504, 316)
  }
  function blade(x, y, r, a) {
    let u = cos(a),
      v = sin(a)
    L(x, y, x + r * u, y + r * v, '#578da7')
    L(x, y - 1, x + r * u, y - 1 + r * v, '#fffdf3')
    if (r > 18)
      L(
        x + r * 0.28 * u - v,
        y + r * 0.28 * v + u - 1,
        x + r * 0.67 * u - v,
        y + r * 0.67 * v + u - 1,
        '#dffafe',
      )
  }
  function birds(t, x, y, n) {
    for (let i = 0; i < n; i++) {
      let u = x + 11 * i,
        v = y + sin(t * 0.88 + i) * 3 + i * i * 0.71,
        a = round(1.6 * sin(3.2 * t + i * 1.2))
      L(u - 3, v - a, u, v, '#204563')
      L(u, v, u + 3, v - a, '#204563')
    }
  }
  function field(t, dx, dy) {
    sky('clouds', dx * 0.17 - 6 * sin(0.064 * t), dy * 0.12)
    if (u < 0.65) {
      g.save()
      g.globalAlpha *= smooth(u, 0.03, 0.18) * (1 - smooth(u, 0.42, 0.65))
      for (let j = 0; j < 58; j++) {
        const z = h(j),
          a = h(j, 4) * T + u * 4
        let x = 480 * z + 17 * cos(a) + 115 * (u - 0.32)
        let y = 160 + (h(j, 2) - 0.5) * 147 + 18 * sin(a + z * 7)
        R(x, y, 1 + 3 * h(j, 3), 1, '#fffed1')
        p(x + 1, y - 1, '#feffdc')
      }
      hue(141, 147, 102, '#fff6b1', 0.62)
      g.restore()
    }
    layer(0.17, 0.56, () => {
      track('fields', round(dx * 0.41), round(dy * 0.41))
      g.save()
      g.translate(round(dx * 0.41), round(dy * 0.41))
      for (let [x, y, r] of [
        [102, 132, 32],
        [375, 161, 19],
        [417, 161, 14],
        [61, 163, 14],
      ]) {
        for (let i = 0; i < 3; i++)
          blade(x, y, r, x * 1.74 + (T * i) / 3 + t * (0.24 + 2.1 / r) + smooth(left, 0, 1.48) * 5.2)
        D(x, y - 1, 2, 2, '#558daa')
        D(x, y - 1, 1, 1, '#fff6db')
      }
      birds(t, 5 + frac(0.055 + t / 55) * 525, 61, 5)
      g.restore()
    })
    layer(0.36, 0.75, () => {
      track('grass', dx, dy)
      for (let j = 0; j < 152; j++) {
        let x = h(j) * 494,
          y = 222 + h(j, 2) * 64 + sin(x * 0.012 - 1.48) * 14
        let a = 4 + sin(t * 1.45 + x * 0.046) * 3
        L(x + dx, y + dy, x + a + dx, y - 13 + dy, j % 3 ? '#65b842' : '#35934f')
        L(x + a + dx, y - 13 + dy, x + a + 2 + dx, y - 17 + dy, j % 4 ? '#cced6c' : '#fff9ca')
      }
    })
    layer(0.09, 0.32, () => {
      for (let j = 0; j < 26; j++) {
        let x = frac(h(j) + t * (0.008 + h(j, 2) * 0.021)) * 498 - 8,
          y = 194 + h(j, 3) * 53 + sin(t + j) * 9
        R(x, y, 1.5, 1, '#ffffeb')
        p(x - 1, y + 1, '#ffdda7')
      }
    })
  }
  function city(t, dx, dy) {
    sky('city', dx * 0.15, dy * 0.15)
    layer(0.24, 0.57, () => track('platform', dx * 0.44, dy * 0.44))
    layer(0.095, 0.31, () => {
      g.save()
      g.translate(round(dx * 0.44), round(dy * 0.44))
      let lead = frac((t + 4) / 32) * 1780 - 400 + smooth(left, 0, 1.76) * 107
      for (let j = 0; j < 4; j++) {
        let x = round(lead) - j * 141
        if (x > 495 || x < -148) continue
        border(x, 157, 138, 48, '#0d172b', '#36495c', '#a0c3d2')
        R(x + 1, 161, 136, 3, '#dbc19d')
        R(x + 1, 191, 136, 4, '#c65e48')
        for (let i = 0; i < 6; i++) {
          R(x + 5 + i * 22, 165, 19, 23, '#1e2436')
          R(x + 7 + i * 22, 167, 15, 17, '#e0a66c')
          R(x + 7 + i * 22, 168, 15, 3, '#ffdb99')
          if (i % 2 === 0) {
            D(x + 12 + i * 22, 178, 2, 3, '#4d4154')
            R(x + 9 + i * 22, 181, 7, 4, '#4d4154')
          } else R(x + 14 + i * 22, 169, 1, 19, '#8c6960')
        }
        if (j === 0) {
          const lamp = 1 - smooth(u, 0.27, 0.63)
          if (lamp > 0) {
            const v = g.createLinearGradient(x + 137, 0, x + 272, 0)
            v.addColorStop(0, '#ffe0a6bb')
            v.addColorStop(1, '#ffe3c100')
            g.save()
            g.globalAlpha *= lamp
            g.fillStyle = v
            g.beginPath()
            g.moveTo(x + 137, 192)
            g.lineTo(x + 272, 164)
            g.lineTo(x + 272, 219)
            g.lineTo(x + 137, 196)
            g.fill()
            g.restore()
          }
          R(x + 130, 193, 8, 3, '#ffffdf')
          hue(x + 137, 193, 22 + 9 * lamp, '#ffd787', 0.67)
        }
      }
      g.restore()
    })
    layer(0.03, 0.26, () => {
      for (let i = 0; i < 198; i++) {
        let x = h(i) * 515 - 14,
          y = frac(h(i, 2) + t * (0.42 + h(i, 3) * 0.6)) * 287
        L(x - y * 0.054, y, x - y * 0.054 - 1, y + 5, '#9ce0ff40')
      }
    })
    layer(0.33, 0.71, () => {
      track('neon', dx * 0.83, dy * 0.83)
      g.save()
      g.translate(round(dx * 0.83), round(dy * 0.83))
      R(59, 40, 20, 60, '#481c36')
      for (let i = 0; i < 4; i++) label('OPEN'[i], 69, 48 + i * 14, '#ffb585', 6, 1.5)
      hue(68, 66, 40, '#f64f73', 0.18 + 0.06 * sin(t * 3))
      g.restore()
      for (let i = 0; i < 35; i++) {
        let x = h(i) * 461,
          y = 221 + h(i, 4) * 66,
          a = frac(i * 0.614 + t * 0.72)
        if (a < 0.58) R(x - 5 * a, y, 14 * a, 1, '#8dd1ed50')
      }
    })
  }
  function twinkle(t, k, w = 480) {
    for (let i = 0; i < 61; i++) {
      let a = sin(t * 0.84 + i * 67.81),
        x = h(i) * w,
        y = h(i, 3) * 197
      if (a > 0.85) star(x, y, 1, '#f4e2f8')
      if (i % 7 === 0) hue(x, y, 6, '#e9abff', 0.12 + 0.14 * a)
    }
  }
  function orbit(t, dx, dy) {
    sky('nebula', dx * 0.1, dy * 0.1)
    layer(0.04, 0.24, () => twinkle(t))
    if (u < 0.55) {
      g.save()
      g.globalAlpha = smooth(u, 0.025, 0.18) * (1 - smooth(u, 0.26, 0.55))
      for (let j = 0; j < 86; j++) {
        const a = T * h(j, 1) + u * 0.62,
          r = 18 + h(j, 2) * 288
        let x = 409 + r * cos(a),
          y = 82 + r * 0.2 * sin(a) - (x - 409) * 0.355
        if (j % 8 === 0) star(x, y, 2, '#fff5cf')
        else R(x, y, 2, 1, '#ffcced')
      }
      g.restore()
    }
    layer(0.13, 0.52, () => {
      g.save()
      g.translate(240, 115)
      g.scale(1.65, 1)
      const shade = g.createRadialGradient(0, 0, 17, 0, 0, 79)
      shade.addColorStop(0, '#1f163f89')
      shade.addColorStop(1, '#180a3300')
      R(-80, -80, 160, 160, shade)
      g.restore()
      const size = 0.83 + 0.17 * smooth(u, 0.13, 0.72)
      g.save()
      g.translate(409, 82)
      g.scale(size, size)
      g.translate(-409, -82)
      g.drawImage(art.saturn, 120, 0, 384, 316, 108 + dx * 0.32, dy * 0.32 - 8, 384, 316)
      g.restore()
      g.save()
      g.drawImage(art.saturn, 0, 0, 120, 316, dx * 0.32 - 12, dy * 0.32 - 8, 120, 316)
      hue(358, 44, 86, '#ffd4ac', 0.53 * (1 - smooth(u, 0.37, 0.69)))
      g.restore()
    })
    layer(0.09, 0.31, () => {
      let v = frac(t / 24 + 0.05)
      if (v < 0.25) {
        let x = 90 + v * 1080,
          y = 4 + v * 259
        for (let i = 0; i < 15; i++) R(x - 2 * i, y - i * 0.46, 2, 1, i < 4 ? '#fff6df' : '#ffd3e389')
      }
    })
    layer(0.35, 0.72, () => {
      track('port', dx * 0.9, dy * 0.8)
      for (let i = 0; i < 17; i++) {
        let x = frac(i * 0.53 + t * 0.009) * 500 - 10
        R(x, h(i) * 17 + 234, 3, 1, '#f6b1ac')
      }
    })
  }
  function hen(x, y, t, r) {
    g.save()
    g.translate(round(x), round(y))
    g.scale(r, 1)
    D(0, 1, 6, 1, '#1c4d42ac')
    let f = sin(t * 3.4)
    R(-2, -2, 1, 3, '#b26639')
    R(1, -2, 1, f > 0 ? 3 : 2, '#ad6236')
    D(0, -4, 5, 3, '#573b40')
    D(0, -4, 4, 2, '#fff6c9')
    R(-5, -8, 2, 4, '#f9dfbb')
    D(-1, -4, 2, 1, '#deae81')
    let a = sin(t * 1.45) > 0.73 ? 4 : 0
    D(4, -7 + a, 2, 2, '#fff6dd')
    R(3, -10 + a, 3, 2, '#dd4436')
    p(5, -7 + a, '#321d37')
    R(6, -6 + a, 2, 1, '#f9a33c')
    g.restore()
  }
  function woods(t, dx, dy) {
    sky('ridge', dx * 0.1, dy * 0.1)
    if (u < 0.59) {
      g.save()
      g.globalAlpha = smooth(u, 0.02, 0.18) * (1 - smooth(u, 0.35, 0.59))
      for (let i = 0; i < 38; i++) {
        const q = smooth(u, 0.12 + h(i) * 0.11, 0.5 + h(i) * 0.09)
        const x = lerp(480 * h(i, 1) + sin(13 * u + i) * 12, i % 2 ? 183 : 297, q)
        const y = lerp(37 + h(i, 2) * 215 + cos(12 * u + i) * 15, 159, q)
        hue(x, y, 9, '#ffcf6c', 0.5 + 0.19 * cos(14 * u + i))
        R(x, y, 1, 2, '#fffead')
      }
      g.restore()
    }
    layer(0.23, 0.64, () => {
      track('lodge', dx * 0.38, dy * 0.38)
      g.save()
      g.translate(round(dx * 0.38), round(dy * 0.38))
      for (let i = 0; i < 10; i++) {
        let u = frac(i * 0.1 + t * 0.13)
        g.save()
        g.globalAlpha *= 0.39 * (1 - u)
        D(297 - u * 24 + sin(u * 11 + t * 0.6) * 2, 26 - u * 34, 2 + u * 5, 2 + u * 4, '#fff6d0')
        g.restore()
      }
      for (let x of [214, 266]) hue(x, 156, 17, '#ffb044', 0.13 + 0.07 * sin(t * 2 + x))
      for (let i = 0; i < 3; i++) {
        let a = t * (0.28 + i * 0.02) + i
        hen(
          [142, 318, 352][i] + sin(a) * 15,
          [217, 223, 242][i] + sin(a * 0.72) * 6,
          t + i,
          cos(a) > 0 ? 1 : -1,
        )
      }
      g.restore()
    })
    layer(0.31, 0.7, () => track('wood', dx, dy))
    layer(0.025, 0.27, () => {
      for (let i = 0; i < 30; i++) {
        let x = h(i) * 480 + sin(i + t * 0.51) * 6,
          y = h(i, 6) * 144 + 64 + 6 * cos(i + t * 0.51)
        if (abs(x - 240) < 91) continue
        let a = 0.36 + 0.55 * sin(i * 4 + t * 1.86)
        if (a > 0.1) {
          hue(x, y, 6, '#f7ec74', a * 0.55)
          p(x, y, '#fff596')
        }
      }
    })
  }
  function hole(t, dx, dy) {
    sky('deep', dx * 0.16, dy * 0.16)
    layer(0.04, 0.19, () => twinkle(t, 1))
    if (u < 0.7) {
      g.save()
      g.globalAlpha = smooth(u, 0.02, 0.17) * (1 - smooth(u, 0.36, 0.7))
      for (let i = 0; i < 122; i++) {
        const q = frac(h(i, 3) + u * 1.55),
          r = 30 + (1 - q) * 249
        const a = T * h(i, 6) + q * q * 1.48
        const x = r * cos(a),
          y = 0.61 * r * sin(a)
        R(240 + x, 133 + y - x * 0.22, 1 + h(i) * 1.4, 1, '#ffce92')
      }
      g.restore()
    }
    layer(0.09, 0.3, () => {
      const k = (0.025 + 0.975 * smooth(u, 0.12, 0.76)) * (1 - 0.86 * smooth(left, 0, 1.36))
      g.translate(240, 133)
      g.scale(k, k)
      g.translate(-240, -133)
      track('lens', dx * 0.28, dy * 0.28)
      g.save()
      g.translate(round(dx * 0.28), round(dy * 0.28))
      for (let i = 0; i < 64; i++) {
        let a = t * (0.12 + 0.05 * h(i)) + i * 3.739,
          r = 94 + 4 * h(i, 9),
          x = 240 + r * cos(a),
          y = 133 + r * sin(a)
        R(x, y, 1.2, 1, '#fff5c18a')
        if (i % 10 === 0) hue(x, y, 18, '#ff8239', 0.19 + 0.13 * sin(t + i))
      }
      for (let i = 0; i < 145; i++) {
        let x = frac(h(i) + t * (0.018 + 0.011 * h(i, 7))) * 510 - 15,
          d = x - 240
        let y = 132 - 0.217 * d + (i % 2 ? -105 : 92) * exp(-((abs(d) / 91) ** 2.18)) + (h(i, 5) - 0.5) * 11
        if (hypot(d, y - 133) > 94) R(x, y, 1 + 3 * h(i, 2), 1, '#fff6ccac')
      }
      g.restore()
    })
    layer(0.46, 0.83, () => track('rocks', dx + sin(0.1 * t) * 3, dy + sin(0.15 * t) * 2))
  }

  function lantern(x, y, k, q) {
    g.save()
    g.translate(round(x), round(y))
    g.scale(k, k)
    hue(0, 0, 21, '#ff7a3f', 0.34 + 0.1 * sin(q * 2.81))
    D(0, 0, 4, 6, '#9f3341')
    R(-4, -4, 9, 7, '#e65034')
    R(-3, -5, 7, 10, '#f87b3d')
    R(-2, -4, 5, 8, '#ffb447')
    R(-1, -2, 3, 6, '#ffe594')
    R(-2, 5, 5, 1, '#652036')
    g.restore()
  }
  function bay(t, dx, dy) {
    sky('dusk', dx * 0.14, dy * 0.14)
    layer(0.08, 0.34, () => {
      for (let i = 0; i < 125; i++) {
        let u = frac(i * 0.64 + t * 0.015),
          y = 187 + h(i) * 96
        R(91 + u * 48 + sin(t + i) * 6, y, 1 + h(i, 2) * 8, 1, i % 4 ? '#ffae609d' : '#ffe792ad')
      }
    })
    layer(0.28, 0.63, () => track('islands', dx * 0.42, dy * 0.42))
    layer(0.04, 0.33, () => {
      for (let i = 0; i < 27; i++) {
        let u = frac(i * 0.825 + t * (0.012 + h(i) * 0.014)),
          x = h(i, 3) * 461 + 22 * u + 6 * sin(t * 0.4 + i),
          y = 185 - 210 * u
        let k = 0.26 + h(i) * 0.63
        if (abs(x - 240) < 101 && y < 150) k *= 0.34
        lantern(x, y, k, t + i)
        if (y > 110) for (let j = 0; j < 4; j++) R(x + sin(j + t), 194 + j * 3 + (i % 7), 4, 1, '#ffc16990')
      }
    })
    layer(0.39, 0.74, () => track('blossom', dx, dy))
    layer(0.14, 0.4, () => {
      for (let i = 0; i < 27; i++) {
        let u = frac(i * 0.562 + t * (0.023 + h(i) * 0.03))
        let x = h(i, 6) * 473 + u * 84 - 30 + 10 * sin(u * 8 + i)
        R(x, 302 * u, 2, 1 + sin(i + t * 2), '#ffac9c')
      }
    })
  }
  function whale(x, y, t, k) {
    g.save()
    g.translate(round(x), round(y))
    g.scale(k, k)
    let bend = 9 * sin(t * 0.81)
    for (let i = 0; i < 124; i++) {
      let u = i / 124,
        d = pow(u, 1.58) * bend,
        body = pow(max(0.001, sin(u * 2.79 + 0.19)), 0.49) * (25 - 22 * u),
        a = d - sin(u * 3.14) * 5
      if (i < 7) body *= 0.56 + (0.44 * i) / 7
      R(i, a - body, 1, body * 2, '#0e2a45')
      R(i, a - body, 1, 1 + 0.22 * body, '#174963')
      R(i, a - body, 1, 1, '#32929e')
      R(i, a + 0.48 * body, 1, body * 0.38, '#397184')
      if (i < 46 && i % 4 === 0) R(i, a + body * 0.5, 1, body * 0.5, '#82acac')
    }
    for (let j = 0; j < 23; j++) {
      let d = Math.sin((j / 22) * 3.14) * 7
      R(118 + j, bend - j * 0.76 - d, 1, d + 3, '#102e49')
      R(118 + j, bend + j * 0.48, 1, d + 3, '#102e49')
    }
    for (let j = 0; j < 34; j++) {
      let u = j / 34
      R(38 + j, 4 + u * 21 + sin(t * 0.51) * u * 5, 1, 11 * (1 - u) + 1, '#0b233a')
    }
    for (let j = 0; j < 18; j++) p(12 + h(j) * 51, -5 + h(j, 8) * 8, '#437587')
    R(13, 1, 3, 2, '#060e27')
    p(13, 1, '#efecbc')
    g.restore()
  }
  function jelly(x, y, k, t) {
    g.save()
    g.translate(round(x), round(y))
    g.scale(k, k)
    hue(0, 0, 26, '#38f7d7', 0.18)
    D(0, -2, 8, 5, '#3fbdc495')
    L(-8, 0, -5, -5, '#a4fff6')
    L(-5, -5, 2, -7, '#81eadd')
    R(-7, 1, 15, 2, '#98fff4')
    for (let j = -2; j < 3; j++)
      for (let z = 0; z < 16 - abs(j) * 2; z++)
        p(j * 3 + 2 * sin(t * 1.35 + z * 0.3 + j), z + 3, '#6fd7dad9')
    g.restore()
  }
  function sea(t, dx, dy) {
    sky('blue', dx * 0.12, dy * 0.12)
    layer(0.025, 0.22, () => {
      for (let j = 0; j < 18; j++) {
        let x = 30 + h(j) * 420 + 16 * sin(t * 0.21 + j)
        g.save()
        g.globalAlpha *= (0.038 + 0.025 * sin(t * 0.38 + j)) * (1 + 4 * (1 - smooth(u, 0.15, 0.67)))
        g.beginPath()
        g.moveTo(x, 0)
        g.lineTo(x + 2 + 9 * h(j), 0)
        g.lineTo(x + (x - 185) * 0.68 + 18, 183)
        g.lineTo(x + (x - 185) * 0.68, 183)
        const ray = g.createLinearGradient(0, 0, 0, 183)
        ray.addColorStop(0, '#d2ffff')
        ray.addColorStop(1, '#67d4ea00')
        g.fillStyle = ray
        g.fill()
        g.restore()
      }
    })
    layer(0.27, 0.65, () => track('ruins', dx * 0.41, dy * 0.41))
    layer(0.1, 0.38, () => {
      whale(570 - frac(0.36 + t / 72) * 780, 172 + sin(0.33 * t) * 6, t, 1.15)
      for (let i = 0; i < 21; i++) {
        let x = 490 - frac(h(i) * 0.24 + t / 38) * 635,
          y = 57 + 14 * h(i, 2) + 4 * sin(i + t * 0.8)
        D(x, y, 2, 1, '#19506c')
        R(x + 3, y - 1, 1, 3, '#21506e')
      }
      for (let i = 0; i < 9; i++) {
        let x = i % 2 === 0 ? 56 + h(i) * 67 : 408 - h(i) * 52
        jelly(x + 5 * cos(0.46 * t + i), 253 - frac(h(i, 2) + t * 0.02) * 284, 0.42 + h(i), t + i)
      }
    })
    layer(0.39, 0.73, () => track('coral', dx, dy))
    layer(0.035, 0.24, () => {
      for (let i = 0; i < 62; i++) {
        let x = h(i) * 462 + 12 + sin(i + t) * 4,
          y = 290 - frac(i * 0.6139 + t * (0.015 + 0.013 * h(i))) * 296
        if (i % 4 === 0) {
          R(x, y - 2, 2, 1, '#b0f5ffb0')
          R(x - 1, y - 1, 1, 2, '#74fefcab')
          p(x + 2, y, '#6ffbfa99')
        } else p(x, y, '#7ef9f589')
      }
    })
  }
  function balloon(x, y, k) {
    g.save()
    g.translate(round(x), round(y))
    g.scale(k, k)
    D(0, 0, 21, 9, '#683548')
    D(1, -2, 20, 8, '#ffb15c')
    for (let j = -3; j < 4; j++) {
      let r = 7 - abs(j) * 0.89
      D(j * 5, -1, 2, r, j % 2 ? '#ffe39a' : '#e67149')
    }
    R(16, -7, 6, 12, '#8b3a4b')
    R(20, -9, 4, 6, '#ffd591')
    for (let k of [-7, 7]) L(k * 1.7, 5, k, 13, '#702e42')
    R(-9, 11, 18, 5, '#512c43')
    R(-7, 12, 14, 1, '#ffc575')
    g.restore()
  }
  function ferry(t, x = 0, y = 0, k = 1.7, p = 1) {
    const bx = lerp(x, 477 - 560 * frac(0.22 + t / 58), p),
      by = lerp(y, 50 + 7 * sin(t * 0.37), p),
      s = lerp(k, 0.89, p)
    balloon(bx, by, s)
  }
  function skylands(t, dx, dy) {
    sky('heaven', dx * 0.18 + sin(t * 0.06) * 6, dy * 0.18)
    let q = round(dy * 0.44 + 2.5 * sin(t * 0.43))
    layer(0.26, 0.65, () => {
      track('castle', dx * 0.44, q)
      for (let x of [55, 103, 419]) {
        let y = x === 419 ? 127 : 173
        for (let j = 0; j < 40; j++) {
          let f = frac(j * 0.614 + t * 0.54),
            z = (247 - y) * f + y
          R(x + round(dx * 0.44) + h(j) * 6, z + q, 1, 3 + 7 * h(j, 3), j % 3 ? '#fffdec83' : '#85d9cfaf')
        }
      }
    })
    layer(0.055, 0.29, () => {
      ferry(t)
      birds(t, 290 + sin(0.12 * t) * 48, 153, 4)
    })
    layer(0.17, 0.58, () => track('mist', dx + 4 * cos(t * 0.067), dy + 2.1 * cos(t * 0.31)))
  }
  const renderers = [field, city, orbit, woods, hole, bay, sea, skylands]
  function signs(i, x, y, wide) {
    const c = places[i]
    if (i === 1) {
      border(x - 101, y - 48, 202, 88, '#0d1223', '#354650', '#799895')
      border(x - 97, y - 44, 194, 79, '#111d24', '#111c29', '#192b33')
      for (const start of wide ? [-94, -60, -26, 29, 63] : [-80, -44, 12, 48]) {
        let a = x + start
        R(a - 1, y - 26, 33, 54, '#1e3637')
        R(a - 1, y - 26, 33, 1, '#285152')
      }
      for (let j of [-1, 1]) for (let u of [-1, 1]) R(x + j * 97, y + u * 38 - 4, 2, 2, '#94ada6')
    }
    if (i === 3) {
      border(x - 84, y - 35, 168, 63, '#2d2332', '#693b34', '#e49751', 4)
      border(x - 81, y - 31, 162, 56, '#3b2431', '#56302e', '#a45638')
      for (let j = 0; j < 139; j++)
        R(
          x - 78 + floor(h(j) * 143),
          y - 29 + floor(h(j, 4) * 51),
          1 + h(j, 7) * 14,
          1,
          j % 2 ? '#34202d67' : '#ed98502a',
        )
      for (let z of [-1, 1]) for (let j of [-1, 1]) D(x + z * 78, y + j * 24 - 3, 1, 1, '#e7a862')
    }
    if (i === 6) hue(x, y, 87, '#05e7ca', 0.07)
    if (i === 4 || i === 2)
      for (let j of [-1, 1]) {
        let w = i === 4 ? 52 : 75
        R(x + j * w - 5, y - 38, 10, 1, c.accent)
        star(x + j * w, y - 38, 2, c.accent)
      }
  }
  function timecode(i, x, y, clock) {
    const c = places[i],
      wide = clock.value.length === 6
    const s = wide ? c.size * 0.71 : c.size
    const glyphs = clock.value.replace(':', ''),
      was = clock.previous.replace(':', '')
    const title = y - (i === 3 ? 27 : 36 * c.size)
    if (i === 0 || i === 5 || i === 7) border(x - 24, title - 7, 48, 16, c.base, c.base + 'eb', c.accent)
    label('BREAK', x, title, c.fg, 8)
    let centers = wide ? [-78, -44, -10, 44, 78] : [-61, -27, 27, 61]
    if (wide && i === 1) centers = [-111, -63, -15, 63, 111]
    for (let j = 0; j < glyphs.length; j++) {
      const pos = x + centers[j] * s
      let v = glyphs[j],
        scale = 1
      if (i === 1 && clock.flip < 1 && glyphs.length === was.length && v !== was[j]) {
        let f = cos(Math.PI * clock.flip)
        if (f >= 0) v = was[j]
        scale = abs(f)
      }
      if (scale > 0.02)
        g.drawImage(
          art.numbers,
          Number(v) * 46 + 1,
          i * 59 + 1,
          44,
          57,
          round(pos - 22 * s),
          round(y - 29 * s * scale),
          round(44 * s),
          round(57 * s * scale),
        )
      if (i === 2 || i === 4 || i === 6) hue(pos, y, 28, c.accent, 0.1)
    }
    const colon = x + (wide ? (i === 1 ? 17 : 17 * s) : 0)
    for (let j of [-1, 1]) {
      let d = y + j * 9 * s
      if (i === 2 || i === 4) {
        star(colon, d, 4, c.fg)
        hue(colon, d, 10, c.accent, 0.44)
      } else {
        R(colon - 3, d - 3, 7, 7, c.base)
        R(colon - 2, d - 2, 5, 5, c.fg)
        R(colon - 2, d + 2, 5, 1, c.accent)
      }
    }
  }
  function interactions(i, t, xShift, yShift) {
    const spec = gestures[i],
      hot = (j) => action?.hover === j && age(j) < 0
    function marker(x, y, r, j) {
      if (age(j) >= 0) return
      g.save()
      g.globalAlpha *= hot(j) ? 1 : 0.7 + 0.19 * sin(t * 2)
      for (const dir of [-1, 1]) {
        let q = x + dir * (r + (hot(j) ? 0 : 2))
        L(q, y - 2, q - dir * 2, y, '#fff2b2')
        L(q - dir * 2, y, q, y + 2, '#fff2b2')
      }
      g.restore()
    }
    if (i === 0) {
      marker(102 + xShift * 0.41, 132 + yShift * 0.41, 31, 0)
      if (left >= 0)
        for (let j = 0; j < 76; j++) {
          let q = clamp(left * 0.81 - h(j) * 0.27)
          if (q > 0 && q < 1)
            R(
              62 + q * (217 + h(j, 2) * 252),
              90 + 116 * h(j, 3) + 12 * sin(q * 6 + j),
              2 + h(j, 5) * 6,
              1,
              '#fff7c7',
            )
        }
    }
    if (i === 1) {
      const k = smooth(left, 0.15, 0.98),
        fall = smooth(left, 0.38, 1.35)
      g.save()
      g.translate(240 + 12 * fall, 228 + 90 * fall - (hot(0) ? 2 : 0))
      g.rotate(0.17 * fall)
      R(-35, -9, 70, 23, '#070f1a99')
      border(-34, -12, 68, 24, '#08131e', '#efbc72', '#fff3c5')
      R(-31, -9, 46, 18, '#ffe1a8')
      label('EXIT', -9, 0, '#683549', 7)
      for (let j = -10; j <= 10; j += 4) R(17, j, 1, 2, '#6e3728')
      D(25, 0, 5, 5, '#914f33')
      D(25, 0, 4, 4, '#ffc57c')
      if (left >= 0) {
        D(25, 0, 5, 5, '#0e1820')
        D(25 + 18 * k, 67 * k - 14 * sin(Math.PI * k), 4, 4, '#ffdb9e')
      }
      g.restore()
    }
    if (i === 2) {
      const order = action?.order || []
      for (let j = 1; j < order.length; j++) {
        const a = spec.points[order[j - 1]],
          b = spec.points[order[j]]
        const u = smooth(age(order[j]), 0, 0.19)
        L(a[0], a[1], lerp(a[0], b[0], u), lerp(a[1], b[1], u), '#fff0c9')
      }
      for (let j = 0; j < 3; j++) {
        const [x, y] = spec.points[j],
          lit = age(j) >= 0
        hue(x, y, lit ? 22 : 14, lit ? '#ffd68f' : '#bb9afe', hot(j) || lit ? 0.93 : 0.61)
        star(x, y, hot(j) || lit ? 7 : 5, '#fff4da')
        D(x, y, 2, 2, '#fff6dc')
        if (!lit) D(x, y, 1, 1, '#ecd5ff')
      }
    }
    if (i === 3) {
      g.save()
      g.translate(round(xShift * 0.38), round(yShift * 0.38))
      for (let j = 0; j < 2; j++) {
        let x = spec.points[j][0],
          w = round(14 * smooth(age(j), 0, 0.38))
        if (!w) marker(x, 159, 21, j)
        else
          for (let d of [-1, 1]) {
            let u = d === 1 ? x + 14 - w : x - 14
            R(u, 146, w, 26, '#291e2b')
            if (w > 2) {
              R(u + 1, 147, w - 2, 24, '#29504d')
              for (let v = 149; v <= 168; v += 4) R(u + 1, v, w - 2, 1, '#66846a')
              R(u + floor(w / 2), 159, 2, 2, '#ebb069')
            }
          }
      }
      g.restore()
    }
    if (i === 4) {
      let hold = action?.hold || 0
      if (hold > 0 && left < 0) {
        g.beginPath()
        g.arc(240, 133, 86, -T * 0.25, T * (hold - 0.25))
        g.lineWidth = 2
        g.strokeStyle = '#fff4bb'
        g.stroke()
      }
    }
    if (i === 5) {
      let q = smooth(left, 0, 1.66)
      let x = 240 + q * 93,
        y = 207 - 189 * q + 2 * sin(t * 1.48)
      g.save()
      g.globalAlpha *= 1 - smooth(q, 0.8, 1)
      lantern(x, y, (hot(0) ? 2.35 : 2.15) - q * 1.15, t)
      for (let j = 0; j < 4; j++) R(234 + 3 * sin(t + j), 222 + j * 3, 11 - j, 1, '#ffbb6e')
      g.restore()
    }
    if (i === 6) {
      for (let j = 0; j < 3; j++) {
        let [x, y] = spec.points[j],
          a = age(j)
        let r = [11, 8, 13][j] + (hot(j) ? 1 : 0)
        y += 3 * sin(t * 0.85 + j * 3)
        if (a < 0) {
          hue(x, y, r * 1.7, '#55dbe6', 0.24)
          for (let z = 0; z < 48; z++) {
            let q = (z * T) / 48
            R(x + cos(q) * r, y + sin(q) * r, 1, 1, z > 25 ? '#bfffff' : '#4dcbd0')
          }
          R(x - r * 0.48, y - r * 0.72, 4, 1, '#f1fff8')
          R(x - r * 0.66, y - r * 0.55, 2, 2, '#effff5')
          R(x + r * 0.37, y + r * 0.65, 3, 1, '#bdaaff')
        } else if (a < 0.47) {
          let u = a / 0.47
          g.save()
          g.globalAlpha *= 1 - u
          for (let k = 0; k < 10; k++) {
            let b = (k * T) / 10
            R(x + cos(b) * (r + 15 * u), y + sin(b) * (r + 15 * u) - 8 * u, 2, 2, '#dffffa')
          }
          g.restore()
        }
      }
    }
    if (i === 7) {
      const swing = left >= 0 ? 0.75 * sin(left * 12) * exp(-2.2 * left) : sin(t * 1.2) * 0.08
      g.save()
      g.translate(79 + round(xShift * 0.44), 87 + round(yShift * 0.44 + 2.5 * sin(t * 0.43)))
      g.rotate(swing)
      R(-1, 0, 2, 15, '#673946')
      D(0, 15, 6, 6, '#482739')
      R(-6, 15, 13, 9, '#482739')
      R(-9, 23, 19, 3, '#482739')
      R(-5, 13, 10, 10, '#cf7441')
      R(-4, 13, 3, 10, '#ffe29b')
      R(-8, 23, 16, 1, '#ffdc76')
      R(-1, 26, 2, 17, '#8d3630')
      D(0, 44, 3, 4, '#932b36')
      R(-1, 42, 2, 3, '#ffc359')
      g.restore()
      marker(79, 110, 14, 0)
    }
    if (left >= 0.23) return
    const hint = i === 4 && action?.hold > 0 ? 'KEEP HOLDING' : spec.hint
    const w = hint.length * 6 + 16
    g.save()
    g.globalAlpha *= 1 - smooth(left, 0, 0.23)
    border(240 - w / 2, 264, w, 18, places[i].base + 'c9', places[i].base + 'df', places[i].accent + 'a8')
    label(hint, 240, 272, places[i].fg)
    g.restore()
  }

  function paint(id, t, clock, pan, open, input) {
    u = open
    action = input || null
    left = action?.leaving ?? -1
    const q = places[id],
      dx = pan.x + sin(t * 0.18) * 1.8,
      dy = pan.y * 0.62
    g.save()
    g.scale(W / 480, H / 300)
    renderers[id](t, dx, dy)
    {
      const k = [0, 0.44, 0, 0.38, 0.28, 0, 0, 0][id]
      const x = 240 + round(dx * k),
        y = q.time + round(dy * k)
      g.save()
      g.globalAlpha *= 1 - smooth(left, 0, id === 4 ? 0.55 : 1.1)
      layer(id === 3 ? 0.36 : 0.46, 0.75, () => signs(id, x, y, clock.value.length === 6))
      layer(0.63, 0.89, () => timecode(id, x, y, clock))
      g.restore()
      layer(0.8, 1, () => interactions(id, t, dx, dy))
    }
    g.restore()
  }
  return { paint }
}
