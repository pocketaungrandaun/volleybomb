-- VolleyBomb Background Rematch v1.0
-- Apenas a opcao Rematch, sem mouse virtual ou remotes.
local P=game:GetService("Players")
local U=game:GetService("UserInputService")
local me=P.LocalPlayer
local pg=me:WaitForChild("PlayerGui")
local env=(type(getgenv)=="function" and getgenv()) or _G
local old=env.VolleyBombBackgroundRematch
if type(old)=="table" and type(old.Stop)=="function" then
    pcall(old.Stop)
end
local alive,on=true,true
local links={}
local screen,status,toggle
local lastButton=nil
local attempts=0
local lastAttempt=-math.huge

local function create(class,props,parent)
    local obj=Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function connect(signal,fn)
    links[#links+1]=signal:Connect(fn)
end
local function stop()
    if not alive then return end
    alive=false
    on=false
    for _,link in ipairs(links) do
        pcall(function() link:Disconnect() end)
    end
    if screen then screen:Destroy() end
    if env.VolleyBombBackgroundRematch
        and env.VolleyBombBackgroundRematch.Stop==stop then
        env.VolleyBombBackgroundRematch=nil
    end
end
env.VolleyBombBackgroundRematch={Stop=stop,Version="1.0"}

screen=create("ScreenGui",{Name="VBBackgroundRematch",
    ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=60},pg)
local frame=create("Frame",{Size=UDim2.fromOffset(260,132),
    Position=UDim2.fromOffset(24,110),Active=true,
    BackgroundColor3=Color3.fromRGB(23,26,35),
    BorderSizePixel=0},screen)
create("UICorner",{CornerRadius=UDim.new(0,10)},frame)
local function label(txt,x,y,w,h,sz)
    return create("TextLabel",{
        BackgroundTransparency=1,Text=txt,
        Font=Enum.Font.Gotham,
        TextSize=sz,TextColor3=Color3.fromRGB(234,236,245),
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        TextXAlignment=Enum.TextXAlignment.Left
    },frame)
end
local function btn(txt,x,y,w,h)
    local b=create("TextButton",{
        Text=txt,TextSize=12,Font=Enum.Font.GothamBold,
        TextColor3=Color3.new(1,1,1),
        BackgroundColor3=Color3.fromRGB(54,62,76),
        BorderSizePixel=0,AutoButtonColor=false,
        Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h)},frame)
    create("UICorner",{CornerRadius=UDim.new(0,6)},b)
    return b
end
label("VOLLEYBOMB | REMATCH",12,9,208,24,12)
local close=btn("X",228,7,26,26)
toggle=btn("ON",195,51,56,30)
label("Auto Rematch",12,52,178,24,13)
status=label("Aguardando tela de resultado...",12,92,237,28,10)
status.TextWrapped=true
toggle.BackgroundColor3=Color3.fromRGB(34,154,117)
connect(close.Activated,stop)
local function report(text)
    if status and status.Parent then status.Text=text end
    print("[VB Rematch] "..text)
end
connect(toggle.Activated,function()
    on=not on
    toggle.Text=on and "ON" or "OFF"
    toggle.BackgroundColor3=on and Color3.fromRGB(34,154,117)
        or Color3.fromRGB(54,62,76)
    lastButton=nil
    attempts=0
    lastAttempt=-math.huge
    report(on and "Aguardando resultado..." or "Desligado")
end)
connect(U.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.F7 and alive then
        frame.Visible=not frame.Visible
    end
end)

local function norm(value)
    return tostring(value or ""):lower():gsub("[%s%p_]","")
end
local function visible(obj)
    if not obj.Parent then return false end
    local p=obj
    while p and p~=pg do
        if p:IsA("GuiObject") and not p.Visible then return false end
        if p:IsA("ScreenGui") and not p.Enabled then return false end
        p=p.Parent
    end
    return p==pg
end
local function parentButton(obj)
    local current=obj
    while current and current~=pg do
        if current:IsA("GuiButton") then return current end
        current=current.Parent
    end
    return nil
end
local function findRematch()
    local candidate=nil
    local back,requeue=false,false
    for _,obj in ipairs(pg:GetDescendants()) do
        if visible(obj) then
            local value
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                value=norm(obj.Text)
            end
            if not value or value=="" then
                if obj:IsA("GuiButton") then value=norm(obj.Name) end
            end
            if value=="rematch" then
                local b=parentButton(obj)
                if b and visible(b) then candidate=b end
            elseif value=="backtomain" then
                back=true
            elseif value=="requeue" then
                requeue=true
            end
        end
    end
    -- Confirmar tela final: as tres alternativas devem estar visiveis.
    if candidate and back and requeue then return candidate end
end

-- Eventos locais do botao, sem simular mouse (funciona sem foco se
-- os callbacks do cliente forem acessiveis pelo executor).
local function fire(signal)
    local list
    if type(getconnections)=="function" then
        local ok,connections=pcall(getconnections,signal)
        if ok and type(connections)=="table" then list=connections end
    end
    if list and #list==0 then return false,"sem callback" end
    if type(firesignal)=="function" then
        local ok=pcall(firesignal,signal)
        if ok then return true,"firesignal" end
    end
    if list then
        local invoked=0
        for _,conn in ipairs(list) do
            if conn.Enabled~=false then
                local ok=false
                if type(conn.Fire)=="function" then
                    ok=pcall(function() conn:Fire() end)
                elseif type(conn.Function)=="function" then
                    ok=pcall(conn.Function)
                end
                if ok then invoked=invoked+1 end
            end
        end
        if invoked>0 then return true,"connection" end
    end
    return false,"executor sem suporte"
end
local function attemptRematch(btn,second)
    local a=second and btn.MouseButton1Click or btn.Activated
    local b=second and btn.Activated or btn.MouseButton1Click
    local ok,why=fire(a)
    if not ok then
        ok,why=fire(b)
    end
    return ok,why
end

task.spawn(function()
    while alive do
        if on then
            local found=findRematch()
            if found~=lastButton then
                lastButton=found
                attempts=0
                lastAttempt=-math.huge
                if not found then report("Aguardando tela de resultado...") end
            end
            if found and attempts<2 and os.clock()-lastAttempt>5 then
                attempts=attempts+1
                lastAttempt=os.clock()
                local success,method=attemptRematch(found,attempts==2)
                report(success and
                    ("Sinal Rematch enviado ("..method.."); nao confirmado")
                    or ("Rematch detectado, mas nao ativado: "..method))
                if not success and method=="executor sem suporte" then
                    attempts=2
                end
            end
        end
        task.wait(0.8)
    end
end)
print("[VB Background Rematch v1.0] ON. F7 menu / X desligar.")
