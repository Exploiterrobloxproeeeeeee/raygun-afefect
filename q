local player = game:GetService("Players").LocalPlayer
local debris = workspace:WaitForChild("Debris")
local runService = game:GetService("RunService")

-- The specific model we are looking for
local TARGET_MODEL_NAME = "FireOfHell_Hell"

-- CONFIG
local megaWidth = 0.1 
local trailLifetime = 1
local detectionRange = 2.45

-- COLOR CONFIG
local darkPurple = Color3.fromRGB(75, 75, 75) 
local darkWhite = Color3.fromRGB(40, 0, 90)

print("--- UZI BEAM ACTIVE FOR MODEL: " .. TARGET_MODEL_NAME .. " ---")

-- Helper to get the specific model in Workspace
local function getTargetModel()
    return workspace:FindFirstChild(TARGET_MODEL_NAME)
end

local function getLeftArm()
    local model = getTargetModel()
    -- Specifically looks in Workspace.FireOfHell_Hell.Left Arm
    return model and (model:FindFirstChild("Left Arm") or model:FindFirstChild("LeftUpperArm"))
end

local function isUziEquipped()
    local model = getTargetModel()
    if model then
        -- Checks if the model is holding a tool named "UZI"
        local tool = model:FindFirstChildWhichIsA("Tool")
        if tool and tool.Name == "UZI" then
            return true
        end
    end
    return false
end

local function applyMuzzle()
    if not isUziEquipped() then return end
    
    local model = getTargetModel()
    if model then
        for _, p in pairs(model:GetDescendants()) do
            if p.Name == "Muzzle" and p:IsA("BasePart") then
                p.Color = darkPurple
                p.Material = Enum.Material.Neon
            end
        end
    end
end

local function handleTrail(obj)
    local arm = getLeftArm()
    if not arm then return end

    if obj:IsA("Trail") and 
       (obj.Parent:IsA("BasePart") and (obj.Parent.Position - arm.Position).Magnitude <= detectionRange) and
       isUziEquipped() then 
        
        pcall(function()
            task.delay(0.01, function() 
                if obj and obj.Parent then
                    obj.Parent = workspace 
                    game:GetService("Debris"):AddItem(obj, 2)
                end
            end)

            -- Visual Configuration
            obj.WidthScale = NumberSequence.new(megaWidth)
            obj.Lifetime = trailLifetime
            obj.LightEmission = 0.8 
            obj.FaceCamera = true
            
            -- Transparency Fade
            obj.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1)
            })
            
            -- Color Configuration
            obj.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, darkPurple),
                ColorSequenceKeypoint.new(1, darkWhite)
            })
        end)
    end
end

debris.DescendantAdded:Connect(handleTrail)

-- Persistent Muzzle Loop
task.spawn(function()
    while true do 
        applyMuzzle() 
        task.wait(0.1)
    end
end)
