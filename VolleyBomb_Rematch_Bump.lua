-- VolleyBomb Mini Tools v1.0
-- Script independente; nao altera o VolleyBombLanding.lua.
-- F7 abre/fecha o menu. X desliga tudo.

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local CoreGui=game:GetService("CoreGui")
local VIM=game:GetService("VirtualInputManager")
local localPlayer=Players.LocalPlayer
local playerGui=localPlayer:WaitForChild("PlayerGui")
local env=(type(getgenv)=="function" and getgenv()) or _G

if type(env.VolleyBombMiniTools)=="table" and type(env.VolleyBombMiniTools.Stop)=="function" then
    pcall(env.VolleyBombMiniTools.Stop)
end

local closed=false
local autoRematch=false
local bumpSpam=false
local links={}
local lastRematchClick=-math.huge
local bumpErrorShown=false
local main,screen
local refreshButtons
local function connect(signal,callback)
    local link=signal:Connect(callback)
    links[#links+1]=link
    return link
end
local function new(class,properties,parent)
    local inst=Instance.new(class)
    for k,v in pairs(properties or {}) do inst[k]=v end
    if parent then inst.Parent=parent end
    return inst
end
local function rounded(obj,radius)
    new("UICorner",{CornerRadius=UDim.new(0,radius or 8)},obj)
end
local function text(parent,value,size,color,position,dimensions,bold)
    return new("TextLabel",{
        BackgroundTransparency=1,BorderSizePixel=0,Text=value,
        Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextSize=size,TextColor3=color,
        Position=position,Size=dimensions,
        TextXAlignment=Enum.TextXAlignment.Left
    },parent)
end
local function hitButton(parent,value,position,dimensions)
    local btn=new("TextButton",{
        BackgroundColor3=Color3.fromRGB(35,39,48),BorderSizePixel=0,
        AutoButtonColor=false,Text=value,
        Font=Enum.Font.GothamSemibold,TextSize=12,
        TextColor3=Color3.fromRGB(226,231,239),
        Position=position,Size=dimensions
    },parent)
    rounded(btn,7)
    return btn
end
local function stop()
    if closed then return end
    closed=true
    autoRematch=false
    bumpSpam=false
    for _,c in ipairs(links) do pcall(function() c:Disconnect() end) end
    table.clear(links)
    if screen then screen:Destroy() end
    if env.VolleyBombMiniTools and env.VolleyBombMiniTools.Stop==stop then
        env.VolleyBombMiniTools=nil
    end
end
env.VolleyBombMiniTools={Stop=stop,Version="1.0"}

screen=new("ScreenGui",{
    Name="VolleyBombMiniTools",ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
    DisplayOrder=800,IgnoreGuiInset=true
})
local ok=pcall(function() screen.Parent=(type(gethui)=="function" and gethui()) or CoreGui end)
if not ok or not screen.Parent then screen.Parent=playerGui end

local white=Color3.fromRGB(235,238,243)
local muted=Color3.fromRGB(142,150,164)
local on=Color3.fromRGB(55,185,132)
local off=Color3.fromRGB(62,69,81)

main=new("Frame",{
    Name="Menu",Size=UDim2.fromOffset(290,216),
    Position=UDim2.fromOffset(28,135),
    BackgroundColor3=Color3.fromRGB(18,21,29),
    BorderSizePixel=0,Active=true
},screen)
rounded(main,11)
new("UIStroke",{Color=Color3.fromRGB(55,62,74),Thickness=1,Transparency=0.25},main)

local header=new("Frame",{
    BackgroundTransparency=1,Size=UDim2.new(1,0,0,42),
    Active=true
},main)
text(header,"VOLLEYBOMB  |  MINI TOOLS",12,white,
    UDim2.fromOffset(14,11),UDim2.fromOffset(238,23),true)
local close=hitButton(header,"X",UDim2.new(1,-35,0,7),UDim2.fromOffset(27,27))
connect(close.Activated,stop)

local line=new("Frame",{
    Position=UDim2.fromOffset(12,42),Size=UDim2.new(1,-24,0,1),
    BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(53,58,71)
},main)

text(main,"Auto Rematch (ranked)",13,white,
    UDim2.fromOffset(14,59),UDim2.fromOffset(197,24),true)
text(main,"Busca o botao de revanche no fim",10,muted,
    UDim2.fromOffset(14,81),UDim2.fromOffset(195,20),false)
local rematchButton=hitButton(main,"OFF",
    UDim2.new(1,-81,0,61),UDim2.fromOffset(65,32))

text(main,"Bump Spam",13,white,
    UDim2.fromOffset(14,114),UDim2.fromOffset(190,24),true)
text(main,"Clique esquerdo repetido na partida",10,muted,
    UDim2.fromOffset(14,136),UDim2.fromOffset(205,20),false)
local bumpButton=hitButton(main,"OFF",
    UDim2.new(1,-81,0,116),UDim2.fromOffset(65,32))

local status=text(main,"Pronto. Ative uma funcao.",10,muted,
    UDim2.fromOffset(14,174),UDim2.fromOffset(261,18),false)
text(main,"F7 = ocultar/mostrar  |  X = encerrar",10,muted,
    UDim2.fromOffset(14,195),UDim2.fromOffset(266,16),false)

local function setStatus(message)
    if not closed and status and status.Parent then status.Text=message end
end
refreshButtons=function()
    rematchButton.Text=autoRematch and "ON" or "OFF"
    bumpButton.Text=bumpSpam and "ON" or "OFF"
    rematchButton.BackgroundColor3=autoRematch and on or off
    bumpButton.BackgroundColor3=bumpSpam and on or off
end
connect(rematchButton.Activated,function()
    autoRematch=not autoRematch
    lastRematchClick=-math.huge
    refreshButtons()
    setStatus(autoRematch and "Rematch: aguardando botao..." or "Auto Rematch desativado.")
end)
connect(bumpButton.Activated,function()
    bumpSpam=not bumpSpam
    bumpErrorShown=false
    refreshButtons()
    setStatus(bumpSpam and "Bump Spam ativado." or "Bump Spam desativado.")
end)
refreshButtons()

-- Arrasta pelo titulo; nao arrasta ao clicar nos botoes.
local dragging=false
local offset=Vector2.zero
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1
        or input.UserInputType==Enum.UserInputType.Touch then
        local p=input.Position
        local corner=main.AbsolutePosition
        if p.X>=close.AbsolutePosition.X and p.Y<=close.AbsolutePosition.Y+close.AbsoluteSize.Y then return end
        dragging=true
        offset=Vector2.new(p.X-corner.X,p.Y-corner.Y)
    end
end)
connect(UIS.InputChanged,function(input)
    if not dragging then return end
    if input.UserInputType~=Enum.UserInputType.MouseMovement
        and input.UserInputType~=Enum.UserInputType.Touch then return end
    local p=input.Position
    main.Position=UDim2.fromOffset(
        math.max(0,math.floor(p.X-offset.X)),
        math.max(0,math.floor(p.Y-offset.Y)))
end)
connect(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1
        or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)
connect(UIS.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.F7 and not closed then
        main.Visible=not main.Visible
    end
end)

-- Bump e clique esquerdo segundo os controles oficiais do jogo.
local function sendClick(x,y)
    local px,py=math.floor(x),math.floor(y)
    local sent=pcall(function()
        VIM:SendMouseButtonEvent(px,py,0,true,game,0)
        task.wait(0.025)
        VIM:SendMouseButtonEvent(px,py,0,false,game,0)
    end)
    return sent
end
local function bump()
    local camera=workspace.CurrentCamera
    local viewport=camera and camera.ViewportSize
    if not viewport then return false end
    -- Centro da tela: evita clicar nos controles do mini-menu.
    if sendClick(viewport.X/2,viewport.Y/2) then return true end
    if type(mouse1click)=="function" then
        return pcall(mouse1click)
    end
    if type(mouse1press)=="function" and type(mouse1release)=="function" then
        return pcall(function()
            mouse1press()
            task.wait(0.025)
            mouse1release()
        end)
    end
    return false
end

-- O rematch so clica em botoes de REVANCHE/JOGAR NOVAMENTE.
-- Nao inventa RemoteEvents e nao aperta Play ou Ranked no lobby.
local function normalized(value)
    return string.lower(tostring(value or "")):gsub("[%s%p_]","")
end
local function isRematchText(value)
    local s=normalized(value)
    return s:find("rematch",1,true)~=nil
        or s:find("revanche",1,true)~=nil
        or s:find("playagain",1,true)~=nil
        or s:find("jogarnovamente",1,true)~=nil
        or s:find("jogardenovo",1,true)~=nil
        or s:find("requeue",1,true)~=nil
        or s:find("queueagain",1,true)~=nil
end
local function visible(item)
    if item.AbsoluteSize.X<8 or item.AbsoluteSize.Y<8 then return false end
    local node=item
    while node and node~=playerGui do
        if node:IsA("GuiObject") and not node.Visible then return false end
        if node:IsA("ScreenGui") and not node.Enabled then return false end
        node=node.Parent
    end
    return item.Parent~=nil
end
local function isRematchButton(b)
    if isRematchText(b.Name) then return true end
    if b:IsA("TextButton") and isRematchText(b.Text) then return true end
    for _,child in ipairs(b:GetChildren()) do
        if child:IsA("TextLabel") and isRematchText(child.Text) then
            return true
        end
    end
    return false
end
local function findRematchButton()
    for _,descendant in ipairs(playerGui:GetDescendants()) do
        if descendant:IsA("GuiButton") and descendant.Active
            and visible(descendant) and isRematchButton(descendant) then
            return descendant
        end
    end
    return nil
end

task.spawn(function()
    while not closed do
        if bumpSpam and not UIS:GetFocusedTextBox() then
            if not bump() and not bumpErrorShown then
                bumpErrorShown=true
                bumpSpam=false
                refreshButtons()
                setStatus("Bump: executor nao permite clique.")
            end
        end
        task.wait(0.14) -- ~7 cliques por segundo; sem usar RenderStepped
    end
end)

task.spawn(function()
    while not closed do
        if autoRematch and os.clock()-lastRematchClick>=6 then
            local button=findRematchButton()
            if button then
                lastRematchClick=os.clock()
                local p=button.AbsolutePosition
                local size=button.AbsoluteSize
                local sent=sendClick(p.X+size.X/2,p.Y+size.Y/2)
                if not sent and type(firesignal)=="function" then
                    sent=pcall(function() firesignal(button.MouseButton1Click) end)
                end
                setStatus(sent and "Rematch: clique enviado."
                    or "Rematch encontrado; clique indisponivel.")
            end
        end
        task.wait(0.8) -- nao varre a interface a cada frame
    end
end)

print("[VolleyBomb Mini Tools] Menu independente carregado. F7: mostrar/ocultar.")
