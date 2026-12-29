'use strict'
function Entrance(g, make) {
  const w = 240,
    h = 150
  let coverage, ink, field, mode, ox, oy, age
  function prepare(id, x, y) {
    if (!coverage) {
      coverage = make(w, h)
      ink = coverage.getContext('2d').createImageData(w, h)
      field = new Float32Array(w * h)
    }
    const dice = rng(765 + id),
      grid = Array.from({ length: 4096 }, dice)
    function noise(x, y) {
      const a = floor(x),
        b = floor(y),
        s = ease(x - a),
        q = ease(y - b)
      const at = (i, j) => grid[((i + a) & 63) + 64 * ((j + b) & 63)]
      return lerp(lerp(at(0, 0), at(1, 0), s), lerp(at(0, 1), at(1, 1), s), q) - 0.5
    }
    for (let j = 0; j < h; j++)
      for (let i = 0; i < w; i++) {
        const a = i / w,
          b = j / h,
          X = (i - 120) / 90,
          Y = (j - 72) / 65
        let f = 0
        switch (id) {
          case 0:
            f = 0.64 * abs(b - 0.48) + 0.42 * noise(i / 47, j / 12)
            break
          case 1:
            f = 0.28 * abs(b - 0.58) + 0.33 * noise(i / 5, j / 42)
            break
          case 2:
            f = 0.34 * b + 0.36 * noise(i / 54, (j + i * 0.32) / 19)
            break
          case 3:
            f = 0.24 * abs(X) + 0.48 * noise(i / 36, j / 16)
            break
          case 4:
            f = 0.32 * hypot(X, Y) + 0.1 * sin(atan2(Y, X) * 3 + 5 * hypot(X, Y))
            break
          case 5:
            f = 0.49 * abs(b - 0.6) + 0.32 * noise(i / 43, j / 6)
            break
          case 6:
            f = 0.21 * (1 - b) + 0.33 * noise((i - 120) / (9 + b * 14), j / 40)
            break
          case 7:
            f = 0.29 * b + 0.54 * noise(i / 24, j / 12)
            break
        }
        field[j * w + i] =
          0.04 +
          0.28 * clamp(f + 0.05, 0, 1) +
          0.18 * hypot(a - x / 480, (b - y / 300) * 0.7) +
          0.117 * noise(i / 20, j / 14) +
          0.045 * noise(i / 6, j / 4) +
          0.016 * noise(i, j)
      }
    mode = id
    ox = x
    oy = y
  }
  function start(id, u, origin) {
    age = u
    if (u < 0.74 && (mode !== id || ox !== origin.x || oy !== origin.y)) prepare(id, origin.x, origin.y)
  }
  function atmosphere() {
    if (age >= 0.74) return
    const data = ink.data,
      amount = smooth(age, 0, 0.74)
    for (let i = 0; i < field.length; i++) {
      const v = clamp((amount - field[i] + 0.04) / 0.44)
      data[i * 4 + 3] = round(255 * ease(v))
    }
    coverage.getContext('2d').putImageData(ink, 0, 0)
    g.save()
    g.globalCompositeOperation = 'destination-in'
    g.imageSmoothingEnabled = true
    g.drawImage(coverage, 0, 0, 480, 300)
    g.restore()
  }
  function light(id, u, origin, windows) {
    if (u <= 0 || u > 0.57) return
    const k = smooth(u, 0, 0.09) * (1 - smooth(u, 0.12, 0.51)),
      c = places[id].accent
    g.save()
    g.scale(W / 480, H / 300)
    const ox = origin.x,
      oy = origin.y,
      r = 10 + 185 * smooth(u, 0, 0.44)
    g.globalAlpha = 0.6 * k
    const sh = g.createRadialGradient(ox, oy, 0, ox, oy, r)
    sh.addColorStop(0, places[id].fg)
    sh.addColorStop(0.24, c + '88')
    sh.addColorStop(1, c + '00')
    g.fillStyle = sh
    g.fillRect(ox - r, oy - r, 2 * r, 2 * r)
    for (let w of windows) {
      const x = w.x,
        y = w.y
      if (y < 17) continue
      const a = u - 0.06 - (0.14 * hypot(x - ox, y - oy)) / 480
      g.globalAlpha = 0.35 * smooth(a, 0, 0.1) * (1 - smooth(a, 0.1, 0.29))
      const b = min(140, w.w),
        z = x + (w.w - b) * 0.5
      const shine = g.createLinearGradient(z, 0, z + b, 0)
      shine.addColorStop(0, c + '00')
      shine.addColorStop(0.5, c)
      shine.addColorStop(1, c + '00')
      g.fillStyle = shine
      g.fillRect(z, y, b, 1)
    }
    g.restore()
  }
  return { start, atmosphere, light }
}
