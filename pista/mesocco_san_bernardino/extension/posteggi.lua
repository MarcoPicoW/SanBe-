-- POSTEGGI: le auto parcheggiate lungo la strada. A ogni inizio di gara si tira a sorte quali posti sono occupati e da chi.
-- I posti stanno in posteggi_dati.lua (x, z = centro del mezzo; dx, dz = verso del muso; tipo; p = probabilita' di trovarci qualcuno).
-- Modelli, colori, appoggio al suolo e urti sono in auto_ferme/mezzi.lua. Lo carica auto_ferme.lua: da solo non fa niente.

local Q = {}; Q.__index = Q

local sqrt, min, max, sin, cos, floor = math.sqrt, math.min, math.max, math.sin, math.cos, math.floor
local VISTA, FISICA = 260, 90             -- metri: entro quanto si disegnano (dalla telecamera) e diventano solide (da un'auto vera)
local MASSIMO = 36                        -- auto disegnate insieme (i modelli leggeri hanno una o due mesh: costano poco)
local SPENTE = { fari = 0, pos = 0, stop = 0, sx = 0, dx = 0 }
local ALLARME = { fari = 0, pos = 0, stop = 0, sx = 1, dx = 1 }

-- quota(x, z) = altezza della strada li' vicino: serve solo se i dati non hanno la y
function Q.nuovi(dati, mezzi, quota)
  local s = setmetatable({ Z = mezzi, posti = {}, attivi = {}, giro = 0, conta = { occupati = 0, scartati = 0, urti = 0 } }, Q)
  for _, d in ipairs(dati or {}) do
    local l = sqrt((d.dx or 0) ^ 2 + (d.dz or 0) ^ 2)
    if d.x and d.z and l > .01 then
      s.posti[#s.posti + 1] = { n = #s.posti + 1, x = d.x, z = d.z, y = d.y or quota(d.x, d.z), stimata = d.y == nil, fx = d.dx / l, fz = d.dz / l, tipo = d.tipo or 'auto', p = max(0, min(1, d.p or .5)), gruppo = d.gruppo }
    end
  end
  return s
end

-- le probabilita' dei posti dicono quali si riempiono prima; il cursore dice quanti in tutto: si cerca il fattore che da' la percentuale chiesta
function Q:fattore(quota)
  local n = #self.posti
  if n == 0 or quota <= 0 then return 0 end
  local a, b = 0, 1000
  for _ = 1, 40 do
    local c, s = (a + b) / 2, 0
    for _, p in ipairs(self.posti) do s = s + min(1, c * p.p) end
    if s / n < quota then a = c else b = c end
  end
  return b
end

local function lascia(self, p)
  self.Z.lascia(p.I); p.I = nil
  if p.P and p.P.corpo then self.Z.lasciaCorpo(p.P) end
end

-- libera tutti i posti
function Q:svuota()
  for _, p in ipairs(self.posti) do lascia(self, p); p.occupato = false; p.pronto = nil; p.quando = nil end
  for i = #self.attivi, 1, -1 do self.attivi[i] = nil end
  self.conta.occupati, self.conta.scartati, self.conta.urti = 0, 0, 0
end

-- che cosa c'e' in un posto. prima, ancora = le auto dei due posti precedenti: in una fila di stalli non se ne vedono due uguali di seguito
local function modello(self, tipo, dado, prima, ancora)
  local Z = self.Z
  local a, b = dado(), dado()
  if tipo == 'bus' then return Z.modelloPer('autopostale', 0) end
  if tipo == 'camion' then return Z.modelloPer('camion', 0) end
  if tipo == 'furgone' and a < .7 then return Z.modelloPer('furgone', 0) end
  local n = #Z.scelti
  for giro = 1, 3 do
    local i = floor(b * n)
    for k = 1, n do
      local m = Z.scelti[1 + (i + k) % n]
      -- le berline lunghe non stanno in uno stallo normale
      if not m.rotto and (giro == 3 or m.av + m.di < 4.8) and (giro > 1 or m ~= prima and m ~= ancora) then return m end
    end
  end
  return Z.modelloPer('pendolare', b)      -- nessuna auto: la riserva
end

-- estrazione. quota = parte dei posti occupati (0..1); dado = funzione che da' un numero fra 0 e 1; vicino(x, z, metri) = c'e' gia' un'auto vera?
function Q:estrai(quota, dado, vicino)
  self:svuota()
  local k, prima, ancora = self:fattore(quota), nil, nil
  for _, p in ipairs(self.posti) do
    -- si tira sempre lo stesso numero di volte per posto: cosi' in rete esce lo stesso posteggio per tutti
    local a, b, c, d, e = dado(), dado(), dado(), dado(), dado()
    local m = modello(self, p.tipo, dado, prima, ancora)
    p.sorte, p.m, p.colore = a, m, e
    if a < min(1, k * p.p) then prima, ancora = m, prima end                    -- contano solo i posti occupati
    p.vietato = vicino(p.x, p.z, p.tipo == 'auto' and 7 or 11)
    local g = (b - .5) * .087                                                  -- parcheggi umani: qualche grado di traverso...
    if p.tipo == 'auto' and c > .88 then g = g + math.pi end                    -- ...e ogni tanto uno entrato a marcia indietro
    local fx, fz = p.fx * cos(g) + p.fz * sin(g), p.fz * cos(g) - p.fx * sin(g)
    local av, la = (d - .5) * .4, (c * 7 % 1 - .5) * .24
    av = av + m.zc - (m.av - m.di) / 2                                          -- dal centro della carrozzeria al centro fra gli assi
    p.cx, p.cz, p.gx, p.gz = p.x + fx * av + fz * la, p.z + fz * av - fx * la, fx, fz
    p.sterzo = c < .3 and (c - .15) * 3 or 0                                     -- qualcuno lascia le ruote girate
  end
  self:riempi(quota)
end

-- cambia quanti posti sono occupati senza rimescolare: alzando la percentuale si aggiungono auto, abbassandola se ne tolgono
function Q:riempi(quota)
  local k = self:fattore(quota); self.conta.occupati = 0
  for _, p in ipairs(self.posti) do
    local si = p.sorte ~= nil and p.sorte < min(1, k * p.p) and not p.vietato
    if si and not p.occupato then p.occupato, p.pronto = true, nil
    elseif not si and p.occupato and not (p.P and p.P.urtata) then lascia(self, p); p.occupato = false end
    if p.occupato then self.conta.occupati = self.conta.occupati + 1 end
  end
  self.giro = 0
end

-- posa sul suolo vero, la prima volta che ci si avvicina
local function appoggia(self, p)
  p.P = p.P or self.Z.nuovaPosa()
  p.pronto = self.Z.posaFerma(p.P, p.m, p.cx, p.y, p.cz, p.gx, p.gz, p.stimata)
  p.P.sterzo = p.sterzo or 0
  if not p.pronto then p.occupato = false; self.conta.scartati = self.conta.scartati + 1; self.conta.occupati = self.conta.occupati - 1 end
  p.P.parcheggiata = true
  p.allarme = nil; p.disegnato = nil
  p.com_era = p.com_era or self.Z.nuovaPosa()                                     -- per il replay: com'era prima di essere urtata
  p.com_era.m:set(p.P.m); p.com_era.sterzo = p.P.sterzo; for i = 1, 4 do p.com_era.molla[i] = p.P.molla[i] end
  return p.pronto
end

local function piuVicino(a, b) return a.dc < b.dc end

-- ogni tanto: chi si vede, chi puo' essere toccato
function Q:scegli(cam, vere)
  local attivi = self.attivi
  for i = #attivi, 1, -1 do attivi[i] = nil end
  for _, p in ipairs(self.posti) do
    if p.occupato then
      local dc = sqrt((p.cx - cam.x) ^ 2 + (p.cz - cam.z) ^ 2); local dv = 1e9
      for i = 1, #vere do local r = vere[i]; if r.viva then dv = min(dv, sqrt((p.cx - r.x) ^ 2 + (p.cz - r.z) ^ 2)) end end
      p.dc, p.dv = dc, dv
      if dc < VISTA + (p.I and 25 or 0) or dv < FISICA + (p.P and p.P.corpo and 20 or 0) then
        if p.pronto == nil then appoggia(self, p) end
        if p.occupato then attivi[#attivi + 1] = p end
      elseif p.I or p.P and p.P.corpo then lascia(self, p) end
    end
  end
  table.sort(attivi, piuVicino)
  for i, p in ipairs(attivi) do p.vede = i <= MASSIMO and p.dc < VISTA + 25 end
end

-- a ogni fotogramma. cam = posizione della telecamera; zoom = quanto ingrandisce; vere = auto vere {x, z, viva}; lampeggia = frecce accese in questo istante
function Q:aggiorna(dt, cam, zoom, vere, lampeggia, urti, orologio)
  local Z, attivi = self.Z, self.attivi
  self.giro = self.giro + 1
  if self.giro % 12 == 1 then self:scegli(cam, vere) end
  for i = 1, #attivi do
    local p = attivi[i]; local P = p.P
    -- corpo rigido: solo vicino alle auto vere, mai addosso a una, e mai se l'auto non si vede ancora (modello in arrivo)
    if urti and Z.fisica and not P.corpo and p.dv < FISICA and p.dv > 3.6 and (p.I or not p.vede) then Z.prendiCorpo(P, p.m)
    elseif P.corpo and (p.dv > FISICA + 20 or not urti) and (not P.urtata or P.ferma) then Z.lasciaCorpo(P) end
    local mosso = false
    if P.corpo and dt > 0 then
      if not P.urtata then
        if Z.toccato(P, p.m, dt) then p.allarme, p.quando = 25, orologio; self.conta.urti = self.conta.urti + 1; mosso = true end
      else mosso = not Z.dopoUrto(P, p.m, dt, p.dc > 80) end
    end
    p.mosso = mosso
    if p.allarme then p.allarme = p.allarme - dt; if p.allarme <= 0 then p.allarme = nil end; mosso = true end
    if p.vede then
      if not p.I then p.I = Z.prendi(p.m, p.colore); p.disegnato = nil end
      if p.I and (mosso or not p.disegnato or (self.giro + i) % 10 == 0) then
        Z.mostra(p.I, P, p.dc / zoom, p.allarme and lampeggia and ALLARME or SPENTE); p.disegnato = true
      end
    elseif p.I then Z.lascia(p.I); p.I = nil end
  end
end

-- nel replay: le auto urtate si rivedono prima al loro posto, poi mentre si muovono (dal registro), poi dove sono finite
function Q:rivedi(cam, zoom, vere, t, a, b, k, REG)
  local Z = self.Z
  self.giro = self.giro + 1
  if self.giro % 12 == 1 then self:scegli(cam, vere) end
  for i = 1, #self.attivi do
    local p = self.attivi[i]
    if p.vede then
      if not p.I then p.I = Z.prendi(p.m, p.colore) end
      if p.I and (p.quando or not p.disegnato or (self.giro + i) % 10 == 0) then
        local P = p.P
        if p.quando and t < p.quando then P = p.com_era
        elseif p.quando and a then
          for n = 1, a.n - 1, REG.CAMPI do if a[n + 1] == -p.n then p.film = p.film or Z.nuovaPosa(); P = p.film; REG.leggi(P, a, n, b, k); break end end
        end
        Z.mostra(p.I, P, p.dc / zoom, SPENTE); p.disegnato = true
      end
    elseif p.I then Z.lascia(p.I); p.I = nil end
  end
end

return Q
