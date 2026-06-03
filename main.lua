local player = {
  x = 400,
  y = 300,
  radius = 18,
  speed = 220
}

local palette = {
  background = { 0.09, 0.10, 0.13 },
  grid = { 0.16, 0.17, 0.22 },
  player = { 0.95, 0.35, 0.52 },
  text = { 0.90, 0.92, 0.96 }
}

function love.load()
  love.window.setTitle("2D Love")
  love.graphics.setBackgroundColor(palette.background)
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

  if dx ~= 0 or dy ~= 0 then
    local length = math.sqrt(dx * dx + dy * dy)
    player.x = player.x + (dx / length) * player.speed * dt
    player.y = player.y + (dy / length) * player.speed * dt
  end

  local width, height = love.graphics.getDimensions()
  player.x = math.max(player.radius, math.min(width - player.radius, player.x))
  player.y = math.max(player.radius, math.min(height - player.radius, player.y))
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

  love.graphics.setColor(palette.player)
  love.graphics.circle("fill", player.x, player.y, player.radius)

  love.graphics.setColor(palette.text)
  love.graphics.print("Move with WASD or arrow keys", 20, 20)
end
