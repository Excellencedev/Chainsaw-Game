--// SERVICES
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// KNIT UTILS
local Knit = require(ReplicatedStorage.Knit.Knit)
local Trove = require(ReplicatedStorage.Knit.Trove)
local Timer = require(ReplicatedStorage.Knit.Timer)

--// SELF
local DenjiService = Knit.CreateService({
	Name = "DenjiService",
	Client = {
		Hitbox = Knit.CreateSignal();
		Activated = Knit.CreateSignal();
		RightActivated = Knit.CreateSignal();
		Chase = Knit.CreateSignal();
		Ultimate = Knit.CreateSignal();
		Effects = Knit.CreateSignal();
		Debree = Knit.CreateUnreliableSignal();
	},
})

--// KNIT SERVICES
local MovesetService

--// VARIABLE UTILS

--// METHODS
function DenjiService:KnitStart()
	local CharacterManager = Trove.new()
	
	CharacterManager:Connect(self.Client.Activated, function(player : Player, M1Type : string)
		return warn(`{script.Name} has been called by {player.Name}!`)
	end)
end

function DenjiService:KnitInit()
	MovesetService = Knit.GetService("MovesetService")
end

return DenjiService