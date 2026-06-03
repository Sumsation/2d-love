local player = {
  x = 400,
  y = 300,
  radius = 28,
  speed = 220,
  direction = "down",
  moving = false
}

local sprite = {
  path = "assets/player.png",
  image = nil,
  quads = {},
  frameWidth = 64,
  frameHeight = 64,
  columns = 4,
  rows = 4,
  scale = 2,
  frame = 1,
  timer = 0,
  secondsPerFrame = 0.12
}

local directionRows = {
  down = 1,
  up = 2,
  left = 3,
  right = 4
}

local palette = {
  background = { 0.09, 0.10, 0.13 },
  grid = { 0.16, 0.17, 0.22 },
  fallback = { 0.95, 0.35, 0.52 },
  text = { 0.90, 0.92, 0.96 },
  muted = { 0.58, 0.62, 0.70 }
}

local function buildSpriteQuads()
  local sheetWidth, sheetHeight = sprite.image:getDimensions()
  sprite.columns = math.floor(sheetWidth / sprite.frameWidth)
  sprite.rows = math.floor(sheetHeight / sprite.frameHeight)

  for row = 1, sprite.rows do
    sprite.quads[row] = {}

    for col = 1, sprite.columns do
      sprite.quads[row][col] = love.graphics.newQuad(
        (col - 1) * sprite.frameWidth,
        (row - 1) * sprite.frameHeight,
        sprite.frameWidth,
        sprite.frameHeight,
        sheetWidth,
        sheetHeight
      )
    end
  end
end

local function loadSprite()
  if not love.filesystem.getInfo(sprite.path) then
    return
  end

  sprite.image = love.graphics.newImage(sprite.path)
  buildSpriteQuads()
end

local function getCurrentRow()
  local row = directionRows[player.direction] or 1

  if row > sprite.rows then
    return 1
  end

  return row
end

local function updateDirection(dx, dy)
  if math.abs(dx) > math.abs(dy) then
    if dx < 0 then
      player.direction = "left"
    elseif dx > 0 then
      player.direction = "right"
    end
  else
    if dy < 0 then
      player.direction = "up"
    elseif dy > 0 then
      player.direction = "down"
    end
  end
end

local function getPlayerBounds()
  if not sprite.image then
    return player.radius, player.radius, player.radius, player.radius
  end

  return
    sprite.frameWidth * sprite.scale / 2,
    sprite.frameWidth * sprite.scale / 2,
    sprite.frameHeight * sprite.scale * 0.75,
    sprite.frameHeight * sprite.scale * 0.25
end

function love.load()
  love.window.setTitle("2D Love")
  love.graphics.setBackgroundColor(palette.background)
  love.graphics.setDefaultFilter("nearest", "nearest")
  loadSprite()
end

function love.update(dt)
  local dx, dy = 0, 0

  if love.keyboard.isDown("left", "a") then
    dx = dx - 1
  end
  if love.keyboard.isDown("right", "d") then
    dx = dx + 1
  end
  if love.keyboard.isDown("up", "w") then
    dy = dy - 1
  end
  if love.keyboard.isDown("down", "s") then
    dy = dy + 1
  end

  player.moving = dx ~= 0 or dy ~= 0

  if player.moving then
    updateDirection(dx, dy)

    local length = math.sqrt(dx * dx + dy * dy)
    player.x = player.x + (dx / length) * player.speed * dt
    player.y = player.y + (dy / length) * player.speed * dt

    sprite.timer = sprite.timer + dt
    if sprite.timer >= sprite.secondsPerFrame then
      sprite.timer = sprite.timer - sprite.secondsPerFrame
      sprite.frame = sprite.frame % math.max(1, sprite.columns) + 1
    end
  else
    sprite.timer = 0
    sprite.frame = 1
  end

  local width, height = love.graphics.getDimensions()
  local left, right, top, bottom = getPlayerBounds()
  player.x = math.max(left, math.min(width - right, player.x))
  player.y = math.max(top, math.min(height - bottom, player.y))
end

function love.draw()
  local width, height = love.graphics.getDimensions()

  love.graphics.setColor(palette.grid)
  for x = 0, width, 40 do
    love.graphics.line(x, 0, x, height)
  end
  for y = 0, height, 40 do
    love.graphics.line(0, y, width, y)
  end

  if sprite.image then
    local row = getCurrentRow()
    local quad = sprite.quads[row][sprite.frame] or sprite.quads[row][1]

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(
      sprite.image,
      quad,
      player.x,
      player.y,
      0,
      sprite.scale,
      sprite.scale,
      sprite.frameWidth / 2,
      sprite.frameHeight * 0.75
    )
  else
    love.graphics.setColor(palette.fallback)
    love.graphics.circle("fill", player.x, player.y, player.radius)

    love.graphics.setColor(palette.muted)
    love.graphics.print("Missing assets/player.png", 20, 44)
  end

  love.graphics.setColor(palette.text)
  love.graphics.print("WASD / arrow keys", 20, 20)
end
