-- REGISTRO: il replay di Assetto Corsa non sa niente delle auto messe dagli script. Qui si tiene memoria di dove erano, cinque volte al
-- secondo, per rivederle nel replay fatto subito dopo la gara. Nei replay salvati e riaperti piu' tardi le auto posteggiate non ci sono.
--
-- Un foglio = { t, chiave, 14 numeri, chiave, 14 numeri, ... }: chiave = numero del veicolo (negativo = posto auto numero -chiave),
-- poi posizione, direzione del muso, direzione in alto, angolo ruote, sterzo, luci, modello, colore.

local M = {}; M.__index = M
local floor, sqrt = math.floor, math.sqrt
local PASSO, MASSIMO, CAMPI = .2, 4500, 15        -- un foglio ogni 0,2 s, al massimo 15 minuti

function M.nuovo() return setmetatable({ fogli = {}, primo = 1, ultimo = 0, attesa = 0 }, M) end

function M:pulisci() self.fogli, self.primo, self.ultimo, self.attesa = {}, 1, 0, 0 end

-- e' ora di un foglio nuovo? restituisce il foglio da riempire (quello piu' vecchio si riusa)
function M:foglio(t, dt)
  self.attesa = self.attesa - dt
  if self.attesa > 0 then return nil end
  self.attesa = PASSO
  local f
  if self.ultimo - self.primo + 1 >= MASSIMO then f = self.fogli[self.primo]; self.fogli[self.primo] = nil; self.primo = self.primo + 1 end
  f = f or {}
  self.ultimo = self.ultimo + 1; self.fogli[self.ultimo] = f
  f[1] = t; f.n = 1
  return f
end

function M.scrivi(f, chiave, P, luci, modello, colore)
  local n, m = f.n, P.m
  local p, l, u = m.position, m.look, m.up
  f[n + 1], f[n + 2], f[n + 3], f[n + 4] = chiave, p.x, p.y, p.z
  f[n + 5], f[n + 6], f[n + 7] = l.x, l.y, l.z
  f[n + 8], f[n + 9], f[n + 10] = u.x, u.y, u.z
  f[n + 11], f[n + 12], f[n + 13], f[n + 14], f[n + 15] = P.giro, P.sterzo, luci, modello, colore
  f.n = n + CAMPI
end

-- i due fogli attorno all'istante t e la frazione fra i due (nil se non ce ne sono)
function M:attorno(t)
  local a, b = self.primo, self.ultimo
  if b < a then return nil end
  local F = self.fogli
  if t <= F[a][1] then return F[a], F[a], 0 end
  if t >= F[b][1] then return F[b], F[b], 0 end
  while b - a > 1 do local c = floor((a + b) / 2); if F[c][1] <= t then a = c else b = c end end
  local d = F[b][1] - F[a][1]
  return F[a], F[b], d > 0 and (t - F[a][1]) / d or 0
end

local function cerca(f, chiave) for n = 1, f.n - 1, CAMPI do if f[n + 1] == chiave then return n end end end

-- mette nella posa P il veicolo scritto alla riga n del foglio a, mescolato col foglio b. Restituisce luci, modello, colore
function M.leggi(P, a, n, b, k)
  local q = a ~= b and cerca(b, a[n + 1]) or nil
  if not q then b, q, k = a, n, 0 end
  local function v(i) local x = a[n + i]; return x + (b[q + i] - x) * k end
  local m = P.m
  m.position:set(v(2), v(3), v(4))
  local lx, ly, lz = v(5), v(6), v(7); local s = 1 / sqrt(lx * lx + ly * ly + lz * lz); lx, ly, lz = lx * s, ly * s, lz * s
  local ux, uy, uz = v(8), v(9), v(10); s = ux * lx + uy * ly + uz * lz; ux, uy, uz = ux - lx * s, uy - ly * s, uz - lz * s
  s = 1 / sqrt(ux * ux + uy * uy + uz * uz); ux, uy, uz = ux * s, uy * s, uz * s
  m.look:set(lx, ly, lz); m.up:set(ux, uy, uz)
  m.side:set(uy * lz - uz * ly, uz * lx - ux * lz, ux * ly - uy * lx)         -- alto x avanti = sinistra
  local g0, g1 = a[n + 11], b[q + 11]; if g1 < g0 then g1 = g1 + 6.2831853 end
  P.giro, P.sterzo = g0 + (g1 - g0) * k, v(12)
  return a[n + 13], a[n + 14], a[n + 15]
end

M.CAMPI = CAMPI
return M
