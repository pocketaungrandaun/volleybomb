-- Mog Optimizer V1 - reversible cosmetic-only settings.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local Players = game:GetService("Players")
if game.PlaceId ~= 114734437066467 then
    warn("[Mog Optimizer] Unsupported place; no changes made.")
    return
end

local env = type(getgenv) == "function" and getgenv() or _G
local old = env.MogOptimizer
if type(old) == "table" and type(old.Stop) == "function" then
    old.Stop()
end

local config = {
    HideDecorativeTreeParts = true,
    DisableCityStreetLights = true,
    DisableSubwayLights = false,
    DisableCityBloomAndRays = true,
    SimplifyWater = true,
    ToggleKey = Enum.KeyCode.F8,
}
local state = {Config = config}
env.MogOptimizer = state
local active, stopped, busy, initialized = true, false, false, false
local generation = 0
local connections = {}
local originals = setmetatable({}, {__mode = "k"})
local counts = {}
local pending = {}
local queued = setmetatable({}, {__mode = "k"})
local worker = false

local function change(obj, prop, value, category)
    if not active or stopped then return end
    local ok, current = pcall(function() return obj[prop] end)
    if not ok or current == value then return end
    local record = originals[obj]
    if record and record[prop] then return end
    local success = pcall(function() obj[prop] = value end)
    if success then
        if not record then record = {}; originals[obj] = record end
        record[prop] = {before = current, applied = value}
        counts[category] = (counts[category] or 0) + 1
    end
end

local function mapRegion(obj)
    local a = obj
    while a and a.Parent and a.Parent ~= Workspace do
        local parent = a.Parent
        local city = parent.Parent
        if city and city.Name == "USJP_City" and city.Parent == Workspace
            and (parent.Name == "UnitedStates" or parent.Name == "Japan") then
            return a.Name
        end
        a = parent
    end
    return nil
end

local function treeDecoration(obj)
    if obj.ClassName ~= "Part" and obj.ClassName ~= "MeshPart" then return false end
    if not obj.Anchored or obj.CanCollide or obj.CanQuery or obj.CanTouch then return false end
    if obj.Transparency >= 1 then return false end
    -- Only completely isolated geometry, never prompts, emitters or attachments.
    if #obj:GetChildren() ~= 0 then return false end
    local a = obj.Parent
    while a and a ~= Workspace do
        if a.Name:match("^StreetTree_%d+$") and a:IsA("Model") then
            return true
        end
        a = a.Parent
    end
    return false
end

local function inspect(obj)
    if not active or stopped or not obj.Parent then return end
    if obj.Parent == Lighting then
        if config.DisableCityBloomAndRays and
            ((obj.Name == "CityBloom" and obj:IsA("BloomEffect")) or
            (obj.Name == "CitySunRays" and obj:IsA("SunRaysEffect"))) then
            change(obj, "Enabled", false, "postEffects")
        end
        return
    end
    if obj:IsA("Terrain") and obj.Parent == Workspace then
        if config.SimplifyWater then
            change(obj, "WaterWaveSize", 0, "waterSettings")
            change(obj, "WaterWaveSpeed", 0, "waterSettings")
            change(obj, "WaterReflectance", 0, "waterSettings")
            change(obj, "Decoration", false, "terrainSettings")
        end
        return
    end
    if not (obj:IsA("BasePart") or obj:IsA("Light")) then return end
    local region = mapRegion(obj)
    if not region then return end
    if region == "Trees" and config.HideDecorativeTreeParts and treeDecoration(obj) then
        change(obj, "LocalTransparencyModifier", 1, "treeDecorations")
    elseif obj:IsA("Light") and ((region == "Lights_v20" and config.DisableCityStreetLights)
        or (region == "Subway34th" and config.DisableSubwayLights)) then
        change(obj, "Enabled", false, "cityLights")
    end
end

local function enqueue(obj)
    if not active or stopped or queued[obj] then return end
    queued[obj] = true
    pending[#pending + 1] = obj
    if worker then return end
    worker = true
    task.defer(function()
        while active and not stopped and #pending > 0 do
            local deadline = os.clock() + 0.002
            repeat
                local item = table.remove(pending)
                if item then
                    queued[item] = nil
                    pcall(inspect, item)
                end
            until #pending == 0 or os.clock() >= deadline
            if #pending > 0 then task.wait() end
        end
        worker = false
    end)
end

local function scan(token)
    local roots = {}
    local city = Workspace:FindFirstChild("USJP_City")
    if city then
        for _, countryName in ipairs({"UnitedStates", "Japan"}) do
            local country = city:FindFirstChild(countryName)
            if country then
                for _, name in ipairs({"Trees", "Lights_v20", "Subway34th"}) do
                    if name ~= "Subway34th" or config.DisableSubwayLights then
                        local root = country:FindFirstChild(name)
                        if root then roots[#roots + 1] = root end
                    end
                end
            end
        end
    end
    for _, obj in ipairs(Lighting:GetChildren()) do inspect(obj) end
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then inspect(terrain) end
    local deadline = os.clock() + 0.002
    while #roots > 0 and active and not stopped and generation == token do
        local obj = table.remove(roots)
        pcall(inspect, obj)
        for _, child in ipairs(obj:GetChildren()) do roots[#roots + 1] = child end
        if os.clock() >= deadline then task.wait(); deadline = os.clock() + 0.002 end
    end
end

local function restore()
    for obj, props in pairs(originals) do
        if obj.Parent then
            for prop, record in pairs(props) do
                pcall(function()
                    if obj[prop] == record.applied then obj[prop] = record.before end
                end)
            end
        end
    end
    originals = setmetatable({}, {__mode = "k"})
    counts = {}
    pending = {}
    queued = setmetatable({}, {__mode = "k"})
end

local function sample(seconds, token)
    local start = os.clock()
    local frames, sum, worst = 0, 0, 0
    while os.clock() - start < seconds and not stopped and generation == token do
        local dt = RunService.RenderStepped:Wait()
        frames += 1
        sum += dt
        worst = math.max(worst, dt)
    end
    if stopped or generation ~= token then return nil end
    local mem = 0
    pcall(function() mem = Stats:GetTotalMemoryUsageMb() end)
    return {fps = frames / math.max(sum, 0.001), worstMs = worst * 1000, memoryMB = mem}
end

local function showCounts()
    print(string.format("[Mog Optimizer] ON | tree pieces: %d | city lights: %d | post effects: %d | terrain/water: %d",
        counts.treeDecorations or 0, counts.cityLights or 0, counts.postEffects or 0,
        (counts.waterSettings or 0) + (counts.terrainSettings or 0)))
end

function state.SetEnabled(enabled)
    if stopped then return end
    generation += 1
    local token = generation
    active = enabled == true
    if not active then
        restore()
        busy = false
        print("[Mog Optimizer] OFF - original visual settings restored.")
        return
    end
    busy = true
    task.spawn(function()
        scan(token)
        if generation == token and not stopped then
            busy = false
            showCounts()
        end
    end)
end

function state.Stop()
    if stopped then return end
    stopped = true
    active = false
    generation += 1
    for _, connection in ipairs(connections) do connection:Disconnect() end
    restore()
    if env.MogOptimizer == state then env.MogOptimizer = nil end
end

connections[#connections + 1] = Workspace.DescendantAdded:Connect(function(obj)
    if active and initialized and (obj:IsA("BasePart") or obj:IsA("Light")) then
        local region = mapRegion(obj)
        if region == "Trees" or region == "Lights_v20" or
            (region == "Subway34th" and config.DisableSubwayLights) then enqueue(obj) end
    end
end)
connections[#connections + 1] = Lighting.ChildAdded:Connect(function(obj)
    if initialized then enqueue(obj) end
end)
connections[#connections + 1] = UIS.InputBegan:Connect(function(input, processed)
    if not processed and initialized and input.KeyCode == config.ToggleKey then
        state.SetEnabled(not active)
    end
end)

task.spawn(function()
    print("[Mog Optimizer] Sampling baseline for 5 seconds. Stay in the same spot.")
    local token = generation
    local before = sample(5, token)
    if not before then return end
    initialized = true
    busy = true
    scan(token)
    if stopped or generation ~= token then return end
    busy = false
    showCounts()
    task.wait(2)
    local after = sample(5, token)
    if not after then return end
    local result = {version = "1.0", before = before, after = after, changed = counts}
    print(string.format("[Mog Optimizer] FPS %.1f -> %.1f | RAM %.0f -> %.0f MB | worst frame %.1f -> %.1f ms | F8 toggles",
        before.fps, after.fps, before.memoryMB, after.memoryMB, before.worstMs, after.worstMs))
    if type(writefile) == "function" then
        pcall(function()
            writefile("Mog_Optimizer_Test.json", game:GetService("HttpService"):JSONEncode(result))
        end)
    end
end)
