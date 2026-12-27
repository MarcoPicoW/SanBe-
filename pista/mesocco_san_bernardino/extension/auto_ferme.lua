-- AUTO POSTEGGIATE: a ogni partenza si tira a sorte quali posti lungo la strada sono occupati. Contro queste auto si sbatte davvero.
--
-- Questo file tiene insieme i pezzi e disegna il pannello (Impostazioni di CSP > "Parked cars"):
--   auto_ferme/mezzi.lua      modelli, colori, luci e corpi rigidi.
--   auto_ferme/urti.lua       che cosa succede quando le si urta.
--   auto_ferme/generiche.lua  le auto senza marca fatte per la pista.
--   auto_ferme/registro.lua   memoria per rivederle nel replay subito dopo la gara.
--   posteggi.lua, posteggi_dati.lua   i posti e l'estrazione.
-- La fisica serve il permesso della pista: data/surfaces.ini con WAV_PITCH=extended-0 e [_SCRIPTING_PHYSICS] ALLOW_TRACK_SCRIPTS=1.
-- Senza permesso, o con una CSP che non sa fare qualcosa, le auto si vedono lo stesso ma non si toccano.

local abs, min, max, floor, tan, rad = math.abs, math.min, math.max, math.floor, math.tan, math.rad
local DIR = ac.dirname()
local sim = ac.getSim()

---------------------------------------------------------------------------------------------------------------------------------- impostazioni
-- una memoria sola per tutti i circuiti di questa strada (CSP di suo ne tiene una per cartella di pista)
pcall(function() ac.storageSetPath('mesocco_parked') end)
local MEMORIA = ac.storage{ parked = true, occupied = 50, collisions = true, runs = 0 }
local IMP = {}
for _, k in ipairs{ 'parked', 'occupied', 'collisions' } do IMP[k] = MEMORIA[k] end
local function scrivi(k, v) IMP[k] = v; MEMORIA[k] = v end

---------------------------------------------------------------------------------------------------------------------------------------- moduli
local function modulo(nome)
  local ok, r = pcall(require, nome)
  if ok and type(r) == 'table' then return r end
  local testo = io.load(DIR .. '/' .. nome .. '.lua')
  if not testo then error('cannot load ' .. nome .. '.lua: ' .. tostring(r)) end
  local f, e = loadstring(testo, '=' .. nome)
  if not f then error(e) end
  return f()
end

local Z, PARK, REG                            -- mezzi, posteggi, registro
local vere = {}                               -- le auto vere (giocatori e avversari)
local cam, zoom = { x = 0, y = 0, z = 0 }, 1
local orologio, fotogrammi = 0, 0             -- secondi di gara trascorsi; fotogrammi
local daAvviare, eraReplay, fine = .5, false, 0
local costo = 0

local function guarda()
  local p = sim.cameraPosition
  cam.x, cam.y, cam.z = p.x, p.y, p.z
  local f = sim.cameraFOV or 56
  zoom = max(.6, min(6, .5317 / max(tan(rad(min(max(f, 4), 120) / 2)), .02)))
end

local function guardaVere()
  local n = sim.carsCount
  for i = 1, n do
    local c, r = ac.getCar(i - 1), vere[i]
    if not r then r = { x = 1e9, y = 0, z = 1e9 }; vere[i] = r end
    r.viva = c ~= nil and c.isActive ~= false and c.isConnected ~= false
    if r.viva then local p = c.position; r.x, r.y, r.z = p.x, p.y, p.z end
  end
  for i = n + 1, #vere do vere[i].viva = false end
end

-- un'auto vera entro "metri" da (x, z)?
local function vicino(x, z, metri)
  for i = 1, #vere do local r = vere[i]; if r.viva and (r.x - x) ^ 2 + (r.z - z) ^ 2 < metri * metri then return true end end
  return false
end

---------------------------------------------------------------------------------------------------------------------------------- inizio di gara
-- numero di partenza dell'estrazione: in rete uguale per tutti, da soli sempre diverso
local function seme()
  if sim.isOnlineRace then return abs(sim.randomSeed or 0) % 1e9 + (sim.currentSessionIndex or 0) * 101 + 7 end
  local n = (tonumber(MEMORIA.runs) or 0) + 1; MEMORIA.runs = n % 1e6
  return (os.time() % 1e6) * 1000 + floor(os.preciseClock() * 1000) % 1000 + n * 7919
end

local function numeri(s)                      -- il dado: numeri fra 0 e 1, sempre gli stessi per lo stesso seme
  local r = floor(s) % 2147483646 + 1
  return function() r = (r * 48271) % 2147483647; return r / 2147483647 end
end

local function estrai() PARK:estrai(IMP.occupied / 100, numeri(seme()), vicino) end

local function nuovaGara()
  guardaVere(); guarda()
  Z.scegliModelli(); pcall(Z.anticipa)
  orologio = 0; REG:pulisci()
  if IMP.parked then estrai() else PARK:svuota() end
end

local function prepara()
  Z = modulo('auto_ferme/mezzi')
  Z.prepara(modulo, DIR); Z.vere = vere
  local ok, d = pcall(modulo, 'posteggi_dati')
  if not ok then Z.avviso('posteggi', 'list of the spaces not loaded: ' .. tostring(d)) end
  REG = modulo('auto_ferme/registro').nuovo()
  PARK = modulo('posteggi').nuovi(ok and d or {}, Z, function() return 0 end)
end

---------------------------------------------------------------------------------------------------------------------------------------- replay
-- si scrivono solo le auto urtate, finche' si muovono
local function registra(dt)
  local f = REG:foglio(orologio, dt)
  if not f then return end
  for i = 1, #PARK.attivi do local p = PARK.attivi[i]; if p.P.urtata and p.P.corpo and not p.P.ferma then REG.scrivi(f, -p.n, p.P, 8, p.m.numero or 0, p.colore) end end
end

local function rivedi()
  if not eraReplay then registra(1); eraReplay, fine = true, orologio end      -- con un ultimo foglio, scritto adesso
  -- quanti secondi prima della fine e' il fotogramma che si sta guardando
  local t = fine - ((sim.replayFrames or 0) - 1 - (sim.replayCurrentFrame or 0)) * (sim.replayFrameMs or 0) / 1000
  local a, b, k = REG:attorno(t)
  if a and (t < a[1] - .3 or t > b[1] + .3) then a = nil end
  if IMP.parked then PARK:rivedi(cam, zoom, vere, t, a, b, k, REG) end
end

----------------------------------------------------------------------------------------------------------------------------------- un fotogramma
local errori, spento, prima = 0, false, nil

local function giro(dt)
  local t0 = os.preciseClock()
  local vero = prima and min(.1, t0 - prima) or 0; prima = t0
  if sim.isPaused and not sim.isOnlineRace then dt = 0 end
  if sim.isReplayOnlyMode then return end      -- replay riaperto da file: dei posteggi di quella gara non si sa niente
  if not PARK then prepara() end
  fotogrammi = fotogrammi + 1
  Z.caricamenti(vero); Z.riposo(vero)
  if fotogrammi % 6 == 0 then guarda() end
  if sim.isReplayActive then rivedi(); return end
  eraReplay = false
  if daAvviare then
    daAvviare = daAvviare - vero
    if daAvviare > 0 then return end
    daAvviare = nil; nuovaGara()
  end
  orologio = orologio + dt
  guardaVere()
  if IMP.parked then PARK:aggiorna(dt, cam, zoom, vere, orologio % .8 < .42, IMP.collisions, orologio) end
  if dt > 0 then registra(dt) end
  costo = costo + ((os.preciseClock() - t0) * 1000 - costo) * .02
end

-- uno sbaglio non deve mai riempire il registro del gioco ne' fermare gli altri script: dopo tre si spegne tutto fino alla prossima gara
local function sbaglio(e)
  errori = errori + 1
  ac.log('Parked cars: error ' .. errori .. ': ' .. tostring(e))
  if errori >= 3 and not spento then
    spento = true
    pcall(function() PARK:svuota() end)
    ac.log('Parked cars: switched off until the next session')
  end
end

local function traccia(e) return debug and debug.traceback and debug.traceback(tostring(e), 2) or e end

function script.update(dt)
  if spento then return end
  local ok, e = xpcall(giro, traccia, dt)
  if not ok then sbaglio(e) end
end

-- nuova sessione o "ricomincia": si aspetta un attimo che il gioco abbia messo le auto al loro posto
pcall(function() ac.onSessionStart(function() daAvviare, errori, spento = .5, 0, false end) end)
pcall(function() ac.onRelease(function() if Z then Z.chiudi() end end) end)

------------------------------------------------------------------------------------------------------------------------------------ pannello
local quando = nil                             -- il cursore si applica quando sta fermo da un attimo

local function applica()
  if not PARK or spento then return end
  if not IMP.parked then PARK:svuota()
  elseif PARK.posti[1] and PARK.posti[1].sorte then PARK:riempi(IMP.occupied / 100)
  else estrai() end
end

local function pannello()
  ui.header('Parked cars')
  if ui.checkbox('Parked cars', IMP.parked) then scrivi('parked', not IMP.parked); applica() end
  if ui.itemHovered() then ui.setTooltip('Drawn again at every start and restart: you never know which spaces are taken.') end
  if not IMP.parked then ui.pushDisabled() end
  ui.setNextItemWidth(ui.availableSpaceX())
  local v, cambiato = ui.slider('##occupied', IMP.occupied, 0, 100, 'Occupied spaces: %.0f%%', true)
  if cambiato then v = floor(v + .5); if v ~= IMP.occupied then scrivi('occupied', v); quando = os.preciseClock() + .35 end end
  if ui.checkbox('Collisions', IMP.collisions) then scrivi('collisions', not IMP.collisions) end
  if ui.itemHovered() then ui.setTooltip('If off, you drive through the parked cars.') end
  if not IMP.parked then ui.popDisabled() end
  if Z and not Z.fisica then ui.textWrapped('Collisions are not available here: they need Custom Shaders Patch with extended track physics.') end
  ui.offsetCursorY(6)
  if sim.isOnlineRace then ui.textWrapped('Online, everyone sees the same parked cars only with the same settings, and each player crashes into their own copy.') end
  if spento then ui.textWrapped('Parked cars stopped after an error. They will come back at the next session; details are in the CSP log.')
  elseif PARK then ui.textDisabled(string.format('Parked %d of %d. %.2f ms per frame.', PARK.conta.occupati, #PARK.posti, costo)) end
  if quando and os.preciseClock() > quando then quando = nil; applica() end
end

pcall(function()
  ui.addSettings({ icon = ui.Icons.Settings, name = 'Parked cars', id = 'mesocco_parked', category = 'settings', size = { default = vec2(360, 220), min = vec2(300, 160), max = vec2(640, 500) } }, function()
    local ok, e = pcall(pannello)
    if not ok and errori < 3 then sbaglio(e) end
  end)
end)
