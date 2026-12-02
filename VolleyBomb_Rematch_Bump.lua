-- VolleyBomb Mini Tools v1.3
-- Script separado, sem VirtualInputManager, CoreGui ou remotes.
-- F7 mostra/esconde. X encerra.

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local env=(type(getgenv)=="function" and getgenv()) or _G

if type(env.VolleyBombMiniTools)=="table"
    and type(env.VolleyBombMiniTools.Stop)=="function" then
    pcall(env.VolleyBombMiniTools.Stop)
end

local closed=false
local rematchOn=false
local bumpOn=false
local links={}
local attemptedButton=nil
local rematchAttempts=0
local nextRematchAttempt=0
local screen,main
local function connect(signal,callback)
    local link=signal:Connect(callback)
    links[#links+1]=link
    return link
end
local function make(class,props,parent)
    local obj=Instance.new(class)
    for key,value in pairs(props) do obj[key]=value end
    if parent then obj.Parent=parent end
    return obj
end
local function round(gui)
    make("UICorner",{CornerRadius=UDim.new(0,8)},gui)
end
local function label(parent,value,x,y,w,h,size,color)
    return make("TextLabel",{
        Text=value,TextColor3=color,
        BackgroundTransparency=1,
        Font=Enum.Font.Gotham,TextSize=size,
        TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h)
    },parent)
end
local function button(parent,value,x,y,w,h)
    local obj=make("TextButton",{
        Text=value,TextSize=12,Font=Enum.Font.GothamBold,
        TextColor3=Color3.fromRGB(245,246,250),
        BackgroundColor3=Color3.fromRGB(62,67,78),
        BorderSizePixel=0,AutoButtonColor=false,
        Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h)
    },parent)
    round(obj)
    return obj
end
local function stop()
    if closed then return end
    closed=true
    rematchOn=false
    bumpOn=false
    for _,link in ipairs(links) do
        pcall(function() link:Disconnect() end)
    end
    table.clear(links)
    if screen then screen:Destroy() end
    if type(env.VolleyBombMiniTools)=="table"
        and env.VolleyBombMiniTools.Stop==stop then
        env.VolleyBombMiniTools=nil
    end
end
env.VolleyBombMiniTools={Stop=stop,Version="1.3"}
local previous=playerGui:FindFirstChild("VolleyBombMiniTools")
if previous then previous:Destroy() end
screen=make("ScreenGui",{
    Name="VolleyBombMiniTools",
    ResetOnSpawn=false,IgnoreGuiInset=true,
    DisplayOrder=60
},playerGui)
main=make("Frame",{
    Size=UDim2.fromOffset(286,201),
    Position=UDim2.fromOffset(20,116),
    BackgroundColor3=Color3.fromRGB(19,22,28),
    BorderSizePixel=0,Active=true
},screen)
round(main)
make("UIStroke",{
    Color=Color3.fromRGB(63,69,80),Transparency=0.25
},main)
local white=Color3.fromRGB(233,237,246)
local gray=Color3.fromRGB(145,155,169)
local green=Color3.fromRGB(38,157,116)
local off=Color3.fromRGB(62,67,78)
label(main,"VOLLEYBOMB | MINI TOOLS",14,10,239,24,12,white)
local xButton=button(main,"X",250,7,28,28)
connect(xButton.Activated,stop)
label(main,"Auto Rematch",14,51,177,23,13,white)
label(main,"So no fim da partida",14,72,183,15,10,gray)
local rematchBtn=button(main,"OFF",211,51,61,30)
label(main,"Bump Spam",14,101,177,23,13,white)
label(main,"Apenas durante a partida",14,122,183,15,10,gray)
local bumpBtn=button(main,"OFF",211,101,61,30)
local status=label(main,"Desligado",14,148,260,17,11,gray)
label(main,"F7: mostrar/ocultar | X: encerrar",14,177,267,16,10,gray)
local function statusText(t)
    if not closed then status.Text=t end
end
local function refresh()
    rematchBtn.Text=rematchOn and "ON" or "OFF"
    bumpBtn.Text=bumpOn and "ON" or "OFF"
    rematchBtn.BackgroundColor3=rematchOn and green or off
    bumpBtn.BackgroundColor3=bumpOn and green or off
end
connect(rematchBtn.Activated,function()
    rematchOn=not rematchOn
    attemptedButton=nil
    rematchAttempts=0
    nextRematchAttempt=0
    refresh()
    statusText(rematchOn and "Rematch: aguardando resultado..." or "Rematch desligado")
end)
connect(bumpBtn.Activated,function()
    if not bumpOn and type(mouse1click)~="function" then
        bumpOn=false
        statusText("Bump: mouse1click indisponivel")
    else
        bumpOn=not bumpOn
        statusText(bumpOn and "Bump: ligado" or "Bump: desligado")
    end
    refresh()
end)
refresh()

local dragging=false
local dragStart,dragAt=nil,nil
connect(main.InputBegan,function(input)
    if input.UserInputType~=Enum.UserInputType.MouseButton1
        and input.UserInputType~=Enum.UserInputType.Touch then return end
    if input.Position.Y>main.AbsolutePosition.Y+43 then return end
    if input.Position.X>=xButton.AbsolutePosition.X then return end
    dragging=true
    dragStart=input.Position
    dragAt=main.Position
end)
connect(UIS.InputChanged,function(input)
    if not dragging or not dragStart then return end
    if input.UserInputType~=Enum.UserInputType.MouseMovement
        and input.UserInputType~=Enum.UserInputType.Touch then return end
    local delta=input.Position-dragStart
    main.Position=UDim2.new(
        dragAt.X.Scale,dragAt.X.Offset+delta.X,
        dragAt.Y.Scale,dragAt.Y.Offset+delta.Y
    )
end)
connect(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1
        or input.UserInputType==Enum.UserInputType.Touch then
        dragging=false
    end
end)
connect(UIS.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.F7 then
        main.Visible=not main.Visible
    end
end)

local function clean(s)
    return tostring(s or ""):lower():gsub("[%s%p_]","")
end
local function isNamed(value,expected)
    local result=clean(value)
    return result==expected or result==expected.."button"
end
local function visible(item)
    if not item.Parent or not item:IsA("GuiObject")
        or item.AbsoluteSize.X<6 or item.AbsoluteSize.Y<6 then
        return false
    end
    local node=item
    while node and node~=playerGui do
        if node:IsA("GuiObject") and not node.Visible then return false end
        if node:IsA("ScreenGui") and not node.Enabled then return false end
        node=node.Parent
    end
    return node==playerGui
end
local function textOfButton(btn)
    if btn:IsA("TextButton") and btn.Text~="" then
        local own=clean(btn.Text)
        if own=="rematch" or own=="backtomain" or own=="requeue" then
            return own
        end
    end
    for _,desc in ipairs(btn:GetDescendants()) do
        if (desc:IsA("TextLabel") or desc:IsA("TextButton"))
            and desc.Text~="" and visible(desc) then
            local value=clean(desc.Text)
            if value=="rematch" or value=="backtomain"
                or value=="requeue" then return value end
        end
    end
    return clean(btn.Name)
end
local function resultRematch()
    local rematch,back,requeue=nil,false,false
    -- Identifica os tres botoes mesmo se seus textos estiverem
    -- dentro de Frames ou Labels; nunca usa a posicao na tela.
    for _,desc in ipairs(playerGui:GetDescendants()) do
        if desc:IsA("GuiButton") and visible(desc) then
            local value=textOfButton(desc)
            if value=="rematch" or isNamed(desc.Name,"rematch") then
                rematch=desc
            elseif value=="backtomain" or isNamed(desc.Name,"backtomain") then
                back=true
            elseif value=="requeue" or isNamed(desc.Name,"requeue") then
                requeue=true
            end
        end
    end
    if rematch and back and requeue then return rematch end
    return nil
end
local function listenerCount(signal)
    if type(getconnections)~="function" then return nil end
    local ok,list=pcall(getconnections,signal)
    if not ok or type(list)~="table" then return nil end
    return #list
end
local function emit(signal)
    if type(firesignal)=="function" then
        local ok=pcall(firesignal,signal)
        if ok then return true,"firesignal" end
    end
    if type(getconnections)=="function" then
        local ok,list=pcall(getconnections,signal)
        if ok and type(list)=="table" then
            local sent=0
            for _,connection in ipairs(list) do
                if connection.Enabled~=false then
                    local fired=false
                    if type(connection.Fire)=="function" then
                        fired=pcall(function() connection:Fire() end)
                    elseif type(connection.Function)=="function" then
                        fired=pcall(connection.Function)
                    end
                    if fired then sent=sent+1 end
                end
            end
            if sent>0 then return true,"getconnections" end
        end
    end
    return false,nil
end
local function clickRematch(btn,secondary)
    local first=secondary and btn.MouseButton1Click or btn.Activated
    local other=secondary and btn.Activated or btn.MouseButton1Click
    local chosen=listenerCount(first)==0 and other or first
    local ok,method=emit(chosen)
    if not ok then
        return false,"Rematch: executor nao aciona o botao"
    end
    return true,"Rematch: tentativa "..(secondary and "2" or "1")
        .." ("..method..")"
end

task.spawn(function()
    while not closed do
        if rematchOn then
            local found=resultRematch()
            if not found then
                attemptedButton=nil
                rematchAttempts=0
                nextRematchAttempt=0
            else
                if attemptedButton~=found then
                    attemptedButton=found
                    rematchAttempts=0
                    nextRematchAttempt=0
                end
                if rematchAttempts<2 and os.clock()>=nextRematchAttempt then
                    rematchAttempts=rematchAttempts+1
                    nextRematchAttempt=os.clock()+4
                    local ok,msg=clickRematch(found,rematchAttempts==2)
                    statusText(msg)
                    if not ok then
                        -- Mantem ON mesmo se o executor nao suportar eventos.
                        rematchAttempts=2
                        warn("[VolleyBomb Mini Tools] "..msg)
                    end
                end
            end
        end
        task.wait(0.75)
    end
end)
task.spawn(function()
    while not closed do
        if bumpOn then
            local attr=player:GetAttribute("InRound")
            local matching=attr=="Main" or attr=="Practice"
            if matching and not resultRematch()
                and not UIS:GetFocusedTextBox() then
                -- Nunca clicar nas coordenadas do menu quando aberto.
                local m=UIS:GetMouseLocation()
                local p=main.AbsolutePosition
                local size=main.AbsoluteSize
                local overMenu=main.Visible and m.X>=p.X and m.X<=p.X+size.X
                    and m.Y>=p.Y and m.Y<=p.Y+size.Y
                if not overMenu then
                    local ok=pcall(mouse1click)
                    if not ok then
                        bumpOn=false
                        refresh()
                        statusText("Bump: clique nao permitido")
                    end
                end
            end
        end
        task.wait(0.18) -- ~5.5 cliques/s quando ativo e na partida
    end
end)
print("[VolleyBomb Mini Tools v1.3] Auto Rematch persistente; F7 abre/esconde.")
