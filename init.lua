-- Snowfall for Map Weather (preset format: the Map Weather README).
-- Flakes are white dots in three depths; near ones are bigger, softer, faster and sway more.
-- The snow drifts at random between eight strengths, from none to a storm with gusts, eddies and
-- brief updrafts. In peace it stays mostly at half or less, with snow-free spells and now and
-- then a heavier one. Enemy lords attacking the player tilt the drift: the more of them, the more
-- likely and the longer the heavy snow, but it still eases off at times. Density and wind vary
-- slightly across the map.
-- Speeds, wind, gust and turbulence are pixels per 1/60 s; dwell, fade and linger times are seconds.
local SNOW = {
  particles = {
    color = { 255, 255, 255 },
    per = 150,
    max = 16384,
    layers = {
      { share = 40, size = { 1.6, 2.2 }, speed = { 0.45, 0.7 }, alpha = 0.9, sway = 1, swayTime = 5, wind = 0.6 },
      { share = 38, size = { 2.8, 3.8 }, speed = { 0.85, 1.2 }, alpha = 1, sway = 1, swayTime = 4, wind = 0.8, soft = 0.35 },
      { share = 22, size = { 4.5, 6.5 }, speed = { 1.4, 2.0 }, alpha = 1, sway = 2, swayTime = 3.5, wind = 1, soft = 0.45 },
    },
  },
  states = {
    { name = "none", density = 0, speed = 0.85, wind = 0.1, dwell = { 90, 300 }, fade = { 8, 15 },
      next = { flurries = 1 } },
    { name = "flurries", density = 0.1, speed = 0.85, wind = 0.25, dwell = { 120, 300 }, fade = { 8, 15 },
      next = { none = 0.4, light = 0.6 } },
    { name = "light", density = 0.25, speed = 0.9, wind = 0.3, dwell = { 150, 360 }, fade = { 10, 20 },
      next = { none = 0.1, flurries = 0.4, steady = 0.5 } },
    { name = "steady", density = 0.42, speed = 1, size = 1.05, wind = 0.4, dwell = { 120, 300 }, fade = { 10, 20 },
      next = { flurries = 0.15, light = 0.3, thick = 0.35, heavy = 0.2 } },
    { name = "thick", density = 0.58, speed = 1.1, size = 1.1, wind = 0.5, gust = 0.5, turbulence = 0.25,
      dwell = { 60, 150 }, fade = { 8, 15 }, next = { light = 0.1, steady = 0.4, heavy = 0.5 } },
    { name = "heavy", density = 0.72, speed = 1.15, size = 1.15, wind = 0.6, gust = 0.8, turbulence = 0.35,
      lift = 0.3, dwell = { 60, 120 }, fade = { 8, 15 }, next = { steady = 0.4, thick = 0.5, blizzard = 0.1 } },
    { name = "blizzard", density = 0.86, speed = 1.2, size = 1.2, wind = 0.75, gust = 1.2, turbulence = 0.5,
      lift = 0.6, dwell = { 45, 90 }, fade = { 8, 12 }, next = { thick = 0.35, heavy = 0.6, storm = 0.05 } },
    { name = "storm", density = 1, speed = 1.3, size = 1.3, wind = 0.9, gust = 1.7, turbulence = 0.65, lift = 1,
      dwell = { 45, 90 }, fade = 6, fadeOut = { 15, 20 }, next = { heavy = 0.3, blizzard = 0.7 } },
  },
  start = "flurries",
  motionStart = 0.6,
  variation = 0.15,
  pressure = { attacks = { 1.8, 2.6, 7 }, linger = { 15, 30 } },
  windChange = { 20, 40 },
  windEase = 3,
}

-- The options besides "normal" (the values above): how often the drift climbs to heavy snow and
-- storms, how strongly attacks tilt it, and how strong storm motion is.
local SNOWINESS = {
  calm = { thick = 0.15, heavy = 0.02, storm = 0.02 },
  snowy = { thick = 0.45, heavy = 0.3, storm = 0.15 },
}
local ATTACK_STORMS = { off = { 1 }, mild = { 1.4, 1.9, 3.5 }, strong = { 2.4, 3.6, 12 } }
local STORM_STRENGTH = { gentle = 0.6, wild = 1.4 }

local function state(name)
  for i = 1, #SNOW.states do
    if SNOW.states[i].name == name then return SNOW.states[i] end
  end
end

local function configure(config)
  local snowiness = SNOWINESS[config.snowiness]
  if snowiness then
    state("steady").next.thick = snowiness.thick
    state("steady").next.heavy = snowiness.heavy
    state("blizzard").next.storm = snowiness.storm
  end
  SNOW.pressure.attacks = ATTACK_STORMS[config.attackStorms] or SNOW.pressure.attacks
  local strength = STORM_STRENGTH[config.stormStrength] or 1
  for i = 1, #SNOW.states do
    local st = SNOW.states[i]
    if st.gust then st.gust = st.gust * strength end
    if st.turbulence then st.turbulence = st.turbulence * strength end
    if st.lift then st.lift = st.lift * strength > 1 and 1 or st.lift * strength end
  end
end

return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringChristmas/resources/')
    if type(config) ~= "table" then config = {} end
    if config.snowfall ~= false then
      configure(config)
      modules["map-weather"]:setWeather(SNOW)
    end
  end,

  disable = function(self, config)

  end,
}