-- Maze parameters
local mazeWidth = 128 / 2
	 -- love.graphics.getWidth() / 30
local mazeHeight = 72 / 2
	 -- love.graphics.getHeight() / 30
local algorithmIterations = mazeWidth * mazeHeight * 10
-- local animationFPS = 60
local animate = false -- whether to enable animation

-- Time tracking
local timeAccumulator = 0 -- accumulated time

-- Node class
Node = {}
Node.__index = Node

function Node.new(directionX, directionY)
    local self = setmetatable({}, Node)
    self.direction = {x = directionX or 0, y = directionY or 0}
    return self
end

function Node:setDirection(x, y)
    self.direction.x = x
    self.direction.y = y
end

-- Maze class
Maze = {}
Maze.__index = Maze

function Maze.new(width, height)
    local self = setmetatable({}, Maze)
    self.width = width
    self.height = height
    self.map = self:newMap()
    self.origin = {x = self.width - 1, y = self.height - 1}
    self.nextOrigin = {x = nil, y = nil}
    self.possibleDirections = {
        {x = -1, y = 0}, -- left
        {x = 0, y = -1}, -- up
        {x = 1, y = 0}, -- right
        {x = 0, y = 1} -- down
    }
    return self
end

function Maze:newMap()
    local map = {}
    for y = 1, self.height do
        map[y] = {}
        for x = 1, self.width do
            if x < self.width then
                map[y][x] = Node.new(1, 0) -- initial direction set to (1, 0)
            else
                map[y][x] = Node.new(0, 1) -- direction of last column set to (0, 1)
            end
        end
    end
    map[self.height][self.width] = Node.new(0, 0) -- direction of end point set to (0, 0)
    return map
end

function Maze:setOrigin(x, y)
    self.origin.x = x
    self.origin.y = y
end

function Maze:setNextOrigin(x, y)
    self.nextOrigin.x = x
    self.nextOrigin.y = y
end

function Maze:iterate()
    local direction = self.possibleDirections[math.random(1, #self.possibleDirections)]
    
    -- set the position of the next origin
    self:setNextOrigin(self.origin.x + direction.x, self.origin.y + direction.y)
    
    -- check if out of bounds
    if self.nextOrigin.x < 1 or self.nextOrigin.x > self.width or self.nextOrigin.y < 1 or self.nextOrigin.y > self.height then
        return
    end
    
    -- set direction of current node
    self.map[self.origin.y][self.origin.x]:setDirection(direction.x, direction.y)
    
    -- update origin position
    self:setOrigin(self.nextOrigin.x, self.nextOrigin.y)
    self.map[self.origin.y][self.origin.x]:setDirection(0, 0)
end

-- Love2D initialization function
function love.load()
    love.window.setMode(800, 600, {fullscreen = true})
    maze = Maze.new(mazeWidth, mazeHeight)
end


-- draw maze function
function love.draw()
	 local cellSize = 15
            -- math.min(love.graphics.getWidth(), love.graphics.getHeight()) / 72.0 -- size of each cell
    local wallThickness = cellSize -- wall thickness matches cell size
    love.graphics.setColor(1, 1, 1)    
    for y = 1, maze.height do
        for x = 1, maze.width do
            local wx, wy = (x - 1) * (cellSize + wallThickness), (y - 1) * (cellSize + wallThickness)
            local node = maze.map[y][x]
            
            love.graphics.rectangle("fill", wx, wy, cellSize, cellSize)            
            if node.direction.x == -1 then
                love.graphics.rectangle("fill", wx - cellSize, wy, wallThickness, cellSize)
            end
            if node.direction.y == -1 then
                love.graphics.rectangle("fill", wx, wy - cellSize, cellSize, wallThickness)
            end
            if node.direction.x == 1 then
                love.graphics.rectangle("fill", wx + cellSize, wy, wallThickness, cellSize)
            end
            if node.direction.y == 1 then
                love.graphics.rectangle("fill", wx, wy + cellSize, cellSize, wallThickness)
            end
        end
    end
end


local time_since_last_iteration = 0
local iterations_per_second = 512

function love.update(dt)
    time_since_last_iteration = time_since_last_iteration + dt
    
    -- execute iterations per second
    while time_since_last_iteration >= 1 / iterations_per_second do
			 if animate then
					maze:iterate()
			 end
        time_since_last_iteration = time_since_last_iteration - (1 / iterations_per_second)
    end
end

function love.mousepressed(x, y, button, istouch)
   animate = not animate -- toggle animation state
end

-- toggle animation mode
function love.keypressed(key)
	 if key == "space" then
			--maze:iterate()
   animate = not animate -- toggle animation state
    end
end
