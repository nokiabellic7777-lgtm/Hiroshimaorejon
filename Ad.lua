-- ═══════════════════════════════════════════════════════════════
--  AD HUB V.47 — JOYSTICK + FLY CAR + OPTIMIZED
-- ═══════════════════════════════════════════════════════════════

local S={}
for _,n in ipairs{"TweenService","UserInputService","RunService","Players","Lighting","Workspace","VirtualUser","Stats","VirtualInputManager"}do
    pcall(function()S[n]=game:GetService(n)end)
end
local T,U,R=S.TweenService,S.UserInputService,S.RunService
local P,L,W=S.Players,S.Lighting,S.Workspace
local VU=S.VirtualUser
local LP=P.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")
pcall(function()U.MouseIconEnabled=false end)

-- ═══ CONFIG ═══
local C={
    ESP=false,ESPName=true,ESPHealth=true,ESPDist=true,ESPChams=true,ESPDistColor=true,ESPTeamCheck=false,
    Aim=false,AimActive=false,AimHasTarget=false,Sticky=true,Smooth=0.15,FOV=120,Part="Head",Pred=true,
    AlwaysOn=true,Key=Enum.KeyCode.E,Hold=true,AimMaxDist=500,AimTeam=true,
    HB=false,Sz=4,Vis=true,All=true,NPC=false,
    Fly=false,FlySpd=60,Spd=false,SpdVal=40,Car=false,CarSpd=60,
    TPKey=Enum.KeyCode.T,TPDist=3,
    NoRec=false,IJ=false,AV=false,AF=false,AR=false,AutoF=false,AutoS=false,ASD=0.08,
    Noclip=false,Pickup=false,PR=20,AFK=true,FB=false,
}

local CT={
    BG=Color3.fromRGB(14,14,18),Card=Color3.fromRGB(28,28,38),
    Tx=Color3.fromRGB(245,245,250),Sb=Color3.fromRGB(140,140,160),
    A=Color3.fromRGB(130,110,250),G=Color3.fromRGB(110,200,100),
    Rd=Color3.fromRGB(230,90,90),Gd=Color3.fromRGB(230,180,90),
    Bl=Color3.fromRGB(100,160,240),Ln=Color3.fromRGB(45,45,60),
}

-- ═══ STATE ═══
IGNORE_LIST={}
EB={} -- ESP data per player
HBc={} HBo={} -- Hitbox connections & originals
AF={E=false,P=true,C=true,T=true,Co=true,R=25,D=0.3,La=0}
lastT,lastTT,lastTS=nil,0,math.huge
LOCK=3.0
mM=0 manT,manTE=nil,0
lastAT,lastAT2=0,nil
posH={}
flyV,flyG=nil,nil
spMode="ws"
emoteT=nil
fireW=nil
LP_Char=nil LP_HRP=nil

-- ═══ NOTIFY ═══
local NG=Instance.new("ScreenGui",PG)
NG.ResetOnSpawn=false NG.DisplayOrder=1000 NG.IgnoreGuiInset=true
local NH=Instance.new("Frame",NG)
NH.Size=UDim2.new(0,220,1,0) NH.Position=UDim2.new(1,-230,0,0) NH.BackgroundTransparency=1
local NL=Instance.new("UIListLayout",NH)
NL.VerticalAlignment=Enum.VerticalAlignment.Bottom NL.Padding=UDim.new(0,3)

local function N(t,d)
    if not t then return end
    local f=Instance.new("Frame",NH)
    f.Size=UDim2.new(1,0,0,30) f.BackgroundColor3=CT.Card f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
    local l=Instance.new("TextLabel",f)
    l.Size=UDim2.fromScale(1,1) l.BackgroundTransparency=1
    l.Text=tostring(t)..(d and (": "..tostring(d)) or "")
    l.TextColor3=CT.Tx l.Font=Enum.Font.GothamBold l.TextSize=9
    task.delay(2.5,function() pcall(function() f:Destroy() end) end)
end

-- ═══ JOYSTICK (para Fly + FlyCar) ═══
local JS={vec=Vector2.zero,drag=false,ctr=Vector2.zero,R=40}
local JG=Instance.new("ScreenGui",PG)
JG.ResetOnSpawn=false JG.DisplayOrder=997 JG.IgnoreGuiInset=true

local JF=Instance.new("Frame",JG)
JF.Size=UDim2.new(0,120,0,120) JF.Position=UDim2.new(0,20,1,-140)
JF.BackgroundColor3=CT.Card JF.BackgroundTransparency=0.4 JF.BorderSizePixel=0
JF.Visible=false
Instance.new("UICorner",JF).CornerRadius=UDim.new(1,0)
Instance.new("UIStroke",JF).Color=CT.A

local JK=Instance.new("Frame",JF)
JK.Size=UDim2.new(0,50,0,50) JK.Position=UDim2.new(0.5,-25,0.5,-25)
JK.BackgroundColor3=CT.A JK.BackgroundTransparency=0.15 JK.BorderSizePixel=0
Instance.new("UICorner",JK).CornerRadius=UDim.new(1,0)

local function jsKnob(dx,dy) JK.Position=UDim2.new(0.5,-25+dx,0.5,-25+dy) end

JF.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        JS.drag=true
        JS.ctr=JF.AbsolutePosition+(JF.AbsoluteSize/2)
    end
end)
U.InputEnded:Connect(function(i)
    if JS.drag and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then
        JS.drag=false JS.vec=Vector2.zero jsKnob(0,0)
    end
end)
U.InputChanged:Connect(function(i)
    if not JS.drag then return end
    if i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseMovement then return end
    local pos=Vector2.new(i.Position.X,i.Position.Y)
    local d=pos-JS.ctr
    if d.Magnitude>JS.R then d=d.Unit*JS.R end
    JS.vec=d/JS.R
    jsKnob(d.X,d.Y)
end)

-- ═══ GUI ═══
local G=Instance.new("ScreenGui",PG)
G.ResetOnSpawn=false G.DisplayOrder=999 G.IgnoreGuiInset=true

local M=Instance.new("Frame",G)
M.Size=UDim2.new(0,420,0,340) M.Position=UDim2.new(0.5,-210,0.5,-170)
M.BackgroundColor3=CT.BG M.BorderSizePixel=0 M.ClipsDescendants=true
Instance.new("UICorner",M).CornerRadius=UDim.new(0,12)
Instance.new("UIStroke",M).Color=CT.A

local dr,ds,sp=false,nil,nil
M.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        dr=true ds=i.Position sp=M.Position
    end
end)
U.InputChanged:Connect(function(i)
    if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        local d=i.Position-ds
        M.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
    end
end)
U.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end
end)

local side=Instance.new("Frame",M)
side.Size=UDim2.new(0,90,1,0) side.BackgroundColor3=CT.Card side.BorderSizePixel=0
Instance.new("UICorner",side).CornerRadius=UDim.new(0,12)

local content=Instance.new("Frame",M)
content.Size=UDim2.new(1,-100,1,-40) content.Position=UDim2.new(0,96,0,34)
content.BackgroundTransparency=1

local logo=Instance.new("TextLabel",side)
logo.Text="AD HUB V47" logo.Size=UDim2.new(1,0,0,30)
logo.BackgroundTransparency=1 logo.TextColor3=CT.A logo.Font=Enum.Font.GothamBold logo.TextSize=10

local close=Instance.new("TextButton",M)
close.Size=UDim2.new(0,20,0,20) close.Position=UDim2.new(1,-26,0,6)
close.BackgroundColor3=CT.Rd close.Text="×" close.TextColor3=Color3.new(1,1,1)
close.Font=Enum.Font.GothamBold close.TextSize=14 close.BorderSizePixel=0 close.AutoButtonColor=false
Instance.new("UICorner",close).CornerRadius=UDim.new(0,5)

-- ═══ PAGES/TABS ═══
local TABS={} local PAGES={}

local function mkPage(n)
    local p=Instance.new("ScrollingFrame",content)
    p.Size=UDim2.fromScale(1,1) p.BackgroundTransparency=1 p.Visible=false
    p.ScrollBarThickness=4 p.AutomaticCanvasSize=Enum.AutomaticSize.Y
    local ll=Instance.new("UIListLayout",p) ll.Padding=UDim.new(0,3)
    local pd=Instance.new("UIPadding",p) pd.PaddingTop=UDim.new(0,4) pd.PaddingBottom=UDim.new(0,40)
    pd.PaddingLeft=UDim.new(0,4) pd.PaddingRight=UDim.new(0,4)
    PAGES[n]=p return p
end

local function mkTab(n,txt,ord)
    local b=Instance.new("TextButton",side)
    b.Size=UDim2.new(0.9,0,0,20) b.Position=UDim2.new(0.05,0,0,30+(ord-1)*22)
    b.BackgroundTransparency=1 b.Text=txt b.Font=Enum.Font.GothamBold
    b.TextColor3=CT.Sb b.TextSize=9 b.AutoButtonColor=false
    TABS[n]=b
    b.MouseButton1Click:Connect(function()
        for _,pg in pairs(PAGES) do pg.Visible=false end
        PAGES[n].Visible=true
        for k,bt in pairs(TABS) do bt.TextColor3=(k==n)and CT.A or CT.Sb end
    end)
end

-- ═══ WIDGETS ═══
local function mkBase(p,h)
    local c=Instance.new("Frame",p)
    c.Size=UDim2.new(1,0,0,h) c.BackgroundColor3=CT.Card c.BorderSizePixel=0
    Instance.new("UICorner",c).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",c).Color=CT.Ln
    return c
end

local function mkT(p,ttl,cb,init)
    local c=mkBase(p,32)
    local l=Instance.new("TextLabel",c)
    l.Size=UDim2.new(1,-40,1,0) l.Position=UDim2.new(0,8,0,0)
    l.BackgroundTransparency=1 l.Text=ttl l.TextColor3=CT.Tx
    l.Font=Enum.Font.GothamBold l.TextSize=9 l.TextXAlignment=Enum.TextXAlignment.Left
    local pl=Instance.new("Frame",c)
    pl.Size=UDim2.new(0,30,0,14) pl.Position=UDim2.new(1,-38,0.5,-7)
    pl.BackgroundColor3=CT.BG pl.BorderSizePixel=0
    Instance.new("UICorner",pl).CornerRadius=UDim.new(1,0)
    local k=Instance.new("Frame",pl)
    k.Size=UDim2.new(0,10,0,10) k.Position=UDim2.new(0,2,0.5,-5)
    k.BackgroundColor3=CT.Sb k.BorderSizePixel=0
    Instance.new("UICorner",k).CornerRadius=UDim.new(1,0)
    local act=init==true
    if act then
        k.Position=UDim2.new(1,-12,0.5,-5) k.BackgroundColor3=CT.A
        pl.BackgroundColor3=CT.A:Lerp(CT.BG,0.7)
    end
    local b=Instance.new("TextButton",pl)
    b.Size=UDim2.fromScale(1,1) b.BackgroundTransparency=1 b.Text=""
    b.MouseButton1Click:Connect(function()
        act=not act
        if act then
            T:Create(k,TweenInfo.new(0.15),{Position=UDim2.new(1,-12,0.5,-5),BackgroundColor3=CT.A}):Play()
            T:Create(pl,TweenInfo.new(0.15),{BackgroundColor3=CT.A:Lerp(CT.BG,0.7)}):Play()
        else
            T:Create(k,TweenInfo.new(0.15),{Position=UDim2.new(0,2,0.5,-5),BackgroundColor3=CT.Sb}):Play()
            T:Create(pl,TweenInfo.new(0.15),{BackgroundColor3=CT.BG}):Play()
        end
        if cb then cb(act) end
    end)
    return c
end

local function mkB(p,txt,cb)
    local b=Instance.new("TextButton",p)
    b.Size=UDim2.new(1,0,0,26) b.BackgroundColor3=CT.Card
    b.Text=txt b.TextColor3=CT.A b.Font=Enum.Font.GothamBold b.TextSize=9
    b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",b).Color=CT.A
    b.MouseButton1Click:Connect(function() if cb then cb() end end)
    return b
end

local function mkS(p,ttl,mn,mx,init,cb)
    local c=mkBase(p,32)
    local l=Instance.new("TextLabel",c)
    l.Size=UDim2.new(1,-20,0,10) l.Position=UDim2.new(0,8,0,3)
    l.BackgroundTransparency=1 l.Text=ttl..": "..string.format("%.2f",init)
    l.TextColor3=CT.A l.Font=Enum.Font.GothamBold l.TextSize=8 l.TextXAlignment=Enum.TextXAlignment.Left
    local bar=Instance.new("Frame",c)
    bar.Size=UDim2.new(1,-16,0,4) bar.Position=UDim2.new(0,8,0,22)
    bar.BackgroundColor3=CT.BG bar.BorderSizePixel=0
    Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
    local fill=Instance.new("Frame",bar)
    fill.Size=UDim2.new((init-mn)/(mx-mn),0,1,0) fill.BackgroundColor3=CT.A fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local btn=Instance.new("TextButton",bar)
    btn.Size=UDim2.fromScale(1,1) btn.BackgroundTransparency=1 btn.Text=""
    local dg=false
    local function upd(i)
        if bar.AbsoluteSize.X <= 0 then return end
        local pp=math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        fill.Size=UDim2.new(pp,0,1,0)
        local v=mn+pp*(mx-mn)
        l.Text=ttl..": "..string.format("%.2f",v)
        if cb then cb(v) end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") or i.UserInputType==Enum.UserInputType.Touch then
            dg=true upd(i)
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") or i.UserInputType==Enum.UserInputType.Touch then dg=false end
    end)
    U.InputChanged:Connect(function(i) if dg then upd(i) end end)
    return c
end

local function mkSec(p,ttl,cl)
    local wr=Instance.new("Frame",p)
    wr.Size=UDim2.new(1,0,0,0) wr.BackgroundTransparency=1
    wr.AutomaticSize=Enum.AutomaticSize.Y
    local wl=Instance.new("UIListLayout",wr) wl.Padding=UDim.new(0,2)
    local hd=Instance.new("TextButton",wr)
    hd.Size=UDim2.new(1,0,0,22) hd.BackgroundColor3=CT.Card hd.BorderSizePixel=0 hd.Text="" hd.AutoButtonColor=false
    Instance.new("UICorner",hd).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",hd).Color=cl or CT.A
    local l=Instance.new("TextLabel",hd)
    l.Size=UDim2.fromScale(1,1) l.BackgroundTransparency=1 l.Text=ttl
    l.TextColor3=cl or CT.A l.Font=Enum.Font.GothamBold l.TextSize=9
    local bd=Instance.new("Frame",wr)
    bd.Size=UDim2.new(1,0,0,0) bd.BackgroundTransparency=1
    bd.AutomaticSize=Enum.AutomaticSize.Y bd.Visible=true
    local bl=Instance.new("UIListLayout",bd) bl.Padding=UDim.new(0,2)
    local open=true
    hd.MouseButton1Click:Connect(function() open=not open bd.Visible=open end)
    return bd
end

-- ═══ PAGES ═══
local pESP=mkPage("esp") local pCmb=mkPage("cmb") local pHB=mkPage("hb") local pMov=mkPage("mov") local pMsc=mkPage("msc")
mkTab("esp","🌲 ESP",1) mkTab("cmb","⚔️ COMBATE",2) mkTab("hb","⬛ HITBOX",3)
mkTab("mov","🏃 MOV",4) mkTab("msc","⚙️ MISC",5)
pESP.Visible=true TABS.esp.TextColor3=CT.A

-- ═══ ESP SYSTEM ═══
local function isEnemy(pl)
    if not pl or pl==LP then return false end
    if IGNORE_LIST[pl] then return false end
    if not C.AimTeam then return true end
    local mt=LP.Team if not mt then return true end
    return pl.Team~=mt
end

local function clearESP(pl)
    if EB[pl] then
        pcall(function()
            if EB[pl].h then EB[pl].h:Destroy() end
            if EB[pl].b then EB[pl].b:Destroy() end
        end)
        EB[pl]=nil
    end
end

local function applyESP(pl)
    if not pl or pl==LP then return false end
    if not C.ESP then return false end
    if IGNORE_LIST[pl] then return false end
    local ch=pl.Character
    if not ch then return false end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end
    if EB[pl] then
        local e=EB[pl]
        if (e.h and e.h.Parent==ch) or (e.b and e.b.Parent==hrp) then return true end
    end
    clearESP(pl)
    local e={}
    if C.ESPChams then
        local hl=Instance.new("Highlight",ch)
        hl.FillColor=CT.Rd hl.OutlineColor=CT.Rd
        hl.FillTransparency=0.55 hl.OutlineTransparency=0
        hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        e.h=hl
    end
    if C.ESPName or C.ESPHealth or C.ESPDist then
        local bb=Instance.new("BillboardGui",hrp)
        bb.Size=UDim2.new(0,150,0,40) bb.StudsOffset=Vector3.new(0,3.5,0)
        bb.AlwaysOnTop=true bb.MaxDistance=500
        local lbl=Instance.new("TextLabel",bb)
        lbl.Size=UDim2.fromScale(1,1) lbl.BackgroundTransparency=1
        lbl.TextColor3=CT.Rd lbl.Font=Enum.Font.GothamBold lbl.TextSize=9
        lbl.TextStrokeTransparency=0 lbl.TextYAlignment=Enum.TextYAlignment.Top
        e.b=bb e.l=lbl
    end
    EB[pl]=e
    return true
end

local function refreshESP()
    local keys={}
    for pl in pairs(EB) do table.insert(keys,pl) end
    for _,pl in ipairs(keys) do clearESP(pl) end
    if C.ESP then
        for _,pl in ipairs(P:GetPlayers()) do
            if pl~=LP and not IGNORE_LIST[pl] then applyESP(pl) end
        end
    end
end

-- ═══ AIMBOT STICKY (optimized) ═══
local function getPing()
    local p=0.05
    pcall(function()
        local s=S.Stats.Network.ServerStatsItem["Data Ping"]
        if s then p=s:GetValue()/1000 end
    end)
    return math.clamp(p,0.02,0.5)
end

local function getVel(part)
    if not posH[part] then posH[part]={} end
    local h=posH[part] local now=os.clock()
    table.insert(h,{p=part.Position,t=now})
    while #h>12 do table.remove(h,1) end
    if #h<3 then return Vector3.zero end
    local tv,tw=Vector3.zero,0
    for i=2,#h do
        local dt=h[i].t-h[i-1].t
        if dt>0.001 and dt<0.5 then
            local v=(h[i].p-h[i-1].p)/dt
            if v.Magnitude<500 then
                local w=i/#h tv=tv+v*w tw=tw+w
            end
        end
    end
    if tw<0.01 then return Vector3.zero end
    return tv/tw
end

local function predPos(part,camP)
    local p=part.Position
    if not C.Pred then return p end
    local v=getVel(part)
    if v.Magnitude<1.0 then return p end
    local d=(p-camP).Magnitude
    local t=getPing()+d/2000
    return p+v*t
end

local function getAimPart(pl)
    local ch=pl.Character if not ch then return nil end
    local hd=ch:FindFirstChild("Head")
    local to=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
    local hr=ch:FindFirstChild("HumanoidRootPart")
    if C.Part=="Head" then return hd or to or hr end
    if C.Part=="Torso" then return to or hd or hr end
    return hr
end

local function score(pl,tp,hum,cam,cen,myPos,camP)
    if not tp or not hum or hum.Health<=0 then return nil end
    local d=(tp.Position-myPos).Magnitude
    if d>C.AimMaxDist then return nil end
    local pp=C.Pred and predPos(tp,camP) or tp.Position
    local sp,os_=cam:WorldToViewportPoint(pp)
    if not os_ or sp.Z<=0 then return nil end
    local sd=(Vector2.new(sp.X,sp.Y)-cen).Magnitude
    if sd>=C.FOV then return nil end
    return sd,pp
end

local function getTarget()
    if #P:GetPlayers()<=1 then return nil,nil end
    local cam=W.CurrentCamera if not cam then return nil,nil end
    if not LP_HRP then return nil,nil end
    local vp=cam.ViewportSize
    local cen=Vector2.new(vp.X/2,vp.Y/2)
    local myPos=LP_HRP.Position
    local camP=cam.CFrame.Position
    local lockDur=C.Sticky and LOCK or 0.6
    local fovM=C.Sticky and 4.5 or 2.2

    if manT and os.clock()<manTE then
        if manT.Character and manT.Character:FindFirstChildOfClass("Humanoid") then
            local h=manT.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 then
                local p=getAimPart(manT)
                if p then lastT=p lastTT=os.clock() return p,predPos(p,camP) end
            end
        end
        manT=nil
    end

    if lastT and os.clock()-lastTT<lockDur then
        local valid=false
        if lastT.Parent and lastT.Parent.Parent then
            local h=lastT.Parent:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 and h.Parent==lastT.Parent then valid=true end
        end
        if not valid then lastT=nil lastTT=0 lastTS=math.huge end
    end

    if lastT and os.clock()-lastTT<lockDur then
        if lastT.Parent and lastT.Parent.Parent then
            local h=lastT.Parent:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 then
                local pp=predPos(lastT,camP)
                local sp,os_=cam:WorldToViewportPoint(pp)
                if os_ and sp.Z>0 then
                    local sd=(Vector2.new(sp.X,sp.Y)-cen).Magnitude
                    if sd<C.FOV*fovM then
                        if C.Sticky then lastTT=os.clock() end
                        return lastT,pp
                    end
                end
            end
        end
    end

    local b,bs,bp=nil,math.huge,nil
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP and pl.Character and isEnemy(pl) then
            local tp=getAimPart(pl)
            local h=pl.Character:FindFirstChildOfClass("Humanoid")
            local s,p=score(pl,tp,h,cam,cen,myPos,camP)
            if s and s<bs then bs=s b=tp bp=p end
        end
    end
    if b then
        if b~=lastT then lastTT=os.clock() end
        lastT=b lastTS=bs
    end
    return b,bp
end

local AIM_BIND="aim_"..math.random(1000,9999)

local function aimLoop(dt)
    if not C.AimActive then C.AimHasTarget=false return end
    local cam=W.CurrentCamera
    if not cam or not LP_Char then C.AimHasTarget=false return end
    local tgt,pp=getTarget()
    if not tgt or not pp then C.AimHasTarget=false return end
    C.AimHasTarget=true
    local tk=os.clock()
    local camP=cam.CFrame.Position
    local angD=math.acos(math.clamp(cam.CFrame.LookVector:Dot((pp-camP).Unit),-1,1))
    local tST=lastTT>0 and (tk-lastTT) or 999
    local isNew=tST<0.15
    local sticky=C.Sticky and not isNew
    local st,dm
    if sticky then
        st=15+0.9*100 dm=7+0.9*12
    else
        st=(1-C.Smooth)*25+8 dm=2*math.sqrt(st)*0.85
        if isNew then st=st*2.5 dm=dm*1.3 end
    end
    local tM=tk-mM
    if tM<0.20 then
        local b=1-(tM/0.20)
        st=st*(1-b*(sticky and 0.12 or 0.45))
    end
    local al=math.clamp(st*dt/(1+dm*dt),0.02,1)
    if angD<0.03 then al=math.max(al,sticky and 0.6 or 0.35) end
    local ja=sticky and 0.0006 or 0.003
    local jit=Vector3.new(math.sin(tk*6)*ja,math.cos(tk*5)*ja,math.sin(tk*4)*ja)
    local fCF=CFrame.new(camP,pp+jit)
    if isNew then
        cam.CFrame=cam.CFrame:Lerp(CFrame.new(camP,pp),math.min(1,al*2.2))
        return
    end
    cam.CFrame=cam.CFrame:Lerp(fCF,al)
end

local function startAim()
    C.AimActive=true
    pcall(function() R:UnbindFromRenderStep(AIM_BIND) end)
    pcall(function() R:BindToRenderStep(AIM_BIND,Enum.RenderPriority.Camera.Value+1,aimLoop) end)
end
local function stopAim()
    C.AimActive=false
    pcall(function() R:UnbindFromRenderStep(AIM_BIND) end)
    C.AimHasTarget=false
end

U.InputChanged:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseMovement then
        local m=i.Delta.Magnitude
        if m>0.3 then
            mM=os.clock()
            local bt=C.Sticky and 12.0 or 3.5
            if C.AimActive and C.AimHasTarget and m>bt then
                lastT=nil lastTT=0 lastTS=math.huge manT=nil
            end
        end
    end
end)

-- ═══ TP BEHIND ═══
local function tpBehind()
    local tgt=lastT or manT
    if not tgt then return false,"Sin target" end
    if not tgt.Parent or not tgt.Parent.Parent then return false,"Inválido" end
    local pl=P:GetPlayerFromCharacter(tgt.Parent)
    if not pl or not pl.Character then return false,"Perdido" end
    local th=pl.Character:FindFirstChild("HumanoidRootPart")
    local mh=LP_HRP
    if not th or not mh then return false,"Sin HRP" end
    local bp=th.Position-th.CFrame.LookVector*C.TPDist+Vector3.new(0,3,0)
    local pc=mh.CFrame
    mh.CFrame=CFrame.new(bp,th.Position)
    task.wait(0.1)
    if LP_HRP and LP_HRP.Parent then
        if (LP_HRP.Position-th.Position).Magnitude>100 then
            LP_HRP.CFrame=pc return false,"Anti-cheat"
        end
    end
    return true,pl.Name
end

-- ═══ FIRE WEAPON ═══
fireW=function()
    local now=os.clock()
    if fireW._l and now-fireW._l<0.035 then return false end
    fireW._l=now
    local ch=LP.Character if not ch then return false end
    local tl=ch:FindFirstChildWhichIsA("Tool") if not tl then return false end
    pcall(function() tl:Activate() end)
    local cam=W.CurrentCamera
    if cam and S.VirtualInputManager then
        local vp=cam.ViewportSize
        local cx,cy=math.floor(vp.X/2),math.floor(vp.Y/2)
        pcall(function()
            S.VirtualInputManager:SendMouseButtonEvent(cx,cy,0,true,game,0)
            task.delay(0.01,function()
                pcall(function() S.VirtualInputManager:SendMouseButtonEvent(cx,cy,0,false,game,0) end)
            end)
        end)
    end
    pcall(function()
        if type(mouse1click)=="function" then mouse1click()
        elseif type(mouse1press)=="function" and type(mouse1release)=="function" then
            mouse1press() task.delay(0.01,function() pcall(mouse1release) end)
        end
    end)
    return true
end

-- ═══ HITBOX (optimized + fixed restoreHB) ═══
local function savePart(pt)
    return {s=pt.Size,t=pt.Transparency,m=pt.Material,c=pt.Color,cc=pt.CanCollide}
end

local function isBody(pt)
    if not pt:IsA("BasePart") then return false end
    if pt:FindFirstAncestorOfClass("Tool") then return false end
    return true
end

local function saveOrig(ch)
    if HBo[ch] then return end
    local d={p={},h=nil}
    for _,pt in ipairs(ch:GetDescendants()) do
        if isBody(pt) then
            if pt.Name=="HumanoidRootPart" then
                d.h={s=pt.Size,cc=pt.CanCollide}
            else
                d.p[pt]=savePart(pt)
            end
        end
    end
    HBo[ch]=d
end

-- FIXED: disconnect conn properly
local function restoreHB(ch)
    if HBc[ch] and HBc[ch].c then
        pcall(function() HBc[ch].c:Disconnect() end)
        HBc[ch]=nil
    end
    local d=HBo[ch] if not d then return end
    for pt,i in pairs(d.p) do
        if pt and pt.Parent then
            pcall(function()
                pt.Size=i.s pt.Transparency=i.t pt.Material=i.m
                pt.Color=i.c pt.CanCollide=i.cc
            end)
        end
    end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if hrp and d.h then
        pcall(function() hrp.Size=d.h.s hrp.CanCollide=d.h.cc end)
    end
    HBo[ch]=nil
end

local function applyHB(ch)
    if not ch or ch==LP.Character then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if HBc[ch] and HBc[ch].c then
        HBc[ch].c:Disconnect() HBc[ch]=nil
    end
    if not C.HB then return end
    saveOrig(ch)
    local d=HBo[ch] if not d then return end
    local conn
    conn=R.Heartbeat:Connect(function()
        if not ch.Parent or not hrp.Parent then
            conn:Disconnect()
            HBc[ch]=nil
            restoreHB(ch)
            return
        end
        if not C.HB then
            restoreHB(ch)
            return
        end
        -- THROTTLE 20Hz (was 30Hz)
        local now=os.clock()
        if HBc[ch] and HBc[ch].lu and now-HBc[ch].lu<0.05 then return end
        if HBc[ch] then HBc[ch].lu=now end
        local fac=C.Sz/2
        for pt,o in pairs(d.p) do
            if pt and pt.Parent then
                local ns=Vector3.new(o.s.X*fac,o.s.Y*fac,o.s.Z*fac)
                -- HIGHER threshold (0.05 vs 0.02)
                if (pt.Size-ns).Magnitude>0.05 then
                    pcall(function() pt.Size=ns end)
                end
                if pt.CanCollide then pcall(function() pt.CanCollide=false end) end
                if C.Vis and o.t<0.5 then
                    if pt.Material~=Enum.Material.Neon then
                        pcall(function() pt.Material=Enum.Material.Neon end)
                    end
                    if pt.Color~=Color3.fromRGB(195,90,55) then
                        pcall(function() pt.Color=Color3.fromRGB(195,90,55) end)
                    end
                    if pt.Transparency~=0.65 then
                        pcall(function() pt.Transparency=0.65 end)
                    end
                end
            end
        end
        if d.h then
            local hf=math.min(fac,6)
            local ns=Vector3.new(d.h.s.X*hf,d.h.s.Y*math.min(hf,3),d.h.s.Z*hf)
            if (hrp.Size-ns).Magnitude>0.05 then
                pcall(function() hrp.Size=ns end)
            end
            if hrp.CanCollide then pcall(function() hrp.CanCollide=false end) end
        end
    end)
    HBc[ch]={c=conn,ch=ch,hrp=hrp,lu=0}
end

local function restoreAllHB()
    local keys={}
    for ch in pairs(HBo) do table.insert(keys,ch) end
    for _,ch in ipairs(keys) do restoreHB(ch) end
    for ch,d in pairs(HBc) do
        if d and d.c then pcall(function() d.c:Disconnect() end) end
    end
    HBc={} HBo={}
end

local function refreshHB()
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP and pl.Character and not IGNORE_LIST[pl] then
            if C.All or isEnemy(pl) then applyHB(pl.Character) end
        end
    end
    if C.NPC then
        for _,m in ipairs(W:GetDescendants()) do
            if m:IsA("Model") and not P:GetPlayerFromCharacter(m)
                and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("HumanoidRootPart") then
                applyHB(m)
            end
        end
    end
end

-- ═══ FLY / SPEED / CAR ═══
local function toggleFly(on)
    if flyV then pcall(function() flyV:Destroy() end) flyV=nil end
    if flyG then pcall(function() flyG:Destroy() end) flyG=nil end
    if not on then
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h.PlatformStand=false end) end
        return
    end
    local ch=LP.Character if not ch then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    local h=ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end
    pcall(function() hrp:SetNetworkOwner(LP) end)
    pcall(function() h.PlatformStand=true end)
    hrp.Anchored=false
end

R.RenderStepped:Connect(function(dt)
    if C.Fly then
        local ch=LP.Character
        local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
        local h=ch and ch:FindFirstChildOfClass("Humanoid")
        if not hrp or not h then C.Fly=false return end
        if not h.PlatformStand then pcall(function() h.PlatformStand=true end) end
        if hrp.Anchored then hrp.Anchored=false end
        local cam=W.CurrentCamera
        local v=Vector3.zero
        if cam then
            if U:IsKeyDown(Enum.KeyCode.W) then v+=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.S) then v-=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.A) then v-=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.D) then v+=cam.CFrame.RightVector end
            if JS.vec.Magnitude>0.05 then
                v+=cam.CFrame.LookVector*(-JS.vec.Y)
                v+=cam.CFrame.RightVector*JS.vec.X
            end
            if U:IsKeyDown(Enum.KeyCode.Space) then v+=Vector3.yAxis end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then v-=Vector3.yAxis end
        end
        if v.Magnitude>0 then
            local md=v.Unit*C.FlySpd*dt
            if md.Magnitude>0.6 then md=md.Unit*0.6 end
            hrp.CFrame=hrp.CFrame+md
        end
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
    end
    if C.AR and not C.Fly then
        local ch=LP.Character
        if ch then
            local h=ch:FindFirstChildOfClass("Humanoid")
            if h and (h.PlatformStand or h:GetState()==Enum.HumanoidStateType.Physics) then
                pcall(function() h.PlatformStand=false h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end
    end
    if C.AF and not C.Fly then
        local hrp=LP_HRP
        if hrp and hrp.Velocity.Magnitude>150 then hrp.Velocity=Vector3.zero end
    end
    if C.Noclip then
        local ch=LP.Character
        if ch then
            for _,pt in ipairs(ch:GetDescendants()) do
                if pt:IsA("BasePart") and pt.CanCollide then
                    pcall(function() pt.CanCollide=false end)
                end
            end
        end
    end
end)

local function getMD(h)
    local md=h.MoveDirection
    if md.Magnitude>0.1 then return Vector3.new(md.X,0,md.Z).Unit end
    local cam=W.CurrentCamera if not cam then return Vector3.zero end
    local v=Vector3.zero
    if U:IsKeyDown(Enum.KeyCode.W) then v+=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.S) then v-=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.A) then v-=cam.CFrame.RightVector end
    if U:IsKeyDown(Enum.KeyCode.D) then v+=cam.CFrame.RightVector end
    return Vector3.new(v.X,0,v.Z)
end

R.RenderStepped:Connect(function(dt)
    if not C.Spd or C.Fly then return end
    local ch=LP.Character if not ch then return end
    local h=ch:FindFirstChildOfClass("Humanoid")
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if not h or not hrp then return end
    if spMode=="ws" then
        if math.abs(h.WalkSpeed-C.SpdVal)>1 then h.WalkSpeed=C.SpdVal end
    elseif spMode=="cf" then
        if h.WalkSpeed~=16 then h.WalkSpeed=16 end
        local md=getMD(h)
        if md.Magnitude>0.1 then
            local delta=md.Unit*C.SpdVal*dt
            local ms=math.min(2.5,C.SpdVal*dt*1.5)
            if delta.Magnitude>ms then delta=delta.Unit*ms end
            hrp.CFrame=hrp.CFrame+delta
        end
    end
end)

-- ═══ FLY CAR ═══
local FC={a=false,s=nil,r=nil,m=nil,sa={}}

local function getSeat()
    local ch=LP.Character if not ch then return nil end
    local h=ch:FindFirstChildOfClass("Humanoid")
    return h and h.SeatPart or nil
end

local function restoreFC()
    for p,s in pairs(FC.sa) do
        if p and p.Parent then pcall(function() p.Anchored=s end) end
    end
    FC.sa={}
    if FC.r and FC.r.Parent then
        pcall(function() FC.r:SetNetworkOwnershipAuto() end)
    end
    FC.a=false FC.s=nil FC.r=nil FC.m=nil
end

local function toggleFC(on)
    restoreFC()
    if not on then return end
    if C.Fly then C.Fly=false toggleFly(false) end
    local seat=getSeat()
    if not seat then N("FlyCar","Sube a un vehículo") C.Car=false JF.Visible=false return end
    local ch=LP.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    if not h then C.Car=false return end
    local r=seat
    pcall(function() if seat.AssemblyRootPart then r=seat.AssemblyRootPart end end)
    FC.s=seat FC.r=r FC.a=true
    FC.m=seat:FindFirstAncestorOfClass("Model")
    local parts={}
    local function add(p)
        if p and p:IsA("BasePart") then table.insert(parts,p) end
    end
    add(seat) add(r)
    pcall(function()
        for _,p in ipairs(seat:GetConnectedParts(true)) do add(p) end
    end)
    if FC.m then
        for _,p in ipairs(FC.m:GetDescendants()) do
            if p:IsA("BasePart") then add(p) end
            if #parts>300 then break end
        end
    end
    local anchored=0
    for _,p in ipairs(parts) do
        if FC.sa[p]==nil then FC.sa[p]=p.Anchored end
        if not p.Anchored then
            pcall(function() p.Anchored=true end)
            anchored=anchored+1
        end
    end
    N("FlyCar","Anchor "..anchored.." parts")
end

-- Auto-restore car state
task.spawn(function()
    while task.wait(0.5) do
        if C.Car and not FC.a then
            if getSeat() then toggleFC(true) end
        end
    end
end)

R.RenderStepped:Connect(function(dt)
    if not FC.a then return end
    local seat,r=FC.s,FC.r
    if not seat or not seat.Parent or not r or not r.Parent then
        toggleFC(false) C.Car=false JF.Visible=C.Fly return
    end
    local ch=LP.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    if not h or h.SeatPart~=seat then
        toggleFC(false) C.Car=false JF.Visible=C.Fly return
    end
    local cam=W.CurrentCamera if not cam then return end
    local v=Vector3.zero
    if U:IsKeyDown(Enum.KeyCode.W) then v+=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.S) then v-=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.A) then v-=cam.CFrame.RightVector end
    if U:IsKeyDown(Enum.KeyCode.D) then v+=cam.CFrame.RightVector end
    -- JOYSTICK support
    if JS.vec.Magnitude>0.05 then
        v+=cam.CFrame.LookVector*(-JS.vec.Y)
        v+=cam.CFrame.RightVector*JS.vec.X
    end
    if U:IsKeyDown(Enum.KeyCode.Space) then v+=Vector3.yAxis end
    if U:IsKeyDown(Enum.KeyCode.LeftControl) then v-=Vector3.yAxis end
    for p in pairs(FC.sa) do
        if p and p.Parent and not p.Anchored then pcall(function() p.Anchored=true end) end
    end
    if v.Magnitude>0.01 then
        local md=v.Unit*C.CarSpd*dt
        for p in pairs(FC.sa) do
            if p and p.Parent then pcall(function() p.CFrame=p.CFrame+md end) end
        end
        local hrp=ch:FindFirstChild("HumanoidRootPart")
        if hrp then pcall(function() hrp.CFrame=hrp.CFrame+md end) end
    end
end)

-- ═══ FULLBRIGHT ═══
local FBS=nil
local function fullBright(on)
    if on then
        if not FBS then
            FBS={B=L.Brightness,F=L.FogEnd,A=L.Ambient,O=L.OutdoorAmbient,S=L.GlobalShadows}
        end
        pcall(function()
            L.Brightness=3 L.FogEnd=1e6 L.Ambient=Color3.fromRGB(255,255,255)
            L.OutdoorAmbient=Color3.fromRGB(255,255,255) L.GlobalShadows=false
        end)
    else
        if FBS then
            pcall(function()
                L.Brightness=FBS.B L.FogEnd=FBS.F L.Ambient=FBS.A
                L.OutdoorAmbient=FBS.O L.GlobalShadows=FBS.S
            end)
            FBS=nil
        end
    end
end

-- ═══ HUD ═══
local HG=Instance.new("ScreenGui",PG)
HG.ResetOnSpawn=false HG.DisplayOrder=998 HG.IgnoreGuiInset=true
local HUD=Instance.new("Frame",HG)
HUD.Size=UDim2.new(0,240,0,22) HUD.Position=UDim2.new(1,-250,0,8)
HUD.BackgroundColor3=CT.Card HUD.BackgroundTransparency=0.15 HUD.BorderSizePixel=0
Instance.new("UICorner",HUD).CornerRadius=UDim.new(0,8)
local HT=Instance.new("TextLabel",HUD)
HT.Size=UDim2.fromScale(1,1) HT.BackgroundTransparency=1
HT.Text="⚡ -- FPS | · | · | 🔫 0"
HT.TextColor3=CT.Tx HT.Font=Enum.Font.GothamBold HT.TextSize=8

local fpsC,fpsT,fpsV=0,0,60
R.RenderStepped:Connect(function(dt)
    fpsC=fpsC+1 fpsT=fpsT+dt
    if fpsT>=0.5 then
        fpsV=math.clamp(math.floor(fpsC/fpsT+0.5),1,300)
        fpsC=0 fpsT=0
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        local ping=0
        pcall(function()
            local s=S.Stats.Network.ServerStatsItem["Data Ping"]
            if s then ping=math.floor(s:GetValue()) end
        end)
        local aS="·"
        if C.AimActive and C.AimHasTarget then aS=C.Sticky and "🧲" or "🎯"
        elseif C.AimActive then aS="◎" end
        local fS="·"
        if C.Fly then fS="✈" elseif C.Car then fS="🚗" end
        local eC=0 for _ in pairs(EB) do eC=eC+1 end
        local eS=C.ESP and ("🌲"..eC) or "·"
        HT.Text=string.format("⚡ %d FPS | %dms | %d p | %s %s %s",fpsV,ping,#P:GetPlayers(),aS,fS,eS)
    end
end)

-- ═══ TP BUTTON ═══
local TBG=Instance.new("ScreenGui",PG)
TBG.ResetOnSpawn=false TBG.DisplayOrder=1002 TBG.IgnoreGuiInset=true
local TB=Instance.new("TextButton",TBG)
TB.Size=UDim2.new(0,150,0,30) TB.AnchorPoint=Vector2.new(0.5,0)
TB.Position=UDim2.new(0.5,0,0,15)
TB.BackgroundColor3=Color3.fromRGB(230,60,60) TB.BackgroundTransparency=0.05
TB.Text="⚡ TELETRANSPORTARSE" TB.TextColor3=Color3.new(1,1,1)
TB.Font=Enum.Font.GothamBold TB.TextSize=10 TB.Visible=false TB.AutoButtonColor=false
Instance.new("UICorner",TB).CornerRadius=UDim.new(0,8)
Instance.new("UIStroke",TB).Color=Color3.new(1,1,1)

local tPP=0
TB.MouseButton1Click:Connect(function()
    local ok,msg=tpBehind()
    if ok then N("TP","→ "..msg) else N("TP",msg) end
end)

R.RenderStepped:Connect(function(dt)
    local has=C.AimActive and C.AimHasTarget
    if TB.Visible~=has then TB.Visible=has end
    if has then
        tPP=tPP+dt*4
        local p=(math.sin(tPP)+1)*0.5
        TB.BackgroundColor3=Color3.fromRGB(
            math.floor(220+p*35),math.floor(50+p*40),math.floor(50+p*40))
    end
end)

-- ═══ ESP LOOP (throttled 10Hz) ═══
local lastESPu=0
R.Heartbeat:Connect(function()
    local now=os.clock()
    if now-lastESPu<0.1 then return end
    lastESPu=now
    for pl,data in pairs(EB) do
        if data.l and pl.Character then
            local mH=LP_HRP
            local tH=pl.Character:FindFirstChild("HumanoidRootPart")
            local h=pl.Character:FindFirstChildOfClass("Humanoid")
            if mH and tH and h then
                local d=(mH.Position-tH.Position).Magnitude
                local txt={}
                if C.ESPName then table.insert(txt,pl.Name) end
                if C.ESPHealth then table.insert(txt,"❤ "..math.floor(h.Health)) end
                if C.ESPDist then table.insert(txt,"📏 "..math.floor(d).."m") end
                data.l.Text=table.concat(txt," | ")
                local col=CT.Rd
                if C.ESPDistColor then
                    if d<100 then col=CT.G elseif d<300 then col=CT.Gd else col=CT.Rd end
                end
                data.l.TextColor3=col
            end
        end
    end
end)

-- ═══ PLAYER MGMT (FIXED) ═══
local EG=setmetatable({},{__mode="k"})

local function setupP(pl)
    if pl==LP then return end
    if EG[pl] then return end
    EG[pl]=true
    -- Initial ESP try (async)
    if C.ESP then
        task.spawn(function()
            for i=1,8 do
                if not C.ESP then return end
                if EB[pl] then return end
                if applyESP(pl) then return end
                task.wait(0.2+i*0.05)
            end
        end)
    end
    -- FIXED: capture character, don't block
    pl.CharacterAdded:Connect(function(char)
        clearESP(pl)
        task.spawn(function()
            task.wait(0.25)
            if C.ESP then
                for i=1,12 do
                    if not C.ESP then return end
                    if EB[pl] then break end
                    if applyESP(pl) then break end
                    task.wait(0.2+i*0.05)
                end
            end
            task.wait(0.3)
            if C.HB and char and char.Parent and (C.All or isEnemy(pl)) then
                if not HBc[char] then applyHB(char) end
            end
        end)
    end)
    pl.CharacterRemoving:Connect(function()
        clearESP(pl)
    end)
end

for _,pl in ipairs(P:GetPlayers()) do setupP(pl) end

-- FIXED: don't block PlayerAdded
P.PlayerAdded:Connect(function(pl)
    setupP(pl)
    if pl~=LP then
        task.spawn(function()
            task.wait(0.4)
            N("👥",pl.Name)
        end)
    end
end)
P.PlayerRemoving:Connect(function(pl)
    clearESP(pl)
    EG[pl]=nil
    if pl.Character and HBc[pl.Character] then
        restoreHB(pl.Character)
    end
end)

-- ═══ NEW: WATCHER 4Hz (caza jugadores nuevos) ═══
task.spawn(function()
    while task.wait(0.25) do
        -- ESP watcher
        if C.ESP then
            for _,pl in ipairs(P:GetPlayers()) do
                if pl~=LP and not IGNORE_LIST[pl] and not EB[pl] then
                    local ch=pl.Character
                    if ch then
                        local hrp=ch:FindFirstChild("HumanoidRootPart")
                        if hrp and ch:FindFirstChildOfClass("Humanoid") then
                            applyESP(pl)
                        end
                    end
                end
            end
        end
        -- Hitbox watcher
        if C.HB then
            for _,pl in ipairs(P:GetPlayers()) do
                if pl~=LP and not IGNORE_LIST[pl] and (C.All or isEnemy(pl)) then
                    local ch=pl.Character
                    if ch and not HBc[ch] then
                        local hrp=ch:FindFirstChild("HumanoidRootPart")
                        if hrp then applyHB(ch) end
                    end
                end
            end
        end
    end
end)

-- ═══ LP CHARACTER TRACKING ═══
LP.CharacterAdded:Connect(function(char)
    LP_Char=char
    task.wait(0.5)
    LP_HRP=char:FindFirstChild("HumanoidRootPart")
    if C.Fly then toggleFly(true) end
    if C.Car then
        task.wait(0.5)
        toggleFC(true)
        JF.Visible=true
    end
    if C.Spd then
        local h=char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=C.SpdVal end
    end
end)
if LP.Character then
    LP_Char=LP.Character
    LP_HRP=LP.Character:FindFirstChild("HumanoidRootPart")
end

-- ═══ UI: ESP ═══
local es=mkSec(pESP,"▸ ESP",CT.A)
mkT(es,"ESP ON/OFF",function(v) C.ESP=v refreshESP() end)
mkT(es,"ESP CHAMS",function(v) C.ESPChams=v refreshESP() end,true)
mkT(es,"ESP NAME",function(v) C.ESPName=v refreshESP() end,true)
mkT(es,"ESP HEALTH",function(v) C.ESPHealth=v refreshESP() end,true)
mkT(es,"ESP DIST",function(v) C.ESPDist=v refreshESP() end,true)
mkT(es,"DIST COLORS",function(v) C.ESPDistColor=v end,true)

local es2=mkSec(pESP,"▸ ENV",CT.A)
mkT(es2,"FULLBRIGHT",function(v) C.FB=v fullBright(v) N("FB",v and "ON" or "OFF") end)

-- ═══ UI: COMBAT ═══
local cs=mkSec(pCmb,"▸ AIMBOT STICKY",CT.Rd)
mkT(cs,"AIMBOT",function(v)
    C.Aim=v
    if v then if C.AlwaysOn then startAim() end else stopAim() end
end)
mkT(cs,"STICKY 🧲",function(v) C.Sticky=v N("Aim",v and "Sticky" or "Normal") end,true)
mkT(cs,"ALWAYS ON",function(v) C.AlwaysOn=v end,true)
mkS(cs,"SMOOTH",0,1,0.15,function(v) C.Smooth=v end)
mkS(cs,"FOV",30,400,120,function(v) C.FOV=v end)
mkS(cs,"MAX DIST",100,1500,500,function(v) C.AimMaxDist=v end)
mkT(cs,"PREDICT",function(v) C.Pred=v end,true)

local cs2=mkSec(pCmb,"▸ TP",CT.Gd)
mkB(cs2,"⚡ TP DETRÁS",function()
    local ok,msg=tpBehind()
    if ok then N("TP","→ "..msg) else N("TP",msg) end
end)
mkS(cs2,"TP DIST",1,10,3,function(v) C.TPDist=math.floor(v) end)

mkB(cs2,"⚠ RESET ALL",function()
    C.Aim=false stopAim()
    C.HB=false restoreAllHB()
    C.Fly=false toggleFly(false)
    C.Car=false toggleFC(false)
    C.Spd=false
    C.ESP=false refreshESP()
    JF.Visible=false
    N("Reset","Todo desactivado")
end)

-- ═══ UI: HITBOX ═══
local hs=mkSec(pHB,"▸ HITBOX",CT.Rd)
mkT(hs,"ACTIVAR HITBOX",function(v)
    C.HB=v
    if v then refreshHB() N("HB","ON") else restoreAllHB() N("HB","OFF") end
end)
mkS(hs,"TAMAÑO",2,15,4,function(v) C.Sz=math.floor(v) end)
mkT(hs,"VISUAL NEON",function(v) C.Vis=v end,true)
mkT(hs,"APLICA A TODOS",function(v) C.All=v refreshHB() end,true)
mkT(hs,"INCLUIR NPCs",function(v) C.NPC=v refreshHB() end)

-- ═══ UI: MOVEMENT ═══
local ms=mkSec(pMov,"▸ FLY",CT.A)
mkT(ms,"FLY",function(v)
    C.Fly=v toggleFly(v)
    JF.Visible=v or C.Car
    if v and C.Car then C.Car=false toggleFC(false) end
end)
mkS(ms,"FLY SPEED",20,200,60,function(v) C.FlySpd=v end)

local ms2=mkSec(pMov,"▸ FLY CAR",CT.G)
mkT(ms2,"FLY CAR",function(v)
    C.Car=v toggleFC(v)
    JF.Visible=v or C.Fly
    if v and C.Fly then C.Fly=false toggleFly(false) end
end)
mkS(ms2,"CAR SPEED",20,300,60,function(v) C.CarSpd=v end)
mkB(ms2,"🚪 SALIR + APAGAR",function()
    C.Car=false toggleFC(false)
    JF.Visible=C.Fly
    local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then pcall(function() h.Sit=false end) end
end)

local ms3=mkSec(pMov,"▸ SPEED",CT.Gd)
mkT(ms3,"SPEED",function(v)
    C.Spd=v
    if not v then
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=16 end
    end
end)
mkS(ms3,"VALUE",16,200,40,function(v) C.SpdVal=v end)

local ms4=mkSec(pMov,"▸ PROTECT",CT.Bl)
mkT(ms4,"NOCLIP",function(v) C.Noclip=v end)
mkT(ms4,"INF JUMP",function(v) C.IJ=v end)
mkT(ms4,"ANTI-VOID",function(v) C.AV=v end)
mkT(ms4,"ANTI-FLING",function(v) C.AF=v end)
mkT(ms4,"ANTI-RAGDOLL",function(v) C.AR=v end)

-- ═══ UI: MISC ═══
local mc1=mkSec(pMsc,"▸ WEAPONS",CT.Gd)
mkT(mc1,"NO RECOIL",function(v) C.NoRec=v end)
mkT(mc1,"AUTO FIRE",function(v) C.AutoF=v end)
mkT(mc1,"AUTO SHOOT",function(v) C.AutoS=v end)
mkS(mc1,"SHOOT DELAY",0.02,0.5,0.08,function(v) C.ASD=v end)

local mc2=mkSec(pMsc,"▸ AUTOFARM",CT.G)
mkT(mc2,"AUTO-PICKUP",function(v) C.Pickup=v end)
mkS(mc2,"PICKUP RAD",5,60,20,function(v) C.PR=math.floor(v) end)

local mc3=mkSec(pMsc,"▸ UTIL",CT.A)
mkT(mc3,"ANTI-AFK",function(v) C.AFK=v end,true)
mkB(mc3,"🌐 SERVER HOP",function()
    pcall(function()
        if S.TeleportService then S.TeleportService:Teleport(game.PlaceId) end
    end)
end)

-- ═══ BACKGROUND LOOPS ═══
task.spawn(function()
    while task.wait(0.03) do
        if C.AutoF then
            pcall(function()
                local tl=LP.Character and LP.Character:FindFirstChildWhichIsA("Tool")
                if tl and fireW then fireW() end
            end)
        else task.wait(0.15) end
    end
end)

task.spawn(function()
    local last=0
    while task.wait(0.02) do
        if C.AutoS and C.AimActive and C.AimHasTarget then
            local now=os.clock()
            if now-last>=C.ASD then
                local ch=LP.Character
                local tl=ch and ch:FindFirstChildWhichIsA("Tool")
                if tl and fireW then
                    if fireW() then last=now end
                end
            end
        end
    end
end)

-- No recoil
local prevCF=nil
local moved=false
U.InputChanged:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseMovement and i.Delta.Magnitude>0.1 then moved=true end
end)
R.RenderStepped:Connect(function()
    local cam=W.CurrentCamera if not cam then return end
    if C.NoRec and prevCF and not moved and not C.AimActive then
        local cp=math.asin(math.clamp(cam.CFrame.LookVector.Y,-1,1))
        local pp=math.asin(math.clamp(prevCF.LookVector.Y,-1,1))
        local dp=cp-pp
        if dp>0.001 and dp<0.15 then
            cam.CFrame=CFrame.new(cam.CFrame.Position)*CFrame.Angles(pp,math.atan2(-cam.CFrame.LookVector.X,-cam.CFrame.LookVector.Z),0)
        end
    end
    prevCF=cam.CFrame moved=false
end)

task.spawn(function()
    while task.wait(0.4) do
        if C.AV then
            local hrp=LP_HRP
            if hrp and hrp.Position.Y<-50 then
                hrp.CFrame=CFrame.new(hrp.Position.X,50,hrp.Position.Z)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.4) do
        if C.Pickup then
            local myH=LP_HRP
            if myH then
                local pats={"coin","cash","money","gem","diamond","gold","loot","drop","reward","pickup"}
                for _,o in ipairs(W:GetDescendants()) do
                    if o:IsA("BasePart") and not o:IsDescendantOf(LP.Character) then
                        local n=o.Name:lower()
                        for _,p in ipairs(pats) do
                            if n:find(p) then
                                local d=(o.Position-myH.Position).Magnitude
                                if d<=C.PR and d>2 then
                                    pcall(function()
                                        local oc=myH.CFrame
                                        myH.CFrame=o.CFrame+Vector3.new(0,2,0)
                                        task.wait(0.02)
                                        myH.CFrame=oc
                                    end)
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end)

U.JumpRequest:Connect(function()
    if C.IJ then
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end
end)

LP.Idled:Connect(function()
    if C.AFK then
        pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
    end
end)

-- Key binds
U.InputBegan:Connect(function(i,gp)
    if gp then return end
    if not C.Aim or C.AlwaysOn then return end
    if i.KeyCode~=C.Key then return end
    if C.Hold then
        if not C.AimActive then startAim() end
    else
        if C.AimActive then stopAim() else startAim() end
    end
end)
U.InputEnded:Connect(function(i)
    if C.AlwaysOn or not C.Hold then return end
    if i.KeyCode==C.Key and C.AimActive then stopAim() end
end)

U.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==C.TPKey then
        local ok,msg=tpBehind()
        if ok then N("TP","→ "..msg) else N("TP",msg) end
    end
end)

-- Floating button
local floatBtn=Instance.new("TextButton",G)
floatBtn.Size=UDim2.new(0,34,0,34) floatBtn.Position=UDim2.new(0,14,0.5,-17)
floatBtn.BackgroundColor3=CT.Card floatBtn.Text="V47" floatBtn.TextColor3=CT.A
floatBtn.Font=Enum.Font.GothamBold floatBtn.TextSize=9
floatBtn.Visible=false floatBtn.ZIndex=10000
Instance.new("UICorner",floatBtn).CornerRadius=UDim.new(0,17)
Instance.new("UIStroke",floatBtn).Color=CT.A

close.MouseButton1Click:Connect(function() M.Visible=false floatBtn.Visible=true end)
floatBtn.MouseButton1Click:Connect(function() M.Visible=true floatBtn.Visible=false end)

U.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==Enum.KeyCode.RightShift then
        M.Visible=not M.Visible floatBtn.Visible=not M.Visible
    end
end)

U.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==Enum.KeyCode.Delete then
        C.Aim=false stopAim()
        C.HB=false restoreAllHB()
        C.Fly=false toggleFly(false)
        C.Car=false toggleFC(false)
        C.Spd=false
        C.ESP=false refreshESP()
        C.Noclip=false
        C.AutoF=false C.NoRec=false C.AutoS=false
        if C.FB then fullBright(false) C.FB=false end
        JF.Visible=false
        N("DELETE","Todo off")
    end
end)

-- ═══ INIT ═══
task.spawn(function()
    task.wait(0.5)
    N("V.47","Joystick + Optimized ✓")
    task.delay(1,function() N("🎮 JOYSTICK","Activado en Fly / FlyCar") end)
    task.delay(2,function() N("🛠️ FIXES","Watcher 4Hz + restoreHB + CharacterAdded") end)
    task.delay(3,function() N("TP","Tecla T o botón arriba") end)
end)
