-- Crystal & Rune Test System
-- Roblox Studio / game milik sendiri

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MAX_AMOUNT = 10000

local remote = ReplicatedStorage:FindFirstChild("CrystalRuneEvent") or Instance.new("RemoteEvent")
remote.Name = "CrystalRuneEvent"
remote.Parent = ReplicatedStorage

local function setupPlayer(player)
    local inventory = Instance.new("Folder")
    inventory.Name = "Inventory"
    inventory.Parent = player

    for _, name in ipairs({"Crystal", "Rune"}) do
        local value = Instance.new("IntValue")
        value.Name = name
        value.Value = 1
        value.Parent = inventory
    end
end

Players.PlayerAdded:Connect(setupPlayer)

remote.OnServerEvent:Connect(function(player, action, item)
    local inventory = player:FindFirstChild("Inventory")
    if not inventory then return end

    if action == "Duplicate" and (item == "Crystal" or item == "Rune") then
        local value = inventory:FindFirstChild(item)
        if value and value.Value < MAX_AMOUNT then
            value.Value += 1
        end
    elseif action == "ResetCharacter" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.Health = 0 end
    end
end)

local function createGUI(player)
    local gui = Instance.new("ScreenGui")
    gui.Name = "CrystalRuneGUI"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(320, 300)
    frame.Position = UDim2.new(0.5, -160, 0.5, -150)
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 45)
    title.Text = "Crystal & Rune"
    title.TextScaled = true
    title.Parent = frame

    local crystal = Instance.new("TextButton")
    crystal.Size = UDim2.new(1, -20, 0, 45)
    crystal.Position = UDim2.fromOffset(10, 60)
    crystal.Text = "DUPLICATE CRYSTAL"
    crystal.TextScaled = true
    crystal.Parent = frame

    local rune = crystal:Clone()
    rune.Position = UDim2.fromOffset(10, 115)
    rune.Text = "DUPLICATE RUNE"
    rune.Parent = frame

    local reset = crystal:Clone()
    reset.Position = UDim2.fromOffset(10, 170)
    reset.Text = "RESET CHARACTER"
    reset.Parent = frame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 40)
    status.Position = UDim2.fromOffset(10, 225)
    status.TextScaled = true
    status.Parent = frame

    crystal.MouseButton1Click:Connect(function()
        remote:FireServer("Duplicate", "Crystal")
    end)
    rune.MouseButton1Click:Connect(function()
        remote:FireServer("Duplicate", "Rune")
    end)
    reset.MouseButton1Click:Connect(function()
        remote:FireServer("ResetCharacter")
    end)

    local inventory = player:WaitForChild("Inventory")
    local c = inventory:WaitForChild("Crystal")
    local r = inventory:WaitForChild("Rune")

    local function update()
        status.Text = "Crystal: "..c.Value.." | Rune: "..r.Value
    end
    c.Changed:Connect(update)
    r.Changed:Connect(update)
    update()
end

Players.PlayerAdded:Connect(function(player)
    task.wait(1)
    createGUI(player)
end)
