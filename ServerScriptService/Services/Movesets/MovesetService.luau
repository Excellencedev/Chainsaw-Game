--// SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// KNIT UTILS
local Knit = require(ReplicatedStorage.Knit.Knit)
local Trove = require(ReplicatedStorage.Knit.Trove)
local Timer = require(ReplicatedStorage.Knit.Timer)

--// SELF
local MovesetService = Knit.CreateService({
	Name = "MovesetService",
	Client = {
	},
})

--// VARIABLE UTILS
--TODO

--// LOCAL VARIABLES
--TODO

--// SHARED METHODS
--TODO

--// LOCAL METHODS
--TODO

--// METHODS
MovesetService.Movesets = {
	Denji = {
		Special = { 	Base = 10, Awaken = 15, 	},
		Base = {
            [1] = { 	Name = 'Chainsaw Swings', Cooldown = 10, Key = 1, Service = 'ChainsawSwingsService', LastUse = 0, Tip = "USE TWICE"  	},
            [2] = { Name = 'Eat This', Cooldown = 12, Key = 2, Service = 'EatThisService', LastUse = 0, Tip = "TARGET"}
		},
		Awaken = {	},
	}
}

function MovesetService:SetCooldown(NumberValue : NumberValue, Cooldown : number)
	NumberValue:SetAttribute("OnCooldown", true)
	NumberValue:SetAttribute("LastUse", os.clock())
	task.delay(Cooldown, function()
		NumberValue:SetAttribute("OnCooldown", nil)
	end)
end

function MovesetService:SetUpMovesets(character : Model)
	local player : Player = Players:GetPlayerFromCharacter(character)
	if  not player or not character then return end
	
	local moveset : string = player:GetAttribute('Moveset')
	if not moveset then return end
	
	local ultimate : number = player:GetAttribute('Ultimate')
	if not ultimate then return end
	
	local movesetManager = Trove.new()
	
	if not self.Movesets[moveset] then return end
	
	for _, moves in self.Movesets[moveset].Base do
		local Example = script.Example:Clone()
		movesetManager:Add(Example)
		Example.Parent = character:FindFirstChild("Moveset")
		Example.Value = moves.Cooldown
		Example.Name = moves.Name
		Example:SetAttribute('Cooldown', moves.Cooldown)
		Example:SetAttribute('Key', moves.Key)
		Example:SetAttribute('Service', moves.Service)
		Example:SetAttribute('LastUse', moves.LastUse)
		Example:SetAttribute('Tip', moves.Tip)
	end
	
	movesetManager:Connect(character.Destroying, function()
		print(`{script.Name} has cleaned instance() : {movesetManager._objects}`)
		movesetManager:Clean()
	end)
	
	movesetManager:Connect(character.AncestryChanged, function()
		print(`{script.Name} has cleaned instance() : {movesetManager._objects}`)
		movesetManager:Clean()
	end)
end

function MovesetService:KnitStart(Self : {})
end

function MovesetService:KnitInit(Self : {})
end

return MovesetService