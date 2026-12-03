-- Mog Optimizer V2 | Minimal map (client visuals only)
local W = game:GetService("Workspace")
local L = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Http = game:GetService("HttpService")
if game.PlaceId ~= 114734437066467 then
    warn("[Mog] Unsupported place")
    return
end
local env = type(getgenv) == "function" and getgenv() or _G
local old = env.MogOptimizer
if type(old) == "table" and type(old.Stop) == "function" then old.Stop() end

local config = {
    HideCityBuildings = true,
    HideCityProps = true,
    HideTrees = true,
    HideDecorativeCliffs = true,
    DisableStreetLights = true,
    ProtectInteractionRadius = 24,
    KeepVisibleCollision = true,
    ToggleKey = Enum.KeyCode.F8,
}
local state = {Config = config}
env.MogOptimizer = state
local active, stopped, running, dirty = false, false, false, false
local generation = 0
local original = setmetatable({}, {__mode = "k"})
local connections = {}
local counts = {}
local before, after
local function change(obj, prop, value, category)
    local ok, current = pcall(function() return obj[prop] end)
    if not ok or current == value then return end
    local saved = original[obj]
    if not saved then saved = {}; original[obj] = saved end
    if not saved[prop] then saved[prop] = {old = current, new = value} end
    if pcall(function() obj[prop] = value end) then
        counts[category] = (counts[category] or 0) + 1
    end
end
local function restoreOne(obj)
    local saved = original[obj]
    if not saved then return end
    for prop, v in pairs(saved) do
        pcall(function() if obj[prop] == v.new then obj[prop] = v.old end end)
    end
    original[obj] = nil
end
local function restore()
    for obj in pairs(original) do restoreOne(obj) end
    counts = {}
end
local function isInteractive(o)
    return o:IsA("ProximityPrompt") or o:IsA("ClickDetector") or
        o:IsA("TouchTransmitter") or o:IsA("Humanoid") or
        o:IsA("Seat") or o:IsA("VehicleSeat") or o:IsA("SpawnLocation") or
        o:IsA("Tool") or o:IsA("DragDetector")
end
local useful = {"gym", "milk", "store", "shop", "quest", "npc", "vendor", "vending",
    "station", "portal", "teleport", "arena", "dungeon", "raid", "altar",
    "thrift", "gacha", "hammer", "training", "interact", "door", "seat",
    "checkpoint", "spawn", "kiosk", "marker", "waypoint", "entrance", "stair",
    "ladder", "floor", "ground", "sidewalk", "road", "asphalt", "curb", "walkway"}
local function namedUseful(s)
    s = string.lower(s)
    -- Imported generic city materials can contain 'GlassShop' etc.; only protect
    -- meaningful container names, not material labels of imported meshes.
    if s:match("^[bfptg]_%-?%d") then return false end
    for _, word in ipairs(useful) do
        if string.find(s, word, 1, true) then return true end
    end
    return false
end
local function position(o)
    if o:IsA("Attachment") then return o.WorldPosition end
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then
        local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)
        return p and p.Position
    end
end
local function roots()
    local out = {}
    local city = W:FindFirstChild("USJP_City")
    if city then
        for _, name in ipairs({"UnitedStates","Japan"}) do
            local country = city:FindFirstChild(name)
            if country then
                for _, o in ipairs(country:GetChildren()) do
                    local kind
                    if o.Name:match("^City_%d+$") then kind = "city"
                    elseif o.Name == "Trees" then kind = "tree"
                    elseif o.Name == "Cliffs" then kind = "cliff"
                    elseif o.Name == "Lights_v20" then kind = "light" end
                    if kind then out[#out+1] = {obj=o,kind=kind} end
                end
            end
        end
    end
    for _, o in ipairs(W:GetChildren()) do
        if o.Name:match("^StreetTree_%d+$") then out[#out+1] = {obj=o,kind="tree"} end
    end
    -- v2 map/Arena/Systems, QuestWorld, MogHallwayMap, NPCs and unknown
    -- map sections are intentionally left untouched.
    return out
end

local function sweep(token)
    local function valid() return active and not stopped and token == generation end
    local deadline = os.clock() + 0.003
    local function yieldIfNeeded()
        if os.clock() >= deadline then task.wait(); deadline = os.clock() + 0.003 end
        return valid()
    end
    local targets = roots()
    local points, protected = {}, {}
    local function protectPoint(p)
        if p then points[#points+1] = p end
    end
    local quest = W:FindFirstChild("QuestWorld")
    if quest then
        for _, n in ipairs({"GymDoorSpot","MilkBarSpot","KevinKiosk","GarySpot","MorphSpot","TrendSpot","UVGangSpot"}) do
            local o = quest:FindFirstChild(n)
            if o then protectPoint(position(o)) end
        end
        local waypoints = quest:FindFirstChild("Waypoints")
        if waypoints then
            for _, o in ipairs(waypoints:GetChildren()) do protectPoint(position(o)) end
        end
    end
    local function gather(root)
        local stack = {root}
        while #stack > 0 do
            if not yieldIfNeeded() then return false end
            local o = table.remove(stack)
            if o.Parent then
                if isInteractive(o) or (o ~= root and namedUseful(o.Name) and (o:IsA("Model") or o:IsA("Folder"))) then
                    local a = o
                    local p
                    while a and a ~= root do
                        protected[a] = true
                        p = p or position(a)
                        if a:IsA("Model") then break end
                        a = a.Parent
                    end
                    protectPoint(p)
                end
                for _, c in ipairs(o:GetChildren()) do stack[#stack+1] = c end
            end
        end
        return true
    end
    for _, t in ipairs(targets) do if not gather(t.obj) then return end end
    local function nearInteraction(o)
        local radius = config.ProtectInteractionRadius
        local half = o.Size * 0.5
        for _, p in ipairs(points) do
            local v = o.CFrame:PointToObjectSpace(p)
            local dx = math.max(math.abs(v.X) - half.X, 0)
            local dy = math.max(math.abs(v.Y) - half.Y, 0)
            local dz = math.max(math.abs(v.Z) - half.Z, 0)
            if dx*dx + dy*dy + dz*dz <= radius*radius then return true end
        end
        return false
    end
    local function hasProtectedAncestor(o, root)
        local a = o
        while a and a ~= root do
            if protected[a] or namedUseful(a.Name) or a:IsA("Tool") then return true end
            a = a.Parent
        end
        return false
    end
    local hiddenNow = 0
    local seen = {}
    for _, t in ipairs(targets) do
        local stack = {t.obj}
        while #stack > 0 do
            if not yieldIfNeeded() then return end
            local o = table.remove(stack)
            if o.Parent then
                local hide = false
                local cat = t.kind
                if o:IsA("BasePart") and not o:IsA("Terrain") and o.Anchored and
                    not o:IsA("Seat") and not o:IsA("VehicleSeat") and not o:IsA("SpawnLocation") and
                    not hasProtectedAncestor(o,t.obj) then
                    local n = o.Name
                    if cat == "city" then
                        if config.HideCityBuildings and (n:match("^B_") or n:match("^F_")) then hide = true
                        elseif config.HideCityProps and (n:match("^P_") or n:match("^T_")) then hide = true end
                    elseif cat == "tree" then hide = config.HideTrees
                    elseif cat == "cliff" then hide = config.HideDecorativeCliffs end
                    if o.Transparency >= 1 or (config.KeepVisibleCollision and o.CanCollide) or nearInteraction(o) then hide = false end
                    if hide then
                        change(o,"LocalTransparencyModifier",1,cat)
                        if o.LocalTransparencyModifier == 1 then
                            seen[o] = true
                            hiddenNow += 1
                            for _, child in ipairs(o:GetChildren()) do
                                if child:IsA("Decal") or child:IsA("Texture") then
                                    change(child,"Transparency",1,"textures")
                                    seen[child] = true
                                end
                            end
                        end
                    end
                elseif o:IsA("Light") and cat == "light" and config.DisableStreetLights and not hasProtectedAncestor(o,t.obj) then
                    change(o,"Enabled",false,"lights")
                    seen[o] = true
                end
                for _, c in ipairs(o:GetChildren()) do stack[#stack+1] = c end
            end
        end
    end
    if not valid() then return end
    for _, o in ipairs(L:GetChildren()) do
        if (o.Name == "CityBloom" and o:IsA("BloomEffect")) or (o.Name == "CitySunRays" and o:IsA("SunRaysEffect")) then
            change(o,"Enabled",false,"post")
            seen[o] = true
        end
    end
    -- If a new interaction was streamed in, restore newly protected geometry.
    for o in pairs(original) do
        if not seen[o] then restoreOne(o) end
        if not yieldIfNeeded() then return end
    end
    state.HiddenParts = hiddenNow
    print(("[Mog V2] Hidden map parts: %d | protected points: %d"):format(hiddenNow,#points))
end

local function schedule()
    dirty = true
    if running or not active or stopped then return end
    running = true
    local token = generation
    task.spawn(function()
        repeat
            dirty = false
            sweep(token)
            if dirty and active and token == generation then task.wait(1) end
        until not dirty or not active or stopped or token ~= generation
        running = false
        if dirty and active and not stopped then schedule() end
    end)
end
local function sample(token)
    local start = os.clock()
    local frames, total = 0, 0
    while os.clock()-start < 5 and not stopped and token == generation do
        total += RS.RenderStepped:Wait()
        frames += 1
    end
    if stopped or token ~= generation then return end
    local mem = 0
    pcall(function() mem = Stats:GetTotalMemoryUsageMb() end)
    return {fps=frames/math.max(total,0.001),memoryMB=mem}
end
function state.SetEnabled(on)
    if stopped then return end
    generation += 1
    active = on == true
    if active then schedule() else dirty=false; restore(); state.HiddenParts=0; print("[Mog V2] OFF") end
end
function state.Stop()
    if stopped then return end
    stopped=true; active=false; generation+=1; dirty=false
    for _, c in ipairs(connections) do c:Disconnect() end
    restore()
    if env.MogOptimizer == state then env.MogOptimizer=nil end
end
local function relevant(o)
    local a=o
    while a and a.Parent ~= W do a=a.Parent end
    return a and (a.Name == "USJP_City" or a.Name:match("^StreetTree_%d+$") or a.Name=="QuestWorld")
end
local delayed=false
local function refresh(o)
    if not active or stopped or delayed then return end
    if not (o:IsA("BasePart") or o:IsA("Model") or o:IsA("Folder") or isInteractive(o)) then return end
    if not relevant(o) then return end
    delayed=true
    task.delay(2,function()
        delayed=false
        if active and not stopped then schedule() end
    end)
end
connections[#connections+1]=W.DescendantAdded:Connect(refresh)
connections[#connections+1]=W.DescendantRemoving:Connect(refresh)
connections[#connections+1]=UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode==config.ToggleKey then state.SetEnabled(not active) end
end)
task.spawn(function()
    print("[Mog V2] Measuring original FPS. Stay still for 5 seconds.")
    local token=generation
    before=sample(token)
    if not before then return end
    state.SetEnabled(true)
    token=generation
    while running and not stopped and token==generation do task.wait(0.25) end
    if stopped or token~=generation then return end
    task.wait(2)
    after=sample(token)
    if not after then return end
    print(("[Mog V2] FPS %.1f -> %.1f | RAM %.0f -> %.0f MB | F8 toggle"):format(before.fps,after.fps,before.memoryMB,after.memoryMB))
    if type(writefile)=="function" then
        pcall(function() writefile("Mog_Optimizer_Test.json",Http:JSONEncode({version="2.0",before=before,after=after,hiddenParts=state.HiddenParts,changed=counts})) end)
    end
end)
