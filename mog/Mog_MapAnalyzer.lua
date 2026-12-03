-- MOG: ASCENSION | Map Analyzer 1.0
-- Read-only client-side diagnostic. No gameplay or map changes.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local SAMPLE_SECONDS = 2
local BATCH_SECONDS = 0.003
local MAX_GROUPS = 3500
local MAX_EXAMPLES = 4

local function safe(fn)
    local ok, value = pcall(fn)
    if ok then return value end
    return nil
end
local function round(n)
    return math.floor(n * 100 + 0.5) / 100
end
local function inc(t, k, n)
    t[k] = (t[k] or 0) + (n or 1)
end
local function vec(v)
    if v then return {round(v.X), round(v.Y), round(v.Z)} end
end
local function props(obj, names)
    local out = {}
    for _, name in ipairs(names) do
        local v = safe(function() return obj[name] end)
        local t = typeof(v)
        if t == "number" then
            if v == v and math.abs(v) < math.huge then out[name] = round(v) end
        elseif t == "boolean" or t == "string" then
            out[name] = v
        elseif t == "Vector3" then
            out[name] = vec(v)
        elseif v ~= nil then
            out[name] = tostring(v)
        end
    end
    return out
end
local function sample()
    local start = os.clock()
    local frames, total, worst = 0, 0, 0
    while os.clock() - start < SAMPLE_SECONDS do
        local dt = RunService.RenderStepped:Wait()
        frames = frames + 1
        total = total + dt
        worst = math.max(worst, dt)
    end
    local out = props(Stats, {"InstanceCount", "PrimitivesCount", "MovingPrimitivesCount", "ContactsCount", "PhysicsStepTime", "RenderCPUFrameTime", "RenderGPUFrameTime", "DrawcallCount", "TriangleCount"})
    out.fps = total > 0 and round(frames / total) or 0
    out.worstFrameMs = round(worst * 1000)
    out.sampleSeconds = round(total)
    out.totalMemoryMB = safe(function() return round(Stats:GetTotalMemoryUsageMb()) end)
    out.memoryByTagMB = {}
    for _, tag in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
        local value = safe(function() return Stats:GetMemoryUsageMbForTag(tag) end)
        if value and value == value and math.abs(value) < math.huge then
            out.memoryByTagMB[tag.Name] = round(value)
        end
    end
    return out
end

local report = {
    version = "1.0", placeId = game.PlaceId, timestampUTC = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    streaming = props(Workspace, {"StreamingEnabled", "StreamingMinRadius", "StreamingTargetRadius", "StreamOutBehavior", "ModelStreamingBehavior"}),
    lighting = props(Lighting, {"GlobalShadows", "Brightness", "Technology", "LightingStyle", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "FogEnd"}),
    terrain = {}, totals = {}, materials = {}, groups = {}, topLevel = {}, skipped = {},
    notes = {"Counts describe the client snapshot only.", "Group weights are not measured GPU costs.", "Player characters are grouped anonymously; no remotes or script contents collected."},
}
local player = Players.LocalPlayer
local character = player and player.Character
local rootPart = character and character:FindFirstChild("HumanoidRootPart")
local origin = rootPart and rootPart.Position
report.position = vec(origin)
report.playerCount = #Players:GetPlayers()
report.graphics = safe(function()
    return props(UserSettings():GetService("UserGameSettings"), {"SavedQualityLevel", "GraphicsQualityLevel"})
end)
local terrain = Workspace:FindFirstChildOfClass("Terrain")
if terrain then
    report.terrain = props(terrain, {"WaterWaveSize", "WaterWaveSpeed", "WaterReflectance", "WaterTransparency", "Decoration"})
end

print("[MOG Analyzer] Sampling performance before scanning...")
report.performanceBefore = sample()
local started = os.clock()
local slice = started
local anonymous = {}
for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then anonymous[p.Character] = true end
end
local function classify(obj)
    if obj:IsA("Terrain") then return nil end
    if obj:IsA("BasePart") then return "part" end
    if obj:IsA("ParticleEmitter") then return "particle" end
    if obj:IsA("Beam") or obj:IsA("Trail") then return "trailBeam" end
    if obj:IsA("Light") then return "light" end
    if obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") or obj:IsA("SpecialMesh") then return "surface" end
    if obj:IsA("PostEffect") or obj:IsA("Atmosphere") or obj:IsA("Sky") or obj:IsA("Clouds") then return "environment" end
    if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("ScreenGui") then return "gui" end
    if obj:IsA("Highlight") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Explosion") then return "effect" end
    if obj:IsA("Humanoid") or obj:IsA("AnimationController") or obj:IsA("Animator") then return "animation" end
    if obj:IsA("Sound") then return "sound" end
    if obj:IsA("Constraint") or obj:IsA("JointInstance") then return "physics" end
    if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") or obj:IsA("Tool") or obj:IsA("SpawnLocation") then return "interaction" end
    return nil
end
local function details(obj, kind)
    if kind == "part" then
        return props(obj, {"Size", "Material", "MaterialVariant", "Transparency", "CastShadow", "Anchored", "CanCollide", "CanTouch", "CanQuery", "MeshId", "TextureID", "RenderFidelity", "CollisionFidelity"})
    elseif kind == "particle" then
        return props(obj, {"Enabled", "Rate", "Lifetime", "Texture", "LightEmission", "Size", "Speed"})
    elseif kind == "trailBeam" then
        return props(obj, {"Enabled", "Texture", "Lifetime", "Segments", "Width0", "Width1", "LightEmission"})
    elseif kind == "light" then
        return props(obj, {"Enabled", "Shadows", "Range", "Brightness"})
    elseif kind == "surface" then
        return props(obj, {"Texture", "Transparency", "MeshId", "TextureId", "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap", "Face"})
    elseif kind == "environment" then
        return props(obj, {"Enabled", "Intensity", "Density", "Cover", "Haze", "Size", "Glare", "Decay"})
    elseif kind == "gui" then
        return props(obj, {"Enabled", "AlwaysOnTop", "MaxDistance", "PixelsPerStud"})
    elseif kind == "sound" then
        return props(obj, {"Playing", "Looped", "Volume", "RollOffMaxDistance"})
    else
        return props(obj, {"Enabled", "Visible"})
    end
end
local groupCount = 0
local function getGroup(key)
    local g = report.groups[key]
    if not g then
        if groupCount >= MAX_GROUPS then
            key = "(additional groups combined)"
            g = report.groups[key]
        end
        if not g then
            g = {count = 0, classes = {}, features = {}, examples = {}, names = {}, minDistance = nil, maxDistance = nil}
            report.groups[key] = g
            groupCount = groupCount + 1
        end
    end
    return g
end
local total = 0
local function scan(service, label)
    -- Stack traverses incrementally; no huge GetDescendants allocation.
    local stack = {{obj = service, path = label, depth = 0, group = label, top = label, private = false}}
    while #stack > 0 do
        local node = table.remove(stack)
        local obj = node.obj
        if node.depth == 0 or obj.Parent ~= nil then
            local cls = obj.ClassName
            local g = getGroup(node.group)
            local kind = classify(obj)
            total = total + 1
            g.count = g.count + 1
            inc(g.classes, cls)
            inc(report.totals, cls)
            inc(report.topLevel, node.top)
            if kind then
                inc(g.features, kind)
                if kind == "part" then
                    local material = tostring(obj.Material)
                    inc(report.materials, material)
                    if obj.CastShadow then inc(g.features, "shadowParts") end
                    if obj.Transparency == 0 then inc(g.features, "opaqueParts")
                    elseif obj.Transparency < 1 then inc(g.features, "semiTransparentParts")
                    else inc(g.features, "invisibleParts") end
                    if not obj.Anchored then inc(g.features, "unanchoredParts") end
                    if obj.CanCollide then inc(g.features, "collidableParts") end
                    if origin then
                        local distance = (obj.Position - origin).Magnitude
                        g.minDistance = round(math.min(g.minDistance or distance, distance))
                        g.maxDistance = round(math.max(g.maxDistance or distance, distance))
                    end
                elseif kind == "particle" then
                    if obj.Enabled then
                        inc(g.features, "enabledParticles")
                        inc(g.features, "particleRateSum", obj.Rate)
                        inc(g.features, "estimatedLiveParticles", round(obj.Rate * (obj.Lifetime.Min + obj.Lifetime.Max) / 2))
                    end
                elseif kind == "light" then
                    if obj.Enabled then inc(g.features, "enabledLights") end
                    if obj.Enabled and obj.Shadows then inc(g.features, "shadowLights") end
                elseif kind == "trailBeam" then
                    if obj.Enabled then inc(g.features, "enabledTrailsBeams") end
                end
                local name = node.private and cls or obj.Name
                local key = cls .. ":" .. name
                if g.names[key] ~= nil or (g.nameCount or 0) < 50 then
                    if g.names[key] == nil then g.nameCount = (g.nameCount or 0) + 1 end
                    inc(g.names, key)
                else
                    inc(g.features, "otherNames")
                end
                local examples = g.examples[cls]
                if not examples then examples = {}; g.examples[cls] = examples end
                if #examples < MAX_EXAMPLES then
                    examples[#examples + 1] = {path = node.path, properties = details(obj, kind)}
                end
            end
            -- Do not inspect executable source or runtime player UI.
            if not obj:IsA("LuaSourceContainer") and not obj:IsA("Camera") then
                local children = obj:GetChildren()
                for i = #children, 1, -1 do
                    local child = children[i]
                    local private = node.private or anonymous[child] == true or (child:IsA("Model") and Players:GetPlayerFromCharacter(child) ~= nil)
                    local name = private and (node.private and child.ClassName or "[PlayerCharacter]") or child.Name
                    local path = node.path .. "/" .. name
                    local depth = node.depth + 1
                    local group = depth <= 3 and path or node.group
                    local top = depth == 1 and path or node.top
                    stack[#stack + 1] = {obj = child, path = path, depth = depth, group = group, top = top, private = private}
                end
            else
                inc(report.skipped, cls)
            end
        end
        if os.clock() - slice >= BATCH_SECONDS then
            task.wait()
            slice = os.clock()
        end
    end
end

print("[MOG Analyzer] Scanning loaded map and lighting in small batches...")
scan(Workspace, "Workspace")
scan(Lighting, "Lighting")
report.totalScanned = total
report.scanSeconds = round(os.clock() - started)
report.groupCount = groupCount
report.performanceAfter = sample()
local ok, json = pcall(function() return HttpService:JSONEncode(report) end)
if not ok then warn("[MOG Analyzer] JSON error: " .. tostring(json)); return end
local filename = "Mog_MapAnalyzer_" .. os.date("!%Y%m%d_%H%M%S") .. ".json"
local saved = false
if type(writefile) == "function" then
    saved = pcall(writefile, filename, json)
end
if saved then
    print("[MOG Analyzer] Saved: " .. filename)
else
    local copy = setclipboard or toclipboard
    if type(copy) == "function" and pcall(copy, json) then
        print("[MOG Analyzer] JSON copied to clipboard. Paste into a .json or .txt file.")
    else
        print("[MOG Analyzer] No file/clipboard API. JSON follows in chunks:")
        for i = 1, #json, 6000 do
            print("[MOG JSON " .. math.floor((i - 1) / 6000 + 1) .. "] " .. json:sub(i, i + 5999))
            task.wait()
        end
    end
end
print(string.format("[MOG Analyzer] Finished | %d objects | %d groups | FPS %.1f | %.2f s scan", total, groupCount, report.performanceBefore.fps, report.scanSeconds))
