-- Three sectors on every route. Assetto Corsa shows no sector times on point to point tracks,
-- so this script measures them and shows them on the screen, with the difference from your best.
-- Best times are kept for each route and car by Custom Shaders Patch.

-- Lines of every route, by track folder and layout ('' uphill, 'discesa' downhill): start, end of sector 1, end of sector 2, finish.
-- Each line: x and z of the left end, x and z of the right end, seen in the driving direction.
local ROUTES = {
  ['mesocco_san_bernardino/'] = {
    { 1876.72, 4027.93, 1861.81, 4023.96 },
    { 1206.71, 1020.26, 1214.28, 1019.46 },
    { -204.99, -1226.14, -205.50, -1218.20 },
    { -1874.98, -4133.42, -1857.53, -4138.45 },
  },
  ['mesocco_pian_san_giacomo/'] = {
    { 1876.72, 4027.93, 1861.81, 4023.96 },
    { 1456.47, 2729.06, 1451.88, 2720.28 },
    { 1333.92, 1719.68, 1342.06, 1720.75 },
    { 1122.22, 440.57, 1130.28, 438.07 },
  },
  ['pian_san_giacomo_san_bernardino/'] = {
    { 1116.27, 421.41, 1124.98, 418.86 },
    { 135.44, -1132.65, 143.69, -1134.40 },
    { -626.61, -1657.91, -618.17, -1659.94 },
    { -1874.98, -4133.42, -1857.53, -4138.45 },
  },
  ['mesocco_san_bernardino/discesa'] = {
    { -1856.81, -4125.77, -1869.54, -4119.10 },
    { -220.29, -1218.96, -220.14, -1226.78 },
    { 1214.58, 1038.15, 1206.47, 1036.42 },
    { 1864.50, 4006.08, 1880.50, 4008.05 },
  },
  ['pian_san_giacomo_san_bernardino/discesa'] = {
    { -1856.81, -4125.77, -1869.54, -4119.10 },
    { -614.18, -1645.00, -622.71, -1642.86 },
    { 147.32, -1116.67, 138.94, -1115.12 },
    { 1130.28, 438.07, 1122.22, 440.57 },
  },
  ['mesocco_pian_san_giacomo/discesa'] = {
    { 1136.20, 457.19, 1128.21, 459.64 },
    { 1342.16, 1739.71, 1334.23, 1740.56 },
    { 1473.71, 2730.71, 1463.32, 2730.35 },
    { 1864.50, 4006.08, 1880.50, 4008.05 },
  },
}
local REACH = 6 -- metres added at both ends of a line
local JUMP = 25 -- a bigger move in one frame means restart or return to the pits

local lines = ROUTES[ac.getTrackID() .. '/' .. (ac.getTrackLayout() or '')]
local saved = {} -- best times of this car on this route: three sectors and total, in seconds

local function best(k)
  if not saved[k] then
    local key = string.format('%s.%s.%d', ac.getTrackLayout() or '', ac.getCarID(0) or '', k)
    saved[k] = ac.storage(key, 0)
  end
  return saved[k]
end

local function clock(t)
  local ms = math.floor(t * 1000 + 0.5)
  local m = math.floor(ms / 60000)
  if m > 0 then return string.format('%d:%06.3f', m, (ms - m * 60000) / 1000) end
  return string.format('%.3f', ms / 1000)
end

-- compares with the best time and keeps the better one; returns the difference as text and the old best
local function score(k, t)
  local b = best(k)
  local old = b:get()
  if old <= 0 or t < old then b:set(t) end
  if old <= 0 then return nil, nil end
  return string.format('%+.3f', t - old), old
end

local function show(title, text, seconds)
  local message = ac.setMessage or ac.setSystemMessage
  message(title, text, nil, seconds)
end

-- fraction of the step from a to b at which line k is crossed in the driving direction, or nil
local function crossed(k, ax, az, bx, bz)
  local l = lines[k]
  local ux, uz = l[3] - l[1], l[4] - l[2]
  local w = math.sqrt(ux * ux + uz * uz)
  ux, uz = ux / w, uz / w
  local p = (ax - l[1]) * uz - (az - l[2]) * ux
  local q = (bx - l[1]) * uz - (bz - l[2]) * ux
  if p >= 0 or q < 0 then return nil end
  local s = -p / (q - p)
  local side = (ax + (bx - ax) * s - l[1]) * ux + (az + (bz - az) * s - l[2]) * uz
  if side < -REACH or side > w + REACH then return nil end
  return s
end

local running, sector, time, begun = false, 1, 0, 0
local times = {}
local lx, lz

function script.update(dt)
  if not lines then return end
  local sim, car = ac.getSim(), ac.getCar(0)
  if not car or sim.isReplayActive then
    running, lx = false, nil
    return
  end
  local step = sim.dt or dt -- zero while the game is paused
  local x, z = car.position.x, car.position.z
  local ox, oz = lx, lz
  lx, lz = x, z
  if not ox then return end
  if (x - ox) ^ 2 + (z - oz) ^ 2 > JUMP ^ 2 then
    running = false
    return
  end

  local s = crossed(1, ox, oz, x, z)
  if s then
    running, sector, time, begun, times = true, 1, (1 - s) * step, 0, {}
    return
  end
  if not running then return end

  s = crossed(sector + 1, ox, oz, x, z)
  if not s then
    time = time + step
    return
  end
  local now = time + s * step
  local t = now - begun
  local diff, old = score(sector, t)
  times[sector] = string.format('S%d %s%s', sector, clock(t), diff and ' (' .. diff .. ')' or '')
  time, begun = time + step, now
  if sector < 3 then
    show(string.format('SECTOR %d   %s', sector, clock(t)),
      not diff and 'First time' or t < old and diff .. '   New best' or diff .. '   Best ' .. clock(old), 7)
    sector = sector + 1
  else
    running = false
    diff = score(4, now)
    show(string.format('FINISH   %s%s', clock(now), diff and '   ' .. diff or ''), table.concat(times, '     '), 20)
  end
end
