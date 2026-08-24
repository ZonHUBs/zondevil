-- ============================================================
-- ZOND EL SCRIPTS - Devils Market v3.0 (ALL-IN-ONE)
-- Executor: Potassium / Arceus / Fluxus
-- GUI: WindUI Library
-- Cara pakai: loadstring(game:HttpGet("URL"))()
-- ============================================================

-- CONFIG
local VALID_KEY = "ZS-DEVILS-2025-PRO"
local DISCORD_LINK = "https://discord.gg/YourServerHere"
local YOUTUBE_LINK = "https://youtube.com/@YourChannel"

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local character, humanoid, hrp

local function refreshChar()
    character = player.Character
    if not character then return false end
    humanoid = character:FindFirstChildOfClass("Humanoid")
    hrp = character:FindFirstChild("HumanoidRootPart")
    return humanoid ~= nil and hrp ~= nil
end
refreshChar()

-- ============================================================
-- UTILITIES
-- ============================================================
local function pressE(down)
    pcall(function() VIM:SendKeyEvent(down, Enum.KeyCode.E, false, game) end)
end

local function normTxt(s)
    if not s then return "" end
    return s:lower():gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
end

local function buttonText(btn)
    if btn:IsA("TextButton") then return btn.Text or "" end
    local tl = btn:FindFirstChildOfClass("TextLabel")
    return tl and tl.Text or ""
end

local function guiVisible(obj)
    local c = obj
    while c do
        if c:IsA("GuiObject") and c.Visible == false then return false end
        if c:IsA("ScreenGui") then return c.Enabled ~= false end
        c = c.Parent
    end
    return true
end

local function clickBtn(b)
    if not b then return end
    if firesignal then
        pcall(function() firesignal(b.MouseButton1Click) end)
        pcall(function() firesignal(b.Activated) end)
    end
    if getconnections then
        pcall(function() for _, c in ipairs(getconnections(b.MouseButton1Click)) do pcall(c.Fire, c) end end)
        pcall(function() for _, c in ipairs(getconnections(b.Activated)) do pcall(c.Fire, c) end end)
    end
end

local function countBahan(keyword, exactOnly)
    local kw = keyword:lower()
    local total, fuzzy = 0, 0
    local function scan(container)
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") then
                local base, n = t.Name:match("^(.-) x(%d+)$")
                local bname = base or t.Name
                local jml = tonumber(n) or 1
                local lb = bname:lower()
                if lb == kw then total = total + jml
                elseif lb:find(kw, 1, true) then fuzzy = fuzzy + jml end
            end
        end
    end
    pcall(scan, player.Backpack)
    if character then pcall(scan, character) end
    if exactOnly then return total end
    return total > 0 and total or fuzzy
end

local MOVE_SPEED = 65
local sessionNoClipConn = nil
local noClipEnabled = false

local function setSessionNoClip(enabled)
    if enabled then
        if sessionNoClipConn then return end
        sessionNoClipConn = RunService.Stepped:Connect(function()
            if refreshChar() then
                for _, p in ipairs(character:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    else
        if sessionNoClipConn then sessionNoClipConn:Disconnect(); sessionNoClipConn = nil end
        if not noClipEnabled and refreshChar() then
            for _, p in ipairs(character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end

local function glideStep(dest, dt, arriveDist)
    arriveDist = arriveDist or 0.6
    if not hrp then return false end
    local cur = hrp.Position
    local diff = dest - cur
    local dist = diff.Magnitude
    if dist <= arriveDist then
        hrp.CFrame = CFrame.new(cur) * hrp.CFrame.Rotation
        hrp.Velocity = Vector3.zero
        return true
    end
    local step = math.min(dist, MOVE_SPEED * math.min(dt or 0.016, 0.1))
    hrp.CFrame = CFrame.new(cur + diff.Unit * step)
    hrp.Velocity = Vector3.zero
    return false
end

local function findOwnKiosk()
    local ka = workspace:FindFirstChild("KiosAktif")
    if not ka then return nil end
    local exact = ka:FindFirstChild("Kios_" .. player.Name)
    if exact then return exact end
    local lname = player.Name:lower()
    for _, k in ipairs(ka:GetChildren()) do
        if k.Name:lower():find(lname, 1, true) then return k end
    end
    return nil
end

local function getKioskStation(kind)
    local kiosk = findOwnKiosk()
    if not kiosk then return nil, "Kios tidak ditemukan" end
    local alat = kiosk:FindFirstChild("AlatMasak")
    if not alat then return nil, "AlatMasak tidak ada" end
    local part = alat:FindFirstChild(kind)
    if not part then return nil, kind .. " tidak ada" end
    local pos
    if part:IsA("BasePart") then pos = part.Position
    else pcall(function() pos = part:GetPivot().Position end) end
    if not pos then return nil, "Posisi " .. kind .. " unknown" end
    return { part = part, pos = pos }
end

local function clickWorldPos(worldPos)
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local sp, onScreen
    pcall(function() sp, onScreen = cam:WorldToViewportPoint(worldPos) end)
    if not sp or not onScreen then return false end
    pcall(function() VIM:SendMouseMoveEvent(sp.X, sp.Y, game) end)
    task.wait(0.08)
    pcall(function() VIM:SendMouseButtonEvent(sp.X, sp.Y, 0, true, game, 1) end)
    task.wait(0.07)
    pcall(function() VIM:SendMouseButtonEvent(sp.X, sp.Y, 0, false, game, 1) end)
    return true
end
-- ============================================================
-- LOAD WINDUI + CREATE WINDOW
-- ============================================================
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()

pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("WindUI")
    if old then old:Destroy() end
end)

local Window = WindUI:CreateWindow({
    Title = "Devils Market | ZOND EL SCRIPTS",
    Icon = "skull",
    Author = "by ZondEl",
    Folder = "ZS_DevilsMarket",
    Size = UDim2.fromOffset(580, 460),
    Theme = "Dark",
    KeySystem = {
        Title = "ZS Key System",
        Description = "Masukkan key untuk menggunakan script.\nKey: cek Discord.",
        Key = VALID_KEY,
    },
    OpenButton = {
        Title = "ZS Menu",
        CornerRadius = UDim.new(0, 10),
        StrokeThickness = 2,
        Enabled = true,
        Draggable = true,
        Scale = 0.5,
        Color = ColorSequence.new(Color3.fromHex("#8B00FF"), Color3.fromHex("#FF0040")),
    },
    Topbar = { Height = 44, ButtonsType = "Mac" },
})

Window:Tag({ Title = "v3.0", Icon = "github", Color = Color3.fromHex("#8B00FF"), Border = true })

local TabCollect = Window:Tab({ Title = "Auto Collect", Icon = "package" })
local TabAuto = Window:Tab({ Title = "Auto Farm", Icon = "sprout" })
local TabTP = Window:Tab({ Title = "Teleport", Icon = "map-pin" })
local TabMove = Window:Tab({ Title = "Movement", Icon = "zap" })
local TabAbout = Window:Tab({ Title = "About", Icon = "info" })

-- ============================================================
-- MODULE: AUTO COLLECT
-- ============================================================
local collecting = false
local collectedCount = 0

local ITEMS = {
    {name="Gagak", spots={
        Vector3.new(1776,114,458), Vector3.new(1804,114,512),
        Vector3.new(1734,114,545), Vector3.new(1699,114,499),
        Vector3.new(1750,114,420), Vector3.new(1820,114,440),
    }},
    {name="Kepiting Sungai", spots={
        Vector3.new(1680,108,320), Vector3.new(1710,108,295),
        Vector3.new(1650,108,340), Vector3.new(1730,108,310),
    }},
    {name="Melati", spots={
        Vector3.new(1870,113,380), Vector3.new(1890,113,410),
        Vector3.new(1850,113,440), Vector3.new(1910,113,395),
    }},
    {name="Jamur Kuburan", spots={
        Vector3.new(1780,113,600), Vector3.new(1810,113,630),
        Vector3.new(1750,113,650), Vector3.new(1830,113,610),
    }},
    {name="Dupa", spots={
        Vector3.new(1900,113,500), Vector3.new(1930,113,520),
        Vector3.new(1870,113,540),
    }},
    {name="Kemenyan", spots={
        Vector3.new(1950,113,350), Vector3.new(1970,113,380),
        Vector3.new(1940,113,320),
    }},
}

local itemNames = {}
for _, itm in ipairs(ITEMS) do table.insert(itemNames, itm.name) end

local selectedItem = ITEMS[1]
local maxCollect = 50
local searchRange = 80

TabCollect:Section({Title = "Auto Collect Items", TextSize = 16})
TabCollect:Dropdown({Title="Pilih Item", Icon="package", Values=itemNames, Value=itemNames[1], Callback=function(val)
    for _, itm in ipairs(ITEMS) do
        if itm.name == val then selectedItem = itm; break end
    end
end})
TabCollect:Slider({Title="Max Collect (0=unlimited)", Min=0, Max=200, Value=50, Callback=function(v) maxCollect=v end})
TabCollect:Slider({Title="Search Range (studs)", Min=20, Max=200, Value=80, Callback=function(v) searchRange=v end})

local function findCollectibles(itemName)
    local results = {}
    local kw = itemName:lower()
    local folders = {}
    for _, fname in ipairs({"Collectibles","Items","Spawns","SpawnedItems"}) do
        local f = workspace:FindFirstChild(fname)
        if f then table.insert(folders, f) end
    end
    if #folders == 0 then table.insert(folders, workspace) end
    for _, folder in ipairs(folders) do
        for _, obj in ipairs(folder:GetDescendants()) do
            if obj:IsA("BasePart") or obj:IsA("Model") then
                if obj.Name:lower():find(kw, 1, true) then
                    local pos
                    if obj:IsA("BasePart") then pos = obj.Position
                    elseif obj:IsA("Model") then
                        local prim = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if prim then pos = prim.Position end
                    end
                    if pos then table.insert(results, {obj=obj, pos=pos}) end
                end
            end
        end
    end
    return results
end

local function collectOne(target)
    if not refreshChar() then return false end
    local t0 = tick()
    while tick()-t0 < 4 do
        if not collecting then return false end
        if not refreshChar() then return false end
        if glideStep(target.pos, 0.016, 3) then break end
        task.wait()
    end
    task.wait(0.1)
    local prompt = target.obj and target.obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt and target.obj and target.obj.Parent then
        prompt = target.obj.Parent:FindFirstChildWhichIsA("ProximityPrompt", true)
    end
    if prompt then
        pcall(function() fireproximityprompt(prompt) end)
        task.wait(0.3)
    else
        pressE(true); task.wait(0.3); pressE(false); task.wait(0.2)
    end
    if target.obj then
        local cd = target.obj:FindFirstChildWhichIsA("ClickDetector", true)
        if cd then pcall(function() fireclickdetector(cd) end); task.wait(0.2) end
    end
    return true
end

TabCollect:Button({Title="Start Collect", Icon="play", Color=Color3.fromHex("#00C853"), Callback=function()
    if collecting then return end
    collecting = true
    collectedCount = 0
    setSessionNoClip(true)
    WindUI:Notify({Title="Collect", Content="Mencari "..selectedItem.name.."...", Duration=3})
    task.spawn(function()
        while collecting do
            if not refreshChar() then task.wait(1)
            else
                local found = findCollectibles(selectedItem.name)
                local hrpPos = hrp.Position
                local inRange = {}
                for _, f in ipairs(found) do
                    local d = (f.pos - hrpPos).Magnitude
                    if d <= searchRange then f.dist = d; table.insert(inRange, f) end
                end
                table.sort(inRange, function(a,b) return a.dist < b.dist end)
                if #inRange > 0 then
                    collectOne(inRange[1])
                    collectedCount = collectedCount + 1
                    if maxCollect > 0 and collectedCount >= maxCollect then break end
                    task.wait(0.3)
                else
                    local spots = selectedItem.spots
                    if spots and #spots > 0 then
                        for i = 1, #spots do
                            if not collecting then break end
                            local t0 = tick()
                            while collecting and tick()-t0 < 4 do
                                if not refreshChar() then break end
                                if glideStep(spots[i], 0.016, 4) then break end
                                task.wait()
                            end
                            pressE(true); task.wait(0.2); pressE(false); task.wait(0.5)
                            if #findCollectibles(selectedItem.name) > 0 then break end
                        end
                    else
                        task.wait(2)
                    end
                end
            end
        end
        collecting = false
        setSessionNoClip(false)
        WindUI:Notify({Title="Collect", Content="Selesai! Total: "..collectedCount, Duration=5})
    end)
end})

TabCollect:Button({Title="Stop Collect", Icon="square", Color=Color3.fromHex("#FF1744"), Callback=function()
    collecting = false
end})

TabCollect:Paragraph({Title="Info", Desc="Cari item di workspace lalu glide ke sana. Jika kosong, patrol ke spawn spots."})
-- ============================================================
-- MODULE: AUTO FARM (Potong, Masak, Beli Bibit, Tanam)
-- ============================================================
local butcherActive = false
local cookActive = false
local seedActive = false
local plantActive = false

-- AUTO POTONG
TabAuto:Section({Title = "Auto Potong Gagak", TextSize = 16})
local butcherAmount = 0
TabAuto:Slider({Title="Jumlah (0=habiskan)", Min=0, Max=100, Value=0, Callback=function(v) butcherAmount=v end})

TabAuto:Button({Title="Start Potong", Icon="play", Color=Color3.fromHex("#00C853"), Callback=function()
    if butcherActive then return end
    local st, err = getKioskStation("Pemotongan")
    if not st then WindUI:Notify({Title="Error",Content=tostring(err),Duration=5}); return end
    butcherActive = true
    setSessionNoClip(true)
    WindUI:Notify({Title="Potong", Content="Memulai potong gagak...", Duration=3})
    task.spawn(function()
        local count = 0
        while butcherActive do
            if not refreshChar() then task.wait(1)
            else
                local arrived = false
                local t0 = tick()
                while butcherActive and tick()-t0 < 5 do
                    if glideStep(st.pos, 0.016, 4) then arrived = true; break end
                    task.wait()
                end
                if arrived and butcherActive then
                    pressE(true); task.wait(1.5); pressE(false); task.wait(1)
                    count = count + 1
                    if butcherAmount > 0 and count >= butcherAmount then break end
                    if countBahan("Gagak", true) <= 0 then break end
                end
            end
        end
        butcherActive = false
        setSessionNoClip(false)
        WindUI:Notify({Title="Potong", Content="Selesai! Total: "..count, Duration=5})
    end)
end})

TabAuto:Button({Title="Stop Potong", Icon="square", Color=Color3.fromHex("#FF1744"), Callback=function()
    butcherActive = false
end})

-- AUTO MASAK
TabAuto:Section({Title = "Auto Masak / Cook", TextSize = 16})

local RECIPE_LIST = {
    {id="SateGagak", display="Sate Gagak", bahan={{"Daging Gagak",1}}},
    {id="JamurRebus", display="Jamur Rebus Kuburan", bahan={{"Jamur Kuburan",1}}},
    {id="SateKepiting", display="Sate Kepiting", bahan={{"Kepiting Sungai",3},{"Dupa",1}}},
    {id="TumisKamboja", display="Tumis Kamboja", bahan={{"Kamboja",1}}},
    {id="PisangRajaRebus", display="Pisang Raja Rebus", bahan={{"Pisang",1}}},
}
local selectedRecipe = RECIPE_LIST[1]
local cookAmount = 0

local recipeNames = {}
for _, r in ipairs(RECIPE_LIST) do table.insert(recipeNames, r.display) end

TabAuto:Dropdown({Title="Pilih Resep", Icon="chef-hat", Values=recipeNames, Value="Sate Gagak", Callback=function(val)
    for _, r in ipairs(RECIPE_LIST) do if r.display == val then selectedRecipe = r; break end end
end})
TabAuto:Slider({Title="Jumlah Masak (0=habiskan)", Min=0, Max=50, Value=0, Callback=function(v) cookAmount=v end})

local function isCookGuiOpen()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return false, nil end
    for _, sg in ipairs(pg:GetChildren()) do
        if sg:IsA("ScreenGui") and sg.Enabled then
            local nm = sg.Name:lower()
            if nm:find("masak",1,true) or nm:find("cook",1,true) or nm:find("kitchen",1,true) then
                return true, sg
            end
        end
    end
    return false, nil
end

local function closeCookGui()
    local open, gui = isCookGuiOpen()
    if not open or not gui then return end
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("GuiButton") then
            local n = normTxt(d.Name)
            local t = normTxt(buttonText(d))
            if n:find("close",1,true) or n=="x" or t=="x" or t:find("tutup",1,true) then
                clickBtn(d); task.wait(0.25); return
            end
        end
    end
    gui.Enabled = false
end

local function findMasakButton(recipe)
    local _, gui = isCookGuiOpen()
    if not gui then return nil end
    local target = normTxt(recipe.display)
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("GuiButton") and guiVisible(d) then
            local t = normTxt(buttonText(d))
            if t:find(target, 1, true) then return d end
        end
    end
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextLabel") and guiVisible(d) then
            if normTxt(d.Text):find(target, 1, true) then
                local parent = d.Parent
                if parent then
                    for _, ch in ipairs(parent:GetDescendants()) do
                        if ch:IsA("GuiButton") then
                            local bt = normTxt(buttonText(ch))
                            if bt:find("masak",1,true) or bt:find("cook",1,true) then return ch end
                        end
                    end
                end
            end
        end
    end
    return nil
end

TabAuto:Button({Title="Start Masak", Icon="play", Color=Color3.fromHex("#00C853"), Callback=function()
    if cookActive then return end
    local st, err = getKioskStation("Kompor")
    if not st then WindUI:Notify({Title="Error",Content=tostring(err),Duration=5}); return end
    cookActive = true
    setSessionNoClip(true)
    WindUI:Notify({Title="Masak", Content="Memulai masak "..selectedRecipe.display, Duration=3})
    task.spawn(function()
        local count = 0
        while cookActive do
            if not refreshChar() then task.wait(1)
            else
                local t0 = tick()
                while cookActive and tick()-t0 < 5 do
                    if glideStep(st.pos, 0.016, 4) then break end
                    task.wait()
                end
                if not cookActive then break end
                if not isCookGuiOpen() then
                    setSessionNoClip(false); task.wait(0.1)
                    pressE(true); task.wait(0.3); pressE(false)
                    local t1 = tick()
                    while tick()-t1 < 3 and not isCookGuiOpen() do task.wait(0.2) end
                    setSessionNoClip(true)
                end
                if not isCookGuiOpen() then
                    WindUI:Notify({Title="Masak",Content="Gagal buka GUI dapur",Duration=3}); break
                end
                task.wait(0.3)
                local btn = findMasakButton(selectedRecipe)
                if btn then
                    clickBtn(btn); task.wait(0.5)
                    count = count + 1
                    if cookAmount > 0 and count >= cookAmount then break end
                    local hasBahan = true
                    for _, b in ipairs(selectedRecipe.bahan) do
                        if countBahan(b[1], false) < b[2] then hasBahan = false; break end
                    end
                    if not hasBahan then break end
                else
                    WindUI:Notify({Title="Masak",Content="Tombol resep tidak ditemukan",Duration=3}); break
                end
                task.wait(1)
            end
        end
        cookActive = false
        closeCookGui()
        setSessionNoClip(false)
        WindUI:Notify({Title="Masak", Content="Selesai! Total: "..count, Duration=5})
    end)
end})

TabAuto:Button({Title="Stop Masak", Icon="square", Color=Color3.fromHex("#FF1744"), Callback=function()
    cookActive = false
end})
-- BELI BIBIT
TabAuto:Section({Title = "Auto Beli Bibit", TextSize = 16})
local seedChecked = {Pisang=true, Melati=true, Kamboja=true}
TabAuto:Toggle({Title="Bibit Pisang", Value=true, Callback=function(v) seedChecked.Pisang=v end})
TabAuto:Toggle({Title="Bibit Melati", Value=true, Callback=function(v) seedChecked.Melati=v end})
TabAuto:Toggle({Title="Bibit Kamboja", Value=true, Callback=function(v) seedChecked.Kamboja=v end})

local SEED_SHOP_POS = Vector3.new(1872.2, 112.7, 289.0)

local function isShopGuiOpen()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return false, nil end
    for _, sg in ipairs(pg:GetChildren()) do
        if sg:IsA("ScreenGui") and sg.Enabled then
            local nm = sg.Name:lower()
            if nm:find("shop",1,true) or nm:find("toko",1,true) or nm:find("bibit",1,true) then
                return true, sg
            end
        end
    end
    return false, nil
end

local function findSeedBuyBtn(seedName, gui)
    local want = normTxt(seedName)
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextLabel") and guiVisible(d) then
            if normTxt(d.Text):find(want, 1, true) then
                local parent = d.Parent
                if parent then
                    for _, ch in ipairs(parent:GetDescendants()) do
                        if ch:IsA("GuiButton") then return ch end
                    end
                end
            end
        end
    end
    return nil
end

TabAuto:Button({Title="Start Beli Bibit", Icon="play", Color=Color3.fromHex("#00C853"), Callback=function()
    if seedActive then return end
    seedActive = true
    WindUI:Notify({Title="Beli Bibit", Content="Menuju toko bibit...", Duration=3})
    task.spawn(function()
        local bought = 0
        if refreshChar() then
            setSessionNoClip(true)
            local t0 = tick()
            while seedActive and tick()-t0 < 6 do
                if glideStep(SEED_SHOP_POS, 0.016, 4) then break end
                task.wait()
            end
            setSessionNoClip(false); task.wait(0.2)
            pressE(true); task.wait(0.5); pressE(false)
            local t1 = tick()
            while tick()-t1 < 4 and not isShopGuiOpen() do task.wait(0.2) end
            local open, gui = isShopGuiOpen()
            if open and gui then
                task.wait(0.5)
                local seeds = {}
                if seedChecked.Pisang then table.insert(seeds, "bibit pisang") end
                if seedChecked.Melati then table.insert(seeds, "bibit melati") end
                if seedChecked.Kamboja then table.insert(seeds, "bibit kamboja") end
                for _, name in ipairs(seeds) do
                    if not seedActive then break end
                    local btn = findSeedBuyBtn(name, gui)
                    if btn then clickBtn(btn); task.wait(0.5); bought = bought + 1 end
                end
                gui.Enabled = false
            else
                WindUI:Notify({Title="Beli Bibit",Content="Gagal buka toko",Duration=3})
            end
        end
        seedActive = false
        setSessionNoClip(false)
        WindUI:Notify({Title="Beli Bibit", Content="Selesai! Dibeli: "..bought, Duration=5})
    end)
end})

TabAuto:Button({Title="Stop Beli Bibit", Icon="square", Color=Color3.fromHex("#FF1744"), Callback=function()
    seedActive = false
end})

-- TANAM + SIRAM + PANEN
TabAuto:Section({Title = "Auto Tanam + Siram + Panen", TextSize = 16})
TabAuto:Paragraph({Title="Info", Desc="Tanam bibit, siram tanaman kering, panen yang sudah ready."})

local function findMyPlot()
    for _, fname in ipairs({"LahanPlot","Plots","PlayerPlots"}) do
        local folder = workspace:FindFirstChild(fname)
        if folder then
            for _, p in ipairs(folder:GetChildren()) do
                if p:GetAttribute("Owner") == player.UserId or p:GetAttribute("Owner") == player.Name then return p end
                if p.Name:lower():find(player.Name:lower(), 1, true) then return p end
            end
        end
    end
    return nil
end

local function getPlotPlants(plot)
    local t = {}
    if not plot then return t end
    for _, child in ipairs(plot:GetDescendants()) do
        if child:IsA("Model") or child:IsA("BasePart") then
            local fase = child:GetAttribute("Fase") or child:GetAttribute("Stage") or ""
            if fase ~= "" or child:GetAttribute("AirSisa") ~= nil then table.insert(t, child) end
        end
    end
    return t
end

local function findSeedTool()
    local bp = player:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local nm = t.Name:lower()
            if nm:find("bibit",1,true) or nm:find("seed",1,true) or t:GetAttribute("IsSeed") then return t end
        end
    end
    return nil
end

local function findWateringCan()
    for _, container in ipairs({player:FindFirstChild("Backpack"), character}) do
        if container then
            for _, t in ipairs(container:GetChildren()) do
                if t:IsA("Tool") and (t.Name:lower():find("penyiram",1,true) or t.Name:lower():find("water",1,true)) then return t end
            end
        end
    end
    return nil
end

TabAuto:Button({Title="Start Tanam+Siram+Panen", Icon="play", Color=Color3.fromHex("#00C853"), Callback=function()
    if plantActive then return end
    local plot = findMyPlot()
    if not plot then WindUI:Notify({Title="Error",Content="Lahan tidak ditemukan!",Duration=5}); return end
    plantActive = true
    setSessionNoClip(true)
    WindUI:Notify({Title="Farm", Content="Memulai tanam+siram+panen...", Duration=3})
    task.spawn(function()
        local planted = 0
        -- TANAM
        local seed = findSeedTool()
        if seed and plantActive then
            pcall(function() humanoid:EquipTool(seed) end); task.wait(0.3)
            local plotPos
            if plot:IsA("BasePart") then plotPos = plot.Position
            else pcall(function() plotPos = plot:GetPivot().Position end) end
            if plotPos then
                local t0 = tick()
                while plantActive and tick()-t0 < 4 do
                    if not refreshChar() then break end
                    if glideStep(plotPos, 0.016, 4) then break end
                    task.wait()
                end
                for i = 1, 10 do
                    if not plantActive then break end
                    pressE(true); task.wait(0.5); pressE(false); task.wait(0.8)
                    planted = planted + 1
                    if not findSeedTool() then break end
                end
            end
            pcall(function() humanoid:UnequipTools() end)
        end
        -- SIRAM
        if plantActive then
            local can = findWateringCan()
            if can then
                pcall(function() humanoid:EquipTool(can) end); task.wait(0.3)
                local plants = getPlotPlants(plot)
                for _, pl in ipairs(plants) do
                    if not plantActive then break end
                    local sisa = pl:GetAttribute("AirSisa") or 999
                    local maks = pl:GetAttribute("AirMax") or 150
                    if sisa < maks then
                        local pos
                        if pl:IsA("BasePart") then pos = pl.Position
                        else pcall(function() pos = pl:GetPivot().Position end) end
                        if pos then
                            local t0 = tick()
                            while plantActive and tick()-t0 < 3 do
                                if not refreshChar() then break end
                                if glideStep(pos, 0.016, 3) then break end
                                task.wait()
                            end
                            pressE(true); task.wait(0.4); pressE(false); task.wait(0.3)
                        end
                    end
                end
                pcall(function() humanoid:UnequipTools() end)
            end
        end
        -- PANEN
        if plantActive then
            local plants = getPlotPlants(plot)
            for _, pl in ipairs(plants) do
                if not plantActive then break end
                local fase = tostring(pl:GetAttribute("Fase") or pl:GetAttribute("Stage") or ""):lower()
                if fase:find("ready") or fase:find("panen") or fase:find("harvest") then
                    local pos
                    if pl:IsA("BasePart") then pos = pl.Position
                    else pcall(function() pos = pl:GetPivot().Position end) end
                    if pos then
                        local t0 = tick()
                        while plantActive and tick()-t0 < 3 do
                            if not refreshChar() then break end
                            if glideStep(pos, 0.016, 3) then break end
                            task.wait()
                        end
                        pressE(true); task.wait(0.8); pressE(false); task.wait(0.4)
                    end
                end
            end
        end
        plantActive = false
        setSessionNoClip(false)
        pcall(function() humanoid:UnequipTools() end)
        WindUI:Notify({Title="Farm", Content="Selesai! Planted: "..planted, Duration=5})
    end)
end})

TabAuto:Button({Title="Stop Tanam+Siram+Panen", Icon="square", Color=Color3.fromHex("#FF1744"), Callback=function()
    plantActive = false
end})
-- ============================================================
-- MODULE: MOVEMENT (Speed, Fly, NoClip)
-- ============================================================
local speedConn = nil
local flyConn = nil
local noClipConn = nil
local bodyVel = nil
local bodyGyro = nil
local flyEnabled = false

TabMove:Section({Title = "Speed Hack", TextSize = 16})
local walkSpeed = 80
TabMove:Slider({Title="Walk Speed", Min=16, Max=300, Value=80, Callback=function(v) walkSpeed=v end})

TabMove:Toggle({Title="Enable Speed", Value=false, Callback=function(v)
    if v then
        if speedConn then speedConn:Disconnect() end
        speedConn = RunService.Heartbeat:Connect(function()
            if refreshChar() then humanoid.WalkSpeed = walkSpeed end
        end)
    else
        if speedConn then speedConn:Disconnect(); speedConn = nil end
        if refreshChar() then humanoid.WalkSpeed = 16 end
    end
end})

TabMove:Section({Title = "Fly", TextSize = 16})
local flySpeed = 60
TabMove:Slider({Title="Fly Speed", Min=10, Max=200, Value=60, Callback=function(v) flySpeed=v end})

local function startFly()
    if not refreshChar() then return end
    flyEnabled = true
    bodyVel = Instance.new("BodyVelocity")
    bodyVel.MaxForce = Vector3.new(1e9,1e9,1e9)
    bodyVel.Velocity = Vector3.zero
    bodyVel.Parent = hrp
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e9,1e9,1e9)
    bodyGyro.P = 10000
    bodyGyro.CFrame = hrp.CFrame
    bodyGyro.Parent = hrp
    flyConn = RunService.Heartbeat:Connect(function()
        if not flyEnabled or not refreshChar() then return end
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end
        if dir.Magnitude > 0 then dir = dir.Unit * flySpeed end
        bodyVel.Velocity = dir
        bodyGyro.CFrame = cam.CFrame
    end)
end

local function stopFly()
    flyEnabled = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if bodyVel then bodyVel:Destroy(); bodyVel = nil end
    if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
end

TabMove:Toggle({Title="Enable Fly", Value=false, Callback=function(v)
    if v then startFly() else stopFly() end
end})

TabMove:Section({Title = "NoClip", TextSize = 16})
TabMove:Toggle({Title="Enable NoClip", Value=false, Callback=function(v)
    noClipEnabled = v
    if v then
        noClipConn = RunService.Stepped:Connect(function()
            if refreshChar() then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if noClipConn then noClipConn:Disconnect(); noClipConn = nil end
        if refreshChar() then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end})

-- ============================================================
-- MODULE: TELEPORT
-- ============================================================
TabTP:Section({Title = "Preset Locations", TextSize = 16})

local TP_LOCS = {
    {name="Trading Hall", x=1924.8, y=118.2, z=468.3},
    {name="Pig Dealer", x=1852.3, y=112.8, z=293.9},
    {name="Seed Shop", x=1872.2, y=112.7, z=289.0},
    {name="Shop", x=1909.4, y=113.3, z=75.0},
    {name="Spirit Chest", x=1929.2, y=113.3, z=182.2},
    {name="Mysterious Man", x=1878.6, y=113.3, z=193.3},
    {name="Maze", x=1728.9, y=112.8, z=406.5},
    {name="Finish Maze", x=1645.8, y=112.9, z=620.2},
}

local function doTp(x, y, z)
    if refreshChar() then hrp.CFrame = CFrame.new(x, y, z); return true end
    return false
end

for _, loc in ipairs(TP_LOCS) do
    TabTP:Button({Title=loc.name, Icon="map-pin", Callback=function()
        if doTp(loc.x, loc.y, loc.z) then
            WindUI:Notify({Title="Teleport", Content="TP -> "..loc.name, Duration=3})
        else
            WindUI:Notify({Title="Error", Content="No character!", Duration=3})
        end
    end})
end

TabTP:Section({Title = "Custom Coordinates", TextSize = 16})
local customX, customY, customZ = "0", "10", "0"
TabTP:Input({Title="X", Placeholder="0", Value="0", Callback=function(v) customX=v end})
TabTP:Input({Title="Y", Placeholder="10", Value="10", Callback=function(v) customY=v end})
TabTP:Input({Title="Z", Placeholder="0", Value="0", Callback=function(v) customZ=v end})

TabTP:Button({Title="Teleport to Custom XYZ", Icon="navigation", Color=Color3.fromHex("#2196F3"), Callback=function()
    local x, y, z = tonumber(customX), tonumber(customY), tonumber(customZ)
    if x and y and z then
        doTp(x, y, z)
        WindUI:Notify({Title="Teleport", Content=string.format("TP -> %.0f, %.0f, %.0f", x, y, z), Duration=3})
    else
        WindUI:Notify({Title="Error", Content="Masukkan angka X Y Z yang valid", Duration=3})
    end
end})

TabTP:Button({Title="Copy My Position", Icon="copy", Callback=function()
    if refreshChar() then
        local p = hrp.Position
        local txt = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
        pcall(function() if setclipboard then setclipboard(txt) end end)
        WindUI:Notify({Title="Position", Content="Copied: "..txt, Duration=3})
    end
end})

-- ============================================================
-- ABOUT TAB
-- ============================================================
TabAbout:Section({Title = "ZOND EL SCRIPTS", TextSize = 18})
TabAbout:Paragraph({
    Title = "Devils Market v3.0",
    Desc = "Features:\n- Auto Collect (Gagak, Kepiting, Melati, Jamur, Dupa, Kemenyan)\n- Auto Potong, Masak, Beli Bibit\n- Auto Tanam + Siram + Panen\n- Teleport Presets + Custom XYZ\n- Speed, Fly, NoClip\n\nExecutor: Potassium\nGUI: WindUI Library",
})
TabAbout:Button({Title="Copy Discord Link", Icon="link", Callback=function()
    pcall(function() if setclipboard then setclipboard(DISCORD_LINK) end end)
    WindUI:Notify({Title="Copied!", Content="Discord link copied", Duration=3})
end})
TabAbout:Button({Title="Copy YouTube Link", Icon="link", Callback=function()
    pcall(function() if setclipboard then setclipboard(YOUTUBE_LINK) end end)
    WindUI:Notify({Title="Copied!", Content="YouTube link copied", Duration=3})
end})

-- ============================================================
-- RESPAWN HANDLER
-- ============================================================
player.CharacterAdded:Connect(function()
    task.wait(1)
    refreshChar()
    if flyEnabled then
        stopFly()
        task.wait(0.2)
        startFly()
    end
end)

WindUI:Notify({Title = "Devils Market", Content = "v3.0 loaded successfully!", Duration = 5})
