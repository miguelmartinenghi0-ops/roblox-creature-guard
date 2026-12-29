local Guard = require(script.Parent:WaitForChild("CreatureGuard"))
local function reward(player)
    player:SetAttribute("Eggs", (player:GetAttribute("Eggs") or 0)+1)
    print(player.Name,"Eggs",player:GetAttribute("Eggs"))
end
Guard.start({name="Meadow",center=Vector3.new(0,0,-42),speed=10,reward=reward})
Guard.start({name="Ember",center=Vector3.new(0,0,42),speed=14,
    color=Color3.fromRGB(249,106,65),reward=reward})
