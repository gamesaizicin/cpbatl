local L = {}
L.plrs = game:GetService("Players")
L.tws = game:GetService("TweenService")
L.rsv = game:GetService("RunService")
L.wsp = game:GetService("Workspace")
L.rps = game:GetService("ReplicatedStorage")
L.cg = game:GetService("CoreGui")
L.lplr = L.plrs.LocalPlayer
L.cam0 = L.wsp.CurrentCamera
L.cyan = Color3.fromRGB(0, 200, 255)
L.acct = Color3.fromRGB(89, 145, 246)
L.dblue = Color3.fromRGB(30, 90, 255)
L.ice = Color3.fromRGB(180, 230, 255)
L.pcol = Color3.fromRGB(100, 95, 245)
L.tex = "rbxassetid://7151778302"

L.tron = false
L.otron = false
L.infsta = false
L.beon = true
L.hson = true
L.rfd = 0.05
L.gunon = false
L.meon = false
L.vizon = false
L.saon = false
L.saviz = false
L.wchk = false
L.hpart = "Head"
L.hchc = 100
L.fovs = 100
L.rld = false
L.rtgt = "players"
L.stgt = "players"
L.ctgt = nil
L.leid = nil
L.rpmon = false
L.nrcon = false
L.nofd = false
L.norg = false
L.mst = nil
L.lbat = 0
L.lhat = 0
L.savizOn = false
L.savizRig = nil
L.savizAng = 0
L.savizSpd = math.rad(30)

L.lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/gamesaizicin/-ui/refs/heads/main/2"))()
L.lib:SetDefaultTheme("Rose")

L.win = L.lib:CreateWindow({
    Name = "停电",
    LoadingSubtitle = "idk",
    ToggleUIKeybind = "K",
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

L.tab = L.win:CreateTab({ Name = "主要功能", Icon = "house" })
L.lgrp = L.tab:AddLeftGroupbox({ Name = "本地修改", Icon = "user" })
L.ogrp = L.tab:AddLeftGroupbox({ Name = "其他", Icon = "list" })
L.rgrp = L.tab:AddRightGroupbox({ Name = "暴力", Icon = "hand-fist" })
L.agrp = L.tab:AddRightGroupbox({ Name = "子追", Icon = "crosshair" })
L.stab = L.win:CreateTab({ Name = "设置", Icon = "settings" })

L.gmst = function()
    if L.mst then
        return L.mst
    end
    local gmok, gmmods = pcall(getloadedmodules)
    for _, mod in ipairs((gmok and type(gmmods) == "table") and gmmods or {}) do
        if mod:IsA("ModuleScript") and mod.Name == "Main" then
            local ok, res = pcall(require, mod)
            if ok and type(res) == "table" and type(rawget(res, "Fire")) == "function" then
                L.mst = res
                return L.mst
            end
        end
    end
    return nil
end

L.qcap = 16
L.dpf = 3
L.mtls = 18
L.tlife = 2.5
L.tps = 12
L.rstep = 6
L.mrays = 36
L.bud = 0.005
L.bwid = 1.6
L.tlen = 0.45
L.tspd = 5
L.moff = 60
L.mlen = 4
L.lcm = Color3.fromRGB(120, 110, 255)
L.lcc = Color3.fromRGB(215, 210, 255)
L.ocm = Color3.fromRGB(255, 60, 60)
L.occ = Color3.fromRGB(255, 205, 200)
L.dbg = false
L.tlogn = 0

L.tfold = Instance.new("Folder")
L.tfold.Name = "BallisticTrails"
L.tfold.Parent = workspace

L.tque, L.tqlen = {}, 0
L.ttrls, L.tcnt = {}, 0
L.twsta, L.twcnt = 0, 0
L.tpaus = 0
L.mcache, L.mckey = nil, nil

L.dlog = function(msg)
    if not L.dbg then
        return
    end
    L.tlogn = L.tlogn + 1
    if L.tlogn <= 20 then
        warn("[BallisticTrail] " .. msg)
    end
end

L.wpos = function(inst)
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

L.fmuz = function(root)
    if not root then
        return nil
    end
    return L.wpos(root:FindFirstChild("Muzzle", true))
end

L.ftip = function(model, lookdir)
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

L.camroots = function()
    local camera = L.wsp.CurrentCamera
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

L.lstart = function(data)
    local camera = L.wsp.CurrentCamera
    local ref = camera and camera.CFrame.Position
    local cands = {}
    local gunmodel = data and data.GunModel
    if typeof(gunmodel) == "Instance" then
        cands[#cands + 1] = { gunmodel, "GunModel" }
    end
    for _, root in ipairs(L.camroots()) do
        cands[#cands + 1] = { root, "CameraViewModel" }
    end
    local ch = L.lplr.Character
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
        local pos = L.fmuz(ent[1])
        if pos then
            if not ref or (pos - ref).Magnitude <= L.moff then
                L.mcache = { muzzle = ent[1]:FindFirstChild("Muzzle", true) }
                L.mckey = ent[2]
                return pos
            end
            L.dlog("skip muzzle from " .. ent[2] .. " offset=" .. string.format("%.1f", (pos - ref).Magnitude))
        end
    end
    local lookdir = camera and camera.CFrame.LookVector or Vector3.new(0, 0, -1)
    for _, ent in ipairs(cands) do
        local pos = L.ftip(ent[1], lookdir)
        if pos and (not ref or (pos - ref).Magnitude <= L.moff) then
            L.mcache = { muzzle = nil }
            L.mckey = ent[2] .. "(front)"
            return pos
        end
    end
    return nil
end

L.ostart = function(data, origin)
    local pos = L.fmuz(data and data.GunModel)
    return pos or origin
end

L.isloc = function(data, origin)
    local ch = L.lplr.Character
    if data then
        if typeof(data.Character) == "Instance" then
            return data.Character == ch
        end
        if typeof(data.Player) == "Instance" then
            return data.Player == L.lplr
        end
    end
    local camera = L.wsp.CurrentCamera
    if camera and typeof(origin) == "Vector3" and (origin - camera.CFrame.Position).Magnitude < 10 then
        return true
    end
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if root and typeof(origin) == "Vector3" and (origin - root.Position).Magnitude < 12 then
        return true
    end
    return false
end

L.push = function(origin, dir, data)
    if L.tqlen >= L.qcap then
        return
    end
    L.tqlen = L.tqlen + 1
    local slot = L.tque[L.tqlen]
    if slot then
        slot[1], slot[2], slot[3] = origin, dir, data
    else
        L.tque[L.tqlen] = { origin, dir, data }
    end
end

L.pop = function()
    if L.tqlen == 0 then
        return nil
    end
    local slot = L.tque[1]
    for i = 2, L.tqlen do
        L.tque[i - 1] = L.tque[i]
    end
    L.tque[L.tqlen] = nil
    L.tqlen = L.tqlen - 1
    return slot
end

L.rparams = RaycastParams.new()
L.rparams.IgnoreWater = true
L.rparams.FilterType = Enum.RaycastFilterType.Exclude
pcall(function()
    L.rparams.CollisionGroup = "RayCasts"
end)

L.bfilter = function(data, shooterchar)
    local filter = { workspace.Debris }
    local lch = L.lplr.Character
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
    for _, root in ipairs(L.camroots()) do
        filter[#filter + 1] = root
    end
    if L.mcache and L.mcache.muzzle then
        local owner = L.mcache.muzzle:FindFirstAncestorOfClass("Model")
        if owner then
            filter[#filter + 1] = owner
        end
    end
    return filter
end

L.simul = function(startpos, dirunit, settings, shooterchar, data)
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
    L.rparams.FilterDescendantsInstances = L.bfilter(data, shooterchar)
    if type(speed) ~= "number" or speed <= 1 then
        local result = workspace:Raycast(startpos, dirunit * maxrange, L.rparams)
        if result and (result.Position - startpos).Magnitude > 0.5 then
            return result.Position
        end
        return startpos + dirunit * L.mlen
    end
    local step = math.min(L.rstep, maxrange)
    local dt = step / speed
    local pos = startpos
    local vel = dirunit * speed
    local traveled = 0
    for _ = 1, math.min(L.mrays, math.ceil(maxrange / step)) do
        local nextpos = pos + vel * dt
        local result = workspace:Raycast(pos, nextpos - pos, L.rparams)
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
    if (pos - startpos).Magnitude < L.mlen then
        pos = startpos + dirunit * L.mlen
    end
    return pos
end

L.tbeam = function(a1, a2, color, w0, w1, trans)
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
    beam.Texture = L.tex
    beam.TextureMode = Enum.TextureMode.Wrap
    beam.TextureLength = L.tlen
    beam.TextureSpeed = L.tspd
    beam.Transparency = NumberSequence.new(trans)
    beam.Parent = L.tfold
    return beam
end

L.dtrls = function(index)
    local trl = L.ttrls[index]
    L.ttrls[index] = L.ttrls[#L.ttrls]
    L.ttrls[#L.ttrls] = nil
    L.tcnt = L.tcnt - 1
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

L.sptrls = function(origin, dir, data)
    if typeof(dir) ~= "Vector3" or dir.Magnitude < 0.0001 then
        return
    end
    local ismine = L.isloc(data, origin)
    if ismine and not L.tron then
        return
    end
    if not ismine and not L.otron then
        return
    end
    local now = os.clock()
    if L.tcnt >= L.mtls then
        return
    end
    if now - L.twsta >= 1 then
        L.twsta = now
        L.twcnt = 0
    end
    if L.twcnt >= L.tps then
        return
    end
    L.twcnt = L.twcnt + 1
    local shooterchar = data and data.Character
    local startpos, source
    if ismine then
        startpos = L.lstart(data)
        source = L.mckey
    else
        startpos = L.ostart(data, origin)
        source = "other"
    end
    if typeof(startpos) ~= "Vector3" then
        startpos = typeof(origin) == "Vector3" and origin or nil
    end
    if not startpos then
        local camera = L.wsp.CurrentCamera
        startpos = camera and camera.CFrame.Position or nil
    end
    if typeof(startpos) ~= "Vector3" then
        return
    end
    local endpos = L.simul(startpos, dir.Unit, data and data.Settings, shooterchar, data)
    if (endpos - startpos).Magnitude < L.mlen * 0.5 then
        endpos = startpos + dir.Unit * L.mlen
    end
    L.dlog(string.format("local=%s source=%s start=(%.1f, %.1f, %.1f)", tostring(ismine), tostring(source), startpos.X, startpos.Y, startpos.Z))
    local cmain = ismine and L.lcm or L.ocm
    local ccore = ismine and L.lcc or L.occ
    local atts = Instance.new("Attachment")
    atts.WorldPosition = startpos
    atts.Parent = L.tfold
    local atte = Instance.new("Attachment")
    atte.WorldPosition = endpos
    atte.Parent = L.tfold
    local beams = {
        L.tbeam(atts, atte, cmain, L.bwid, L.bwid * 0.25, 0.15),
        L.tbeam(atts, atte, ccore, L.bwid * 0.45, L.bwid * 0.1, 0.45)
    }
    L.ttrls[#L.ttrls + 1] = { attachments = { atts, atte }, beams = beams, born = now }
    L.tcnt = L.tcnt + 1
end

L.pargs = function(...)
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

L.clrtrls = function()
    for i = #L.ttrls, 1, -1 do
        L.dtrls(i)
    end
end

L.bhok, L.bhnd = pcall(require, L.rps:WaitForChild("GunStorage"):WaitForChild("Mods"):WaitForChild("BulletHandler"))
if L.bhok and type(L.bhnd) == "table" then
    local ofire = rawget(L.bhnd, "Fire")
    if type(ofire) == "function" then
        local trjhook = function(...)
            if L.tron or L.otron then
                local ok, a, b, c = pcall(L.pargs, ...)
                if ok then
                    pcall(L.push, a, b, c)
                end
            end
            return ofire(...)
        end
        rawset(L.bhnd, "Fire", trjhook)
        if rawget(L.bhnd, "Fire") ~= trjhook then
            pcall(function()
                rawset(L.bhnd, "Fire", ofire)
            end)
            warn("[停电v1.3] 弹道可视化挂点未能安装, 已自动跳过(其他功能正常)")
        end
    else
        warn("[停电v1.3] 未找到 BulletHandler.Fire, 弹道可视化已跳过(其他功能正常)")
    end
else
    warn("[停电v1.3] BulletHandler 模块加载失败, 弹道可视化已跳过(其他功能正常)")
end

L.rsv.Heartbeat:Connect(function()
    local now = os.clock()
    for i = #L.ttrls, 1, -1 do
        local trl = L.ttrls[i]
        if trl then
            local e = (now - trl.born) / L.tlife
            if e >= 1 then
                L.dtrls(i)
            else
                local fade = 1 - e
                for _, beam in ipairs(trl.beams) do
                    beam.Width0 = L.bwid * fade * 1.4
                    beam.Width1 = L.bwid * fade * 0.3
                    beam.Transparency = NumberSequence.new(math.clamp(1 - fade * 1.6, 0, 1))
                end
            end
        end
    end
    if now < L.tpaus or L.tcnt >= L.mtls or L.tqlen == 0 then
        return
    end
    local started = now
    local drawn = 0
    while drawn < L.dpf and L.tqlen > 0 and L.tcnt < L.mtls do
        local slot = L.pop()
        if not slot then
            break
        end
        pcall(L.sptrls, slot[1], slot[2], slot[3])
        drawn = drawn + 1
        if os.clock() - started > L.bud then
            break
        end
    end
    if drawn > 0 and os.clock() - started > L.bud then
        L.tpaus = os.clock() + 0.4
    end
end)

L.mhit = L.rps:WaitForChild("MeleeStorage"):WaitForChild("Events"):WaitForChild("Hit")
L.mswg = L.rps:WaitForChild("MeleeStorage"):WaitForChild("Events"):WaitForChild("Swing")
L.gshot = L.rps:WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Shoot")
L.ghit = L.rps:WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Hit")
L.rlev = L.rps:WaitForChild("GunStorage"):WaitForChild("Events"):WaitForChild("Reload")
L.dmev = L.rps:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Damage")
L.rgev = L.rps:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Ragdoll")
L.stev = L.rps:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Stamina")

L.npcf = workspace:WaitForChild("NPCs")
L.chrf = workspace:WaitForChild("Chars")
L.atkf = workspace:WaitForChild("ActiveTasks")

L.fgui = Instance.new("ScreenGui")
L.fgui.Name = "fovcircle"
L.fgui.IgnoreGuiInset = true
L.fgui.DisplayOrder = 999999
L.fgui.ResetOnSpawn = false
L.fgui.Parent = L.cg

L.ffrm = Instance.new("Frame")
L.ffrm.AnchorPoint = Vector2.new(0.5, 0.5)
L.ffrm.Position = UDim2.new(0.5, 0, 0.5, 0)
L.ffrm.Size = UDim2.fromOffset(L.fovs * 2, L.fovs * 2)
L.ffrm.BackgroundTransparency = 1
L.ffrm.BorderSizePixel = 0
L.ffrm.Visible = false
L.ffrm.Parent = L.fgui

L.fcrn = Instance.new("UICorner")
L.fcrn.CornerRadius = UDim.new(0.5, 0)
L.fcrn.Parent = L.ffrm

L.fstk = Instance.new("UIStroke")
L.fstk.Color = Color3.fromRGB(255, 255, 255)
L.fstk.Thickness = 1
L.fstk.Transparency = 0
L.fstk.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
L.fstk.Parent = L.ffrm

L.snap = Drawing.new("Line")
L.snap.Visible = false
L.snap.Color = Color3.fromRGB(255, 255, 255)
L.snap.Thickness = 1.5
L.snap.Transparency = 1
L.snap.From = Vector2.new(L.cam0.ViewportSize.X / 2, L.cam0.ViewportSize.Y / 2)

L.cam0:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    local center = Vector2.new(L.cam0.ViewportSize.X / 2, L.cam0.ViewportSize.Y / 2)
    L.snap.From = center
end)

L.safelog = {}
L.safecall = function(fn, name)
    local ok, err = pcall(fn)
    if not ok and not L.safelog[name] then
        L.safelog[name] = true
        warn("[停电v1.3] 功能[" .. name .. "]出现一次错误(已自动抑制): " .. tostring(err))
    end
    return ok
end

L.ccfn = (type(checkcaller) == "function") and checkcaller or function()
    return true
end

L.valid = function(object)
    if not object or not object:IsA("Model") then
        return false
    end
    if object == L.lplr.Character then
        return false
    end
    if object.Name == L.lplr.Name then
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

L.lchar = function()
    local ch = L.lplr.Character
    if ch and ch.Parent == L.chrf then
        return ch
    end
    for _, child in ipairs(L.chrf:GetChildren()) do
        if child:IsA("Model") and child.Name == L.lplr.Name then
            return child
        end
    end
    return ch
end

L.scnpc = function(parent, pool)
    if not parent then
        return
    end
    local children = parent:GetChildren()
    for i = 1, #children do
        local obj = children[i]
        if L.valid(obj) then
            table.insert(pool, obj)
        end
        if obj:IsA("Folder") or obj:IsA("Model") or obj:IsA("Configuration") then
            L.scnpc(obj, pool)
        end
    end
end

L.pcache = { players = {}, npcs = {}, all = {}, at = 0 }

L.rpool = function()
    local players = {}
    for _, player in ipairs(L.plrs:GetPlayers()) do
        if player ~= L.lplr and player.Character and L.valid(player.Character) then
            table.insert(players, player.Character)
        end
    end
    local npcs = {}
    local custom = L.npcf:FindFirstChild("Custom")
    if custom then
        for _, obj in ipairs(custom:GetChildren()) do
            if L.valid(obj) then
                table.insert(npcs, obj)
            end
        end
    end
    local hostile = L.npcf:FindFirstChild("Hostile")
    if hostile then
        for _, obj in ipairs(hostile:GetChildren()) do
            if L.valid(obj) then
                table.insert(npcs, obj)
            end
        end
    end
    local location = L.atkf:FindFirstChild("Location")
    if location then
        L.scnpc(location, npcs)
    end
    local all = {}
    for _, v in ipairs(players) do
        table.insert(all, v)
    end
    for _, v in ipairs(npcs) do
        table.insert(all, v)
    end
    L.pcache.players = players
    L.pcache.npcs = npcs
    L.pcache.all = all
end

L.gpool = function(kind)
    local now = os.clock()
    if now - L.pcache.at >= 0.15 then
        L.pcache.at = now
        L.rpool()
    end
    if kind == "npcs" then
        return L.pcache.npcs
    end
    if kind == "all" then
        return L.pcache.all
    end
    return L.pcache.players
end

L.isvis = function(startpos, targetpos, targetinst, lch)
    local direction = targetpos - startpos
    local rpms = RaycastParams.new()
    rpms.FilterType = Enum.RaycastFilterType.Exclude
    rpms.FilterDescendantsInstances = { lch, L.cg }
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

L.gtp = function(character)
    if not character then
        return nil
    end
    if L.hpart == "Head" then
        return character:FindFirstChild("Head")
    elseif L.hpart == "Torso" then
        return character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("HumanoidRootPart")
    elseif L.hpart == "Left Arm" then
        return character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftUpperArm") or character:FindFirstChild("LeftHand")
    elseif L.hpart == "Right Arm" then
        return character:FindFirstChild("Right Arm") or character:FindFirstChild("RightUpperArm") or character:FindFirstChild("RightHand")
    elseif L.hpart == "Left Leg" then
        return character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("LeftFoot")
    elseif L.hpart == "Right Leg" then
        return character:FindFirstChild("Right Leg") or character:FindFirstChild("RightLowerLeg") or character:FindFirstChild("RightFoot")
    elseif L.hpart == "Random" then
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

L.gclose = function(maxdist, kind)
    local closest = nil
    local sdist = maxdist or math.huge
    local lch = L.lchar()
    if not lch then
        return nil
    end
    local lroot = lch:FindFirstChild("HumanoidRootPart")
    if not lroot then
        return nil
    end
    local pool = L.gpool(kind)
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

L.gmag = function()
    local lch = L.lchar()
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

L.ggst = function()
    local ch = L.lchar()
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

L.gori = function()
    local ch = L.lchar()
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

L.phit = function(pos)
    local part = Instance.new("Part")
    part.Size = Vector3.new(0.1, 0.1, 0.1)
    part.Transparency = 1
    part.CanCollide = false
    part.Anchored = true
    part.Position = pos
    part.Parent = L.wsp
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://17148249625"
    sound.Volume = 1
    sound.Parent = part
    sound:Play()
    sound.Ended:Connect(function()
        part:Destroy()
    end)
end

L.hbeam = function(a1, a2, w, cseq, trans, texture, texlen)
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
    beam.Parent = L.wsp.Terrain
    return beam
end

L.mball = function(pos, size, color, trans)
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
    ball.Parent = L.wsp
    return ball
end

L.cbeam = function(startpos, endpos)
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
            att.Parent = L.wsp.Terrain
            table.insert(satts[s], att)
        end
        local col = ColorSequence.new(L.pcol)
        for i = 1, hsegs do
            local beam = L.hbeam(satts[s][i], satts[s][i + 1], 1, col, 0.05, L.tex, 0.6)
            beam.LightEmission = 0.9
            table.insert(sbeams[s], beam)
        end
    end
    local impact = L.mball(endpos, 0.35, L.dblue, 0)
    local arb = math.abs(dirunit.X) < 0.9 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
    local t1 = dirunit:Cross(arb).Unit
    local t2 = dirunit:Cross(t1).Unit
    for k = 0, 5 do
        local a = k * math.pi / 3
        local sparkdir = t1 * math.cos(a) + t2 * math.sin(a)
        local spark = L.mball(endpos, 0.12, L.acct, 0.2)
        local sparkend = endpos + sparkdir * 1.6 + dirunit * 0.4
        L.tws:Create(spark, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = sparkend, Transparency = 1 }):Play()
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

L.fseq = 0
L.nseqid = function()
    L.fseq = L.fseq + 1
    if L.fseq > 9998 then
        L.fseq = 1000
    end
    return L.fseq
end

L.fguna = function(part)
    if not part or not part.Parent then
        return
    end
    local origin = L.gori()
    if not origin then
        return
    end
    local gunstatus = L.ggst()
    if not gunstatus then
        return
    end
    local mode = gunstatus:GetAttribute("Mode") or 1
    local atype = gunstatus:GetAttribute("AmmoType") or 1
    local aim = CFrame.lookAt(origin, part.Position)
    local sid = L.nseqid()
    local bid = L.nseqid()
    L.gshot:FireServer(origin, aim, mode, atype, sid, bid)
    L.ghit:FireServer(part, bid)
    local now = os.clock()
    if L.beon and now - L.lbat >= 0.2 then
        L.lbat = now
        local bstart = L.lstart(nil)
        if typeof(bstart) ~= "Vector3" then
            bstart = origin
        end
        L.cbeam(bstart, part.Position)
    end
    if L.hson and now - L.lhat >= 0.08 then
        L.lhat = now
        L.phit(part.Position)
    end
end

L.cfgt = {}
L.cfgat = 0

L.rcfg = function()
    L.cfgt = {}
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
                table.insert(L.cfgt, v)
            end
        end
    end
    L.cfgat = os.clock()
end

L.nrspr = {}
L.spl = require(L.rps:WaitForChild("Mods"):WaitForChild("Spring"))
L.sorig = L.spl.Impulse
L.spl.Impulse = function(self, impulse)
    if L.nrcon and L.nrspr[self] then
        return
    end
    return L.sorig(self, impulse)
end

L.cspr = function()
    local state = L.gmst()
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
            L.nrspr[spring] = true
        end
    end
end

L.acfg = function()
    if not (L.nrcon or L.rpmon) then
        return
    end
    if #L.cfgt == 0 then
        if os.clock() - L.cfgat < 1 then
            return
        end
        L.rcfg()
    end
    for _, v in ipairs(L.cfgt) do
        local firing = rawget(v, "Firing")
        if type(firing) == "table" then
            if L.nrcon then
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
            if L.rpmon then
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

L.fcm = nil
L.fcok, L.fcmods = pcall(getloadedmodules)
for _, mod in ipairs((L.fcok and type(L.fcmods) == "table") and L.fcmods or {}) do
    if mod:IsA("ModuleScript") and mod.Name == "FastCast" then
        local ok, res = pcall(require, mod)
        if ok and type(res) == "table" and type(rawget(res, "Fire")) == "function" then
            L.fcm = res
            break
        end
    end
end

if L.fcm then
    local ofc = L.fcm.Fire
    L.fcm.Fire = function(self, origin, direction, velocity, behavior, ...)
        if L.saon and not L.ccfn() and L.ctgt and L.valid(L.ctgt) then
            if math.random(1, 100) <= L.hchc then
                local tpart = L.gtp(L.ctgt)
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
                        local hrp = L.ctgt:FindFirstChild("HumanoidRootPart")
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

L.onm = nil
pcall(function()
L.onm = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if L.ccfn() then
        return L.onm(self, ...)
    end
    if method ~= "FireServer" and method ~= "InvokeServer" then
        if method == "GetAttribute" and L.infsta then
            local name = ...
            if name == "Stamina" then
                return 100
            end
        end
        return L.onm(self, ...)
    end
    if self == L.dmev then
        if L.nofd then
            return nil
        end
    elseif self == L.rgev then
        if L.norg then
            return nil
        end
    elseif self == L.stev then
        if L.infsta then
            return nil
        end
    end
    return L.onm(self, ...)
end)
end)

L.ltupd = 0

L.utgt = function()
    local now = os.clock()
    if now - L.ltupd < 0.2 then
        return
    end
    L.ltupd = now
    local cam = L.wsp.CurrentCamera
    if not cam then
        return
    end
    local closest, dist = nil, math.huge
    local cpos = cam.CFrame.Position
    local ctr = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local pool = L.gpool(L.stgt)
    for _, c in ipairs(pool) do
        local head = c:FindFirstChild("Head")
        local hum = c:FindFirstChildOfClass("Humanoid")
        if head and hum and hum.Health > 0 then
            local spos, onscr = cam:WorldToViewportPoint(head.Position)
            if onscr then
                local fdist = (Vector2.new(spos.X, spos.Y) - ctr).Magnitude
                if fdist <= L.fovs then
                    if L.wchk then
                        local lch = L.lchar()
                        if not L.isvis(cpos, head.Position, c, lch) then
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
    L.ctgt = closest
end

L.avis = {}
L.lmel = 0
L.vacc = 0

L.usta = function()
    local ch = L.lchar()
    if ch and ch:GetAttribute("Stamina") ~= 100 then
        ch:SetAttribute("Stamina", 100)
    end
end

L.umel = function()
    local now = os.clock()
    if now - L.lmel < 0.02 then
        return
    end
    L.lmel = now
    local lch = L.lchar()
    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
    if not lroot then
        return
    end
    local pool = L.gpool(L.rtgt)
    for _, object in ipairs(pool) do
        local head = object:FindFirstChild("Head")
        local troot = object:FindFirstChild("HumanoidRootPart")
        if head and troot then
            local pos = troot.Position
            if (lroot.Position - pos).Magnitude <= 22 then
                task.spawn(function()
                    pcall(function()
                        L.mswg:InvokeServer()
                        L.mhit:FireServer(head, vector.create(pos.X, pos.Y, pos.Z))
                    end)
                end)
            end
        end
    end
end

L.uvis = function()
    local aats = {}
    local lch = L.lchar()
    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
    if L.vizon and lroot then
        if L.meon then
            local pool = L.gpool(L.rtgt)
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
        if L.gunon and not L.meon then
            local target = L.gclose(nil, L.rtgt)
            if target and L.valid(target) then
                local hum = target:FindFirstChildOfClass("Humanoid")
                local root = target:FindFirstChild("HumanoidRootPart")
                if hum and root and L.isvis(lroot.Position, root.Position, target, lch) then
                    aats[target] = hum
                end
            end
        end
    end
    for ch, _ in pairs(L.avis) do
        if not aats[ch] then
            if L.avis[ch].highlight then
                pcall(function()
                    L.avis[ch].highlight:Destroy()
                end)
            end
            if L.avis[ch].billboard then
                pcall(function()
                    L.avis[ch].billboard:Destroy()
                end)
            end
            L.avis[ch] = nil
        end
    end
    for ch, hum in pairs(aats) do
        local hl = L.avis[ch] and L.avis[ch].highlight
        if not hl or hl.Parent ~= L.cg or not hl:IsDescendantOf(L.cg) then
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
            hl.Parent = L.cg
            if not L.avis[ch] then
                L.avis[ch] = {}
            end
            L.avis[ch].highlight = hl
        end
        hl.Adornee = ch
        local bb = L.avis[ch] and L.avis[ch].billboard
        local head = ch:FindFirstChild("Head")
        if head then
            if not bb or bb.Parent ~= L.cg or not bb:IsDescendantOf(L.cg) then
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
                bb.Parent = L.cg
                if not L.avis[ch] then
                    L.avis[ch] = {}
                end
                L.avis[ch].billboard = bb
            end
            bb.Adornee = head
            bb.TextLabel.Text = math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
        end
    end
end

L.usnap = function()
    local cam = L.wsp.CurrentCamera
    if L.saon and L.saviz and L.ctgt and L.valid(L.ctgt) and cam then
        local tpart = L.gtp(L.ctgt)
        if tpart then
            local vec, onscr = cam:WorldToViewportPoint(tpart.Position)
            if onscr then
                local ctr = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                if (Vector2.new(vec.X, vec.Y) - ctr).Magnitude <= L.fovs then
                    L.snap.To = Vector2.new(vec.X, vec.Y)
                    L.snap.Visible = true
                    return
                end
            end
        end
    end
    L.snap.Visible = false
end

L.rsv.Heartbeat:Connect(function(dt)
    if L.infsta then
        L.safecall(L.usta, "无限体力")
    end
    if L.saon then
        L.safecall(L.utgt, "自动索敌")
    end
    if L.meon then
        L.safecall(L.umel, "近战范围")
    end
    L.safecall(L.usnap, "瞄准指示")
    L.vacc = L.vacc + dt
    if L.vacc >= 0.1 then
        L.vacc = 0
        L.safecall(L.uvis, "敌人可视化")
    end
end)


task.spawn(function()
    while true do
        task.wait(L.rfd)
        pcall(function()
            if L.gunon and not L.rld then
                local ammo = L.gmag()
                if ammo == nil or ammo > 0 then
                    local lch = L.lchar()
                    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
                    if lroot then
                        local target = L.gclose(nil, L.rtgt)
                        if target and L.valid(target) then
                            local part = L.gtp(target)
                            if part and L.isvis(lroot.Position, part.Position, target, lch) then
                                pcall(L.fguna, part)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

L.rldt = 0
task.spawn(function()
    while true do
        task.wait(0.1)
        pcall(function()
            if L.gunon then
                local ammo = L.gmag()
                if ammo ~= nil then
                    if ammo <= 0 then
                        if not L.rld then
                            L.rld = true
                            L.rldt = os.clock()
                            task.spawn(function()
                                pcall(function()
                                    L.rlev:InvokeServer()
                                end)
                            end)
                        elseif os.clock() - L.rldt > 6 then
                            L.rldt = os.clock()
                            task.spawn(function()
                                pcall(function()
                                    L.rlev:InvokeServer()
                                end)
                            end)
                        end
                    else
                        L.rld = false
                    end
                end
            else
                L.rld = false
            end
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.2)
        pcall(function()
            local state = L.gmst()
            local eid = state and rawget(state, "EquipID")
            if eid ~= L.leid then
                L.leid = eid
                L.cfgt = {}
                if L.nrcon then
                    L.cspr()
                end
            end
            if L.rpmon or L.nrcon then
                L.acfg()
            end
        end)
    end
end)

L.rotf = false
L.rotc = nil

L.tpw = false
L.tpws = 30

L.pesp = false
L.shn = false
L.shd = false
L.pgs = {}

L.cpgui = function(plr)
    if plr == L.lplr then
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
    nlbl.Visible = L.shn
    dlbl.Visible = L.shd
    bbg.Enabled = L.shn or L.shd
    bbg.Parent = head
    L.pgs[plr] = {
        billboard = bbg,
        nlbl = nlbl,
        dlbl = dlbl
    }
end

L.udist = function()
    local mch = L.lplr.Character
    if not mch then
        return
    end
    local mroot = mch:FindFirstChild("HumanoidRootPart") or mch.PrimaryPart
    if not mroot then
        return
    end
    for plr, data in pairs(L.pgs) do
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

L.opadd = function(plr)
    if plr == L.lplr then
        return
    end
    plr.CharacterAdded:Connect(function(ch)
        ch:WaitForChild("Head")
        task.wait(0.1)
        L.cpgui(plr)
    end)
    if plr.Character then
        L.cpgui(plr)
    end
end

L.oprem = function(plr)
    local data = L.pgs[plr]
    if data then
        data.billboard:Destroy()
        L.pgs[plr] = nil
    end
end

for _, plr in ipairs(L.plrs:GetPlayers()) do
    L.opadd(plr)
end
L.plrs.PlayerAdded:Connect(L.opadd)
L.plrs.PlayerRemoving:Connect(L.oprem)

L.rsv.Heartbeat:Connect(function()
    if L.shd then
        L.safecall(L.udist, "玩家信息")
    end
end)

L.nclp = false
L.nclc = nil

L.sccol = function(character, state)
    for _, v in ipairs(character:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = state
        end
    end
end

L.srpcol = function(character, state)
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        hrp.CanCollide = state
    end
end

L.encl = function()
    local character = L.lplr.Character
    if not character then
        return
    end
    L.sccol(character, false)
    if L.nclc then
        L.nclc:Disconnect()
    end
    L.nclc = L.rsv.Stepped:Connect(function()
        if not L.nclp then
            return
        end
        local ch = L.lplr.Character
        if ch then
            for _, v in ipairs(ch:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end)
end

L.dscl = function()
    if L.nclc then
        L.nclc:Disconnect()
        L.nclc = nil
    end
    local character = L.lplr.Character
    if character then
        pcall(function()
            L.srpcol(character, true)
        end)
    end
end

L.lplr.CharacterAdded:Connect(function()
    if L.nclp then
        task.wait(0.2)
        L.encl()
    end
end)


L.oht = {}
L.prc = nil
L.hbc = nil

L.mtgt = function(option)
    local choice = type(option) == "table" and option[1] or option
    if choice == "npc" or choice == "NPC" or choice == "NPCs" then
        return "npcs"
    end
    if choice == "全部" or choice == "All" then
        return "all"
    end
    return "players"
end

L.lgrp:CreateButton({
    Name = "汉化飞行",
    Callback = function()
        loadstring("\108\111\97\100\115\116\114\105\110\103\40\103\97\109\101\58\72\116\116\112\71\101\116\34\104\116\116\112\115\58\47\47\112\97\115\116\101\98\105\110\46\99\111\109\47\114\97\119\47\83\76\120\100\97\75\112\119\34\41\40\41\10")()
    end
})

L.lgrp:CreateToggle({
    Name = "旋转",
    CurrentValue = false,
    Flag = "RotateFast",
    Callback = function(state)
        L.rotf = state
        if L.rotc then
            L.rotc:Disconnect()
        end
        if L.rotf then
            L.rotc = L.rsv.RenderStepped:Connect(function()
                local character = L.lplr.Character
                if character and character:FindFirstChild("HumanoidRootPart") then
                    character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(90), 0)
                end
            end)
        end
    end
})

L.lgrp:CreateToggle({
    Name = "速度",
    CurrentValue = false,
    Flag = "TpWalk",
    Callback = function(state)
        L.tpw = state
        if state then
            spawn(function()
                while L.tpw do
                    local chr = L.lplr.Character or L.lplr.CharacterAdded:Wait()
                    local hrp = chr:FindFirstChild("HumanoidRootPart")
                    local hum = chr:FindFirstChildWhichIsA("Humanoid")
                    local delta = L.rsv.Heartbeat:Wait()
                    if hrp and hum and hum.MoveDirection.Magnitude > 0 then
                        hrp.CFrame = hrp.CFrame + (hum.MoveDirection * L.tpws * delta)
                    end
                end
            end)
        end
    end
})

L.lgrp:CreateSlider({
    Name = "速度调节",
    Range = { 0, 100 },
    Increment = 1,
    CurrentValue = L.tpws,
    Flag = "TpWalkSpeed",
    Callback = function(value)
        L.tpws = value
    end
})

L.lgrp:CreateToggle({
    Name = "玩家透视",
    CurrentValue = false,
    Flag = "PlayerEsp",
    Callback = function(state)
        L.pesp = state
        if L.pesp then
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
                if plr == L.lplr then
                    return
                end
                local function onchr(ch)
                    if L.pesp then
                        aphl(ch, Color3.fromRGB(0, 255, 0))
                    end
                end
                if plr.Character then
                    onchr(plr.Character)
                end
                plr.CharacterAdded:Connect(onchr)
            end
            for _, plr in ipairs(L.plrs:GetPlayers()) do
                apesp(plr)
            end
            L.plrs.PlayerAdded:Connect(function(plr)
                if L.pesp then
                    apesp(plr)
                end
            end)
        else
            for _, plr in ipairs(L.plrs:GetPlayers()) do
                if plr ~= L.lplr and plr.Character then
                    local hl = plr.Character:FindFirstChild("_KanlHL")
                    if hl then
                        hl:Destroy()
                    end
                end
            end
        end
    end
})

L.lgrp:CreateToggle({
    Name = "显示玩家名字",
    CurrentValue = false,
    Flag = "ShowName",
    Callback = function(state)
        L.shn = state
        for _, data in pairs(L.pgs) do
            data.nlbl.Visible = state
            data.billboard.Enabled = state or L.shd
        end
    end
})

L.lgrp:CreateToggle({
    Name = "显示距离",
    CurrentValue = false,
    Flag = "ShowDistance",
    Callback = function(state)
        L.shd = state
        for _, data in pairs(L.pgs) do
            data.dlbl.Visible = state
            data.billboard.Enabled = L.shn or state
        end
        if state then
            L.udist()
        end
    end
})
local Players = L.plrs
local ReplicatedStorage = L.rps

local player = L.lplr
local lootEvents = ReplicatedStorage:WaitForChild("Events", 20):WaitForChild("Loot", 20)
local resultRemote = lootEvents:WaitForChild("MinigameResult", 20)

local enabled = false
local lastFire = 0
local hookedRefs = setmetatable({}, { __mode = "k" })

local function pickTarget(...)
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if typeof(v) == "Instance" then
            return v
        end
    end
    return nil
end

local function solve(obj)
    if not obj or not obj.Parent then
        return false
    end
    local now = os.clock()
    if now - lastFire < 0.15 then
        return false
    end
    lastFire = now
    local ok = pcall(function()
        resultRemote:FireServer(obj, true)
    end)
    return ok
end

local function wrapMethod(mod, key)
    local fn = mod[key]
    if type(fn) ~= "function" or hookedRefs[fn] then
        return
    end
    local wrapped = function(...)
        if enabled then
            local obj = pickTarget(...)
            if obj and solve(obj) then
                return true
            end
        end
        return fn(...)
    end
    hookedRefs[wrapped] = true
    mod[key] = wrapped
end

local function bindMinigames()
    task.spawn(function()
        local pg = player:WaitForChild("PlayerGui", 20)
        if not pg then
            return
        end
        local mgGui = pg:WaitForChild("Minigames", 20)
        if not mgGui then
            return
        end
        local handler = mgGui:WaitForChild("MinigameHandler", 20)
        if not handler then
            return
        end
        local modObj = handler:WaitForChild("Minigames", 20)
        if not modObj then
            return
        end
        local ok, mod = pcall(require, modObj)
        if ok and type(mod) == "table" then
            wrapMethod(mod, "Lockpick")
            wrapMethod(mod, "SafeUnlock")
        end
    end)
end

bindMinigames()

player.CharacterAdded:Connect(function()
    bindMinigames()
end)

L.lgrp:CreateToggle({
    Name = "自动撬锁",
    CurrentValue = false,
    Flag = "autolockpick",
    Callback = function(state)
        enabled = state
    end
})

local UserInputService = game:GetService("UserInputService")

local running = false
local sessionId = 0
local bindId = 0
local connections = {}
local sessionConnections = {}
local disabled = {}
local handledButtons = {}
local currentTable = nil
local lootEvent = nil
local boundMainGui = nil

local function sourceOf(func)
	local ok, source = pcall(debug.info, func, "s")
	if ok and type(source) == "string" then
		return source
	end
	return ""
end

local function disableGameHandlers(signal)
	local list = getconnections(signal)
	if not list then
		return
	end
	for _, connection in ipairs(list) do
		if string.find(sourceOf(connection.Function), "LootCore", 1, true) then
			local ok = pcall(function()
				connection:Disable()
			end)
			if ok then
				table.insert(disabled, connection)
			end
		end
	end
end

local function isValidTable(tbl, itemName)
	if not tbl or not tbl.Parent then
		return false
	end
	if itemName then
		return tbl:FindFirstChild(itemName) ~= nil
	end
	return true
end

local function findTable(name)
	if isValidTable(currentTable, name) then
		return currentTable
	end

	local character = L.lplr.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local best = nil
	local bestDistance = math.huge

	for _, instance in ipairs(L.wsp:GetDescendants()) do
		if instance:IsA("Folder") and instance.Name == "LootTable" and instance.Parent then
			if not name or instance:FindFirstChild(name) then
				local distance = 0
				local part = instance.Parent
				if root and part:IsA("BasePart") then
					distance = (root.Position - part.Position).Magnitude
				end
				if distance < bestDistance then
					best = instance
					bestDistance = distance
				end
			end
		end
	end

	if best then
		currentTable = best
	end
	return best
end

local function takeItem(button)
	local lootTable = findTable(button.Name)
	if not lootTable then
		return
	end

	local items = {}
	for _, child in ipairs(lootTable:GetChildren()) do
		if child.Name == button.Name then
			table.insert(items, child)
		end
	end

	if #items == 0 then
		return
	end

	local wholeStack = #items > 1 and not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)

	pcall(function()
		if wholeStack then
			lootEvent:FireServer(lootTable, items[1], true)
		else
			lootEvent:FireServer(lootTable, items[1])
		end
	end)
end

local function takeCurrency(kind)
	local lootTable = findTable(nil)
	if not lootTable then
		return
	end

	local amount = lootTable:GetAttribute(kind)
	if typeof(amount) ~= "number" or amount <= 0 then
		return
	end

	pcall(function()
		lootEvent:FireServer(lootTable, kind)
	end)
end

local function setupItemButton(button)
	if handledButtons[button] then
		return
	end
	handledButtons[button] = true

	disableGameHandlers(button.MouseButton1Click)

	table.insert(connections, button.MouseButton1Click:Connect(function()
		if running then
			takeItem(button)
		end
	end))
end

local function clearGuiState()
	for _, connection in ipairs(connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(connections)

	for _, connection in ipairs(disabled) do
		pcall(function()
			connection:Enable()
		end)
	end
	table.clear(disabled)
	table.clear(handledButtons)
	currentTable = nil
	boundMainGui = nil
end

local function stop()
	sessionId += 1
	bindId += 1
	if not running then
		return
	end
	running = false

	for _, connection in ipairs(sessionConnections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(sessionConnections)

	clearGuiState()
	lootEvent = nil
end

local function start()
	if running then
		stop()
	end
	running = true
	sessionId += 1
	local currentSession = sessionId

	task.spawn(function()
		local function active()
			return running and currentSession == sessionId
		end

		local events = L.rps:WaitForChild("Events", 20)
		if not active() or not events then
			if currentSession == sessionId then
				running = false
			end
			return
		end

		local lootFolder = events:WaitForChild("Loot", 20)
		if not active() or not lootFolder then
			if currentSession == sessionId then
				running = false
			end
			return
		end

		lootEvent = lootFolder:WaitForChild("LootObject", 20)
		if not active() or not lootEvent then
			if currentSession == sessionId then
				running = false
			end
			return
		end

		local playerGui = L.lplr:WaitForChild("PlayerGui", 20)
		if not active() or not playerGui then
			if currentSession == sessionId then
				running = false
			end
			return
		end

		local function bindGui(targetGui)
			if not active() then
				return
			end

			local existing = targetGui or playerGui:FindFirstChild("MainGui")
			if existing and existing == boundMainGui and existing:IsDescendantOf(playerGui) then
				return
			end

			bindId += 1
			local currentBind = bindId

			local function bindActive()
				return active() and currentBind == bindId
			end

			clearGuiState()

			local mainGui = existing or playerGui:WaitForChild("MainGui", 30)
			if not bindActive() or not mainGui then
				return
			end

			boundMainGui = mainGui

			table.insert(connections, mainGui.AncestryChanged:Connect(function()
				if bindActive() and not mainGui:IsDescendantOf(playerGui) then
					clearGuiState()
					task.spawn(bindGui)
				end
			end))

			local lootFrame = mainGui:WaitForChild("LootFrame", 30)
			if not bindActive() or not lootFrame then
				return
			end

			local itemsFrame = lootFrame:WaitForChild("Items", 10)
			if not bindActive() or not itemsFrame then
				return
			end

			local list = itemsFrame:WaitForChild("List", 10)
			if not bindActive() or not list then
				return
			end

			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("GuiButton") then
					setupItemButton(child)
				end
			end

			table.insert(connections, list.ChildAdded:Connect(function(child)
				if bindActive() and child:IsA("GuiButton") then
					setupItemButton(child)
				end
			end))

			local currencyFrame = lootFrame:WaitForChild("Currency", 10)
			if not bindActive() then
				return
			end
			if currencyFrame then
				local cashTake = currencyFrame:FindFirstChild("Cash")
				cashTake = cashTake and cashTake:FindFirstChild("Take")
				if cashTake and cashTake:IsA("GuiButton") then
					disableGameHandlers(cashTake.MouseButton1Click)
					table.insert(connections, cashTake.MouseButton1Click:Connect(function()
						if bindActive() then
							takeCurrency("Cash")
						end
					end))
				end

				local valuablesTake = currencyFrame:FindFirstChild("Valuables")
				valuablesTake = valuablesTake and valuablesTake:FindFirstChild("Take")
				if valuablesTake and valuablesTake:IsA("GuiButton") then
					disableGameHandlers(valuablesTake.MouseButton1Click)
					table.insert(connections, valuablesTake.MouseButton1Click:Connect(function()
						if bindActive() then
							takeCurrency("Valuables")
						end
					end))
				end
			end
		end

		table.insert(sessionConnections, lootEvent.OnClientEvent:Connect(function(lootTable)
			if not active() then
				return
			end
			if typeof(lootTable) == "Instance" and lootTable:IsA("Folder") then
				currentTable = lootTable
			end
		end))

		table.insert(sessionConnections, playerGui.ChildAdded:Connect(function(child)
			if active() and child.Name == "MainGui" then
				task.spawn(bindGui, child)
			end
		end))

		table.insert(sessionConnections, L.lplr.CharacterAdded:Connect(function()
			if not active() then
				return
			end
			currentTable = nil
			task.spawn(bindGui)
		end))

		bindGui()
	end)
end

L.lgrp:CreateToggle({
	Name = "快速拿箱子类物资",
	CurrentValue = false,
	Flag = "fasepickitem",
	Callback = function(state)
		if state then
			start()
		else
			stop()
		end
	end
})


L.lgrp:CreateToggle({
    Name = "穿墙",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(state)
        L.nclp = state
        if state then
            L.encl()
        else
            L.dscl()
        end
    end
})

L.lgrp:CreateToggle({
    Name = "秒互动",
    CurrentValue = false,
    Flag = "InstantPrompt",
    Callback = function(state)
        if state then
            for _, prompt in pairs(workspace:GetDescendants()) do
                if prompt:IsA("ProximityPrompt") then
                    if not L.oht[prompt] then
                        L.oht[prompt] = prompt.HoldDuration
                    end
                    prompt.HoldDuration = 0
                end
            end
            L.prc = workspace.DescendantAdded:Connect(function(obj)
                if obj:IsA("ProximityPrompt") then
                    if not L.oht[obj] then
                        L.oht[obj] = obj.HoldDuration
                    end
                    obj.HoldDuration = 0
                end
            end)
            L.hbc = L.rsv.Heartbeat:Connect(function()
                for prompt, _ in pairs(L.oht) do
                    if prompt and prompt.Parent then
                        prompt.HoldDuration = 0
                    end
                end
            end)
        else
            if L.prc then
                L.prc:Disconnect()
            end
            if L.hbc then
                L.hbc:Disconnect()
            end
            for prompt, original in pairs(L.oht) do
                if prompt and prompt.Parent then
                    prompt.HoldDuration = original
                end
            end
        end
    end
})

L.lgrp:CreateToggle({
    Name = "无限体力",
    CurrentValue = false,
    Flag = "InfStamina",
    Callback = function(state)
        L.infsta = state
    end
})

L.lgrp:CreateToggle({
    Name = "极速射速",
    CurrentValue = false,
    Flag = "GcRpm",
    Callback = function(state)
        L.rpmon = state
        if state then
            L.rcfg()
        end
        L.acfg()
    end
})

L.lgrp:CreateToggle({
    Name = "无后座力",
    CurrentValue = false,
    Flag = "GcNorecoil",
    Callback = function(state)
        L.nrcon = state
        if state then
            L.cspr()
            L.rcfg()
        end
        L.acfg()
    end
})

L.lgrp:CreateToggle({
    Name = "免疫跌落伤害",
    CurrentValue = false,
    Flag = "NoFallDamage",
    Callback = function(state)
        L.nofd = state
    end
})

L.lgrp:CreateToggle({
    Name = "免疫布娃娃状态",
    CurrentValue = false,
    Flag = "NoRagdoll",
    Callback = function(state)
        L.norg = state
    end
})

L.ogrp:CreateToggle({
    Name = "弹道可视化",
    CurrentValue = false,
    Flag = "Trajectory",
    Callback = function(state)
        L.tron = state
        if not state and not L.otron then
            L.clrtrls()
        end
    end
})

L.ogrp:CreateToggle({
    Name = "可视化别人弹道",
    CurrentValue = false,
    Flag = "OthersTrajectory",
    Callback = function(state)
        L.otron = state
        if not state and not L.tron then
            L.clrtrls()
        end
    end
})
L.ogrp:CreateToggle({
    Name = "?",
    CurrentValue = false,
    Flag = "halande",
    Callback = function(state)
        if state then
            if not L._chImgReady then
                L._chImgUrl = "https://i.postimg.cc/rmHrWJgj/Screenshot-2026-11-25-13-39-00-805-com-tencent-mobileqq-1796794453489edit.jpg"
                L._chFile = "custom_head_tex.jpg"

                local function getPngDim(d)
                    if d:sub(1, 8) == "\137PNG\r\n\26\n" and #d >= 24 then
                        local w1, w2, w3, w4 = d:byte(17, 20)
                        local h1, h2, h3, h4 = d:byte(21, 24)
                        return (w1 * 16777216 + w2 * 65536 + w3 * 256 + w4), (h1 * 16777216 + h2 * 65536 + h3 * 256 + h4)
                    end
                    return nil, nil
                end

                local function getJpegDim(d)
                    if d:sub(1, 2) ~= "\255\216" then return nil, nil end
                    local i = 3
                    local len = #d
                    while i < len do
                        if d:byte(i) ~= 255 then break end
                        local m = d:byte(i + 1)
                        if m == 192 or m == 193 or m == 194 then
                            local h1, h2 = d:byte(i + 5, i + 6)
                            local w1, w2 = d:byte(i + 7, i + 8)
                            return (w1 * 256 + w2), (h1 * 256 + h2)
                        end
                        local s1, s2 = d:byte(i + 2, i + 3)
                        if not s1 or not s2 then break end
                        i = i + 2 + (s1 * 256 + s2)
                    end
                    return nil, nil
                end

                local raw = game:HttpGet(L._chImgUrl)
                if writefile then
                    writefile(L._chFile, raw)
                end

                local pw, ph = getJpegDim(raw)
                if not pw or not ph then
                    pw, ph = getPngDim(raw)
                end
                if not pw or not ph or pw == 0 or ph == 0 then
                    pw, ph = 512, 512
                end

                local asp = pw / ph
                L._chStudH = 1.6
                L._chStudW = L._chStudH * asp
                L._chStudD = 0.25
                L._chAsset = getcustomasset and getcustomasset(L._chFile) or ""
                L._chImgReady = true
            end

            L._chActive = true
            L._chConns = L._chConns or {}
            L._chParts = L._chParts or {}

            local function isHeadAcc(acc)
                if not acc:IsA("Accessory") then return false end
                local ts = {
                    Enum.AccessoryType.Hat,
                    Enum.AccessoryType.Hair,
                    Enum.AccessoryType.Face,
                    Enum.AccessoryType.Eyebrow,
                    Enum.AccessoryType.Eyelash
                }
                for _, t in ipairs(ts) do
                    if acc.AccessoryType == t then return true end
                end
                local h = acc:FindFirstChild("Handle")
                if h then
                    for _, a in ipairs(h:GetChildren()) do
                        if a:IsA("Attachment") and (a.Name:find("Hat") or a.Name:find("Hair") or a.Name:find("Face") or a.Name:find("Head")) then
                            return true
                        end
                    end
                end
                return false
            end

            local function restoreHead()
                local s = L._chSaved
                if not s then return end
                local hd = s.head
                if hd and hd.Parent then
                    hd.Transparency = s.transparency
                    for obj, tr in pairs(s.decals) do
                        if obj and obj.Parent then obj.Transparency = tr end
                    end
                    for obj, sc in pairs(s.meshes) do
                        if obj and obj.Parent then obj.Scale = sc end
                    end
                end
                for _, acc in ipairs(s.accessories) do
                    if acc then acc.Parent = s.character end
                end
                L._chSaved = nil
            end

            L._chRestore = restoreHead

            local function hideHead(hd, s)
                s.transparency = hd.Transparency
                hd.Transparency = 1
                for _, d in ipairs(hd:GetDescendants()) do
                    if d:IsA("Decal") or d:IsA("Texture") then
                        s.decals[d] = d.Transparency
                        d.Transparency = 1
                    elseif d:IsA("SpecialMesh") then
                        s.meshes[d] = d.Scale
                        d.Scale = Vector3.new(0, 0, 0)
                    end
                end
            end

            local function applyHead(char)
                if not L._chActive or not char then return end
                local hd = char:WaitForChild("Head", 10)
                if not hd or not L._chActive then return end

                restoreHead()

                local s = {
                    character = char,
                    head = hd,
                    transparency = hd.Transparency,
                    decals = {},
                    meshes = {},
                    accessories = {}
                }
                L._chSaved = s

                hideHead(hd, s)

                for _, ch in ipairs(char:GetChildren()) do
                    if isHeadAcc(ch) then
                        table.insert(s.accessories, ch)
                        ch.Parent = nil
                    end
                end

                table.insert(L._chConns, char.ChildAdded:Connect(function(ch)
                    if not L._chActive then return end
                    if isHeadAcc(ch) then
                        task.defer(function()
                            if L._chActive and ch and ch.Parent == char then
                                table.insert(s.accessories, ch)
                                ch.Parent = nil
                            end
                        end)
                    end
                end))

                table.insert(L._chConns, hd.DescendantAdded:Connect(function(d)
                    if not L._chActive then return end
                    if d:IsA("Decal") or d:IsA("Texture") then
                        s.decals[d] = d.Transparency
                        d.Transparency = 1
                    elseif d:IsA("SpecialMesh") then
                        s.meshes[d] = d.Scale
                        d.Scale = Vector3.new(0, 0, 0)
                    end
                end))

                table.insert(L._chConns, hd:GetPropertyChangedSignal("Transparency"):Connect(function()
                    if L._chActive and hd.Transparency ~= 1 then
                        s.transparency = hd.Transparency
                        hd.Transparency = 1
                    end
                end))

                local fp = Instance.new("Part")
                fp.Name = "CustomImageHead"
                fp.Size = Vector3.new(L._chStudW, L._chStudH, L._chStudD)
                fp.Color = Color3.fromRGB(35, 35, 38)
                fp.Material = Enum.Material.SmoothPlastic
                fp.CanCollide = false
                fp.CanQuery = false
                fp.CanTouch = false
                fp.Massless = true
                fp.CastShadow = false
                fp.Parent = char
                table.insert(L._chParts, fp)

                local sg = Instance.new("SurfaceGui")
                sg.Name = "BrightHeadGui"
                sg.Face = Enum.NormalId.Front
                sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
                sg.PixelsPerStud = 100
                sg.LightInfluence = 0
                sg.Brightness = 1.6
                sg.AlwaysOnTop = false
                sg.Adornee = fp
                sg.Parent = fp

                local il = Instance.new("ImageLabel")
                il.Name = "HeadImage"
                il.Size = UDim2.new(1, 0, 1, 0)
                il.BackgroundTransparency = 1
                il.BorderSizePixel = 0
                il.Image = L._chAsset
                il.ImageColor3 = Color3.fromRGB(255, 255, 255)
                il.ScaleType = Enum.ScaleType.Stretch
                il.Parent = sg

                local wd = Instance.new("Weld")
                wd.Part0 = hd
                wd.Part1 = fp
                wd.C0 = CFrame.new(0, (L._chStudH - hd.Size.Y) * 0.5, 0)
                wd.Parent = fp
                table.insert(L._chParts, wd)

                table.insert(L._chConns, L.rsv.RenderStepped:Connect(function()
                    if not L._chActive or not hd or not hd.Parent or not fp or not fp.Parent then return end
                    fp.LocalTransparencyModifier = hd.LocalTransparencyModifier
                    il.ImageTransparency = hd.LocalTransparencyModifier
                end))
            end

            L._chApply = applyHead

            if L.lplr.Character then
                task.spawn(applyHead, L.lplr.Character)
            end

            table.insert(L._chConns, L.lplr.CharacterAdded:Connect(function(ch)
                if L._chActive then
                    applyHead(ch)
                end
            end))
        else
            L._chActive = false
            if L._chConns then
                for _, c in ipairs(L._chConns) do
                    if c and c.Connected then c:Disconnect() end
                end
                table.clear(L._chConns)
            end
            if L._chParts then
                for _, p in ipairs(L._chParts) do
                    if p and p.Parent then p:Destroy() end
                end
                table.clear(L._chParts)
            end
            if L._chRestore then
                pcall(L._chRestore)
            end
        end
    end
})

L.aimasset = "rbxassetid://87867532553953"
L.aimsize = 60
L.aimtrans = 0.35
L.aimspin = 180
L.aimpart = "Head"

L.ragtgt = function()
    local target = L.gclose(nil, L.rtgt)
    if not (target and L.valid(target)) then
        return nil
    end
    local lch = L.lchar and L.lchar() or (L.lplr and L.lplr.Character)
    local lroot = lch and lch:FindFirstChild("HumanoidRootPart")
    local part = target:FindFirstChild(L.aimpart) or target:FindFirstChild("Head") or (L.gtp and L.gtp(target))
    if not (lroot and part) then
        return nil
    end
    local ok, vis = pcall(L.isvis, lroot.Position, part.Position, target, lch)
    if ok and vis then
        return target
    end
    return nil
end

L.satgt = function()
    L.utgt()
    if L.ctgt and L.valid(L.ctgt) then
        return L.ctgt
    end
    return nil
end

L.mkaim = function(gettgt, guiname)
    local sg = nil
    local aim = nil
    local conn = nil
    local cur = nil
    local lastwpos = nil
    local wfrom = nil
    local tstart = nil
    local function stopaim()
        if conn then
            conn:Disconnect()
            conn = nil
        end
        if sg then
            sg:Destroy()
            sg = nil
        end
        aim = nil
        cur = nil
        lastwpos = nil
        wfrom = nil
        tstart = nil
    end
    local function startaim()
        if sg then
            return
        end
        sg = Instance.new("ScreenGui")
        sg.Name = guiname
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        pcall(function()
            sg.Parent = L.cg
        end)
        if not sg.Parent then
            sg.Parent = L.lplr:WaitForChild("PlayerGui")
        end
        aim = Instance.new("ImageLabel")
        aim.Size = UDim2.new(0, L.aimsize, 0, L.aimsize)
        aim.AnchorPoint = Vector2.new(0.5, 0.5)
        aim.BackgroundTransparency = 1
        aim.Image = L.aimasset
        aim.Visible = false
        aim.Parent = sg
        conn = L.rsv.RenderStepped:Connect(function(dt)
            aim.Rotation = (aim.Rotation + L.aimspin * dt) % 360
            local target = gettgt()
            if target ~= cur then
                cur = target
                if target and lastwpos then
                    wfrom = lastwpos
                    tstart = os.clock()
                else
                    wfrom = nil
                    tstart = nil
                end
            end
            local targetpart = nil
            if target and target.Parent then
                local hum = target:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    targetpart = target:FindFirstChild(L.aimpart) or target:FindFirstChild("Head")
                end
            end
            if targetpart then
                local wpos = targetpart.Position
                local draww = wpos
                if tstart and wfrom and L.aimtrans > 0 then
                    local alpha = math.clamp((os.clock() - tstart) / L.aimtrans, 0, 1)
                    local ease = 1 - math.pow(1 - alpha, 3)
                    draww = wfrom:Lerp(wpos, ease)
                    if alpha >= 1 then
                        tstart = nil
                        wfrom = nil
                    end
                end
                lastwpos = draww
                local cam = L.wsp.CurrentCamera
                local sp, vis = nil, false
                if cam then
                    sp, vis = cam:WorldToViewportPoint(draww)
                end
                if sp and vis and sp.Z > 0 then
                    aim.Visible = true
                    aim.Position = UDim2.new(0, sp.X, 0, sp.Y)
                else
                    aim.Visible = false
                end
            else
                aim.Visible = false
                wfrom = nil
                tstart = nil
            end
        end)
    end
    return startaim, stopaim
end


L.rageaimstart, L.rageaimstop = L.mkaim(L.ragtgt, "ragebot_aimgui")
L.silaimstart, L.silaimstop = L.mkaim(L.satgt, "SilentAim_aimgui")

L.rgrp:CreateToggle({
    Name = "杀戮光环",
    CurrentValue = false,
    Flag = "MeleeAura",
    Callback = function(state)
        L.meon = state
    end
})
L.rgrp:CreateToggle({
    Name = "杀戮光环范围可视化",
    CurrentValue = false,
    Flag = "MeleeAurasee",
    Callback = function(state)
        L.savizOn = state
        if L.savizRig then
            L.savizRig:Destroy()
            L.savizRig = nil
        end
        if not state then
            return
        end
        local rig = Instance.new("Part")
        rig.Name = "SavizRig"
        rig.Anchored = true
        rig.CanCollide = false
        rig.CanQuery = false
        rig.CanTouch = false
        rig.Transparency = 1
        rig.Size = Vector3.new(0.1, 0.1, 0.1)
        rig.CFrame = CFrame.new(0, -100, 0)
        rig.Parent = L.wsp
        L.savizRig = rig
        local rr = 22
        local n = 72
        for i = 1, n do
            local a = (i - 1) * (math.pi * 2 / n)
            local seg = Instance.new("Part")
            seg.Name = "SavizSeg"
            seg.Anchored = false
            seg.CanCollide = false
            seg.CanQuery = false
            seg.CanTouch = false
            seg.Material = Enum.Material.Neon
            seg.Color = Color3.fromRGB(50, 150, 255)
            seg.Size = Vector3.new(1.4, 0.12, 0.25)
            seg.CFrame = rig.CFrame * CFrame.new(math.cos(a) * rr, 0, math.sin(a) * rr) * CFrame.Angles(0, -a, 0)
            seg.Parent = rig
            local w = Instance.new("WeldConstraint")
            w.Part0 = rig
            w.Part1 = seg
            w.Parent = seg
        end
    end
})

L.rsv.RenderStepped:Connect(function(dt)
    if not L.savizOn or not L.savizRig then
        return
    end
    local ch = L.lchar and L.lchar()
    if not ch then
        return
    end
    local root = ch:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    L.savizAng = L.savizAng - L.savizSpd * dt
    if L.savizAng <= -math.pi * 2 then
        L.savizAng = L.savizAng + math.pi * 2
    end
    L.savizRig.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, L.savizAng, 0)
end)
L.rgrp:CreateToggle({
    Name = "ragebot",
    CurrentValue = false,
    Flag = "Ragebot",
    Callback = function(state)
        L.gunon = state
        if not state then
            L.rld = false
        end
    end
})

L.rgrp:CreateSlider({
    Name = "ragebot射击间隔(秒)",
    Range = { 0.01, 2 },
    Increment = 0.01,
    CurrentValue = 0.05,
    Flag = "RageFireDelay",
    Callback = function(value)
        L.rfd = math.clamp(value, 0.01, 2)
    end
})

L.rgrp:CreateToggle({
    Name = "攻击目标可视化",
    CurrentValue = false,
    Flag = "TargetVisuals",
    Callback = function(state)
        L.vizon = state
    end
})

L.rgrp:CreateToggle({
    Name = "准星式可视化",
    CurrentValue = false,
    Flag = "ragebot_aim",
    Callback = function(state)
        if state then
            L.rageaimstart()
        else
            L.rageaimstop()
        end
    end
})

L.rgrp:CreateDropdown({
    Name = "选择目标",
    Options = { "玩家", "npc", "全部" },
    CurrentOption = "玩家",
    AllowNone = false,
    Flag = "RageTarget",
    Callback = function(option)
        L.rtgt = L.mtgt(option)
    end
})

L.rgrp:CreateToggle({
    Name = "ragebot可视化弹道",
    CurrentValue = true,
    Flag = "Beam",
    Callback = function(state)
        L.beon = state
    end
})

L.rgrp:CreateToggle({
    Name = "打击音效",
    CurrentValue = true,
    Flag = "HitSound",
    Callback = function(state)
        L.hson = state
    end
})

L.agrp:CreateToggle({
    Name = "子追",
    CurrentValue = false,
    Flag = "SilentAim",
    Callback = function(state)
        L.saon = state
        L.ffrm.Visible = state
        if state then
            L.utgt()
        else
            L.ctgt = nil
        end
    end
})

L.agrp:CreateToggle({
    Name = "子追可视化目标",
    CurrentValue = false,
    Flag = "SilentAimVisuals",
    Callback = function(state)
        L.saviz = state
    end
})

L.agrp:CreateToggle({
    Name = "准星式可视化",
    CurrentValue = false,
    Flag = "SilentAim_aim",
    Callback = function(state)
        if state then
            L.silaimstart()
        else
            L.silaimstop()
        end
    end
})

L.agrp:CreateToggle({
    Name = "掩体检测",
    CurrentValue = false,
    Flag = "WallCheck",
    Callback = function(state)
        L.wchk = state
    end
})

L.agrp:CreateDropdown({
    Name = "子追部位",
    Options = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Random" },
    CurrentOption = "Head",
    AllowNone = false,
    Flag = "HitPart",
    Callback = function(name)
        L.hpart = name
    end
})

L.agrp:CreateSlider({
    Name = "子追命中几率",
    Range = { 0, 100 },
    Increment = 1,
    CurrentValue = 100,
    Flag = "HitChance",
    Callback = function(value)
        L.hchc = value
    end
})

L.agrp:CreateSlider({
    Name = "子追fov大小调整",
    Range = { 10, 500 },
    Increment = 1,
    CurrentValue = 100,
    Flag = "FovSize",
    Callback = function(value)
        L.fovs = value
        L.ffrm.Size = UDim2.fromOffset(value * 2, value * 2)
    end
})

L.agrp:CreateDropdown({
    Name = "目标类型",
    Options = { "玩家", "npc", "全部" },
    CurrentOption = "玩家",
    AllowNone = false,
    Flag = "SilentTarget",
    Callback = function(option)
        L.stgt = L.mtgt(option)
    end
})

L.stab:CreateConfigManager({ Name = "Configs", Side = "Left" })
L.stab:CreateThemeManager({ Name = "Themes", Side = "Right" })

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
