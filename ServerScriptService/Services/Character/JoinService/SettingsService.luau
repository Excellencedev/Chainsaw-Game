local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Knit = require(ReplicatedStorage.Knit.Knit)
local SettingsStore = DataStoreService:GetDataStore("UserSettings_Modular_v1")

local SettingsService = Knit.CreateService({
    Name = "SettingsService",
    Client = {
        Setting = Knit.CreateSignal() -- Signal for setting changes from client
    }
})

-- Initialize service
function SettingsService:KnitStart()
    -- Listen for setting changes from clients
    self.Client.Setting:Connect(function(player, settingName, value)
        -- Update player attribute
        player:SetAttribute(settingName, value)
        print(`[SettingsService] {player.Name} changed {settingName} to {value}`)
    end)

    Players.PlayerAdded:Connect(function(player)
        self:LoadPlayerSettings(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        self:SavePlayerSettings(player)
    end)

    -- Handle players already in the server (Studio/deferred join)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            self:LoadPlayerSettings(player)
        end)
    end
end

function SettingsService:KnitInit()
    -- Prepare for server shutdown
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            self:SavePlayerSettings(player)
        end
    end)
end

--//Methods
function SettingsService:LoadPlayerSettings(player)
    local success, result = pcall(function()
        return SettingsStore:GetAsync(tostring(player.UserId))
    end)

    if success then
        if result then
            for key, value in pairs(result) do
                player:SetAttribute(key, value)
            end
            print(`[SettingsService] Loaded saved settings for {player.Name}`)
        else
            print(`[SettingsService] New player {player.Name} - No saved settings found.`)
        end
    else
        warn(`[SettingsService] Error loading settings for {player.Name}: {result}`)
    end
end

function SettingsService:SavePlayerSettings(player)
    local attributes = player:GetAttributes()
    -- We could filter attributes if needed, but saving all is usually fine for this context
    
    local success, err = pcall(function()
        SettingsStore:SetAsync(tostring(player.UserId), attributes)
    end)

    if success then
        print(`[SettingsService] Saved settings for {player.Name}`)
    else
        warn(`[SettingsService] Failed to save settings for {player.Name}: {err}`)
    end
end

return SettingsService