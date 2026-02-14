local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit.Knit)
local Services = game.ServerScriptService:FindFirstChild("Services")
if not Services then warn(`could not catch type : folder(services)`) end

Knit.AddServicesDeep(Services)
Knit.Start():andThen(function()
    print("Services Loaded")
    Knit.Loaded = true
end):catch(warn)
