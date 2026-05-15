local OrbitalDodgeGame =
{
    Properties =
    {
        Player = { default = EntityId(), description = "The player entity to move between lanes." },
        HazardA = { default = EntityId(), description = "First hazard entity." },
        HazardB = { default = EntityId(), description = "Second hazard entity." },
        HazardC = { default = EntityId(), description = "Third hazard entity." },
        ScoreText = { default = EntityId(), description = "Optional LyShine UI text entity." },

        LaneWidth = { default = 3.0, description = "Horizontal spacing between lanes." },
        PlayerY = { default = -7.0, description = "Player forward/back position." },
        PlayerZ = { default = 0.75, description = "Player height." },
        HazardZ = { default = 0.75, description = "Hazard height." },
        SpawnY = { default = 10.0, description = "Hazard spawn Y position." },
        DespawnY = { default = -10.0, description = "Hazard despawn Y position." },
        HazardSpacing = { default = 6.0, description = "Initial spacing between hazards." },
        BaseSpeed = { default = 5.5, description = "Starting hazard speed." },
        SpeedIncreasePerScore = { default = 0.18, description = "Speed gain per score point." },
        LaneSwitchSpeed = { default = 16.0, description = "Player lane interpolation speed." },
        StartingHealth = { default = 3, description = "Number of hits before game over." },
        CollisionY = { default = 1.25, description = "Forward/back collision threshold." }
    }
}

local function clamp(value, minValue, maxValue)
    if value < minValue then
        return minValue
    elseif value > maxValue then
        return maxValue
    end

    return value
end

local function moveTowards(current, target, maxDelta)
    if math.abs(target - current) <= maxDelta then
        return target
    end

    if current < target then
        return current + maxDelta
    end

    return current - maxDelta
end

local function isValidEntityId(entityId)
    if entityId == nil then
        return false
    end

    if entityId.IsValid ~= nil then
        return entityId:IsValid()
    end

    return true
end

local function log(message)
    if Debug ~= nil and Debug.Log ~= nil then
        Debug.Log("[OrbitalDodge] " .. message)
    end
end

function OrbitalDodgeGame:OnActivate()
    self.sequence = { -1, 1, 0, -1, 0, 1 }
    self.sequenceIndex = 1
    self.targetLane = 0
    self.playerX = 0.0
    self.score = 0
    self.health = self.Properties.StartingHealth
    self.gameOver = false

    self.hazards =
    {
        { id = self.Properties.HazardA, lane = -1, y = self.Properties.SpawnY },
        { id = self.Properties.HazardB, lane = 0, y = self.Properties.SpawnY + self.Properties.HazardSpacing },
        { id = self.Properties.HazardC, lane = 1, y = self.Properties.SpawnY + (self.Properties.HazardSpacing * 2.0) }
    }

    self.moveLeftInput =
    {
        OnPressed = function(_, value)
            self:MoveLane(-1)
        end
    }
    self.moveRightInput =
    {
        OnPressed = function(_, value)
            self:MoveLane(1)
        end
    }
    self.restartInput =
    {
        OnPressed = function(_, value)
            self:ResetGame()
        end
    }

    self.moveLeftHandler = InputEventNotificationBus.Connect(self.moveLeftInput, InputEventNotificationId("MoveLeft"))
    self.moveRightHandler = InputEventNotificationBus.Connect(self.moveRightInput, InputEventNotificationId("MoveRight"))
    self.restartHandler = InputEventNotificationBus.Connect(self.restartInput, InputEventNotificationId("Restart"))
    self.tickBusHandler = TickBus.Connect(self)

    self:ResetGame()
end

function OrbitalDodgeGame:OnDeactivate()
    if self.moveLeftHandler ~= nil then
        self.moveLeftHandler:Disconnect()
    end
    if self.moveRightHandler ~= nil then
        self.moveRightHandler:Disconnect()
    end
    if self.restartHandler ~= nil then
        self.restartHandler:Disconnect()
    end
    if self.tickBusHandler ~= nil then
        self.tickBusHandler:Disconnect()
    end
end

function OrbitalDodgeGame:GetLaneX(lane)
    return lane * self.Properties.LaneWidth
end

function OrbitalDodgeGame:SetEntityPosition(entityId, lane, y, z)
    if isValidEntityId(entityId) then
        TransformBus.Event.SetWorldTranslation(entityId, Vector3(self:GetLaneX(lane), y, z))
    end
end

function OrbitalDodgeGame:MoveLane(delta)
    if self.gameOver then
        return
    end

    self.targetLane = clamp(self.targetLane + delta, -1, 1)
end

function OrbitalDodgeGame:NextLane()
    local lane = self.sequence[self.sequenceIndex]
    self.sequenceIndex = self.sequenceIndex + 1
    if self.sequenceIndex > #self.sequence then
        self.sequenceIndex = 1
    end

    return lane
end

function OrbitalDodgeGame:ResetHazard(index, yOffset)
    local hazard = self.hazards[index]
    hazard.lane = self:NextLane()
    hazard.y = self.Properties.SpawnY + (yOffset or 0.0)
    self:SetEntityPosition(hazard.id, hazard.lane, hazard.y, self.Properties.HazardZ)
end

function OrbitalDodgeGame:ResetGame()
    self.sequenceIndex = 1
    self.targetLane = 0
    self.playerX = 0.0
    self.score = 0
    self.health = self.Properties.StartingHealth
    self.gameOver = false

    self:SetEntityPosition(self.Properties.Player, 0, self.Properties.PlayerY, self.Properties.PlayerZ)

    for index, hazard in ipairs(self.hazards) do
        self:ResetHazard(index, (index - 1) * self.Properties.HazardSpacing)
    end

    self:UpdateHud()
    log("Game reset. Use MoveLeft, MoveRight, and Restart input events.")
end

function OrbitalDodgeGame:UpdateHud()
    local status = "Score: " .. tostring(self.score) .. "   Health: " .. tostring(self.health)
    if self.gameOver then
        status = status .. "   Press Restart"
    end

    if isValidEntityId(self.Properties.ScoreText) and UiTextBus ~= nil then
        UiTextBus.Event.SetText(self.Properties.ScoreText, status)
    end
end

function OrbitalDodgeGame:HandleHit(hazardIndex)
    self.health = self.health - 1
    self:ResetHazard(hazardIndex, self.Properties.HazardSpacing)

    if self.health <= 0 then
        self.health = 0
        self.gameOver = true
        log("Game over at score " .. tostring(self.score) .. ".")
    else
        log("Hit taken. Health remaining: " .. tostring(self.health) .. ".")
    end

    self:UpdateHud()
end

function OrbitalDodgeGame:OnTick(deltaTime, timePoint)
    local maxDelta = self.Properties.LaneSwitchSpeed * deltaTime
    self.playerX = moveTowards(self.playerX, self:GetLaneX(self.targetLane), maxDelta)

    if isValidEntityId(self.Properties.Player) then
        TransformBus.Event.SetWorldTranslation(self.Properties.Player, Vector3(self.playerX, self.Properties.PlayerY, self.Properties.PlayerZ))
    end

    if self.gameOver then
        return
    end

    local speed = self.Properties.BaseSpeed + (self.score * self.Properties.SpeedIncreasePerScore)

    for index, hazard in ipairs(self.hazards) do
        hazard.y = hazard.y - (speed * deltaTime)

        if hazard.y <= self.Properties.DespawnY then
            self.score = self.score + 1
            self:ResetHazard(index, 0.0)
            self:UpdateHud()
        else
            self:SetEntityPosition(hazard.id, hazard.lane, hazard.y, self.Properties.HazardZ)
        end

        if hazard.lane == self.targetLane and math.abs(hazard.y - self.Properties.PlayerY) <= self.Properties.CollisionY then
            self:HandleHit(index)
        end
    end
end

return OrbitalDodgeGame
