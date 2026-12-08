local plrs = game:GetService("Players")
local tws = game:GetService("TweenService")
local rsv = game:GetService("RunService")
local wsp = game:GetService("Workspace")
local rps = game:GetService("ReplicatedStorage")
local cg = game:GetService("CoreGui")
local lplr = plrs.LocalPlayer
local cam0 = wsp.CurrentCamera
local cyan = Color3.fromRGB(0, 200, 255)
local acct = Color3.fromRGB(89, 145, 246)
local dblue = Color3.fromRGB(30, 90, 255)
local ice = Color3.fromRGB(180, 230, 255)
local pcol = Color3.fromRGB(100, 95, 245)
local tex = "rbxassetid://7151778302"

local tron = false
local otron = false
local infsta = false
local beon = true
local hson = true
local rfd = 0.05
local gunon = false
local meon = false
local vizon = false
local saon = false
local saviz = false
local wchk = false
local hpart = "Head"
local hchc = 100
local fovs = 100
local rld = false
local rtgt = "players"
local stgt = "players"
local ctgt = nil
local leid = nil
local rpmon = false
local nrcon = false
local nofd = false
local norg = false
local mst = nil
local lbat = 0
local lhat = 0

local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/gamesaizicin/-ui/refs/heads/main/2"))()
lib:SetDefaultTheme("Rose")

local win = lib:CreateWindow({
    Name = "停电",
    LoadingSubtitle = "idk",
    ToggleUIKeybind = "RightControl",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "Bl",
        FileName = "blackout"
    },
    ToggleButton = { Platform = "Mobile" },
    Home = {
        Title = "欢迎使用停电",
        Tier = "idk",
        Stats = { "Players", "Session", "FPS", "Ping" }
    }
})

local tab = win:CreateTab({ Name = "主要功能", Icon = "house" })
local lgrp = tab:AddLeftGroupbox({ Name = "本地修改", Icon = "user" })
local ogrp = tab:AddLeftGroupbox({ Name = "其他", Icon = "list" })
local rgrp = tab:AddRightGroupbox({ Name = "暴力", Icon = "hand-fist" })
local agrp = tab:AddRightGroupbox({ Name = "子追", Icon = "crosshair" })
local stab = win:CreateTab({ Name = "设置", Icon = "settings" })

local function gmst()
    if mst then
        return mst
    end
    local gmok, gmmods = pcall(getloadedmodules)
    for _, mod in ipairs((gmok and type(gmmods) == "table") and gmmods or {}) do
        if mod:IsA("ModuleScript") and mod.Name == "Main" then
            local ok, res = pcall(require, mod)
            if ok and type(res) == "table" and type(rawget(res, "Fire")) == "function" then
                mst = res
                return mst
            end
        end
    end
    return nil
end

local qcap = 16
local dpf = 3
local mtls = 18
local tlife = 2.5
local tps = 12
local rstep = 6
local mrays = 36
local bud = 0.005
local bwid = 1.6
local tlen = 0.45
local tspd = 5
local moff = 60
local mlen = 4
local lcm = Color3.fromRGB(120, 110, 255)
local lcc = Color3.fromRGB(215, 210, 255)
local ocm = Color3.fromRGB(255, 60, 60)
local occ = Color3.fromRGB(255, 205, 200)
local dbg = false
local tlogn = 0

local tfold = Instance.new("Folder")
tfold.Name = "BallisticTrails"
tfold.Parent = workspace

local tque, tqlen = {}, 0
local ttrls, tcnt = {}, 0
local twsta, twcnt = 0, 0
local tpaus = 0
local mcache, mckey = nil, nil

local function dlog(msg)
    if not dbg then
        return
    end
    tlogn = tlogn + 1
    if tlogn <= 20 then
        warn("[BallisticTrail] " .. msg)
    end
end

local function wpos(inst)
    if not inst then
        return nil
    end
    if inst:IsA("Attachment") then
        return inst.WorldPosition
    end
    if inst:IsA("BasePart") then
        return inst.Position
    end
    return nil
end

local function fmuz(root)
    if not root then
        return nil
    end
    return wpos(root:FindFirstChild("Muzzle", true))
end

local function ftip(model, lookdir)
    local bestpart, bestdot = nil, -math.huge
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            local d = part.Position:Dot(lookdir)
            if d > bestdot then
                bestdot = d
                bestpart = part
            end
        end
    end
    if not bestpart then
        return nil
    end
    local half = 0.5 * (math.abs(lookdir:Dot(bestpart.CFrame.RightVector)) * bestpart.Size.X + math.abs(lookdir:Dot(bestpart.CFrame.UpVector)) * bestpart.Size.Y + math.abs(lookdir:Dot(bestpart.CFrame.LookVector)) * bestpart.Size.Z)
    return bestpart.Position + lookdir * half
end

local function camroots()
    local camera = wsp.CurrentCamera
    local list = {}
    if camera then
        local vm = camera:FindFirstChild("ViewModel")
        local gm = camera:FindFirstChild("GeneralViewModel")
        if vm then
            list[#list + 1] = vm
        end
        if gm then
            list[#list + 1] = gm
        end
    end
    return list
end

local function lstart(data)
    local camera = wsp.CurrentCamera
    local ref = camera and camera.CFrame.Position
    local cands = {}
    local gunmodel = data and data.GunModel
    if typeof(gunmodel) == "Instance" then
        cands[#cands + 1] = { gunmodel, "GunModel" }
    end
    for _, root in ipairs(camroots()) do
        cands[#cands + 1] = { root, "CameraViewModel" }
    end
    local ch = lplr.Character
    if ch then
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            cands[#cands + 1] = { tool, "Tool" }
        end
        for _, child in ipairs(ch:GetChildren()) do
            if child:IsA("Model") and child:FindFirstChild("Muzzle", true) then
                cands[#cands + 1] = { child, "CharacterGun" }
            end
        end
    end
    for _, ent in ipairs(cands) do
        local pos = fmuz(ent[1])
        if pos then
            if not ref or (pos - ref).Magnitude <= moff then
                mcache = { muzzle = ent[1]:FindFirstChild("Muzzle", true) }
                mckey = ent[2]
                return pos
            end
            dlog("skip muzzle from " .. ent[2] .. " offset=" .. string.format("%.1f", (pos - ref).Magnitude))
        end
    end
    local lookdir = camera and camera.CFrame.LookVector or Vector3.new(0, 0, -1)
    for _, ent in ipairs(cands) do
        local pos = ftip(ent[1], lookdir)
        if pos and (not ref or (pos - ref).Magnitude <= moff) then
            mcache = { muzzle = nil }
            mckey = ent[2] .. "(front)"
            return pos
        end
    end
    return nil
end

local function ostart(data, origin)
    local pos = fmuz(data and data.GunModel)
    return pos or origin
end

local function isloc(data, origin)
    local ch = lplr.Character
    if data then
        if typeof(data.Character) == "Instance" then
            return data.Character == ch
        end
        if typeof(data.Player) == "Instance" then
            return data.Player == lplr
        end
    end
    local camera = wsp.CurrentCamera
    if camera and typeof(origin) == "Vector3" and (origin - camera.CFrame.Position).Magnitude < 10 then
        return true
    end
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if root and typeof(origin) == "Vector3" and (origin - root.Position).Magnitude < 12 then
        return true
    end
    return false
end

local function push(origin, dir, data)
    if tqlen >= qcap then
        return
    end
    tqlen = tqlen + 1
    local slot = tque[tqlen]
    if slot then
        slot[1], slot[2], slot[3] = origin, dir, data
    else
        tque[tqlen] = { origin, dir, data }
    end
end

local function pop()
    if tqlen == 0 then
        return nil
    end
    local slot = tque[1]
    for i = 2, tqlen do
        tque[i - 1] = tque[i]
    end
    tque[tqlen] = nil
    tqlen = tqlen - 1
    return slot
end

local rparams = RaycastParams.new()
rparams.IgnoreWater = true
rparams.FilterType = Enum.RaycastFilterType.Exclude
pcall(function()
    rparams.CollisionGroup = "RayCasts"
end)

local function bfilter(data, shooterchar)
    local filter = { workspace.Debris }
    local lch = lplr.Character
    if typeof(shooterchar) == "Instance" and shooterchar.Parent then
        filter[#filter + 1] = shooterchar
    end
    if lch and lch ~= shooterchar then
        filter[#filter + 1] = lch
    end
    if data then
        if typeof(data.GunModel) == "Instance" then
            filter[#filter + 1] = data.GunModel
        end
        if typeof(data.Tool) == "Instance" then
            filter[#filter + 1] = data.Tool
        end
    end
    for _, root in ipairs(camroots()) do
        filter[#filter + 1] = root
    end
    if mcache and mcache.muzzle then
        local owner = mcache.muzzle:FindFirstAncestorOfClass("Model")
        if owner then
            filter[#filter + 1] = owner
        end
    end
    return filter
end

local function simul(startpos, dirunit, settings, shooterchar, data)
    local firing = settings and settings.Firing
    local speed = firing and firing.Velocity
    local gravity = firing and firing.Gravity
    local maxrange = firing and firing.MaxRange
    if type(gravity) ~= "number" then
        gravity = -25
    end
    if type(maxrange) ~= "number" or maxrange <= 0 then
        maxrange = 300
    end
    rparams.FilterDescendantsInstances = bfilter(data, shooterchar)
    if type(speed) ~= "number" or speed <= 1 then
        local result = workspace:Raycast(startpos, dirunit * maxrange, rparams)
        if result and (result.Position - startpos).Magnitude > 0.5 then
            return result.Position
        end
        return startpos + dirunit * mlen
    end
    local step = math.min(rstep, maxrange)
    local dt = step / speed
    local pos = startpos
    local vel = dirunit * speed
    local traveled = 0
    for _ = 1, math.min(mrays, math.ceil(maxrange / step)) do
        local nextpos = pos + vel * dt
        local result = workspace:Raycast(pos, nextpos - pos, rparams)
        vel = vel + Vector3.new(0, gravity * dt, 0)
        if result then
            if (result.Position - startpos).Magnitude > 0.5 then
                return result.Position
            end
            pos = result.Position + dirunit * 0.6
        else
            traveled = traveled + step
            pos = nextpos
        end
        if traveled >= maxrange then
            break
        end
    end
    if (pos - startpos).Magnitude < mlen then
        pos = startpos + dirunit * mlen
    end
    return pos
end

local function tbeam(a1, a2, color, w0, w1, trans)
    local beam = Instance.new("Beam")
    beam.Attachment0 = a1
    beam.Attachment1 = a2
    beam.Color = ColorSequence.new(color)
    beam.LightEmission = 1
    beam.LightInfluence = 0
    beam.FaceCamera = true
    beam.Segments = 1
    beam.CurveSize0 = 0
    beam.CurveSize1 = 0
    beam.Width0 = w0
    beam.Width1 = w1
    beam.Texture = tex
    beam.TextureMode = Enum.TextureMode.Wrap
    beam.TextureLength = tlen
    beam.TextureSpeed = tspd
    beam.Transparency = NumberSequence.new(trans)
    beam.Parent = tfold
    return beam
end

local function dtrls(index)
    local trl = ttrls[index]
    ttrls[index] = ttrls[#ttrls]
    ttrls[#ttrls] = nil
    tcnt = tcnt - 1
    for _, beam in ipairs(trl.beams) do
        pcall(function()
            beam:Destroy()
        end)
    end
    for _, att in ipairs(trl.attachments) do
        pcall(function()
            att:Destroy()
        end)
    end
end

local function sptrls(origin, dir, data)
    if typeof(dir) ~= "Vector3" or dir.Magnitude < 0.0001 then
        return
    end
    local ismine = isloc(data, origin)
    if ismine and not tron then
        return
    end
    if not ismine and not otron then
        return
    end
    local now = os.clock()
    if tcnt >= mtls then
        return
    end
    if now - twsta >= 1 then
        twsta = now
        twcnt = 0
    end
    if twcnt >= tps then
        return
    end
    twcnt = twcnt + 1
    local shooterchar = data and data.Character
    local startpos, source
    if ismine then
        startpos = lstart(data)
        source = mckey
    else
        startpos = ostart(data, origin)
        source = "other"
    end
    if typeof(startpos) ~= "Vector3" then
        startpos = typeof(origin) == "Vector3" and origin or nil
    end
    if not startpos then
        local camera = wsp.CurrentCamera
        startpos = camera and camera.CFrame.Position or nil
    end
    if typeof(startpos) ~= "Vector3" then
        return
    end
    local endpos = simul(startpos, dir.Unit, data and data.Settings, shooterchar, data)
    if (endpos - startpos).Magnitude < mlen * 0.5 then
        endpos = startpos + dir.Unit * mlen
    end
    dlog(string.format("local=%s source=%s start=(%.1f, %.1f, %.1f)", tostring(ismine), tostring(source), startpos.X, startpos.Y, startpos.Z))
    local cmain = ismine and lcm or ocm
    local ccore = ismine and lcc or occ
    local atts = Instance.new("Attachment")
    atts.WorldPosition = startpos
    atts.Parent = tfold
    local atte = Instance.new("Attachment")
    atte.WorldPosition = endpos
    atte.Parent = tfold
    local beams = {
        tbeam(atts, atte, cmain, bwid, bwid * 0.25, 0.15),
        tbeam(atts, atte, ccore, bwid * 0.45, bwid * 0.1, 0.45)
    }
    ttrls[#ttrls + 1] = { attachments = { atts, atte }, beams = beams, born = now }
    tcnt = tcnt + 1
end

local function pargs(...)
    local fvec, svec, data
    local n = select("#", ...)
    for i = 1, n do
        local value = select(i, ...)
        local t = typeof(value)
        if t == "Vector3" then
            if not fvec then
                fvec = value
            elseif not svec then
                svec = value
            end
        elseif t == "table" and not data then
            if value.Settings or value.Tool or value.GunModel or value.Character then
                data = value
            end
        end
    end
    return fvec, svec, data
end

local function clrtrls()
    for i = #ttrls, 1, -1 do
        dtrls(i)
    end
end

local bhok, bhnd = pcall(require, rps:WaitForChild("GunStorage"):WaitForChild("Mods"):WaitForChild("BulletHandler"))
if bhok and type(bhnd) == "table" then
    local ofire = rawget(bhnd, "Fire")
    if type(ofire) == "function" then
        local trjhook = function(...)
            if tron or otron then
                local ok, a, b, c = pcall(pargs, ...)
                if ok then
                    pcall(push, a, b, c)
                end
            end
            return ofire(...)
        end
        rawset(bhnd, "Fire", trjhook)
        if rawget(bhnd, "Fire") ~= trjhook then
            pcall(function()
                rawset(bhnd, "Fire", ofire)
            end)
            warn("[停电v1.3] 弹道可视化挂点未能安装, 已自动跳过(其他功能正常)")
        end
    else
        warn("[停电v1.3] 未找到 BulletHandler.Fire, 弹道可视化已跳过(其他功能正常)")
    end
else
    warn("[停电v1.3] BulletHandler 模块加载失败, 弹道可视化已跳过(其他功能正常)")
end

rsv.Heartbeat:Connect(function()
    local now = os.clock()
    for i = #ttrls, 1, -1 do
        local trl = ttrls[i]
        if trl then
            local e = (now - trl.born) / tlife
            if e >= 1 then
                dtrls(i)
            else
                local fade = 1 - e
                for _, beam in ipairs(trl.beams) do
                    beam.Width0 = bwid * fade * 1.4
                    beam.Width1 = bwid * fade * 0.3
                    beam.Transparency = NumberSequence.new(math.clamp(1 - fade * 1.6, 0, 1))
                end
            end
        end
    end
    if now < tpaus or tcnt >= mtls or tqlen == 0 then
        return
    end
    local started = now
    local drawn = 0
    while drawn < dpf and tqlen > 0 and tcnt < mtls do
        local slot = pop()
        if not slot then
            break
        end
        pcall(sptrls, slot[1], slot[2], slot[3])
        drawn = drawn + 1
        if os.clock() - started > bud then
            break
        end
    end
    if drawn > 0 and os.clock() - started > bud then
        tpaus = os.clock() + 0.4
    end
end)

local mhit = rps:WaitForChild("MeleeStorage"):WaitForChild("Events"):WaitForChild("Hit")
local mswg = rps:WaitForChild("MeleeStorage"):WaitForChild("Events"):WaitForChild("Swing")
local gshot = rps:WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Shoot")
local ghit = rps:WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Hit")
local rlev = rps:WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Reload")
local dmev = rps:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Damage")
local rgev = rps:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Ragdoll")
local stev = rps:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Stamina")

local npcf = workspace:WaitForChild("NPCs")
local chrf = workspace:WaitForChild("Chars")
local atkf = workspace:WaitForChild("ActiveTasks")

local fgui = Instance.new("ScreenGui")
fgui.Name = "fovcircle"
fgui.IgnoreGuiInset = true
fgui.DisplayOrder = 999999
fgui.ResetOnSpawn = false
fgui.Parent = cg

local ffrm = Instance.new("Frame")
ffrm.AnchorPoint = Vector2.new(0.5, 0.5)
ffrm.Position = UDim2.new(0.5, 0, 0.5, 0)
ffrm.Size = UDim2.fromOffset(fovs * 2, fovs * 2)
ffrm.BackgroundTransparency = 1
ffrm.BorderSizePixel = 0
ffrm.Visible = false
ffrm.Parent = fgui

local fcrn = Instance.new("UICorner")
fcrn.CornerRadius = UDim.new(0.5, 0)
fcrn.Parent = ffrm

local fstk = Instance.new("UIStroke")
fstk.Color = Color3.fromRGB(255, 255, 255)
fstk.Thickness = 1
fstk.Transparency = 0
fstk.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
fstk.Parent = ffrm

local snap = Drawing.new("Line")
snap.Visible = false
snap.Color = Color3.fromRGB(255, 255, 255)
snap.Thickness = 1.5
snap.Transparency = 1
snap.From = Vector2.new(cam0.ViewportSize.X / 2, cam0.ViewportSize.Y / 2)

cam0:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    local center = Vector2.new(cam0.ViewportSize.X / 2, cam0.ViewportSize.Y / 2)
    snap.From = center
end)

local safelog = {}
local function safecall(fn, name)
    local ok, err = pcall(fn)
    if not ok and not safelog[name] then
        safelog[name] = true
        warn("[停电v1.3] 功能[" .. name .. "]出现一次错误(已自动抑制): " .. tostring(err))
    end
    return ok
end

local ccfn = (type(checkcaller) == "function") and checkcaller or function()
    return true
end

local function valid(object)
    if not object or not object:IsA("Model") then
        return false
    end
    if object == lplr.Character then
        return false
    end
    if object.Name == lplr.Name then
        return false
    end
    local humanoid = object:FindFirstChildOfClass("Humanoid")
    local root = object:FindFirstChild("HumanoidRootPart")
    local head = object:FindFirstChild("Head")
    if not humanoid or not root or not head or humanoid.Health <= 0 then
        return false
    end
    if object:FindFirstChild("ForceField") then
        return false
    end
    return true
end

local function lchar()
    local ch = lplr.Character
    if ch and ch.Parent == chrf then
        return ch
    end
    for _, child in ipairs(chrf:GetChildren()) do
        if child:IsA("Model") and child.Name == lplr.Name then
            return child
        end
    end
    return ch
end

local function scnpc(parent, pool)
    if not parent then
        return
    end
    local children = parent:GetChildren()
    for i = 1, #children do
        local obj = children[i]
        if valid(obj) then
            table.insert(pool, obj)
        end
        if obj:IsA("Folder") or obj:IsA("Model") or obj:IsA("Configuration") then
            scnpc(obj, pool)
        end
    end
end

local pcache = { players = {}, npcs = {}, all = {}, at = 0 }

local function rpool()
    local players = {}
    for _, player in ipairs(plrs:GetPlayers()) do
        if player ~= lplr and player.Character and valid(player.Character) then
            table.insert(players, player.Character)
        end
    end
    local npcs = {}
    local custom = npcf:FindFirstChild("Custom")
    if custom then
        for _, obj in ipairs(custom:GetChildren()) do
            if valid(obj) then
                table.insert(npcs, obj)
            end
        end
    end
    local hostile = npcf:FindFirstChild("Hostile")
    if hostile then
        for _, obj in ipairs(hostile:GetChildren()) do
            if valid(obj) then
                table.insert(npcs, obj)
            end
        end
    end
    local location = atkf:FindFirstChild("Location")
    if location then
        scnpc(location, npcs)
    end
    local all = {}
    for _, v in ipairs(players) do
        table.insert(all, v)
    end
    for _, v in ipairs(npcs) do
        table.insert(all, v)
    end
    pcache.players = players
    pcache.npcs = npcs
    pcache.all = all
end

local function gpool(kind)
    local now = os.clock()
    if now - pcache.at >= 0.15 then
        pcache.at = now
        rpool()
    end
    if kind == "npcs" then
        return pcache.npcs
    end
    if kind == "all" then
        return pcache.all
    end
    return pcache.players
end

local function isvis(startpos, targetpos, targetinst, lch)
    local direction = targetpos - startpos
    local rpms = RaycastParams.new()
    rpms.FilterType = Enum.RaycastFilterType.Exclude
    rpms.FilterDescendantsInstances = { lch, cg }
    rpms.IgnoreWater = true
    local result = workspace:Raycast(startpos, direction, rpms)
    if result then
        if result.Instance:IsDescendantOf(targetinst) then
            return true
        end
        return false
    end
    return true
end

local function gtp(character)
    if not character then
        return nil
    end
    if hpart == "Head" then
        return character:FindFirstChild("Head")
    elseif hpart == "Torso" then
        return character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("HumanoidRootPart")
    elseif hpart == "Left Arm" then
        return character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftUpperArm") or character:FindFirstChild("LeftHand")
    elseif hpart == "Right Arm" then
        return character:FindFirstChild("Right Arm") or character:FindFirstChild("RightUpperArm") or character:FindFirstChild("RightHand")
    elseif hpart == "Left Leg" then
        return character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("LeftFoot")
    elseif hpart == "Right Leg" then
        return character:FindFirstChild("Right Leg") or character:FindFirstChild("RightLowerLeg") or character:FindFirstChild("RightFoot")
    elseif hpart == "Random" then
        local parts = {}
        for _, pn in ipairs({ "Head", "Torso", "UpperTorso", "HumanoidRootPart", "Left Arm", "Right Arm" }) do
            local p = character:FindFirstChild(pn)
            if p then
                table.insert(parts, p)
            end
        end
        if #parts > 0 then
            return parts[math.random(1, #parts)]
        end
    end
    return character:FindFirstChild("HumanoidRootPart")
end

local function gclose(maxdist, kind)
    local closest = nil
    local sdist = maxdist or math.huge
    local lch = lchar()
    if not lch then
        return nil
    end
    local lroot = lch:FindFirstChild("HumanoidRootPart")
    if not lroot then
        return nil
    end
    local pool = gpool(kind)
    for _, object in ipairs(pool) do
        local troot = object:FindFirstChild("HumanoidRootPart")
        if troot then
            local distance = (lroot.Position - troot.Position).Magnitude
            if distance < sdist then
                sdist = distance
                closest = object
            end
        end
    end
    return closest
end

local function gmag()
    local lch = lchar()
    if lch then
        local gunstatus = lch:FindFirstChild("GunStatus", true)
        if gunstatus then
            local matt = gunstatus:GetAttribute("Magazine")
            if matt then
                return matt
            end
            local magz = gunstatus:FindFirstChild("Magazine")
            if magz and (magz:IsA("ValueBase") or magz:IsA("NumberValue") or magz:IsA("IntValue")) then
                return magz.Value
            end
        end
    end
    return nil
end

local function ggst()
    local ch = lchar()
    if not ch then
        return nil
    end
    local tool = ch:FindFirstChildOfClass("Tool")
    if tool then
        local gunstatus = tool:FindFirstChild("GunStatus")
        if gunstatus then
            return gunstatus
        end
    end
    return ch:FindFirstChild("GunStatus", true)
end

local function gori()
    local ch = lchar()
    if not ch then
        return nil
    end
    local tool = ch:FindFirstChildOfClass("Tool")
    local model = nil
    if tool then
        model = tool:FindFirstChild("ServerGunModel") or tool:FindFirstChild("ViewModel")
    end
    if not model then
        model = ch:FindFirstChild("ServerGunModel")
    end
    if model then
        local wroot = model:FindFirstChild("WeaponRootPart", true)
        if wroot then
            local muzzle = wroot:FindFirstChild("Muzzle", true)
            if muzzle then
                if muzzle:IsA("BasePart") then
                    return muzzle.Position
                end
                if muzzle:IsA("Attachment") then
                    return muzzle.WorldPosition
                end
            end
            if wroot:IsA("BasePart") then
                return wroot.Position
            end
        end
    end
    if not tool and not model then
        return nil
    end
    local head = ch:FindFirstChild("Head")
    if head then
        return head.Position
    end
    local root = ch:FindFirstChild("HumanoidRootPart")
    if root then
        return root.Position
    end
    return nil
end

local function phit(pos)
    local part = Instance.new("Part")
    part.Size = Vector3.new(0.1, 0.1, 0.1)
    part.Transparency = 1
    part.CanCollide = false
    part.Anchored = true
    part.Position = pos
    part.Parent = wsp
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://17148249625"
    sound.Volume = 1
    sound.Parent = part
    sound:Play()
    sound.Ended:Connect(function()
        part:Destroy()
    end)
end

local function hbeam(a1, a2, w, cseq, trans, texture, texlen)
    local beam = Instance.new("Beam")
    beam.Attachment0 = a1
    beam.Attachment1 = a2
    beam.Color = cseq
    beam.LightEmission = 0.35
    beam.LightInfluence = 0
    beam.Width0 = w
    beam.Width1 = w
    beam.FaceCamera = true
    beam.Segments = 12
    beam.Texture = texture
    beam.TextureMode = Enum.TextureMode.Wrap
    beam.TextureSpeed = 3
    beam.TextureLength = texlen
    beam.Transparency = NumberSequence.new(trans)
    beam.Parent = wsp.Terrain
    return beam
end

local function mball(pos, size, color, trans)
    local ball = Instance.new("Part")
    ball.Size = Vector3.new(size, size, size)
    ball.Shape = Enum.PartType.Ball
    ball.Material = Enum.Material.SmoothPlastic
    ball.Color = color
    ball.Anchored = true
    ball.CanCollide = false
    ball.CanQuery = false
    ball.CanTouch = false
    ball.Transparency = trans
    ball.Position = pos
    ball.Parent = wsp
    return ball
end

local function cbeam(startpos, endpos)
    if not startpos or not endpos then
        return
    end
    local dir = endpos - startpos
    if dir.Magnitude < 0.001 then
        return
    end
    local dirunit = dir.Unit
    local harb = math.abs(dirunit.X) < 0.9 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
    local ht1 = dirunit:Cross(harb).Unit
    local ht2 = dirunit:Cross(ht1).Unit
    local hsegs = 24
    local htw = 2
    local hrad = 0.2
    local function hpt(frac, phase)
        local ang = frac * htw * math.pi * 2 + phase
        local r = hrad * math.sin(math.pi * frac)
        return startpos + dir * frac + ht1 * (math.cos(ang) * r) + ht2 * (math.sin(ang) * r)
    end
    local satts = {}
    local sbeams = {}
    for s = 1, 2 do
        satts[s] = {}
        sbeams[s] = {}
        local phase = (s - 1) * math.pi
        for i = 0, hsegs do
            local att = Instance.new("Attachment")
            att.WorldPosition = hpt(i / hsegs, phase)
            att.Parent = wsp.Terrain
            table.insert(satts[s], att)
        end
        local col = ColorSequence.new(pcol)
        for i = 1, hsegs do
            local beam = hbeam(satts[s][i], satts[s][i + 1], 1, col, 0.05, tex, 0.6)
            beam.LightEmission = 0.9
            table.insert(sbeams[s], beam)
        end
    end
    local impact = mball(endpos, 0.35, dblue, 0)
    local arb = math.abs(dirunit.X) < 0.9 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
    local t1 = dirunit:Cross(arb).Unit
    local t2 = dirunit:Cross(t1).Unit
    for k = 0, 5 do
        local a = k * math.pi / 3
        local sparkdir = t1 * math.cos(a) + t2 * math.sin(a)
        local spark = mball(endpos, 0.12, acct, 0.2)
        local sparkend = endpos + sparkdir * 1.6 + dirunit * 0.4
        tws:Create(spark, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = sparkend, Transparency = 1 }):Play()
        task.delay(0.3, function()
            pcall(function()
                spark:Destroy()
            end)
        end)
    end
    local destroyed = false
    local function dhx()
        if destroyed then
            return
        end
        destroyed = true
        pcall(function()
            impact:Destroy()
        end)
        for s = 1, 2 do
            for _, beam in ipairs(sbeams[s]) do
                pcall(function()
                    beam:Destroy()
                end)
            end
            for _, att in ipairs(satts[s]) do
                pcall(function()
                    att:Destroy()
                end)
            end
        end
    end
    task.spawn(function()
        local rot = 0
        local startat = os.clock()
        local lastat = startat
        while not destroyed and os.clock() - startat < 2.5 do
            local now = os.clock()
            local dt = now - lastat
            lastat = now
            rot = rot + math.pi * 2 * dt / 0.9
            for s = 1, 2 do
                local phase = (s - 1) * math.pi
                for i = 0, hsegs do
                    local att = satts[s][i + 1]
                    if att and att.Parent then
                        att.WorldPosition = hpt(i / hsegs, phase + rot)
                    end
                end
            end
            task.wait(0.03)
        end
    end)
    task.spawn(function()
        task.wait(2)
        local fdur = 0.5
        local fel = 0
        while fel < fdur do
            local dt = task.wait()
            fel = fel + dt
            local alpha = math.clamp(fel / fdur, 0, 1)
            for s = 1, 2 do
                for _, beam in ipairs(sbeams[s]) do
                    if beam and beam.Parent then
                        beam.Transparency = NumberSequence.new(alpha)
                    end
                end
            end
            if impact and impact.Parent then
                impact.Transparency = alpha
            end
        end
        dhx()
    end)
    return dhx
end

local fseq = 0
local function nseqid()
    fseq = fseq + 1
    if fseq > 9998 then
        fseq = 1000
    end
    return fseq
end

local function fguna(part)
    if not part or not part.Parent then
        return
    end
    local origin = gori()
    if not origin then
        return
    end
    local gunstatus = ggst()
    if not gunstatus then
        return
    end
    local mode = gunstatus:GetAttribute("Mode") or 1
    local atype = gunstatus:GetAttribute("AmmoType") or 1
    local aim = CFrame.lookAt(origin, part.Position)
    local sid = nseqid()
    local bid = nseqid()
    gshot:FireServer(origin, aim, mode, atype, sid, bid)
    ghit:FireServer(part, bid)
    local now = os.clock()
    if beon and now - lbat >= 0.2 then
        lbat = now
        local bstart = lstart(nil)
        if typeof(bstart) ~= "Vector3" then
            bstart = origin
        end
        cbeam(bstart, part.Position)
    end
    if hson and now - lhat >= 0.08 then
        lhat = now
        phit(part.Position)
    end
end

local cfgt = {}
local cfgat = 0

local function rcfg()
    cfgt = {}
    local count = 0
    local gcok, gcres = pcall(getgc, true)
    for _, v in ipairs((gcok and type(gcres) == "table") and gcres or {}) do
        if count >= 40 then
            break
        end
        if type(v) == "table" then
            local firing = rawget(v, "Firing")
            if type(firing) == "table" and rawget(firing, "Recoil") ~= nil then
                count = count + 1
                table.insert(cfgt, v)
            end
        end
    end
    cfgat = os.clock()
end

local nrspr = {}
local spl = require(rps:WaitForChild("Mods"):WaitForChild("Spring"))
local sorig = spl.Impulse
spl.Impulse = function(self, impulse)
    if nrcon and nrspr[self] then
        return
    end
    return sorig(self, impulse)
end

local function cspr()
    local state = gmst()
    if not state then
        return
    end
    local springs = rawget(state, "Springs")
    if type(springs) ~= "table" then
        return
    end
    for _, key in ipairs({ "Recoil", "WeaponRecoil", "WeaponKick", "Shake" }) do
        local spring = rawget(springs, key)
        if type(spring) == "table" then
            nrspr[spring] = true
        end
    end
end

local function acfg()
    if not (nrcon or rpmon) then
        return
    end
    if #cfgt == 0 then
        if os.clock() - cfgat < 1 then
            return
        end
        rcfg()
    end
    for _, v in ipairs(cfgt) do
        local firing = rawget(v, "Firing")
        if type(firing) == "table" then
            if nrcon then
                local recoil = rawget(firing, "Recoil")
                if typeof(recoil) == "NumberRange" and (recoil.Min ~= 0 or recoil.Max ~= 0) then
                    firing.Recoil = NumberRange.new(0, 0)
                end
                if rawget(firing, "Shake") ~= 0 then
                    firing.Shake = 0
                end
                if rawget(firing, "Kickback") ~= 0 then
                    firing.Kickback = 0
                end
                if rawget(firing, "AimedKickback") ~= 0 then
                    firing.AimedKickback = 0
                end
            end
            if rpmon then
                if rawget(v, "Automatic") ~= true then
                    v.Automatic = true
                end
                if rawget(firing, "RPM") ~= 9999 then
                    firing.RPM = 9999
                end
            end
        end
    end
end

local fcm = nil
local fcok, fcmods = pcall(getloadedmodules)
for _, mod in ipairs((fcok and type(fcmods) == "table") and fcmods or {}) do
    if mod:IsA("ModuleScript") and mod.Name == "FastCast" then
        local ok, res = pcall(require, mod)
        if ok and type(res) == "table" and type(rawget(res, "Fire")) == "function" then
            fcm = res
            break
        end
    end
end

if fcm then
    local ofc = fcm.Fire
    fcm.Fire = function(self, origin, direction, velocity, behavior, ...)
        if saon and not ccfn() and ctgt and valid(ctgt) then
            if math.random(1, 100) <= hchc then
                local tpart = gtp(ctgt)
                if tpart and typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                    local aimpos = tpart.Position
                    local spd = 0
                    if typeof(velocity) == "number" then
                        spd = velocity
                    elseif typeof(velocity) == "Vector3" then
                        spd = velocity.Magnitude
                    end
                    if spd > 1 then
                        local grav = workspace.Gravity
                        if type(behavior) == "table" and type(behavior.Gravity) == "number" then
                            grav = behavior.Gravity
                        end
                        local tv = Vector3.new()
                        local hrp = ctgt:FindFirstChild("HumanoidRootPart")
                        if hrp and hrp:IsA("BasePart") and typeof(hrp.AssemblyLinearVelocity) == "Vector3" then
                            tv = hrp.AssemblyLinearVelocity
                        end
                        local flt = (aimpos - origin).Magnitude / spd
                        if grav > 0 then
                            for _ = 1, 3 do
                                aimpos = tpart.Position + tv * flt + Vector3.new(0, 0.5 * grav * flt * flt, 0)
                                flt = (aimpos - origin).Magnitude / spd
                            end
                        else
                            aimpos = tpart.Position + tv * flt
                        end
                    end
                    local off = aimpos - origin
                    if off.Magnitude > 0.001 then
                        direction = off.Unit
                    end
                end
            end
        end
        return ofc(self, origin, direction, velocity, behavior, ...)
    end
end

local onm
pcall(function()
onm = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if ccfn() then
        return onm(self, ...)
    end
    if method ~= "FireServer" and method ~= "InvokeServer" then
        if method == "GetAttribute" and infsta then
            local name = ...
            if name == "Stamina" then
                return 100
            end
        end
        return onm(self, ...)
    end
    if self == dmev then
        if nofd then
            return nil
        end
    elseif self == rgev then
        if norg then
            return nil
        end
    elseif self == stev then
        if infsta then
            return nil
        end
    end
    return onm(self, ...)
end)
end)

local ltupd = 0

local function utgt()
    local now = os.clock()
    if now - ltupd < 0.2 then
        return
    end
    ltupd = now
    local cam = wsp.CurrentCamera
    if not cam then
        return
    end
    local closest, dist = nil, math.huge
    local cpos = cam.CFrame.Position
    local ctr = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local pool = gpool(stgt)
    for _, c in ipairs(pool) do
        local head = c:FindFirstChild("Head")
        local hum = c:FindFirstChildOfClass("Humanoid")
        if head and hum and hum.Health > 0 then
            local spos, onscr = cam:WorldToViewportPoint(head.Position)
            if onscr then
                local fdist = (Vector2.new(spos.X, spos.Y) - ctr).Magnitude
                if fdist <= fovs then
                    if wchk then
                        local lch = lchar()
                        if not isvis(cpos, head.Position, c, lch) then
                            continue
                        end
                    end
                    if fdist < dist then
                        dist = fdist
                        closest = c
                    end
                end
            end
        end
    end
    ctgt = closest
end

local avis = {}
local lmel = 0
local vacc = 0

local function usta()
    local ch = lchar()
    if ch and ch:GetAttribute("Stamina") ~= 100 then
        ch:SetAttribute("Stamina", 100)
    end
end

local function umel()
    local now = os.clock()
    if now - lmel < 0.02 then
        return
    end
    lmel = now
    local lch = lchar()
    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
    if not lroot then
        return
    end
    local pool = gpool(rtgt)
    for _, object in ipairs(pool) do
        local head = object:FindFirstChild("Head")
        local troot = object:FindFirstChild("HumanoidRootPart")
        if head and troot then
            local pos = troot.Position
            if (lroot.Position - pos).Magnitude <= 22 then
                task.spawn(function()
                    pcall(function()
                        mswg:InvokeServer()
                        mhit:FireServer(head, vector.create(pos.X, pos.Y, pos.Z))
                    end)
                end)
            end
        end
    end
end

local function uvis()
    local aats = {}
    local lch = lchar()
    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
    if vizon and lroot then
        if meon then
            local pool = gpool(rtgt)
            for _, object in ipairs(pool) do
                local troot = object:FindFirstChild("HumanoidRootPart")
                local hum = object:FindFirstChildOfClass("Humanoid")
                if troot and hum and hum.Health > 0 then
                    if (lroot.Position - troot.Position).Magnitude <= 22 then
                        aats[object] = hum
                    end
                end
            end
        end
        if gunon and not meon then
            local target = gclose(nil, rtgt)
            if target and valid(target) then
                local hum = target:FindFirstChildOfClass("Humanoid")
                local root = target:FindFirstChild("HumanoidRootPart")
                if hum and root and isvis(lroot.Position, root.Position, target, lch) then
                    aats[target] = hum
                end
            end
        end
    end
    for ch, _ in pairs(avis) do
        if not aats[ch] then
            if avis[ch].highlight then
                pcall(function()
                    avis[ch].highlight:Destroy()
                end)
            end
            if avis[ch].billboard then
                pcall(function()
                    avis[ch].billboard:Destroy()
                end)
            end
            avis[ch] = nil
        end
    end
    for ch, hum in pairs(aats) do
        local hl = avis[ch] and avis[ch].highlight
        if not hl or hl.Parent ~= cg or not hl:IsDescendantOf(cg) then
            if hl then
                pcall(function()
                    hl:Destroy()
                end)
            end
            hl = Instance.new("Highlight")
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = Color3.fromRGB(255, 0, 0)
            hl.Adornee = ch
            hl.Parent = cg
            if not avis[ch] then
                avis[ch] = {}
            end
            avis[ch].highlight = hl
        end
        hl.Adornee = ch
        local bb = avis[ch] and avis[ch].billboard
        local head = ch:FindFirstChild("Head")
        if head then
            if not bb or bb.Parent ~= cg or not bb:IsDescendantOf(cg) then
                if bb then
                    pcall(function()
                        bb:Destroy()
                    end)
                end
                bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 100, 0, 30)
                bb.AlwaysOnTop = true
                bb.StudsOffset = Vector3.new(0, 2, 0)
                bb.Adornee = head
                local tl = Instance.new("TextLabel")
                tl.Size = UDim2.new(1, 0, 1, 0)
                tl.BackgroundTransparency = 1
                tl.TextColor3 = Color3.fromRGB(255, 0, 0)
                tl.TextSize = 14
                tl.Font = Enum.Font.SourceSansBold
                tl.Parent = bb
                bb.Parent = cg
                if not avis[ch] then
                    avis[ch] = {}
                end
                avis[ch].billboard = bb
            end
            bb.Adornee = head
            bb.TextLabel.Text = math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
        end
    end
end

local function usnap()
    local cam = wsp.CurrentCamera
    if saon and saviz and ctgt and valid(ctgt) and cam then
        local tpart = gtp(ctgt)
        if tpart then
            local vec, onscr = cam:WorldToViewportPoint(tpart.Position)
            if onscr then
                local ctr = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                if (Vector2.new(vec.X, vec.Y) - ctr).Magnitude <= fovs then
                    snap.To = Vector2.new(vec.X, vec.Y)
                    snap.Visible = true
                    return
                end
            end
        end
    end
    snap.Visible = false
end

rsv.Heartbeat:Connect(function(dt)
    if infsta then
        safecall(usta, "无限体力")
    end
    if saon then
        safecall(utgt, "自动索敌")
    end
    if meon then
        safecall(umel, "近战范围")
    end
    safecall(usnap, "瞄准指示")
    vacc = vacc + dt
    if vacc >= 0.1 then
        vacc = 0
        safecall(uvis, "敌人可视化")
    end
end)

task.spawn(function()
    while true do
        task.wait(rfd)
        pcall(function()
            if gunon and not rld then
                local ammo = gmag()
                if ammo == nil or ammo > 0 then
                    local lch = lchar()
                    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
                    if lroot then
                        local target = gclose(nil, rtgt)
                        if target and valid(target) then
                            local part = gtp(target)
                            if part and isvis(lroot.Position, part.Position, target, lch) then
                                pcall(fguna, part)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

local rldt = 0
task.spawn(function()
    while true do
        task.wait(0.1)
        pcall(function()
            if gunon then
                local ammo = gmag()
                if ammo ~= nil then
                    if ammo <= 0 then
                        if not rld then
                            rld = true
                            rldt = os.clock()
                            task.spawn(function()
                                pcall(function()
                                    rlev:InvokeServer()
                                end)
                            end)
                        elseif os.clock() - rldt > 6 then
                            rldt = os.clock()
                            task.spawn(function()
                                pcall(function()
                                    rlev:InvokeServer()
                                end)
                            end)
                        end
                    else
                        rld = false
                    end
                end
            else
                rld = false
            end
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.2)
        pcall(function()
            local state = gmst()
            local eid = state and rawget(state, "EquipID")
            if eid ~= leid then
                leid = eid
                cfgt = {}
                if nrcon then
                    cspr()
                end
            end
            if rpmon or nrcon then
                acfg()
            end
        end)
    end
end)

local rotf = false
local rotc

local tpw = false
local tpws = 30

local pesp = false
local shn = false
local shd = false
local pgs = {}

local function cpgui(plr)
    if plr == lplr then
        return
    end
    local ch = plr.Character
    if not ch then
        return
    end
    local head = ch:FindFirstChild("Head")
    if not head then
        return
    end
    local bbg = Instance.new("BillboardGui")
    bbg.Adornee = head
    bbg.Size = UDim2.new(0, 120, 0, 18)
    bbg.StudsOffset = Vector3.new(0, 3.8, 0)
    bbg.AlwaysOnTop = true
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.new(0, 0, 0)
    bg.BackgroundTransparency = 0.5
    bg.BorderSizePixel = 0
    local crn = Instance.new("UICorner")
    crn.CornerRadius = UDim.new(0, 6)
    crn.Parent = bg
    bg.Parent = bbg
    local nlbl = Instance.new("TextLabel")
    nlbl.Size = UDim2.new(0.45, 0, 1, 0)
    nlbl.Position = UDim2.new(0, 0, 0, 0)
    nlbl.BackgroundTransparency = 1
    nlbl.TextColor3 = Color3.new(1, 1, 0.8)
    nlbl.TextScaled = false
    nlbl.TextSize = 12
    nlbl.Font = Enum.Font.GothamBold
    nlbl.Text = plr.DisplayName
    nlbl.TextXAlignment = Enum.TextXAlignment.Left
    nlbl.TextTruncate = Enum.TextTruncate.AtEnd
    nlbl.TextWrapped = false
    nlbl.Parent = bbg
    local dlbl = Instance.new("TextLabel")
    dlbl.Size = UDim2.new(0.45, 0, 1, 0)
    dlbl.Position = UDim2.new(0.5, 0, 0, 0)
    dlbl.BackgroundTransparency = 1
    dlbl.TextColor3 = Color3.new(0.6, 0.9, 1)
    dlbl.TextScaled = false
    dlbl.TextSize = 11
    dlbl.Font = Enum.Font.Gotham
    dlbl.Text = ""
    dlbl.TextXAlignment = Enum.TextXAlignment.Left
    dlbl.Parent = bbg
    nlbl.Visible = shn
    dlbl.Visible = shd
    bbg.Enabled = shn or shd
    bbg.Parent = head
    pgs[plr] = {
        billboard = bbg,
        nlbl = nlbl,
        dlbl = dlbl
    }
end

local function udist()
    local mch = lplr.Character
    if not mch then
        return
    end
    local mroot = mch:FindFirstChild("HumanoidRootPart") or mch.PrimaryPart
    if not mroot then
        return
    end
    for plr, data in pairs(pgs) do
        local ch = plr.Character
        if ch then
            local troot = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
            if troot then
                local dist = (mroot.Position - troot.Position).Magnitude
                data.dlbl.Text = string.format("%.0fm", dist)
            end
        end
    end
end

local function opadd(plr)
    if plr == lplr then
        return
    end
    plr.CharacterAdded:Connect(function(ch)
        ch:WaitForChild("Head")
        task.wait(0.1)
        cpgui(plr)
    end)
    if plr.Character then
        cpgui(plr)
    end
end

local function oprem(plr)
    local data = pgs[plr]
    if data then
        data.billboard:Destroy()
        pgs[plr] = nil
    end
end

for _, plr in ipairs(plrs:GetPlayers()) do
    opadd(plr)
end
plrs.PlayerAdded:Connect(opadd)
plrs.PlayerRemoving:Connect(oprem)

rsv.Heartbeat:Connect(function()
    if shd then
        safecall(udist, "玩家信息")
    end
end)

local nclp = false
local nclc

local function sccol(character, state)
    for _, v in ipairs(character:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = state
        end
    end
end

local function encl()
    local character = lplr.Character
    if not character then
        return
    end
    sccol(character, false)
    if nclc then
        nclc:Disconnect()
    end
    nclc = rsv.Stepped:Connect(function()
        if not nclp then
            return
        end
        local ch = lplr.Character
        if ch then
            for _, v in ipairs(ch:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end)
end

local function dscl()
    if nclc then
        nclc:Disconnect()
        nclc = nil
    end
    local character = lplr.Character
    if character then
        sccol(character, true)
    end
end

lplr.CharacterAdded:Connect(function()
    if nclp then
        task.wait(0.2)
        encl()
    end
end)

local oht = {}
local prc
local hbc

local function mtgt(option)
    local choice = type(option) == "table" and option[1] or option
    if choice == "npc" or choice == "NPC" or choice == "NPCs" then
        return "npcs"
    end
    if choice == "全部" or choice == "All" then
        return "all"
    end
    return "players"
end

lgrp:Input({
    Name = "自定义ui开关键/custom ui switch",
    Desc = "回车或失焦后生效",
    Default = "RightControl",
    Placeholder = "输入开关键",
    Icon = "keyboard",
    ClearTextOnFocus = false,
    Flag = "UiToggleKey",
    Callback = function(value)
        local key = string.upper(tostring(value))
        if Enum.KeyCode[key] then
            pcall(function()
                win:SetKeybind(key)
            end)
        end
    end
})

lgrp:CreateButton({
    Name = "汉化飞行",
    Callback = function()
        loadstring("\108\111\97\100\115\116\114\105\110\103\40\103\97\109\101\58\72\116\116\112\71\101\116\34\104\116\116\112\115\58\47\47\112\97\115\116\101\98\105\110\46\99\111\109\47\114\97\119\47\83\76\120\100\97\75\112\119\34\41\40\41\10")()
    end
})

lgrp:CreateToggle({
    Name = "旋转",
    CurrentValue = false,
    Flag = "RotateFast",
    Callback = function(state)
        rotf = state
        if rotc then
            rotc:Disconnect()
        end
        if rotf then
            rotc = rsv.RenderStepped:Connect(function()
                local character = lplr.Character
                if character and character:FindFirstChild("HumanoidRootPart") then
                    character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(90), 0)
                end
            end)
        end
    end
})

lgrp:CreateToggle({
    Name = "速度",
    CurrentValue = false,
    Flag = "TpWalk",
    Callback = function(state)
        tpw = state
        if state then
            spawn(function()
                while tpw do
                    local chr = lplr.Character or lplr.CharacterAdded:Wait()
                    local hrp = chr:FindFirstChild("HumanoidRootPart")
                    local hum = chr:FindFirstChildWhichIsA("Humanoid")
                    local delta = rsv.Heartbeat:Wait()
                    if hrp and hum and hum.MoveDirection.Magnitude > 0 then
                        hrp.CFrame = hrp.CFrame + (hum.MoveDirection * tpws * delta)
                    end
                end
            end)
        end
    end
})

lgrp:CreateSlider({
    Name = "速度调节",
    Range = { 0, 100 },
    Increment = 1,
    CurrentValue = tpws,
    Flag = "TpWalkSpeed",
    Callback = function(value)
        tpws = value
    end
})

lgrp:CreateToggle({
    Name = "玩家透视",
    CurrentValue = false,
    Flag = "PlayerEsp",
    Callback = function(state)
        pesp = state
        if pesp then
            local function aphl(parent, ocol)
                if parent:FindFirstChild("_KanlHL") then
                    return
                end
                local hl = Instance.new("Highlight")
                hl.Name = "_KanlHL"
                hl.FillTransparency = 1
                hl.OutlineTransparency = 0
                hl.OutlineColor = ocol
                hl.FillColor = ocol
                hl.Adornee = parent
                hl.Parent = parent
            end
            local function apesp(plr)
                if plr == lplr then
                    return
                end
                local function onchr(ch)
                    if pesp then
                        aphl(ch, Color3.fromRGB(0, 255, 0))
                    end
                end
                if plr.Character then
                    onchr(plr.Character)
                end
                plr.CharacterAdded:Connect(onchr)
            end
            for _, plr in ipairs(plrs:GetPlayers()) do
                apesp(plr)
            end
            plrs.PlayerAdded:Connect(function(plr)
                if pesp then
                    apesp(plr)
                end
            end)
        else
            for _, plr in ipairs(plrs:GetPlayers()) do
                if plr ~= lplr and plr.Character then
                    local hl = plr.Character:FindFirstChild("_KanlHL")
                    if hl then
                        hl:Destroy()
                    end
                end
            end
        end
    end
})

lgrp:CreateToggle({
    Name = "显示玩家名字",
    CurrentValue = false,
    Flag = "ShowName",
    Callback = function(state)
        shn = state
        for _, data in pairs(pgs) do
            data.nlbl.Visible = state
            data.billboard.Enabled = state or shd
        end
    end
})

lgrp:CreateToggle({
    Name = "显示距离",
    CurrentValue = false,
    Flag = "ShowDistance",
    Callback = function(state)
        shd = state
        for _, data in pairs(pgs) do
            data.dlbl.Visible = state
            data.billboard.Enabled = shn or state
        end
        if state then
            udist()
        end
    end
})
local mods = rps:WaitForChild("Mods", 30)
local idb = require(mods:WaitForChild("ItemDatabase", 30))
local tdb = require(mods:WaitForChild("TypeDatabase", 30))

local lson = false
local lsdst = 1000
local lstyp = nil
local lsroot = (typeof(gethui) == "function" and gethui()) or cg
local lsfs = 12
local lswd = 150
local lsint = 0.2
local lshit = true

local lsdef = (tdb.Default and tdb.Default.Color) or ice
local lstier = {
    Tier1 = Color3.fromRGB(215, 215, 215),
    Tier2 = Color3.fromRGB(110, 190, 255),
    Tier3 = Color3.fromRGB(190, 120, 255),
    ["Underground Crate"] = Color3.fromRGB(255, 190, 60),
    FirstAidBox = Color3.fromRGB(255, 120, 140),
}
local lsname = {
    ["Safe"] = "保险箱",
    ["Duffel Bag"] = "行李袋",
    ["Military Crate"] = "军用箱",
    ["Case"] = "手提箱",
    ["First Aid Box"] = "急救箱",
}
local lstn = {
    Gun = "枪械",
    Melee = "近战武器",
    Gear = "装备",
    Healing = "医疗",
    Contraband = "违禁品",
    Consumable = "消耗品",
    Throwable = "投掷物",
    Item = "普通物资",
    Event = "活动",
    Special = "稀有特殊",
    Bounty = "赏金",
    Red = "红色",
    Blue = "蓝色",
    Orange = "橙色",
    Purple = "紫色",
    Green = "绿色",
    Gold = "金色",
    Crimson = "深红",
    Azure = "天蓝",
    White = "白色",
    Dark = "黑色",
}

local function lsHex(col)
    local r = math.floor(math.clamp(col.R, 0, 1) * 255 + 0.5)
    local g = math.floor(math.clamp(col.G, 0, 1) * 255 + 0.5)
    local b = math.floor(math.clamp(col.B, 0, 1) * 255 + 0.5)
    return string.format("%02X%02X%02X", r, g, b)
end

local function lsEsc(txt)
    txt = tostring(txt)
    txt = txt:gsub("&", "&amp;")
    txt = txt:gsub("<", "&lt;")
    txt = txt:gsub(">", "&gt;")
    return txt
end

local function lsNum(num)
    local s = tostring(math.floor(num + 0.5))
    local rv = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (rv:gsub("^,", ""))
end

local function lsItem(nm)
    local inf = idb[nm]
    local typ = inf and inf.Type
    if typ then
        local ent = tdb[typ]
        if ent and ent.Color then
            return typ, ent.Color
        end
    end
    return nil, lsdef
end

local lslist = {}
local lsmap = {}
local lsseen = {}
for _, inf in pairs(idb) do
    local typ = inf.Type
    if typ and not lsseen[typ] then
        local ent = tdb[typ]
        if ent and ent.Color then
            lsseen[typ] = true
            table.insert(lslist, typ)
        end
    end
end
table.sort(lslist, function(a, b)
    local oa = (tdb[a] and tdb[a].Order) or 99
    local ob = (tdb[b] and tdb[b].Order) or 99
    if oa == ob then
        return a < b
    end
    return oa < ob
end)

local lsopts = {}
for _, typ in ipairs(lslist) do
    local lbl = lstn[typ] or typ
    if not lsmap[lbl] then
        lsmap[lbl] = typ
        table.insert(lsopts, lbl)
    end
end
if #lsopts == 0 then
    table.insert(lsopts, "全部")
end

lgrp:CreateToggle({
    Name = "透视物资",
    CurrentValue = false,
    Flag = "LootSenseEnabled",
    Callback = function(value)
        lson = value and true or false
    end,
})

lgrp:CreateSlider({
    Name = "物资透视距离",
    Range = { 100, 10000 },
    Increment = 10,
    CurrentValue = 1000,
    Suffix = " studs",
    Flag = "LootSenseDistance",
    Callback = function(value)
        lsdst = tonumber(value) or 1000
    end,
})

lgrp:CreateDropdown({
    Name = "仅透视物资品质",
    Options = lsopts,
    MultipleOptions = true,
    CurrentOption = {},
    Flag = "LootSenseQuality",
    Callback = function(options)
        local set = nil
        if type(options) == "table" then
            for _, lbl in ipairs(options) do
                local typ = lsmap[lbl]
                if typ then
                    set = set or {}
                    set[typ] = true
                end
            end
        elseif type(options) == "string" then
            local typ = lsmap[options]
            if typ then
                set = { [typ] = true }
            end
        end
        lstyp = set
    end,
})

local lsold = lsroot:FindFirstChild("LootSense")
if lsold then
    lsold:Destroy()
end

local lsgui = Instance.new("ScreenGui")
lsgui.Name = "LootSense"
lsgui.ResetOnSpawn = false
lsgui.IgnoreGuiInset = true
lsgui.ZIndexBehavior = Enum.ZIndexBehavior.Global
lsgui.DisplayOrder = 999
lsgui.Parent = lsroot

local lsb = {}
local lsc = {}

local function lsText(lb, rec)
    local fld = lb:FindFirstChild("LootTable")
    local pool = fld and fld:GetAttribute("LootPool")
    local disp = fld and fld:GetAttribute("LootName")
    if not disp then
        disp = lb.Parent and lb.Parent.Name or "物资"
    end
    disp = lsname[disp] or tostring(disp)

    local cnt, ord = {}, {}
    if fld then
        for _, chd in ipairs(fld:GetChildren()) do
            if chd:IsA("ValueBase") then
                local typ = lsItem(chd.Name)
                if lstyp == nil or (typ ~= nil and lstyp[typ]) then
                    if not cnt[chd.Name] then
                        cnt[chd.Name] = 0
                        table.insert(ord, chd.Name)
                    end
                    cnt[chd.Name] += 1
                end
            end
        end
    end

    if #ord > 0 then
        rec.had = true
    end

    local opd = fld and fld:GetAttribute("Opened") == true
    local hid = lshit and #ord == 0 and (opd or rec.had == true)

    local blk = {
        '<font color="#' .. lsHex(lstier[pool] or ice) .. '">[' .. lsEsc(disp) .. "]</font>",
    }

    if #ord > 0 then
        local lns = {}
        for _, nm in ipairs(ord) do
            local _, col = lsItem(nm)
            local ln = '<font color="#' .. lsHex(col) .. '">' .. lsEsc(nm) .. "</font>"
            if cnt[nm] > 1 then
                ln ..= " x" .. cnt[nm]
            end
            table.insert(lns, ln)
        end
        table.insert(blk, table.concat(lns, "\n"))
    end

    if fld then
        local mny = {}
        local csh = fld:GetAttribute("Cash") or 0
        local val = fld:GetAttribute("Valuables") or 0
        if csh > 0 then
            table.insert(mny, '<font color="#65FF54">$' .. lsNum(csh) .. "</font>")
        end
        if val > 0 then
            table.insert(mny, '<font color="#FFE23E">$' .. lsNum(val) .. "</font>")
        end
        if #mny > 0 then
            table.insert(blk, table.concat(mny, "  "))
        end
    end

    return table.concat(blk, "\n"), hid
end

local function lsUpd(rec)
    if not rec.lb.Parent then
        return
    end
    local ok, txt, hid = pcall(lsText, rec.lb, rec)
    if not ok or hid then
        rec.gui.Enabled = false
        return
    end
    if txt ~= rec.last then
        rec.last = txt
        rec.lbl.Text = txt
        local n = 1
        for _ in string.gmatch(txt, "\n") do
            n += 1
        end
        rec.gui.Size = UDim2.fromOffset(lswd, lsfs * n + 6)
    end
    rec.gui.Enabled = true
end

local function lsReg(lb)
    if lsb[lb] or not lb:IsA("BasePart") then
        return
    end
    local rec = { lb = lb, last = false, had = false }

    local gui = Instance.new("BillboardGui")
    gui.Name = "LootSense"
    gui.Adornee = lb
    gui.AlwaysOnTop = true
    gui.LightInfluence = 0
    gui.ClipsDescendants = false
    gui.Size = UDim2.fromOffset(lswd, lsfs + 6)
    gui.StudsOffsetWorldSpace = Vector3.new(0, 2, 0)
    gui.Enabled = false
    gui.Parent = lsgui

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Info"
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.Text = ""
    lbl.TextSize = lsfs
    lbl.Font = Enum.Font.SourceSansSemibold
    lbl.TextColor3 = ice
    lbl.TextStrokeTransparency = 0.6
    lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.TextWrapped = false
    lbl.RichText = true
    lbl.Parent = gui

    rec.gui = gui
    rec.lbl = lbl
    lsb[lb] = rec
end

local function lsDel(lb)
    local rec = lsb[lb]
    if not rec then
        return
    end
    lsb[lb] = nil
    if rec.gui then
        rec.gui:Destroy()
    end
end

task.spawn(function()
    for _, des in ipairs(wsp:GetDescendants()) do
        if des.Name == "LootBase" and des:IsA("BasePart") then
            pcall(lsReg, des)
        end
    end
end)

table.insert(lsc, wsp.DescendantAdded:Connect(function(ins)
    if ins.Name == "LootBase" and ins:IsA("BasePart") then
        pcall(lsReg, ins)
    elseif ins.Name == "LootTable" and ins.Parent and ins.Parent.Name == "LootBase" then
        pcall(lsReg, ins.Parent)
    end
end))

local lsacc = 0
table.insert(lsc, rsv.RenderStepped:Connect(function(dt)
    lsacc += dt
    if lsacc < lsint then
        return
    end
    lsacc = 0

    if not lson then
        for _, rec in pairs(lsb) do
            if rec.gui then
                rec.gui.Enabled = false
            end
        end
        return
    end

    local chr = lplr.Character
    local rtp = chr and chr:FindFirstChild("HumanoidRootPart")
    local org = rtp and rtp.Position or cam0.CFrame.Position

    for lb, rec in pairs(lsb) do
        if not lb.Parent then
            lsDel(lb)
        elseif (lb.Position - org).Magnitude <= lsdst then
            lsUpd(rec)
        else
            rec.gui.Enabled = false
        end
    end
end))
lgrp:CreateToggle({
    Name = "穿墙",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(state)
        nclp = state
        if state then
            encl()
        else
            dscl()
        end
    end
})

lgrp:CreateToggle({
    Name = "秒互动",
    CurrentValue = false,
    Flag = "InstantPrompt",
    Callback = function(state)
        if state then
            for _, prompt in pairs(workspace:GetDescendants()) do
                if prompt:IsA("ProximityPrompt") then
                    if not oht[prompt] then
                        oht[prompt] = prompt.HoldDuration
                    end
                    prompt.HoldDuration = 0
                end
            end
            prc = workspace.DescendantAdded:Connect(function(obj)
                if obj:IsA("ProximityPrompt") then
                    if not oht[obj] then
                        oht[obj] = obj.HoldDuration
                    end
                    obj.HoldDuration = 0
                end
            end)
            hbc = rsv.Heartbeat:Connect(function()
                for prompt, _ in pairs(oht) do
                    if prompt and prompt.Parent then
                        prompt.HoldDuration = 0
                    end
                end
            end)
        else
            if prc then
                prc:Disconnect()
            end
            if hbc then
                hbc:Disconnect()
            end
            for prompt, original in pairs(oht) do
                if prompt and prompt.Parent then
                    prompt.HoldDuration = original
                end
            end
        end
    end
})

lgrp:CreateToggle({
    Name = "无限体力",
    CurrentValue = false,
    Flag = "InfStamina",
    Callback = function(state)
        infsta = state
    end
})

lgrp:CreateToggle({
    Name = "极速射速",
    CurrentValue = false,
    Flag = "GcRpm",
    Callback = function(state)
        rpmon = state
        if state then
            rcfg()
        end
        acfg()
    end
})

lgrp:CreateToggle({
    Name = "无后座力",
    CurrentValue = false,
    Flag = "GcNorecoil",
    Callback = function(state)
        nrcon = state
        if state then
            cspr()
            rcfg()
        end
        acfg()
    end
})

lgrp:CreateToggle({
    Name = "免疫跌落伤害",
    CurrentValue = false,
    Flag = "NoFallDamage",
    Callback = function(state)
        nofd = state
    end
})

lgrp:CreateToggle({
    Name = "免疫布娃娃状态",
    CurrentValue = false,
    Flag = "NoRagdoll",
    Callback = function(state)
        norg = state
    end
})

ogrp:CreateToggle({
    Name = "弹道可视化",
    CurrentValue = false,
    Flag = "Trajectory",
    Callback = function(state)
        tron = state
        if not state and not otron then
            clrtrls()
        end
    end
})

ogrp:CreateToggle({
    Name = "可视化别人弹道",
    CurrentValue = false,
    Flag = "OthersTrajectory",
    Callback = function(state)
        otron = state
        if not state and not tron then
            clrtrls()
        end
    end
})

rgrp:CreateToggle({
    Name = "近战光环",
    CurrentValue = false,
    Flag = "MeleeAura",
    Callback = function(state)
        meon = state
    end
})

rgrp:CreateToggle({
    Name = "ragebot",
    CurrentValue = false,
    Flag = "Ragebot",
    Callback = function(state)
        gunon = state
        if not state then
            rld = false
        end
    end
})

rgrp:CreateSlider({
    Name = "ragebot射击间隔(秒)",
    Range = { 0.01, 2 },
    Increment = 0.01,
    CurrentValue = 0.05,
    Flag = "RageFireDelay",
    Callback = function(value)
        rfd = math.clamp(value, 0.01, 2)
    end
})

rgrp:CreateToggle({
    Name = "攻击目标可视化",
    CurrentValue = false,
    Flag = "TargetVisuals",
    Callback = function(state)
        vizon = state
    end
})

rgrp:CreateDropdown({
    Name = "选择目标",
    Options = { "玩家", "npc", "全部" },
    CurrentOption = "玩家",
    AllowNone = false,
    Flag = "RageTarget",
    Callback = function(option)
        rtgt = mtgt(option)
    end
})

rgrp:CreateToggle({
    Name = "ragebot可视化弹道",
    CurrentValue = true,
    Flag = "Beam",
    Callback = function(state)
        beon = state
    end
})

rgrp:CreateToggle({
    Name = "打击音效",
    CurrentValue = true,
    Flag = "HitSound",
    Callback = function(state)
        hson = state
    end
})

agrp:CreateToggle({
    Name = "子追",
    CurrentValue = false,
    Flag = "SilentAim",
    Callback = function(state)
        saon = state
        ffrm.Visible = state
        if state then
            utgt()
        else
            ctgt = nil
        end
    end
})

agrp:CreateToggle({
    Name = "子追可视化目标",
    CurrentValue = false,
    Flag = "SilentAimVisuals",
    Callback = function(state)
        saviz = state
    end
})

agrp:CreateToggle({
    Name = "掩体检测",
    CurrentValue = false,
    Flag = "WallCheck",
    Callback = function(state)
        wchk = state
    end
})

agrp:CreateDropdown({
    Name = "子追部位",
    Options = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Random" },
    CurrentOption = "Head",
    AllowNone = false,
    Flag = "HitPart",
    Callback = function(name)
        hpart = name
    end
})

agrp:CreateSlider({
    Name = "子追命中几率",
    Range = { 0, 100 },
    Increment = 1,
    CurrentValue = 100,
    Flag = "HitChance",
    Callback = function(value)
        hchc = value
    end
})

agrp:CreateSlider({
    Name = "子追fov大小调整",
    Range = { 10, 500 },
    Increment = 1,
    CurrentValue = 100,
    Flag = "FovSize",
    Callback = function(value)
        fovs = value
        ffrm.Size = UDim2.fromOffset(value * 2, value * 2)
    end
})

agrp:CreateDropdown({
    Name = "目标类型",
    Options = { "玩家", "npc", "全部" },
    CurrentOption = "玩家",
    AllowNone = false,
    Flag = "SilentTarget",
    Callback = function(option)
        stgt = mtgt(option)
    end
})

stab:CreateConfigManager({ Name = "Configs", Side = "Left" })
stab:CreateThemeManager({ Name = "Themes", Side = "Right" })

task.spawn(function()
    pcall(function()
        if type(getconnections) ~= "function" then
            return
        end
        local rsvc = game:GetService("RunService")
        local fixed = 0
        for attempt = 1, 3 do
            for _, sig in ipairs({ rsvc.Heartbeat, rsvc.RenderStepped }) do
                for _, conn in ipairs(getconnections(sig)) do
                    local fn = conn.Function
                    if type(fn) == "function" and conn.Enabled then
                        local oksrc, src = pcall(function()
                            return debug.info(fn, "s")
                        end)
                        if oksrc and type(src) == "string" and src:find("WindShake", 1, true) then
                            local orig = fn
                            conn:Disable()
                            sig:Connect(function(dt)
                                pcall(orig, dt)
                            end)
                            fixed = fixed + 1
                        end
                    end
                end
            end
            if fixed > 0 or attempt >= 3 then
                break
            end
            task.wait(2)
        end
        if fixed > 0 then
        end
    end)
end)
