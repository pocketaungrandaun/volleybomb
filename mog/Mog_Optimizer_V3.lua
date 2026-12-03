-- Mog Optimizer V3 | Preserve map, characters and interactions
-- Experimental candidates from Performance Analyzer V2, not proven FPS gains.
local W = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
if game.PlaceId ~= 114734437066467 then warn("[Mog V3] Wrong place"); return end
local env = type(getgenv) == "function" and getgenv() or _G
for _, key in ipairs({"MogOptimizer","MogPerformanceAnalyzer"}) do
    local old = env[key]
    if type(old) == "table" and type(old.Stop) == "function" then pcall(old.Stop) end
end

local state = {}
env.MogOptimizer = state
local enabled, water, stopped = true, false, false
local saved = setmetatable({}, {__mode="k"})
local connections = {}
local pending = {}
local queued = setmetatable({}, {__mode="k"})
local worker = false
local epoch = 0
local function change(o,p,v,group)
    if stopped or not enabled then return end
    local ok, old = pcall(function() return o[p] end)
    if not ok or old == v then return end
    local success = pcall(function() o[p] = v end)
    if not success then return end
    local s = saved[o]
    if not s then s = {}; saved[o] = s end
    if not s[p] then s[p] = {old=old, applied=v, group=group} end
end
local function restore(group)
    for o,s in pairs(saved) do
        for p,r in pairs(s) do
            if group == nil or r.group == group then
                local ok = pcall(function()
                    if o[p] == r.applied then o[p] = r.old end
                end)
                if ok or o.Parent == nil then s[p] = nil end
            end
        end
        if next(s) == nil then saved[o] = nil end
    end
end
local function isCity(o)
    local city = W:FindFirstChild("USJP_City")
    if city and o:IsDescendantOf(city) then return true end
    local a=o
    while a and a.Parent ~= W do a=a.Parent end
    return a and a.Name:match("^StreetTree_%d+$") ~= nil
end
local function inspect(o)
    if stopped or not enabled or not o.Parent then return end
    if o:IsA("BasePart") and o.Anchored and o.Reflectance > 0 and isCity(o) then
        change(o,"Reflectance",0,"reflection")
    end
end
local function enqueue(o)
    if not enabled or stopped or queued[o] then return end
    queued[o]=true
    pending[#pending+1]=o
    if worker then return end
    worker=true
    task.defer(function()
        while enabled and not stopped and #pending>0 do
            local limit=os.clock()+0.002
            repeat
                local x=table.remove(pending)
                if x then queued[x]=nil; pcall(inspect,x) end
            until #pending==0 or os.clock()>=limit
            if #pending>0 then task.wait() end
        end
        worker=false
    end)
end
local function applyWater()
    if not enabled or not water then restore("water"); return end
    local t=W:FindFirstChildOfClass("Terrain")
    if t then
        change(t,"WaterReflectance",0,"water")
        change(t,"WaterWaveSize",0,"water")
        change(t,"WaterWaveSpeed",0,"water")
        -- Keep terrain decoration and water visibility; prioritize appearance.
    end
end
local function scan()
    epoch+=1
    local token=epoch
    task.spawn(function()
        local stack={}
        local city=W:FindFirstChild("USJP_City")
        if city then stack[#stack+1]=city end
        for _,o in ipairs(W:GetChildren()) do
            if o.Name:match("^StreetTree_%d+$") then stack[#stack+1]=o end
        end
        local limit=os.clock()+0.002
        while #stack>0 and enabled and not stopped and token==epoch do
            local o=table.remove(stack)
            if o.Parent then
                pcall(inspect,o)
                for _,child in ipairs(o:GetChildren()) do stack[#stack+1]=child end
            end
            if os.clock()>=limit then task.wait();limit=os.clock()+0.002 end
        end
        if enabled and not stopped and token==epoch then
            local count=0
            for _,s in pairs(saved) do if s.Reflectance then count+=1 end end
            print(("[Mog V3] %d reflective parts adjusted. F8 toggle, F6 water."):format(count))
        end
    end)
end
function state.SetEnabled(on)
    if stopped then return end
    enabled=on==true
    if enabled then scan();applyWater()
    else
        epoch+=1
        table.clear(pending);table.clear(queued)
        restore()
        print("[Mog V3] OFF - visual settings restored where possible.")
    end
end
function state.SetWater(on)
    if stopped then return end
    water=on==true
    applyWater()
    print("[Mog V3] Water simplification: "..tostring(water and enabled))
end
function state.Stop()
    if stopped then return end
    state.SetEnabled(false)
    stopped=true
    for _,c in ipairs(connections) do c:Disconnect() end
    if env.MogOptimizer==state then env.MogOptimizer=nil end
end
connections[#connections+1]=W.DescendantAdded:Connect(function(o)
    if enabled and o:IsA("BasePart") and o.Anchored and isCity(o) then enqueue(o) end
end)
connections[#connections+1]=UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.KeyCode==Enum.KeyCode.F8 then state.SetEnabled(not enabled)
    elseif input.KeyCode==Enum.KeyCode.F6 then state.SetWater(not water) end
end)
state.SetEnabled(true)
