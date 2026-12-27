-- MEZZI: tutto cio' che di un'auto posteggiata si vede e si tocca.
--   * modelli: le auto senza marca fatte per la pista (generiche.lua), autopostale, autocarro e furgone.
--   * istanze: un'istanza = un modello con il suo colore, le luci e l'ombra. Si riusano: niente oggetti nuovi a ogni fotogramma.
--   * pose: dove sta il veicolo, con le quattro ruote appoggiate al suolo.
--   * corpi: i corpi rigidi contro cui ci si scontra. Finche' nessuno li tocca stanno fermi; dopo un urto e' la fisica a muovere tutto.
-- Assi del veicolo: x a sinistra, y in alto, z avanti. Metri, secondi, radianti.

local Z = { modelli = {}, scelti = {}, istanze = {}, conta = { istanze = 0, corpi = 0 } }

local floor, sqrt, abs, min, max, sin, cos = math.floor, math.sqrt, math.abs, math.min, math.max, math.sin, math.cos
local DIR, RADICE, URTI               -- cartella dello script, nodo delle auto nella scena, urti.lua
local sim = ac.getSim()
local GIU = vec3(0, -1, 0)
local V1, COL = vec3(), rgb()
local FISICA = false                  -- vero se il gioco permette allo script di usare la fisica
local adesso = 0                      -- secondi veri da quando lo script gira

------------------------------------------------------------------------------------------------------------------------ avvisi (una volta sola)
local detti = {}
function Z.avviso(chiave, testo)
  if detti[chiave] then return end
  detti[chiave] = true
  pcall(ac.log, 'Parked cars: ' .. tostring(testo))
end

-------------------------------------------------------------------------------------------------------------------------------- mezzi propri
-- misure in metri, stesse voci di generiche.lua; tinte = texture della carrozzeria, ripetute secondo quanto un colore e' comune
local PROPRI = {
  { id = 'furgone', file = 'furgone.kn5', kg = 2150, zf = 1.70, zr = -1.70, xf = .87, xr = .87, yf = .35, yr = .35, rf = .35, rr = .35, av = 2.74, di = 2.98, w = 1.00, h = 2.40, c0 = -2.85, c1 = 1.15,
    la = { .76, .90, 2.70 }, lp = { .87, 1.42, -2.92 }, vernice = '{ material:furgone }', tinte = { 'furgone_bianco.dds', 'furgone_bianco.dds', 'furgone_bianco.dds', 'furgone_grigio.dds', 'furgone_blu.dds', 'furgone_rosso.dds' } },
  { id = 'autopostale', file = 'autopostale.kn5', kg = 11500, zf = 2.60, zr = -2.60, xf = 1.08, xr = 1.02, yf = .48, yr = .48, rf = .48, rr = .48, av = 5.10, di = 5.57, w = 1.25, h = 3.10, c0 = -5.50, c1 = 4.90,
    la = { .95, .81, 5.08 }, lp = { .97, .95, -5.58 } },
  { id = 'camion', file = 'autocarro.kn5', kg = 9500, zf = 2.30, zr = -2.30, xf = 1.02, xr = .96, yf = .48, yr = .48, rf = .48, rr = .48, av = 3.61, di = 5.20, w = 1.25, h = 3.57, c0 = -5.18, c1 = 1.55,
    la = { .95, .52, 3.62 }, lp = { 1.02, .82, -5.20 }, vernice = '{ material:autocarro }', tinte = { 'autocarro_bianco.dds', 'autocarro_bianco.dds', 'autocarro_blu.dds', 'autocarro_rosso.dds' } },
}
---------------------------------------------------------------------------------------------------------------------------------- preparazione
local function esiste(f) local ok, r = pcall(io.fileExists, f); return ok and r end

-- modulo = funzione che carica un file Lua accanto a questo; cartella = quella dello script principale
function Z.prepara(modulo, cartella)
  DIR, URTI = cartella, modulo('auto_ferme/urti')
  local ok, si = pcall(physics.allowed); FISICA = ok and si == true
  Z.fisica = FISICA
  if not FISICA then Z.avviso('fisica', 'physics is not available to track scripts here: vehicles are shown without collisions') end
  for _, m in ipairs(PROPRI) do
    m.proprio = true; Z.modelli[m.id] = m
    if not esiste(DIR .. '/auto_ferme/' .. m.file) then m.rotto = true; Z.avviso(m.id, 'missing file ' .. m.file) end
  end
  -- auto generiche: file = versione lontana, vicino = versione completa
  local okg, gen = pcall(modulo, 'auto_ferme/generiche')
  Z.generiche = {}
  if okg and type(gen) == 'table' then
    for _, m in ipairs(gen) do
      m.generica = true
      if esiste(DIR .. '/auto_ferme/' .. m.file) then Z.generiche[#Z.generiche + 1] = m; Z.modelli[m.id] = m else Z.avviso(m.id, 'missing file ' .. m.file) end
    end
  else Z.avviso('generiche', 'generic cars not loaded: ' .. tostring(gen)) end
  -- un numero per ogni modello: serve al registro dei replay
  Z.numerati = {}
  for _, t in ipairs{ PROPRI, Z.generiche } do for _, m in ipairs(t) do Z.numerati[#Z.numerati + 1] = m; m.numero = #Z.numerati end end
  for _, m in ipairs(Z.numerati) do
    m.zc = (m.zf + m.zr) / 2                                  -- centro fra gli assi
    m.y0 = ((m.yf - m.rf) + (m.yr - m.rr)) / 2                -- quota del suolo nel modello (quasi sempre 0)
    m.L = m.zf - m.zr
  end
end

-- le auto che si possono incontrare in questa gara
function Z.scegliModelli()
  Z.scelti = {}
  for _, m in ipairs(Z.generiche) do if not m.rotto then Z.scelti[#Z.scelti + 1] = m end end
  if #Z.scelti == 0 then Z.avviso('nessuna', 'no cars available: only vans, buses and trucks will be parked') end
  return Z.scelti
end

-- sorteggio pesato fra le auto di un elenco. va(m) = si puo' prendere?
local function sorteggia(elenco, tipo, scelta, va)
  for giro = 1, 2 do                                           -- prima fra le auto adatte al carattere, poi fra tutte
    local function peso(m) return (m.rotto or va and not va(m)) and 0 or giro == 2 and 1 or sqrt(m.chi and m.chi[tipo] or 0) end      -- radice: poche auto, che almeno si alternino
    local tot = 0; for _, m in ipairs(elenco) do tot = tot + peso(m) end
    if tot > 0 then
      local x, ultimo = scelta * tot, nil
      for _, m in ipairs(elenco) do local p = peso(m); if p > 0 then x = x - p; ultimo = m; if x <= 1e-9 then return m end end end
      return ultimo
    end
  end
end

-- il modello per un posto. scelta = numero a caso fra 0 e 1
function Z.modelloPer(tipo, scelta)
  local proprio = Z.modelli[tipo]
  if proprio and proprio.proprio and not proprio.rotto then return proprio end
  return sorteggia(Z.scelti, tipo, scelta) or Z.modelli.furgone      -- riserva: il furgone della pista
end

---------------------------------------------------------------------------------------------------------------------- caricamento, uno per volta
local coda, inCorso, daQuando = {}, nil, 0

-- mette in coda un modello della pista (cartella auto_ferme). arrivato(ref) riceve il modello, mancato(errore) dice che non c'e' stato niente da fare
local function carica(I, file, arrivato, mancato)
  coda[#coda + 1] = { arrivato = arrivato, mancato = mancato, prova = function(q, giro)
    local function risposta(err, ref)
      if inCorso ~= q then return end                            -- risposta arrivata troppo tardi
      if err and err ~= '' or not ref then
        if giro == 1 then q:prova(2) else inCorso = nil; mancato(err or 'no model') end
        return
      end
      inCorso = nil
      local ok, e = pcall(arrivato, ref)
      if not ok then mancato(e) end
    end
    -- prima il percorso relativo, come nella documentazione di CSP; se non va, quello intero
    local ok, e = pcall(function() I.root:loadKN5Async((giro == 1 and '' or DIR .. '/') .. 'auto_ferme/' .. file, risposta) end)
    if not ok then risposta(tostring(e)) end
  end }
end
function Z.caricamenti(dt)
  adesso = adesso + dt
  if inCorso then
    daQuando = daQuando + dt
    if daQuando < 25 then return end                            -- un caricamento che non risponde non blocca gli altri
    local q = inCorso; inCorso = nil; q.mancato('no answer after 25 s')
  end
  local q = table.remove(coda, 1)
  if q then inCorso, daQuando = q, 0; q:prova(1) end
end
function Z.inAttesa() return #coda + (inCorso and 1 or 0) end

---------------------------------------------------------------------------------------------------------------------------------------- istanze
-- quanto brillano (di notte, a luce piena)
local EM_FARI, EM_POS, EM_STOP, EM_FRECCE = { 42, 40, 34 }, { 11, .10, .05 }, { 60, .6, .35 }, { 46, 17, 1 }

local function vuoto(r) return r == nil or #r == 0 end
local function trova(ref, filtro)
  if not filtro then return nil end
  local r = ref:findMeshes(filtro)
  if vuoto(r) then return nil end
  return r
end

-- prepara un modello appena caricato: vernice, luci, ruote, pezzi da nascondere
local function allestisci(I, ref, m)
  local X = { ref = ref, acceso = {} }
  local v = trova(ref, m.vernice)
  if v then
    v:ensureUniqueMaterials(); X.vernice = v
  end
  X.ant, X.post, X.stop, X.fsx, X.fdx = trova(ref, 'LUCI_ANT'), trova(ref, 'LUCI_POS'), trova(ref, 'LUCI_STOP'), trova(ref, 'FRECCE_SX'), trova(ref, 'FRECCE_DX')
  for _, k in ipairs{ 'ant', 'post', 'stop', 'fsx', 'fdx' } do if X[k] then X[k]:ensureUniqueMaterials() end end
  local r, n = {}, 0
  for i, w in ipairs{ 'WHEEL_LF', 'WHEEL_RF', 'WHEEL_LR', 'WHEEL_RR' } do
    local q = ref:findNodes(w)
    if not vuoto(q) then r[i] = q:getTransformationRaw(); if r[i] then n = n + 1 end end
  end
  if n == 4 then X.ruote = r end
  return X
end

local function applicaTinta(I)
  local m, t = I.m, I.m.tinte and I.m.tinte[I.tinta]
  if not t then return end
  for q = 1, 2 do
    local X = q == 1 and I.C or q == 2 and I.D
    if X and X.vernice and X.tinta ~= I.tinta then
      X.tinta = I.tinta
      -- i mezzi della pista cambiano tutta la texture, le auto solo la vernice
      X.vernice:setMaterialTexture(m.proprio and 'txDiffuse' or 'txDetail', DIR .. '/auto_ferme/' .. t)
    end
  end
end

local function fallito(m, e)
  if m.rotto then return end
  m.rotto = true
  Z.avviso('rotto' .. m.id, 'cannot use model ' .. m.id .. ': ' .. tostring(e))
end

local function caricaD(I)
  local m = I.m
  carica(I, m.file, function(ref) I.D = allestisci(I, ref, m); applicaTinta(I) end, function(e) I.D = nil; fallito(m, e) end)
end

local function caricaC(I)
  local m = I.m
  I.chiestoC = true
  carica(I, m.vicino, function(ref) local X = allestisci(I, ref, m); X.ref:setVisible(false); I.C = X; applicaTinta(I) end,
    function(e) I.C = nil; Z.avviso('vicino' .. m.id, 'closer model not usable for ' .. m.id .. ': ' .. tostring(e)) end)
end

local function nuovaIstanza(m)
  local I = { m = m, libera = true, tinta = 1 }
  I.root = RADICE:createBoundingSphereNode('SANBE_PARKED', max(m.av, m.di) + .8)
  pcall(function() I.root:setVirtualCarFlag(true) end)
  I.root:setVisible(false)
  I.tr = I.root:getTransformationRaw()
  m.tinte = m.tinte or { false }
  caricaD(I)
  local t = Z.istanze[m.id]; if not t then t = {}; Z.istanze[m.id] = t end
  t[#t + 1] = I
  Z.conta.istanze = Z.conta.istanze + 1
  return I
end

-- troppe istanze in giro: se ne butta una libera del modello che ne ha di piu' (mai una che si sta ancora caricando)
local MASSIMO = 64
local function sfoltisci(m)
  local meglio, quante = nil, 0
  for _, a in ipairs(Z.numerati) do
    local t = Z.istanze[a.id]
    if t and a ~= m then
      local n = 0; for _, I in ipairs(t) do if I.libera and I.D and (not I.chiestoC or I.C) then n = n + 1 end end
      if n > quante then meglio, quante = t, n end
    end
  end
  if not meglio then return false end
  for i, I in ipairs(meglio) do
    if I.libera and I.D and (not I.chiestoC or I.C) then
      table.remove(meglio, i); I.root:dispose(); Z.conta.istanze = Z.conta.istanze - 1
      return true
    end
  end
end

-- prende un'istanza libera, se possibile gia' del colore giusto. nil = non ancora pronta. chi = numero del veicolo
function Z.prendi(m, colore, chi)
  if m.rotto then return nil end
  if not RADICE then RADICE = ac.findNodes('carsRoot:yes') end
  m.tinte = m.tinte or { false }
  local tinta = 1 + floor(min(.99999, colore) * #m.tinte)
  local t, scelta, altre = Z.istanze[m.id], nil, 0
  for _, I in ipairs(t or {}) do
    if I.libera then
      if I.D then if I.tinta == tinta then scelta = I; break end; scelta = scelta or I else altre = altre + 1 end
    end
  end
  if not scelta then
    if altre == 0 and (Z.conta.istanze < MASSIMO or sfoltisci(m)) then nuovaIstanza(m) end      -- si prepara per la prossima volta: caricare richiede qualche fotogramma
    return nil
  end
  scelta.libera = false; scelta.tinta = tinta; scelta.chi = chi
  local ok, e = pcall(applicaTinta, scelta)
  if not ok then Z.avviso('tinta', 'paint not applied: ' .. tostring(e)) end
  scelta.nuova = true
  return scelta
end

function Z.lascia(I)
  if not I or I.libera then return end
  I.libera = true
  I.root:setVisible(false)
end

-- carica in anticipo un'istanza per ogni auto scelta: cosi' non ci sono scatti in gara
function Z.anticipa()
  for _, m in ipairs(Z.scelti) do if not Z.istanze[m.id] and not m.rotto then if not RADICE then RADICE = ac.findNodes('carsRoot:yes') end; nuovaIstanza(m) end end
  for _, id in ipairs{ 'furgone', 'autopostale' } do local m = Z.modelli[id]; if m and not m.rotto and not Z.istanze[id] then if not RADICE then RADICE = ac.findNodes('carsRoot:yes') end; nuovaIstanza(m) end end
end

-------------------------------------------------------------------------------------------------------------------------------------------- luci
-- livello arrotondato a decimi e scritto solo se cambia
local function lampada(X, chiave, livello, c)
  local r = X[chiave]
  if not r then return end
  livello = floor(livello * 10 + .5) / 10
  if X.acceso[chiave] == livello then return end
  X.acceso[chiave] = livello
  COL.r, COL.g, COL.b = c[1] * livello, c[2] * livello, c[3] * livello
  r:setMaterialProperty('ksEmissive', COL)
end
-- l = { fari, pos, stop, sx, dx } livelli da 0 a 1 (fari fino a 2,5 quando lampeggia)
local function luci(I, vicino, l)
  local X = vicino and I.C or I.D
  if X then
    lampada(X, 'ant', l.fari, EM_FARI)
    -- certi modelli hanno posizione e stop nello stesso pezzo: chi non ha la posizione usa lo stop a mezza luce
    lampada(X, 'post', l.pos, EM_POS)
    lampada(X, 'stop', X.post and l.stop or max(l.stop, l.pos * .1), EM_STOP)
    lampada(X, 'fsx', l.sx, EM_FRECCE); lampada(X, 'fdx', l.dx, EM_FRECCE)
  end
end

-------------------------------------------------------------------------------------------------------------------------------- quello che si vede
-- posa sullo schermo l'istanza I con la posa P. d = distanza apparente dalla telecamera (gia' corretta per lo zoom)
function Z.mostra(I, P, d, l)
  I.tr:set(P.m)
  if I.nuova then I.nuova = nil; I.root:setVisible(true); I.root:clearMotion() end
  local m = I.m
  local vicino = false
  if not m.proprio then
    if d < 60 and not I.chiestoC then caricaC(I) end
    vicino = I.C ~= nil and d < (I.vicino and 52 or 44)
    if I.C and I.vicino ~= vicino then
      I.vicino = vicino
      I.C.ref:setVisible(vicino); I.D.ref:setVisible(not vicino)
    end
  end
  -- ruote: girano e sterzano solo nei modelli che le hanno separate
  local X = vicino and I.C or I.D
  local r = X and X.ruote
  if r and d < 160 then
    local s, c = sin(P.giro), cos(P.giro)
    local ss, cs = sin(P.sterzo), cos(P.sterzo)
    for i = 1, 4 do
      local t = r[i]
      if i < 3 then t.side:set(cs, 0, -ss); t.up:set(s * ss, c, s * cs); t.look:set(c * ss, -s, c * cs)
      else t.up:set(0, c, s); t.look:set(0, -s, c) end
      t.position.y = (i < 3 and m.yf or m.yr) + P.molla[i]
    end
  end
  luci(I, vicino, l)
  -- ombra finta sotto l'auto, come quella delle auto del gioco
  if d < 130 then
    if I.ombra == nil then
      I.ombra = false
      pcall(function()
        local x, a, b, y = m.w * 1.12, m.av + .12, -m.di - .12, m.y0 + .012
        local o = I.root:createFakeShadow{ points = { vec3(-x, y, a), vec3(x, y, a), vec3(-x, y, b), vec3(x, y, b) }, opacity = .9, squaredness = vec2(1.2, 2) }
        if o then o:setFakeShadowOpacity(.9); I.ombra, I.opacita = o, .9 end
      end)
    end
    if I.ombra then
      local o = P.capovolta and 0 or .9
      if I.opacita ~= o then I.opacita = o; I.ombra:setFakeShadowOpacity(o) end
    end
  elseif I.ombra and I.opacita ~= 0 then I.opacita = 0; I.ombra:setFakeShadowOpacity(0) end
end

------------------------------------------------------------------------------------------------------------------------------------------- pose
function Z.nuovaPosa()
  local m = mat4x4.identity()
  return { m = m, corr = { 0, 0, 0, 0 }, molla = { 0, 0, 0, 0 }, ruotaV = { 0, 0, 0, 0 }, contatti = { vec3(), vec3(), vec3(), vec3() }, h = { 0, 0, 0, 0 }, giro = 0, sterzo = 0, tp = 0, tr = 0, dl = 0 }
end

function Z.azzeraPosa(P)
  for i = 1, 4 do P.corr[i], P.molla[i], P.ruotaV[i] = 0, 0, 0 end
  P.giro, P.sterzo, P.tp, P.tr, P.dl = 0, 0, 0, 0, 0
  P.urtata, P.ferma, P.capovolta, P.appoggiata, P.insisti, P.compenso, P.tF, P.storta = nil, nil, nil, nil, nil, nil, nil, nil
end

-- mette l'auto sul piano delle quattro quote P.h (anteriore sinistra, anteriore destra, posteriore sinistra, posteriore destra).
-- cx, cz = centro fra gli assi; fx, fz = direzione del muso (lunga 1); tp, tr = beccheggio e rollio in piu'
local function piano(P, m, cx, cz, fx, fz, tp, tr)
  local h = P.h
  local hc = (h[1] + h[2] + h[3] + h[4]) * .25
  local sp = ((h[1] + h[2]) - (h[3] + h[4])) * .5 / m.L              -- pendenza in avanti
  local sr = ((h[1] - h[2]) / m.xf + (h[3] - h[4]) / m.xr) * .25     -- pendenza verso sinistra
  -- quanto ogni ruota si scosta dal piano: lo prende la sospensione
  local a, xf, xr, l2 = P.molla, m.xf, m.xr, m.L * .5
  a[1] = h[1] - (hc + sp * l2 + sr * xf) - (tp * l2 + tr * xf)
  a[2] = h[2] - (hc + sp * l2 - sr * xf) - (tp * l2 - tr * xf)
  a[3] = h[3] - (hc - sp * l2 + sr * xr) - (-tp * l2 + tr * xr)
  a[4] = h[4] - (hc - sp * l2 - sr * xr) - (-tp * l2 - tr * xr)
  sp, sr = sp + tp, sr + tr
  local n = 1 / sqrt(1 + sp * sp)
  local lx, ly, lz = fx * n, sp * n, fz * n                          -- avanti
  local sx, sy, sz = fz, sr, -fx                                     -- sinistra, poi resa perpendicolare
  local k = sx * lx + sy * ly + sz * lz; sx, sy, sz = sx - lx * k, sy - ly * k, sz - lz * k
  n = 1 / sqrt(sx * sx + sy * sy + sz * sz); sx, sy, sz = sx * n, sy * n, sz * n
  local M = P.m
  M.side:set(sx, sy, sz)
  M.up:set(ly * sz - lz * sy, lz * sx - lx * sz, lx * sy - ly * sx)  -- avanti x sinistra, scritto a mano: il prodotto vettoriale di CSP ha il segno opposto
  M.look:set(lx, ly, lz)
  M.position:set(cx - lx * m.zc, hc - m.y0 - ly * m.zc, cz - lz * m.zc)
end

-- quota del suolo sotto (x, z) partendo da un metro sopra y; nil se non c'e' niente
local function suolo(x, y, z, su, giu)
  V1:set(x, y + su, z)
  local d = physics.raycastTrack(V1, GIU, su + giu)
  if d and d >= 0 then return y + su - d end
end
Z.suolo = suolo

-- posa di un'auto ferma con il centro in (x, z) e il muso verso (fx, fz). Restituisce falso se non c'e' suolo buono sotto le quattro ruote.
-- y = quota attesa del suolo; stimata = vero se e' solo indicativa (allora si cerca piu' in alto e piu' in basso)
function Z.posaFerma(P, m, x, y, z, fx, fz, stimata)
  Z.azzeraPosa(P)
  local a, b, q0, q1 = P.h, m.L * .5, 1e9, -1e9
  for i = 1, 4 do
    local s = (i % 2 == 1 and 1 or -1) * (i < 3 and m.xf or m.xr); local l = i < 3 and b or -b
    local h = suolo(x + fx * l + fz * s, y, z + fz * l - fx * s, stimata and 10 or 2.5, stimata and 20 or 4)
    if not h then return false end
    a[i] = h; q0, q1 = min(q0, h), max(q1, h)
  end
  if q1 - q0 > .16 * m.L + .25 then return false end                  -- gradino o scarpata: non ci si parcheggia
  piano(P, m, x, z, fx, fz, 0, 0)
  for i = 1, 4 do if abs(P.molla[i]) > .12 then return false end end
  return true
end

---------------------------------------------------------------------------------------------------------------------------------- corpi rigidi
local fermi, attesa = {}, {}          -- corpi pronti da riusare; corpi appena lasciati, che la fisica deve ancora togliere dal mondo
local mossi = {}                      -- pose dei veicoli che in questo momento muove la fisica
Z.vere = {}                           -- le auto vere {x, z, viva}: le mette lo script principale

-- le scatole sono un poco piu' piccole della carrozzeria: contro le auto vere arriva sempre prima il calcolo di urti.lua, il contatto di CSP resta per
-- muri, terreno e altri veicoli
local function forma(m)
  local y0, w = m.y0, m.w
  local b0, b1 = .20 + (m.h > 2 and .12 or 0), m.h * .60
  return {
    physics.Collider.Box(vec3(2 * w - .20, b1 - b0, m.av + m.di - .28), vec3(0, y0 + (b0 + b1) * .5, (m.av - m.di) * .5)),
    physics.Collider.Box(vec3(2 * w * .80, m.h - b1, m.c1 - m.c0 + .15), vec3(0, y0 + (m.h + b1) * .5, (m.c0 + m.c1) * .5)),
  }
end

local function corpoNuovo(c, m)
  local b = physics.RigidBody(forma(m), m.kg, vec3(0, m.y0 + m.h * .40, m.zc), false, false)      -- libero dalla nascita, e mai semi-dinamico: vedi urti.lua
  if not b then error('no rigid body') end
  b:setDamping(.00002, .00002, true)              -- niente freni invisibili: rallentano le gomme e i muri
  b:onCollision(function(auto) c.da = auto or -1 end)
  c.b = b
end

function Z.prendiCorpo(P, m)
  if not FISICA then return end
  local t = fermi[m.id]
  local c = t and table.remove(t)
  if not c then
    c = { m = m }
    local ok, e = pcall(corpoNuovo, c, m)
    if not ok then FISICA = false; Z.fisica = false; Z.avviso('corpo', 'rigid bodies not available: ' .. tostring(e)); return end
    Z.conta.corpi = Z.conta.corpi + 1
  end
  c.b:setTransformation(P.m, false)
  c.b:setInWorld(true)
  c.b:setEnabled(not P.parcheggiata)                          -- spento sta fermo, ma ci si sbatte lo stesso
  c.nato, c.da = adesso, nil
  P.corpo = c
end

function Z.lasciaCorpo(P)
  local c = P.corpo
  if not c then return end
  P.corpo = nil; mossi[P] = nil
  c.b:setInWorld(false); c.b:setEnabled(false)
  attesa[#attesa + 1] = c; c.t = .5
end

function Z.riposo(dt)
  for i = #attesa, 1, -1 do
    local c = attesa[i]; c.t = c.t - dt
    if c.t <= 0 then table.remove(attesa, i); local t = fermi[c.m.id]; if not t then t = {}; fermi[c.m.id] = t end; t[#t + 1] = c end
  end
end

-- c'e' vicino un altro veicolo mandato a spasso da un urto?
local function sbandato(P)
  local p = P.m.position
  for Q in pairs(mossi) do if Q ~= P and (Q.m.position.x - p.x) ^ 2 + (Q.m.position.z - p.z) ^ 2 < 64 then return true end end
  return false
end

-- un'auto vera sta per finirgli addosso? Allora la spinta si calcola adesso, prima che le carrozzerie si compenetrino (vedi urti.lua)
local function previsto(P, m, dt, minimo)
  local p = P.m.position
  for i = 1, #Z.vere do
    local r = Z.vere[i]
    if r.viva and (r.x - p.x) ^ 2 + (r.z - p.z) ^ 2 < 900 then
      local c = ac.getCar(i - 1)
      local u = c and URTI.prevedi(c, P, m, dt * 1.4 + .012)
      if u and (u.colpo > minimo or u.dentro > .12) then
        URTI.colpisci(P, u); URTI.rincula(i - 1, c, u); Z.conta.previsti = (Z.conta.previsti or 0) + 1
        return true
      end
    end
  end
  return false
end

-- qualcuno l'ha appena urtato? Di solito l'urto e' previsto; se no lo dice CSP (c.da = numero dell'auto vera, -1 = altro: contano solo i veicoli sbandati)
function Z.toccato(P, m, dt)
  local c = P.corpo
  local da = c.da; c.da = nil
  if adesso - c.nato < .1 then return false end                       -- la fisica gira in un altro filo: appena messo si aspetta un attimo
  if previsto(P, m, dt, .3) then da = nil
  elseif da == nil or da < 0 and not sbandato(P) then
    if P.parcheggiata and c.b:isEnabled() then c.b:setEnabled(false); c.b:setTransformation(P.m, false) end      -- svegliato senza che nessuno l'abbia toccato: torna al suo posto
    return false
  else P.insisti, P.compenso, P.vx, P.vy, P.vz, P.wx, P.wy, P.wz = 0, nil, 0, 0, 0, 0, 0, 0; c.b:setEnabled(true) end
  P.urtata, P.ferma, P.tU, P.fermaDa = true, false, 0, 0; mossi[P] = true
  for i = 1, 4 do P.ruotaV[i] = P.parcheggiata and 0 or P.vel or 0 end
  return true
end

-- dopo l'urto: la fisica di CSP muove il corpo, urti.lua ci mette sospensioni, gomme e freni. Restituisce vero quando e' fermo.
function Z.dopoUrto(P, m, dt, lontano)
  local b = P.corpo.b
  P.tF = (P.tF or 0) + dt                                             -- da quanto e' fermo
  if (P.ferma or P.tU > .1) and previsto(P, m, dt, P.ferma and .25 or -2) then P.ferma, P.fermaDa = false, 0      -- colpito un'altra volta, o spinto
  elseif P.ferma then
    if P.tF < .2 or not b:isEnabled() then return true end            -- (CSP dice "spento" con un fotogramma di ritardo)
    P.insisti, P.compenso = 0, nil                                    -- svegliato da un altro veicolo
  end
  P.ferma = false; P.tU = P.tU + dt; mossi[P] = true
  local v, w = URTI.passo(P, m, dt, P.tU > .5 or P.parcheggiata == true)      -- chi viene urtato ci mette mezzo secondo a frenare; chi era fermo ha il freno a mano
  P.giro = (P.giro + P.ruotaV[1] * dt / m.rf) % 6.2831853
  -- e' fermo? Col passare dei secondi ci si accontenta di piu': in salita, o con pochi fotogrammi al secondo, potrebbe non fermarsi mai del tutto
  local c = lontano and .5 or min(1, max(0, (P.tU - 1.5) / 4))
  if P.tU > .5 and v < .15 + .9 * c and w < .03 + .3 * c and not (P.storta and P.tU < 15) then
    P.fermaDa = P.fermaDa + dt
    if P.fermaDa > .12 then b:setEnabled(false); P.ferma, P.tF = true, 0; P.vx, P.vy, P.vz, P.wx, P.wy, P.wz = 0, 0, 0, 0, 0, 0; mossi[P] = nil; return true end
  else P.fermaDa = 0 end
  return false
end

function Z.chiudi()                    -- lo script si ferma: si toglie tutto dalla scena
  for _, t in pairs(Z.istanze) do for _, I in ipairs(t) do pcall(function() I.root:dispose() end) end end
  -- i corpi rigidi restano in memoria, spenti e fuori dal mondo: buttarli via (dispose) mentre la fisica li usa ancora fa chiudere il gioco
  Z.istanze = {}
end

return Z
