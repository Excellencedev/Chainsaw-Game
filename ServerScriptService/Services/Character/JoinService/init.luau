--// SERVICES
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// KNIT UTILS
local Knit = require(ReplicatedStorage.Knit.Knit)
local Trove = require(ReplicatedStorage.Knit.Trove)
local Timer = require(ReplicatedStorage.Knit.Timer)

--// SELF
local JoinService = Knit.CreateService({
	Name = "JoinService",
	Client = {
		Change = Knit.CreateSignal(),
	},
})

--// KNIT SERVICES
local MovesetService

--// VARIABLE UTILS

--// METHODS
function JoinService:Accessories(character : Model)
	local SetAssets = character:FindFirstChild("SetAssets")
	if not SetAssets then return end
	
	local T : {string : RBXScriptConnection} = {
		Denji = function()
			return
		end,
	}
	
	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end
	
	if T[player:GetAttribute("Moveset")] then
		return T[player:GetAttribute('Moveset')]()
	end
end

function JoinService.CollisionGroups()
	PhysicsService:RegisterCollisionGroup('Characters')
	PhysicsService:CollisionGroupSetCollidable('Characters','Characters',false)

	PhysicsService:RegisterCollisionGroup('Projectile')
	PhysicsService:CollisionGroupSetCollidable('Projectile','Default',true)
	PhysicsService:CollisionGroupSetCollidable('Projectile','Characters',true)

	PhysicsService:RegisterCollisionGroup('Ragdoll')
	PhysicsService:CollisionGroupSetCollidable('Ragdoll','Ragdoll',true)
	PhysicsService:CollisionGroupSetCollidable('Ragdoll','Characters',false)
	PhysicsService:CollisionGroupSetCollidable('Projectile','Ragdoll',false)

	PhysicsService:RegisterCollisionGroup('Nothing')
	PhysicsService:CollisionGroupSetCollidable('Nothing','Ragdoll',false)
	PhysicsService:CollisionGroupSetCollidable('Nothing','Characters',false)
	PhysicsService:CollisionGroupSetCollidable('Nothing','Default',false)

	PhysicsService:RegisterCollisionGroup('User')
	PhysicsService:RegisterCollisionGroup('Enemy')
	PhysicsService:CollisionGroupSetCollidable('Enemy','User',false)

	PhysicsService:RegisterCollisionGroup('Floor')
	PhysicsService:CollisionGroupSetCollidable('Floor','Characters',true)
	PhysicsService:CollisionGroupSetCollidable('Floor','Ragdoll',true)
	PhysicsService:CollisionGroupSetCollidable('Projectile','Floor',false)

	PhysicsService:RegisterCollisionGroup('Effects')
	PhysicsService:CollisionGroupSetCollidable('Effects','Effects',true)
	PhysicsService:CollisionGroupSetCollidable('Effects','Characters',false)
	PhysicsService:CollisionGroupSetCollidable('Projectile','Effects',false)
	PhysicsService:CollisionGroupSetCollidable('Nothing','Effects',false)
	PhysicsService:CollisionGroupSetCollidable('Floor','Effects',true)

	PhysicsService:RegisterCollisionGroup('OnlyFloor')
	PhysicsService:CollisionGroupSetCollidable('OnlyFloor','Floor',true)
end

JoinService.AdminGroup = {
	[4235992680] = {
		Title = 'Owner',
		Cmdr = true,
		BanPower = true,
		KickPower = true,
	}
}

function JoinService:KnitStart(Self : {})
	local GameManager = Trove.new()
	
	task.spawn(function()
		self.CollisionGroups()
	end)
	
	GameManager:Connect(Players.PlayerAdded, function(player : Player)
		local PlayerManager = Trove.new()
		
		local character = player.Character or player.CharacterAdded:Wait()
		character.Parent = workspace.Characters
		
		PlayerManager:Add(character)
		PlayerManager:Add(player)
		
		if player.AccountAge < 3 then
			player:Kick("Your account is too new to play this game.")
		end
		
		--!!! TEMP !!!--
		player:SetAttribute("Moveset", "Denji")
		player:SetAttribute("Ultimate", 0)
		--!!! END !!!--
		
		MovesetService:SetUpMovesets(character)
		self:Accessories(character)
		
		PlayerManager:Connect(player.AncestryChanged, function()
			print(`{script.Name} has cleaned instance() : {PlayerManager._objects}`)
			PlayerManager:Clean()
		end)
	end)
	
	GameManager:Connect(self.Client.Change, function(player : Player, ChangeName : string)
		warn(`changed move set to {ChangeName}`)
		if player:GetAttribute("Moveset") == ChangeName then return end
		
		player:LoadCharacterAsync()
		player.Character.Parent = workspace.Characters
		
		player:SetAttribute("Moveset", ChangeName)
		
		MovesetService:SetUpMovesets(player.Character)
		self:Accessories(player.Character)
	end)
	
	GameManager:Connect(game.Close, function()
		print(`Server has closed, cleaning up instances() : {GameManager._objects}`)
		GameManager:Clean()
	end)
end

function JoinService:KnitInit(Self : {})
	MovesetService = Knit.GetService("MovesetService")
end

return JoinService