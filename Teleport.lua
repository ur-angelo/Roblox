
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

local HEIGHT = 1
local WAIT_AFTER_TELEPORT = 1
local TIMEOUT = 1

local currentStage = nil
local running = true

local function getStage()
    local value = Player:GetAttribute("StageNow")
    if typeof(value) == "number" then
        return value
    end

    local stats = Player:FindFirstChild("leaderstats")
    local stage = stats and stats:FindFirstChild("Stage")

    if stage then
        return stage.Value
    end
end

local function findCheckpoint(number)
    local name = "Checkpoint" .. number

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == name and obj:IsA("BasePart") then
            return obj
        end
    end

    return nil
end

local function teleportTo(part)
    local character = Player.Character
        or Player.CharacterAdded:Wait()

    local root = character:WaitForChild("HumanoidRootPart")

    root.CFrame = part.CFrame + Vector3.new(0, HEIGHT, 0)
end

local event = ReplicatedStorage:FindFirstChild("CheckpointUpdated")

if event then
    event.OnClientEvent:Connect(function(data)
        local number = tonumber(
            string.match(tostring(data), "%d+")
        )

        if number then
            currentStage = number
        end
    end)
end

while running do
    currentStage = currentStage or getStage()

    if currentStage then
        local nextCheckpoint = findCheckpoint(currentStage + 1)

        if nextCheckpoint then
            print("Following arrow to:", nextCheckpoint.Name)

            teleportTo(nextCheckpoint)

            local start = os.clock()

            repeat
                task.wait(0.2)

                local newStage = getStage()
                if newStage and newStage > currentStage then
                    currentStage = newStage
                    break
                end
            until os.clock() - start >= TIMEOUT

            task.wait(WAIT_AFTER_TELEPORT)
        else
            task.wait(1)
        end
    else
        task.wait(1)
    end
end
