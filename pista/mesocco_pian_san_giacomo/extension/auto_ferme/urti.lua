-- URTI: che cosa succede quando un'auto vera e un veicolo della pista si scontrano.
-- Misurato nel gioco: CSP si accorge del contatto con un decimo di secondo di ritardo, quando le due carrozzerie sono gia' una dentro l'altra per
-- oltre un metro; poi le separa come capita (in alto, con giri di 20 rad/s). Percio':
--   1. l'urto si PREVEDE: le due sagome, viste dall'alto, si fanno avanzare di un fotogramma; se stanno per toccarsi la spinta si calcola qui, con le
--      masse vere, e si da' alle due auto un attimo prima che si compenetrino. CSP trova due corpi che gia' si allontanano e non ha niente da fare.
--   2. DOPO l'urto il corpo resta di CSP (muri, guardrail, terreno, altre auto), ma molle, gomme e freni si risolvono qui come velocita', non come
--      forze: il risultato e' lo stesso a 20 o a 140 fotogrammi al secondo e non puo' scoppiare.
-- I corpi si creano liberi (mai semi-dinamici): misurato nel gioco, un corpo che ha seguito una posa come semi-dinamico non si riesce piu' a liberare a
-- comando, mentre uno creato libero si spegne, si riaccende e si riusa sempre con setEnabled e setInWorld.
-- Assi: x a sinistra, y in alto, z avanti (terna destra). Velocita' angolari con la regola della mano destra: v = w x r.
local U = {}
local sqrt, abs, min, max = math.sqrt, math.abs, math.min, math.max
local GIU = vec3(0, -1, 0)
local G = 9.81

---------------------------------------------------------------------------------------------------------------------------------- 1. previsione
-- sagoma dall'alto: centro x z, direzione avanti fx fz, mezza lunghezza a, mezza larghezza b, velocita' vx vz, giro w, massa kg, inerzia I
local A, B = {}, {}
local function sagoma(S, x, z, fx, fz, a, b, vx, vz, w, kg)
  local n = 1 / max(1e-6, sqrt(fx * fx + fz * fz))
  S.x, S.z, S.fx, S.fz, S.a, S.b, S.vx, S.vz, S.w, S.kg, S.I = x, z, fx * n, fz * n, a, b, vx, vz, w, kg, kg * (a * a + b * b) / 3
end
local function mezza(S, nx, nz) return S.a * abs(S.fx * nx + S.fz * nz) + S.b * abs(S.fz * nx - S.fx * nz) end      -- quanto sporge lungo n

-- quando si toccano, da adesso a T secondi? Restituisce tempo e normale (da B verso A); nil se non si toccano o si stanno allontanando
local DENTRO = 0                                                      -- di quanto sono gia' sovrapposte (m)
local function quando(T)
  local dx, dz, vx, vz = A.x - B.x, A.z - B.z, A.vx - B.vx, A.vz - B.vz
  local entra, esce, nx, nz, chi = -1e9, 1e9, nil, nil, nil
  local poco, px, pz, pchi = -1e9, nil, nil, nil                      -- asse con la sovrapposizione minore
  for i = 1, 4 do
    local S = i < 3 and A or B
    local x, z = S.fx, S.fz; if i % 2 == 0 then x, z = S.fz, -S.fx end
    local d, v = dx * x + dz * z, vx * x + vz * z
    if d < 0 then d, v, x, z = -d, -v, -x, -z end
    local ingombro = mezza(A, x, z) + mezza(B, x, z)
    local luce = d - ingombro                                         -- positiva = c'e' ancora spazio lungo questo asse
    local e, u                                                        -- istanti in cui le due ombre su questo asse cominciano e smettono di sovrapporsi (negativi = nel passato)
    if abs(v) < 1e-4 then if luce > 0 then return nil end; e, u = -1e8, 1e8
    elseif v < 0 then e, u = luce / -v, (d + ingombro) / -v
    else if luce > 0 then return nil end; e, u = -1e8, -luce / v end
    if e > entra then entra, nx, nz, chi = e, x, z, S end
    if u < esce then esce = u end
    if luce > poco then poco, px, pz, pchi = luce, x, z, S end
  end
  DENTRO = max(0, -poco)
  if entra > esce or entra > T or not nx then return nil end
  if poco <= 0 and -(vx * nx + vz * nz) < 1.5 then nx, nz, chi = px, pz, pchi end      -- piano e gia' a contatto: ci si separa per la via piu' corta
  if vx * nx + vz * nz > -.05 and DENTRO < .06 then return nil end
  return max(0, entra), nx, nz, chi
end

-- punto di contatto all'istante t: gli spigoli dell'uno piu' vicini alla faccia dell'altro
local function punto(t, nx, nz, chi)
  local X, Y, s = chi, chi == A and B or A, chi == A and 1 or -1      -- X ha la faccia, Y gli spigoli; s: verso della normale vista da Y
  local yx, yz, xx, xz = Y.x + Y.vx * t, Y.z + Y.vz * t, X.x + X.vx * t, X.z + X.vz * t
  local tx, tz = nz, -nx
  local m = -1e9
  for i = 0, 3 do
    local a, b = i < 2 and Y.a or -Y.a, i % 2 == 0 and Y.b or -Y.b
    m = max(m, s * ((Y.fx * a + Y.fz * b) * nx + (Y.fz * a - Y.fx * b) * nz))
  end
  local q0, q1 = 1e9, -1e9
  for i = 0, 3 do
    local a, b = i < 2 and Y.a or -Y.a, i % 2 == 0 and Y.b or -Y.b
    local px, pz = Y.fx * a + Y.fz * b, Y.fz * a - Y.fx * b
    if s * (px * nx + pz * nz) > m - .22 then local q = (yx + px) * tx + (yz + pz) * tz; q0, q1 = min(q0, q), max(q1, q) end
  end
  local c, e = xx * tx + xz * tz, mezza(X, tx, tz)
  q0, q1 = max(q0, c - e), min(q1, c + e)
  local q = (q0 + q1) * .5
  local n = yx * nx + yz * nz + s * m
  return nx * n + tx * q, nz * n + tz * q
end

-- urto fra l'auto vera c e il veicolo P (modello m) nei prossimi T secondi? Restituisce nil, oppure la tabella R con le velocita' di dopo
local R = {}
function U.prevedi(c, P, m, T)
  local p, o = P.m.position, c.position
  if abs(o.y - p.y - m.y0) > 1.4 then return nil end
  local l, k, h, z = P.m.look, c.look, c.aabbSize, c.aabbCenter
  if (o.x - p.x) ^ 2 + (o.z - p.z) ^ 2 > (4 + m.av + m.di + 60 * T) ^ 2 then return nil end
  local s = c.side
  sagoma(A, o.x + k.x * z.z + s.x * z.x, o.z + k.z * z.z + s.z * z.x, k.x, k.z, max(1.2, h.z * .5 - .03), max(.6, h.x * .5 - .06), c.velocity.x, c.velocity.z, c.angularVelocity.y, max(300, c.mass))
  local q = (m.av - m.di) * .5
  local vx, vz, w
  if P.urtata then vx, vz, w = P.vx or 0, P.vz or 0, P.wy or 0 else local v = P.parcheggiata and 0 or P.vel or 0; vx, vz, w = l.x * v, l.z * v, 0 end
  sagoma(B, p.x + l.x * q, p.z + l.z * q, l.x, l.z, (m.av + m.di) * .5 - .03, m.w * .97, vx, vz, w, m.kg)
  local t, nx, nz, chi = quando(T)
  if not t then return nil end
  local x, zz = punto(t, nx, nz, chi)
  local ax, az, bx, bz = x - (A.x + A.vx * t), zz - (A.z + A.vz * t), x - (B.x + B.vx * t), zz - (B.z + B.vz * t)
  -- velocita' relativa nel punto (w x r, con w verticale: (w rz, -w rx))
  local rx, rz = A.vx + A.w * az - B.vx - B.w * bz, A.vz - A.w * ax - B.vz + B.w * bx
  local vn = rx * nx + rz * nz
  local stacca = min(1.2, max(0, DENTRO - .06) * 5)                   -- se sono una dentro l'altra si allontanano con dolcezza
  if vn > stacca - .05 or vn > -.3 and stacca == 0 then return nil end
  local function rigida(ux, uz) local a, b = az * ux - ax * uz, bz * ux - bx * uz; return 1 / A.kg + 1 / B.kg + a * a / A.I + b * b / B.I end
  local e = .10 + .20 / (1 + .15 * vn * vn)                          -- piano rimbalza un poco, forte si accartoccia
  local j = (max(-e * min(0, vn), stacca) - vn) / rigida(nx, nz)
  local tx, tz = nz, -nx; local vt = rx * tx + rz * tz
  local jt = max(-.35 * j, min(.35 * j, -vt / rigida(tx, tz)))        -- lamiera contro lamiera
  local Jx, Jz = nx * j + tx * jt, nz * j + tz * jt
  R.t, R.x, R.z, R.nx, R.nz, R.colpo, R.dentro, R.jx, R.jz = t, x, zz, nx, nz, -vn, DENTRO, Jx, Jz
  R.ax, R.az, R.aw = A.vx + Jx / A.kg, A.vz + Jz / A.kg, A.w + (az * Jx - ax * Jz) / A.I
  R.bx, R.bz, R.bw = B.vx - Jx / B.kg, B.vz - Jz / B.kg, B.w - (bz * Jx - bx * Jz) / B.I
  R.dv, R.dw, R.IA = sqrt(Jx * Jx + Jz * Jz) / A.kg, R.aw - A.w, A.I
  return R
end

-- da' il colpo al veicolo: da qui in poi e' un corpo vero, con le velocita' calcolate
local V, W = vec3(), vec3()
function U.colpisci(P, r)
  local b = P.corpo.b
  if not (P.urtata and not P.ferma) then b:setEnabled(true); P.vy, P.wx, P.wz = 0, 0, 0 end
  P.vx, P.vz, P.wy = r.bx, r.bz, max(-6, min(6, r.bw))
  P.insisti, P.compenso = 2, nil                                      -- la fisica gira in un altro filo: per due fotogrammi vale quello che si e' deciso qui
  b:setVelocity(V:set(P.vx, P.vy + .1, P.vz)); b:setAngularVelocity(W:set(P.wx, P.wy, P.wz))
end

-- e all'auto vera. PASSO = quanto dura una forza data con physics.addForce: un solo passo della fisica (misurato)
local PASSO = .003
function U.rincula(i, c, r)
  if c.isRemote or r.dv < .02 then return false end
  if r.dv < 1.2 then                                                  -- strusciate e spinte: una forza nel punto di contatto
    physics.addForce(i, V:set(r.x, c.position.y + .4, r.z), false, W:set(r.jx / PASSO, 0, r.jz / PASSO), false)
    return true
  end
  physics.setCarVelocity(i, V:set(r.ax, c.velocity.y, r.az))
  -- colpo fuori centro: anche l'auto vera si gira. Una coppia di forze davanti e dietro
  local g = max(-2.5, min(2.5, r.dw * .8))
  if abs(g) > .15 then
    local f = r.IA * g / (2 * 1.2 * PASSO)
    physics.addForce(i, V:set(0, .3, 1.2), true, W:set(f, 0, 0), true)
    physics.addForce(i, V:set(0, .3, -1.2), true, W:set(-f, 0, 0), true)
  end
  return true
end

-------------------------------------------------------------------------------------------------------------------------------- 2. dopo l'urto
-- sospensioni per chilo di veicolo: rigidezza (1/s2), smorzamento (1/s), affondamento da fermo (m); aderenza delle gomme; giri massimi (rad/s)
local MOLLA, SMORZA, ADERENZA = 280, 17, .85
local AFFONDA = G / MOLLA
local BECCHEGGIO, ROLLIO, IMBARDATA, SALITA = 1.8, 1.8, 6, 2.5

local ALTO = 1.6                                                      -- da quanto sopra il suolo partono i raggi delle ruote
-- Un'auto urtata resta sulle ruote. Misurato nel gioco: per separare le due carrozzerie CSP spinge in alto quella col muso piu' alto e in un secondo la mette
-- in piedi. Oltre pochi gradi dal suolo (seno dell'angolo) il giro si inverte e la riporta giu'.
local IMPENNATA, INCLINATA, RADDRIZZA = .09, .16, 2.4
local suolo, sotto = vec3(0, 1, 0), vec3()
local ruote = {}; for i = 1, 4 do ruote[i] = { p = vec3(), n = vec3(), k = vec3() } end
local Q = {}                                                          -- stato del corpo mentre si risolve: velocita', giri, assi, inerzie inverse
-- risposta (per chilo) a una spinta unitaria lungo (nx, ny, nz) nel punto r: riempie d con il braccio e il giro prodotto, restituisce la massa apparente
local function riga(d, rx, ry, rz, nx, ny, nz)
  local tx, ty, tz = ry * nz - rz * ny, rz * nx - rx * nz, rx * ny - ry * nx
  local s, u, l = Q.s, Q.u, Q.l
  local a, b, c = (tx * s.x + ty * s.y + tz * s.z) * Q.i1, (tx * u.x + ty * u.y + tz * u.z) * Q.i2, (tx * l.x + ty * l.y + tz * l.z) * Q.i3
  d.nx, d.ny, d.nz, d.tx, d.ty, d.tz = nx, ny, nz, tx, ty, tz
  d.gx, d.gy, d.gz = s.x * a + u.x * b + l.x * c, s.y * a + u.y * b + l.y * c, s.z * a + u.z * b + l.z * c
  d.m = 1 + tx * d.gx + ty * d.gy + tz * d.gz
  d.f = 0
end
local function vel(d) return Q.vx * d.nx + Q.vy * d.ny + Q.vz * d.nz + Q.wx * d.tx + Q.wy * d.ty + Q.wz * d.tz end
local function spingi(d, f)
  Q.vx, Q.vy, Q.vz = Q.vx + d.nx * f, Q.vy + d.ny * f, Q.vz + d.nz * f
  Q.wx, Q.wy, Q.wz = Q.wx + d.gx * f, Q.wy + d.gy * f, Q.wz + d.gz * f
end
local function limite(v, m) return max(-m, min(m, v)) end

-- un fotogramma del veicolo urtato. Aggiorna P (posa, molle, ruote, velocita'); freno = ruote bloccate
function U.passo(P, m, dt, freno)
  local b = P.corpo.b
  local h = min(max(dt, .002), .06)
  local M = P.m; M:set(b:getTransformation())
  local s, u, l, o = M.side, M.up, M.look, M.position
  if (P.insisti or 0) > 0 then P.insisti = P.insisti - 1; Q.vx, Q.vy, Q.vz, Q.wx, Q.wy, Q.wz = P.vx, P.vy, P.vz, P.wx, P.wy, P.wz
  else local v, w = b:getVelocity(), b:getAngularVelocity(); Q.vx, Q.vy, Q.vz, Q.wx, Q.wy, Q.wz = v.x, v.y + (P.compenso or 0), v.z, w.x, w.y, w.z end
  P.compenso = nil
  Q.s, Q.u, Q.l = s, u, l
  local cy, cz, L, W2, H = m.y0 + m.h * .40, m.zc, m.av + m.di, 2 * m.w, m.h
  Q.i1, Q.i2, Q.i3 = 12 / (L * L + H * H), 12 / (L * L + W2 * W2), 12 / (W2 * W2 + H * H) * .8
  local gx, gy, gz = o.x + u.x * cy + l.x * cz, o.y + u.y * cy + l.y * cz, o.z + u.z * cy + l.z * cz      -- baricentro
  P.capovolta = u.y < .5
  local tocca, fondo = 0, 1e9
  local ax, ay, az, raggi = 0, 0, 0, 0                               -- pendenza media del suolo sotto l'auto
  if not P.capovolta then
    for i = 1, 4 do
      local r = ruote[i]; local x, z = i < 3 and m.xf or m.xr, i < 3 and m.zf or m.zr; if i % 2 == 0 then x = -x end
      local y = m.y0 + ALTO
      r.p:set(o.x + s.x * x + u.x * y + l.x * z, o.y + s.y * x + u.y * y + l.y * z, o.z + s.z * x + u.z * y + l.z * z)
      local d = physics.raycastTrack(r.p, GIU, 4, P.contatti[i], r.n)
      if r.n.y < 0 then r.n:scale(-1) end
      if d ~= -1 then ax, ay, az, raggi = ax + r.n.x, ay + r.n.y, az + r.n.z, raggi + 1 end
      local su = d ~= -1 and ALTO - d or -1                              -- quanto la ruota e' schiacciata (0 = come da ferma)
      r.tocca = su > -AFFONDA and r.n.y > .35
      if r.tocca then
        tocca, fondo = tocca + 1, min(fondo, su)
        local c, n = P.contatti[i], r.n
        local rx, ry, rz = c.x - gx, c.y - gy, c.z - gz
        r.a, r.b, r.c = r.a or {}, r.b or {}, r.c or {}
        riga(r.a, rx, ry, rz, n.x, n.y, n.z)
        local k = l.x * n.x + l.y * n.y + l.z * n.z; local fx, fy, fz = l.x - n.x * k, l.y - n.y * k, l.z - n.z * k; k = 1 / max(.05, sqrt(fx * fx + fy * fy + fz * fz)); fx, fy, fz = fx * k, fy * k, fz * k
        riga(r.b, rx, ry, rz, n.y * fz - n.z * fy, n.z * fx - n.x * fz, n.x * fy - n.y * fx)      -- di lato
        riga(r.c, rx, ry, rz, fx, fy, fz)                                                         -- in avanti
        local mo = MOLLA * .25 * (su > .05 and 2 or 1); local sm = SMORZA * .25
        r.gamma = 1 / (h * (sm + h * mo)); r.spinta = mo / (sm + h * mo) * min(.16, su + AFFONDA)
        r.rotola = not freno
      end
      local t = d ~= -1 and min(.06, max(-.08, su)) or -.08
      P.molla[i] = P.molla[i] + (t - P.molla[i]) * min(1, dt * 12)
    end
  end
  if tocca == 4 and fondo > .22 then                                  -- spinto sotto il suolo: si rimette sopra
    o.y = o.y + fondo; b:setTransformation(M, false); Q.vy = max(0, Q.vy); P.insisti = 1
    for i = 1, 4 do ruote[i].spinta = 0 end
  end
  if tocca > 0 then
    Q.vy = Q.vy - G * h                                               -- la caduta di questo fotogramma, che molle e gomme devono reggere
    for giro = 1, 7 do
      for i = 1, 4 do
        local r = ruote[i]
        if r.tocca then
          local a = r.a; local f = max(0, a.f - (vel(a) - r.spinta + r.gamma * a.f) / (a.m + r.gamma)); spingi(a, f - a.f); a.f = f
          local g, q = r.b, r.c
          local x, z = g.f - vel(g) / g.m, r.rotola and 0 or q.f - vel(q) / q.m
          local n, t = ADERENZA * f, sqrt(x * x + z * z); if t > n then x, z = x * n / max(t, 1e-9), z * n / max(t, 1e-9) end
          spingi(g, x - g.f); g.f = x; if not r.rotola then spingi(q, z - q.f); q.f = z end
        end
      end
    end
  end
  -- nessun urto fa girare un'auto come una trottola: i giri e i salti oltre misura vengono dalla separazione dei corpi, si tagliano
  local a, c, d = Q.wx * s.x + Q.wy * s.y + Q.wz * s.z, Q.wx * u.x + Q.wy * u.y + Q.wz * u.z, Q.wx * l.x + Q.wy * l.y + Q.wz * l.z
  local a1, c1, d1, vy = limite(a, BECCHEGGIO), limite(c, IMBARDATA), limite(d, ROLLIO), Q.vy
  if vy > SALITA and P.tU < 1.5 then vy = SALITA end
  local tagliato = a1 ~= a or c1 ~= c or d1 ~= d or vy ~= Q.vy
  if P.capovolta then                                                 -- sul tetto o su un fianco: striscia e si ferma
    local q = physics.raycastTrack(V:set(gx, gy, gz), GIU, 1.7)
    if q ~= -1 then
      local v = sqrt(Q.vx * Q.vx + Q.vz * Q.vz); local k = v > 0 and max(0, 1 - .5 * G * h / v) or 1; Q.vx, Q.vz = Q.vx * k, Q.vz * k
      k = max(0, 1 - 2.5 * h); a1, c1, d1 = a1 * k, c1 * k, d1 * k; tagliato = true
    end
  end
  if raggi == 0 and P.capovolta and physics.raycastTrack(V:set(gx, gy + .5, gz), GIU, 4, sotto, suolo) ~= -1 then
    if suolo.y < 0 then suolo:scale(-1) end; ax, ay, az, raggi = suolo.x, suolo.y, suolo.z, 1
  end
  P.storta = false
  if raggi > 0 then
    local n = 1 / max(1e-6, sqrt(ax * ax + ay * ay + az * az)); ax, ay, az = ax * n, ay * n, az * n
    local muso, fianco, tetto = l.x * ax + l.y * ay + l.z * az, s.x * ax + s.y * ay + s.z * az, u.x * ax + u.y * ay + u.z * az
    local a2, d2 = a1, d1
    if muso > IMPENNATA then a2 = max(a1, min(RADDRIZZA, (muso - IMPENNATA) * 9)) elseif muso < -IMPENNATA then a2 = min(a1, max(-RADDRIZZA, (muso + IMPENNATA) * 9)) end
    if fianco > INCLINATA then d2 = min(d1, max(-RADDRIZZA, (INCLINATA - fianco) * 9)) elseif fianco < -INCLINATA then d2 = max(d1, min(RADDRIZZA, (-INCLINATA - fianco) * 9)) end
    if a2 ~= a1 or d2 ~= d1 then a1, d1, tagliato = a2, d2, true end
    P.storta = tetto < .93 and tetto > -.85                           -- ne' sulle ruote ne' sul tetto: non puo' essere gia' ferma
  end
  if tagliato then Q.wx, Q.wy, Q.wz = s.x * a1 + u.x * c1 + l.x * d1, s.y * a1 + u.y * c1 + l.y * d1, s.z * a1 + u.z * c1 + l.z * d1; Q.vy = vy end
  if tocca > 0 then
    -- CSP aggiungera' la caduta un passo alla volta: si parte mezza caduta piu' su, cosi' in media la velocita' e' quella giusta
    P.compenso = G * h * .5
    b:setVelocity(V:set(Q.vx, Q.vy + P.compenso, Q.vz)); b:setAngularVelocity(W:set(Q.wx, Q.wy, Q.wz))
  elseif tagliato then b:setVelocity(V:set(Q.vx, Q.vy, Q.vz)); b:setAngularVelocity(W:set(Q.wx, Q.wy, Q.wz)) end
  P.vx, P.vy, P.vz, P.wx, P.wy, P.wz = Q.vx, Q.vy, Q.vz, Q.wx, Q.wy, Q.wz
  local av = Q.vx * l.x + Q.vy * l.y + Q.vz * l.z
  for i = 1, 4 do local g = P.ruotaV[i]; P.ruotaV[i] = freno and g * max(0, 1 - dt * 25) or tocca > 0 and g + (av - g) * min(1, dt * 30) or g * .95 end
  P.tocca = tocca
  return sqrt(Q.vx * Q.vx + Q.vy * Q.vy + Q.vz * Q.vz), sqrt(Q.wx * Q.wx + Q.wy * Q.wy + Q.wz * Q.wz)
end

return U
