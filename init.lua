-- Snowfall for Map Weather (preset format: the Map Weather README).
-- Flakes are white dots in three depths; near ones are bigger, softer, faster and sway more.
-- In peace the snow drifts between none and under half of its most. Enemy lords whose attack has
-- reached the player thicken it: one to 70 %, two to 85 %, three or more to a full storm with
-- gusts, eddies and brief updrafts. Density and wind vary slightly across the map.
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
      next = { none = 0.15, flurries = 0.45, steady = 0.4 } },
    { name = "steady", density = 0.42, speed = 1, size = 1.05, wind = 0.4, dwell = { 120, 300 }, fade = { 10, 20 },
      next = { flurries = 0.3, light = 0.7 } },
    { name = "attack", density = 0.7, speed = 1.15, size = 1.15, wind = 0.6, gust = 0.8, turbulence = 0.35,
      lift = 0.3, fade = 8, fadeOut = { 15, 20 } },
    { name = "siege", density = 0.85, speed = 1.2, size = 1.2, wind = 0.75, gust = 1.2, turbulence = 0.5,
      lift = 0.6, fade = 8, fadeOut = { 15, 20 } },
    { name = "storm", density = 1, speed = 1.3, size = 1.3, wind = 0.9, gust = 1.7, turbulence = 0.65, lift = 1,
      fade = 6, fadeOut = { 15, 20 } },
  },
  start = "flurries",
  motionStart = 0.6,
  variation = 0.15,
  pressure = { attacks = { "attack", "siege", "storm" }, linger = { 15, 30 }, after = "steady" },
  windChange = { 20, 40 },
  windEase = 3,
}

return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringChristmas/resources/')
    if type(config) ~= "table" or config.snowfall ~= false then
      modules["map-weather"]:setWeather(SNOW)
    end
  end,

  disable = function(self, config)

  end,
}