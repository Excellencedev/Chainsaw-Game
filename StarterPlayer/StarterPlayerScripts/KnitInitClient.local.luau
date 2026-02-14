local Knit = require(game.ReplicatedStorage.Knit.Knit)
Knit.AddControllersDeep(script.Parent:WaitForChild("Controllers"))
Knit.Start():catch(warn)
print("Loaded Knit on client!")