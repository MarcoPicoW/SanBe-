-- SB90 PHOTOS: quando un fotografo della San Bernardino 90 scatta, e quando si taglia il traguardo, la foto viene salvata in Documenti/Assetto Corsa/screens
-- in verticale (9:16) con la cornice della gara: percorso, luogo, tempo, data, meteo, ora e tenuta dell'asfalto. All'arrivo le foto della corsa vengono salvate di nuovo con il tempo finale.
-- I segnali arrivano dagli script delle piste (fotografi.lua, cronografo.lua): su tutte le altre piste l'app non fa niente. Per spegnerla: ATTIVE = false.
local ATTIVE = true
local CARTA = vec2(1440, 2560)           -- pixel del foglio intero, 9:16 verticale
local FOTO = vec2(1360, 1630)            -- pixel della foto dentro la cornice
local LUOGHI = { 'CALANCA', 'MESOLCINA', 'PASSO DEL SAN BERNARDINO' }      -- i tre fotografi, nell'ordine di fotografi_dati.lua
local MASSIMO = 6                        -- foto tenute in memoria per una corsa

local BLU, GIALLO, BIANCO, CHIARO = rgbm(.02, .16, .42, 1), rgbm(1, .76, .02, 1), rgbm(1, 1, 1, 1), rgbm(.2, .36, .66, 1)
local corsa = {}                         -- le foto di questa corsa: { foto = canvas, percorso, luogo, data, info, nome, tempo }
local coda, cartella = {}, nil

local function tempo(t)
  local ms = math.floor(t * 1000 + .5)
  return string.format('%d:%02d.%03d', math.floor(ms / 60000), math.floor(ms / 1000) % 60, ms % 1000)
end

local TEMPO = { [0] = 'THUNDERSTORM', 'THUNDERSTORM', 'THUNDERSTORM', 'DRIZZLE', 'DRIZZLE', 'DRIZZLE', 'LIGHT RAIN', 'RAIN', 'HEAVY RAIN', 'LIGHT SNOW', 'SNOW', 'HEAVY SNOW', 'SLEET', 'SLEET', 'SLEET',
  'CLEAR', 'FEW CLOUDS', 'SOME CLOUDS', 'CLOUDY', 'OVERCAST', 'FOG', 'MIST', 'SMOKE', 'HAZE', 'SAND', 'DUST', 'SQUALLS', 'TORNADO', 'HURRICANE', 'CLEAR', 'CLEAR', 'WINDY', 'HAIL' }      -- nell'ordine di ac.WeatherType

-- partenza e arrivo dal nome della pista ("Rossa - Hinterrhein - Reverse"): in discesa si scambiano
local function percorso()
  local p = {}; for x in (ac.getTrackName() or ''):gmatch('[^%-]+') do p[#p + 1] = x:match('^%s*(.-)%s*$'):upper() end
  if #p < 2 then return p[1] or 'SAN BERNARDINO 90' end
  local u = p[#p]; if u == 'REVERSE' or u == 'DOWNHILL' then return p[2] .. ' – ' .. p[1] end
  return p[1] .. ' – ' .. p[2]
end

-- meteo, ora e asfalto nel momento dello scatto
local function condizioni()
  local m = ac.getSim(); local b = m.rainWetness or 0
  return { meteo = TEMPO[m.weatherType] or 'CLEAR', aria = string.format('AIR %.0f °C', m.ambientTemperature), ora = string.format('%02d:%02d', m.timeHours, m.timeMinutes),
    tenuta = string.format('%.0f%%', math.clamp(m.roadGrip, 0, 1) * 100), asfalto = string.format('%s, %.0f °C', b > .3 and 'WET' or b > .03 and 'DAMP' or 'DRY', m.roadTemperature) }
end

-- scritta su una riga, rimpicciolita se non ci sta
local function riga(testo, corpo, p1, p2, dove, colore)
  local w = ui.measureDWriteText(testo, corpo).x; if w > p2.x - p1.x - 4 then corpo = corpo * (p2.x - p1.x - 4) / w end
  ui.dwriteDrawTextClipped(testo, corpo, p1, p2, dove, ui.Alignment.Center, false, colore)
end

local function cornice(r, finale)
  local f = ui.ExtraCanvas(CARTA)
  f:clear(BIANCO)
  f:update(function()
    local L, S, C, E = CARTA.x, ui.Alignment.Start, ui.Alignment.Center, ui.Alignment.End
    local m, b = (L - FOTO.x) / 2, 1940
    local n, t = r.info, finale or r.tempo
    ui.drawRectFilled(vec2(0, 0), CARTA, rgbm(.97, .97, .96, 1))
    ui.drawImage(r.foto, vec2(m, 270), vec2(m + FOTO.x, 270 + FOTO.y))
    ui.drawRectFilled(vec2(0, 0), vec2(L, 230), BLU); ui.drawRectFilled(vec2(0, 218), vec2(L, 230), GIALLO)
    for i = 0, 5 do for c = 0, 3 do      -- bandiera a scacchi in alto a destra
      ui.drawRectFilled(vec2(L - 146 + c * 36.5, i * 36.4), vec2(L - 109.5 + c * 36.5, (i + 1) * 36.4), (i + c) % 2 == 0 and GIALLO or BIANCO)
    end end
    ui.drawRectFilled(vec2(0, b), CARTA, BLU); ui.drawRectFilled(vec2(0, b), vec2(L, b + 12), GIALLO)
    ui.drawRectFilled(vec2(m, b + 330), vec2(L - m, b + 334), CHIARO)
    for i = 1, 2 do ui.drawRectFilled(vec2(m + i * FOTO.x / 3 - 2, b + 362), vec2(m + i * FOTO.x / 3 + 2, b + 582), CHIARO) end
    ui.pushDWriteFont('Segoe UI;Weight=Black')
    riga('SAN BERNARDINO 90', 104, vec2(m + 6, 12), vec2(L - 180, 150), S, BIANCO)
    riga(r.percorso, 104, vec2(m + 6, b + 30), vec2(L - m - 6, b + 170), S, BIANCO)
    if t then riga(tempo(t), 124, vec2(620, b + 166), vec2(L - m - 6, b + 316), E, GIALLO) end
    for i, x in ipairs({ n.meteo, n.ora, n.tenuta }) do riga(x, 80, vec2(m + 16 + (i - 1) * FOTO.x / 3, b + 410), vec2(m - 16 + i * FOTO.x / 3, b + 520), C, BIANCO) end
    ui.popDWriteFont()
    ui.pushDWriteFont('Segoe UI;Weight=SemiBold')
    riga('HILLCLIMB', 46, vec2(m + 8, 138), vec2(L - 180, 206), S, GIALLO)
    riga(r.luogo, 46, vec2(m + 8, b + 176), vec2(600, b + 240), S, BIANCO)
    riga(finale and 'FINAL TIME' or (t and 'TIME SO FAR' or 'FREE RUN'), 40, vec2(m + 8, b + 242), vec2(600, b + 302), S, GIALLO)
    for i, x in ipairs({ 'WEATHER', 'TIME OF DAY', 'ASPHALT GRIP' }) do riga(x, 36, vec2(m + 16 + (i - 1) * FOTO.x / 3, b + 356), vec2(m - 16 + i * FOTO.x / 3, b + 412), C, GIALLO) end
    for i, x in ipairs({ n.aria, r.data, n.asfalto }) do riga(x, 38, vec2(m + 16 + (i - 1) * FOTO.x / 3, b + 520), vec2(m - 16 + i * FOTO.x / 3, b + 584), C, BIANCO) end
    ui.popDWriteFont()
  end)
  return f
end

local function salva(r, finale)
  local ok, e = pcall(function()
    cartella = cartella or (ac.getFolder(ac.FolderID.ACDocuments) .. '/screens')
    local f = cornice(r, finale); f:save(cartella .. '/' .. r.nome .. '.jpg', ac.ImageFormat.JPG); f:dispose()
  end)
  if not ok then ac.log('SB90 foto non salvata: ' .. tostring(e)) end
  return ok
end

-- p posizione della macchina fotografica, c auto, largo = metri inquadrati in altezza
local function scatta(p, c, luogo, largo, t)
  if not ATTIVE or #corsa >= MASSIMO then return end
  local ok, e = pcall(function()
    local a = vec3(c.position.x, c.position.y + .8, c.position.z)
    local d = a - p; local q = d:length(); d:scale(1 / math.max(q, .1))
    local s = ac.GeometryShot(ac.findNodes('sceneRoot:yes'), FOTO, 1, false, render.AntialiasingMode.YEBIS, render.TextureFormat.R16G16B16A16.Float)
    s:setBestSceneShotQuality(); s:setOpaqueAlphaFix(true); s:setClippingPlanes(math.clamp(q * .07, .4, .8), 9000)      -- di piu' taglierebbe il terreno in basso
    s:update(p, d, vec3(0, 1, 0), math.clamp(math.deg(2 * math.atan(largo / 2 / math.max(q, 1))), 7, 62))
    local g = ui.ExtraCanvas(FOTO); g:update(function()      -- senza trasparenza, con la luminosita' media sempre uguale (la telecamera del gioco e' regolata sull'abitacolo)
      ui.renderShader({ p1 = vec2(0, 0), p2 = FOTO, blendMode = render.BlendMode.Opaque, textures = { txFoto = s },
        shader = [[float4 main(PS_IN pin) {
          float m = 0; for (int i = 0; i < 8; i++) for (int j = 0; j < 6; j++) m += dot(saturate(txFoto.SampleLevel(samLinearClamp, float2((i + .5) / 8, .25 + (j + .5) / 9), 0).rgb), float3(.3, .59, .11));
          float g = clamp(log(.36) / log(clamp(m / 48, .02, .95)), .7, 1.75);
          return float4(pow(saturate(txFoto.SampleLevel(samLinearClamp, pin.Tex, 0).rgb), g), 1); }]] })
    end); s:dispose()
    local ora = os.date('%Y-%m-%d_%H-%M-%S')
    corsa[#corsa + 1] = { foto = g, luogo = luogo, percorso = percorso(), data = os.date('%d.%m.%Y'), info = condizioni(), nome = 'SB90_' .. ora .. '_' .. (#corsa + 1), tempo = t }
  end)
  if not ok then ac.log('SB90 foto non fatta: ' .. tostring(e)); return end
  coda[#coda + 1] = { corsa[#corsa] }      -- il salvataggio al fotogramma dopo, per non sommare due scatti di tempo
end

local inizio                             -- ora della partenza (ms della sessione), dal cronografo
ac.onSharedEvent('sb90.start', function() inizio = ac.getSim().currentSessionTime; for _, r in ipairs(corsa) do r.foto:dispose() end; corsa, coda = {}, {} end)
ac.onSharedEvent('sb90.flash', function(d)
  local c, v = ac.getCar(0), {}; for x in tostring(d):gmatch('%S+') do v[#v + 1] = tonumber(x) end
  if not c or #v < 5 or v[2] ~= 0 or ac.getSim().isReplayActive then return end
  scatta(vec3(v[3], v[4], v[5]), c, LUOGHI[v[1]] or 'SAN BERNARDINO 90', 6.2, inizio and (ac.getSim().currentSessionTime - inizio) / 1000 or nil)
end)
ac.onSharedEvent('sb90.finish', function(d)
  local c, t = ac.getCar(0), tonumber(d); if not c or not t or ac.getSim().isReplayActive then return end
  -- traguardo: macchina fotografica sul bordo, davanti all'auto, a 1,5 m da terra
  local l, s = c.look, c.side; scatta(c.position + l * 11 + s * 3.4 + vec3(0, 1.35, 0), c, 'FINISH', 5.6, t)
  for _, r in ipairs(corsa) do coda[#coda + 1] = { r, t } end
  inizio = nil
end)

function script.update()
  if #coda == 0 then return end
  local x = table.remove(coda, 1); if salva(x[1], x[2]) and x[2] and #coda == 0 then ac.setMessage('YOUR RACE PHOTOS ARE SAVED', 'Documents / Assetto Corsa / screens', nil, 8) end
end
