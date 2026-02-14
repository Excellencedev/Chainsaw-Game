--// SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// KNIT UTILS
local Knit = require(ReplicatedStorage.Knit.Knit)
local Trove = require(ReplicatedStorage.Knit.Trove)
local Timer = require(ReplicatedStorage.Knit.Timer)

--// KNIT SERVICES
local MovesetService

--// SELF
local ChainsawSwingsService = Knit.CreateService({
	Name = "ChainsawSwingsService",
	Client = {
		Hitbox = Knit.CreateSignal();
		Activated = Knit.CreateSignal();
		Effects = Knit.CreateSignal();
		Debree = Knit.CreateUnreliableSignal();
	},
})

function ChainsawSwingsService:KnitStart()
	local SkillManager = Trove.new()
	
	SkillManager:Connect(self.Client.Activated, function(player : Player, SkillName : NumberValue)
		MovesetService:SetCooldown(SkillName, SkillName.Value and SkillName.Value or SkillName:GetAttribute("Cooldown"))
		return warn(`{script.Name} has been called by {player.Name}!, Skill Used : {SkillName}`)
	end)
end

function ChainsawSwingsService:KnitInit()
	MovesetService = Knit.GetService("MovesetService")
end

return ChainsawSwingsService