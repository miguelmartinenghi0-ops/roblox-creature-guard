# CreatureGuard for Roblox
**v0.1.0 · Experimental · MIT**

A server-side Luau module for an egg rescue game. Grab a golden egg, outrun its guardian and cross the dotted ring. Each arena accepts one carrier at a time. The demo builds two arenas and animated block creatures from basic parts. No external assets or plugins required.

## Try it in Studio
1. Open a new Baseplate. In Explorer, right-click ServerScriptService and select Insert from File. Choose CreatureGuard.rbxmx. Keep just one copy.
2. Alternatively create a ModuleScript called CreatureGuard and two Scripts called Demo and Tests as siblings under ServerScriptService. Replace their contents with the matching files from src.
3. Press Play. Look for two colored rings on opposite sides of spawn. Approach a gold egg and use the prompt. Run straight away from the pursuing creature. Check Output for Escaped and your session Eggs count.
4. Try standing still after pickup. Expect Caught and no reward. After four seconds the egg should return.

## Make your own arena
Disable Demo and Tests. In a sibling server Script use the following example.

```lua
local Guard = require(script.Parent.CreatureGuard)
local stop = Guard.start({
    name = "Lagoon", center = Vector3.new(0,0,-60),
    color = Color3.fromRGB(100,160,255),
    speed = 12, radius = 36, limit = 18, cooldown = 5,
    reward = function(player) print(player.Name, "rescued the egg") end
})
-- Call stop() to disconnect events and remove this arena.
```

Set center at floor height. Defaults are speed 11 studs/s, radius 32 studs, limit 15 seconds and cooldown 4 seconds. Keep arenas separated by more than the sum of their radii. The guard starts nine studs toward negative Z. Capture within three horizontal studs takes priority over crossing the boundary. Escape takes priority over timeout. Death, character replacement, disconnect or a vertical offset of 14 studs resets the run. The reward callback runs once per escape.

## Validation and scope
Tests covers seven decision cases. The pure logic was checked with Lua 5.4. Studio integration and multiplayer behavior still need verification. With two clients, try simultaneous pickup, reset the carrier, then retry with the other client. Verify only one carrier per arena and no reward on reset. Check both rings independently.

Designed for flat open ground. No obstacle navigation, persistent inventory or movement exploit detection. The egg follows the carrier visually. Rewards are session-only. Avoid valuable rewards without additional movement validation. Per-frame part updates suit small prototypes. Edit src first and refresh the model before releasing changes.
