-- PARACARRI CHE SI SPACCANO E VOLANO VIA, SENZA TOCCARE LA CORSA
--
-- Ogni paracarro e' un nodo PARA_nnn di paracarri.kn5 con dentro INTERO e CAT (i catarifrangenti). I pezzi rotti stanno a parte, in 40 gruppi di riserva ROTTO_kk
-- con dentro PEZZO_A (testa), PEZZO_B, PEZZO_C e PEZZO_D (moncone): quando un paletto si spacca un gruppo libero viene portato li', e torna libero quando il paletto si raddrizza.
-- Le posizioni si leggono dai nodi: niente elenchi a parte, quindi lo script va bene per tutti i circuiti fatti con questa strada.
--
--   sotto 8 km/h   il paletto si piega sull'auto e poi torna su
--   sopra          si spacca dove lo prende il paraurti: piano = salta via intero dal moncone, medio = due pezzi, forte = tre. I pezzi prendono la velocita'
--                  dell'auto nel punto toccato (piu' un po' di caso), girano, cadono, rimbalzano e si fermano sul suolo vero; il moncone resta piantato
--   l'auto         non se ne accorge: nessun corpo solido, nessuna forza. (Le forze di CSP annullerebbero il giro.)
--   di nuovo su    a ogni inizio di sessione e a ogni «ricomincia»; oltre 40 rotti si raddrizzano i piu' vecchi, quando sono lontani dalla telecamera
--   replay         gli urti della gara si rivedono al loro momento, anche tornando indietro; in un replay aperto dal menu si ricalcolano dalle auto
--
-- I conti di un paletto sono nel sistema del suo nodo: x verso fuori strada, y in alto, z verso chi arriva. Le misure sono quelle di paletto.py.

local floor, sqrt, abs, min, max, sin, cos, huge = math.floor, math.sqrt, math.abs, math.min, math.max, math.sin, math.cos, math.huge
local atan2 = math.atan2 or math.atan
local adesso = os.preciseClock or os.clock
local traccia = debug and debug.traceback or function(e) return e end

--------------------------------------------------------------------------------------------------------------------------------------- misure e regole
local ALTO = 1.00                                       -- metri fuori terra
local PEZZI = {                                         -- quelli che volano: nome del nodo, quota di sotto e di sopra nel paletto intero
  { nome = 'PEZZO_A', giu = .455, su = 1.00 },
  { nome = 'PEZZO_B', giu = .30, su = .455 },
  { nome = 'PEZZO_C', giu = .15, su = .30 },
}
local RAGGIO = .0625                                    -- tubo tondo
local MX, MZ = .052, .052                               -- per i rimbalzi: il quadrato che sta a meta' fra quello dentro il tubo e quello fuori
local V_ROMPE = 8 / 3.6                                 -- m/s: sotto si piega soltanto
local V_DUE, V_TRE = 25 / 3.6, 58 / 3.6                 -- da qui si spacca in due, in tre
local MASSIMO = 40                                      -- paletti rotti tenuti per terra
local LONTANO = 230                                     -- metri: un paletto si raddrizza solo se la telecamera e' piu' lontana (oltre 150 m non si disegna)
local PASSO = 1 / 120                                   -- passo dei conti dei pezzi
local ARIA = .06                                        -- freno dell'aria, 1/m: un pezzo di plastica cavo si ferma presto
local RIMBALZO, ATTRITO = .28, .62
local DURATA = 4.2                                      -- secondi: dopo, il pezzo che tocca terra si ferma comunque
local CELLA = 16                                        -- metri: lato delle caselle in cui sono divisi i paletti

--------------------------------------------------------------------------------------------------------------------------------------- impostazioni
pcall(function() ac.storageSetPath('mesocco_posts') end)     -- memoria comune ai tre circuiti
local MEMORIA = ac.storage{ breakable = true, volume = 1 }
local IMP = { breakable = MEMORIA.breakable, volume = MEMORIA.volume }
local function scrivi(k, v) IMP[k] = v; MEMORIA[k] = v end

local sim = ac.getSim()
local GIU, V1, V2, V3 = vec3(0, -1, 0), vec3(), vec3(), vec3()

---------------------------------------------------------------------------------------------------------------------------------------- i paletti
local N, RIF = 0, {}                                    -- quanti sono; riferimento al nodo
local X, Y, Z, AX, AZ = {}, {}, {}, {}, {}              -- piede; asse x del nodo (AX, 0, AZ). L'asse z e' (-AZ, 0, AX)
local NODI = {}                                         -- figli di un paletto, cercati al primo urto; n.g = gruppo di pezzi in uso
local GRUPPI = {}                                       -- pezzi di riserva: { nodo, m, moncone, j = paletto che lo usa, [1..3] = { nodo, m } }
local STATO = {}                                        -- nil = intero; altrimenti la piega o la rottura in corso
local CASELLE = {}                                      -- casella -> paletti di quella e delle otto intorno

local function chiave(x, z) return floor(x / CELLA) * 65536 + floor(z / CELLA) end

local function carica()
  local r = ac.findNodes('PARA_?'); N = #r
  for j = 1, N do
    local n = r:at(j); local m = n:getTransformationRaw(); RIF[j] = n
    X[j], Y[j], Z[j] = m.position.x, m.position.y, m.position.z
    local ax, az = m.side.x, m.side.z; local l = sqrt(ax * ax + az * az); AX[j], AZ[j] = ax / l, az / l
    for a = -1, 1 do for b = -1, 1 do
      local k = chiave(X[j] + a * CELLA, Z[j] + b * CELLA); local c = CASELLE[k]; if not c then c = {}; CASELLE[k] = c end; c[#c + 1] = j
    end end
  end
  if N > 0 then ac.findNodes('PEZZO_?'):setVisible(false); ac.findNodes('INTERO'):setVisible(true) end
  r = ac.findNodes('ROTTO_?')
  for i = 1, #r do
    local n = r:at(i); local g = { nodo = n, m = n:getTransformationRaw(), moncone = n:findNodes('PEZZO_D') }
    for k = 1, 3 do local p = n:findNodes(PEZZI[k].nome); g[k] = { nodo = p, m = p:getTransformationRaw() } end
    GRUPPI[i] = g
  end
end

local function nodi(j)
  local n = NODI[j]; if n then return n end
  local r = RIF[j]; n = { intero = r:findNodes('INTERO'), cat = r:findNodes('CAT') }
  n.mIntero, n.mCat = n.intero:getTransformationRaw(), n.cat:getTransformationRaw()
  NODI[j] = n; return n
end

local function dritto(m, y) m.side:set(1, 0, 0); m.up:set(0, 1, 0); m.look:set(0, 0, 1); m.position:set(0, y or 0, 0) end

-- il paletto torna intero
local function raddrizza(j)
  local n = nodi(j); dritto(n.mIntero); dritto(n.mCat); n.intero:setVisible(true)
  local g = n.g; if g then g.moncone:setVisible(false); for k = 1, 3 do g[k].nodo:setVisible(false) end; g.j, n.g = nil, nil end
  n.intero:clearMotion(); n.cat:clearMotion(); STATO[j] = nil
end

-- un gruppo di pezzi per il paletto j, portato sul posto; se sono tutti in uso si raddrizza il paletto rotto da piu' tempo
local liberane                                          -- piu' sotto
local function prendi(j)
  local n = nodi(j)
  for giro = 1, 2 do
    for i = 1, #GRUPPI do
      local g = GRUPPI[i]
      if not g.j then
        g.j, n.g = j, g; local m = g.m; m.side:set(AX[j], 0, AZ[j]); m.up:set(0, 1, 0); m.look:set(-AZ[j], 0, AX[j]); m.position:set(X[j], Y[j], Z[j])
        for k = 1, 3 do dritto(g[k].m, (PEZZI[k].giu + PEZZI[k].su) / 2) end
        g.moncone:setVisible(true); g.nodo:clearMotion(); g.moncone:clearMotion(); n.intero:setVisible(false); return n
      end
    end
    if giro == 1 then liberane(j) end
  end
  error('no spare pieces')
end

----------------------------------------------------------------------------------------------------------------------------------- caso ripetibile
local seme = 1
local function caso(a, b) seme = seme * 16807 % 2147483647; return a + (b - a) * (seme / 2147483647) end

--------------------------------------------------------------------------------------------------------------------------------------- i suoni
local SUONI, muto = {}, false
local function suona(file, j, volume, tono)
  local e = ac.AudioEvent.fromFile({ filename = ac.findFile('paracarri/' .. file), use3D = true, useOcclusion = false, loop = false, minDistance = 4, maxDistance = 170, dopplerEffect = 0 }, false)
  V1:set(X[j], Y[j] + .5, Z[j]); V2:set(0, 0, 1); V3:set(0, 1, 0)
  e:setPosition(V1, V2, V3); e.cameraInteriorMultiplier = .55; e.volume = volume * IMP.volume; e.pitch = tono; e:start()
  SUONI[#SUONI + 1] = { e = e, t = 1.5 }
end
local function suono(file, j, volume, tono)             -- se l'audio non va, i paletti si spaccano in silenzio
  if muto or IMP.volume <= .01 then return end
  local c = sim.cameraPosition; local dx, dz = X[j] - c.x, Z[j] - c.z; if dx * dx + dz * dz > 160 * 160 then return end
  local ok, e = pcall(suona, file, j, volume, tono); if not ok then muto = true; ac.log('Roadside posts: no sound, ' .. tostring(e)) end
end
local function curaSuoni(dt)                            -- suonati una volta non servono piu'
  for i = #SUONI, 1, -1 do local s = SUONI[i]; s.t = s.t - dt; if s.t <= 0 then s.e:dispose(); table.remove(SUONI, i) end end
end

------------------------------------------------------------------------------------------------------------------ i pezzi in volo: corpi rigidi semplici
-- b.x,y,z centro; b.vx.. velocita'; b.qw,qx,qy,qz orientamento; b.wx.. rotazione (rad/s); b.da,b.a = pezzi che stanno insieme; b.nx,ny,nz,d = piano del suolo sotto
local CORPI = {}
local raggi = 0

local function suoloIn(j, x, y, z, su, lungo)           -- raggio in giu' da (x, y + su, z) del paletto j: quota nel suo sistema e normale
  local ax, az = AX[j], AZ[j]; raggi = raggi + 1
  V1:set(X[j] + x * ax - z * az, Y[j] + y + su, Z[j] + x * az + z * ax)
  local d = physics.raycastTrack(V1, GIU, lungo, V2, V3); if d < 0 then return nil end
  local nx, ny, nz = V3.x, V3.y, V3.z; if ny < 0 then nx, ny, nz = -nx, -ny, -nz end
  if ny < .2 then nx, ny, nz = 0, 1, 0 end
  return y + su - d, nx * ax + nz * az, ny, nz * ax - nx * az
end

local function piano(b, g, nx, ny, nz) b.g, b.nx, b.ny, b.nz, b.d = g, nx, ny, nz, nx * b.x + ny * g + nz * b.z end

local function indietro(b)                              -- ha preso un muro o una scarpata: torna dov'era e rimbalza
  b.x, b.z, b.vx, b.vz = b.ox, b.oz, -.3 * b.vx, -.3 * b.vz; b.wx, b.wy, b.wz = b.wx * .7, b.wy * .7, b.wz * .7
end

local function guardaSuolo(b)
  local alto = b.g and b.y - b.g or 0
  if b.g and alto > 1.2 and b.salta < 2 and b.vy > -9 then b.salta = b.salta + 1; return end     -- alto in aria: un raggio ogni tre fotogrammi basta
  b.salta = 0
  local g, nx, ny, nz = suoloIn(b.j, b.x, b.y, b.z, .5, 30)
  if not g then
    if suoloIn(b.j, b.x, b.y, b.z, 4, 3.6) then indietro(b)                                       -- il suolo e' sopra di lui: e' entrato in una scarpata
    else b.g = nil; if b.y < -45 then b.fase = 'perso' end end                                    -- giu' da un viadotto
    return
  end
  if b.g and b.ny > .2 then
    local atteso = (b.d - b.nx * b.x - b.nz * b.z) / b.ny
    if g - atteso > .2 and b.y - .1 < g then indietro(b); return end                              -- gradino o muretto davanti
  end
  piano(b, g, nx, ny, nz)
end

local function avanza(b, h)
  b.t = b.t + h
  local v = sqrt(b.vx * b.vx + b.vy * b.vy + b.vz * b.vz); local k = 1 - min(.4, ARIA * v * h)
  b.vx, b.vy, b.vz = b.vx * k, (b.vy - 9.81 * h) * k, b.vz * k
  b.x, b.y, b.z = b.x + b.vx * h, b.y + b.vy * h, b.z + b.vz * h
  local wx, wy, wz = b.wx, b.wy, b.wz; local w = sqrt(wx * wx + wy * wy + wz * wz)
  local qw, qx, qy, qz = b.qw, b.qx, b.qy, b.qz
  if w > 1e-3 then
    local s, c = sin(w * h / 2) / w, cos(w * h / 2); local ax, ay, az = wx * s, wy * s, wz * s
    qw, qx, qy, qz = c * qw - ax * qx - ay * qy - az * qz, c * qx + ax * qw + ay * qz - az * qy, c * qy + ay * qw + az * qx - ax * qz, c * qz + az * qw + ax * qy - ay * qx
    local l = 1 / sqrt(qw * qw + qx * qx + qy * qy + qz * qz); qw, qx, qy, qz = qw * l, qx * l, qy * l, qz * l
    b.qw, b.qx, b.qy, b.qz = qw, qx, qy, qz
  end
  if not b.g then return end
  local nx, ny, nz = b.nx, b.ny, b.nz; local alto = nx * b.x + ny * b.y + nz * b.z - b.d
  if alto > b.hl + .08 then b.tocca = false; return end
  -- assi del pezzo: s = larghezza, u = lungo, l = spessore
  local sx, sy, sz = 1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy + qw * qz), 2 * (qx * qz - qw * qy)
  local ux, uy, uz = 2 * (qx * qy - qw * qz), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz + qw * qx)
  local lx, ly, lz = 2 * (qx * qz + qw * qy), 2 * (qy * qz - qw * qx), 1 - 2 * (qx * qx + qy * qy)
  local hl, iS, iU, iL = b.hl, b.iS, b.iU, b.iL
  local vx, vy, vz = b.vx, b.vy, b.vz; local fondo, tocca = 0, false
  local ks, ku, kl = MX * (sx * nx + sy * ny + sz * nz), hl * (ux * nx + uy * ny + uz * nz), MZ * (lx * nx + ly * ny + lz * nz)      -- quanto sporge ogni asse verso il suolo
  for a = -1, 1, 2 do for c = -1, 1, 2 do for e = -1, 1, 2 do
    local d = alto + a * ks + c * ku + e * kl           -- altezza di questo spigolo
    if d < .004 then
      local rx, ry, rz = a * MX * sx + c * hl * ux + e * MZ * lx, a * MX * sy + c * hl * uy + e * MZ * ly, a * MX * sz + c * hl * uz + e * MZ * lz
      tocca = true; if d < fondo then fondo = d end
      local px, py, pz = vx + wy * rz - wz * ry, vy + wz * rx - wx * rz, vz + wx * ry - wy * rx; local vn = px * nx + py * ny + pz * nz
      if vn < 0 then
        -- impulso normale: 1/m = 1, inerzie per unita' di massa
        local cx, cy, cz = ry * nz - rz * ny, rz * nx - rx * nz, rx * ny - ry * nx
        local p, q, r = (cx * sx + cy * sy + cz * sz) * iS, (cx * ux + cy * uy + cz * uz) * iU, (cx * lx + cy * ly + cz * lz) * iL
        local dx, dy, dz = sx * p + ux * q + lx * r, sy * p + uy * q + ly * r, sz * p + uz * q + lz * r
        local jn = -(1 + (vn < -.6 and RIMBALZO or 0)) * vn / (1 + (dy * rz - dz * ry) * nx + (dz * rx - dx * rz) * ny + (dx * ry - dy * rx) * nz)
        vx, vy, vz = vx + nx * jn, vy + ny * jn, vz + nz * jn; wx, wy, wz = wx + dx * jn, wy + dy * jn, wz + dz * jn
        if -vn > b.colpo then b.colpo = -vn end
        -- attrito
        px, py, pz = vx + wy * rz - wz * ry, vy + wz * rx - wx * rz, vz + wx * ry - wy * rx; vn = px * nx + py * ny + pz * nz
        local tx, ty, tz = px - nx * vn, py - ny * vn, pz - nz * vn; local vt = sqrt(tx * tx + ty * ty + tz * tz)
        if vt > 1e-4 then
          tx, ty, tz = tx / vt, ty / vt, tz / vt
          cx, cy, cz = ry * tz - rz * ty, rz * tx - rx * tz, rx * ty - ry * tx
          p, q, r = (cx * sx + cy * sy + cz * sz) * iS, (cx * ux + cy * uy + cz * uz) * iU, (cx * lx + cy * ly + cz * lz) * iL
          dx, dy, dz = sx * p + ux * q + lx * r, sy * p + uy * q + ly * r, sz * p + uz * q + lz * r
          local jt = -min(ATTRITO * jn, vt / (1 + (dy * rz - dz * ry) * tx + (dz * rx - dx * rz) * ty + (dx * ry - dy * rx) * tz))
          vx, vy, vz = vx + tx * jt, vy + ty * jt, vz + tz * jt; wx, wy, wz = wx + dx * jt, wy + dy * jt, wz + dz * jt
        end
      end
    end
  end end end
  b.tocca = tocca
  if tocca then
    if fondo < 0 then local s = -fondo * .7; b.x, b.y, b.z = b.x + nx * s, b.y + ny * s, b.z + nz * s end
    local f = 1 - min(.5, (b.t > 2.5 and 6 or 1.6) * h); wx, wy, wz = wx * f, wy * f, wz * f       -- l'erba smorza la rotazione; dopo un po' anche il rotolare
    if b.t > 2.5 then vx, vz = vx * f, vz * f end
    if vx * vx + vy * vy + vz * vz < .12 and wx * wx + wy * wy + wz * wz < 5 then b.calma = b.calma + h else b.calma = 0 end
  end
  b.vx, b.vy, b.vz, b.wx, b.wy, b.wz = vx, vy, vz, wx, wy, wz
end

-- quando e' quasi fermo si adagia: faccia larga sul suolo, le due estremita' appoggiate dove il suolo c'e' davvero
local function adagia(b)
  local qw, qx, qy, qz = b.qw, b.qx, b.qy, b.qz; local nx, ny, nz = b.nx, b.ny, b.nz
  local ux, uy, uz = 2 * (qx * qy - qw * qz), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz + qw * qx)
  local lx, ly, lz = 2 * (qx * qz + qw * qy), 2 * (qy * qz - qw * qx), 1 - 2 * (qx * qx + qy * qy)
  local p = ux * nx + uy * ny + uz * nz; local ox, oy, oz = ux - nx * p, uy - ny * p, uz - nz * p; local l = sqrt(ox * ox + oy * oy + oz * oz)
  if l < .1 then                                        -- era in piedi: cade dalla parte dello spessore
    p = lx * nx + ly * ny + lz * nz; ox, oy, oz = lx - nx * p, ly - ny * p, lz - nz * p; l = sqrt(ox * ox + oy * oy + oz * oz)
    if l < .1 then ox, oy, oz, l = 1, 0, 0, 1 end
  end
  ox, oy, oz = ox / l, oy / l, oz / l
  local hl = b.hl; local gm = (b.d - nx * b.x - nz * b.z) / ny
  local function capo(s) local x, z = b.x + ox * hl * s, b.z + oz * hl * s; local atteso = (b.d - nx * x - nz * z) / ny; local g = suoloIn(b.j, x, atteso, z, .3, .8); return g and abs(g - atteso) < .25 and g or atteso end
  local g1, g2 = capo(-1), capo(1); local dx, dy, dz = ox * hl * 2, g2 - g1, oz * hl * 2; l = sqrt(dx * dx + dy * dy + dz * dz); ux, uy, uz = dx / l, dy / l, dz / l
  -- spessore = normale resa perpendicolare al lungo, dalla parte in cui guarda gia'
  p = nx * ux + ny * uy + nz * uz; local wx, wy, wz = nx - ux * p, ny - uy * p, nz - uz * p; l = sqrt(wx * wx + wy * wy + wz * wz); wx, wy, wz = wx / l, wy / l, wz / l
  local alza = RAGGIO + .003 + max(0, gm - (g1 + g2) / 2); local fx, fy, fz = b.x + wx * alza, (g1 + g2) / 2 + wy * alza, b.z + wz * alza
  if lx * wx + ly * wy + lz * wz < 0 then wx, wy, wz = -wx, -wy, -wz end
  local sx, sy, sz = uy * wz - uz * wy, uz * wx - ux * wz, ux * wy - uy * wx                       -- larghezza = lungo x spessore
  -- assi -> quaternione
  local tr = sx + uy + wz; local w, x, y, z
  if tr > 0 then local s = sqrt(tr + 1) * 2; w, x, y, z = s / 4, (uz - wy) / s, (wx - sz) / s, (sy - ux) / s
  elseif sx > uy and sx > wz then local s = sqrt(1 + sx - uy - wz) * 2; w, x, y, z = (uz - wy) / s, s / 4, (ux + sy) / s, (wx + sz) / s
  elseif uy > wz then local s = sqrt(1 + uy - sx - wz) * 2; w, x, y, z = (wx - sz) / s, (ux + sy) / s, s / 4, (wy + uz) / s
  else local s = sqrt(1 + wz - sx - uy) * 2; w, x, y, z = (sy - ux) / s, (wx + sz) / s, (wy + uz) / s, s / 4 end
  if w * qw + x * qx + y * qy + z * qz < 0 then w, x, y, z = -w, -x, -y, -z end
  b.fase, b.tp = 'adagia', 0; b.p0 = { b.x, b.y, b.z, qw, qx, qy, qz }; b.p1 = { fx, fy, fz, w, x, y, z }
end

local function verso(b, k)                              -- fra la posa di prima e quella finale
  local p, q, r = b.p0, b.p1, {}
  for i = 1, 7 do r[i] = p[i] + (q[i] - p[i]) * k end
  local l = 1 / sqrt(r[4] ^ 2 + r[5] ^ 2 + r[6] ^ 2 + r[7] ^ 2); b.x, b.y, b.z, b.qw, b.qx, b.qy, b.qz = r[1], r[2], r[3], r[4] * l, r[5] * l, r[6] * l, r[7] * l
end

-- la posa del corpo va ai nodi dei suoi pezzi; i catarifrangenti seguono la testa
local function mostra(b)
  local qw, qx, qy, qz = b.qw, b.qx, b.qy, b.qz; local n = nodi(b.j)
  local sx, sy, sz = 1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy + qw * qz), 2 * (qx * qz - qw * qy)
  local ux, uy, uz = 2 * (qx * qy - qw * qz), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz + qw * qx)
  local lx, ly, lz = 2 * (qx * qz + qw * qy), 2 * (qy * qz - qw * qx), 1 - 2 * (qx * qx + qy * qy)
  for k = b.da, b.a do
    local o = (PEZZI[k].giu + PEZZI[k].su) / 2 - b.yc; local m = n.g[k].m
    m.side:set(sx, sy, sz); m.up:set(ux, uy, uz); m.look:set(lx, ly, lz); m.position:set(b.x + ux * o, b.y + uy * o, b.z + uz * o)
    if k == 1 then m = n.mCat; m.side:set(sx, sy, sz); m.up:set(ux, uy, uz); m.look:set(lx, ly, lz); m.position:set(b.x - ux * b.yc, b.y - uy * b.yc, b.z - uz * b.yc) end
  end
end

---------------------------------------------------------------------------------------------------------------------------------------- le schegge
-- tre mucchietti da otto lame di plastica, caricati a parte: ogni mucchietto si sposta dove serve. Se il file manca si fa senza
local SCHEGGE, turno = {}, 0
local function caricaSchegge()
  local radice = ac.findNodes('carsRoot:yes')           -- il nodo degli oggetti mobili consigliato da CSP: dentro una sfera si disegnano in fretta
  for g = 1, 3 do
    local r = radice:createBoundingSphereNode('SANBE_SPLINTERS', 14); local c = r:loadKN5('paracarri/schegge.kn5')
    if not c or #c == 0 then r:dispose(); return end
    local s = { nodo = r, m = r:getTransformationRaw(), t = 0, attivo = false }
    for i = 1, 8 do local n = r:findNodes('S' .. i); if #n == 0 then break end; s[i] = { m = n:getTransformationRaw(), nodo = n } end
    r:setVisible(false); SCHEGGE[g] = s
  end
end

local function schizza(j, vx, vz, h, ve)
  if #SCHEGGE == 0 then return end
  local c = sim.cameraPosition; if (X[j] - c.x) ^ 2 + (Z[j] - c.z) ^ 2 > 70 * 70 then return end
  turno = turno % #SCHEGGE + 1; local s = SCHEGGE[turno]; local m = s.m
  m.side:set(AX[j], 0, AZ[j]); m.up:set(0, 1, 0); m.look:set(-AZ[j], 0, AX[j]); m.position:set(X[j], Y[j], Z[j])
  s.j, s.t, s.attivo, s.ferme = j, 0, true, 0; s.nodo:setVisible(true); s.nodo:clearMotion()
  for i = 1, #s do
    local p = s[i]; local f = caso(.35, 1.1); p.x, p.y, p.z = caso(-.04, .04), h + caso(-.08, .08), caso(-.02, .02)
    p.vx, p.vy, p.vz = vx * f + caso(-1.6, 1.6), caso(.6, 2.6) + ve * caso(.02, .12), vz * f + caso(-1.6, 1.6)
    local a, b, d = caso(-1, 1), caso(-1, 1), caso(-1, 1); local l = sqrt(a * a + b * b + d * d) + 1e-6; p.ax, p.ay, p.az = a / l, b / l, d / l; p.g, p.w, p.ferma, p.y0 = 0, caso(12, 34), false, nil
  end
end

local function giraSchegge(dt)
  for g = 1, #SCHEGGE do
    local s = SCHEGGE[g]
    if s.attivo then
      s.t = s.t + dt; if s.t > 25 then s.attivo = false; s.nodo:setVisible(false) end
      if s.ferme < #s then
        for i = 1, #s do
          local p = s[i]
          if not p.ferma then
            local k = 1 - min(.5, .35 * sqrt(p.vx * p.vx + p.vy * p.vy + p.vz * p.vz) * dt); p.vx, p.vy, p.vz = p.vx * k, (p.vy - 9.81 * dt) * k, p.vz * k
            p.x, p.y, p.z, p.g = p.x + p.vx * dt, p.y + p.vy * dt, p.z + p.vz * dt, p.g + p.w * dt
            if p.vy < 0 and p.y < (p.y0 or .25) + .03 then
              if not p.y0 then p.y0 = suoloIn(s.j, p.x, p.y, p.z, .6, 6) or -1 end                -- un raggio solo, quando sta per toccare
              if p.y <= p.y0 + .012 then p.y, p.ferma, s.ferme = p.y0 + .008, true, s.ferme + 1; p.ax, p.ay, p.az = 0, 1, 0 end
            end
            local c, n = cos(p.g), sin(p.g); local o, x, y, z, m = 1 - c, p.ax, p.ay, p.az, p.m
            m.side:set(c + x * x * o, y * x * o + z * n, z * x * o - y * n); m.up:set(x * y * o - z * n, c + y * y * o, z * y * o + x * n); m.look:set(x * z * o + y * n, y * z * o - x * n, c + z * z * o); m.position:set(p.x, p.y, p.z)
          end
        end
      end
    end
  end
end
local function togliSchegge() for g = 1, #SCHEGGE do local s = SCHEGGE[g]; if s.attivo then s.attivo = false; s.nodo:setVisible(false) end end end

----------------------------------------------------------------------------------------------------------------------------------------- la rottura
-- R = { j, t = istante, seme, vx, vz = velocita' del punto dell'auto che tocca (nel sistema del paletto), nx, nz = da che parte spinge, h = quota dell'urto, ve = velocita' che conta }
local ROTTURE = {}                                      -- tutte quelle della partita, in ordine: servono al replay
local rotti = 0

local function corpo(R, da, a, auto)                    -- pezzi da..a uniti (1 = testa, 3 = meta' bassa)
  local giu, su = PEZZI[a].giu, PEZZI[da].su; local yc, hl = (giu + su) / 2, (su - giu) / 2; local ve = R.ve
  local b = { j = R.j, da = da, a = a, yc = yc, hl = hl, x = 0, y = yc, z = 0, qw = 1, qx = 0, qy = 0, qz = 0, t = 0, calma = 0, salta = 0, colpo = 0, fase = 'volo', auto = auto, R = R, ox = 0, oz = 0 }
  b.iS, b.iU, b.iL = 3 / (hl * hl + MZ * MZ), 1 / .0038, 3 / (hl * hl + MX * MX)       -- uno su inerzia, per unita' di massa (cavo: gira meno facilmente su se stesso)
  -- colpo diretto se il paraurti lo prende, altrimenti lo trascina il pezzo vicino prima di staccarsi
  local h = max(giu + .02, min(su - .02, R.h)); local diretto = R.h >= giu and R.h <= su
  local vn = R.vx * R.nx + R.vz * R.nz; local tx, tz = R.vx - R.nx * vn, R.vz - R.nz * vn
  local u = vn * (diretto and caso(1.08, 1.28) or caso(.55, .85)); local r, k2 = h - yc, (hl * hl + MZ * MZ) / 3; local k = 1 / (1 + r * r / k2)
  b.vx, b.vy, b.vz = R.nx * u * k + tx * .4, .5 + ve * caso(.09, .22), R.nz * u * k + tz * .4
  local w = u * k * r / k2; b.wx, b.wy, b.wz = R.nz * w, 0, -R.nx * w                               -- il punto colpito va avanti piu' del centro
  local s = min(3, .4 + ve * .09); b.vx, b.vy, b.vz = b.vx + caso(-s, s), b.vy + caso(0, s * .5), b.vz + caso(-s, s)
  s = min(9, 2 + ve * .35); b.wx, b.wy, b.wz = b.wx + caso(-s, s), b.wy + caso(-s, s) * 1.3, b.wz + caso(-s, s)
  w = sqrt(b.wx * b.wx + b.wy * b.wy + b.wz * b.wz); if w > 38 then w = 38 / w; b.wx, b.wy, b.wz = b.wx * w, b.wy * w, b.wz * w end
  local g, nx, ny, nz = suoloIn(R.j, 0, 0, 0, .5, 3); piano(b, g or 0, g and nx or 0, g and ny or 1, g and nz or 0)
  CORPI[#CORPI + 1] = b; R.corpi[#R.corpi + 1] = b
end

local function spacca(R, auto, muto)
  local j = R.j; if STATO[j] then raddrizza(j) end
  local n = prendi(j); local g = n.g; STATO[j] = R; R.corpi = {}; seme = R.seme; rotti = rotti + 1
  local ve, sorte = R.ve, caso(.85, 1.15)
  if ve * sorte < V_DUE then corpo(R, 1, 3, auto)                                                   -- salta via tutto dal moncone
  elseif ve * sorte < V_TRE then if R.h < (PEZZI[1].giu + PEZZI[2].giu) / 2 then corpo(R, 1, 2, auto); corpo(R, 3, 3, auto) else corpo(R, 1, 1, auto); corpo(R, 2, 3, auto) end      -- in due, alla giunzione piu' vicina all'urto
  else for k = 1, 3 do corpo(R, k, k, auto) end end
  for k = 1, 3 do g[k].nodo:setVisible(true) end
  for i = 1, #R.corpi do mostra(R.corpi[i]) end
  for k = 1, 3 do g[k].nodo:clearMotion() end; n.cat:clearMotion()
  if not muto then schizza(j, R.vx, R.vz, R.h, ve); suono('spacco.wav', j, min(1, .30 + ve / 26), caso(.93, 1.08)) end
end

-- di nuovo per terra dove si erano fermati in gara, senza rifare il volo
local function rimetti(R)
  local n = prendi(R.j); STATO[R.j] = R; R.corpi = R.vero; rotti = rotti + 1
  for i = 1, #R.corpi do local b = R.corpi[i]; mostra(b); for k = b.da, b.a do local q = n.g[k].nodo; q:setVisible(b.fase ~= 'perso'); q:clearMotion() end end
  n.cat:clearMotion(); R.visto = 'fermo'
end

local function togliCorpi(R) for i = #CORPI, 1, -1 do if CORPI[i].R == R then table.remove(CORPI, i) end end end
local function ripulisci(R, istante) togliCorpi(R); R.fine = istante; R.corpi = nil; R.visto = nil; raddrizza(R.j); rotti = rotti - 1 end        -- raddrizzato in gara

-- un pezzo non attraversa l'auto che l'ha colpito: scivola sul cofano o viene spinto di lato. Quelli gia' per terra le passano sotto
local function evitaAuto(b)
  local a = b.auto; if not a or not a.ok or b.t > 2 or b.y - (b.g or 0) < .27 then return end
  local j = b.j; local ax, az = AX[j], AZ[j]
  local dx, dy, dz = X[j] + b.x * ax - b.z * az - a.x, Y[j] + b.y - a.y, Z[j] + b.x * az + b.z * ax - a.z
  local p, q, r = dx * a.sx + dy * a.sy + dz * a.sz - a.cx, dx * a.ux + dy * a.uy + dz * a.uz - (a.cy - a.hy), dx * a.lx + dy * a.ly + dz * a.lz - a.cz
  local hx, hz = a.hx + .06, a.hz + .06; if abs(p) > hx or abs(r) > hz or q < -.1 then return end
  local z = r / a.hz; local cima = 2 * a.hy * ((a.hy > .95 or (z < .36 and z > -.62)) and 1 or z > 0 and .66 or .78) + .05
  if q > cima then return end
  local vx, vz = b.vx * ax - b.vz * az, b.vx * az + b.vz * ax                                       -- velocita' del pezzo nel mondo
  local su, avanti, lato = cima - q, hz - r, hx - abs(p)
  if su < .5 and su < avanti and su < lato * 1.5 and b.y > .3 then                                   -- sopra il cofano
    b.y = b.y + su * .6; local k = .35; vx, vz = vx + (a.vx - vx) * k, vz + (a.vz - vz) * k; b.vy = max(b.vy, a.vy + .8 + .16 * sqrt(a.vx * a.vx + a.vz * a.vz))
  else
    local ex, ez, m; if avanti < lato then ex, ez, m = a.lx, a.lz, avanti else local s = p < 0 and -1 or 1; ex, ez, m = a.sx * s, a.sz * s, lato end
    b.x, b.z = b.x + (ex * ax + ez * az) * m, b.z + (ez * ax - ex * az) * m
    local v, w = vx * ex + vz * ez, a.vx * ex + a.vz * ez + .8; if v < w then vx, vz = vx + ex * (w - v), vz + ez * (w - v) end
  end
  b.vx, b.vz = vx * ax + vz * az, vz * ax - vx * az
end

-- un fotogramma (o un salto lungo, nel replay) dei pezzi in volo
local function giraCorpi(dt, muto)
  local n = max(1, min(14, floor(dt / PASSO + .5))); local h = min(dt / n, 1 / 60)
  for i = #CORPI, 1, -1 do
    local b = CORPI[i]
    if b.fase == 'volo' then
      if not muto then evitaAuto(b) end
      guardaSuolo(b); b.ox, b.oz = b.x, b.z; local prima = b.colpo
      if b.fase == 'volo' then
        local su = b.g and b.y - b.g or 9                -- lontano da terra e' solo un volo: bastano passi doppi
        if n > 1 and su > .75 + max(0, -b.vy) * dt then for _ = 1, n, 2 do avanza(b, dt / floor((n + 1) / 2)) end else for _ = 1, n do avanza(b, h) end end
        if not muto and prima < 1.6 and b.colpo >= 1.6 and not b.R.suonato then b.R.suonato = true; suono('caduta.wav', b.j, min(.7, .12 + b.colpo * .06), .95 + b.hl * .3) end
        if b.g and (b.calma > .1 or b.t > DURATA and (b.tocca or b.t > DURATA + 1)) then adagia(b) end
      end
    end
    if b.fase == 'adagia' then b.tp = b.tp + dt; verso(b, min(1, b.tp / .2)); b.t = b.t + dt; if b.tp >= .2 then b.fase = 'fermo'; b.R.fermi = b.t end end
    mostra(b)
    if b.fase == 'perso' then for k = b.da, b.a do nodi(b.j).g[k].nodo:setVisible(false) end end
    if b.fase ~= 'volo' and b.fase ~= 'adagia' then table.remove(CORPI, i) end
  end
end

------------------------------------------------------------------------------------------------------------------------------------ piegato dall'auto
local PIEGHE = {}
local function piega(j, a, nx, nz)                      -- nx, nz = da che parte spinge, nel sistema dell'auto
  local P = STATO[j]; if P and P.R then return end
  if not P then P = { ang = 0, vel = 0, x = 0, z = 1 }; STATO[j] = P; PIEGHE[#PIEGHE + 1] = P; P.j = j; suono('caduta.wav', j, .10, .8) end
  P.auto, P.nx, P.nz = a, nx, nz
end

-- posizione del punto (0, h, 0) del paletto nel sistema dell'auto, dal centro della sua scatola
local function visto(a, j, h) local dx, dy, dz = X[j] - a.x, Y[j] + h - a.y, Z[j] - a.z; return dx * a.sx + dy * a.sy + dz * a.sz - a.cx, dx * a.lx + dy * a.ly + dz * a.lz - a.cz end

local function dentro(a, x, z) x, z = abs(x), abs(z); return x < a.hx and z < a.hz and x / .28 + z / .30 < a.hx / .28 + a.hz / .30 - 1 end       -- pianta della scatola con gli angoli smussati

local function giraPieghe(dt)
  for i = #PIEGHE, 1, -1 do
    local P = PIEGHE[i]; local j, a = P.j, P.auto; local fuori = STATO[j] ~= P
    if not fuori then
      local preso = false
      if a and a.ok then
        local x, z = visto(a, j, .4)
        if dentro(a, x, z) then
          local d = (P.nx ~= 0 and a.hx or a.hz) - (x * P.nx + z * P.nz); preso = true
          P.ang = max(0, min(1.38, atan2(d, .42))); P.vel = 0
          local wx, wz = a.sx * P.nx + a.lx * P.nz, a.sz * P.nx + a.lz * P.nz; P.x, P.z = wx * AX[j] + wz * AZ[j], wz * AX[j] - wx * AZ[j]; local l = sqrt(P.x * P.x + P.z * P.z) + 1e-9; P.x, P.z = P.x / l, P.z / l
        else P.auto = nil end
      end
      if not preso then                                 -- molla smorzata: 2,6 oscillazioni al secondo
        local h = min(dt, .1) / 4; for _ = 1, 4 do P.vel = P.vel - (267 * P.ang + 4.6 * P.vel) * h; P.ang = P.ang + P.vel * h end
        if abs(P.ang) < .004 and abs(P.vel) < .06 then fuori = true; raddrizza(j) end
      end
      if not fuori then
        -- rotazione attorno al piede: la testa va verso (x, z)
        local c, s = cos(P.ang), sin(P.ang); local kx, kz = P.z, -P.x; local o = 1 - c; local n = nodi(j)
        for q = 1, 2 do local m = q == 1 and n.mIntero or n.mCat; m.side:set(c + kx * kx * o, kz * s, kx * kz * o); m.up:set(-kz * s, c, kx * s); m.look:set(kx * kz * o, -kx * s, c + kz * kz * o) end
      end
    end
    if fuori then table.remove(PIEGHE, i) end
  end
end

----------------------------------------------------------------------------------------------------------------------------------------- le auto
local AUTO = {}                                         -- auto vere (indice + 1)

local function scheda() return { ok = false, prima = false, x = 0, y = 0, z = 0, sx = 1, sy = 0, sz = 0, ux = 0, uy = 1, uz = 0, lx = 0, ly = 0, lz = 1, vx = 0, vy = 0, vz = 0, cx = 0, cy = .65, cz = 0, hx = .88, hy = .65, hz = 2.1 } end

-- la posa nuova; `continua` = e' lo stesso mezzo del fotogramma prima e non e' stato spostato
local function posa(a, p, s, u, l, v, continua)
  a.prima = a.ok and continua
  if a.prima then a.px, a.py, a.pz, a.psx, a.psy, a.psz, a.plx, a.ply, a.plz = a.x, a.y, a.z, a.sx, a.sy, a.sz, a.lx, a.ly, a.lz end
  a.x, a.y, a.z, a.sx, a.sy, a.sz, a.ux, a.uy, a.uz, a.lx, a.ly, a.lz, a.vx, a.vy, a.vz, a.ok = p.x, p.y, p.z, s.x, s.y, s.z, u.x, u.y, u.z, l.x, l.y, l.z, v.x, v.y, v.z, true
end

local function misura(a, c)                             -- la scatola dell'auto, dal modello
  local s, o = c.aabbSize, c.aabbCenter
  if s.x > .5 and s.x < 4 and s.z > 1 and s.z < 25 and s.y > .4 then a.hx, a.hy, a.hz, a.cx, a.cy, a.cz = s.x / 2 - .04, s.y / 2, s.z / 2, o.x, o.y, o.z end      -- 4 cm meno per lato: gli specchietti
  a.misurata = true
end

local nuovaRottura                                      -- piu' sotto

-- l'auto a, fra il fotogramma prima e questo, ha attraversato il paletto j?
local function urto(a, j, dt)
  local h = .42; local bx, bz = visto(a, j, h)
  local dx, dy, dz = X[j] - a.px, Y[j] + h - a.py, Z[j] - a.pz
  local ax, az = dx * a.psx + dy * a.psy + dz * a.psz - a.cx, dx * a.plx + dy * a.ply + dz * a.plz - a.cz
  local vx, vz = (ax - bx) / dt, (az - bz) / dt         -- velocita' della carrozzeria nel punto del paletto, nel sistema dell'auto (rotazione compresa)
  local v2 = vx * vx + vz * vz; if v2 < .0025 or v2 > 19600 then return end                         -- ferma, oppure spostata di colpo
  -- il segmento da (ax, az) a (bx, bz) contro la pianta: rettangolo con gli angoli smussati di 28 x 30 cm
  local entra, esce, nx, nz = 0, 1, 0, 0; local q = a.hx / .28 + a.hz / .30 - 1
  for i = 1, 8 do
    local ex, ez, c
    if i <= 2 then ex, ez, c = 0, i == 1 and 1 or -1, a.hz elseif i <= 4 then ex, ez, c = i == 3 and 1 or -1, 0, a.hx
    else ex, ez, c = (i % 2 == 0 and 1 or -1) / .28, (i > 6 and 1 or -1) / .30, q end
    local da, db = ax * ex + az * ez - c, bx * ex + bz * ez - c
    if da > 0 and db > 0 then return end
    if da > 0 then local t = da / (da - db); if t > entra then entra, nx, nz = t, ex, ez end elseif db > 0 then local t = da / (da - db); if t < esce then esce = t end end
  end
  if entra > esce then return end
  if nx == 0 and nz == 0 then                           -- era gia' dentro: l'auto e' comparsa sopra il paletto, o lo sta gia' piegando
    if STATO[j] then return end
    if a.hx - abs(bx) < a.hz - abs(bz) then nx = bx < 0 and -1 or 1 else nz = bz < 0 and -1 or 1 end
    piega(j, a, nx, nz); return
  end
  local l = sqrt(nx * nx + nz * nz); nx, nz = nx / l, nz / l
  -- quota della carrozzeria li' dove tocca, sopra il piede del paletto
  local cx, cz = a.cx + ax + (bx - ax) * entra, a.cz + az + (bz - az) * entra; local fondo = a.y + (a.cy - a.hy) * a.uy + cx * a.sy + cz * a.ly - Y[j]
  if fondo > ALTO - .04 or fondo + 2 * a.hy < .05 then return end                                   -- gli passa sopra, o e' su un'altra strada piu' in basso
  local vn = vx * nx + vz * nz; if vn <= 0 then return end
  local tx, tz = vx - nx * vn, vz - nz * vn; local ve = vn + .35 * sqrt(tx * tx + tz * tz)
  if ve < V_ROMPE then if not STATO[j] then if abs(nx) > .01 and abs(nz) > .01 then nx, nz = 0, nz < 0 and -1 or 1 end; piega(j, a, nx, nz) end; return end
  local hu = max(.18, min(.86, fondo + 2 * a.hy * (abs(nx) > .9 and .40 or .33) + caso(-.05, .05))); if a.hy > .95 then hu = min(hu, .62) end      -- paraurti; i mezzi alti lo hanno comunque in basso
  -- dal sistema dell'auto a quello del paletto
  local gx, gz, mx, mz = a.sx * vx + a.lx * vz, a.sz * vx + a.lz * vz, a.sx * nx + a.lx * nz, a.sz * nx + a.lz * nz; local ox, oz = AX[j], AZ[j]
  nuovaRottura(j, a, gx * ox + gz * oz, gz * ox - gx * oz, mx * ox + mz * oz, mz * ox - mx * oz, hu, ve)
end

local function cerca(a, dt)                             -- i paletti attorno all'auto a
  if not a.prima then return end
  local ax, az = a.x, a.z; if abs(ax - a.px) + abs(az - a.pz) < .001 then return end                 -- ferma
  local c = CASELLE[chiave(ax, az)]; if not c then return end
  local r = a.hz + a.hx + 3.5; r = r * r
  for i = 1, #c do local j = c[i]; local dx, dz = X[j] - ax, Z[j] - az; if dx * dx + dz * dz < r then local s = STATO[j]; if not (s and s.R) then urto(a, j, dt) end end end
end

local function autoVere(dt)
  for i = 1, sim.carsCount do
    local c, a = ac.getCar(i - 1), AUTO[i]; if not a then a = scheda(); AUTO[i] = a end
    if c and c.isActive then
      if not a.misurata then misura(a, c) end
      posa(a, c.position, c.side, c.up, c.look, c.velocity, not a.saltata); a.saltata = false; cerca(a, dt)
    else a.ok = false end
  end
end
local function dimentica() for _, a in pairs(AUTO) do a.ok = false end end                           -- la prossima posa non e' un movimento

----------------------------------------------------------------------------------------------------------------------------------- tempo, replay, sessioni
local orologio = 0                                      -- secondi di gara, fermo in pausa; nel replay e' l'istante che si sta guardando
local nelReplay, vivo = false, 0                        -- vivo = l'orologio quando e' cominciato il replay
local conta = 0

local function troppi()                                 -- oltre MASSIMO: via i piu' vecchi fra quelli fuori vista
  if rotti <= MASSIMO then return end
  local c = sim.cameraPosition
  for i = 1, #ROTTURE do
    local R = ROTTURE[i]
    if R.visto and not R.fine and (orologio - R.t > 8 or rotti >= #GRUPPI) then
      local vicino = (X[R.j] - c.x) ^ 2 + (Z[R.j] - c.z) ^ 2 < LONTANO * LONTANO
      for k = 1, sim.carsCount do local a = AUTO[k]; if a and a.ok and (X[R.j] - a.x) ^ 2 + (Z[R.j] - a.z) ^ 2 < 900 then vicino = true end end
      if not vicino or rotti >= #GRUPPI then ripulisci(R, orologio); if rotti <= MASSIMO then return end end
    end
  end
end

nuovaRottura = function(j, auto, vx, vz, nx, nz, h, ve)
  if nelReplay then                                     -- nel replay di una gara gia' vissuta l'urto c'e' gia': si fa partire quello, nel momento giusto
    for i = 1, #ROTTURE do local R = ROTTURE[i]; if R.j == j and abs(R.t - orologio) < 4 then if not R.visto then R.t = orologio; spacca(R, auto); R.visto = 'volo' end; return end end
    if not sim.isReplayOnlyMode then return end
  end
  conta = conta + 1
  local R = { j = j, R = true, t = orologio, seme = (j * 7919 + conta * 104729) % 2147483646 + 1, vx = vx, vz = vz, nx = nx, nz = nz, h = h, ve = ve, visto = 'volo' }
  ROTTURE[#ROTTURE + 1] = R; if #ROTTURE > 400 and ROTTURE[1].fine then table.remove(ROTTURE, 1) end
  spacca(R, auto); troppi()
end

local function tutti_su()                               -- tutti interi (gli urti restano in elenco: servono a rivedere la gara di prima nel replay)
  for i = 1, #ROTTURE do local R = ROTTURE[i]; if R.visto and not R.fine then ripulisci(R, orologio) end end
  for i = #PIEGHE, 1, -1 do raddrizza(PIEGHE[i].j); PIEGHE[i] = nil end
  for i = #CORPI, 1, -1 do CORPI[i] = nil end
  togliSchegge(); rotti = 0; dimentica()
end

local function finita(R, t) return R.fine and R.fine <= t end        -- a quell'istante era gia' stato raddrizzato
local function tuttiFermi(corpi) for i = 1, #corpi do local f = corpi[i].fase; if f == 'volo' or f == 'adagia' then return false end end; return true end
local function nascondi(R) togliCorpi(R); raddrizza(R.j); R.visto = nil; rotti = rotti - 1 end
liberane = function(j)                                  -- nel replay si nasconde e basta, in gara si raddrizza
  for i = 1, #ROTTURE do local R = ROTTURE[i]; if R.visto and R.j ~= j and nodi(R.j).g then if nelReplay then nascondi(R) else ripulisci(R, orologio) end; return end end
end
local function volaPer(R, s) while s > 0 and not tuttiFermi(R.corpi) do local h = min(.05, s); giraCorpi(h, true); s = s - h end end

-- mette ogni paletto come doveva essere all'istante t: per i salti nel replay e per il ritorno alla gara
local function comeAllIstante(t, inGara)
  togliSchegge(); for i = #PIEGHE, 1, -1 do raddrizza(PIEGHE[i].j); PIEGHE[i] = nil end
  for i = 1, #ROTTURE do local R = ROTTURE[i]; if R.visto and (R.t > t or finita(R, t)) then nascondi(R) end end
  for i = 1, #ROTTURE do
    local R = ROTTURE[i]; local da = t - R.t
    if da >= 0 and not finita(R, t) then
      if R.vero and tuttiFermi(R.vero) and (inGara or da > 8) then                                   -- per terra, dove si erano fermati in gara
        if inGara or R.visto ~= 'fermo' then if R.visto then nascondi(R) end; rimetti(R) end
      elseif da <= 8 or R.visto ~= 'fermo' then                                                      -- in volo da `da` secondi: si rifa' il volo
        if R.visto then nascondi(R) end
        spacca(R, nil, true); R.suonato = true; volaPer(R, min(da, 9)); R.visto = da > 8 and 'fermo' or 'volo'
      end
    end
  end
end

local function nelTempo(dt)                             -- avanza l'orologio; restituisce i secondi da simulare (0 = fermi)
  if not sim.isReplayActive then
    if nelReplay then nelReplay = false; orologio = vivo; comeAllIstante(vivo, true); dimentica(); return 0 end
    if sim.isPaused then return 0 end
    orologio = orologio + dt; return dt
  end
  local istante = vivo - ((sim.replayFrames or 0) - 1 - (sim.replayCurrentFrame or 0)) * (sim.replayFrameMs or 0) / 1000
  if not nelReplay then
    nelReplay = true; istante = istante + orologio - vivo; vivo = orologio; orologio = istante
    for i = 1, #ROTTURE do ROTTURE[i].vero = ROTTURE[i].corpi end                                    -- dove sono finiti i pezzi in gara
    comeAllIstante(istante); dimentica(); return 0
  end
  local passo = sim.dt or 0; local t = orologio + passo
  if passo < 0 or passo > .5 or abs(t - istante) > .3 then orologio = istante; comeAllIstante(istante); dimentica(); return 0 end      -- si e' saltati avanti o indietro
  orologio = t; return passo
end

local function urtiDelReplay()                          -- se l'auto non lo ha gia' fatto partire, l'urto parte comunque poco dopo il suo momento
  for i = 1, #ROTTURE do local R = ROTTURE[i]; if not R.visto and orologio >= R.t + .25 and orologio < R.t + 1.5 and not (R.fine and R.fine <= orologio) then spacca(R, nil); R.visto = 'volo' end end
end

--------------------------------------------------------------------------------------------------------------------------------------------- giro
local pronto, daAzzerare, errori, spento, costo = false, false, 0, false, 0

local function giro(dt)
  if not pronto then pronto = true; carica(); if N > 0 then local ok, e = pcall(caricaSchegge); if not ok then SCHEGGE = {}; ac.log('Roadside posts: no splinters, ' .. tostring(e)) end end end
  if N == 0 then return end
  if daAzzerare then daAzzerare = false; tutti_su() end
  if not IMP.breakable then if rotti > 0 or #PIEGHE > 0 then tutti_su() end; return end
  local d = nelTempo(dt); curaSuoni(dt); if d <= 0 then return end
  raggi = 0; autoVere(d)
  if nelReplay then urtiDelReplay() end
  if #PIEGHE > 0 then giraPieghe(d) end
  if #CORPI > 0 then giraCorpi(d) end
  giraSchegge(d)
end

local function sbaglio(e)
  errori = errori + 1; ac.log('Roadside posts: error ' .. errori .. ': ' .. tostring(e))
  if errori >= 3 then spento = true end                 -- riprova alla prossima sessione
end

function script.update(dt)
  if spento then if daAzzerare then spento, errori = false, 0 else return end end
  local t = adesso(); local ok, e = xpcall(giro, traccia, dt); if not ok then sbaglio(e) end
  costo = costo + ((adesso() - t) * 1000 - costo) * .02
end

pcall(function() ac.onSessionStart(function() daAzzerare = true end) end)                            -- nuova sessione o «ricomincia»
pcall(function() ac.onCarJumped(-1, function(i) local a = AUTO[i + 1]; if a then a.saltata = true end end) end)      -- riportata ai box o in pista
pcall(function() ac.onRelease(function() if N > 0 then pcall(tutti_su); for g = 1, #SCHEGGE do SCHEGGE[g].nodo:dispose() end end end) end)

--------------------------------------------------------------------------------------------------------------------------------------------- pannello
local function pannello()
  ui.header('Roadside posts')
  if ui.checkbox('Posts break when hit', IMP.breakable) then scrivi('breakable', not IMP.breakable) end
  if ui.itemHovered() then ui.setTooltip('The white marker posts snap and fly away when a car hits them.\nThey never slow the car down, damage it or invalidate a lap.') end
  if not IMP.breakable then ui.pushDisabled() end
  ui.setNextItemWidth(ui.availableSpaceX())
  local v, cambiato = ui.slider('##volume', IMP.volume * 100, 0, 150, 'Volume: %.0f%%', true); if cambiato then scrivi('volume', v / 100) end
  if ui.button('Stand all posts up again', vec2(ui.availableSpaceX(), 0)) then daAzzerare = true end
  if not IMP.breakable then ui.popDisabled() end
  ui.offsetCursorY(6)
  if spento then ui.textWrapped('Stopped after an error. It will try again at the next session; details are in the CSP log.')
  elseif pronto and N == 0 then ui.textWrapped('No marker posts found in this layout.')
  else ui.textDisabled(string.format('%d posts, %d broken. %.2f ms per frame.', N, rotti, costo)) end
end
pcall(function()
  ui.addSettings({ icon = ui.Icons.Settings, name = 'Roadside posts', id = 'mesocco_posts', category = 'settings', size = { default = vec2(380, 220), min = vec2(300, 180), max = vec2(560, 400) } }, function()
    local ok, e = pcall(pannello); if not ok and errori < 3 then sbaglio(e) end
  end)
end)
