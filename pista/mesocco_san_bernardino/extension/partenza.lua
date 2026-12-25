-- Start lights for practice and hotlap, and no lollipop man at the pits.
-- Race starts use data/semaphore.ini and need no script.

local STARTS = {
  { x = 1867.93, z = 4025.59, dx = -0.2569, dz = 0.9664 },
  { x = 1120.18, z = 420.27, dx = -0.2813, dz = -0.9596 },
  { x = -1861.48, z = -4123.33, dx = 0.4609, dz = 0.8875 },
  { x = 1131.85, z = 458.52, dx = 0.2937, dz = 0.9559 },
}
local WAIT_ZONE = 45 -- metres before the line where a standing car arms the lights
local ON = rgb(9, 9, 9)
local OFF = rgb(0, 0, 0)

local reds = {}
for i = 1, 5 do reds[i] = ac.findMeshes('semaforo_rosso_' .. i) end
local green = ac.findMeshes('semaforo_verde')

local function show(count, isGreen)
  for i = 1, 5 do reds[i]:setMaterialProperty('ksEmissive', i <= count and ON or OFF) end
  green:setMaterialProperty('ksEmissive', isGreen and ON or OFF)
end

-- the pit crew is part of the game, not of the track: it can only be hidden
local function hideCrew()
  ac.findSkinnedMeshes('Driver_Body2?'):setVisible(false)
  ac.findSkinnedMeshes('?pitcrew?'):setVisible(false)
  ac.findMeshes('paletta?'):setVisible(false)
  ac.findMeshes('Props_SUB?'):setVisible(false)
  ac.findNodes('GEO_brands'):setVisible(false)
  ac.findNodes('?pitcrew?'):setVisible(false)
end

-- distance still to go to the start line, nil when the car is not waiting behind one
local function toLine(p)
  for _, s in ipairs(STARTS) do
    local ox, oz = s.x - p.x, s.z - p.z
    local ahead = ox * s.dx + oz * s.dz
    local side = math.abs(ox * s.dz - oz * s.dx)
    if ahead > 0 and ahead < WAIT_ZONE and side < 12 then return ahead end
  end
  return nil
end

local state, time, hold, crewTimer, crewRuns = 'idle', 0, 1, 0, 0
show(0, false)

function script.update(dt)
  crewTimer = crewTimer - dt
  if crewTimer <= 0 then
    pcall(hideCrew)
    crewRuns = crewRuns + 1
    crewTimer = crewRuns < 20 and 0.5 or 5
  end

  local sim = ac.getSim()
  if sim.raceSessionType == ac.SessionType.Race then
    if state ~= 'idle' then state = 'idle'; show(0, false) end
    return
  end

  local car = ac.getCar(0)
  if not car then return end
  local ahead = toLine(car.position)
  time = time + dt
  if state == 'idle' then
    if ahead and car.speedKmh < 2 then state, time, hold = 'reds', 0, 0.6 + math.random() * 1.8 end
  elseif state == 'reds' then
    local n = math.min(5, math.floor(time))
    if time >= 5 + hold then
      state, time = 'green', 0
      show(0, true)
    else
      show(n, false)
    end
    if not ahead then state = 'away'; show(0, false) end
  elseif state == 'green' then
    if time > 6 then state = 'away'; show(0, false) end
  elseif state == 'away' then
    if not ahead then state = 'idle' end
  end
end
