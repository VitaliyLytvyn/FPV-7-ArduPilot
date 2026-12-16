-- gnss_guard: with SD high (AUTO), latch flow source set 2 when GPS looks bad
local RNG_ORIENT = 25
local LOOP_MS = 100
local VOTES = 20
local HIST_N = 100
local latched = false
local votes, innov_cnt, msg_cnt, last_drop = 0, 0, 0, -1000
local hist, hi, tick = {}, 0, 0

local function gps_bad(p)
  local acc = gps:speed_accuracy(p)
  return gps:status(p) < 3 or gps:num_sats(p) < 6 or gps:get_hdop(p) > 250 or acc == nil or acc > 0.3
end

local function flow_ok()
  if not (optical_flow:enabled() and optical_flow:healthy() and optical_flow:quality() >= 50) then return false end
  if not rangefinder:has_data_orient(RNG_ORIENT) then return false end
  local d = rangefinder:distance_orient(RNG_ORIENT)
  return d >= 0.3 and d <= 3.5
end

local function flow_innov_high()
  local v = ahrs:get_vel_innovations_and_variances_for_source(5)
  if not v then return false end
  return math.sqrt(v:x() * v:x() + v:y() * v:y()) > 0.15
end

local function sat_drop(sats)
  hi = hi % HIST_N + 1
  hist[hi] = sats
  local top = 0
  for i = 1, #hist do top = math.max(top, hist[i]) end
  return top - sats >= 6
end

local function update()
  tick = tick + 1
  local p = gps:primary_sensor()
  if sat_drop(gps:num_sats(p)) and tick - last_drop > 300 then
    last_drop = tick
    gcs:send_text(4, "gnss_guard: GNSS sats drop")
    notify:play_tune("L16FFF")
  end
  local ch = rc:find_channel_for_option(90)
  if not ch then
    gcs:send_text(4, "gnss_guard: RC9_OPTION 90 missing")
    return update, 1000
  end
  if ch:get_aux_switch_pos() ~= 2 then
    if latched then gcs:send_text(4, "gnss_guard: latch cleared") end
    latched, votes, innov_cnt = false, 0, 0
    return update, LOOP_MS
  end
  msg_cnt = msg_cnt + 1
  if latched then
    if msg_cnt % 30 == 0 then gcs:send_text(4, "gnss_guard: flow set latched, land") end
    return update, LOOP_MS
  end
  local bad, fok = gps_bad(p), flow_ok()
  if fok and flow_innov_high() then innov_cnt = innov_cnt + 1 else innov_cnt = 0 end
  if (bad and fok) or innov_cnt >= VOTES then votes = math.min(votes + 1, VOTES) else votes = math.max(votes - 1, 0) end
  if votes >= VOTES then
    ahrs:set_posvelyaw_source_set(1)
    latched = true
    gcs:send_text(4, "gnss_guard: GNSS BAD, flow set latched")
    notify:play_tune("L12DD")
  elseif bad and not fok and msg_cnt % 30 == 0 then
    gcs:send_text(4, "gnss_guard: GNSS BAD: AltHold")
    notify:play_tune("L16FFF")
  end
  return update, LOOP_MS
end

gcs:send_text(4, "gnss_guard: loaded")
return update, LOOP_MS
