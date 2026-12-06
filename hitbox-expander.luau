local Players = game:GetService("Players")

local hitboxSize = 1
local hitboxEnabled = false
local hitboxLoopStarted = false
local hitbox_original_properties = {}

local function restoredPart(player)
    local character = player.Character
    if not character then return end

    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp and hitbox_original_properties[hrp] then
        local orig = hitbox_original_properties[hrp]
        hrp.Size = orig.Size
        hrp.Transparency = orig.Transparency
        hitbox_original_properties[hrp] = nil
    end
end

local function updateHitboxes()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Players.LocalPlayer and player.Character then
            local character = player.Character
            local hrp = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChildOfClass("Humanoid")

            if hrp and humanoid and humanoid.Health > 0 then
                if not hitbox_original_properties[hrp] then
                    hitbox_original_properties[hrp] = {
                        Size = hrp.Size,
                        Transparency = hrp.Transparency,
                    }
                end

                hrp.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
                hrp.Transparency = 0
            end
        end
    end
end

local function checkForDeadPlayers()
    for hrp, orig in pairs(hitbox_original_properties) do
        if not hrp.Parent then
            hitbox_original_properties[hrp] = nil
        else
            local character = hrp.Parent
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health <= 0 then
                hrp.Size = orig.Size
                hrp.Transparency = orig.Transparency
                hitbox_original_properties[hrp] = nil
            end
        end
    end
end

return {
    restoredPart = restoredPart,
    updateHitboxes = updateHitboxes,
    checkForDeadPlayers = checkForDeadPlayers,
    setSize = function(v) hitboxSize = v end,
    setEnabled = function(v) hitboxEnabled = v end,
    isLoopStarted = function() return hitboxLoopStarted end,
    setLoopStarted = function(v) hitboxLoopStarted = v end,
    clearSaved = function() hitbox_original_properties = {} end,
}
