-- Snowfall for Map Weather (preset format: the Map Weather README).
-- Flakes are soft white dots in three depths; near ones are bigger, faster and sway more.
-- Above half of the heavy snowfall, gusts, eddies and brief updrafts turn it into a storm.
-- Speeds, wind, gust and turbulence are pixels per 1/60 s; dwell, fade and linger times are seconds.
local SNOW = {
  particles = {
    color = { 244, 248, 255 },
    per = 150,
    max = 16384,
    layers = {
      { share = 40, size = { 1.2, 1.6 }, speed = { 0.45, 0.7 }, alpha = 0.75, sway = 1, swayTime = 5, wind = 0.6 },
      { share = 38, size = { 1.6, 2.4 }, speed = { 0.85, 1.2 }, alpha = 0.9, sway = 1, swayTime = 4, wind = 0.8, soft = 0.6 },
      { share = 22, size = { 2.6, 3.4 }, speed = { 1.4, 2.0 }, alpha = 0.97, sway = 2, swayTime = 3.5, wind = 1, soft = 0.6 },
    },
  },
  states = {
    { name = "none", density = 0, speed = 0.85, wind = 0.1, dwell = { 120, 300 }, fade = { 8, 15 },
      next = { flurries = 0.85, steady = 0.15 } },
    { name = "flurries", density = 0.06, speed = 0.85, wind = 0.25, dwell = { 180, 360 }, fade = { 8, 15 },
      next = { none = 0.45, steady = 0.55 } },
    { name = "steady", density = 0.33, speed = 1, size = 1.05, wind = 0.35, dwell = { 180, 420 }, fade = { 8, 15 },
      next = { flurries = 0.7, heavy = 0.3 } },
    { name = "heavy", density = 1, speed = 1.3, size = 1.3, wind = 0.9, gust = 1.7, turbulence = 0.65, lift = 1,
      dwell = { 60, 120 }, fade = 6, fadeOut = { 15, 20 }, cooldown = 600, next = { steady = 1 } },
  },
  start = "flurries",
  motionStart = 0.5,
  pressure = { battle = "heavy", linger = { 20, 40 }, after = "steady" },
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