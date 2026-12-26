-- [SPLIT] prefetch modul paralel. Kalau loader sudah mengunduh (env.RICK_PRE.coreSrc) hasilnya dipakai ulang.
do
local env = (getgenv and getgenv() or _G)
local base = env.CHUNK_BASE or ""
-- unduh async (request yield, tidak membekukan layar); HttpGet hanya cadangan
local fetch = env.RICK_FETCH
if not fetch then
fetch = function(url)
local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
if req then
local okR, res = pcall(req, { Url = url, Method = "GET" })
if okR and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 and (res.StatusCode == nil or res.StatusCode == 200) then
return res.Body
end
end
local okG, body = pcall(function() return game:HttpGet(url) end)
if okG and type(body) == "string" and #body > 0 then return body end
return nil
end
env.RICK_FETCH = fetch
end
-- jeda satu frame bila sudah >14 ms bekerja sejak jeda terakhir (dipakai runInit dan pembuat UI)
if not env.RICK_SMOOTH then
local last = os.clock()
env.RICK_SMOOTH = function()
if os.clock() - last > 0.014 and coroutine.isyieldable() then
task.wait()
last = os.clock()
end
end
end
local P = env.RICK_PRE
if not (P and type(P.src) == "table") then
P = { base = base, src = {}, left = 0 }
env.RICK_PRE = P
local list = {"InitAntiBlind", "InitSkillCheck", "InitEspEngine", "InitEnvOverrides", "InitOverlayEngine", "InitPerfMode", "InitCustomization", "InitParry", "InitTofSilentAim", "InitFlaskSilentAim", "InitAbyssDodge", "InitSpearEngine", "InitKillerCam", "InitBreakSpd", "InitSpoof", "InitFlowstate", "InitTraversal", "InitTrajectories", "InitLocoEngine", "InitTwistCharge", "InitArmVisuals", "InitTrajectoryLine", "InitAbilityEngine", "InitBanner", "InitMwEngine", "InitFlashAim", "InitMatchSync", "InitAutoDisarm", "InitAutoPalletDrop", "InitInfiniteLunge", "InitAntiStun", "InitSpearLongRange", "InitVeilSpearFx", "InitHellHands", "InitControlCenter"}
local map = {InitAntiBlind="d/a01",InitSkillCheck="d/a02",InitEspEngine="d/a03",InitEnvOverrides="d/a04",InitOverlayEngine="d/a05",InitPerfMode="d/a06",InitCustomization="d/a07",InitParry="d/a08",InitTofSilentAim="d/a09",InitFlaskSilentAim="d/a10",InitAbyssDodge="d/a11",InitSpearEngine="d/a12",InitKillerCam="d/a13",InitBreakSpd="d/a14",InitSpoof="d/a15",InitFlowstate="d/a16",InitTraversal="d/a17",InitTrajectories="d/a18",InitLocoEngine="d/a19",InitTwistCharge="d/a20",InitArmVisuals="d/a21",InitTrajectoryLine="d/a22",InitAbilityEngine="d/a23",InitBanner="d/a24",InitMwEngine="d/a25",InitFlashAim="d/a26",InitMatchSync="d/a27",InitAutoDisarm="d/a28",InitAutoPalletDrop="d/a29",InitInfiniteLunge="d/a30",InitAntiStun="d/a31",InitSpearLongRange="d/a32",InitVeilSpearFx="d/a33",InitHellHands="d/a34",InitControlCenter="d/a35"}
env.RICK_MAP = map
P.left = #list
for _, n in ipairs(list) do
task.spawn(function()
local res = fetch(base .. (map[n] or n) .. ".lua")
if res then P.src[n] = res end
P.left = P.left - 1
end)
end
end
end

-- [SPLIT] pastikan modul sudah terunduh sebelum engine jalan
do
local env = (getgenv and getgenv() or _G)
local P = env.RICK_PRE
local t0 = os.clock()
while P and P.left > 0 and os.clock() - t0 < 20 do task.wait(0.05) end
end
-- ==================== ENGINE RICK 4 (tanpa key system) ====================

do

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local ContentProvider = game:GetService("ContentProvider")

local pemainLokal = Players.LocalPlayer


do
        local stamp = _G.RICK_RUN_STAMP
        local job = ""
        pcall(function()
                job = game.JobId or ""
        end)
        local kembar = false
        if type(stamp) == "table" and stamp.job == job and job ~= ""
                and type(stamp.t) == "number" and (os.clock() - stamp.t) < 8 then
                kembar = true
        end
        if not kembar then
                local function cekHidup(container)
                        if kembar or not container then
                                return
                        end
                        for _, c in ipairs(container:GetChildren()) do
                                if c:IsA("ScreenGui") then
                                        local nm = c.Name
                                        if nm == "LoadingBiru" or nm == "MenuBiru"
                                                or nm == "Notifikasi" or nm == (_G.RICK_GUI_NAME42 or "HR_CrownGui")
                                                or nm == "RICK_Island" then
                                                kembar = true
                                        end
                                end
                        end
                end
                pcall(function()
                        if typeof(gethui) == "function" then
                                cekHidup(gethui())
                        end
                end)
                pcall(function()
                        cekHidup(game:GetService("CoreGui"))
                end)
                pcall(function()
                        local pg = pemainLokal and pemainLokal:FindFirstChildOfClass("PlayerGui")
                        if pg then
                                cekHidup(pg)
                        end
                end)
        end
        if kembar then
                warn("[RICK v1] Instansi lain masih hidup - eksekusi ganda dilewati (loading gak diulang)")
                return
        end
        _G.RICK_RUN_STAMP = { job = job, t = os.clock() }
end

pcall(function()
	local src
	if type(_G.RICK_SELFHEAL_SOURCE) == "string" and #_G.RICK_SELFHEAL_SOURCE > 1000 then
		src = _G.RICK_SELFHEAL_SOURCE
	elseif type(getgenv) == "function" then
		local g = getgenv()
		if g and type(g.RICK_V43_SOURCE) == "string" and #g.RICK_V43_SOURCE > 1000 then
			src = g.RICK_V43_SOURCE
		end
	end
	if not src then
		return
	end
	_G.RICK_SELFHEAL_SOURCE = src
	if type(getgenv) == "function" then
		pcall(function()
			getgenv().RICK_V43_SOURCE = src
		end)
	end
	if not _G.RICK_LOADER_ARMED and not _G.RICK_QUEUE_ARMED then
		_G.RICK_QUEUE_ARMED = true
		local qFn
		pcall(function()
			if type(queue_on_teleport) == "function" then
				qFn = queue_on_teleport
			end
		end)
		if not qFn then
			pcall(function()
				if syn and type(syn.queue_on_teleport) == "function" then
					qFn = syn.queue_on_teleport
				end
			end)
		end
		if not qFn then
			pcall(function()
				if fluxus and type(fluxus.queue_on_teleport) == "function" then
					qFn = fluxus.queue_on_teleport
				end
			end)
		end
		if qFn then
			pcall(qFn, src)
		end
	end
end)

do
	local function sapuBangkai(container)
		if not container then
			return
		end
		for _, c in ipairs(container:GetChildren()) do
			if c:IsA("ScreenGui") then
				local nm = c.Name
				if nm == "MenuBiru" or nm == "Notifikasi" or nm == (_G.RICK_GUI_NAME42 or "HR_CrownGui") or nm == "LoadingBiru" or nm == "RICK_Island" then
					pcall(function()
						c:Destroy()
					end)
				end
			end
		end
	end
	pcall(function()
		if typeof(gethui) == "function" then
			sapuBangkai(gethui())
		end
	end)
	pcall(function()
		sapuBangkai(game:GetService("CoreGui"))
	end)
	pcall(function()
		local pg = pemainLokal and pemainLokal:FindFirstChildOfClass("PlayerGui")
		if pg then
			sapuBangkai(pg)
		end
	end)
end

local DURASI_LOADING = 10

local GAMBAR_LOADING = "rbxthumb://type=Asset&id=115710837244017&w=420&h=420"

local function jalankanLoading(bersih)
	local KARTU = Color3.fromRGB(10, 14, 26)
	local MATI = Color3.fromRGB(16, 22, 38)
	local NYALA = Color3.fromRGB(28, 88, 200)
	local JALUR = Color3.fromRGB(36, 46, 72)
	local BIRU = Color3.fromRGB(48, 132, 255)
	local MUDA = Color3.fromRGB(168, 212, 255)
	local PUTIH = Color3.fromRGB(255, 255, 255)

	local function buat(kelas, props, induk)
		local o = Instance.new(kelas)
		for k, v in pairs(props) do o[k] = v end
		if induk then o.Parent = induk end
		return o
	end

	local function bulat(obj, r)
		return buat("UICorner", { CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) }, obj)
	end

	local function tween(obj, waktu, props, gaya, arah)
		local t = TweenService:Create(obj, TweenInfo.new(waktu, gaya or Enum.EasingStyle.Quint, arah or Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end

	local controls
	pcall(function()
		controls = require(pemainLokal:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)):GetControls()
	end)
	local coreAwal = {}
	if controls then controls:Disable() end
	for _, nama in ipairs({ "PlayerList", "Backpack", "Chat", "Health", "EmotesMenu" }) do
		pcall(function()
			local tipe = Enum.CoreGuiType[nama]
			coreAwal[tipe] = StarterGui:GetCoreGuiEnabled(tipe)
			StarterGui:SetCoreGuiEnabled(tipe, false)
		end)
	end

	local gui = buat("ScreenGui", {
		Name = "LoadingBiru",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999999,
	}, pemainLokal:WaitForChild("PlayerGui"))

	local sambungan
	bersih.fungsi = function()
		if sambungan then sambungan:Disconnect() end
		gui:Destroy()
		if controls then controls:Enable() end
		for tipe, nyala in pairs(coreAwal) do
			pcall(function() StarterGui:SetCoreGuiEnabled(tipe, nyala) end)
		end
	end

	buat("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true }, gui)

	local panel = buat("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = KARTU,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 2,
	}, gui)
	local sudutPanel = bulat(panel)
	local skala = buat("UIScale", {}, panel)
	local garis = buat("UIStroke", { Thickness = 2.5, Color = PUTIH, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
	local gradGaris = buat("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, BIRU),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 26, 64)),
			ColorSequenceKeypoint.new(1, BIRU),
		}),
	}, garis)

	local foto = buat("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = MATI,
		Image = GAMBAR_LOADING,
		ScaleType = Enum.ScaleType.Crop,
	}, panel)
	bulat(foto)

	local function elemen(grup, kelas, props, induk)
		props.AnchorPoint = Vector2.new(0.5, 0.5)
		props.Visible = false
		local o = buat(kelas, props, induk or panel)
		local s = buat("UIScale", { Scale = 0 }, o)
		table.insert(grup, { obj = o, skala = s })
		return o
	end

	local function teks(grup, isi, posisi, w, ukuran, warna, rata)
		return elemen(grup, "TextLabel", {
			Position = posisi,
			Size = UDim2.fromOffset(w, 22),
			BackgroundTransparency = 1,
			Text = isi,
			TextSize = ukuran,
			TextColor3 = warna,
			Font = Enum.Font.GothamBold,
			TextXAlignment = rata or Enum.TextXAlignment.Left,
		})
	end

	local menuLoad = {}

	local judulLoad = teks(menuLoad, "Loading", UDim2.new(0.5, -20, 0.5, -12), 100, 16, PUTIH)
	local persen = teks(menuLoad, "0%", UDim2.new(0.5, 76, 0.5, -12), 90, 16, PUTIH, Enum.TextXAlignment.Right)
	local jalur = elemen(menuLoad, "Frame", {
		Position = UDim2.new(0.5, 27, 0.5, 14),
		Size = UDim2.fromOffset(188, 9),
		BackgroundColor3 = JALUR,
	})
	bulat(jalur)
	local isiJalur = buat("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = PUTIH }, jalur)
	bulat(isiJalur)
	local kilau = buat("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, BIRU),
			ColorSequenceKeypoint.new(0.5, MUDA),
			ColorSequenceKeypoint.new(1, BIRU),
		}),
	}, isiJalur)

	local function munculkan(grup)
		for i, e in ipairs(grup) do
			task.delay((i - 1) * 0.06, function()
				e.obj.Visible = true
				tween(e.skala, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
			end)
		end
	end

	local function hilangkan(grup)
		for _, e in ipairs(grup) do
			tween(e.skala, 0.18, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		task.delay(0.2, function()
			for _, e in ipairs(grup) do e.obj.Visible = false end
		end)
	end

	local function pegas(awal, kaku, redam)
		return { x = awal, v = 0, t = awal, k = kaku, d = redam }
	end
	local lebar, tinggi = pegas(0, 200, 15), pegas(0, 230, 16)
	local radius = pegas(38, 180, 24)
	local fx, fy, fs = pegas(0, 170, 20), pegas(0, 170, 20), pegas(0, 190, 19)
	local px, py = pegas(0, 85, 14), pegas(0, 100, 15)
	local semuaPegas = { lebar, tinggi, radius, fx, fy, fs, px, py }

	local mode, meluncur, siap = "bulat", false, false

	sambungan = RunService.RenderStepped:Connect(function(dt)
		local v = gui.AbsoluteSize
		if v.X < 10 or v.Y < 10 then return end
		local s = math.max(0.4, math.min(1, (v.X - 16) / 330, (v.Y - 16) / 252))
		skala.Scale = s

		if meluncur then
			px.t, py.t = 40, v.Y * 0.4
			lebar.t, tinggi.t = 54 / s, 54 / s
		else
			px.t, py.t = v.X / 2, v.Y / 2
		end
		if not siap then
			siap = true
			px.x, py.x = px.t, py.t
		end

		if mode == "load" then
			fx.t, fy.t, fs.t = -104, 0, 52
		else
			fx.t, fy.t, fs.t = 0, 0, math.max(0, math.min(lebar.x, tinggi.x) - (meluncur and 0 or 12))
		end

		local sisa = math.min(dt, 0.1)
		while sisa > 0 do
			local h = math.min(sisa, 1 / 120)
			for _, p in ipairs(semuaPegas) do
				p.v = p.v + ((p.t - p.x) * p.k - p.v * p.d) * h
				p.x = p.x + p.v * h
			end
			sisa = sisa - h
		end

		local w, tg = math.max(0, lebar.x), math.max(0, tinggi.x)
		panel.Size = UDim2.fromOffset(w, tg)
		panel.Position = UDim2.fromOffset(px.x, py.x)
		sudutPanel.CornerRadius = UDim.new(0, math.max(0, math.min(radius.x, w / 2, tg / 2)))
		foto.Size = UDim2.fromOffset(math.max(0, fs.x), math.max(0, fs.x))
		foto.Position = UDim2.new(0.5, fx.x, 0.5, fy.x)
		gradGaris.Rotation = (os.clock() * 90) % 360
		kilau.Offset = Vector2.new((os.clock() * 0.9) % 2 - 1, 0)
	end)

	local function bentuk(w, h, r)
		lebar.t, tinggi.t, radius.t = w, h, r
	end


	bentuk(76, 76, 38)
	task.wait(0.8)
	bentuk(60, 92, 38)
	task.wait(0.18)

	task.wait(0.15)

	task.wait(0.2)
	mode = "bulat"
	bentuk(76, 76, 38)
	task.wait(0.45)
	mode = "load"
	bentuk(280, 72, 36)
	task.wait(0.28)
	munculkan(menuLoad)

	local mulai = os.clock()
	local durasiV4 = DURASI_LOADING
	local n = 0
	while n < 1 do
		n = math.min((os.clock() - mulai) / durasiV4, 1)
		isiJalur.Size = UDim2.fromScale(n, 1)
		persen.Text = math.floor(n * 100) .. "%"
		task.wait()
	end
	judulLoad.Text = "Done"
	lebar.v, tinggi.v = 420, -260
	task.wait(0.6)

	hilangkan(menuLoad)
	task.wait(0.15)
	mode = "bulat"
	bentuk(76, 76, 38)
	task.wait(0.55)
	bentuk(92, 62, 38)
	task.wait(0.16)
	meluncur = true
	task.wait(0.9)
end

do
        local bersih = {}
        local lewatiLoading = true -- loading screen dimatikan (key system tidak disentuh)
        pcall(function()
                if false and getgenv
                        and type(getgenv().RICK_LAST_LOADING) == "number" then
                        lewatiLoading = true
                end
        end)
        if lewatiLoading then
                pcall(function()
                        getgenv().RICK_LAST_LOADING = os.clock()
                end)
        else
                local ok, err = pcall(jalankanLoading, bersih)
                if not ok then warn("[Loading] " .. tostring(err)) end
                pcall(function()
                        if getgenv then
                                getgenv().RICK_LAST_LOADING = os.clock()
                        end
                end)
        end
        if bersih.fungsi then bersih.fungsi() end
end

local ID_GAMBAR = 115710837244017
local GAMBAR = "rbxthumb://type=Asset&id=" .. ID_GAMBAR .. "&w=420&h=420"
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification", {
Title = "RICK v1",
Text = "Game detected. Loading script...",
Duration = 4,
})
end)
local JUDUL = "RICK v1"
local TOMBOL = (game:GetService("UserInputService").TouchEnabled and not game:GetService("UserInputService").KeyboardEnabled) and 40 or 54

local NvLib
do
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Icons = {
    crosshairs = "rbxassetid://96677288280405",
    ghost      = "rbxassetid://95400397758754",
    mouse      = "rbxassetid://74350468513068",
    user       = "rbxassetid://97066657594742",
    pallet     = "rbxassetid://83365140694071",
    hammer     = "rbxassetid://118512898552101",
    code       = "rbxassetid://100793810819046",
    save       = "rbxassetid://136566823798983",
    feather    = "rbxassetid://130188814728078",
    crown      = "rbxassetid://73317911385704",
    dagger     = "rbxassetid://133081986539088",
    baby       = "rbxassetid://127135446273067",
    ad         = "rbxassetid://134916447199398",
    axe_battle = "rbxassetid://91285868461583",
    avatar     = "rbxassetid://0",
}

local FontURLs = {
    FontAwesome = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/FontAwesome.ttf",
    Museo500    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo500.ttf",
    Museo900    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo900.ttf",
}

local function LoadFont(name)
    local ok, result = pcall(function()
        local folder = "NeverloseUI"
        if isfolder and not isfolder(folder) then makefolder(folder) end
        local ttf = folder .. "/" .. name .. ".ttf"
        if not (isfile and isfile(ttf)) then
            writefile(ttf, game:HttpGet(FontURLs[name]))
        end
        local json = folder .. "/" .. name .. ".json"
        writefile(json, game:GetService("HttpService"):JSONEncode({
            name = name,
            faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
        }))
        return Font.new(getcustomasset(json), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    end)
    if ok then return result end
    warn("[NeverloseUI] font load failed (" .. name .. "): " .. tostring(result))
    return nil
end

local Fonts = {}
do
    local pending = 0
    for _, n in ipairs({ "Museo500", "Museo900" }) do
        pending += 1
        task.spawn(function()
            Fonts[n] = LoadFont(n)
            pending -= 1
        end)
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 6 do task.wait(0.05) end
end

local function rgbf(r, g, b) return Color3.new(r, g, b) end
local Theme = {
    Accent        = rgbf(0.30, 0.49, 1.00),
    Text          = rgbf(1, 1, 1),
    TextDisabled  = rgbf(0.74, 0.76, 0.82),
    Border        = rgbf(1, 1, 1),  BorderTransparency = 0.92,
    FrameInactive = rgbf(0.023, 0.039, 0.070),
    FrameActive   = rgbf(0.043, 0.070, 0.137),
    Button        = rgbf(0.031, 0.035, 0.058),
    ButtonHovered = rgbf(0.050, 0.054, 0.078),
    ButtonActive  = rgbf(0.070, 0.074, 0.098),
    GroupBoxBg    = rgbf(0.030, 0.045, 0.080),
    WindowBg      = Color3.fromRGB(2, 2, 2),
    Font          = Fonts.Museo500 or Enum.Font.GothamMedium,
    FontBold      = Fonts.Museo900 or Enum.Font.GothamBlack,
    TextSize      = 13,
}
Theme.AccentSoft = Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.35)
Theme.AccentDim  = Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.60)

local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Font" and typeof(v) == "Font" then
            o.FontFace = v
        elseif k ~= "Parent" then
            o[k] = v
        end
    end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(color, trans)
    return New("UIStroke", {
        Color = color or Theme.Border,
        Transparency = trans or Theme.BorderTransparency,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1,
    })
end

local function Tween(obj, t, props, style)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Fire(cb, ...)
    if not cb then return end
    local ok, err = pcall(cb, ...)
    if not ok then warn("[RICK UI] " .. tostring(err)) end
end

local function Label(props)
    local fit = props.Fit
    props.Fit = nil
    props.BackgroundTransparency = 1
    props.Font = props.Font or Theme.Font
    props.TextSize = props.TextSize or Theme.TextSize
    props.TextColor3 = props.TextColor3 or Theme.Text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    local maxSize = props.TextSize
    local l = New("TextLabel", props)
    if fit then
        l.TextScaled = true
        New("UITextSizeConstraint", { MaxTextSize = maxSize, MinTextSize = 8, Parent = l })
    end
    return l
end

local function Icon(id, size, color, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.Image = id or ""
    props.ImageColor3 = color or Theme.Accent
    props.Size = UDim2.fromOffset(size, size)
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function GetParentGui()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then
        local test = pcall(function() local f = Instance.new("Folder"); f.Parent = core; f:Destroy() end)
        if test then return core end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local Library = { Flags = {}, Icons = Icons, Theme = Theme }
Library.__index = Library

local INNER_W = 217
local IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local function textW(s, size) return #tostring(s) * (size or 13) * 0.52 end

local function fmtDefault(o)
    return function(v) return tostring(v) .. (o.Suffix or "") end
end
local function sliderStep(o)
    if o.Step and o.Step > 0 then return o.Step end
    if o.Decimals then return 10 ^ -o.Decimals end
    return 1
end
local function sliderQuant(o, v)
    local min, max, step = o.Min or 0, o.Max or 100, sliderStep(o)
    v = math.clamp(v, min, max)
    v = min + math.floor((v - min) / step + 0.5) * step
    return tonumber(string.format("%.4f", math.clamp(v, min, max)))
end
local function sliderMaxText(o)
    local fmt = o.Format or fmtDefault(o)
    local best = 0
    for _, v in ipairs({ o.Min or 0, o.Max or 100, sliderQuant(o, o.Default or o.Min or 0) }) do
        local ok, s = pcall(fmt, v)
        if ok then best = math.max(best, #tostring(s)) end
    end
    return best
end

local function sliderLayout(o)
    local boxW = math.max(30, math.floor(textW(string.rep("0", sliderMaxText(o)), 12) + 8))
    local barW = math.clamp(math.floor(INNER_W * 0.4), 92, 220)
    local stack = textW(o.Name) > (INNER_W - boxW - barW - 8)
    return stack, boxW, barW
end

local function stackedFor(kind, o)
    local name = o.Name
    if kind == "slider" then
        return (sliderLayout(o))
    elseif kind == "dropdown" or kind == "textbox" then
        return textW(name) > (INNER_W - 137)
    end
    return false
end

function Library.RowHeight(kind, o)
    if kind == "checkbox" then return 24
    elseif kind == "slider" then return stackedFor(kind, o) and 46 or 24
    elseif kind == "dropdown" or kind == "textbox" then return stackedFor(kind, o) and 40 or 20
    elseif kind == "color" then return 24
    elseif kind == "button" then return 30
    elseif kind == "label" then return 14
    elseif kind == "separator" then return 1 end
    return 16
end

function Library.GroupHeight(rows)
    local n, sum = 0, 0
    for _, r in ipairs(rows) do
        n += 1
        sum += Library.RowHeight(r[1], r[2])
    end
    local canvas = sum + math.max(n - 1, 0) * 10 + 20
    return 20 + 1 + canvas + 2
end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local Window = { Tabs = {}, CurrentTab = nil, Conns = {}, Popups = {}, Cols = {}, IsOpen = false }
    local function On(sig, fn)
        local c = sig:Connect(fn)
        Window.Conns[#Window.Conns + 1] = c
        return c
    end
    Window.On = On

    local W, H = 690, 500
    local colW, pageW, pageH
    local colCount, colGap = 2, 8
    local maxScale = 1
    do
        local cam = workspace.CurrentCamera
        if IS_TOUCH and cam then
            local vp = cam.ViewportSize
            maxScale = 1.15 -- mobile: cukup besar biar kebaca
            W = math.clamp(math.floor((vp.X - 16) / maxScale), 520, 1000)
            H = math.clamp(math.floor((vp.Y - 16) / maxScale), 290, 560)
        end
        pageW, pageH = W - 200, H - 96
        colCount = (tonumber(cfg.Columns) == 1) and 1 or 2
        colW = (colCount == 2) and math.floor((pageW - colGap) / 2) or pageW
        INNER_W = colW - 24
    end
    local gui = New("ScreenGui", {
        Name = cfg.GuiName or "NeverloseUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        IgnoreGuiInset = false,
        DisplayOrder = cfg.DisplayOrder or 0,
        Parent = GetParentGui(),
    })
    Window.Gui = gui

    for _, c in ipairs(Lighting:GetChildren()) do
        if c.Name == "RICKBlur" then c:Destroy() end
    end
    local blurSize = cfg.Blur or 12
    local blur = New("BlurEffect", { Size = 0, Name = "RICKBlur", Parent = Lighting })

    local main = New("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(W, H),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        Visible = cfg.Visible ~= false,
        Parent = gui,
    })
    Window.Main = main

    local fitScale = New("UIScale", { Parent = main })
    local scaleObjs = {}
    local function applyScale(s)
        fitScale.Scale = s
        for i = #scaleObjs, 1, -1 do
            local u = scaleObjs[i]
            if u.Parent then u.Scale = s else table.remove(scaleObjs, i) end
        end
    end
    local function fit()
        local vp = gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then return end
        applyScale(math.clamp(math.min((vp.X - 24) / W, (vp.Y - 24) / H, maxScale), 0.3, maxScale))
    end
    local function keepIn()
        local vp = gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then return end
        local hw, hh = W * fitScale.Scale / 2, H * fitScale.Scale / 2
        local pos = main.Position
        local cx = pos.X.Scale * vp.X + pos.X.Offset
        local cy = pos.Y.Scale * vp.Y + pos.Y.Offset
        local nx = (hw * 2 >= vp.X) and vp.X / 2 or math.clamp(cx, hw, vp.X - hw)
        local ny = (hh * 2 >= vp.Y) and vp.Y / 2 or math.clamp(cy, hh, vp.Y - hh)
        if math.abs(nx - cx) > 0.5 or math.abs(ny - cy) > 0.5 then
            main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + nx - cx, pos.Y.Scale, pos.Y.Offset + ny - cy)
        end
    end
    On(gui:GetPropertyChangedSignal("AbsoluteSize"), function() fit(); keepIn() end)
    On(main:GetPropertyChangedSignal("Position"), keepIn)
    fit()
    task.defer(function() fit(); keepIn() end)
    -- PC: lepas kursor mouse selama menu terbuka (first person / shift lock)
    local mouseModal = New("TextButton", {
        Name = "MouseUnlock", Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1,
        Text = "", Modal = true, Visible = false, Parent = gui,
    })
    function Window.BindScale(inst)
        local u = New("UIScale", { Scale = fitScale.Scale, Parent = inst })
        scaleObjs[#scaleObjs + 1] = u
        return u
    end
    function Window.GetScale() return fitScale.Scale end

    local function Panel(x, y, w, h, ox, oy, ew, eh, alpha)
        local clip = New("Frame", {
            Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
            BackgroundTransparency = 1, ClipsDescendants = true, BorderSizePixel = 0, Parent = main,
        })
        New("Frame", {
            Size = UDim2.fromOffset(w + ew, h + eh), Position = UDim2.fromOffset(ox, oy),
            BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = alpha, BorderSizePixel = 0, Parent = clip,
        }, { Corner(IS_TOUCH and 18 or 8) })
        return clip
    end

    local sidebar = Panel(0, 0, 170, H, 0, 0, 10, 0, 0.1)
    local topbar = Panel(170, 0, W - 170, 60, -10, 0, 10, 10, 0.05)
    New("Frame", { Size = UDim2.fromOffset(W - 170, 1), Position = UDim2.fromOffset(170, 60), BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = main })
    local contentBg = Panel(170, 61, W - 170, H - 61, -10, -10, 10, 10, 0)

    -- BUBBLE ANIMASI: gelembung kecil naik-turun di latar sidebar & konten.
    -- Pakai TweenService (jalan di engine, tanpa loop per-frame) jadi ringan di HP,
    -- dan otomatis di-pause saat menu ditutup.
    local bubbleTweens = {}
    local function makeBubbles(holder, w, h, count)
        local rng = Random.new()
        for _ = 1, count do
            local size = rng:NextInteger(8, 24)
            local x = rng:NextInteger(4, math.max(w - size - 4, 5))
            local baseY = rng:NextInteger(size, math.max(h - size, size + 1))
            local amp = rng:NextInteger(18, 46)
            local yTop = math.max(baseY - amp, 0)
            local yLow = math.min(baseY + amp, math.max(h - size, 0))
            local b = New("Frame", {
                Name = "Bubble",
                Size = UDim2.fromOffset(size, size),
                Position = UDim2.fromOffset(x, yLow),
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = rng:NextNumber(0.84, 0.93),
                BorderSizePixel = 0,
                Active = false,
                Parent = holder,
            }, {
                New("UICorner", { CornerRadius = UDim.new(1, 0) }),
                New("UIStroke", { Color = Theme.AccentSoft, Transparency = 0.75, Thickness = 1 }),
            })
            New("Frame", {
                Size = UDim2.fromScale(0.28, 0.28),
                Position = UDim2.fromScale(0.2, 0.2),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = 0.55,
                BorderSizePixel = 0,
                Active = false,
                Parent = b,
            }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
            local sway = rng:NextInteger(-10, 10)
            local tw = TweenService:Create(
                b,
                TweenInfo.new(rng:NextNumber(3.2, 6.5), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, rng:NextNumber(0, 2)),
                { Position = UDim2.fromOffset(math.clamp(x + sway, 0, math.max(w - size, 0)), yTop) }
            )
            bubbleTweens[#bubbleTweens + 1] = tw
            tw:Play()
        end
    end
    pcall(makeBubbles, sidebar, 170, H, IS_TOUCH and 4 or 6)
    pcall(makeBubbles, contentBg, W - 170, H - 61, IS_TOUCH and 6 or 10)
    do
        local function syncBubbles()
            local show = main.Visible and gui.Enabled
            for _, tw in ipairs(bubbleTweens) do
                pcall(function()
                    if show then tw:Play() else tw:Pause() end
                end)
            end
        end
        On(main:GetPropertyChangedSignal("Visible"), syncBubbles)
        On(gui:GetPropertyChangedSignal("Enabled"), syncBubbles)
        syncBubbles()
    end

    local title = cfg.Title or "NEVERLOSE"
    Label({ Text = title, Font = Theme.FontBold, TextSize = 26, TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(170, 30), Position = UDim2.fromOffset(15, 17), Parent = main })
    Label({ Text = title, Font = Theme.FontBold, TextSize = 26, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(170, 30), Position = UDim2.fromOffset(14, 17), Parent = main })

    New("Frame", { Size = UDim2.fromOffset(170, 1), Position = UDim2.fromOffset(0, H - 50),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = main })
    local av = New("ImageLabel", {
        Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(15, H - 40),
        BackgroundColor3 = Theme.FrameActive, Image = cfg.Avatar or Icons.avatar, Parent = main,
    }, { Corner(100) })
    if (cfg.Avatar or Icons.avatar) == "rbxassetid://0" then
        task.spawn(function()
            pcall(function()
                av.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
        end)
    end
    Label({ Text = cfg.User or LocalPlayer.Name, Size = UDim2.fromOffset(115, 14), Position = UDim2.fromOffset(50, H - 40), Parent = main })
    local till = Label({ Text = cfg.TillLabel or "Till:", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(25, 14), Position = UDim2.fromOffset(50, H - 25), Parent = main })
    till.Size = UDim2.fromOffset(till.TextBounds.X + 4, 14)
    Label({ Text = cfg.Till or "Lifetime", TextColor3 = Color3.fromRGB(235, 242, 255), Size = UDim2.fromOffset(90, 14),
        Position = UDim2.fromOffset(50 + till.Size.X.Offset + 2, H - 25), Parent = main })

    -- Sidebar dibuat bisa di-scroll: di layar sentuh kecil (H bisa sampai 290) daftar tab lebih tinggi dari area sidebar,
    -- sehingga tab terakhir (Configs) dulu terdorong keluar jendela.
    local tabList = New("ScrollingFrame", {
        Size = UDim2.fromOffset(150, H - 120), Position = UDim2.fromOffset(10, 70),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Parent = main,
    }, { New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local order = 0
    local function nextOrder() order += 1 return order end

    local saveBtn = New("TextButton", {
        Size = UDim2.fromOffset(100, 25), Position = UDim2.fromOffset(190, 20),
        BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = "", Parent = main,
    }, { Corner(4), Stroke() })
    local saveIcon = Icon(Icons.save, 12, Theme.TextDisabled, { Position = UDim2.fromOffset(24, 6), Parent = saveBtn })
    local saveTxt = Label({ Text = "Save", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(50, 25), Position = UDim2.fromOffset(42, 0), Parent = saveBtn })
    saveBtn.MouseEnter:Connect(function() Tween(saveBtn, .15, { BackgroundColor3 = Theme.ButtonHovered }); saveTxt.TextColor3 = Theme.Text; saveIcon.ImageColor3 = Theme.Text end)
    saveBtn.MouseLeave:Connect(function() Tween(saveBtn, .15, { BackgroundColor3 = Theme.Button }); saveTxt.TextColor3 = Theme.TextDisabled; saveIcon.ImageColor3 = Theme.TextDisabled end)
    saveBtn.MouseButton1Down:Connect(function() Tween(saveBtn, .1, { BackgroundColor3 = Theme.ButtonActive }) end)
    saveBtn.MouseButton1Up:Connect(function() Tween(saveBtn, .1, { BackgroundColor3 = Theme.ButtonHovered }) end)
    saveBtn.Visible = false -- auto save replaces it

    Window.Counter = Label({ Text = "", TextColor3 = Theme.TextDisabled, TextXAlignment = Enum.TextXAlignment.Right,
        Size = UDim2.fromOffset(105, 16), Position = UDim2.fromOffset(W - 145, 24), Parent = main })
    local closeBtn = New("TextButton", {
        Name = "CloseX", ZIndex = 50, Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -40, 0, 15),
        BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = "X", Font = Theme.FontBold,
        TextSize = 15, TextColor3 = Color3.fromRGB(255, 255, 255), Parent = main,
    }, { Corner(4), Stroke() })
    closeBtn.MouseEnter:Connect(function() Tween(closeBtn, .15, { BackgroundColor3 = Theme.ButtonHovered }); closeBtn.TextColor3 = Theme.Text end)
    closeBtn.MouseLeave:Connect(function() Tween(closeBtn, .15, { BackgroundColor3 = Theme.Button }); closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255) end)
    closeBtn.MouseButton1Click:Connect(function() Fire(cfg.OnClose) end)

    local subHolder = New("Frame", { Size = UDim2.fromOffset(240, 25), Position = UDim2.fromOffset(300, 20), BackgroundTransparency = 1, Parent = main })

    local pageHolder = New("Frame", {
        Size = UDim2.fromOffset(pageW, pageH), Position = UDim2.fromOffset(185, 81),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = main,
    })
    local fade = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = pageHolder })

    local function animatePage()
        pageHolder.Position = UDim2.fromOffset(185, 81)
        Tween(pageHolder, 0.3, { Position = UDim2.fromOffset(185, 76) })
    end
    Window.Animate = animatePage

    do
        local dragging, dragStart, startPos, dragInput
        local dragArea = New("Frame", { Size = UDim2.fromOffset(170, 60), BackgroundTransparency = 1, Parent = main })
        local function begin(input)
            if dragging then return end -- jari ke-2 diabaikan, biar gak teleport
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos, dragInput = true, input.Position, main.Position, input
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End and dragInput == input then
                        dragging, dragInput = false, nil
                    end
                end)
            end
        end
        dragArea.InputBegan:Connect(begin)
        topbar.InputBegan:Connect(begin)
        On(UserInputService.InputChanged, function(input)
            if not dragging then return end
            local ok
            if dragInput.UserInputType == Enum.UserInputType.Touch then
                ok = (input == dragInput) -- hanya jari yang megang topbar
            else
                ok = (input.UserInputType == Enum.UserInputType.MouseMovement)
            end
            if ok then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
    end

    local openTween, openTarget
    function Window.CloseAll()
        for o in pairs(Window.Popups) do pcall(o.Close, o) end
    end
    function Window:SetOpen(open)
        open = open and true or false
        if open == Window.IsOpen then return end
        Window.IsOpen = open
        mouseModal.Visible = open
        if openTween then
            openTween:Cancel()
            openTween = nil
            if openTarget then main.Position = openTarget end
        end
        if open then
            openTarget = main.Position
            main.Position = openTarget + UDim2.fromOffset(0, 16)
            main.Visible = true
            local tw = Tween(main, 0.25, { Position = openTarget })
            openTween = tw
            tw.Completed:Connect(function() if openTween == tw then openTween = nil end end)
        else
            Window.CloseAll()
            main.Visible = false
        end
        Tween(blur, 0.3, { Size = (open and gui.Enabled) and blurSize or 0 })
    end
    if cfg.ToggleKey then
        On(UserInputService.InputBegan, function(input, gp)
            if not gp and input.KeyCode == cfg.ToggleKey then Window:SetOpen(not Window.IsOpen) end
        end)
    end
    On(gui:GetPropertyChangedSignal("Enabled"), function()
        Tween(blur, 0.2, { Size = (gui.Enabled and Window.IsOpen) and blurSize or 0 })
    end)
    gui.Destroying:Connect(function()
        for _, c in ipairs(Window.Conns) do pcall(function() c:Disconnect() end) end
        pcall(function() blur:Destroy() end)
    end)

    function Window.LockScroll(b)
        for _, c in ipairs(Window.Cols) do c.ScrollingEnabled = not b end
    end

    function Window:AddCategory(name)
        if order > 0 then
            New("Frame", { Size = UDim2.fromOffset(150, 8), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = tabList })
        end
        local t = Label({ Text = name, TextTransparency = 0.5, Size = UDim2.fromOffset(150, 16),
            LayoutOrder = nextOrder(), Parent = tabList })
        New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = t })
    end

    function Window:AddTab(name, icon)
        local Tab = { Subtabs = {}, Current = nil }

        local btn = New("TextButton", {
            Size = UDim2.fromOffset(150, 30), BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1,
            AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(), Parent = tabList,
        }, { Corner(5) })
        Icon(icon or "", 14, Theme.Accent, { Position = UDim2.fromOffset(10, 8), Parent = btn })
        Label({ Text = name, Size = UDim2.fromOffset(110, 30), Position = UDim2.fromOffset(35, 0), Parent = btn })

        local subBar = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, Visible = false, Parent = subHolder,
        }, { Corner(4), Stroke(), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }) })

        Tab.Button, Tab.SubBar = btn, subBar

        local function layoutSubs()
            local n = #Tab.Subtabs
            subBar.Visible = n > 0 and Window.CurrentTab == Tab
            for _, s in ipairs(Tab.Subtabs) do s.Button.Size = UDim2.new(1 / math.max(n, 1), 0, 1, 0) end
        end

        function Tab:Select()
            if Window.CurrentTab == Tab then return end
            Window.CloseAll()
            for _, t in ipairs(Window.Tabs) do
                Tween(t.Button, .3, { BackgroundTransparency = 1 })
                t.SubBar.Visible = false
                for _, s in ipairs(t.Subtabs) do s.Page.Visible = false end
            end
            Window.CurrentTab = Tab
            Tween(btn, .3, { BackgroundTransparency = 0.5 })
            pcall(function()
                local top = btn.AbsolutePosition.Y - tabList.AbsolutePosition.Y + tabList.CanvasPosition.Y
                local view = tabList.AbsoluteSize.Y
                if top < tabList.CanvasPosition.Y then
                    tabList.CanvasPosition = Vector2.new(0, math.max(0, top - 4))
                elseif top + btn.AbsoluteSize.Y > tabList.CanvasPosition.Y + view then
                    tabList.CanvasPosition = Vector2.new(0, top + btn.AbsoluteSize.Y - view + 4)
                end
            end)
            layoutSubs()
            if Tab.Current then Tab.Current.Page.Visible = true elseif Tab.Subtabs[1] then Tab.Subtabs[1]:Select() end
            animatePage()
        end
        btn.MouseButton1Click:Connect(function() Tab:Select() end)

        function Tab:AddSubtab(sname)
            local Sub = { Order = { Left = 0, Right = 0 } }
            local sb = New("TextButton", {
                BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1, AutoButtonColor = false,
                Text = sname, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled,
                LayoutOrder = #Tab.Subtabs + 1, Parent = subBar,
            }, { Corner(4) })

            local page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = fade })
            local function column(x)
                local col = New("ScrollingFrame", {
                    Size = UDim2.fromOffset(colW, pageH), Position = UDim2.fromOffset(x, 0),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
                    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = page,
                }, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
                Window.Cols[#Window.Cols + 1] = col
                return col
            end
            Sub.Left = column(0)
            Sub.Right = (colCount == 2) and column(colW + colGap) or Sub.Left
            Sub.Button, Sub.Page = sb, page

            function Sub:Select()
                Window.CloseAll()
                for _, s in ipairs(Tab.Subtabs) do
                    s.Page.Visible = false
                    Tween(s.Button, .3, { BackgroundTransparency = 1 })
                    s.Button.TextColor3 = Theme.TextDisabled
                end
                Tab.Current = Sub
                page.Visible = true
                Tween(sb, .3, { BackgroundTransparency = 0.2 })
                sb.TextColor3 = Theme.Text
                animatePage()
            end
            sb.MouseButton1Click:Connect(function() Sub:Select() end)

            function Sub:AddGroup(gname, gicon, side, height, opts)
                opts = opts or {}
                local sideKey = (colCount == 2 and side == "Right") and "Right" or "Left"
                local col = Sub[sideKey]
                local G = {}
                local conns, extras = {}, {}
                local function GOn(sig, fn)
                    local c = sig:Connect(fn)
                    conns[#conns + 1] = c
                    return c
                end
                Sub.Order[sideKey] += 1
                local holder, list
                if opts.card then
                    local cardStroke = Stroke()
                    holder = New("Frame", {
                        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundColor3 = Theme.GroupBoxBg, BorderSizePixel = 0, ClipsDescendants = true,
                        LayoutOrder = Sub.Order[sideKey], Parent = col,
                    }, { Corner(10), cardStroke, New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
                    local header = New("TextButton", {
                        Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, AutoButtonColor = false,
                        Text = "", LayoutOrder = 0, Parent = holder,
                    })
                    local tx = 14
                    if gicon then
                        Icon(gicon, 14, Theme.Accent, { Position = UDim2.fromOffset(12, 16), Parent = header })
                        tx = 34
                    end
                    local reserve = (opts.toggle and 100 or 50)
                    Label({ Text = gname, Fit = true, Font = Theme.FontBold, TextSize = 14,
                        Size = UDim2.new(1, -(tx + reserve), 1, 0), Position = UDim2.fromOffset(tx, 0), Parent = header })
                    local arrow
                    if not opts.empty then
                        arrow = New("TextLabel", {
                            AnchorPoint = Vector2.new(1, 0.5),
                            Position = UDim2.new(1, opts.toggle and -62 or -14, 0.5, 0), Size = UDim2.fromOffset(26, 26),
                            BackgroundTransparency = 1, Text = "▼", Font = Enum.Font.GothamBold, TextSize = 14,
                            TextColor3 = Color3.fromRGB(235, 242, 255), Parent = header,
                        })
                    end
                    if opts.toggle then
                        local state = false
                        local sw = New("TextButton", {
                            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
                            Size = UDim2.fromOffset(40, 22), BackgroundColor3 = Theme.FrameInactive,
                            AutoButtonColor = false, Text = "", Parent = header,
                        }, { Corner(11), Stroke() })
                        local knob = New("Frame", {
                            Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.new(0, 11, 0.5, 0), BackgroundColor3 = Theme.TextDisabled, Parent = sw,
                        }, { Corner(8) })
                        local ht = {}
                        function ht:Set(v, silent)
                            state = v and true or false
                            Tween(sw, .2, { BackgroundColor3 = state and Theme.AccentDim or Theme.FrameInactive })
                            Tween(knob, .2, { Position = UDim2.new(0, state and 29 or 11, 0.5, 0), BackgroundColor3 = state and Theme.Text or Theme.TextDisabled })
                            Tween(cardStroke, .25, { Color = state and Theme.Accent or Theme.Border, Transparency = state and 0.45 or Theme.BorderTransparency })
                            if not silent then Fire(opts.toggle.Callback, state) end
                        end
                        function ht:Get() return state end
                        sw.MouseButton1Click:Connect(function() ht:Set(not state) end)
                        G.Toggle = ht
                    end
                    local body = New("Frame", {
                        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1, Visible = false, LayoutOrder = 1, Parent = holder,
                    }, {
                        New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
                            PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 14) }),
                        New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
                    })
                    list = body
                    local isOpen = false
                    function G:SetOpen(b)
                        if opts.empty then return end
                        isOpen = b and true or false
                        body.Visible = isOpen
                        if arrow then Tween(arrow, .2, { Rotation = isOpen and 180 or 0 }) end
                        if not isOpen then Window.CloseAll() end
                    end
                    function G:IsOpen() return isOpen end
                    header.MouseButton1Click:Connect(function() G:SetOpen(not isOpen) end)
                    if opts.open then G:SetOpen(true) end
                else
                    holder = New("Frame", {
                        Size = UDim2.fromOffset(colW, height or pageH), BackgroundTransparency = 1,
                        LayoutOrder = Sub.Order[sideKey], Parent = col,
                    })
                    local tx = 12
                    if gicon then
                        Icon(gicon, 12, Theme.Text, { Position = UDim2.fromOffset(12, 2), ImageTransparency = 0.5, Parent = holder })
                        tx = 28
                    end
                    Label({ Text = gname, TextTransparency = 0.5, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(tx, 0), Parent = holder })
                    local box = New("Frame", {
                        Size = UDim2.new(1, 0, 1, -20), Position = UDim2.fromOffset(0, 20),
                        BackgroundColor3 = Theme.GroupBoxBg, BorderSizePixel = 0, Parent = holder,
                    }, { Corner(6), Stroke() })
                    list = New("ScrollingFrame", {
                        Size = UDim2.new(1, -24, 1, -1), Position = UDim2.fromOffset(12, 1),
                        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingEnabled = false,
                        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = box,
                    }, {
                        New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
                        New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
                    })
                end
                local n = 0
                local function row(h)
                    n += 1
                    return New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = n, Parent = list })
                end
                local function flag(f, v) if f then Library.Flags[f] = v end end
                local function isPress(i)
                    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
                end
                local function isMove(i)
                    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
                end

                function G:Destroy()
                    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
                    table.clear(conns)
                    for _, o in ipairs(extras) do
                        Window.Popups[o] = nil
                        if o.Inst then pcall(function() o.Inst:Destroy() end) end
                    end
                    table.clear(extras)
                    pcall(function() holder:Destroy() end)
                end

                function G:AddCheckbox(o)
                    o = type(o) == "string" and { Name = o } or o
                    local state = o.Default or false
                    local r = row(24)
                    local tap = New("TextButton", {
                        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = r,
                    })
                    local lbl = Label({ Text = o.Name, Fit = true, Size = UDim2.new(1, -48, 1, 0), TextColor3 = state and Theme.Text or Theme.TextDisabled, Parent = r })
                    local swStroke = Stroke()
                    local sw = New("TextButton", {
                        Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                        BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(10), swStroke })
                    local knob = New("Frame", {
                        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0, 10, 0.5, 0), BackgroundColor3 = Theme.TextDisabled, Parent = sw,
                    }, { Corner(7) })
                    local function paint(animate)
                        local bg = state and Theme.AccentDim or Theme.FrameInactive
                        local pos = UDim2.new(0, state and 28 or 10, 0.5, 0)
                        local kc = state and Theme.Text or Theme.TextDisabled
                        local sc = state and Theme.Accent or Theme.Border
                        local st = state and 0.45 or Theme.BorderTransparency
                        lbl.TextColor3 = state and Theme.Text or Theme.TextDisabled
                        if animate then
                            Tween(sw, .2, { BackgroundColor3 = bg })
                            Tween(knob, .2, { Position = pos, BackgroundColor3 = kc })
                            Tween(swStroke, .2, { Color = sc, Transparency = st })
                        else
                            sw.BackgroundColor3 = bg
                            knob.Position = pos
                            knob.BackgroundColor3 = kc
                            swStroke.Color = sc
                            swStroke.Transparency = st
                        end
                    end
                    local obj = {}
                    function obj:Set(v, silent)
                        state = v and true or false
                        paint(true)
                        flag(o.Flag, state)
                        if not silent then Fire(o.Callback, state) end
                    end
                    function obj:Get() return state end
                    sw.MouseButton1Click:Connect(function() obj:Set(not state) end)
                    tap.MouseButton1Click:Connect(function() obj:Set(not state) end)
                    paint(false)
                    flag(o.Flag, state)
                    return obj
                end

                function G:AddSlider(o)
                    local min, max = o.Min or 0, o.Max or 100
                    local fmt = o.Format or fmtDefault(o)
                    local val = sliderQuant(o, o.Default or min)
                    local stack, boxW, barW0 = sliderLayout(o)
                    local r = row(Library.RowHeight("slider", o))
                    Label({ Text = o.Name, Fit = true, TextColor3 = Theme.TextDisabled,
                        Size = stack and UDim2.new(1, -(boxW + 6), 0, 18) or UDim2.new(1, -(boxW + 4 + barW0 + 4), 1, 0), Parent = r })
                    local barW = stack and INNER_W or barW0
                    local hit = New("TextButton", {
                        Size = UDim2.fromOffset(barW, 24),
                        Position = stack and UDim2.fromOffset(0, 22) or UDim2.new(1, -(boxW + 4 + barW), 0, 0),
                        BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = r,
                    })
                    local bar = New("Frame", {
                        Size = UDim2.new(1, -18, 0, 6), Position = UDim2.new(0, 9, 0.5, -3),
                        BackgroundColor3 = Theme.FrameInactive, BorderSizePixel = 0, Parent = hit,
                    }, { Corner(3), Stroke(Theme.Border, 0.9) })
                    local fill = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = bar }, {
                        Corner(3),
                        New("UIGradient", { Color = ColorSequence.new(Theme.AccentDim:Lerp(Theme.Accent, 0.5), Theme.AccentSoft) }),
                    })
                    local grabStroke = New("UIStroke", { Color = Theme.Accent, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
                    local grab = New("Frame", {
                        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
                        BackgroundColor3 = Theme.Text, ZIndex = 2, Parent = bar,
                    }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), grabStroke })
                    local vbox = New("Frame", {
                        Size = UDim2.fromOffset(boxW, 20), AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, 0, 0, stack and 0 or 2),
                        BackgroundColor3 = Theme.FrameInactive, Parent = r,
                    }, { Corner(5), Stroke() })
                    local vt = New("TextBox", {
                        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ClearTextOnFocus = false,
                        Font = Theme.Font, TextSize = 12, TextColor3 = Color3.fromRGB(240, 245, 255),
                        TextXAlignment = Enum.TextXAlignment.Center, ClipsDescendants = true, Parent = vbox,
                    })
                    local sliding = false
                    local obj = {}
                    function obj:Set(v, silent)
                        v = sliderQuant(o, tonumber(v) or min)
                        local changed = (v ~= val)
                        val = v
                        local p = (max > min) and ((v - min) / (max - min)) or 0
                        local t = silent and 0 or (sliding and .05 or .12)
                        Tween(fill, t, { Size = UDim2.new(p, 0, 1, 0) })
                        Tween(grab, t, { Position = UDim2.new(p, 0, 0.5, 0) })
                        local ok, s = pcall(fmt, v)
                        vt.Text = ok and tostring(s) or tostring(v)
                        flag(o.Flag, v)
                        if changed and not silent then Fire(o.Callback, v) end
                    end
                    function obj:Get() return val end
                    local function press(on)
                        local d = on and 18 or 14
                        Tween(grab, .12, { Size = UDim2.fromOffset(d, d) })
                        Tween(grabStroke, .12, { Thickness = on and 3 or 2 })
                    end
                    local function update(x)
                        local w = bar.AbsoluteSize.X
                        if w <= 0 then return end
                        obj:Set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1))
                    end
                    hit.InputBegan:Connect(function(i)
                        if isPress(i) then sliding = true; press(true); Window.LockScroll(true); update(i.Position.X) end
                    end)
                    GOn(UserInputService.InputEnded, function(i)
                        if sliding and isPress(i) then sliding = false; press(false); Window.LockScroll(false) end
                    end)
                    GOn(UserInputService.InputChanged, function(i)
                        if sliding and isMove(i) then update(i.Position.X) end
                    end)
                    vt.FocusLost:Connect(function()
                        local m = tostring(vt.Text):match("%-?%d+%.?%d*")
                        local n = m and tonumber(m)
                        if n then obj:Set(n) else obj:Set(val, true) end
                    end)
                    obj:Set(val, true)
                    return obj
                end

                function G:AddDropdown(o)
                    local items = o.Items or {}
                    local sel, selIdx = o.Default, o.DefaultIndex
                    if sel == nil then sel, selIdx = items[1], 1 end
                    if selIdx == nil then selIdx = table.find(items, sel) end
                    local stack = stackedFor("dropdown", o)
                    local r = row(Library.RowHeight("dropdown", o))
                    r.ZIndex = 5
                    Label({ Text = o.Name, Fit = true, TextColor3 = Theme.TextDisabled,
                        Size = stack and UDim2.new(1, 0, 0, 17) or UDim2.new(1, -135, 1, 0), Parent = r })
                    local bw = stack and INNER_W or 130
                    local box2 = New("TextButton", {
                        Size = UDim2.fromOffset(bw, 20), Position = stack and UDim2.fromOffset(0, 20) or UDim2.new(1, -130, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(3), Stroke() })
                    local pv = Label({ Text = tostring(sel or ""), TextColor3 = Theme.TextDisabled, ClipsDescendants = true,
                        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = box2 })
                    Label({ Text = "v", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center,
                        Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -17, 0, 0), Parent = box2 })

                    local popup = New("ScrollingFrame", {
                        Visible = false, ZIndex = 50, Size = UDim2.fromOffset(bw, 0),
                        BackgroundColor3 = Theme.FrameInactive, BackgroundTransparency = 0.1, BorderSizePixel = 0,
                        ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Accent,
                        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = gui,
                    }, { Corner(3), Stroke(), New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
                    Window.BindScale(popup)
                    local obj, open = { Inst = popup }, false
                    extras[#extras + 1] = obj
                    Window.Popups[obj] = true
                    local function build()
                        for _, c in ipairs(popup:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                        for i, it in ipairs(items) do
                            local on = (i == selIdx)
                            local b = New("TextButton", {
                                Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Theme.FrameActive,
                                BackgroundTransparency = on and 0.3 or 1, AutoButtonColor = false, ZIndex = 51,
                                Text = "  " .. tostring(it), Font = Theme.Font, TextSize = Theme.TextSize,
                                TextColor3 = on and Theme.Text or Theme.TextDisabled,
                                TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, Parent = popup,
                            })
                            b.MouseEnter:Connect(function() if i ~= selIdx then b.TextColor3 = Theme.Text end end)
                            b.MouseLeave:Connect(function() if i ~= selIdx then b.TextColor3 = Theme.TextDisabled end end)
                            b.MouseButton1Click:Connect(function() obj:Set(it, false, i); obj:Close() end)
                        end
                    end
                    function obj:Close()
                        if not open then return end
                        open = false
                        local tw = Tween(popup, .15, { Size = UDim2.fromOffset(bw, 0) })
                        tw.Completed:Connect(function() if not open then popup.Visible = false end end)
                    end
                    function obj:Open()
                        Window.CloseAll()
                        open = true
                        build()
                        local s = Window.GetScale()
                        local ap, as = box2.AbsolutePosition, box2.AbsoluteSize
                        local h = math.min(#items, 8) * 20
                        local vp = gui.AbsoluteSize
                        local y = ap.Y + as.Y + 2
                        if y + h * s > vp.Y - 4 then y = math.max(4, ap.Y - h * s - 2) end
                        local x = math.clamp(ap.X, 4, math.max(4, vp.X - bw * s - 4))
                        popup.Size = UDim2.fromOffset(bw, 0)
                        popup.Position = UDim2.fromOffset(x, y)
                        popup.Visible = true
                        Tween(popup, .2, { Size = UDim2.fromOffset(bw, h) })
                    end
                    function obj:Set(v, silent, idx)
                        sel = v
                        selIdx = idx or table.find(items, v)
                        pv.Text = tostring(v)
                        flag(o.Flag, v)
                        if not silent then Fire(o.Callback, v, selIdx) end
                    end
                    function obj:Refresh(newItems) items = newItems; if open then build() end end
                    function obj:Get() return sel, selIdx end
                    box2.MouseEnter:Connect(function() Tween(box2, .2, { BackgroundColor3 = Theme.FrameInactive:Lerp(Theme.FrameActive, .5) }) end)
                    box2.MouseLeave:Connect(function() Tween(box2, .2, { BackgroundColor3 = Theme.FrameInactive }) end)
                    box2.MouseButton1Click:Connect(function() if open then obj:Close() else obj:Open() end end)
                    GOn(UserInputService.InputBegan, function(i)
                        if open and isPress(i) then
                            local m, p, s2 = i.Position, popup.AbsolutePosition, popup.AbsoluteSize
                            local b, bs = box2.AbsolutePosition, box2.AbsoluteSize
                            local inPop = m.X >= p.X and m.X <= p.X + s2.X and m.Y >= p.Y and m.Y <= p.Y + s2.Y
                            local inBox = m.X >= b.X and m.X <= b.X + bs.X and m.Y >= b.Y and m.Y <= b.Y + bs.Y
                            if not inPop and not inBox then obj:Close() end
                        end
                    end)
                    flag(o.Flag, sel)
                    return obj
                end
                G.AddCombo = G.AddDropdown

                function G:AddTextbox(o)
                    local stack = stackedFor("textbox", o)
                    local r = row(Library.RowHeight("textbox", o))
                    Label({ Text = o.Name, Fit = true, TextColor3 = Theme.TextDisabled,
                        Size = stack and UDim2.new(1, 0, 0, 17) or UDim2.new(1, -135, 1, 0), Parent = r })
                    local frame = New("Frame", {
                        Size = UDim2.fromOffset(stack and INNER_W or 130, 20),
                        Position = stack and UDim2.fromOffset(0, 20) or UDim2.new(1, -130, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, Parent = r,
                    }, { Corner(3), Stroke() })
                    local tb = New("TextBox", {
                        Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1,
                        Text = o.Default or "", PlaceholderText = o.Placeholder or "", ClearTextOnFocus = false,
                        Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.Text,
                        PlaceholderColor3 = Theme.TextDisabled, TextXAlignment = Enum.TextXAlignment.Left,
                        ClipsDescendants = true, Parent = frame,
                    })
                    local mid = Theme.FrameInactive:Lerp(Theme.FrameActive, .5)
                    frame.MouseEnter:Connect(function() if not tb:IsFocused() then Tween(frame, .2, { BackgroundColor3 = Theme.FrameInactive:Lerp(Theme.FrameActive, .25) }) end end)
                    frame.MouseLeave:Connect(function() if not tb:IsFocused() then Tween(frame, .2, { BackgroundColor3 = Theme.FrameInactive }) end end)
                    tb.Focused:Connect(function() Tween(frame, .2, { BackgroundColor3 = mid }) end)
                    tb.FocusLost:Connect(function(enter)
                        Tween(frame, .2, { BackgroundColor3 = Theme.FrameInactive })
                        flag(o.Flag, tb.Text)
                        Fire(o.Callback, tb.Text, enter)
                    end)
                    flag(o.Flag, tb.Text)
                    return { Set = function(_, v) tb.Text = v; flag(o.Flag, v) end, Get = function() return tb.Text end }
                end
                G.AddInput = G.AddTextbox

                function G:AddColorPicker(o)
                    local h, s, v = (o.Default or Color3.new(1, 1, 1)):ToHSV()
                    local alpha = o.Alpha or 1
                    local noAlpha = o.NoAlpha == true
                    local POPW, SVH = 204, 140
                    local SVW = POPW - 16
                    local yHue = 8 + SVH + 8
                    local yAlpha = yHue + 12 + 8
                    local yPre = noAlpha and yAlpha or (yAlpha + 12 + 8)
                    local yHex = yPre + 22 + 8
                    local POPH = yHex + 24 + 8
                    local showHex = INNER_W >= 170
                    local function hexOf(c)
                        return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
                    end
                    local r = row(24)
                    Label({ Text = o.Name, Fit = true, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, showHex and -100 or -38, 1, 0), Parent = r })
                    local hexLbl
                    if showHex then
                        hexLbl = Label({ Text = "", TextSize = 11, TextColor3 = Theme.TextDisabled, TextXAlignment = Enum.TextXAlignment.Right,
                            AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(58, 16), Position = UDim2.new(1, -36, 0.5, 0), Parent = r })
                    end
                    local prev = New("TextButton", {
                        Size = UDim2.fromOffset(28, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                        BackgroundColor3 = Color3.fromHSV(h, s, v), AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(6), Stroke(Color3.new(1, 1, 1), 0.7) })

                    local pop = New("Frame", {
                        Visible = false, ZIndex = 60, Size = UDim2.fromOffset(POPW, POPH),
                        BackgroundColor3 = Theme.FrameInactive, Parent = gui,
                    }, { Corner(8), Stroke(Theme.Accent, 0.55) })
                    Window.BindScale(pop)
                    local sv = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(SVW, SVH), Position = UDim2.fromOffset(8, 8),
                        BackgroundColor3 = Color3.fromHSV(h, 1, 1), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(6) })
                    New("Frame", { ZIndex = 62, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv }, {
                        Corner(6), New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
                    New("Frame", { ZIndex = 63, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv }, {
                        Corner(6), New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
                    local svKnob = New("Frame", { ZIndex = 64, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(.5, .5),
                        BackgroundTransparency = 1, Parent = sv }, { Corner(7),
                        New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })

                    local hue = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(SVW, 12), Position = UDim2.fromOffset(8, yHue),
                        BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(6), New("UIGradient", { Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)), ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)), ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)) }) }) })
                    local hueKnob = New("Frame", { ZIndex = 62, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.new(h, 0, .5, 0), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = hue }, { Corner(7),
                        New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })

                    local abar, aKnob
                    if not noAlpha then
                        abar = New("ImageButton", {
                            ZIndex = 61, Size = UDim2.fromOffset(SVW, 12), Position = UDim2.fromOffset(8, yAlpha),
                            BackgroundColor3 = Color3.fromHSV(h, s, v), AutoButtonColor = false, Image = "", Parent = pop,
                        }, { Corner(6), New("UIGradient", { Transparency = NumberSequence.new(1, 0) }) })
                        aKnob = New("Frame", { ZIndex = 62, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(.5, .5),
                            Position = UDim2.new(alpha, 0, .5, 0), BackgroundColor3 = Color3.fromHSV(h, s, v), Parent = abar }, { Corner(7),
                            New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
                    end

                    local hexFrame = New("Frame", {
                        ZIndex = 61, Size = UDim2.fromOffset(SVW, 24), Position = UDim2.fromOffset(8, yHex),
                        BackgroundColor3 = Theme.Button, Parent = pop,
                    }, { Corner(6), Stroke() })
                    local hexBox = New("TextBox", {
                        ZIndex = 62, Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
                        Text = "", PlaceholderText = "#RRGGBB", ClearTextOnFocus = false, Font = Theme.Font, TextSize = 12,
                        TextColor3 = Theme.Text, PlaceholderColor3 = Theme.TextDisabled,
                        TextXAlignment = Enum.TextXAlignment.Center, Parent = hexFrame,
                    })

                    local obj = { Inst = pop }
                    extras[#extras + 1] = obj
                    Window.Popups[obj] = true
                    local function refresh(silent)
                        local c = Color3.fromHSV(h, s, v)
                        prev.BackgroundColor3 = c
                        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        svKnob.Position = UDim2.fromScale(s, 1 - v)
                        hueKnob.Position = UDim2.new(h, 0, .5, 0); hueKnob.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        if abar then abar.BackgroundColor3 = c; aKnob.Position = UDim2.new(alpha, 0, .5, 0); aKnob.BackgroundColor3 = c end
                        local hx = hexOf(c)
                        hexBox.Text = hx
                        if hexLbl then hexLbl.Text = hx end
                        flag(o.Flag, c)
                        if not silent then Fire(o.Callback, c, alpha) end
                    end
                    function obj:Set(c, a, silent)
                        local nh, ns, nv = c:ToHSV()
                        if ns >= 0.03 and nv >= 0.15 then h = nh end
                        s, v = ns, nv
                        alpha = a or alpha
                        refresh(silent)
                    end
                    function obj:Get() return Color3.fromHSV(h, s, v), alpha end
                    function obj:Close() pop.Visible = false end

                    local presets = {
                        Color3.fromRGB(255, 59, 48), Color3.fromRGB(255, 149, 0), Color3.fromRGB(255, 214, 10), Color3.fromRGB(52, 199, 89),
                        Color3.fromRGB(50, 200, 230), Color3.fromRGB(10, 132, 255), Color3.fromRGB(175, 82, 222), Color3.fromRGB(255, 255, 255),
                    }
                    for i, pc in ipairs(presets) do
                        local chip = New("TextButton", {
                            ZIndex = 61, Size = UDim2.fromOffset(20, 22), Position = UDim2.fromOffset(8 + (i - 1) * 24, yPre),
                            BackgroundColor3 = pc, AutoButtonColor = false, Text = "", Parent = pop,
                        }, { Corner(6), Stroke(Color3.new(1, 1, 1), 0.8) })
                        chip.MouseButton1Click:Connect(function() obj:Set(pc, nil, false) end)
                    end
                    hexBox.FocusLost:Connect(function()
                        local t = tostring(hexBox.Text):gsub("%s", ""):gsub("^#", "")
                        if t:match("^%x%x%x%x%x%x$") then
                            obj:Set(Color3.fromRGB(tonumber(t:sub(1, 2), 16), tonumber(t:sub(3, 4), 16), tonumber(t:sub(5, 6), 16)), nil, false)
                        else
                            refresh(true)
                        end
                    end)

                    local mode
                    local function drag(pos)
                        if mode == "sv" then
                            s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
                            v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
                        elseif mode == "h" then
                            h = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
                        elseif mode == "a" and abar then
                            alpha = math.clamp((pos.X - abar.AbsolutePosition.X) / abar.AbsoluteSize.X, 0, 1)
                        end
                        refresh(false)
                    end
                    local targets = { [sv] = "sv", [hue] = "h" }
                    if abar then targets[abar] = "a" end
                    for el, m in pairs(targets) do
                        el.InputBegan:Connect(function(i)
                            if isPress(i) then mode = m; Window.LockScroll(true); drag(i.Position) end
                        end)
                    end
                    GOn(UserInputService.InputChanged, function(i)
                        if mode and isMove(i) then drag(i.Position) end
                    end)
                    GOn(UserInputService.InputEnded, function(i)
                        if mode and isPress(i) then mode = nil; Window.LockScroll(false) end
                    end)
                    prev.MouseButton1Click:Connect(function()
                        if pop.Visible then pop.Visible = false return end
                        Window.CloseAll()
                        local s2 = Window.GetScale()
                        local ap = prev.AbsolutePosition
                        local vp = gui.AbsoluteSize
                        local ph = POPH * s2
                        local x = math.clamp(ap.X + 34 * s2, 4, math.max(4, vp.X - POPW * s2 - 4))
                        if ap.X + 34 * s2 + POPW * s2 > vp.X - 4 then x = math.max(4, ap.X - POPW * s2 - 8) end
                        local y = math.clamp(ap.Y, 4, math.max(4, vp.Y - ph - 4))
                        pop.Position = UDim2.fromOffset(x, y)
                        pop.Visible = true
                    end)
                    GOn(UserInputService.InputBegan, function(i)
                        if pop.Visible and isPress(i) then
                            local m, p, sz = i.Position, pop.AbsolutePosition, pop.AbsoluteSize
                            local b, bs = prev.AbsolutePosition, prev.AbsoluteSize
                            local inPop = m.X >= p.X and m.X <= p.X + sz.X and m.Y >= p.Y and m.Y <= p.Y + sz.Y
                            local inPrev = m.X >= b.X and m.X <= b.X + bs.X and m.Y >= b.Y and m.Y <= b.Y + bs.Y
                            if not inPop and not inPrev then pop.Visible = false end
                        end
                    end)
                    refresh(true)
                    return obj
                end

                function G:AddButton(o)
                    o = type(o) == "string" and { Name = o } or o
                    local r = row(30)
                    local bs = Stroke()
                    local b = New("TextButton", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, AutoButtonColor = false,
                        Text = o.Name, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled,
                        TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
                    }, { Corner(6), bs })
                    local over = false
                    b.MouseEnter:Connect(function()
                        over = true
                        Tween(b, .15, { BackgroundColor3 = Theme.ButtonHovered, TextColor3 = Theme.Text })
                        Tween(bs, .15, { Color = Theme.Accent, Transparency = .45 })
                    end)
                    b.MouseLeave:Connect(function()
                        over = false
                        Tween(b, .15, { BackgroundColor3 = Theme.Button, TextColor3 = Theme.TextDisabled })
                        Tween(bs, .15, { Color = Theme.Border, Transparency = Theme.BorderTransparency })
                    end)
                    b.MouseButton1Down:Connect(function() Tween(b, .08, { BackgroundColor3 = Theme.AccentDim, TextColor3 = Theme.Text }) end)
                    b.MouseButton1Up:Connect(function() Tween(b, .15, { BackgroundColor3 = over and Theme.ButtonHovered or Theme.Button }) end)
                    b.MouseButton1Click:Connect(function() Fire(o.Callback) end)
                    return b
                end

                function G:AddKeybind(o)
                    local key = o.Default
                    local r = row(20)
                    Label({ Text = o.Name, Fit = true, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -75, 1, 0), Parent = r })
                    local b = New("TextButton", {
                        Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -70, 0, 0), BackgroundColor3 = Theme.FrameInactive,
                        AutoButtonColor = false, Text = key and key.Name or "None", Font = Theme.Font, TextSize = 12,
                        TextColor3 = Theme.TextDisabled, Parent = r,
                    }, { Corner(3), Stroke() })
                    local listening = false
                    b.MouseButton1Click:Connect(function() listening = true; b.Text = "..." end)
                    GOn(UserInputService.InputBegan, function(i, gp)
                        if listening and i.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            key = (i.KeyCode ~= Enum.KeyCode.Escape) and i.KeyCode or nil
                            b.Text = key and key.Name or "None"
                            flag(o.Flag, key)
                        elseif not gp and key and i.KeyCode == key and o.Callback then
                            Fire(o.Callback, key)
                        end
                    end)
                    flag(o.Flag, key)
                end

                function G:AddSeparator()
                    local r = row(1)
                    r.BackgroundColor3 = Theme.Border; r.BackgroundTransparency = 0.94; r.BorderSizePixel = 0
                end

                function G:AddLabel(text)
                    local r = row(14)
                    return Label({ Text = text, Fit = true, TextColor3 = Theme.TextDisabled, Size = UDim2.fromScale(1, 1), Parent = r })
                end

                return G
            end

            table.insert(Tab.Subtabs, Sub)
            layoutSubs()
            if Window.CurrentTab == Tab and not Tab.Current then Sub:Select() end
            return Sub
        end

        function Tab:AddGroup(...)
            Tab._default = Tab._default or Tab:AddSubtab("General")
            return Tab._default:AddGroup(...)
        end

        table.insert(Window.Tabs, Tab)
        if not Window.CurrentTab then Tab:Select() end
        return Tab
    end

    function Window:Destroy()
        for _, c in ipairs(Window.Conns) do pcall(function() c:Disconnect() end) end
        pcall(function() blur:Destroy() end)
        pcall(function() gui:Destroy() end)
    end

    return Window
end

NvLib = Library
end

_G.RICK_COLOR_ROWS = _G.RICK_COLOR_ROWS or {}

local win = NvLib:CreateWindow({
	Title = JUDUL,
	User = pemainLokal.Name,
	TillLabel = "Build:",
	Till = "v1",
	GuiName = "MenuBiru",
	DisplayOrder = 50,
	Visible = false,
	Blur = 12,
	OnSave = function()
		local r = _G.RICKUI
		if r and r.onSave then r.onSave() end
	end,
	OnClose = function()
		local r = _G.RICKUI
		if r and r.tutup then r.tutup() end
	end,
})
local gui = win.Gui

local terbuka, sibuk = false, false
local tabs, tabByName, daftar = {}, {}, {}

local function perbaruiHitungan()
	local n = 0
	for _, it in ipairs(daftar) do
		if it.aktif then n += 1 end
	end
	if win.Counter then
		win.Counter.Text = ""
	end
end

local TAB_IKON_GRUP = {
	ESP = NvLib.Icons.ghost,
	Combat = NvLib.Icons.crosshairs,
	Killer = NvLib.Icons.dagger,
	Misc = NvLib.Icons.hammer,
	Configs = NvLib.Icons.save,
	World = NvLib.Icons.feather,
	SFX = "rbxassetid://10747375679",
}

local function tambahTab(nama, gambarTab)
	local t = win:AddTab(nama, "rbxassetid://" .. tostring(gambarTab))
	local obj = {
		nama = nama,
		tab = t,
		grup = {},
		kartu = {},
		tinggi = { Left = 0, Right = 0 },
		ikon = TAB_IKON_GRUP[nama],
	}
	tabs[#tabs + 1] = obj
	tabByName[nama] = obj
	return obj
end

win:AddCategory("Features")
local tabESP = tambahTab("ESP", "7733774602")
local tabCombat = tambahTab("Combat", "76499042599127")
local tabKiller = tambahTab("Killer", "7733992528")
local tabWorld = tambahTab("World", "130188814728078")
local tabMisc = tambahTab("Misc", "132243429647479")
tambahTab("SFX", "10747375679")
win:AddCategory("System")
local tabConfigs = tambahTab("Configs", "7733954760")

local function throttled(fn, gap)
	local last, pending, latest = 0, false, nil
	return function(c)
		latest = c
		local now = os.clock()
		if now - last >= gap then
			last = now
			fn(c)
			return
		end
		if not pending then
			pending = true
			task.delay(gap - (now - last) + 0.01, function()
				pending = false
				last = os.clock()
				fn(latest)
			end)
		end
	end
end

local function warnaAman(c)
	if typeof(c) == "Color3" then return c end
	if type(c) == "table" then
		if c.R and c.G and c.B then return Color3.new(c.R, c.G, c.B) end
		if #c >= 3 then return Color3.new(tonumber(c[1]) or 1, tonumber(c[2]) or 1, tonumber(c[3]) or 1) end
	end
	return Color3.new(1, 1, 1)
end

local function opsiSlider(d, item)
	return {
		Name = tostring(d.nama),
		Min = d.min,
		Max = d.max,
		Default = d.awal,
		Step = d.langkah,
		Format = d.format,
		Callback = function(v)
			if d.ubah then
				local ok, err = pcall(d.ubah, v, item and item.aktif)
				if not ok then warn("[RICK v1] slider " .. tostring(d.nama) .. ": " .. tostring(err)) end
			end
		end,
	}
end

local function jenisBaris(d)
	local t = d.tipe
	if t == "judul" then return "label"
	elseif t == "sakelar" or t == "sakelar2" then return "checkbox"
	elseif t == "siklus" then return "dropdown"
	elseif t == "aksi" then return "button"
	elseif t == "masukan" then return "textbox"
	elseif t == "warna" then return "color"
	end
	return "slider"
end

_G.RICK_KILLER_URUT = {
	["stalker"] = 2,
	["abysswalker"] = 6,
	["veil"] = 7,
	["the cure"] = 8,
	["butcher"] = 9,
}

-- urutan tab Combat: yang paling sering dipakai di atas
_G.RICK_COMBAT_URUT = {
	["auto parry"] = 1,
	["silent aim"] = 2,
	["auto skill check"] = 3,
	["speed boost"] = 4,
	["flashlight aimbot"] = 6,
	["moonwalk"] = 7,
	["flowstate"] = 8,
	["vault settings"] = 9,
	["auto disarm trap"] = 10,
	["riot shield"] = 11,
}

local function tambahFitur(tab, nama, awal, fungsi, pengaturan, statis)
	pengaturan = pengaturan or {}
	local kotakStatis = (statis == true)
	local item = { aktif = kotakStatis, subList = {} }

	local lain, slider = {}, {}
	for _, d in ipairs(pengaturan) do
		if jenisBaris(d) == "slider" then slider[#slider + 1] = d else lain[#lain + 1] = d end
	end
	if kotakStatis and #lain == 0 and #slider == 0 then return item end

	local function isiBaris(g, d)
		local k = jenisBaris(d)
		if k == "label" then
			g:AddLabel(tostring(d.nama))
		elseif k == "checkbox" then
			local nyala = (d.awal == true)
			-- sub switch hanya berlaku kalau switch utama kartu nyala; pilihan user disimpan terpisah
			local simpan = (not kotakStatis) and d.simpan or nil
			if simpan then
				local lama = simpan.get()
				if lama == nil then
					simpan.set(nyala)
				else
					nyala = lama == true
				end
			end
			g:AddCheckbox({
				Name = tostring(d.nama),
				Default = nyala,
				Callback = function(v)
					nyala = v
					if simpan then simpan.set(v) end
					if d.fungsi then
						local ok, err = pcall(d.fungsi, v and (kotakStatis or item.aktif))
						if not ok then warn("[RICK v1] " .. tostring(d.nama) .. ": " .. tostring(err)) end
					end
				end,
			})
			table.insert(item.subList, function()
				if d.fungsi then
					local ok, err = pcall(d.fungsi, nyala and (kotakStatis or item.aktif))
					if not ok then warn("[RICK v1] " .. tostring(d.nama) .. ": " .. tostring(err)) end
				end
			end)
		elseif k == "dropdown" then
			local items = {}
			for _, it in ipairs(d.items or {}) do items[#items + 1] = tostring(it) end
			local idx = math.clamp(math.floor(tonumber(d.awalIdx) or 1), 1, math.max(#items, 1))
			g:AddDropdown({
				Name = tostring(d.nama),
				Items = items,
				Default = items[idx],
				DefaultIndex = idx,
				Callback = function(_, i)
					if d.fungsi and i then
						local ok, err = pcall(d.fungsi, i)
						if not ok then warn("[RICK v1] " .. tostring(d.nama) .. ": " .. tostring(err)) end
					end
				end,
			})
		elseif k == "button" then
			g:AddButton({
				Name = tostring(d.nama),
				Callback = function()
					if d.fungsi then
						local ok, err = pcall(d.fungsi)
						if not ok then warn("[RICK v1] " .. tostring(d.nama) .. ": " .. tostring(err)) end
					end
				end,
			})
		elseif k == "textbox" then
			g:AddTextbox({
				Name = tostring(d.nama),
				Placeholder = d.placeholder or "Type here...",
				Callback = function(teks)
					if d.fungsi then
						local ok, err = pcall(d.fungsi, teks)
						if not ok then warn("[RICK v1] input " .. tostring(d.nama) .. ": " .. tostring(err)) end
					end
				end,
			})
		elseif k == "color" then
			local kirim = throttled(function(c)
				if d.fungsi then
					local ok, err = pcall(d.fungsi, c)
					if not ok then warn("[RICK v1] " .. tostring(d.nama) .. ": " .. tostring(err)) end
				end
			end, 0.07)
			local cp = g:AddColorPicker({
				Name = tostring(d.nama),
				Default = warnaAman(d.awalWarna),
				NoAlpha = true,
				Callback = function(c) kirim(c) end,
			})
			local kunci = d.kunciWarna or (d.spec and d.spec.Key)
			if kunci then
				_G.RICK_COLOR_ROWS[kunci] = function(c)
					cp:Set(warnaAman(c), nil, true)
				end
			end
		else
			g:AddSlider(opsiSlider(d, item))
		end
	end

	local g
	local ada = (#lain + #slider) > 0
	local pcBind = UserInputService.KeyboardEnabled and not kotakStatis
	local function setAktif(v, gambar)
		if item.aktif == v then return end
		item.aktif = v
		if gambar and g and g.Toggle then g.Toggle:Set(v, true) end
		local ok, err = pcall(fungsi, v)
		if not ok then warn("[RICK v1] " .. tostring(nama) .. ": " .. tostring(err)) end
		for _, f in ipairs(item.subList) do f() end
		perbaruiHitungan()
	end
	local sisi = (tab.tinggi.Right < tab.tinggi.Left) and "Right" or "Left"
	-- tab Killer: panel 1 (kiri) khusus killer sesuai urutan rilis, panel 2 fitur umum
	if tab.nama == "Killer" then
		sisi = _G.RICK_KILLER_URUT[string.lower(tostring(nama))] and "Left" or "Right"
	end
	tab.tinggi[sisi] += 54 + ((kotakStatis and ada) and (#lain + #slider) * 26 or 0)
	g = tab.tab:AddGroup(tostring(nama), tab.ikon, sisi, nil, {
		card = true,
		empty = not (ada or pcBind),
		open = kotakStatis and ada,
		toggle = (not kotakStatis) and {
			Callback = function(v)
				setAktif(v, false)
				if ada then g:SetOpen(v) end
			end,
		} or nil,
	})
	item.grup = g
	function item.set(v)
		setAktif(v and true or false, true)
		if g.Toggle and ada then g:SetOpen(item.aktif) end
	end

	-- satu baris error tidak boleh menghilangkan baris di bawahnya
	local function baris(d)
		local ok, err = pcall(isiBaris, g, d)
		if not ok then warn("[RICK ROW] " .. tostring(nama) .. " / " .. tostring(d.nama) .. ": " .. tostring(err)) end
	end
	for _, d in ipairs(lain) do baris(d) end
	if #lain > 0 and #slider > 0 then g:AddSeparator() end
	for _, d in ipairs(slider) do baris(d) end
	if pcBind then
		_G.RICK_PCBINDS = _G.RICK_PCBINDS or {}
		if ada then g:AddSeparator() end
		g:AddKeybind({
			Name = "PC Keybind",
			Default = _G.RICK_PCBINDS[tostring(nama)],
			Flag = "pcbind_" .. tostring(nama),
			Callback = function(key)
				_G.RICK_PCBINDS[tostring(nama)] = key
				item.set(not item.aktif)
			end,
		})
	end

	if awal and not kotakStatis then
		g.Toggle:Set(true, true)
		setAktif(true, false)
		if ada then g:SetOpen(false) end
	elseif not kotakStatis then
		for _, f in ipairs(item.subList) do f() end
	end

	table.insert(tab.grup, g)
	table.insert(tab.kartu, item)
	if not kotakStatis then
		table.insert(daftar, item)
		perbaruiHitungan()
	end
	return item
end

local function resetSemuaKartu()
	table.clear(daftar)
	for _, t in ipairs(tabs) do
		for _, g in ipairs(t.grup) do
			pcall(function() g:Destroy() end)
		end
		table.clear(t.grup)
		table.clear(t.kartu)
		t.tinggi.Left, t.tinggi.Right = 0, 0
	end
	for k in pairs(_G.RICK_COLOR_ROWS) do
		_G.RICK_COLOR_ROWS[k] = nil
	end
	perbaruiHitungan()
end

local launcher = Instance.new("ImageButton")
launcher.Name = "RickLauncher"
launcher.AnchorPoint = Vector2.new(0.5, 0.5)
launcher.Size = UDim2.fromOffset(TOMBOL, TOMBOL)
launcher.Position = UDim2.new(1, -46, 0.35, 0)
launcher.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
launcher.AutoButtonColor = false
launcher.Image = GAMBAR
launcher.ScaleType = Enum.ScaleType.Crop
launcher.ZIndex = 10
launcher.Parent = gui
do
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = launcher
	local st = Instance.new("UIStroke")
	st.Color = NvLib.Theme.Accent
	st.Thickness = 2
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = launcher
end

local function buka()
	if terbuka or sibuk then return end
	terbuka = true
	launcher.Visible = false
	win:SetOpen(true)
end

local function sembunyikan()
	if not terbuka or sibuk then return end
	terbuka = false
	win:SetOpen(false)
	launcher.Visible = true
	local ts = game:GetService("TweenService")
	launcher.Size = UDim2.fromOffset(TOMBOL + 18, TOMBOL - 18)
	ts:Create(launcher, TweenInfo.new(0.6, Enum.EasingStyle.Elastic), { Size = UDim2.fromOffset(TOMBOL, TOMBOL) }):Play()
end

do
	local dragInput, startPos, startCenter, bergerak
	launcher.InputBegan:Connect(function(input)
		if dragInput then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
			startPos = input.Position
			startCenter = launcher.AbsolutePosition + launcher.AbsoluteSize / 2
			bergerak = false
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and dragInput == input then
					dragInput = nil
					if not bergerak then buka() end
				end
			end)
		end
	end)
	local koneksi = UserInputService.InputChanged:Connect(function(input)
		if not dragInput then return end
		if (dragInput.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType == Enum.UserInputType.MouseMovement) or input == dragInput then
			local d = input.Position - startPos
			if not bergerak and d.Magnitude > 8 then bergerak = true end
			if bergerak then
				local vp = gui.AbsoluteSize
				local x = math.clamp(startCenter.X + d.X, TOMBOL / 2, math.max(TOMBOL / 2, vp.X - TOMBOL / 2))
				local y = math.clamp(startCenter.Y + d.Y, TOMBOL / 2, math.max(TOMBOL / 2, vp.Y - TOMBOL / 2))
				launcher.Position = UDim2.fromOffset(x, y)
			end
		end
	end)
	gui.Destroying:Connect(function() pcall(function() koneksi:Disconnect() end) end)
end

launcher.Size = UDim2.fromOffset(TOMBOL + 14, TOMBOL - 14)
game:GetService("TweenService"):Create(launcher, TweenInfo.new(0.7, Enum.EasingStyle.Elastic), { Size = UDim2.fromOffset(TOMBOL, TOMBOL) }):Play()
perbaruiHitungan()

_G.RICKUI = {
	gui = gui,
	mainGui = gui,
	buka = buka,
	tutup = sembunyikan,
	terbuka = function() return terbuka end,
	sibuk = function() return sibuk end,
	tabs = tabs,
	tab = function(nama)
		return tabByName[tostring(nama)] or tabMisc
	end,
	kartu = tambahFitur,
	reset = resetSemuaKartu,
	perbaruiHitungan = perbaruiHitungan,
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local POSISI_Y = 0.74
local MARGIN = 14
local DURASI = 5
local LEBAR, TINGGI = 270, 64
local SKALA_NOTIF = 0.68
local MAKS = 3

local KARTU = Color3.fromRGB(10, 14, 26)
local BIRU = Color3.fromRGB(48, 132, 255)
local BIRU_MUDA = Color3.fromRGB(168, 212, 255)
local JALUR = Color3.fromRGB(36, 46, 72)
local PUTIH = Color3.fromRGB(255, 255, 255)

local IKON = {
	ok = { 16898612819, 710, 869, Color3.fromRGB(29, 107, 255) },
	off = { 16898613869, 869, 906, Color3.fromRGB(70, 90, 140) },
	info = { 16898613509, 612, 869, Color3.fromRGB(40, 150, 230) },
}

local pemain = Players.LocalPlayer

local function buat(kelas, props, induk)
	local o = Instance.new(kelas)
	for k, v in pairs(props) do o[k] = v end
	if induk then o.Parent = induk end
	return o
end

local gui = buat("ScreenGui", {
	Name = "Notifikasi",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
do
	local tujuan
	pcall(function()
		if typeof(gethui) == "function" then
			tujuan = gethui()
		end
	end)
	if tujuan then
		pcall(function()
			gui.Parent = tujuan
		end)
	end
	if not gui.Parent then
		pcall(function()
			gui.Parent = game:GetService("CoreGui")
		end)
	end
	if not gui.Parent then
		pcall(function()
			gui.Parent = pemain:FindFirstChildOfClass("PlayerGui")
				or pemain:WaitForChild("PlayerGui", 15)
		end)
	end
end

local aktif = {}
local sambungan

local function pegas(awal, kaku, redam)
	return { x = awal, v = 0, t = awal, k = kaku, d = redam }
end

local function ukuranLayar()
	local v = gui.AbsoluteSize
	if v.X < 10 or v.Y < 10 then v = workspace.CurrentCamera.ViewportSize end
	return v
end

local function perbarui(dt)
	local v = ukuranLayar()
	local s = math.clamp((v.X - MARGIN * 2) / LEBAR, 0.65, 1) * SKALA_NOTIF
	local uisN = game:GetService("UserInputService")
	if uisN.TouchEnabled and not uisN.KeyboardEnabled then
		s = math.clamp((v.X - MARGIN * 2) / LEBAR, 0.8, 1.3) * SKALA_NOTIF
	end
	local sekarang = os.clock()

	for i = #aktif, 1, -1 do
		local n = aktif[i]
		local t = sekarang - n.lahir
		if not n.keluar then
			local slot = 0
			for j = i + 1, #aktif do
				if not aktif[j].keluar then slot = slot + 1 end
			end
			n.ay.t = v.Y * POSISI_Y - slot * (TINGGI + 10) * s
		end
		if not n.siap then
			n.siap = true
			n.ay.x = n.ay.t
			n.ax.x = v.X + 70
		end
		n.ax.t = n.keluarJauh and (v.X + 90) or (v.X - MARGIN)

		if t >= 0.55 and n.fase < 1 then
			n.fase = 1
			n.w.v, n.h.v = 330, -260
			n.w.t, n.h.t, n.r.t = LEBAR, TINGGI, TINGGI / 2
		end
		if t >= 0.95 and n.fase < 2 then
			n.fase = 2
			n.c = 1
		end
		if t >= 0.95 + DURASI and n.fase < 3 then
			n.fase = 3
			n.c = 0
			n.keluar = true
		end
		if t >= 1.15 + DURASI and n.fase < 4 then
			n.fase = 4
			n.w.t, n.h.t, n.r.t = 40, 40, 20
		end
		if t >= 1.6 + DURASI and n.fase < 5 then
			n.fase = 5
			n.keluarJauh = true
		end

		local sisa = dt
		while sisa > 0 do
			local h = math.min(sisa, 1 / 120)
			for _, p in ipairs(n.semua) do
				p.v = p.v + ((p.t - p.x) * p.k - p.v * p.d) * h
				p.x = p.x + p.v * h
			end
			sisa = sisa - h
		end
		n.ca = n.ca + (n.c - n.ca) * math.min(1, dt * 10)

		local w, h = math.max(0, n.w.x), math.max(0, n.h.x)
		n.kartu.Visible = w > 2 and h > 2
		n.kartu.Size = UDim2.fromOffset(w, h)
		n.kartu.Position = UDim2.fromOffset(n.ax.x - w * s / 2, n.ay.x)
		n.sudut.CornerRadius = UDim.new(0, math.max(0, math.min(n.r.x, w / 2, h / 2)))
		n.skala.Scale = s

		local gelap = 1 - n.ca
		n.lingkar.BackgroundTransparency = gelap
		n.gambar.ImageTransparency = gelap
		n.judul.TextTransparency = gelap
		n.teks.TextTransparency = gelap
		n.jalur.BackgroundTransparency = gelap
		n.isi.BackgroundTransparency = gelap
		n.isi.Size = UDim2.fromScale(math.clamp(1 - (t - 0.95) / DURASI, 0, 1), 1)

		if n.fase >= 5 and n.ax.x > v.X + 40 then
			n.kartu:Destroy()
			table.remove(aktif, i)
		end
	end

	if #aktif == 0 and sambungan then
		sambungan:Disconnect()
		sambungan = nil
	end
end

local function notif(judul, teks, jenis)
	local d = IKON[jenis] or IKON.ok

	local hitung, tertua = 0, nil
	for _, n in ipairs(aktif) do
		if not n.keluar then
			hitung = hitung + 1
			tertua = tertua or n
		end
	end
	if hitung >= MAKS and tertua then
		tertua.lahir = math.min(tertua.lahir, os.clock() - (0.95 + DURASI))
	end

	local n = { lahir = os.clock(), fase = 0, c = 0, ca = 0, siap = false, keluar = false, keluarJauh = false }
	n.ax, n.ay = pegas(0, 140, 12), pegas(0, 150, 13)
	n.w, n.h, n.r = pegas(40, 190, 10), pegas(40, 160, 9), pegas(20, 200, 16)
	n.semua = { n.ax, n.ay, n.w, n.h, n.r }

	n.kartu = buat("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = KARTU,
		Size = UDim2.fromOffset(40, 40),
		Visible = false,
		ClipsDescendants = true,
	}, gui)
	n.sudut = buat("UICorner", { CornerRadius = UDim.new(0, 20) }, n.kartu)
	buat("UIStroke", { Color = BIRU, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, n.kartu)
	n.skala = buat("UIScale", {}, n.kartu)

	n.lingkar = buat("Frame", {
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = d[4],
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, n.kartu)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, n.lingkar)
	n.gambar = buat("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. d[1],
		ImageRectOffset = Vector2.new(d[2], d[3]),
		ImageRectSize = Vector2.new(48, 48),
		ImageColor3 = PUTIH,
		ImageTransparency = 1,
	}, n.lingkar)

	n.judul = buat("TextLabel", {
		Position = UDim2.fromOffset(60, 10),
		Size = UDim2.fromOffset(198, 22),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = judul,
		TextSize = 15,
		TextColor3 = PUTIH,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, n.kartu)
	n.teks = buat("TextLabel", {
		Position = UDim2.fromOffset(60, 31),
		Size = UDim2.fromOffset(198, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = teks or "",
		TextSize = 12,
		TextColor3 = Color3.fromRGB(240, 245, 255),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, n.kartu)

	n.jalur = buat("Frame", {
		Position = UDim2.fromOffset(60, 55),
		Size = UDim2.fromOffset(190, 3),
		BackgroundColor3 = JALUR,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, n.kartu)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, n.jalur)
	n.isi = buat("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BIRU,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, n.jalur)
	buat("UICorner", { CornerRadius = UDim.new(1, 0) }, n.isi)

	table.insert(aktif, n)
	if not sambungan then
		sambungan = RunService.RenderStepped:Connect(function(dt)
			perbarui(math.min(dt, 0.05))
		end)
	end
end

_G.Notif = notif
_G.NotifGui = gui

end

do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local SoundService = game:GetService("SoundService")
	local UserInputService = game:GetService("UserInputService")
	local MarketplaceService = game:GetService("MarketplaceService")

	local pulauPemain = Players.LocalPlayer

	local HITAM = Color3.fromRGB(0, 0, 0)
	local BIRU = Color3.fromRGB(48, 132, 255)
	local BIRU_MUDA = Color3.fromRGB(160, 208, 255)
	local REDUP = Color3.fromRGB(135, 145, 172)
	local TEPI = Color3.fromRGB(26, 38, 72)
	local JALUR = Color3.fromRGB(40, 46, 66)
	local PUTIH = Color3.fromRGB(255, 255, 255)

	local JARAK_ATAS = 6
	local UKURAN = 1

	local IKON = {
		play = { 16898613699, 918, 257 },
		pause = { 16898613699, 0, 771 },
		musik = { 16898613613, 967, 563 },
	}

	local function buat(kelas, props, induk)
		local o = Instance.new(kelas)
		for k, v in pairs(props) do o[k] = v end
		if induk then o.Parent = induk end
		return o
	end

	local function bulat(obj, r)
		return buat("UICorner", { CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) }, obj)
	end

	local function ikon(induk, nama, ukuran, warna)
		local d = IKON[nama]
		return buat("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(ukuran, ukuran),
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. d[1],
			ImageRectOffset = Vector2.new(d[2], d[3]),
			ImageRectSize = Vector2.new(48, 48),
			ImageColor3 = warna,
			ZIndex = 3,
		}, induk)
	end

	local function setIkon(img, nama)
		local d = IKON[nama]
		img.Image = "rbxassetid://" .. d[1]
		img.ImageRectOffset = Vector2.new(d[2], d[3])
	end

	local function pegas(awal, kaku, redam)
		return { x = awal, v = 0, t = awal, k = kaku, d = redam }
	end

	local pulauVolume = 0.6
	local pulauCache = {}
	local pulauGui, pulauSuara, pulauApi
	local pulauPending
	local pulauKoneksi = {}

	local function hancurkan()
		for _, c in ipairs(pulauKoneksi) do
			pcall(function()
				c:Disconnect()
			end)
		end
		pulauKoneksi = {}
		if pulauSuara then
			pcall(function()
				pulauSuara:Stop()
			end)
			pcall(function()
				pulauSuara:Destroy()
			end)
			pulauSuara = nil
		end
		if pulauGui then
			pcall(function()
				pulauGui:Destroy()
			end)
			pulauGui = nil
		end
		pulauApi = nil
		pulauPending = nil
	end

	local function pastikanGui()
		if pulauGui then
			return
		end

		pulauGui = buat("ScreenGui", {
			Name = "RICK_Island",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 90,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		do
			local tujuan
			pcall(function()
				if typeof(gethui) == "function" then
					tujuan = gethui()
				end
			end)
			if tujuan then
				pcall(function()
					pulauGui.Parent = tujuan
				end)
			end
			if not pulauGui.Parent then
				pcall(function()
					pulauGui.Parent = game:GetService("CoreGui")
				end)
			end
			if not pulauGui.Parent then
				pcall(function()
					pulauGui.Parent = pulauPemain:FindFirstChildOfClass("PlayerGui")
						or pulauPemain:WaitForChild("PlayerGui", 15)
				end)
			end
		end

		local area = buat("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 1,
		}, pulauGui)

		local pulau = buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -30),
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = PUTIH,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 2,
		}, pulauGui)
		local sudut = bulat(pulau, 4)
		buat("UIGradient", { Color = ColorSequence.new(HITAM, Color3.fromRGB(7, 13, 30)), Rotation = 90 }, pulau)
		local garisPulau = buat("UIStroke", { Color = TEPI, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pulau)
		local skala = buat("UIScale", {}, pulau)

		local function wadah(w, h)
			return buat("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(w, h),
				BackgroundTransparency = 1,
			}, pulau)
		end
		local cMini, cIntip, cBesar = wadah(70, 22), wadah(210, 32), wadah(296, 104)

		local grup = { mini = {}, intip = {}, besar = {} }
		local function daftar(nama, obj, prop)
			obj[prop] = 1
			table.insert(grup[nama], { obj, prop })
		end

		local function teks(induk, isi, x, y, w, h, ukuran, warna, font, rata)
			return buat("TextLabel", {
				Position = UDim2.fromOffset(x, y),
				Size = UDim2.fromOffset(w, h),
				BackgroundTransparency = 1,
				Text = isi,
				TextSize = ukuran,
				TextColor3 = warna,
				Font = font,
				TextXAlignment = rata or Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 2,
			}, induk)
		end

		local function batang(induk, nama, x, y)
			local daftarBatang = {}
			for i = 1, 3 do
				local b = buat("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(x + (i - 1) * 6, y),
					Size = UDim2.fromOffset(3, 4),
					BackgroundColor3 = BIRU_MUDA,
					BorderSizePixel = 0,
					ZIndex = 2,
				}, induk)
				bulat(b)
				daftar(nama, b, "BackgroundTransparency")
				daftarBatang[i] = b
			end
			return daftarBatang
		end

		local function sambung(signal, fn)
			local c = signal:Connect(fn)
			table.insert(pulauKoneksi, c)
			return c
		end

		local titik = buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(17, 11),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = BIRU,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, cMini)
		bulat(titik)
		daftar("mini", titik, "BackgroundTransparency")
		local batangMini = batang(cMini, "mini", 47, 11)

		local ikIntip = ikon(cIntip, "musik", 15, BIRU_MUDA)
		ikIntip.Position = UDim2.fromOffset(20, 16)
		daftar("intip", ikIntip, "ImageTransparency")
		local judulIntip = teks(cIntip, "", 36, 0, 140, 32, 12, PUTIH, Enum.Font.GothamBold)
		daftar("intip", judulIntip, "TextTransparency")
		local batangIntip = batang(cIntip, "intip", 186, 16)

		local kepala = buat("TextButton", {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(226, 66),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 1,
		}, cBesar)

		local album = buat("Frame", {
			Position = UDim2.fromOffset(16, 14),
			Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = PUTIH,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, cBesar)
		bulat(album)
		local gradAlbum = buat("UIGradient", {
			Color = ColorSequence.new(BIRU, Color3.fromRGB(14, 50, 150)),
			Rotation = 0,
		}, album)
		daftar("besar", album, "BackgroundTransparency")
		local cincinAlbum = buat("UIStroke", {
			Color = BIRU_MUDA,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, album)
		daftar("besar", cincinAlbum, "Transparency")
		local ikAlbum = ikon(album, "musik", 22, PUTIH)
		daftar("besar", ikAlbum, "ImageTransparency")

		local judulBesar = teks(cBesar, "", 76, 17, 148, 20, 15, PUTIH, Enum.Font.GothamBold)
		daftar("besar", judulBesar, "TextTransparency")
		local statusBesar = teks(cBesar, "", 76, 39, 148, 16, 12, REDUP, Enum.Font.GothamMedium)
		daftar("besar", statusBesar, "TextTransparency")

		local tombolMain = buat("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(256, 38),
			Size = UDim2.fromOffset(56, 56),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		}, cBesar)
		local bulatMain = buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(44, 44),
			BackgroundColor3 = PUTIH,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, tombolMain)
		bulat(bulatMain)
		local skalaMain = buat("UIScale", {}, bulatMain)
		daftar("besar", bulatMain, "BackgroundTransparency")
		local ikMain = ikon(bulatMain, "play", 20, HITAM)
		daftar("besar", ikMain, "ImageTransparency")
		local tekan = pegas(1, 320, 15)

		local jalur = buat("Frame", {
			Position = UDim2.fromOffset(16, 74),
			Size = UDim2.fromOffset(264, 5),
			BackgroundColor3 = JALUR,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, cBesar)
		bulat(jalur)
		daftar("besar", jalur, "BackgroundTransparency")
		local isiJalur = buat("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = PUTIH,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, jalur)
		bulat(isiJalur)
		buat("UIGradient", { Color = ColorSequence.new(BIRU, BIRU_MUDA) }, isiJalur)
		daftar("besar", isiJalur, "BackgroundTransparency")
		local kenop = buat("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(11, 11),
			BackgroundColor3 = PUTIH,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, jalur)
		bulat(kenop)
		daftar("besar", kenop, "BackgroundTransparency")
		local waktuKiri = teks(cBesar, "0:00", 16, 85, 60, 14, 11, REDUP, Enum.Font.GothamMedium)
		daftar("besar", waktuKiri, "TextTransparency")
		local waktuKanan = teks(cBesar, "0:00", 220, 85, 60, 14, 11, REDUP, Enum.Font.GothamMedium, Enum.TextXAlignment.Right)
		daftar("besar", waktuKanan, "TextTransparency")
		local geser = buat("TextButton", {
			Position = UDim2.fromOffset(8, 62),
			Size = UDim2.fromOffset(280, 30),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 3,
		}, cBesar)

		pulauSuara = buat("Sound", { Name = "RICK_IslandMusic", Volume = pulauVolume, Looped = true }, SoundService)

		local judulSekarang = ""
		local kosong, gagal, pernahMain = true, false, false
		local tokenMuat = 0

		local intip, ubahMode

		local function muat(id, mainkan)
			tokenMuat = tokenMuat + 1
			local token = tokenMuat
			gagal = false
			pulauSuara:Stop()
			if not id or id <= 0 then
				kosong = true
				judulSekarang = "Enter a music ID"
				intip()
				return
			end
			kosong = false
			pulauSuara.SoundId = "rbxassetid://" .. string.format("%.0f", id)
			judulSekarang = pulauCache[id] or "Loading..."
			if not pulauCache[id] then
				task.spawn(function()
					local nama
					pcall(function()
						local info = MarketplaceService:GetProductInfo(id)
						if info and info.Name and tostring(info.Name) ~= "" then
							nama = tostring(info.Name)
						end
					end)
					pulauCache[id] = nama or ("Music ID " .. string.format("%.0f", id))
					if token == tokenMuat then
						judulSekarang = pulauCache[id]
					end
				end)
			end
			if mainkan then
				pulauSuara:Play()
				pernahMain = true
			end
			task.delay(8, function()
				if token == tokenMuat and not pulauSuara.IsLoaded then
					gagal = true
				end
			end)
			intip()
		end

		local function toggleMain()
			if kosong then
				return
			end
			if pulauSuara.IsPlaying then
				pulauSuara:Pause()
			elseif pulauSuara.IsPaused then
				pulauSuara:Resume()
			else
				pulauSuara:Play()
			end
			pernahMain = true
		end

		local MODE = {
			mini = { w = 70, h = 22, r = 11, tunda = 0.16 },
			intip = { w = 210, h = 32, r = 16, tunda = 0.12 },
			besar = { w = 296, h = 104, r = 30, tunda = 0.2 },
		}
		local pw, ph, pr, py = pegas(8, 180, 10), pegas(8, 160, 9), pegas(4, 200, 18), pegas(-30, 160, 14)
		local mode, sejak, sentuhTerakhir = "awal", os.clock(), os.clock()

		function ubahMode(m)
			if m == mode then
				return
			end
			mode, sejak = m, os.clock()
			local d = MODE[m]
			pw.t, ph.t, pr.t = d.w, d.h, d.r
			pulau.Active = (m == "besar")
		end

		function intip()
			if mode == "mini" then
				ubahMode("intip")
			elseif mode == "intip" then
				sejak = os.clock()
			end
		end

		local function sentuh()
			sentuhTerakhir = os.clock()
		end

		local function kenyal(a, b)
			pw.v, ph.v = pw.v + a, ph.v + b
		end

		sambung(area.Activated, function()
			if mode == "mini" or mode == "intip" then
				sentuh()
				kenyal(120, -90)
				ubahMode("besar")
			elseif mode == "besar" then
				ubahMode("mini")
			end
		end)
		sambung(kepala.Activated, function()
			kenyal(90, -70)
			ubahMode("mini")
		end)
		sambung(tombolMain.Activated, function()
			sentuh()
			tekan.x = 0.84
			kenyal(40, -30)
			toggleMain()
		end)

		local menggeser
		local function cari(x)
			local lebar = jalur.AbsoluteSize.X
			if lebar > 0 and pulauSuara.TimeLength > 0 then
				pulauSuara.TimePosition = math.clamp((x - jalur.AbsolutePosition.X) / lebar, 0, 1) * pulauSuara.TimeLength
			end
		end
		sambung(geser.InputBegan, function(input)
			local tipe = input.UserInputType
			if tipe == Enum.UserInputType.MouseButton1 or tipe == Enum.UserInputType.Touch then
				menggeser = input
				sentuh()
				cari(input.Position.X)
			end
		end)
		sambung(UserInputService.InputChanged, function(input)
			if menggeser and (input == menggeser or input.UserInputType == Enum.UserInputType.MouseMovement) then
				sentuh()
				cari(input.Position.X)
			end
		end)
		sambung(UserInputService.InputEnded, function(input)
			if menggeser and (input == menggeser or input.UserInputType == Enum.UserInputType.MouseButton1) then
				menggeser = nil
			end
		end)

		local function formatWaktu(d)
			d = math.max(0, math.floor(d))
			return string.format("%d:%02d", math.floor(d / 60), d % 60)
		end

		local alfa = { mini = 0, intip = 0, besar = 0 }
		local puncak, level, levelLalu = 150, 0, 0
		local batangNilai = { 0, 0, 0 }
		local cache = { judul = nil, status = nil, kiri = nil, kanan = nil, main = nil }

		sambung(RunService.RenderStepped, function(dt)
			dt = math.min(dt, 0.05)
			local t = os.clock()
			local v = pulauGui.AbsoluteSize
			if v.X < 10 then
				v = workspace.CurrentCamera.ViewportSize
			end
			local s = math.clamp((v.X - 16) / 290, 0.7, 1) * UKURAN
			skala.Scale = s

			local sisa = dt
			while sisa > 0 do
				local h = math.min(sisa, 1 / 120)
				for _, p in ipairs({ pw, ph, pr, py, tekan }) do
					p.v = p.v + ((p.t - p.x) * p.k - p.v * p.d) * h
					p.x = p.x + p.v * h
				end
				sisa = sisa - h
			end

			local W, H = math.max(0, pw.x), math.max(0, ph.x)
			pulau.Size = UDim2.fromOffset(W, H)
			pulau.Position = UDim2.new(0.5, 0, 0, py.x)
			sudut.CornerRadius = UDim.new(0, math.max(0, math.min(pr.x, W / 2, H / 2)))
			area.Size = UDim2.fromOffset(math.max(W * s + 28, 110), math.max(H * s + 14, 40))
			area.Position = UDim2.new(0.5, 0, 0, math.max(0, py.x - 4))

			if mode == "intip" and t - sejak > 3 then
				ubahMode("mini")
			end
			if mode == "besar" and t - sentuhTerakhir > 7 and not menggeser then
				ubahMode("mini")
			end

			for nama, daftarElemen in pairs(grup) do
				local aktif = mode == nama and (t - sejak) > MODE[nama].tunda
				alfa[nama] = alfa[nama] + ((aktif and 1 or 0) - alfa[nama]) * math.min(1, dt * 12)
				local gelap = 1 - alfa[nama]
				for _, e in ipairs(daftarElemen) do
					e[1][e[2]] = gelap
				end
			end

			local main = pulauSuara.IsPlaying

			local mentah = main and pulauSuara.PlaybackLoudness or 0
			puncak = math.max(150, puncak * (1 - dt * 0.15), mentah)
			levelLalu = level
			level = math.clamp(mentah / puncak, 0, 1)
			for i = 1, 3 do
				local sasaran = level * (0.62 + 0.38 * math.abs(math.sin(t * (2.6 + i * 1.9) + i * 2)))
				local naik = sasaran > batangNilai[i]
				batangNilai[i] = batangNilai[i] + (sasaran - batangNilai[i]) * math.min(1, dt * (naik and 28 or 9))
			end
			for _, kelompok in ipairs({ batangMini, batangIntip }) do
				for i, b in ipairs(kelompok) do
					b.Size = UDim2.fromOffset(3, 4 + 14 * batangNilai[i])
				end
			end
			garisPulau.Color = TEPI:Lerp(BIRU, level * (mode == "besar" and 0.9 or 0.35))
			skalaMain.Scale = tekan.x
			local denyut = 6 + level * 3
			titik.Size = UDim2.fromOffset(denyut, denyut)

			if main and mode == "mini" and level > 0.55 and level - levelLalu > 0.22 then
				pw.v, ph.v = pw.v + 45, ph.v - 30
			end

			if cache.judul ~= judulSekarang then
				cache.judul = judulSekarang
				judulIntip.Text, judulBesar.Text = judulSekarang, judulSekarang
			end
			local status
			if kosong then
				status = "Enter a music ID"
			elseif gagal and not pulauSuara.IsLoaded then
				status = "Failed to load"
			elseif not pulauSuara.IsLoaded then
				status = "Loading..."
			elseif main then
				status = "Playing"
			elseif pernahMain then
				status = "Paused"
			else
				status = "Tap to play"
			end
			if cache.status ~= status then
				cache.status = status
				statusBesar.Text = status
			end
			if cache.main ~= main then
				cache.main = main
				setIkon(ikMain, main and "pause" or "play")
			end

			if mode == "besar" then
				local panjang, posisi = pulauSuara.TimeLength, pulauSuara.TimePosition
				local rasio = panjang > 0 and math.clamp(posisi / panjang, 0, 1) or 0
				isiJalur.Size = UDim2.fromScale(rasio, 1)
				kenop.Position = UDim2.fromScale(rasio, 0.5)
				cincinAlbum.Thickness = 1.5 + 2.5 * level
				local kiri, kanan = formatWaktu(posisi), formatWaktu(panjang)
				if cache.kiri ~= kiri then
					cache.kiri = kiri
					waktuKiri.Text = kiri
				end
				if cache.kanan ~= kanan then
					cache.kanan = kanan
					waktuKanan.Text = kanan
				end
				if main then
					gradAlbum.Rotation = (t * 120) % 360
				end
			end
		end)

		py.t = JARAK_ATAS
		pw.t, ph.t, pr.t = 12, 12, 6
		task.delay(0.55, function()
			ubahMode("mini")
			task.delay(0.5, function()
				if pulauPending then
					local id0 = pulauPending
					pulauPending = nil
					muat(id0, true)
				end
			end)
		end)

		pulauApi = { muat = muat }
	end

	local function mainkanId(id)
		id = tonumber(id)
		if not id or id <= 0 then
			return false
		end
		if pulauGui then
			if pulauApi and pulauApi.muat then
				pcall(pulauApi.muat, id, true)
			end
			return true
		end
		pulauPending = id
		pastikanGui()
		return true
	end

	_G.RICK_Island = {
		play = function(id)
			local ok, err = pcall(mainkanId, id)
			if not ok then
				warn("[RICK v1] island play: " .. tostring(err))
			end
			return ok
		end,
		hide = function()
			pcall(hancurkan)
		end,
		setVolume = function(v)
			v = tonumber(v) or pulauVolume
			pulauVolume = math.clamp(v, 0, 1)
			if pulauSuara then
				pcall(function()
					pulauSuara.Volume = pulauVolume
				end)
			end
		end,
		active = function()
			return pulauGui ~= nil
		end,
	}
	_G.RICK_Island_Destroy = function()
		pcall(hancurkan)
	end
	_G.PutarMusik = function(id)
		return _G.RICK_Island.play(id)
	end
end

print("[RICK v1] boot: script starting... (if you SEE this line in console, the script reached this point intact)")
if not game:IsLoaded() then
pcall(function()
game.Loaded:Wait()
end)
local loadDeadline = os.clock() + 30
while not game:IsLoaded() and os.clock() < loadDeadline do
task.wait(0.1)
end
end
if _G.Crown_Cleanup then
pcall(_G.Crown_Cleanup)
end
local Crown = {}
Crown._Unloaded = false
Crown._Teleporting = false
Crown.DefaultSettings = {}
Crown.Connections = {}
Crown.RegisteredKeybinds = {}
Crown.RegisteredModules = {}
Crown.TabPages = {}
Crown.TabButtons = {}
Crown.CurrentTab = "ESP"
Crown._RenderFallbacks = {}
Crown.BindRender = function(name, priority, fn)
local rs = game:GetService("RunService")
local ok = false
if rs and type(rs.BindToRenderStep) == "function" then
ok = pcall(function()
rs:BindToRenderStep(name, priority, fn)
end)
end
if not ok then
pcall(function()
Crown._RenderFallbacks[name] = rs.RenderStepped:Connect(fn)
end)
end
return ok
end
Crown.UnbindRender = function(name)
pcall(function()
game:GetService("RunService"):UnbindFromRenderStep(name)
end)
pcall(function()
local fb = Crown._RenderFallbacks[name]
if fb then
fb:Disconnect()
Crown._RenderFallbacks[name] = nil
end
end)
end
function Crown._HookGuard(callback)
local oldFn = nil
local function proxy(self, ...)
if checkcaller and checkcaller() then
return oldFn(self, ...)
end
if Crown._Unloaded or Crown._Teleporting then
return oldFn(self, ...)
end
if Crown.InActiveMatch ~= true then
return oldFn(self, ...)
end
return callback(oldFn, self, ...)
end
local hookClosure = proxy
if type(newcclosure) == "function" then
local okWrap, wrapped = pcall(newcclosure, proxy)
if okWrap and type(wrapped) == "function" then
hookClosure = wrapped
end
end
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
local okHook = pcall(function()
oldFn = hookmetamethod(game, "__namecall", hookClosure)
end)
if okHook and type(oldFn) == "function" then
return true, oldFn
end
end
if type(getrawmetatable) == "function" and type(getnamecallmethod) == "function" then
local okMt, mt = pcall(getrawmetatable, game)
if okMt and mt and type(mt.__namecall) == "function" then
oldFn = mt.__namecall
local canWrite = false
pcall(function()
setreadonly(mt, false)
canWrite = true
end)
if not canWrite then
pcall(function()
if type(setreadonly) ~= "function" then
canWrite = true
elseif type(make_writeable) == "function" then
make_writeable(mt)
canWrite = true
end
end)
end
if canWrite then
local okSet = pcall(function()
mt.__namecall = hookClosure
end)
pcall(function()
if type(setreadonly) == "function" then
setreadonly(mt, true)
end
end)
if okSet then
return true, oldFn
end
end
end
end
return false, nil
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
local deadline = os.clock() + 10
while not Players.LocalPlayer and os.clock() < deadline do
task.wait(0.05)
end
LocalPlayer = Players.LocalPlayer
end
do
local waitedPreload = false
if LocalPlayer then
if not LocalPlayer:FindFirstChildOfClass("PlayerGui") then
waitedPreload = true
pcall(function()
LocalPlayer:WaitForChild("PlayerGui", 15)
end)
end
local ps = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
if not ps then
waitedPreload = true
pcall(function()
ps = LocalPlayer:WaitForChild("PlayerScripts", 15)
end)
end
if ps and not ps:FindFirstChild("PlayerModule") then
waitedPreload = true
local pmDeadline = os.clock() + 8
while not ps:FindFirstChild("PlayerModule") and os.clock() < pmDeadline do
if Crown._Unloaded then
break
end
task.wait(0.1)
end
end
end
if not workspace.CurrentCamera then
waitedPreload = true
local camDeadline = os.clock() + 8
while not workspace.CurrentCamera and os.clock() < camDeadline do
task.wait(0.1)
end
end
if waitedPreload then
task.wait(0.15)
end
end
function Crown.StageTeleport()
if Crown._Teleporting then
return
end
Crown._Teleporting = true
pcall(function()
local rs = game:GetService("RunService")
Crown.UnbindRender("Crown_CameraStiffness")
Crown.UnbindRender("Crown_EnvCamera")
Crown.UnbindRender("Crown_EspRender")
Crown.UnbindRender("Crown_AspectRatio")
Crown.UnbindRender("Crown_MouseSyncPre")
Crown.UnbindRender("Crown_MouseSync")
Crown.UnbindRender("Crown_DesyncPreCameraRestore")
Crown.UnbindRender("Crown_KillerCameraEnforce")
Crown.UnbindRender("Crown_KillerVisibility")
end)
if Crown.TeardownDesync then
pcall(Crown.TeardownDesync)
end
if Crown.TeardownKillerCam then
pcall(Crown.TeardownKillerCam)
end
if Crown.ResetSkinChanger then
pcall(Crown.ResetSkinChanger)
end
if Crown.TeardownTofAim then
pcall(Crown.TeardownTofAim)
end
if Crown.TeardownSpoof then
pcall(Crown.TeardownSpoof)
end
if Crown.TeardownLoco then
pcall(Crown.TeardownLoco)
end
if Crown.TeardownMw then
pcall(Crown.TeardownMw)
end
if Crown.TeardownFlashAim then
pcall(Crown.TeardownFlashAim)
end
if Crown.MapConnections then
for _, conn in ipairs(Crown.MapConnections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(Crown.MapConnections)
end
if Crown.Connections then
for _, conn in ipairs(Crown.Connections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(Crown.Connections)
end
if Crown.TagPool then
for _, entry in pairs(Crown.TagPool) do
if entry.Highlight then
pcall(function()
entry.Highlight.Adornee = nil
entry.Highlight.Enabled = false
entry.Highlight:Destroy()
end)
end
if entry.Label then
pcall(function()
entry.Label:Destroy()
end)
end
end
table.clear(Crown.TagPool)
end
local containers = {
Crown.EspContainer,
Crown.OverlaysContainer,
Crown.DodgeRing,
Crown.ParryRing,
Crown.CureTrajectoryContainer,
Crown.AbyssalTrajectoryContainer,
Crown.HiddenTrajectoryContainer,
Crown.VeilFOVCircle,
Crown.VeilLaserFolder,
Crown.VeilTrajectoryContainer,
Crown.VeilTrailHolder,
Crown.GuiChangerContainer,
Crown.MobileKeybindsContainer,
Crown.ScreenGui,
}
for i = 1, #containers do
local c = containers[i]
if c then
pcall(function()
c:Destroy()
end)
end
end
pcall(function()
local uis = game:GetService("UserInputService")
uis.MouseBehavior = Enum.MouseBehavior.Default
uis.MouseIconEnabled = true
end)
end
function Crown.Shutdown()
if Crown._GenBBClear then
pcall(Crown._GenBBClear)
end
if Crown._Unloaded then
return
end
Crown._Unloaded = true
Crown._Teleporting = true
pcall(function()
Crown.UnbindRender("Crown_CameraStiffness")
Crown.UnbindRender("Crown_EnvCamera")
Crown.UnbindRender("Crown_EspRender")
Crown.UnbindRender("Crown_AspectRatio")
Crown.UnbindRender("Crown_MouseSyncPre")
Crown.UnbindRender("Crown_MouseSync")
Crown.UnbindRender("Crown_DesyncPreCameraRestore")
Crown.UnbindRender("Crown_KillerCameraEnforce")
Crown.UnbindRender("Crown_KillerVisibility")
end)
pcall(function()
if Crown.RestoreEnvironment then
Crown.RestoreEnvironment()
end
if Crown.RestorePerformance then
Crown.RestorePerformance()
end
if Crown.RestoreCharacter then
Crown.RestoreCharacter()
end
if Crown.TeardownMw then
Crown.TeardownMw()
end
if Crown.TeardownFlashAim then
Crown.TeardownFlashAim()
end
end)
if Crown.MapConnections then
for _, conn in ipairs(Crown.MapConnections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(Crown.MapConnections)
end
if Crown.Connections then
for _, conn in ipairs(Crown.Connections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(Crown.Connections)
end
if Crown.TagPool then
for _, entry in pairs(Crown.TagPool) do
if entry.Highlight then
pcall(function()
entry.Highlight.Adornee = nil
entry.Highlight:Destroy()
end)
end
if entry.Label then
pcall(function()
entry.Label:Destroy()
end)
end
end
table.clear(Crown.TagPool)
end
if Crown.EspContainer and Crown.EspContainer.Parent then
pcall(function()
Crown.EspContainer:Destroy()
end)
end
if Crown.OverlaysContainer and Crown.OverlaysContainer.Parent then
pcall(function()
Crown.OverlaysContainer:Destroy()
end)
end
if Crown.MobileButton and Crown.MobileButton.Parent then
pcall(function()
Crown.MobileButton:Destroy()
end)
end
if Crown.MobileKeybindsContainer and Crown.MobileKeybindsContainer.Parent then
pcall(function()
Crown.MobileKeybindsContainer:Destroy()
end)
end
if Crown.DodgeRing and Crown.DodgeRing.Parent then
pcall(function()
Crown.DodgeRing:Destroy()
end)
end
if Crown.ParryOverlay and Crown.ParryOverlay.Parent then
pcall(function()
Crown.ParryOverlay:Destroy()
end)
end
if Crown.ParryOverlayKeybinds and Crown.ParryOverlayKeybinds.Parent then
pcall(function()
Crown.ParryOverlayKeybinds:Destroy()
end)
end
if Crown.FlowstateOverlay and Crown.FlowstateOverlay.Parent then
pcall(function()
Crown.FlowstateOverlay:Destroy()
end)
end
if Crown.FlowstateOverlayKeybinds and Crown.FlowstateOverlayKeybinds.Parent then
pcall(function()
Crown.FlowstateOverlayKeybinds:Destroy()
end)
end
if Crown.HRParryRing and Crown.HRParryRing.Parent then
pcall(function()
Crown.HRParryRing:Destroy()
end)
end
Crown.HRParryRing = nil
if Crown.CureTrajectoryContainer and Crown.CureTrajectoryContainer.Parent then
pcall(function()
Crown.CureTrajectoryContainer:Destroy()
end)
end
if Crown.AbyssalTrajectoryContainer and Crown.AbyssalTrajectoryContainer.Parent then
pcall(function()
Crown.AbyssalTrajectoryContainer:Destroy()
end)
end
if Crown.HiddenTrajectoryContainer and Crown.HiddenTrajectoryContainer.Parent then
pcall(function()
Crown.HiddenTrajectoryContainer:Destroy()
end)
end
if Crown.ParryRing and Crown.ParryRing.Parent then
pcall(function()
Crown.ParryRing:Destroy()
end)
end
if Crown.ParryEngine then
pcall(function()
Crown.ParryEngine.SetEnabled(false)
end)
pcall(function()
Crown.ParryEngine.SetRangeESP(false)
end)
pcall(function()
Crown.ParryEngine.Destroy()
end)
Crown.ParryEngine = nil
end
if _G.HRSilentSpearStandaloneUnload then
pcall(_G.HRSilentSpearStandaloneUnload)
end
if Crown.VeilFX and Crown.VeilFX.destroy then
pcall(Crown.VeilFX.destroy)
end
if Crown.VeilFOVCircle and Crown.VeilFOVCircle.Parent then
pcall(function()
Crown.VeilFOVCircle:Destroy()
end)
end
if Crown.VeilLaserFolder and Crown.VeilLaserFolder.Parent then
pcall(function()
Crown.VeilLaserFolder:Destroy()
end)
end
if Crown.VeilTargetQuadRemove then
pcall(Crown.VeilTargetQuadRemove)
end
if Crown._V32 and Crown._V32.boxClearAll then
pcall(Crown._V32.boxClearAll)
end
if Crown.VeilTrajectoryContainer and Crown.VeilTrajectoryContainer.Parent then
pcall(function()
Crown.VeilTrajectoryContainer:Destroy()
end)
end
if Crown.VeilTrailHolder and Crown.VeilTrailHolder.Parent then
pcall(function()
Crown.VeilTrailHolder:Destroy()
end)
end
if Crown.ScreenGui and Crown.ScreenGui.Parent then
pcall(function()
Crown.ScreenGui:Destroy()
end)
end
if Crown.GuiChangerContainer and Crown.GuiChangerContainer.Parent then
pcall(function()
Crown.GuiChangerContainer:Destroy()
end)
end
if Crown.ResetSkinChanger then
pcall(function()
Crown.ResetSkinChanger()
end)
end
if Crown.TeardownDesync then
pcall(function()
Crown.TeardownDesync()
end)
end
if Crown.TeardownKillerCam then
pcall(function()
Crown.TeardownKillerCam()
end)
end
if Crown.TeardownSpoof then
pcall(function()
Crown.TeardownSpoof()
end)
end
if Crown.TeardownTofAim then
pcall(function()
Crown.TeardownTofAim()
end)
end
pcall(function()
Crown.UnbindRender("Crown_CameraStiffness")
end)
pcall(function()
Crown.UnbindRender("Crown_MouseSyncPre")
end)
pcall(function()
Crown.UnbindRender("Crown_MouseSync")
end)
if Crown.RestoreEnvironment then
pcall(function()
Crown.RestoreEnvironment()
end)
end
pcall(function()
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
UserInputService.MouseIconEnabled = true
end)
if _G.Crown_Cleanup then
_G.Crown_Cleanup = nil
end
print("[RICK v1] Unloaded")
end
_G.Crown_Cleanup = function()
pcall(function()
if _G.RICK_Island_Destroy then
_G.RICK_Island_Destroy()
end
end)
Crown.Shutdown()
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer
do
pcall(function()
if LocalPlayer then
LocalPlayer.OnTeleport:Connect(function(teleportState)
if
teleportState == Enum.TeleportState.Started
or teleportState == Enum.TeleportState.InProgress
or teleportState == Enum.TeleportState.RequestedFromServer
then
Crown._TeleportSoon = os.clock()
end
end)
end
end)
pcall(function()
local ts = game:GetService("TeleportService")
ts.LocalPlayerArrivedFromTeleport:Connect(function()
Crown.StageTeleport()
end)
end)
pcall(function()
game.Close:Connect(function()
Crown.StageTeleport()
end)
end)
end
task.spawn(function()
local function daftarGui()
local out = {}
local mg = _G.RICKUI and _G.RICKUI.mainGui
if mg then out[#out + 1] = mg end
if _G.NotifGui then out[#out + 1] = _G.NotifGui end
if Crown.ScreenGui then out[#out + 1] = Crown.ScreenGui end
return out
end
local function ambilTujuan()
local tujuan
pcall(function()
if typeof(gethui) == "function" then
tujuan = gethui()
end
end)
if not tujuan then
pcall(function()
tujuan = CoreGui
end)
end
if not tujuan then
pcall(function()
tujuan = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
end)
end
return tujuan
end
while not Crown._Unloaded do
task.wait(2)
if Crown._Unloaded then
break
end
pcall(function()
local tujuan = ambilTujuan()
if tujuan then
for _, g in ipairs(daftarGui()) do
if g.Parent == nil then
pcall(function()
g.Parent = tujuan
end)
end
end
end
end)
pcall(function()
for _, g in ipairs(daftarGui()) do
if g.Parent ~= nil and g:IsA("ScreenGui") and g.Enabled == false then
g.Enabled = true
end
end
end)
pcall(function()
local cg = Crown.ScreenGui
if cg and cg.Parent then
local mf = cg:FindFirstChild("MainFrame")
if mf then
Crown._UIShellSeen = true
elseif Crown._UIShellSeen then
Crown._UIShellDead = true
end
end
end)
pcall(function()
local now = os.clock()
if Crown._TeleportSoon then
if now - Crown._TeleportSoon < 12 then
return
end
Crown._TeleportSoon = nil
end
local mati = (Crown._Teleporting == true and not Crown._Unloaded)
if not mati then
local mg = _G.RICKUI and _G.RICKUI.mainGui
if mg and not mg.Parent then
local tujuan = ambilTujuan()
local okAngkat = false
if tujuan then
pcall(function()
mg.Parent = tujuan
okAngkat = (mg.Parent ~= nil)
end)
end
mati = not okAngkat
end
end
if not mati and Crown._UIShellDead then
Crown._UIShellDead = false
mati = true
end
if not mati then
return
end
if type(_G.RICK_SELFHEAL_SOURCE) ~= "string" or #_G.RICK_SELFHEAL_SOURCE < 1000 then
warn("[RICK v1] UI mati + sumber self-heal gak ada - jalankan ulang script manual")
return
end
local tHeal = now
if _G.RICK_HEAL_AT and (tHeal - _G.RICK_HEAL_AT) < 12 then
return
end
_G.RICK_HEAL_AT = tHeal
print("[RICK v1] SELF-HEAL: UI/engine mati - re-exec otomatis (RICK v1 SAFE)")
Crown._Unloaded = true
pcall(function()
if _G.Crown_Cleanup then
_G.Crown_Cleanup()
end
end)
task.delay(0.15, function()
pcall(function()
local function sapu(container)
if not container then
return
end
for _, c in ipairs(container:GetChildren()) do
if c:IsA("ScreenGui") then
local nm = c.Name
if nm == "MenuBiru" or nm == "Notifikasi" or nm == (_G.RICK_GUI_NAME42 or "HR_CrownGui") then
pcall(function()
c:Destroy()
end)
end
end
end
end
pcall(function()
if typeof(gethui) == "function" then
sapu(gethui())
end
end)
pcall(function()
sapu(CoreGui)
end)
pcall(function()
local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg then
sapu(pg)
end
end)
end)
pcall(function()
local chunk
if loadstring then
chunk = loadstring(_G.RICK_SELFHEAL_SOURCE, "=RICK_v43_selfheal")
else
chunk = load(_G.RICK_SELFHEAL_SOURCE, "=RICK_v43_selfheal", "t", _ENV)
end
if chunk then
chunk()
else
warn("[RICK v1] SELF-HEAL gagal compile - jalankan ulang script manual")
end
end)
end)
end)
end
end)
local function richItalic(str)
return tostring(str)
end
local function anim(instance, properties, duration, style, dir)
local tween = TweenService:Create(
instance,
TweenInfo.new(duration or 0.16, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
properties
)
tween:Play()
return tween
end
local function sniffExecutor()
local execFunc = (syn and syn.identify_executor) or identify_executor or identifyexecutor or getexecutorname
if execFunc then
local ok, name = pcall(execFunc)
if ok and name and name ~= "" then
return tostring(name)
end
end
if syn and syn.request then
return "Synapse X"
end
if Krnl then
return "Krnl"
end
if fluxus then
return "Fluxus"
end
if electron then
return "Electron"
end
if solara then
return "Solara"
end
return "Native / Studio"
end
local Camera = workspace.CurrentCamera
local ViewportSize = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local function isPhoneClient()
return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end
local isMobile = isPhoneClient()
pcall(function()
table.insert(
Crown.Connections,
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
if workspace.CurrentCamera then
Camera = workspace.CurrentCamera
end
end)
)
end)
local winWidth = 530
local winHeight = 360
local sidebarWidth = 44
if isMobile or ViewportSize.X < 600 then
winWidth = math.clamp(ViewportSize.X - 24, 310, 580)
winHeight = math.clamp(ViewportSize.Y - 28, 250, 430)
sidebarWidth = 40
end
-- Tema overlay HUD, disamakan dengan RICK UI (navy + biru aksen).
Crown.OverlayTheme = {
Card = Color3.fromRGB(10, 14, 26),
CardAlpha = 0.08,
Stroke = Color3.fromRGB(48, 132, 255),
StrokeAlpha = 0.55,
Track = Color3.fromRGB(36, 46, 72),
Title = Color3.fromRGB(255, 255, 255),
Accent = Color3.fromRGB(48, 132, 255),
Muted = Color3.fromRGB(70, 90, 140),
Radius = 12,
CardTop = Color3.fromRGB(26, 70, 160),
CardBottom = Color3.fromRGB(10, 32, 96),
Sub = Color3.fromRGB(255, 255, 255),
Ready = Color3.fromRGB(110, 180, 255),
Text = Color3.fromRGB(255, 255, 255),
Scale = 0.6, -- 40% lebih kecil; ubah angka ini kalau mau lebih besar/kecil
}
Crown.OverlayThemeApply = function(card)
local T = Crown.OverlayTheme
card.BackgroundColor3 = Color3.new(1, 1, 1)
if not card:FindFirstChild("OverlayScale") then
local sc = Instance.new("UIScale")
sc.Name = "OverlayScale"
sc.Scale = T.Scale or 0.6
sc.Parent = card
end
local function fixText(d)
if d:IsA("TextLabel") or d:IsA("TextButton") then
d.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
d.TextStrokeTransparency = 0.55
end
end
for _, d in ipairs(card:GetDescendants()) do
fixText(d)
end
card.DescendantAdded:Connect(fixText)
local g = Instance.new("UIGradient")
g.Rotation = 90
g.Color = ColorSequence.new(T.CardTop, T.CardBottom)
if card:IsA("CanvasGroup") then
-- UIGradient di CanvasGroup ikut mewarnai SEMUA isinya (teks putih jadi biru).
-- Pindahkan gradient ke frame latar sendiri supaya cuma background yang berwarna.
local bgF = Instance.new("Frame")
bgF.Name = "OverlayBg"
bgF.Size = UDim2.new(1, 0, 1, 0)
bgF.BackgroundColor3 = Color3.new(1, 1, 1)
bgF.BackgroundTransparency = card.BackgroundTransparency
bgF.BorderSizePixel = 0
bgF.Active = false
bgF.ZIndex = -1
Instance.new("UICorner", bgF).CornerRadius = UDim.new(0, T.Radius or 12)
g.Parent = bgF
bgF.Parent = card
card.BackgroundTransparency = 1
else
g.Parent = card
end
local line = Instance.new("Frame")
line.Name = "AccentLine"
line.Size = UDim2.new(1, -28, 0, 2)
line.Position = UDim2.new(0, 14, 0, 0)
line.BackgroundColor3 = T.Accent
line.BorderSizePixel = 0
line.ZIndex = (card.ZIndex or 5) + 1
line.Parent = card
Instance.new("UICorner", line).CornerRadius = UDim.new(1, 0)
local lg = Instance.new("UIGradient")
lg.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0),
NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1),
})
lg.Parent = line
end
local Palette = {
WindowBg = Color3.fromRGB(12, 12, 12),
SidebarBg = Color3.fromRGB(14, 14, 14),
ModuleBg = Color3.fromRGB(16, 16, 16),
ButtonBg = Color3.fromRGB(20, 20, 20),
HoverBg = Color3.fromRGB(30, 30, 30),
Divider = Color3.fromRGB(22, 22, 22),
Border = Color3.fromRGB(28, 28, 28),
BorderActive = Color3.fromRGB(48, 48, 48),
Accent = Color3.fromRGB(255, 255, 255),
TextActive = Color3.fromRGB(255, 255, 255),
ButtonText = Color3.fromRGB(210, 210, 210),
TextMuted = Color3.fromRGB(110, 110, 120),
TextDim = Color3.fromRGB(120, 120, 130),
KeybindText = Color3.fromRGB(80, 80, 90),
TabActive = Color3.fromRGB(255, 255, 255),
TabHover = Color3.fromRGB(168, 168, 175),
TabDim = Color3.fromRGB(92, 92, 98),
TrackBg = Color3.fromRGB(25, 25, 30),
TrackFill = Color3.fromRGB(200, 200, 205),
ThumbWhite = Color3.fromRGB(255, 255, 255),
StatusGreen = Color3.fromRGB(220, 220, 220),
StatusRed = Color3.fromRGB(140, 140, 140),
StatusAmber = Color3.fromRGB(180, 180, 180),
PopupBg = Color3.fromRGB(16, 16, 20),
PopupBorder = Color3.fromRGB(38, 38, 45),
InputBg = Color3.fromRGB(22, 22, 28),
}
local ThemePresets = {
["Rick Hub"] = {
WindowBg = Color3.fromRGB(7, 10, 16),
SidebarBg = Color3.fromRGB(11, 15, 23),
ButtonBg = Color3.fromRGB(18, 25, 37),
Border = Color3.fromRGB(38, 62, 88),
Accent = Color3.fromRGB(100, 168, 255),
TextMain = Color3.fromRGB(240, 245, 255),
TextDim = Color3.fromRGB(138, 152, 180),
},
["Rick Neon"] = {
WindowBg = Color3.fromRGB(6, 10, 14),
SidebarBg = Color3.fromRGB(10, 15, 22),
ButtonBg = Color3.fromRGB(16, 24, 36),
Border = Color3.fromRGB(40, 66, 96),
Accent = Color3.fromRGB(96, 178, 255),
TextMain = Color3.fromRGB(241, 248, 255),
TextDim = Color3.fromRGB(140, 158, 185),
},
["Rick Crimson"] = {
WindowBg = Color3.fromRGB(18, 15, 16),
SidebarBg = Color3.fromRGB(25, 20, 22),
ButtonBg = Color3.fromRGB(33, 26, 29),
Border = Color3.fromRGB(56, 39, 44),
Accent = Color3.fromRGB(228, 72, 88),
TextMain = Color3.fromRGB(245, 238, 240),
TextDim = Color3.fromRGB(154, 138, 142),
},
["Obsidian"] = {
WindowBg = Color3.fromRGB(12, 12, 12),
SidebarBg = Color3.fromRGB(14, 14, 14),
ButtonBg = Color3.fromRGB(20, 20, 20),
Border = Color3.fromRGB(28, 28, 28),
Accent = Color3.fromRGB(255, 255, 255),
TextMain = Color3.fromRGB(255, 255, 255),
TextDim = Color3.fromRGB(120, 120, 130),
},
["Midnight"] = {
WindowBg = Color3.fromRGB(10, 12, 18),
SidebarBg = Color3.fromRGB(14, 17, 25),
ButtonBg = Color3.fromRGB(20, 25, 36),
Border = Color3.fromRGB(32, 40, 58),
Accent = Color3.fromRGB(96, 165, 250),
TextMain = Color3.fromRGB(242, 246, 255),
TextDim = Color3.fromRGB(124, 136, 164),
},
["Crimson"] = {
WindowBg = Color3.fromRGB(13, 10, 11),
SidebarBg = Color3.fromRGB(17, 13, 14),
ButtonBg = Color3.fromRGB(24, 18, 20),
Border = Color3.fromRGB(42, 28, 32),
Accent = Color3.fromRGB(225, 72, 86),
TextMain = Color3.fromRGB(250, 240, 242),
TextDim = Color3.fromRGB(140, 115, 120),
},
["Emerald"] = {
WindowBg = Color3.fromRGB(10, 14, 12),
SidebarBg = Color3.fromRGB(13, 19, 16),
ButtonBg = Color3.fromRGB(19, 27, 23),
Border = Color3.fromRGB(28, 44, 36),
Accent = Color3.fromRGB(68, 214, 148),
TextMain = Color3.fromRGB(238, 250, 244),
TextDim = Color3.fromRGB(115, 142, 128),
},
["Rick Blue"] = {
WindowBg = Color3.fromRGB(11, 14, 18),
SidebarBg = Color3.fromRGB(14, 18, 24),
ButtonBg = Color3.fromRGB(20, 26, 34),
Border = Color3.fromRGB(34, 46, 58),
Accent = Color3.fromRGB(124, 168, 250),
TextMain = Color3.fromRGB(242, 248, 255),
TextDim = Color3.fromRGB(122, 138, 156),
},
}
local ThemeState = {
Preset = "Rick Hub",
WindowBg = ThemePresets["Rick Hub"].WindowBg,
SidebarBg = ThemePresets["Rick Hub"].SidebarBg,
ButtonBg = ThemePresets["Rick Hub"].ButtonBg,
Border = ThemePresets["Rick Hub"].Border,
Accent = ThemePresets["Rick Hub"].Accent,
TextMain = ThemePresets["Rick Hub"].TextMain,
TextDim = ThemePresets["Rick Hub"].TextDim,
}
local ScaleState = { Buttons = isMobile and 1.3 or 1.0, Toggles = isMobile and 1.3 or 1.0 }
local themeBindings = {}
local themeCallbacks = {}
local scaleHooks = { button = {}, toggle = {} }
local function rebuildSkin()
local w = ThemeState.WindowBg
local s = ThemeState.SidebarBg
local b = ThemeState.ButtonBg
local bd = ThemeState.Border
local ac = ThemeState.Accent
local tm = ThemeState.TextMain
local td = ThemeState.TextDim
Palette.WindowBg = w
Palette.SidebarBg = s
Palette.ModuleBg = s:Lerp(tm, 0.05)
Palette.ButtonBg = b
Palette.HoverBg = b:Lerp(ac, 0.14)
Palette.Divider = s:Lerp(bd, 0.65)
Palette.Border = bd
Palette.BorderActive = bd:Lerp(ac, 0.25)
Palette.Accent = ac
Palette.TextActive = tm
Palette.ButtonText = tm:Lerp(td, 0.25)
Palette.TextDim = td
Palette.TextMuted = td:Lerp(s, 0.08)
Palette.KeybindText = td:Lerp(s, 0.35)
Palette.TabActive = ac
Palette.TabHover = td:Lerp(ac, 0.55)
Palette.TabDim = td:Lerp(s, 0.25)
Palette.TrackBg = s:Lerp(bd, 0.85)
Palette.TrackFill = ac:Lerp(b, 0.15)
Palette.ThumbWhite = ac
Palette.PopupBg = s:Lerp(w, 0.25)
Palette.PopupBorder = Palette.BorderActive
Palette.InputBg = b:Lerp(w, 0.15)
end
local function bindSkin(inst, prop, tokenName)
if not inst then
return
end
table.insert(themeBindings, { inst = inst, prop = prop, token = tokenName })
local col = Palette[tokenName]
if col then
inst[prop] = col
end
end
local function hookSkin(fn)
if type(fn) ~= "function" then
return
end
table.insert(themeCallbacks, fn)
pcall(fn)
end
function Crown.SyncSkin()
rebuildSkin()
local alive = {}
for i = 1, #themeBindings do
local entry = themeBindings[i]
local inst = entry.inst
if inst and inst.Parent then
local col = Palette[entry.token]
if col then
pcall(function()
inst[entry.prop] = col
end)
end
table.insert(alive, entry)
end
end
themeBindings = alive
for i = 1, #themeCallbacks do
pcall(themeCallbacks[i])
end
end
local function sizeHook(kind, fn)
local bucket = scaleHooks[kind]
if not bucket or type(fn) ~= "function" then
return
end
table.insert(bucket, fn)
local cur = (kind == "button") and ScaleState.Buttons or ScaleState.Toggles
pcall(fn, cur)
end
function Crown.SetBtnScale(scaleVal)
local num = math.clamp(tonumber(scaleVal) or 1.0, 0.85, 2.00)
num = math.floor(num * 100 + 0.5) / 100
ScaleState.Buttons = num
local list = scaleHooks.button
for i = 1, #list do
pcall(list[i], num)
end
end
function Crown.SetSwitchScale(scaleVal)
local num = math.clamp(tonumber(scaleVal) or 1.0, 0.85, 2.00)
num = math.floor(num * 100 + 0.5) / 100
ScaleState.Toggles = num
local list = scaleHooks.toggle
for i = 1, #list do
pcall(list[i], num)
end
end
Crown.ThemePresets = ThemePresets
Crown.ThemeState = ThemeState
Crown.ScaleState = ScaleState
Crown.bindSkin = bindSkin
Crown.hookSkin = hookSkin
Crown.sizeHook = sizeHook
Crown.TouchUI = isMobile
Crown.TabSearch = {}
Crown.ModuleFlip = setmetatable({}, { __mode = "k" })
function Crown._SrchPlain(t)
local s = tostring(t or "")
s = s:gsub("<[^>]+>", "")
return s:lower()
end
function Crown._SrchText(root)
local parts = {}
local function add(d)
if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
local t = Crown._SrchPlain(d.Text)
if t ~= "" and t ~= "none" and #t > 1 and t ~= "▶" then
parts[#parts + 1] = t
end
if d:IsA("TextBox") and d.PlaceholderText ~= "" then
parts[#parts + 1] = Crown._SrchPlain(d.PlaceholderText)
end
end
end
add(root)
for _, d in ipairs(root:GetDescendants()) do
add(d)
end
return table.concat(parts, "\n")
end
function Crown.SetAllModules(id, expand)
local page = Crown.TabPages[id]
local scroll = page and page:FindFirstChild("Scroll")
if not scroll then
return
end
for _, d in ipairs(scroll:GetDescendants()) do
if d:IsA("Frame") and d.Name:sub(1, 4) == "Mod_" and d.Visible then
local flip = Crown.ModuleFlip[d]
if flip then
pcall(flip, expand)
end
end
end
end
function Crown.FilterTab(id, query)
local page = Crown.TabPages[id]
local scroll = page and page:FindFirstChild("Scroll")
if not scroll then
return 1
end
local q = Crown._SrchPlain(query):match("^%s*(.-)%s*$")
local total = 0
for _, card in ipairs(scroll:GetDescendants()) do
if card:IsA("Frame") and card.Name:sub(1, 5) == "Card_" then
local content = card:FindFirstChild("Content")
if content then
if card:GetAttribute("_srchHid") then
card.Visible = true
card:SetAttribute("_srchHid", nil)
end
local header = card:FindFirstChild("Header")
local titleMatch = (q == "") or (header ~= nil and Crown._SrchPlain(header.Text):find(q, 1, true) ~= nil)
local anyVisible = false
for _, child in ipairs(content:GetChildren()) do
if child:IsA("GuiObject") then
if child:GetAttribute("_srchHid") then
child.Visible = true
child:SetAttribute("_srchHid", nil)
end
if child.Visible then
local isMod = child.Name:sub(1, 4) == "Mod_"
local matched = titleMatch
local nameMatch = false
if isMod and q ~= "" then
nameMatch = child.Name:sub(5):lower():find(q, 1, true) ~= nil
end
if not matched then
matched = nameMatch or (Crown._SrchText(child):find(q, 1, true) ~= nil)
end
if matched then
anyVisible = true
total = total + 1
local flip = isMod and Crown.ModuleFlip[child] or nil
if flip then
if q ~= "" and not titleMatch and not nameMatch then
if flip(true) then
child:SetAttribute("_srchOpened", true)
end
elseif q == "" and child:GetAttribute("_srchOpened") then
flip(false)
child:SetAttribute("_srchOpened", nil)
end
end
else
child.Visible = false
child:SetAttribute("_srchHid", true)
end
end
end
end
if q ~= "" and not anyVisible and card.Visible then
card.Visible = false
card:SetAttribute("_srchHid", true)
end
end
end
end
if q == "" then
return 1
end
return total
end
function Crown.TF(v, minTouch)
if Crown.TouchUI then
return math.max(v, minTouch)
end
return v
end
rebuildSkin()
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HR_CrownGui" .. string.format("%06d", math.random(0, 999999))
_G.RICK_GUI_NAME42 = ScreenGui.Name
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui.IgnoreGuiInset = true
if typeof(gethui) == "function" then
pcall(function()
ScreenGui.Parent = gethui()
end)
end
if not ScreenGui.Parent then
pcall(function()
ScreenGui.Parent = CoreGui
end)
end
if not ScreenGui.Parent then
local pg = (
LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 15))
)
if pg then
pcall(function()
ScreenGui.Parent = pg
end)
end
end
Crown.ScreenGui = ScreenGui
local toastMsg
do
local TextService = nil
pcall(function()
TextService = game:GetService("TextService")
end)
local NOTIF_PLACEMENT_PRESETS = {
["Bottom Right"] = {
ax = 1,
ay = 1,
hAlign = Enum.HorizontalAlignment.Right,
vAlign = Enum.VerticalAlignment.Bottom,
sx = 1,
sy = 1,
mx = -18,
my = -30,
slide = "Right",
},
["Bottom Left"] = {
ax = 0,
ay = 1,
hAlign = Enum.HorizontalAlignment.Left,
vAlign = Enum.VerticalAlignment.Bottom,
sx = 0,
sy = 1,
mx = 18,
my = -30,
slide = "Left",
},
["Bottom Center"] = {
ax = 0.5,
ay = 1,
hAlign = Enum.HorizontalAlignment.Center,
vAlign = Enum.VerticalAlignment.Bottom,
sx = 0.5,
sy = 1,
mx = 0,
my = -30,
slide = "Bottom",
},
["Top Right"] = {
ax = 1,
ay = 0,
hAlign = Enum.HorizontalAlignment.Right,
vAlign = Enum.VerticalAlignment.Top,
sx = 1,
sy = 0,
mx = -18,
my = 18,
slide = "Right",
},
["Top Left"] = {
ax = 0,
ay = 0,
hAlign = Enum.HorizontalAlignment.Left,
vAlign = Enum.VerticalAlignment.Top,
sx = 0,
sy = 0,
mx = 18,
my = 18,
slide = "Left",
},
["Top Center"] = {
ax = 0.5,
ay = 0,
hAlign = Enum.HorizontalAlignment.Center,
vAlign = Enum.VerticalAlignment.Top,
sx = 0.5,
sy = 0,
mx = 0,
my = 18,
slide = "Top",
},
}
local function toastLayoutMetrics()
local cam = workspace.CurrentCamera or Camera
local vp = cam and cam.ViewportSize or ViewportSize or Vector2.new(1280, 720)
local mobileMode = isPhoneClient() or vp.X < 640
local width = mobileMode and math.clamp(math.floor(vp.X - 32), 190, 225) or 230
local settings = Crown.Settings or {}
local placement = tostring(settings["Notifications_Placement"] or "Bottom Right")
local ox = tonumber(settings["Notifications_OffsetX"]) or 0
local oy = tonumber(settings["Notifications_OffsetY"]) or 0
local custom = settings["Notifications_CustomAnchor"]
if placement == "Custom" and type(custom) == "table" then
local ax = tonumber(custom.AlignX)
if ax ~= 0 and ax ~= 0.5 and ax ~= 1 then
ax = 1
end
local ay = (tonumber(custom.AlignY) == 0) and 0 or 1
local xs = math.clamp(tonumber(custom.XScale) or 0.98, 0, 1)
local ys = math.clamp(tonumber(custom.YScale) or 0.95, 0, 1)
local hAlign = (ax == 0 and Enum.HorizontalAlignment.Left)
or (ax == 1 and Enum.HorizontalAlignment.Right)
or Enum.HorizontalAlignment.Center
local vAlign = (ay == 0) and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
local slide = (ax == 0 and "Left") or (ax == 1 and "Right") or ((ay == 0) and "Top" or "Bottom")
return width, Vector2.new(ax, ay), UDim2.new(xs, ox, ys, oy), hAlign, vAlign, slide, vp
end
local preset = NOTIF_PLACEMENT_PRESETS[placement] or NOTIF_PLACEMENT_PRESETS["Bottom Right"]
local marginY = preset.my
if preset.ay == 1 and mobileMode then
marginY = -84
end
local pos = UDim2.new(preset.sx, preset.mx + ox, preset.sy, marginY + oy)
return width, Vector2.new(preset.ax, preset.ay), pos, preset.hAlign, preset.vAlign, preset.slide, vp
end
local NotifContainer = Instance.new("Frame")
NotifContainer.Name = "CrownNotifContainer"
NotifContainer.AnchorPoint = Vector2.new(1, 1)
NotifContainer.Size = UDim2.new(0, 230, 0, 440)
NotifContainer.Position = UDim2.new(1, -18, 1, -30)
NotifContainer.BackgroundTransparency = 1
NotifContainer.BorderSizePixel = 0
NotifContainer.ZIndex = 200
NotifContainer.Parent = ScreenGui
local notifLayout = Instance.new("UIListLayout", NotifContainer)
notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
notifLayout.Padding = UDim.new(0, 8)
notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
local currentNotifSlide = "Right"
local syncNotifDragPreviewBounds = nil
Crown.ComputeNotifLayoutMetrics = toastLayoutMetrics
function Crown.SetNotifDragPreviewSync(fn)
syncNotifDragPreviewBounds = fn
end
local function syncToastBounds()
if not NotifContainer or not NotifContainer.Parent then
return
end
local w, anchor, pos, hAlign, vAlign, slide = toastLayoutMetrics()
currentNotifSlide = slide
NotifContainer.AnchorPoint = anchor
NotifContainer.Size = UDim2.new(0, w, 0, 440)
NotifContainer.Position = pos
notifLayout.HorizontalAlignment = hAlign
notifLayout.VerticalAlignment = vAlign
if syncNotifDragPreviewBounds then
syncNotifDragPreviewBounds()
end
end
syncToastBounds()
do
local vpConn = nil
local function bindToastResize()
if vpConn then
pcall(function()
vpConn:Disconnect()
end)
vpConn = nil
end
local cam = workspace.CurrentCamera
if cam then
vpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(syncToastBounds)
table.insert(Crown.Connections, vpConn)
end
end
bindToastResize()
table.insert(
Crown.Connections,
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
syncToastBounds()
bindToastResize()
end)
)
end
local activeNotifs = {}
local notifSequence = 0
local function toastAllowed()
if Crown._Unloaded then
return false
end
local settings = Crown.Settings or {}
if settings["Notifications_Enabled"] == false then
return false
end
if
settings["Notifications_OnlyWhenMenuOpen"] == true
and Crown.MainFrame
and not Crown.MainFrame.Visible
then
return false
end
return true
end
local function flushToasts()
for i = #activeNotifs, 1, -1 do
local entry = activeNotifs[i]
if entry and entry.Dismiss then
pcall(entry.Dismiss, true)
elseif entry and entry.Frame and entry.Frame.Parent then
pcall(function()
entry.Frame:Destroy()
end)
table.remove(activeNotifs, i)
end
end
end
local function syncToastVis()
local allowed = toastAllowed()
if NotifContainer and NotifContainer.Parent then
NotifContainer.Visible = allowed
end
local settings = Crown.Settings or {}
if settings["Notifications_Enabled"] == false then
flushToasts()
end
return allowed
end
Crown.SyncNotificationVisibility = syncToastVis
local function toastOpacityTargets()
local settings = Crown.Settings or {}
local rawTrans = math.clamp((tonumber(settings["Notifications_Transparency"]) or 5) / 100, 0, 0.85)
local strokeTrans = math.clamp(rawTrans + 0.17, 0.12, 0.90)
local accentTrans = math.clamp(rawTrans, 0.05, 0.75)
local textTrans = math.clamp(rawTrans * 0.45, 0, 0.65)
local bodyTrans = math.clamp(rawTrans * 0.50 + 0.06, 0.06, 0.72)
local showProgress = (settings["Notifications_ShowProgress"] ~= false)
return rawTrans, strokeTrans, accentTrans, textTrans, bodyTrans, showProgress
end
local function toastSlideOffsets()
if currentNotifSlide == "Left" then
return UDim2.new(0.5, -22, 0.5, 0), UDim2.new(0.5, -18, 0.5, 0)
elseif currentNotifSlide == "Top" then
return UDim2.new(0.5, 0, 0.5, -14), UDim2.new(0.5, 0, 0.5, -12)
elseif currentNotifSlide == "Bottom" then
return UDim2.new(0.5, 0, 0.5, 14), UDim2.new(0.5, 0, 0.5, 12)
end
return UDim2.new(0.5, 22, 0.5, 0), UDim2.new(0.5, 18, 0.5, 0)
end
local NOTIF_ACCENTS = {
success = Color3.fromRGB(74, 222, 128),
warning = Color3.fromRGB(245, 178, 66),
error = Color3.fromRGB(239, 92, 102),
}
local function normToastType(notifType)
local t = string.lower(tostring(notifType or "info"))
if t == "warn" or t == "warning" then
return "warning"
end
if t == "err" or t == "error" or t == "danger" then
return "error"
end
if t == "ok" or t == "success" then
return "success"
end
return "info"
end
local function normToastArgs(title, message, notifType, duration)
local rawType = notifType
local rawMsg = message
if rawType == nil and type(rawMsg) == "string" then
local maybeKind = string.lower(rawMsg)
if
maybeKind == "info"
or maybeKind == "success"
or maybeKind == "warning"
or maybeKind == "warn"
or maybeKind == "error"
or maybeKind == "err"
then
rawType = maybeKind
rawMsg = tostring(title or "")
title = "Status"
end
end
local cleanTitle = tostring((title ~= nil and title ~= "") and title or "Notification")
local cleanMessage = tostring(rawMsg or "")
local cleanKind = normToastType(rawType)
local settings = Crown.Settings or {}
local prefDur = tonumber(settings["Notifications_Duration"])
local cleanDuration = math.clamp(tonumber(duration) or prefDur or 3.2, 0.8, 15.0)
return cleanTitle, cleanMessage, cleanKind, cleanDuration
end
local function toastVisualColors(kind)
local accent = NOTIF_ACCENTS[kind] or Palette.Accent
local bg = Palette.WindowBg:Lerp(Palette.ModuleBg, 0.55)
local stroke = Palette.Border:Lerp(accent, kind == "info" and 0.30 or 0.38)
local bodyText = Palette.TextDim:Lerp(Palette.TextActive, 0.34)
return bg, stroke, accent, bodyText
end
local function toastTextHeight(msgText, textWidth)
if msgText == "" then
return 0
end
if TextService then
local ok, bounds = pcall(function()
return TextService:GetTextSize(msgText, 10, Enum.Font.GothamMedium, Vector2.new(textWidth, 160))
end)
if ok and bounds then
return math.clamp(math.ceil(bounds.Y) + 2, 14, 72)
end
end
local charsPerLine = math.max(18, math.floor(textWidth / 5.4))
local lineCount = math.max(1, math.ceil(#msgText / charsPerLine))
return math.clamp(lineCount * 14, 14, 72)
end
hookSkin(function()
for i = 1, #activeNotifs do
local entry = activeNotifs[i]
if entry and entry.ApplyTheme then
pcall(entry.ApplyTheme)
end
end
end)
function Crown.SyncToastPrefs(enforceVisibility)
syncToastBounds()
if enforceVisibility then
syncToastVis()
end
local settings = Crown.Settings or {}
local maxVis = math.clamp(math.floor((tonumber(settings["Notifications_MaxVisible"]) or 4) + 0.5), 1, 8)
while #activeNotifs > maxVis do
local oldest = table.remove(activeNotifs, 1)
if oldest and oldest.Dismiss then
pcall(oldest.Dismiss, true)
elseif oldest and oldest.Frame and oldest.Frame.Parent then
pcall(function()
oldest.Frame:Destroy()
end)
end
end
for i = 1, #activeNotifs do
local entry = activeNotifs[i]
if entry and entry.ApplyAppearance then
pcall(entry.ApplyAppearance)
end
end
end
toastMsg = function(title, message, notifType, duration, replaceTag)
if not syncToastVis() then
return
end
local cleanTitle, cleanMessage, cleanKind, cleanDuration =
normToastArgs(title, message, notifType, duration)
syncToastBounds()
if replaceTag ~= nil then
for i = #activeNotifs, 1, -1 do
local existing = activeNotifs[i]
if existing and existing.Tag == replaceTag then
if existing.Dismiss then
pcall(existing.Dismiss, true)
else
table.remove(activeNotifs, i)
end
end
end
end
local settings = Crown.Settings or {}
local maxVis = math.clamp(math.floor((tonumber(settings["Notifications_MaxVisible"]) or 4) + 0.5), 1, 8)
while #activeNotifs >= maxVis do
local oldest = table.remove(activeNotifs, 1)
if oldest and oldest.Dismiss then
oldest.Dismiss(true)
elseif oldest and oldest.Frame and oldest.Frame.Parent then
pcall(function()
oldest.Frame:Destroy()
end)
end
end
notifSequence = notifSequence + 1
Crown._NotifCount = (Crown._NotifCount or 0) + 1
local cardWidth = NotifContainer.Size.X.Offset
local hasMsg = (cleanMessage ~= "")
local textAreaWidth = math.max(120, cardWidth - 44)
local msgHeight = hasMsg and toastTextHeight(cleanMessage, textAreaWidth) or 0
local slotHeight = hasMsg and (39 + msgHeight) or 34
local cardBgCol, strokeCol, accentCol, bodyCol = toastVisualColors(cleanKind)
local enterPos, exitPos = toastSlideOffsets()
local bgTrans, strokeTrans, accentTrans, textTrans, bodyTrans, showProgress = toastOpacityTargets()
local ToastSlot = Instance.new("Frame")
ToastSlot.Name = "ToastSlot"
ToastSlot.LayoutOrder = notifSequence
ToastSlot.Size = UDim2.new(1, 0, 0, slotHeight)
ToastSlot.BackgroundTransparency = 1
ToastSlot.BorderSizePixel = 0
ToastSlot.ClipsDescendants = false
ToastSlot.ZIndex = 201
ToastSlot.Parent = NotifContainer
local ToastCard = Instance.new("Frame", ToastSlot)
ToastCard.Name = "ToastCard"
ToastCard.AnchorPoint = Vector2.new(0.5, 0.5)
ToastCard.Size = UDim2.new(1, 0, 1, 0)
ToastCard.Position = enterPos
ToastCard.BackgroundColor3 = cardBgCol
ToastCard.BackgroundTransparency = 1
ToastCard.BorderSizePixel = 0
ToastCard.ZIndex = 202
local cardScale = Instance.new("UIScale", ToastCard)
cardScale.Scale = 0.96
local tCorner = Instance.new("UICorner", ToastCard)
tCorner.CornerRadius = UDim.new(0, 3)
local tStroke = Instance.new("UIStroke", ToastCard)
tStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tStroke.Color = strokeCol
tStroke.Thickness = 1
tStroke.Transparency = 1
local AccentBar = Instance.new("Frame", ToastCard)
AccentBar.Name = "AccentBar"
AccentBar.AnchorPoint = Vector2.new(0, 0.5)
AccentBar.Size = UDim2.new(0, 3, 1, -18)
AccentBar.Position = UDim2.new(0, 9, 0.5, -1)
AccentBar.BackgroundColor3 = accentCol
AccentBar.BackgroundTransparency = 1
AccentBar.BorderSizePixel = 0
AccentBar.ZIndex = 203
local barCorner = Instance.new("UICorner", AccentBar)
barCorner.CornerRadius = UDim.new(0, 1)
local TitleLbl = Instance.new("TextLabel", ToastCard)
TitleLbl.Size = UDim2.new(1, -44, 0, 14)
TitleLbl.Position = UDim2.new(0, 20, 0, 9)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.RichText = false
TitleLbl.Text = cleanTitle
TitleLbl.TextColor3 = Palette.TextActive
TitleLbl.TextTransparency = 1
TitleLbl.TextSize = 11
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
TitleLbl.ZIndex = 203
local CloseGlyph = Instance.new("TextLabel", ToastCard)
CloseGlyph.AnchorPoint = Vector2.new(1, 0)
CloseGlyph.Size = UDim2.new(0, 14, 0, 14)
CloseGlyph.Position = UDim2.new(1, -9, 0, 8)
CloseGlyph.BackgroundTransparency = 1
CloseGlyph.Font = Enum.Font.GothamMedium
CloseGlyph.RichText = false
CloseGlyph.Text = "×"
CloseGlyph.TextColor3 = Palette.TextMuted
CloseGlyph.TextTransparency = 1
CloseGlyph.TextSize = 12
CloseGlyph.ZIndex = 204
local MsgLbl = nil
if hasMsg then
MsgLbl = Instance.new("TextLabel", ToastCard)
MsgLbl.Size = UDim2.new(1, -34, 0, msgHeight)
MsgLbl.Position = UDim2.new(0, 20, 0, 25)
MsgLbl.BackgroundTransparency = 1
MsgLbl.Font = Enum.Font.GothamMedium
MsgLbl.RichText = false
MsgLbl.Text = cleanMessage
MsgLbl.TextColor3 = bodyCol
MsgLbl.TextTransparency = 1
MsgLbl.TextSize = 10
MsgLbl.TextWrapped = true
MsgLbl.TextXAlignment = Enum.TextXAlignment.Left
MsgLbl.TextYAlignment = Enum.TextYAlignment.Top
MsgLbl.ZIndex = 203
end
local ProgressTrack = Instance.new("Frame", ToastCard)
ProgressTrack.Size = UDim2.new(1, -20, 0, 2)
ProgressTrack.Position = UDim2.new(0, 10, 1, -6)
ProgressTrack.BackgroundColor3 = Palette.Border
ProgressTrack.BackgroundTransparency = 1
ProgressTrack.BorderSizePixel = 0
ProgressTrack.Visible = showProgress
ProgressTrack.ZIndex = 203
local ptCorner = Instance.new("UICorner", ProgressTrack)
ptCorner.CornerRadius = UDim.new(1, 0)
local ProgressBar = Instance.new("Frame", ProgressTrack)
ProgressBar.Size = UDim2.new(1, 0, 1, 0)
ProgressBar.Position = UDim2.new(0, 0, 0, 0)
ProgressBar.BackgroundColor3 = accentCol
ProgressBar.BackgroundTransparency = 1
ProgressBar.BorderSizePixel = 0
ProgressBar.Visible = showProgress
ProgressBar.ZIndex = 204
local pbCorner = Instance.new("UICorner", ProgressBar)
pbCorner.CornerRadius = UDim.new(1, 0)
local isDismissed = false
local isHovered = false
local notifEntry = {
Frame = ToastSlot,
Tag = replaceTag,
ApplyTheme = function()
if isDismissed or not ToastSlot.Parent then
return
end
local nBg, nStroke, nAccent, nBody = toastVisualColors(cleanKind)
ToastCard.BackgroundColor3 = nBg
tStroke.Color = isHovered and nStroke:Lerp(nAccent, 0.35) or nStroke
AccentBar.BackgroundColor3 = nAccent
TitleLbl.TextColor3 = Palette.TextActive
CloseGlyph.TextColor3 = isHovered and Palette.TextActive or Palette.TextMuted
if MsgLbl then
MsgLbl.TextColor3 = nBody
end
ProgressTrack.BackgroundColor3 = Palette.Border
ProgressBar.BackgroundColor3 = nAccent
end,
ApplyAppearance = function()
if isDismissed or not ToastSlot.Parent then
return
end
local nBgT, nStrokeT, nAccT, nTxtT, nBodyT, nShowProg = toastOpacityTargets()
ToastCard.BackgroundTransparency = nBgT
tStroke.Transparency = isHovered and 0.05 or nStrokeT
AccentBar.BackgroundTransparency = nAccT
TitleLbl.TextTransparency = nTxtT
CloseGlyph.TextTransparency = math.clamp(nTxtT + 0.40, 0.40, 0.78)
if MsgLbl then
MsgLbl.TextTransparency = nBodyT
end
ProgressTrack.Visible = nShowProg
ProgressBar.Visible = nShowProg
ProgressTrack.BackgroundTransparency = math.clamp(nBgT + 0.50, 0.45, 0.92)
ProgressBar.BackgroundTransparency = math.clamp(nAccT + 0.10, 0.15, 0.85)
end,
}
local function closeToast(instant)
if isDismissed then
return
end
isDismissed = true
for i = #activeNotifs, 1, -1 do
if activeNotifs[i] == notifEntry then
table.remove(activeNotifs, i)
break
end
end
if instant or not ToastSlot.Parent then
pcall(function()
ToastSlot:Destroy()
end)
return
end
local _, targetExitPos = toastSlideOffsets()
anim(
ToastCard,
{ Position = targetExitPos, BackgroundTransparency = 1 },
0.18,
Enum.EasingStyle.Cubic,
Enum.EasingDirection.In
)
anim(cardScale, { Scale = 0.96 }, 0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
anim(tStroke, { Transparency = 1 }, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
anim(AccentBar, { BackgroundTransparency = 1 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
anim(TitleLbl, { TextTransparency = 1 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
anim(CloseGlyph, { TextTransparency = 1 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
if MsgLbl then
anim(MsgLbl, { TextTransparency = 1 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end
anim(ProgressTrack, { BackgroundTransparency = 1 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
anim(ProgressBar, { BackgroundTransparency = 1 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
task.wait(0.16)
if ToastSlot and ToastSlot.Parent then
ToastSlot.ClipsDescendants = true
local col = anim(
ToastSlot,
{ Size = UDim2.new(1, 0, 0, 0) },
0.15,
Enum.EasingStyle.Quart,
Enum.EasingDirection.Out
)
pcall(function()
col.Completed:Wait()
end)
pcall(function()
ToastSlot:Destroy()
end)
end
end
notifEntry.Dismiss = closeToast
table.insert(activeNotifs, notifEntry)
local dismissBtn = Instance.new("TextButton", ToastCard)
dismissBtn.Size = UDim2.new(1, 0, 1, 0)
dismissBtn.BackgroundTransparency = 1
dismissBtn.Text = ""
dismissBtn.ZIndex = 205
dismissBtn.MouseEnter:Connect(function()
if isDismissed then
return
end
isHovered = true
local _, hStroke, hAccent = toastVisualColors(cleanKind)
anim(tStroke, { Color = hStroke:Lerp(hAccent, 0.35), Transparency = 0.05 }, 0.12)
anim(CloseGlyph, { TextColor3 = Palette.TextActive, TextTransparency = 0.05 }, 0.12)
end)
dismissBtn.MouseLeave:Connect(function()
if isDismissed then
return
end
isHovered = false
local _, hStroke = toastVisualColors(cleanKind)
local _, curStrokeT, _, curTxtT = toastOpacityTargets()
anim(tStroke, { Color = hStroke, Transparency = curStrokeT }, 0.12)
anim(
CloseGlyph,
{ TextColor3 = Palette.TextMuted, TextTransparency = math.clamp(curTxtT + 0.40, 0.40, 0.78) },
0.12
)
end)
dismissBtn.MouseButton1Click:Connect(function()
task.spawn(closeToast, false)
end)
anim(
ToastCard,
{ Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = bgTrans },
0.24,
Enum.EasingStyle.Quint,
Enum.EasingDirection.Out
)
anim(cardScale, { Scale = 1.0 }, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
anim(tStroke, { Transparency = strokeTrans }, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
anim(
AccentBar,
{ BackgroundTransparency = accentTrans },
0.22,
Enum.EasingStyle.Quad,
Enum.EasingDirection.Out
)
anim(TitleLbl, { TextTransparency = textTrans }, 0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
anim(
CloseGlyph,
{ TextTransparency = math.clamp(textTrans + 0.40, 0.40, 0.78) },
0.20,
Enum.EasingStyle.Quad,
Enum.EasingDirection.Out
)
if MsgLbl then
anim(MsgLbl, { TextTransparency = bodyTrans }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end
anim(
ProgressTrack,
{ BackgroundTransparency = math.clamp(bgTrans + 0.50, 0.45, 0.92) },
0.20,
Enum.EasingStyle.Quad,
Enum.EasingDirection.Out
)
anim(
ProgressBar,
{ BackgroundTransparency = math.clamp(accentTrans + 0.10, 0.15, 0.85) },
0.20,
Enum.EasingStyle.Quad,
Enum.EasingDirection.Out
)
anim(ProgressBar, { Size = UDim2.new(0, 0, 1, 0) }, cleanDuration, Enum.EasingStyle.Linear)
task.spawn(function()
task.wait(cleanDuration)
if not isDismissed then
closeToast(false)
end
end)
end
function Crown.FireKeybind(bindData)
if not bindData or not bindData.Toggle then
return
end
bindData.Toggle()
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end
end
do
local toastAsli = toastMsg
toastMsg = function(title, message, notifType, duration, replaceTag)
local cleanTitle, cleanMessage, cleanKind =
normToastArgs(title, message, notifType, duration)
if cleanKind == "success" or cleanKind == "info" then
return
end
if _G.Notif then
pcall(_G.Notif, cleanTitle, cleanMessage, "off")
Crown._NotifCount = (Crown._NotifCount or 0) + 1
return
end
return toastAsli(title, message, notifType, duration, replaceTag)
end
end
Crown.Notify = toastMsg
Crown.DoSelfHeal = function()
if Crown.TriggerAutoHeal then
Crown.TriggerAutoHeal()
end
end
local FOLDER_NAME = "HR_Crown"
local LICENSE_FILE = FOLDER_NAME .. "/License.json"
local CONFIG_FILE = FOLDER_NAME .. "/Config.json"
local CONFIGS_FILE = FOLDER_NAME .. "/Configs.json"
local function ensureStorageFolder()
pcall(function()
local isf = isfolder or (syn and syn.isfolder)
local mkf = makefolder or (syn and syn.makefolder)
if mkf and isf and not isf(FOLDER_NAME) then
mkf(FOLDER_NAME)
elseif mkf and not isf then
pcall(mkf, FOLDER_NAME)
end
end)
end
ensureStorageFolder()
Crown.Settings = {}
Crown.Setters = {}
Crown._UserModifiedSettings = Crown._UserModifiedSettings or {}
Crown._AwaitingStartupAuth = false
local ConfigManager =
{ Active = "Default", Configs = { ["Default"] = {} }, _PendingPremiumConfigs = {}, AutoSave = true }
local PREMIUM_FEATURE_KEYS = {
["Riot Shield_Enabled"] = true,
["Riot Shield_Enhanced Steering"] = true,
["Riot Shield_Rush Speed Multiplier"] = true,
["Riot Shield"] = true,
["Abysswalker_Enabled"] = true,
["Abysswalker_Auto Dodge"] = true,
["Abysswalker_Dodge Radius"] = true,
["Abysswalker_Visualize Radius"] = true,
["Abysswalker_Burst Trajectory"] = true,
["Abysswalker"] = true,
["Veil_Enabled"] = true,
["Veil_Spear Silent Aim"] = true,
["Veil_Silent Aim FOV"] = true,
["Veil_Show FOV Circle"] = true,
["Veil_3D Spear Trajectory"] = true,
["Veil_Noclip Trajectory"] = true,
["Veil_Trajectory Color"] = true,
["Veil_On-Target Color"] = true,
["Veil"] = true,
["Vault Settings_Always Vault"] = true,
["Vault Settings_Never Block"] = true,
["Always Vault"] = true,
["Never Block"] = true,
["GUI Changer_Enabled"] = true,
["GUI Changer_Interactive Move Mode"] = true,
["GUI Changer_Lock Dragging"] = true,
["GUI Changer_HUD Scale"] = true,
["GUI Changer"] = true,
}
function Crown.SyncBadges()
if not Crown._PremiumBadgeButtons then
return
end
for _, item in ipairs(Crown._PremiumBadgeButtons) do
if item.Btn and item.Btn.Parent and item.GetText then
pcall(function()
item.Btn.Text = item.GetText()
end)
end
end
end
local isFeaturePremiumRestricted
do
local premCache = {}
local function premRaw(key)
if not key or type(key) ~= "string" then
return false
end
if PREMIUM_FEATURE_KEYS[key] then
return true
end
for pKey in pairs(PREMIUM_FEATURE_KEYS) do
if key == pKey then
return true
end
if key:find(pKey, 1, true) then
if pKey == "Riot Shield" or pKey == "Abysswalker" or pKey == "Veil" or pKey == "GUI Changer" then
return true
end
if pKey == "Always Vault" or pKey == "Never Block" then
return true
end
end
end
return false
end
isFeaturePremiumRestricted = function(key)
if type(key) ~= "string" then
return false
end
local c = premCache[key]
if c == nil then
c = premRaw(key) and true or false
premCache[key] = c
end
return c
end
end
function Crown.FeatureOK(key)
if not isFeaturePremiumRestricted(key) then
return true
end
return (Crown.IsPremium == true)
end
local function regOpt(key, initialVal, setter)
if Crown.DefaultSettings[key] == nil then
Crown.DefaultSettings[key] = initialVal
end
local finalVal = initialVal
local wasClamped = false
if finalVal == true and not Crown.FeatureOK(key) then
finalVal = false
wasClamped = true
end
Crown.Settings[key] = finalVal
if setter then
Crown.Setters[key] = setter
end
if ConfigManager.Configs[ConfigManager.Active] and ConfigManager.Configs[ConfigManager.Active][key] ~= nil then
local savedVal = ConfigManager.Configs[ConfigManager.Active][key]
if savedVal == true and not Crown.FeatureOK(key) then
savedVal = false
end
Crown.Settings[key] = savedVal
if setter then
pcall(setter, savedVal)
end
elseif wasClamped and setter then
pcall(setter, finalVal)
end
end
local saveTimer = nil
local function setOpt(key, val)
if val == true and not Crown.FeatureOK(key) then
val = false
toastMsg("Premium Required", "This feature is exclusive to Premium tier users.", "warning")
else
Crown._UserModifiedSettings[key] = true
end
Crown.Settings[key] = val
if ConfigManager.Active and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active][key] = val
if
Crown.IsPremium == true
and ConfigManager._PendingPremiumConfigs
and ConfigManager._PendingPremiumConfigs[ConfigManager.Active]
then
ConfigManager._PendingPremiumConfigs[ConfigManager.Active][key] = nil
end
end
if Crown.BindSyncTicker then
pcall(Crown.BindSyncTicker, key)
end
if ConfigManager.AutoSave then
if not saveTimer then
saveTimer = task.delay(0.35, function()
saveTimer = nil
ConfigManager.PersistToDisk()
end)
end
end
end
Crown.SetOptOnly = function(key, val)
pcall(setOpt, key, val)
end
Crown.ApplyOpt = function(key, val)
setOpt(key, val)
local st = Crown.Setters and Crown.Setters[key]
if st then
pcall(st, val)
end
end
Crown.ConfigManager = ConfigManager
function ConfigManager.PersistToDisk()
pcall(function()
if writefile then
ensureStorageFolder()
local configsToSave = ConfigManager.Configs
if
Crown._AwaitingStartupAuth
and Crown.IsPremium ~= true
and ConfigManager._PendingPremiumConfigs
then
local merged = {}
for cfgName, cfgTbl in pairs(ConfigManager.Configs) do
if type(cfgTbl) == "table" then
local copyTbl = {}
for k, v in pairs(cfgTbl) do
copyTbl[k] = v
end
local pendTbl = ConfigManager._PendingPremiumConfigs[cfgName]
if type(pendTbl) == "table" then
for pk, pv in pairs(pendTbl) do
if pv == true then
copyTbl[pk] = true
end
end
end
merged[cfgName] = copyTbl
else
merged[cfgName] = cfgTbl
end
end
configsToSave = merged
end
local payload = { Active = ConfigManager.Active, Configs = configsToSave }
writefile(CONFIGS_FILE, game:GetService("HttpService"):JSONEncode(payload))
writefile(
CONFIG_FILE,
game:GetService("HttpService")
:JSONEncode({ ActiveConfig = ConfigManager.Active, SavedAt = os.time and os.time() or tick() })
)
end
end)
end
function Crown.MigrateSpeedPct(cfg)
if type(cfg) ~= "table" then
return
end
if cfg["Speed Boost_PctFmt"] == true then
return
end
local n = tonumber(cfg["Speed Boost_Speed Multiplier"])
if n ~= nil then
cfg["Speed Boost_Speed Multiplier"] = math.clamp(math.floor((n - 1.0) * 100 + 0.5), 0, 900)
end
cfg["Speed Boost_PctFmt"] = true
end
function ConfigManager.LoadFromDisk()
ConfigManager._PendingPremiumConfigs = {}
pcall(function()
local read = readfile or (syn and syn.readfile)
local isf = isfile or (syn and syn.isfile)
if read and isf and isf(CONFIGS_FILE) then
local raw = read(CONFIGS_FILE)
local parsed = game:GetService("HttpService"):JSONDecode(raw)
if parsed and parsed.Configs and type(parsed.Configs) == "table" then
ConfigManager.Configs = parsed.Configs
if parsed.Active and ConfigManager.Configs[parsed.Active] then
ConfigManager.Active = parsed.Active
end
end
end
end)
for cfgName, cfgTbl in pairs(ConfigManager.Configs) do
if type(cfgTbl) == "table" then
Crown.MigrateSpeedPct(cfgTbl)
if cfgTbl["Auto Parry_Bind"] == "E" then
cfgTbl["Auto Parry_Bind"] = "None"
end
for k, v in pairs(cfgTbl) do
if Crown.PosKeyBlocked and Crown.PosKeyBlocked(k) then
cfgTbl[k] = nil
elseif Crown.IsPremium ~= true and v == true and not Crown.FeatureOK(k) then
ConfigManager._PendingPremiumConfigs[cfgName] = ConfigManager._PendingPremiumConfigs[cfgName] or {}
ConfigManager._PendingPremiumConfigs[cfgName][k] = true
cfgTbl[k] = false
end
end
end
end
if not ConfigManager.Configs["Default"] then
ConfigManager.Configs["Default"] = {}
end
if not ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Active = "Default"
end
end
do
local BLOCKED_POS_KEYS = { ["UI_Pos_MobileButton"] = true, ["UI_Pos_MainFrame"] = true }
Crown._SavedHudPositions = Crown._SavedHudPositions or {}
local function serializeHudUDim2(pos)
if typeof(pos) ~= "UDim2" then
return nil
end
return {
XScale = math.floor(pos.X.Scale * 10000 + 0.5) / 10000,
XOffset = math.floor(pos.X.Offset + 0.5),
YScale = math.floor(pos.Y.Scale * 10000 + 0.5) / 10000,
YOffset = math.floor(pos.Y.Offset + 0.5),
}
end
local function parseSavedHudUDim2(val)
if type(val) ~= "table" then
return nil
end
local xs = tonumber(val.XScale)
local xo = tonumber(val.XOffset)
local ys = tonumber(val.YScale)
local yo = tonumber(val.YOffset)
if xs and xo and ys and yo then
return UDim2.new(xs, xo, ys, yo)
end
return nil
end
local function resolveHudDefaultPos(defaultPos)
if type(defaultPos) == "function" then
local ok, res = pcall(defaultPos)
if ok and typeof(res) == "UDim2" then
return res
end
return nil
elseif typeof(defaultPos) == "UDim2" then
return defaultPos
end
return nil
end
function Crown.PosKeyBlocked(key)
return type(key) == "string" and BLOCKED_POS_KEYS[key] == true
end
function Crown.PosKeyDynamic(key)
if type(key) ~= "string" then
return false
end
return key:sub(-7) == "_MobPos" or key:sub(1, 7) == "UI_Pos_"
end
function Crown.SaveHudPos(posKey, frame, defaultPos)
if not posKey or BLOCKED_POS_KEYS[posKey] or not frame then
return
end
local defPos = defaultPos or frame.Position
Crown._SavedHudPositions[posKey] = { Key = posKey, Frame = frame, DefaultPos = defPos }
local activeCfg = ConfigManager.Active and ConfigManager.Configs[ConfigManager.Active]
local savedRaw = (activeCfg and activeCfg[posKey]) or Crown.Settings[posKey]
local savedUdim = parseSavedHudUDim2(savedRaw)
if savedUdim then
Crown.Settings[posKey] = serializeHudUDim2(savedUdim)
frame.Position = savedUdim
end
end
function Crown.PushHudPos()
for posKey in pairs(BLOCKED_POS_KEYS) do
Crown.Settings[posKey] = nil
end
for posKey, info in pairs(Crown._SavedHudPositions) do
if not BLOCKED_POS_KEYS[posKey] and info.Frame and info.Frame.Parent then
local packed = serializeHudUDim2(info.Frame.Position)
if packed then
Crown.Settings[posKey] = packed
end
end
end
end
function Crown.LoadHudPos()
for posKey in pairs(BLOCKED_POS_KEYS) do
Crown.Settings[posKey] = nil
end
for posKey, info in pairs(Crown._SavedHudPositions) do
if not BLOCKED_POS_KEYS[posKey] and info.Frame and info.Frame.Parent then
local savedUdim = parseSavedHudUDim2(Crown.Settings[posKey])
if savedUdim then
info.Frame.Position = savedUdim
else
local defUdim = resolveHudDefaultPos(info.DefaultPos)
if defUdim then
info.Frame.Position = defUdim
end
end
end
end
end
function Crown.DragHud(frame, extraHandle, opts)
if not frame then
return
end
local posKey = opts and opts.PosKey or nil
if posKey and BLOCKED_POS_KEYS[posKey] then
posKey = nil
end
local canBegin = opts and opts.CanBegin or nil
local isDragging = false
local activeInput = nil
local dragStart, startPos = nil, nil
local hasMoved = false
local clamping = false
local function clampHud()
if clamping then
return
end
local parent = frame.Parent
if not (parent and parent:IsA("GuiBase2d")) then
return
end
local ps = parent.AbsoluteSize
local fs = frame.AbsoluteSize
if ps.X <= 0 or ps.Y <= 0 or fs.X <= 0 or fs.Y <= 0 then
return
end
if fs.X > ps.X or fs.Y > ps.Y then
return
end
local cur = frame.AbsolutePosition - parent.AbsolutePosition
local nx = math.clamp(cur.X, 0, math.max(ps.X - fs.X, 0))
local ny = math.clamp(cur.Y, 0, math.max(ps.Y - fs.Y, 0))
if math.abs(nx - cur.X) > 0.5 or math.abs(ny - cur.Y) > 0.5 then
clamping = true
local p = frame.Position
frame.Position = UDim2.new(p.X.Scale, p.X.Offset + (nx - cur.X), p.Y.Scale, p.Y.Offset + (ny - cur.Y))
clamping = false
end
end
local function finishDrag()
if not isDragging then
return
end
pcall(clampHud)
isDragging = false
activeInput = nil
if hasMoved and posKey and not BLOCKED_POS_KEYS[posKey] then
local packed = serializeHudUDim2(frame.Position)
if packed then
setOpt(posKey, packed)
end
end
end
local function onInputBegan(input)
if
input.UserInputType ~= Enum.UserInputType.MouseButton1
and input.UserInputType ~= Enum.UserInputType.Touch
then
return
end
if canBegin and not canBegin(input) then
return
end
if isDragging then
return
end
isDragging = true
activeInput = input
dragStart = input.Position
startPos = frame.Position
hasMoved = false
input.Changed:Connect(function()
if input == activeInput and input.UserInputState == Enum.UserInputState.End then
finishDrag()
end
end)
end
frame.InputBegan:Connect(onInputBegan)
if extraHandle then
extraHandle.InputBegan:Connect(onInputBegan)
end
-- jaga overlay tetap di dalam layar (posisi tersimpan, ukuran berubah, rotasi layar HP)
pcall(function()
frame:GetPropertyChangedSignal("Position"):Connect(function()
pcall(clampHud)
end)
frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
pcall(clampHud)
end)
local par = frame.Parent
if par and par:IsA("GuiBase2d") then
par:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
pcall(clampHud)
end)
end
task.defer(function()
pcall(clampHud)
end)
end)
local dragConn = UserInputService.InputChanged:Connect(function(input)
if not isDragging or not activeInput then
return
end
if activeInput.UserInputType == Enum.UserInputType.Touch then
if input.UserInputType ~= Enum.UserInputType.Touch or input ~= activeInput then
return
end
elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
return
end
local delta = input.Position - dragStart
if delta.Magnitude > 1 then
hasMoved = true
end
frame.Position =
UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
pcall(clampHud)
end)
local dragEndConn = UserInputService.InputEnded:Connect(function(input)
if input == activeInput then
finishDrag()
end
end)
table.insert(Crown.Connections, dragConn)
table.insert(Crown.Connections, dragEndConn)
end
end
function ConfigManager.SaveActive(silent)
if not ConfigManager.Active then
return
end
if not ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active] = {}
end
Crown.PushHudPos()
local targetCfg = ConfigManager.Configs[ConfigManager.Active]
for k in pairs(targetCfg) do
if Crown.PosKeyBlocked(k) or (Crown.PosKeyDynamic(k) and Crown.Settings[k] == nil) then
targetCfg[k] = nil
end
end
for k, v in pairs(Crown.Settings) do
if not Crown.PosKeyBlocked(k) then
targetCfg[k] = v
end
end
ConfigManager.PersistToDisk()
if not silent then
toastMsg("Configs", "Config '" .. ConfigManager.Active .. "' saved successfully.", "success")
end
end
function ConfigManager.ApplyConfig(name)
local cfg = ConfigManager.Configs[name]
if not cfg then
return
end
ConfigManager.Active = name
Crown.MigrateSpeedPct(cfg)
for k in pairs(cfg) do
if Crown.PosKeyBlocked(k) then
cfg[k] = nil
end
end
for k in pairs(Crown.Settings) do
if Crown.PosKeyBlocked(k) or (Crown.PosKeyDynamic(k) and cfg[k] == nil) then
Crown.Settings[k] = nil
end
end
for k, defVal in pairs(Crown.DefaultSettings) do
if cfg[k] == nil then
local resetVal = defVal
if resetVal == true and not Crown.FeatureOK(k) then
resetVal = false
end
Crown.Settings[k] = resetVal
local setter = Crown.Setters[k]
if setter then
pcall(setter, resetVal)
end
end
end
for k, v in pairs(cfg) do
if not Crown.PosKeyBlocked(k) then
if v == true and not Crown.FeatureOK(k) then
ConfigManager._PendingPremiumConfigs[name] = ConfigManager._PendingPremiumConfigs[name] or {}
ConfigManager._PendingPremiumConfigs[name][k] = true
v = false
cfg[k] = false
end
Crown.Settings[k] = v
local setter = Crown.Setters[k]
if setter then
pcall(setter, v)
end
end
end
Crown.LoadHudPos()
ConfigManager.PersistToDisk()
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
toastMsg("Configs", "Loaded config '" .. name .. "'.", "info")
end
function ConfigManager.ImportJson(rawJson, customName)
if not rawJson or type(rawJson) ~= "string" or rawJson:match("^%s*$") then
toastMsg("Configs", "Please provide a valid JSON string.", "error")
return false
end
local cleanJson = rawJson
:gsub("^%s*```json%s*", "")
:gsub("^%s*```%s*", "")
:gsub("%s*```%s*$", "")
:gsub("^%s+", "")
:gsub("%s+$", "")
local success, parsed = pcall(function()
return game:GetService("HttpService"):JSONDecode(cleanJson)
end)
if not success or type(parsed) ~= "table" then
toastMsg("Configs", "Invalid JSON format. Failed to parse.", "error")
return false
end
local targetSettings = nil
local targetName = (customName and customName:gsub("^%s+", ""):gsub("%s+$", "")) or nil
if targetName == "" or (targetName and targetName:sub(1, 1) == "{") then
targetName = nil
end
if parsed.Configs and type(parsed.Configs) == "table" then
local activeKey = parsed.Active
if activeKey and parsed.Configs[activeKey] and type(parsed.Configs[activeKey]) == "table" then
targetSettings = parsed.Configs[activeKey]
if not targetName then
targetName = activeKey
end
else
for k, v in pairs(parsed.Configs) do
if type(v) == "table" then
targetSettings = v
if not targetName then
targetName = k
end
break
end
end
end
else
targetSettings = parsed
end
if not targetSettings or type(targetSettings) ~= "table" then
toastMsg("Configs", "No configuration data found in JSON.", "error")
return false
end
if not targetName or targetName == "" then
local base = "Imported"
local idx = 1
targetName = base
while ConfigManager.Configs[targetName] do
idx = idx + 1
targetName = base .. "_" .. tostring(idx)
end
end
Crown.MigrateSpeedPct(targetSettings)
local sanitized = {}
for k, v in pairs(targetSettings) do
if not Crown.PosKeyBlocked(k) then
if v == true and not Crown.FeatureOK(k) then
v = false
end
sanitized[k] = v
end
end
ConfigManager.Configs[targetName] = sanitized
ConfigManager.Active = targetName
ConfigManager.ApplyConfig(targetName)
ConfigManager.PersistToDisk()
toastMsg("Configs", "Imported & loaded config '" .. targetName .. "'.", "success")
return true
end
function ConfigManager.CreateConfig(name)
local cleanName = name:gsub("^%s+", ""):gsub("%s+$", "")
if cleanName == "" then
toastMsg("Configs", "Please enter a valid config name.", "error")
return false
end
if (cleanName:sub(1, 1) == "{" and cleanName:sub(-1) == "}") or cleanName:find('"') then
return ConfigManager.ImportJson(cleanName)
end
if ConfigManager.Configs[cleanName] then
toastMsg("Configs", "Config '" .. cleanName .. "' already exists.", "error")
return false
end
Crown.PushHudPos()
local newCfg = {}
for k, v in pairs(Crown.Settings) do
if not Crown.PosKeyBlocked(k) then
newCfg[k] = v
end
end
ConfigManager.Configs[cleanName] = newCfg
ConfigManager.Active = cleanName
ConfigManager.PersistToDisk()
toastMsg("Configs", "Created & activated config '" .. cleanName .. "'.", "success")
return true
end
function ConfigManager.RenameConfig(newName)
local cleanName = newName:gsub("^%s+", ""):gsub("%s+$", "")
if cleanName == "" then
toastMsg("Configs", "Please enter a new name.", "error")
return false
end
if cleanName == ConfigManager.Active then
toastMsg("Configs", "Name is identical to current.", "info")
return false
end
if ConfigManager.Configs[cleanName] then
toastMsg("Configs", "A config named '" .. cleanName .. "' already exists.", "error")
return false
end
local oldName = ConfigManager.Active
ConfigManager.Configs[cleanName] = ConfigManager.Configs[oldName]
ConfigManager.Configs[oldName] = nil
ConfigManager.Active = cleanName
ConfigManager.PersistToDisk()
toastMsg("Configs", "Renamed '" .. oldName .. "' to '" .. cleanName .. "'.", "success")
return true
end
function ConfigManager.DeleteConfig(name)
name = name or ConfigManager.Active
local count = 0
for _ in pairs(ConfigManager.Configs) do
count = count + 1
end
if count <= 1 then
toastMsg("Configs", "Cannot delete the only remaining config.", "error")
return false
end
local deletedName = name
ConfigManager.Configs[deletedName] = nil
for k in pairs(ConfigManager.Configs) do
ConfigManager.Active = k
break
end
ConfigManager.ApplyConfig(ConfigManager.Active)
ConfigManager.PersistToDisk()
toastMsg(
"Configs",
"Deleted '" .. deletedName .. "'. Switched to '" .. ConfigManager.Active .. "'.",
"success"
)
return true
end
function ConfigManager.ResetToFactory()
local prevAutoSave = ConfigManager.AutoSave
ConfigManager.AutoSave = false
pcall(function()
local del = delfile or (syn and syn.delfile)
local isf = isfile or (syn and syn.isfile)
if del and isf then
if isf(CONFIGS_FILE) then
del(CONFIGS_FILE)
end
if isf(CONFIG_FILE) then
del(CONFIG_FILE)
end
end
end)
ConfigManager.Configs = { ["Default"] = {} }
ConfigManager._PendingPremiumConfigs = {}
Crown._UserModifiedSettings = {}
ConfigManager.Active = "Default"
ConfigManager.SurvivorConfig = nil
ConfigManager.KillerConfig = nil
for k in pairs(Crown.Settings) do
if Crown.DefaultSettings[k] == nil then
Crown.Settings[k] = nil
end
end
for k, defVal in pairs(Crown.DefaultSettings) do
local resetVal = defVal
if resetVal == true and not Crown.FeatureOK(k) then
resetVal = false
end
Crown.Settings[k] = resetVal
local setter = Crown.Setters[k]
if setter then
pcall(setter, resetVal)
end
end
if Crown.SetMenuToggleKey then
pcall(Crown.SetMenuToggleKey, Crown.DefaultSettings["Menu_ToggleKey"] or "K")
end
Crown.LoadHudPos()
ConfigManager.AutoSave = prevAutoSave
ConfigManager.PersistToDisk()
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
if Crown.RefreshConfigsUI then
pcall(Crown.RefreshConfigsUI)
end
toastMsg("Configs", "Factory reset complete. All settings restored to default.", "warning")
end
-- must be set BEFORE loading: otherwise every saved "on" premium feature is loaded as off
Crown.IsPremium = true
ConfigManager.LoadFromDisk()
-- sub switches remember the user's choice under "want:" keys, which no control registers
for k, v in pairs(ConfigManager.Configs[ConfigManager.Active] or {}) do
if type(k) == "string" and k:sub(1, 5) == "want:" then
Crown.Settings[k] = v
end
end
Crown.SubscriptionStatus = "Premium Tier"
Crown.ExpiryDays = "Lifetime"
Crown.ActiveLicense = "HR-FREE-UNLOCK"
Crown.Username = (LocalPlayer and LocalPlayer.DisplayName) or "Operator"
Crown.AccountTag = (LocalPlayer and ("@" .. LocalPlayer.Name)) or "@Guest"
Crown.UserId = (LocalPlayer and LocalPlayer.UserId) or 0
Crown.SessionId = "#" .. tostring(math.random(100000, 999999))
Crown.Executor = sniffExecutor()
local uiUpdateCallbacks = {}
function Crown.OnUiRefresh(fn)
table.insert(uiUpdateCallbacks, fn)
end
function Crown.PingUiRefresh()
for _, fn in ipairs(uiUpdateCallbacks) do
pcall(fn)
end
end
local CROWN_PREMIUM_FILE = "HR_CrownPremium.json"
local SERVER_API_URL = "http://127.0.0.1:9"
local OFFICIAL_BUILD_ID = "HRC_BUILD_14"
local sessionKey = tostring(math.random(100000, 999999)) .. tostring(tick())
local activeSessionToken = nil
local activeSessionTs = nil
local activeHooksTable = {}
local function getHWID()
local hwidFunc = gethwid or get_hwid or (syn and syn.get_hwid)
if hwidFunc then
local success, id = pcall(hwidFunc)
if success and id then
return tostring(id)
end
end
return (LocalPlayer and LocalPlayer.Name) or "RobloxPlayer"
end
local function getRequestFunction()
return (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
end
function Crown._OnUnlock()
Crown._AwaitingStartupAuth = false
if Crown.IsPremium ~= true then
return
end
local pending = ConfigManager._PendingPremiumConfigs
if pending then
for cfgName, keys in pairs(pending) do
local targetCfg = ConfigManager.Configs[cfgName]
if type(targetCfg) == "table" and type(keys) == "table" then
for k, v in pairs(keys) do
if v == true and Crown.FeatureOK(k) then
targetCfg[k] = true
end
end
end
end
ConfigManager._PendingPremiumConfigs = {}
end
local activeCfg = ConfigManager.Active and ConfigManager.Configs[ConfigManager.Active]
local modified = Crown._UserModifiedSettings or {}
for k, defVal in pairs(Crown.DefaultSettings) do
if isFeaturePremiumRestricted(k) and Crown.FeatureOK(k) then
local savedVal = activeCfg and activeCfg[k]
if savedVal ~= nil then
if not modified[k] or savedVal == true then
Crown.Settings[k] = savedVal
local setter = Crown.Setters[k]
if setter then
pcall(setter, savedVal)
end
end
elseif defVal == true and not modified[k] then
Crown.Settings[k] = true
local setter = Crown.Setters[k]
if setter then
pcall(setter, true)
end
end
end
end
if activeCfg then
for k, v in pairs(activeCfg) do
if isFeaturePremiumRestricted(k) and Crown.FeatureOK(k) and v == true and not modified[k] then
Crown.Settings[k] = true
local setter = Crown.Setters[k]
if setter then
pcall(setter, true)
end
end
end
end
if Crown.SyncBadges then
Crown.SyncBadges()
end
end
function Crown.CheckKey(rawInput, metaData, callback, silent)
do
local adminTry = ""
if type(rawInput) == "string" then
adminTry = string.upper((rawInput:gsub("%s+", "")))
elseif type(rawInput) == "table" and type(rawInput.key) == "string" then
adminTry = string.upper((rawInput.key:gsub("%s+", "")))
end
if adminTry == "ADMIN481" then
Crown._CtrlUnlocked = true
Crown.IsPremium = true
Crown.SubscriptionStatus = "Admin Tier"
Crown.ExpiryDays = "Lifetime"
Crown.ActiveLicense = "ADMIN481"
_G.Crown_IsPremium = true
Crown._OnUnlock()
pcall(function()
if writefile then
writefile(LICENSE_FILE, game:GetService("HttpService"):JSONEncode({ key = "ADMIN481", tier = "Admin Tier", expiry = "Lifetime", is_active = true }))
end
end)
if not silent then
toastMsg("Authentication", "Admin access unlocked.", "success")
end
if callback then
task.spawn(callback, true)
end
return true
end
if callback then
task.spawn(callback, true)
end
Crown.IsPremium = true
Crown.SubscriptionStatus = "Premium Tier"
Crown.ExpiryDays = "Lifetime"
Crown.ActiveLicense = "HR-FREE-UNLOCK"
_G.Crown_IsPremium = true
Crown._AwaitingStartupAuth = false
return true
end
end
function Crown.DropKey()
Crown._AwaitingStartupAuth = false
ConfigManager._PendingPremiumConfigs = {}
Crown._UserModifiedSettings = {}
Crown.IsPremium = true
Crown.SubscriptionStatus = "Premium Tier"
Crown.ExpiryDays = "Lifetime"
Crown.ActiveLicense = "HR-FREE-UNLOCK"
_G.Crown_IsPremium = true
for pKey in pairs(PREMIUM_FEATURE_KEYS) do
if Crown.Settings[pKey] == true then
Crown.Settings[pKey] = false
local setter = Crown.Setters[pKey]
if setter then
pcall(setter, false)
end
end
end
if Crown.ToggleRiotShield then
pcall(Crown.ToggleRiotShield, false)
end
if Crown.ToggleGuiChanger then
pcall(Crown.ToggleGuiChanger, false)
end
if Crown._DemandSync then
pcall(Crown._DemandSync)
end
pcall(function()
local delfile = delfile or (syn and syn.delfile)
if delfile then
if isfile and isfile(LICENSE_FILE) then
pcall(delfile, LICENSE_FILE)
end
if isfile and isfile(CROWN_PREMIUM_FILE) then
pcall(delfile, CROWN_PREMIUM_FILE)
end
end
if writefile then
pcall(writefile, LICENSE_FILE, "{}")
pcall(writefile, CROWN_PREMIUM_FILE, "{}")
end
end)
Crown.PingUiRefresh()
toastMsg("Authentication", "License unlinked. Reverted to Free Tier.", "info")
end
function Crown.RestoreKey()
Crown.IsPremium = true
Crown.SubscriptionStatus = "Premium Tier"
Crown.ExpiryDays = "Lifetime"
Crown.ActiveLicense = "HR-FREE-UNLOCK"
_G.Crown_IsPremium = true
Crown._AwaitingStartupAuth = false
pcall(Crown.PingUiRefresh)
end
Crown.IconAssetId = "115710837244017"
Crown.IconUrl = "rbxassetid://" .. Crown.IconAssetId
do
Crown.SetupEmbeddedLogo = function()
local HR_LOGO_B64 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAABgFBMVEX///////7//v7+/v/+/v7+/v39/v7+/f79/P38/Pz7+/v6+/r7+vz6+fr49/n49Prz8/Xz8PX27Prs6+7p5+vs5O/k5Obs3vHg3+Pd2+HZ193d0uTT0dbwxPrSydvLyc/Hws3DvcrhsvfGsti7uMC8rsqzsbitqLXWm/m2nM7Bh+ynobCin6imkLydmaKZlZ+XkaGRjpeQi5mRhqCGgo3Ec/arctyEe4+HcKC6X/a2SfuVWsaXRdh0cXpvaXdtYXlgXWReVWlkSH5IRkqsMf2WLOWnGf2PGeVpMpNlJJhuFbFXFIo+NEgvLTM0IEcgHiI3EV0hFC0UEhaJBvVlBr5NBpJAB202Bl0rBVAgBjUgAjcQCBgPBBoHBQkGAwkOARkFAQgEBAQEAwQDAwMDAwIDAgQCAgIDAQUCAQQCAQMCAQIBAQIBAQEBAQAAAQAsAGYTADUIABsGAAwDAAwDAAQDAAMCAAMCAAIBAAkBAAIBAAEBAAAAAAgAAAMAAAEAAAAH62jXAAAR7klEQVR42s1biSNibds/37yeT3zINlnblEIlETKJTCa0SA05pZKMzkhSp76ac251/+vvdZ9CKGSb55pF67l+177cB4UJZXBzQi2/8ZJr3T6i8F8m6uWg3yj9qwCgj5YfPQSAmrFGHwWLeoovauY5TV9t3SOp5wX+NCdELXkAuo1f9AYPaOyEHyk+Qo010IxnhryDXoPssjUf+OT4Qy0korezaKzZlgCgz4mCViVEr4aK8Meb4MXqpD6NU5NXqXeNrJboMvMkgM9Kxv+iKHgll/RfTkSXGf5tCqJaMwB6+FqB5dLow32gKaqLS//C73QTZ0EfCqBKp2VLvwefvaVxpd6QU3AqE/o6YYgm3zIhUK/3X4xPcgZKtbSBz17BHz0JoLlIl3UWT5S/d1Eqq8GPk3cvVlrsVqmW083pzacvcGiMGnYsGCyxdLr2bT7ZUBbUPIxaM0EGB6I4fSr0dqnk0STVod/+vmD4nkhVkxK8E40/YsZXuHOBihzH8fxboiCdCpjs8CORRplfeIOixi2r9ILF4MUpjNInwP67m0nVy59OnZ0lmHg+z7K5HMuyMaZQ4t8QhqfYQ6kdFUG6ZNLR0/v9ymFY8J9XmUbWl6xHt8mZ586ZIvy8zmXDdDB4cHAQvLrKZnMsU+TRq/PAKTZRlHwtQLgksYZSh+amN+ARwmfe5bGp1V18LnyOO+eEn0e737etS4uLM1OEFldWXQc0QOCeiYLmlEz7JB19Jk8CEJxgNdVrmpxch0dpPrqhmrFun58jXKnaORoKbq+uLC4urqx8A9rc3Py2sggPN/fpXLzYAoD7tSCBbV9G4eqniRPs6BRRXycnp304cXZ2gj1LVj+uGoMN7e24XDvuvV2/PxIJhcAGbtcWwfDtx5bTeZCLc0/PBc0wgPOnA6OULkqeOCQd3Z0SmUoFTgjkNVi3iQE4NhI+3KND7G1qKBO6zmeDrm+ghKWdfUDA8i2agL/zAltfz7jZvqahBOofmphQWTYc6wYrUQDPRiLHVd4p5uw8lUpfcKWL1DnDxJkK615ZWVmc+h7cDOaZSqP9QFPi6r1AMd5HWHcNyzWzJqNuUqWamppZsm5v8xzCRUHo8xJfeTAUVjgmXt5bAX+c2A3+yMa5JgBQg7xYKeLIbYL5hc3y8XGtzeHz+YEiR0cBn2PdYrVaayFQn2vQvXa2GMPbEAxSQ96184d5OB2jpg4AqePwkONqV0qee0yOALu7bQVZpCtO58/9g6ss6/NsH1X4Z3yJSe9OwZeGvPSPXKFS7wNPFQIGl90uhq9zhkjQ5dzcXLVaLZadg4N9ga6y8czl6R39+vUrmUxdXKTSQDdf5gpHMxNSaf96zkWXuYYAHiHhGRxxOSN3XhAPH+y73HSELdfqQybzizh+8DD7RP6o5fLf0WkpADDjnb2qvajnQq9YKO9tOYOghhqcCE2Hq/5QSUIySJQwU8PG+h33yOPZ3d31+v2+QOAIaqfQw/FHqqGhIbG58jyAGr/fuR2n08UVbjQTZ4nQXuOsVq1WK5XqABvCAbPZZjYZtYoBcXd7NTjbxX1fh2WKSY1Wv2BZtlk8pGtBoAjfUH9/f5etvE1Xcxb1lPlRMZ4Pr26ubGYvS3UvF0+wjerr7evrG+gZP8n+iKSXqYG+gUHJyLhAcrlcoQTOc/PLtrU1u92+4XBYvIIVTrBd3C/uFzmuXWFiVPTkhgQxsZx75cfq0q0BaoZMn4z3DkuAhnv1mHa6zrCmWzIoGR4eGQX2CqVardFq9bPGebN52WYDCBsbGxYfIOATv9VfxF3tw4GQKydcEz1hAj7OZq1TLutwkL2oDy8EeuwZAIYAQGzDbqfTnfFJevoGBgYBxA0GDajAaJq/RbBuOUqnoF50iUTdlBG7dyrMM6mYi+WvZmb2Fih1PnkvvBFUIYqwBwADDuxy/nQeYkdHd3dPb2+fAGJ4tIqBQKgqYR1UYONT0bia6hSJerx/tmm+hJ70Af4s755Y2FVT/zFnTvADACaqyn94xBf/8RMohNeoboJBDK4B3iBAAEvoiB2WwRXW179b1qPYTnX80wUK2Nv+wzyuhpd3LST0FzmLdMMjoXooeyVxH0CqoqQEQYcH1Wm/kwDYP8KzVI3+R9TRLe4bkAAG0IKuimAdEEz6fANtIlGbxBe30uj86XKc4ncN/jUoOG0iL2T/+v1iCgcGugeImCN9IAsBsP/zIBlVg1kGvwo0NDQ2JpMpJ7W6uYUbBJZJR0xJdbZ1UhvgAeWaApqagGf8fj0lEomoAR9O1W+t0Sm4gKDoweFeO94WAOzv0zgWACLlyX8kUBQoFottkHBcXrao7NgI/LspEw6tRpiLpzel/Bn2jFKd7YBXnoAYqECbRagixLKN6u3pIQ7X58WrNQDBNNc4BbNz+rmF5QXgb4YLdlOaKGvdw8wzLVky7e0B9bcBgFl88rAv1YHDdYHT94wEjjZvNJD5DWUnmSKUTgsVCOgE++c0Ov2CQWYH2B3AXxGobLsr8fquuJEJTgBuT1s7AbB2Aqpkj2vERqMnR6NUBzhTRw+lwX4XMIeGO5g9qaNE4jQhlETsUcjBESdlDoF/FyUP4O2dcpx/oi0nMXCZYNRtnaCAf9q6faSxp6+urqCrv6KzuTykoTZRe3u7qIcyP7eg2RgehXCUyb0gUIeok1ID/+3rONf0yOYm11V8A5QINAA+uLa2ZrFYl6C3X1xaggZgzW6kRO0Ara2DcmDH2g3Zbx+trZPUR8qhuUsyMir7qglUwP86RJQ+CvzzdVPBQydEt2aGjNEOFmhroxqQ6Evb/7YBuF5fVEI9SeCoA70mHIAE2E1RZhzf3rkWxqV7ANDDNSTkOhIxArV3PaDu7i4ReEA7KHQ87u3u7O7qJC93dsGj/xOeEqr+D45KSewkoLq7KIkD+7eDlTj37HCK+GR0HPysre3LU9KBRkFRncRVhX/EY4RH4B9tX8i3/wGptQG81gP5lNL48K6LxlX+6GkfSGJvTzuI2QnJ/Y5676jWDKxVFUVs1f5PTWH/EZ5DjHSIiNR2HNBSUP/61jDkvwiOV5osKFB9RYC2oX2AsBgg2VUiqVUeqD0jI6MCCX3HuAcrqZ7uzg4gonD4v2YkwC3u7aXaZwPYLqmJ798JXvNMsw0JepBqZiXjozVeo6MjN3THnHQ9ckUgMDIwQJD29fX2isXivnrqohQO7BPEH7FjJugOYZJ/L5tuSlHd9jWgFkiplAP7wa/QxcHl+/uHhqDrkkOVkyug3Mv12AM4R0dIWSQwh8WCqqBQwp9BtQNj2wAlpvrMAUy7aVzXVtUtaqgHRzjQ60L76FEb9XqdTqtRO6ClWye1lNAGNLpex6BCDU2XWqMw47VxAKmQy0d1pBAFbH0wMlVVNqx3eOzydnF7j94HYwTN3vbODU/N7tIA4nA8gm1687xpzmjUmDC+zudzhPL5P8IgYO/TCKRVOrBJDSA1avW4DRdzxxibB5RgGgHEqERMicXdei9maRreKjY57KXuP8+UMBtmE6b5ZbPZPD+vXD+lg4dAMAuEYOqNnZ4kjRItkE6nV3t/QecJmtLq5I70Cb0fjGGTRK1QKOQyGbjJ6ECXGub2CJnTS8+u6Wq1nsPHoC2f3gYVHCDIPPj+3u2SP1OO63V6QrqoT2MyGY2z+lk1abqD+wcJbBzVgFWIWWSy0b4RL44y9aP1Yx3czwMwBAfZJO8QACwvG1QRmGW4UonjSnyadAPQEA+rQerZWaPehB1as8kEpprVwuTD4YOfB4mEflSrFiCAHsa6Br04waOnjnHvASjhY3cEJ7B5vgpg2nCdftgLOL7qoOOfNZp0a+k1/bxpHv4CFuj5uQIgwFGNTDcJRCDIxsRDuzhReemxHV9id0IwsUX1MFGAC1hU6zd70RsXPcHLX0HlRuPcvBZ80DhPyKxbI01LCcehN4QQVug0GgJBpVLJ+sd2ywn+ZUc2fKEMEyPzC3vVc3Nz8/MLCxO70I/W7VsRzCTaMTCAcc40r/NFtSYBwLxWmPxKBczvOwGBUqnTaokWJmsIYtBhPA8A0qR7B5IF5GEF5ABgY5iOVFdDt3kjjY9kiioAkxF7NfMCzmUD9K1FUHTkYJ8M0j75pEGrnZ6eJggmhmS71zG+6R7mDkABH26xRR5k0ctIntHqVJZ6C9Sq1NdJEoKzJr0N2wHA3MLCgmEhBpN2Jgy9GRsiCLxyg0DThKakKpqN8018IHNbC4qF7NYhKAC6/vFRmUyhVE5O3JwEoLtWcaMfJm6tTj+nhS5XC6aa0xmWvThzHAT7R8CBaCcMat7Rewim6Fys1GQCu0nFfDzvclUKQtcvHpYMw1yhUtXWjqiuUZnvB9OCdmY1XqyDZK1d2PBhHD6AzjgLWgQ7HjqdNHaM3SGYmZFOXd3tRhufHSPmT3CTxsylMPjBsP91aKx/mnnYcybLk0MqlZIg0EQDCo3OBqkOhHf+3A8T9oIlg86tUB2CpaWlGekMIOAyqMHZe60WlOLZH1v53xV8mY7JoX+C0tc1vXuZun9aAOYZ6h8aEww0iz1znhN8Tbu2nE4XsC9ywjVBi26CwF5FQPhXERzHi5VmJkCIybs33aRekmYI+hkx1b/+RwiBeo1BhKpAp+ACxll7GkpoaGd1c3OTsP//206TL1QAQQRiSaWqsl9aWlmULl1FWK4xAIhvjsn+AAucEzdbgwa6jVJ688z542YxzrJQFCtElIrfbf22srIKuQsXi3UnM1yh6HJusTjqMCknpmYEADUERdREA8V8cNMZxiWEzrCmrYcS245pusA3SN6ZNBREsLT/uxXkWrFC6gb29xVV4lhA4Aa9nDhmZRMzK0DfBATxVGMAPJNzfXNCFoZMExikKIUnexjCj/jz/PnZWZms44D7DJDVE8X4vPQoxXCIyQZd+y6CIWCfnpgiBwZVBFzDKODjudVN5yH4Dxm9u81HYZrB3J3P8hWeK56dnTFk505WtISW1smS/vyi0YZLWOuy4aDLdQAYvPMqgLA5JV0FBHwjDXDxLDiTqxznElg/7mHDxzc1HKZyrlhkmFiMZXPZ8N52VfQZlWEjALo+b1pmSgVhtxuh3e5gpBxYn55aJAjoY4ZvAuAbUUG8GFiLlsGsHOHMFQuFeDzGHueyMJ26yXJ6CphPTU3bvOAHZ+fPHIyWCiQ0jsPBYDif2wAIjRBUTRDLWlc2nVuH11C4/sQu4kwcGIPQVdbBA9fqzNTExAQ5d5pQLTgCZIORfsmRK/+7IBzg0OFczmGYkkpXs2ydc990xSUmvLO4uQkJhY7kWKEFFThfHRy4fqwCcOjLpdKJCalUNWcH7vgs+fJbXSsc0QMbifzJeaxS6U6O5R7NBcUyfQUqIBC2XDtut3vH5VpdXV1ZnJoA3sJAQDa8sjmHwP003epJO18ihxWxcn7PKt0u33NEigR3iQu59xarCJzC0RY5bQN1g8xS6VC/WNQ1pDRXuSfSje6peu7cGZhUKhwTw/m9pT2cepwH8q5g1roIjvgDSIBAMJDDDVDBkMJk9wnH5a3Lfu/9S55JYNYdLnEPMyHHhF006GdFOF+s6YCwn1AZlh0+knxgKLh44V0BjW/kqL11liHHT5WH5bhwTW+582U/BPoqyZwrkMAtlu8ePwwVfyLhUCjC8u904xDfaEGBwAhhl8udJcNX9CgQOIqSR2U2G6YP6fBx/HU3jaFnjiDv1nSXUEQL+UMXYAgCw3CYpg8Pg0B0uHpc1+Q47B3uLrtrSovx8nUufEiO2cne75AO1Q5Aeb7yumtnnvXK+7MhXyqQozxy0lu5Cd8SV/kAqZsvqcg9B0yhUGAKTJHjXxhkL72Jp2lXjJ49OvxIet87KtGHAMj8mzSQaSIperVmqI9UemOvQq8DgF7wAdSyI6BXagA1eope5ZBUC9Ii/NSy52+EIXqHb3zurd0I/2UALzABalUU9EYdUB9k7BY1gFqrs+gdHeGzf8vmk50QvTsA9OKPoBY1gN7d/uhfYILHwXr5AgCf6oK46e8bPlfpW+iNLx+VrmbnBehF6e4pJ3tFg0y92gDofTII9Ykh3zIAhD4hRKi/GwOt/37Bu1uE+ovmbxCGT22bMu8CAj0N4E0zGnoPH/h0H/z7Tel/AVCsO+AewMuUAAAAAElFTkSuQmCC"
local b64rev = {}
local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
for i = 1, #b64chars do
b64rev[b64chars:byte(i)] = i - 1
end
local function b64decode(s)
local out = {}
local buf, bits = 0, 0
for i = 1, #s do
local b = s:byte(i)
if b == 61 then
break
end
local v = b64rev[b]
if v then
buf = buf * 64 + v
bits = bits + 6
if bits >= 8 then
bits = bits - 8
out[#out + 1] = string.char(math.floor(buf / 2 ^ bits) % 256)
buf = buf % (2 ^ bits)
end
end
end
return table.concat(out)
end
Crown.IconEmbeddedData = b64decode(HR_LOGO_B64)
local LOGO_PATH = "HR_Crown_logo.png"
pcall(function()
if not (writefile and getcustomasset) then
return
end
if not Crown.IconEmbeddedData or #Crown.IconEmbeddedData == 0 then
return
end
writefile(LOGO_PATH, Crown.IconEmbeddedData)
local okA, assetId = pcall(getcustomasset, LOGO_PATH)
if okA and assetId and tostring(assetId) ~= "" and tostring(assetId) ~= "nil" then
Crown.IconAssetId = tostring(assetId)
Crown.IconUrl = tostring(assetId)
Crown.IconEmbeddedLoaded = true
end
end)
end
pcall(Crown.SetupEmbeddedLogo)
end
Crown.attachLogoImage = function(parent, padPx, zIdx, cornerFrac, fallbacks)
if not parent then
return nil
end
local holder = Instance.new("CanvasGroup")
holder.Name = "LogoImageHolder"
holder.BackgroundTransparency = 1
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.new(0.5, 0, 0.5, 0)
holder.Size = UDim2.new(1, -(padPx or 0), 1, -(padPx or 0))
holder.GroupTransparency = 1
holder.ZIndex = zIdx or 63
holder.Parent = parent
local holderCorner = Instance.new("UICorner", holder)
holderCorner.CornerRadius = UDim.new(cornerFrac or 0, 0)
local img = Instance.new("ImageLabel")
img.Name = "LogoImage"
img.BackgroundTransparency = 1
img.Size = UDim2.fromScale(1, 1)
img.Image = Crown.IconUrl
img.ImageTransparency = 1
img.ScaleType = Enum.ScaleType.Fit
img.ZIndex = (zIdx or 63) + 1
img.Parent = holder
task.spawn(function()
local t0 = os.clock()
local loaded = false
while os.clock() - t0 < 8 do
local okC, isL = pcall(function()
return img.IsLoaded
end)
if okC and isL then
loaded = true
break
end
if not holder.Parent then
return
end
task.wait(0.25)
end
if loaded then
img.ImageTransparency = 0
local faded = false
pcall(function()
local ts = game:GetService("TweenService")
local ft = ts:Create(
holder,
TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
{ GroupTransparency = 0 }
)
ft:Play()
faded = true
end)
if not faded then
holder.GroupTransparency = 0
end
for _, fb in ipairs(fallbacks or {}) do
pcall(function()
if fb then
fb.Visible = false
end
end)
end
else
pcall(function()
holder:Destroy()
end)
end
end)
return holder, img
end
local function buildCrownBadge(parent, baseY, scaleF)
local crown = Instance.new("Frame")
crown.Name = "CrownBadge"
crown.AnchorPoint = Vector2.new(0.5, 0)
crown.BackgroundTransparency = 1
crown.BorderSizePixel = 0
crown.Size = UDim2.new(0, 20 * scaleF, 0, 11 * scaleF)
crown.Position = UDim2.new(0.5, 0, 0, baseY)
crown.ZIndex = 131
crown.Parent = parent
local silver = Color3.fromRGB(234, 240, 244)
local gem = Color3.fromRGB(160, 190, 255)
local base = Instance.new("Frame")
base.AnchorPoint = Vector2.new(0.5, 0)
base.Position = UDim2.new(0.5, 0, 0, 8 * scaleF)
base.Size = UDim2.new(0, 16 * scaleF, 0, 3 * scaleF)
base.BackgroundColor3 = silver
base.BorderSizePixel = 0
base.ZIndex = 132
base.Parent = crown
local baseC = Instance.new("UICorner")
baseC.CornerRadius = UDim.new(0, 1.5)
baseC.Parent = base
local function spike(w, h, x, y)
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0)
f.Position = UDim2.new(0.5, x * scaleF, 0, y * scaleF)
f.Size = UDim2.new(0, w * scaleF, 0, h * scaleF)
f.BackgroundColor3 = silver
f.BorderSizePixel = 0
f.Rotation = 45
f.ZIndex = 132
f.Parent = crown
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, 1)
c.Parent = f
return f
end
spike(4.5, 4.5, -5.5, 4)
spike(4.5, 4.5, 5.5, 4)
spike(5.5, 5.5, 0, 1)
local gemF = Instance.new("Frame")
gemF.AnchorPoint = Vector2.new(0.5, 0)
gemF.Position = UDim2.new(0.5, 0, 0, 2.6 * scaleF)
gemF.Size = UDim2.new(0, 3.4 * scaleF, 0, 3.4 * scaleF)
gemF.BackgroundColor3 = gem
gemF.BorderSizePixel = 0
gemF.ZIndex = 133
gemF.Parent = crown
local gemC = Instance.new("UICorner")
gemC.CornerRadius = UDim.new(1, 0)
gemC.Parent = gemF
return crown
end
local MobileButton = Instance.new("TextButton")
MobileButton.Name = "CrownMobileToggle"
MobileButton.Size = UDim2.new(0, 84, 0, 84)
MobileButton.Position = UDim2.new(0, 14, 0.45, 0)
MobileButton.BackgroundColor3 = Palette.SidebarBg
MobileButton.BorderSizePixel = 0
MobileButton.AutoButtonColor = false
MobileButton.Font = Enum.Font.GothamBlack
MobileButton.Text = ""
MobileButton.TextColor3 = Palette.TextActive
MobileButton.TextSize = 18
MobileButton.ZIndex = 120
MobileButton.Visible = false
-- UI lama TIDAK dipasang ke game (parent = Folder tanpa parent): tidak dirender dan layout-nya tidak dihitung engine.
-- Kode UI lama tetap jalan karena builder-nya juga mengurus setting/premium/keybind yang dipakai Kitty UI.
Crown._OldUIHolder = Crown._OldUIHolder or Instance.new("Folder")
Crown._OldUIHolder.Name = "RICK_OldUI"
MobileButton.Parent = Crown._OldUIHolder
Crown.MobileButton = MobileButton
local mobCorner = Instance.new("UICorner", MobileButton)
mobCorner.CornerRadius = UDim.new(1, 0)
local mobStroke = Instance.new("UIStroke", MobileButton)
mobStroke.Color = Palette.BorderActive
mobStroke.Thickness = 2
bindSkin(MobileButton, "BackgroundColor3", "Accent")
MobileButton.TextColor3 = Color3.fromRGB(255, 255, 255)
bindSkin(mobStroke, "Color", "Accent")
local mobGradient = Instance.new("UIGradient", MobileButton)
mobGradient.Rotation = 65
mobGradient.Color = ColorSequence.new(Color3.fromRGB(100, 150, 255), Color3.fromRGB(52, 86, 172))
pcall(function()
local breathTween = game:GetService("TweenService"):Create(
mobStroke,
TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
{ Thickness = 3.5 }
)
breathTween:Play()
local mobHint = Instance.new("TextLabel")
mobHint.Name = "OpenHint"
mobHint.AnchorPoint = Vector2.new(0.5, 0)
mobHint.Position = UDim2.new(0.5, 0, 1, 7)
mobHint.Size = UDim2.new(0, 170, 0, 18)
mobHint.BackgroundTransparency = 1
mobHint.Font = Enum.Font.GothamBold
mobHint.Text = "TAP TO OPEN UI"
mobHint.TextSize = 13
mobHint.TextColor3 = Color3.fromRGB(224, 214, 255)
mobHint.TextStrokeColor3 = Color3.fromRGB(10, 8, 18)
mobHint.TextStrokeTransparency = 0.25
mobHint.ZIndex = 121
mobHint.Parent = MobileButton
Crown._MobHintHidden = false
Crown.HideMobOpenHint = function()
if Crown._MobHintHidden then
return
end
Crown._MobHintHidden = true
pcall(function()
game:GetService("TweenService"):Create(
mobHint,
TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
{ TextTransparency = 1, TextStrokeTransparency = 1 }
):Play()
end)
task.delay(0.45, function()
pcall(function()
if mobHint and mobHint.Parent then
mobHint.Visible = false
end
end)
end)
end
task.delay(12, function()
if Crown.HideMobOpenHint then
pcall(Crown.HideMobOpenHint)
end
end)
end)
local mobBadge = Instance.new("CanvasGroup")
mobBadge.Name = "CrownIcon"
mobBadge.BackgroundTransparency = 1
mobBadge.AnchorPoint = Vector2.new(0.5, 0.5)
mobBadge.Position = UDim2.new(0.5, 0, 0.5, 0)
mobBadge.Size = UDim2.new(0, 84, 0, 84)
mobBadge.ZIndex = 132
mobBadge.Parent = MobileButton
local mobBadgeClip = Instance.new("UICorner", mobBadge)
mobBadgeClip.CornerRadius = UDim.new(1, 0)
local mobBadgeScale = Instance.new("UIScale")
mobBadgeScale.Scale = 1
mobBadgeScale.Parent = mobBadge
local mobCrownFallback = nil
pcall(function()
mobCrownFallback = buildCrownBadge(mobBadge, 6, 1.35)
end)
local mobText = Instance.new("TextLabel")
mobText.Name = "Monogram"
mobText.BackgroundTransparency = 1
mobText.AnchorPoint = Vector2.new(0.5, 0)
mobText.Position = UDim2.new(0.5, 0, 0.46, 0)
mobText.Size = UDim2.new(1, 0, 0, 22)
mobText.Font = Enum.Font.GothamBlack
mobText.Text = "HR"
mobText.TextColor3 = Color3.fromRGB(255, 255, 255)
mobText.TextSize = 19
mobText.ZIndex = 134
mobText.Parent = mobBadge
Crown.attachLogoImage(mobBadge, 3, 134, 1, { mobText, mobCrownFallback })
sizeHook("button", function(bs)
local sz = math.clamp(math.floor(84 * bs + 0.5), 64, 116)
MobileButton.Size = UDim2.new(0, sz, 0, sz)
MobileButton.TextSize = math.clamp(math.floor(26 * bs + 0.5), 18, 38)
mobBadgeScale.Scale = sz / 84
end)
Crown._MobBtnDragged = false
do
local isMobDragging = false
local mobActiveInput = nil
local mobDragStart, mobStartPos
local function mobEndDrag()
isMobDragging = false
mobActiveInput = nil
end
MobileButton.InputBegan:Connect(function(input)
if isMobDragging and mobActiveInput then
return
end
if
input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch
then
isMobDragging = true
mobActiveInput = input
Crown._MobBtnDragged = false
mobDragStart = input.Position
mobStartPos = MobileButton.Position
input.Changed:Connect(function()
if input == mobActiveInput and input.UserInputState == Enum.UserInputState.End then
mobEndDrag()
end
end)
end
end)
UserInputService.InputEnded:Connect(function(input)
if input == mobActiveInput then
mobEndDrag()
end
end)
UserInputService.InputChanged:Connect(function(input)
if not isMobDragging or not mobActiveInput then
return
end
if mobActiveInput.UserInputType == Enum.UserInputType.Touch then
if input.UserInputType ~= Enum.UserInputType.Touch or input ~= mobActiveInput then
return
end
elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
return
end
local delta = input.Position - mobDragStart
if delta.Magnitude > 6 then
Crown._MobBtnDragged = true
end
MobileButton.Position = UDim2.new(
mobStartPos.X.Scale,
mobStartPos.X.Offset + delta.X,
mobStartPos.Y.Scale,
mobStartPos.Y.Offset + delta.Y
)
end)
end
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, winWidth, 0, winHeight)
MainFrame.Position = UDim2.new(0.5, -winWidth / 2, 0.5, -winHeight / 2)
MainFrame.BackgroundColor3 = Palette.WindowBg
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.ZIndex = 50
MainFrame.Parent = Crown._OldUIHolder
Crown.MainFrame = MainFrame
-- UI lama tidak pernah ditampilkan: UI baru (Kitty) mengambil alih. Tanpa ini UI lama sempat terlihat selama menu dibangun.
MainFrame.Visible = false
bindSkin(MainFrame, "BackgroundColor3", "WindowBg")
local MainUIScale = Instance.new("UIScale")
MainUIScale.Name = "CrownUIScale"
MainUIScale.Scale = 1.0
MainUIScale.Parent = MainFrame
Crown.MainUIScale = MainUIScale
function Crown.SetZoom(scaleVal)
local num = tonumber(scaleVal) or 1.0
if num > 3.0 then
num = num / 100.0
end
num = math.clamp(math.floor(num * 100 + 0.5) / 100, 0.50, 1.50)
local oldScale = MainUIScale.Scale
if math.abs(num - oldScale) > 0.001 then
local pos = MainFrame.Position
local dx = (winWidth * (num - oldScale)) * 0.5
local dy = (winHeight * (num - oldScale)) * 0.5
MainUIScale.Scale = num
MainFrame.Position = UDim2.new(pos.X.Scale, pos.X.Offset - dx, pos.Y.Scale, pos.Y.Offset - dy)
end
end
local mainCorner = Instance.new("UICorner", MainFrame)
mainCorner.CornerRadius = UDim.new(0, Crown.TouchUI and 14 or 8)
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Palette.Border
mainStroke.Thickness = 1
bindSkin(mainStroke, "Color", "Border")
mainStroke.Thickness = 1.5
do
local strokeGrad = Instance.new("UIGradient", mainStroke)
strokeGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 130)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
pcall(function()
TweenService:Create(
strokeGrad,
TweenInfo.new(9, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
{ Rotation = 360 }
):Play()
end)
end
local topAccentBar = Instance.new("Frame")
topAccentBar.Name = "TopAccentBar"
topAccentBar.Size = UDim2.new(1, 0, 0, 3)
topAccentBar.Position = UDim2.new(0, 0, 0, 0)
topAccentBar.BackgroundColor3 = Palette.Accent
topAccentBar.BorderSizePixel = 0
topAccentBar.ZIndex = 55
topAccentBar.Parent = MainFrame
local topAccentGradient = Instance.new("UIGradient", topAccentBar)
topAccentGradient.Rotation = 0
topAccentGradient.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 70, 80)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 70, 80)),
})
topAccentGradient.Offset = Vector2.new(-1, 0)
pcall(function()
TweenService:Create(
topAccentGradient,
TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
{ Offset = Vector2.new(1, 0) }
):Play()
end)
bindSkin(topAccentBar, "BackgroundColor3", "Accent")
local mainGrad = Instance.new("UIGradient", MainFrame)
mainGrad.Rotation = 90
mainGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 210, 228))
local cachedLocalPlayerIsKiller = false
local function refreshLocalPlayerKillerRole()
if not LocalPlayer then
return false
end
local isK = false
if LocalPlayer.Team then
local tLower = string.lower(LocalPlayer.Team.Name)
if
LocalPlayer.Team.Name == "Killer"
or string.find(tLower, "killer", 1, true)
or string.find(tLower, "slasher", 1, true)
then
isK = true
end
end
if not isK then
local lpRole = LocalPlayer:GetAttribute("Role")
if
lpRole == "Killer"
or LocalPlayer:GetAttribute("IsKiller") == true
or LocalPlayer:GetAttribute("Killer") == true
then
isK = true
end
end
if not isK then
local teamObj = LocalPlayer:FindFirstChild("Team")
if teamObj then
if teamObj:FindFirstChild("Killer") or teamObj:FindFirstChild("Killers") then
isK = true
elseif teamObj:IsA("ValueBase") then
local tvLower = string.lower(tostring(teamObj.Value))
if
teamObj.Value == "Killer"
or string.find(tvLower, "killer", 1, true)
or string.find(tvLower, "slasher", 1, true)
then
isK = true
end
end
end
end
if not isK then
local char = LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name)
if char then
local mkAttr = char:GetAttribute("MorphedKiller")
if
char:FindFirstChild("MorphedKiller")
or (mkAttr ~= nil and mkAttr ~= false)
or char:GetAttribute("Role") == "Killer"
or char:GetAttribute("IsKiller") == true
or char:GetAttribute("Killer") == true
or char:FindFirstChild("KillerScript")
or char:FindFirstChild("KillerRoot")
or (CollectionService and CollectionService:HasTag(char, "Killer"))
then
isK = true
end
end
end
cachedLocalPlayerIsKiller = isK
return isK
end
local function hookCharKillerSignals(c)
if not c then
return
end
pcall(function()
c:GetAttributeChangedSignal("Role"):Connect(refreshLocalPlayerKillerRole)
c:GetAttributeChangedSignal("IsKiller"):Connect(refreshLocalPlayerKillerRole)
c:GetAttributeChangedSignal("Killer"):Connect(refreshLocalPlayerKillerRole)
c:GetAttributeChangedSignal("MorphedKiller"):Connect(refreshLocalPlayerKillerRole)
c.ChildAdded:Connect(function(ch)
if
ch.Name == "MorphedKiller"
or ch.Name == "KillerScript"
or ch.Name == "KillerRoot"
or ch.Name == "SurvivorScript"
then
refreshLocalPlayerKillerRole()
end
end)
c.ChildRemoved:Connect(function(ch)
if
ch.Name == "MorphedKiller"
or ch.Name == "KillerScript"
or ch.Name == "KillerRoot"
or ch.Name == "SurvivorScript"
then
refreshLocalPlayerKillerRole()
end
end)
end)
end
pcall(function()
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(refreshLocalPlayerKillerRole)
LocalPlayer:GetAttributeChangedSignal("Role"):Connect(refreshLocalPlayerKillerRole)
LocalPlayer:GetAttributeChangedSignal("IsKiller"):Connect(refreshLocalPlayerKillerRole)
LocalPlayer:GetAttributeChangedSignal("Killer"):Connect(refreshLocalPlayerKillerRole)
LocalPlayer.ChildAdded:Connect(function(ch)
if ch.Name == "Team" then
refreshLocalPlayerKillerRole()
pcall(function()
ch.ChildAdded:Connect(refreshLocalPlayerKillerRole)
ch.ChildRemoved:Connect(refreshLocalPlayerKillerRole)
if ch:IsA("ValueBase") then
ch.Changed:Connect(refreshLocalPlayerKillerRole)
end
end)
end
end)
local existingTeamObj = LocalPlayer:FindFirstChild("Team")
if existingTeamObj then
pcall(function()
existingTeamObj.ChildAdded:Connect(refreshLocalPlayerKillerRole)
existingTeamObj.ChildRemoved:Connect(refreshLocalPlayerKillerRole)
if existingTeamObj:IsA("ValueBase") then
existingTeamObj.Changed:Connect(refreshLocalPlayerKillerRole)
end
end)
end
LocalPlayer.CharacterAdded:Connect(function(c)
refreshLocalPlayerKillerRole()
hookCharKillerSignals(c)
end)
if LocalPlayer.Character then
hookCharKillerSignals(LocalPlayer.Character)
end
end)
refreshLocalPlayerKillerRole()
local lastLocalKillerSync = 0
local function isKiller(player)
if not player then
return false
end
if player == LocalPlayer then
local now = os.clock()
if (now - lastLocalKillerSync) >= 0.25 then
lastLocalKillerSync = now
return refreshLocalPlayerKillerRole()
end
return cachedLocalPlayerIsKiller
end
if player.Team then
local tLower = string.lower(player.Team.Name)
if
player.Team.Name == "Killer"
or string.find(tLower, "killer", 1, true)
or string.find(tLower, "slasher", 1, true)
then
return true
end
end
local teamObj = player:FindFirstChild("Team")
if
teamObj
and (
teamObj:FindFirstChild("Killer")
or teamObj:FindFirstChild("Killers")
or (
teamObj:IsA("ValueBase")
and (
teamObj.Value == "Killer"
or string.find(string.lower(tostring(teamObj.Value)), "killer", 1, true)
or string.find(string.lower(tostring(teamObj.Value)), "slasher", 1, true)
)
)
)
then
return true
end
local char = player.Character or workspace:FindFirstChild(player.Name)
if char then
local mkAttr = char:GetAttribute("MorphedKiller")
if
game:GetService("CollectionService"):HasTag(char, "Killer")
or char:FindFirstChild("MorphedKiller")
or (mkAttr ~= nil and mkAttr ~= false)
or char:GetAttribute("Role") == "Killer"
or char:GetAttribute("IsKiller") == true
or char:GetAttribute("Killer") == true
or char:FindFirstChild("KillerScript")
or char:FindFirstChild("KillerRoot")
then
return true
end
end
if
player:GetAttribute("SelectedKiller")
and player.Team
and player.Team.Name ~= "Survivors"
and player.Team.Name ~= "Survivor"
and player.Team.Name ~= "Spectator"
then
return true
end
return false
end
local function isSurvivor(player)
if not player then
return false
end
if
player.Team
and (
player.Team.Name == "Survivors"
or player.Team.Name == "Survivor"
or string.find(string.lower(player.Team.Name), "survivor")
)
then
return true
end
local teamObj = player:FindFirstChild("Team")
if
teamObj
and (
teamObj:FindFirstChild("Survivors")
or teamObj:FindFirstChild("Survivor")
or (teamObj:IsA("ValueBase") and (teamObj.Value == "Survivors" or teamObj.Value == "Survivor"))
)
then
return true
end
local char = player.Character or workspace:FindFirstChild(player.Name)
if
char
and (
char:FindFirstChild("SurvivorScript")
or char:FindFirstChild("SurvivorRoot")
or (char:FindFirstChild("Health") and not char:FindFirstChild("MorphedKiller"))
)
then
return true
end
return false
end
local function isInActiveGameTeam(player)
local p = player or LocalPlayer
if not p then
return false
end
if p.Team then
local tLower = string.lower(p.Team.Name)
if
string.find(tLower, "lobby", 1, true)
or string.find(tLower, "spectat", 1, true)
or string.find(tLower, "intermission", 1, true)
or string.find(tLower, "menu", 1, true)
or string.find(tLower, "neutral", 1, true)
then
return false
end
if
string.find(tLower, "survivor", 1, true)
or string.find(tLower, "killer", 1, true)
or string.find(tLower, "slasher", 1, true)
then
return true
end
end
local teamObj = p:FindFirstChild("Team")
if teamObj then
if teamObj:IsA("Team") then
local tn = string.lower(teamObj.Name)
if string.find(tn, "lobby", 1, true) or string.find(tn, "spectat", 1, true) then
return false
end
if
string.find(tn, "survivor", 1, true)
or string.find(tn, "killer", 1, true)
or string.find(tn, "slasher", 1, true)
then
return true
end
elseif teamObj:IsA("ValueBase") then
local tv = string.lower(tostring(teamObj.Value))
if string.find(tv, "lobby", 1, true) or string.find(tv, "spectat", 1, true) then
return false
end
if
string.find(tv, "survivor", 1, true)
or string.find(tv, "killer", 1, true)
or string.find(tv, "slasher", 1, true)
then
return true
end
elseif
teamObj:FindFirstChild("Survivors")
or teamObj:FindFirstChild("Survivor")
or teamObj:FindFirstChild("Killer")
or teamObj:FindFirstChild("Killers")
then
return true
end
end
local char = p.Character
if char and char.Parent then
if
char:FindFirstChild("CheckInterractable")
or char:FindFirstChild("SurvivorScript")
or char:FindFirstChild("SurvivorRoot")
or char:FindFirstChild("MorphedKiller")
or char:FindFirstChild("KillerScript")
or char:FindFirstChild("KillerRoot")
then
return true
end
local roleAttr = char:GetAttribute("Role") or p:GetAttribute("Role")
if roleAttr == "Killer" or roleAttr == "Survivor" or char:GetAttribute("IsKiller") == true then
return true
end
end
return false
end
do
local lobbyZoneBox = nil
local lobbyZoneList = nil
local lastLobbyZoneScan = 0
local function scanLobbyZone()
local now = os.clock()
if (now - lastLobbyZoneScan) < 5.0 then
return
end
lastLobbyZoneScan = now
lobbyZoneList = nil
lobbyZoneBox = nil
pcall(function()
for _, top in ipairs(workspace:GetChildren()) do
if top:IsA("Model") or top:IsA("Folder") then
local nL = string.lower(tostring(top.Name))
if nL:find("lobby", 1, true) or nL:find("intermission", 1, true) then
if lobbyZoneList == nil then
lobbyZoneList = {}
end
table.insert(lobbyZoneList, top)
end
end
end
local main = lobbyZoneList and lobbyZoneList[1]
if main then
local mnX, mnY, mnZ = math.huge, math.huge, math.huge
local mxX, mxY, mxZ = -math.huge, -math.huge, -math.huge
local counted = 0
for _, d in ipairs(main:GetDescendants()) do
if d:IsA("BasePart") then
counted = counted + 1
if counted > 300 then
break
end
local pp = d.Position
if pp.X < mnX then
mnX = pp.X
end
if pp.Y < mnY then
mnY = pp.Y
end
if pp.Z < mnZ then
mnZ = pp.Z
end
if pp.X > mxX then
mxX = pp.X
end
if pp.Y > mxY then
mxY = pp.Y
end
if pp.Z > mxZ then
mxZ = pp.Z
end
end
end
if counted > 0 then
lobbyZoneBox = {
minX = mnX - 8,
minY = mnY - 20,
minZ = mnZ - 8,
maxX = mxX + 8,
maxY = mxY + 30,
maxZ = mxZ + 8,
}
end
end
end)
end
function Crown.IsLobbyTargetPlayer(p, char)
pcall(scanLobbyZone)
local c = char or (p and p.Character)
if p then
local tm = p.Team
if tm and tm.Name then
local tl = string.lower(tostring(tm.Name))
if
string.find(tl, "lobby", 1, true)
or string.find(tl, "spectat", 1, true)
or string.find(tl, "intermission", 1, true)
or string.find(tl, "menu", 1, true)
then
return true
end
end
local tObj = p:FindFirstChild("Team")
if tObj then
local tv = ""
if tObj:IsA("Team") then
tv = tostring(tObj.Name)
elseif tObj:IsA("ValueBase") then
pcall(function()
tv = tostring(tObj.Value)
end)
end
local tvl = string.lower(tv)
if
string.find(tvl, "lobby", 1, true)
or string.find(tvl, "spectat", 1, true)
or string.find(tvl, "intermission", 1, true)
then
return true
end
end
if p:GetAttribute("InLobby") == true then
return true
end
end
if c then
if c:GetAttribute("InLobby") == true then
return true
end
if lobbyZoneList then
for _, z in ipairs(lobbyZoneList) do
if z and z.Parent and c:IsDescendantOf(z) then
return true
end
end
end
if lobbyZoneBox then
local r = c.PrimaryPart or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
if r then
local pp = r.Position
if
pp.X >= lobbyZoneBox.minX
and pp.X <= lobbyZoneBox.maxX
and pp.Y >= lobbyZoneBox.minY
and pp.Y <= lobbyZoneBox.maxY
and pp.Z >= lobbyZoneBox.minZ
and pp.Z <= lobbyZoneBox.maxZ
then
return true
end
end
end
end
return false
end
end
Crown._cachedMap = nil
local KILLER_DEFS = {
Veil = {
name = "Veil",
abilities = {
PierceWall = {
name = "Pierce Wall",
baseCooldown = 15.0,
maxCharges = 2,
currentCharges = 2,
state = "READY",
cdEnd = 0,
nextChargeTime = 0,
secondChargeTime = 0,
},
ThroughTheVeil = { name = "Through The Veil", baseCooldown = 45.0, state = "READY", cdEnd = 0 },
},
},
Slasher = {
name = "The Slasher",
abilities = {
LakeMist = { name = "Lake of Mist", baseCooldown = 30.0, duration = 13.0, state = "READY", cdEnd = 0, activeEnd = 0 },
Pursuit = { name = "Pursuit", baseCooldown = 60.0, duration = 22.0, state = "READY", cdEnd = 0, activeEnd = 0 },
},
},
Butcher = {
name = "The Butcher",
abilities = {
ChainThrow = { name = "Chain Throw", baseCooldown = 15.0, state = "READY", cdEnd = 0 },
PlaceTrap = {
name = "Bear Trap",
baseCooldown = 45.0,
maxCharges = 2,
currentCharges = 2,
state = "READY",
cdEnd = 0,
nextChargeTime = 0,
},
},
},
Cure = {
name = "The Cure",
abilities = {
Elucidation = { name = "Elucidation", baseCooldown = 15.0, state = "READY", cdEnd = 0 },
Syringe = { name = "Syringe", maxCharges = 3, currentCharges = 0, state = "READY" },
},
},
Masked = {
name = "The Masked",
abilities = { MaskUp = { name = "Mask Up", baseCooldown = 30.0, duration = 64.0, state = "READY", cdEnd = 0, activeEnd = 0 } },
},
Stalker = {
name = "The Stalker",
abilities = {
StalkerMode = { name = "Stalker Mode", baseCooldown = 70.0, state = "READY", cdEnd = 0 },
EvilsGrasp = { name = "Evil's Grasp", state = "READY", percent = 0 },
},
},
Abysswalker = {
name = "The Abysswalker",
abilities = {
DarkSeverance = { name = "Dark Severance", baseCooldown = 25.0, duration = 3.6, state = "READY", cdEnd = 0, activeEnd = 0 },
AbyssalBurst = { name = "Abyssal Burst", baseCooldown = 25.0, duration = 1.5, state = "READY", cdEnd = 0, activeEnd = 0 },
},
},
Hidden = {
name = "The Hidden",
abilities = {
Mark = { name = "Mark", baseCooldown = 17.0, duration = 0.8, state = "READY", cdEnd = 0, activeEnd = 0 },
Leap = { name = "Leap", baseCooldown = 25.0, state = "READY", cdEnd = 0 },
},
},
Killer = {
name = "The Killer",
abilities = {
Frenzy = {
name = "Feral Frenzy",
baseCooldown = 15.0,
duration = 13.0,
fatigue = 2.5,
state = "READY",
cdEnd = 0,
activeEnd = 0,
fatigueEnd = 0,
},
},
},
}
Crown.KillerDefs = KILLER_DEFS
local killerArchCache = setmetatable({}, { __mode = "k" })
local killerArchExpire = setmetatable({}, { __mode = "k" })
local function computeKillerArchetype(char)
if not char then
return "Killer"
end
local p = Players:GetPlayerFromCharacter(char)
if not p and char.Parent == workspace then
p = Players:FindFirstChild(char.Name)
end
if p then
local selK = p:GetAttribute("SelectedKiller")
if selK and tostring(selK) ~= "" then
local skLower = tostring(selK):lower()
if skLower:find("abyss", 1, true) then
return "Abysswalker"
elseif skLower:find("veil", 1, true) then
return "Veil"
elseif skLower:find("slasher", 1, true) then
return "Slasher"
elseif skLower:find("butcher", 1, true) then
return "Butcher"
elseif skLower:find("cure", 1, true) then
return "Cure"
elseif skLower:find("masked", 1, true) then
return "Masked"
elseif skLower:find("stalker", 1, true) then
return "Stalker"
elseif skLower:find("hidden", 1, true) then
return "Hidden"
end
for _, kKey in ipairs({
"Abysswalker",
"Veil",
"Slasher",
"Butcher",
"Cure",
"Masked",
"Stalker",
"Hidden",
"Killer",
}) do
if string.lower(kKey) == skLower then
return kKey
end
end
return tostring(selK)
end
end
local cName = char.Name:lower()
if cName:find("abyss", 1, true) then
return "Abysswalker"
elseif cName:find("veil", 1, true) then
return "Veil"
elseif cName:find("slasher", 1, true) then
return "Slasher"
elseif cName:find("butcher", 1, true) then
return "Butcher"
elseif cName:find("cure", 1, true) then
return "Cure"
elseif cName:find("masked", 1, true) then
return "Masked"
elseif cName:find("stalker", 1, true) then
return "Stalker"
elseif cName:find("hidden", 1, true) then
return "Hidden"
end
local mk = char:FindFirstChild("MorphedKiller")
if mk then
if mk:IsA("StringValue") and mk.Value ~= "" then
local val = mk.Value:lower()
if val:find("abyss", 1, true) then
return "Abysswalker"
elseif val:find("veil", 1, true) then
return "Veil"
elseif val:find("slasher", 1, true) then
return "Slasher"
elseif val:find("butcher", 1, true) then
return "Butcher"
elseif val:find("cure", 1, true) then
return "Cure"
elseif val:find("masked", 1, true) then
return "Masked"
elseif val:find("stalker", 1, true) then
return "Stalker"
elseif val:find("hidden", 1, true) then
return "Hidden"
end
for _, kKey in ipairs({
"Abysswalker",
"Veil",
"Slasher",
"Butcher",
"Cure",
"Masked",
"Stalker",
"Hidden",
"Killer",
}) do
if string.lower(kKey) == val then
return kKey
end
end
return mk.Value
end
local children = mk:GetChildren()
for _, c in ipairs(children) do
local cn = c.Name:lower()
if cn:find("abyss", 1, true) then
return "Abysswalker"
elseif cn:find("veil", 1, true) then
return "Veil"
elseif cn:find("slasher", 1, true) then
return "Slasher"
elseif cn:find("butcher", 1, true) then
return "Butcher"
elseif cn:find("cure", 1, true) then
return "Cure"
elseif cn:find("masked", 1, true) then
return "Masked"
elseif cn:find("stalker", 1, true) then
return "Stalker"
elseif cn:find("hidden", 1, true) then
return "Hidden"
end
if c:IsA("Model") or c:IsA("Folder") or c:IsA("Configuration") or c:IsA("StringValue") then
return c.Name
end
end
if #children > 0 then
return children[1].Name
end
end
local archAttr = char:GetAttribute("KillerType")
or char:GetAttribute("Archetype")
or char:GetAttribute("Killer")
or char:GetAttribute("Character")
or char:GetAttribute("KillerName")
or char:GetAttribute("Morph")
or char:GetAttribute("SelectedKiller")
if archAttr and tostring(archAttr) ~= "" then
local aVal = tostring(archAttr):lower()
if aVal:find("abyss", 1, true) then
return "Abysswalker"
elseif aVal:find("veil", 1, true) then
return "Veil"
elseif aVal:find("slasher", 1, true) then
return "Slasher"
elseif aVal:find("butcher", 1, true) then
return "Butcher"
elseif aVal:find("cure", 1, true) then
return "Cure"
elseif aVal:find("masked", 1, true) then
return "Masked"
elseif aVal:find("stalker", 1, true) then
return "Stalker"
elseif aVal:find("hidden", 1, true) then
return "Hidden"
end
return tostring(archAttr)
end
if
char:GetAttribute("AbysswalkerSlashViewmodelLevel") ~= nil
or char:GetAttribute("DarkSeverance") ~= nil
or char:GetAttribute("AbyssalBurst") ~= nil
then
return "Abysswalker"
end
if
char:GetAttribute("PierceWall") ~= nil
or char:GetAttribute("ThroughTheVeil") ~= nil
or char:GetAttribute("InVeil") ~= nil
then
return "Veil"
end
if char:GetAttribute("LakeMist") ~= nil or char:GetAttribute("Pursuit") ~= nil then
return "Slasher"
end
if char:GetAttribute("PlacingTrap") ~= nil or char:GetAttribute("ChainThrow") ~= nil then
return "Butcher"
end
if char:GetAttribute("FlaskLandAt") ~= nil or char:GetAttribute("corpsecharge") ~= nil then
return "Cure"
end
if char:GetAttribute("Mask") ~= nil then
return "Masked"
end
if char:GetAttribute("Stage") ~= nil or char:GetAttribute("StalkerMode") ~= nil then
return "Stalker"
end
for _, desc in ipairs(char:GetDescendants()) do
if desc:IsA("Tool") or desc:IsA("Model") or desc:IsA("Folder") or desc:IsA("Animation") then
local dLower = desc.Name:lower()
if dLower:find("spear", 1, true) or dLower:find("harpoon", 1, true) or dLower:find("veil", 1, true) then
return "Veil"
elseif dLower:find("severance", 1, true) or dLower:find("abyss", 1, true) then
return "Abysswalker"
elseif dLower:find("machete", 1, true) or dLower:find("lakemist", 1, true) then
return "Slasher"
elseif dLower:find("cleaver", 1, true) or dLower:find("beartrap", 1, true) then
return "Butcher"
elseif dLower:find("syringe", 1, true) or dLower:find("flask", 1, true) then
return "Cure"
elseif dLower:find("richard", 1, true) then
return "Masked"
end
end
end
local rep = game:GetService("ReplicatedStorage")
local rem = rep:FindFirstChild("Remotes")
local kRem = rem and rem:FindFirstChild("Killers")
if kRem then
if
kRem:FindFirstChild("Veil")
and (char:FindFirstChild("SpearState", true) or char:FindFirstChild("Spearthrow", true))
then
return "Veil"
elseif kRem:FindFirstChild("Abysswalker") then
return "Abysswalker"
end
end
return "Killer"
end
local function getKillerArchetype(char)
if not char then
return "Killer"
end
local now = os.clock()
local cached = killerArchCache[char]
local exp = killerArchExpire[char]
if cached and exp and now < exp then
return cached
end
local arch = computeKillerArchetype(char)
killerArchCache[char] = arch
killerArchExpire[char] = now + (arch == "Killer" and 0.75 or 2.0)
return arch
end
local function getPlayerState(char)
if not char then
return "Unknown"
end
local hum = char:FindFirstChildOfClass("Humanoid")
local maxHp = hum and hum.MaxHealth or 100
local hp = hum and hum.Health or 100
local isFull = (hp >= maxHp - 0.5)
local knockedVal = char:FindFirstChild("Knocked")
local isKnocked = false
if knockedVal then
if typeof(knockedVal) == "Instance" and (knockedVal:IsA("BoolValue") or knockedVal:IsA("ValueBase")) then
isKnocked = knockedVal.Value == true
else
isKnocked = not not knockedVal
end
elseif char:GetAttribute("Knocked") ~= nil then
isKnocked = char:GetAttribute("Knocked") == true
end
if isFull then
return "Healed"
elseif isKnocked then
return "Knocked"
else
return "Injured"
end
end
local function getPlayerHooks(char)
if not char then
return 0
end
local hc = char:FindFirstChild("HookCount")
if hc then
if typeof(hc) == "Instance" and hc:IsA("ValueBase") then
return tonumber(hc.Value) or 0
end
return tonumber(hc) or 0
end
return char:GetAttribute("HookCount") or 0
end
local function getPlayerItem(player, char)
if player then
local item = player:FindFirstChild("EquippedItem")
if item then
if item:IsA("StringValue") or item:IsA("ValueBase") then
local v = tostring(item.Value)
if v ~= "" and v ~= "None" then
return v
end
end
return item.Name
end
local attr = player:GetAttribute("EquippedItem")
if attr and tostring(attr) ~= "" then
return tostring(attr)
end
end
if char then
local item = char:FindFirstChild("EquippedItem")
if item then
if item:IsA("StringValue") or item:IsA("ValueBase") then
local v = tostring(item.Value)
if v ~= "" and v ~= "None" then
return v
end
end
return item.Name
end
local attr = char:GetAttribute("EquippedItem")
if attr and tostring(attr) ~= "" then
return tostring(attr)
end
end
return "None"
end
local function getSurvivorElo(player)
if not player then
return "N/A"
end
local elo = player:FindFirstChild("SurvivorElo")
if elo and elo:IsA("ValueBase") then
return tostring(elo.Value)
end
local attr = player:GetAttribute("SurvivorElo")
if attr then
return tostring(attr)
end
return "N/A"
end
local function getKillerElo(player)
if not player then
return "N/A"
end
local elo = player:FindFirstChild("SelectedKillerElo") or player:FindFirstChild("KillerElo")
if elo and elo:IsA("ValueBase") then
return tostring(elo.Value)
end
local attr = player:GetAttribute("SelectedKillerElo") or player:GetAttribute("KillerElo")
if attr then
return tostring(attr)
end
return "N/A"
end
local function getGears(player)
if not player then
return 0
end
local g = player:FindFirstChild("Gears")
if g and g:IsA("ValueBase") then
return tonumber(g.Value) or 0
end
return player:GetAttribute("Gears") or 0
end
local function getScrews(player)
if not player then
return 0
end
local s = player:FindFirstChild("Screws")
if s and s:IsA("ValueBase") then
return tonumber(s.Value) or 0
end
return player:GetAttribute("Screws") or 0
end
local function getKillerChance(player)
if not player then
return "0%"
end
local kc = player:FindFirstChild("KillerChance")
if kc and kc:IsA("ValueBase") then
local n = tonumber(kc.Value)
if n then
return string.format("%d%%", math.floor(n))
end
return tostring(kc.Value)
end
local attr = player:GetAttribute("KillerChance")
if attr then
return tostring(attr) .. "%"
end
return "0%"
end
local __isSettingActiveRaw
local __isSettingCache = {}
local __isSettingNil = {}
local function isSettingActive(modName, toggleName)
local k1 = __isSettingCache[modName or __isSettingNil]
if k1 then
local hit = k1[toggleName]
if hit ~= nil then return hit end
else
k1 = {}
__isSettingCache[modName or __isSettingNil] = k1
end
local r = __isSettingActiveRaw(modName, toggleName)
k1[toggleName] = r
return r
end
do
local function __clearSettingCache()
for _, t in pairs(__isSettingCache) do table.clear(t) end
end
RunService.RenderStepped:Connect(__clearSettingCache)
RunService.Heartbeat:Connect(__clearSettingCache)
end
__isSettingActiveRaw = function(modName, toggleName)
local fullKey = (modName and modName ~= "" and (modName .. "_" .. toggleName)) or toggleName
if Crown.FeatureOK then
if
not Crown.FeatureOK(fullKey)
or not Crown.FeatureOK(toggleName)
or (modName and not Crown.FeatureOK(modName))
then
return false
end
end
if modName and modName ~= "" and Crown.Settings then
local mainEnabled = Crown.Settings[modName .. "_Enabled"]
if mainEnabled ~= nil and mainEnabled == false then
return false
end
end
if not Crown.Settings then
return true
end
local v1 = Crown.Settings[modName .. "_" .. toggleName]
if type(v1) == "boolean" then
return v1
end
local v2 = Crown.Settings[toggleName]
if type(v2) == "boolean" then
return v2
end
if v1 ~= nil then
return (v1 == true)
end
if v2 ~= nil then
return (v2 == true)
end
return true
end
Crown._EspFlag = function(mod, name, default)
local st = Crown.Settings
if not st then
return default
end
local v = st[mod .. "_" .. name]
if type(v) ~= "boolean" then
v = st[name]
end
if type(v) ~= "boolean" then
return default
end
return v
end
local posPartCache = setmetatable({}, { __mode = "k" })
local function isGeneratorModel(inst)
if inst == nil or inst.Parent == nil or not inst:IsA("Model") or inst.Name ~= "Generator" then
return false
end
if inst:GetAttribute("RepairProgress") ~= nil then
return true
end
local okA, attrs = pcall(function()
return inst:GetAttributes()
end)
if okA and type(attrs) == "table" then
for an, av in pairs(attrs) do
local l = string.lower(tostring(an))
if type(av) == "number" and (l:find("progress", 1, true) or l:find("percent", 1, true) or l:find("repair", 1, true)) then
return true
end
end
end
if inst:FindFirstChild("RepairProgress") or inst:FindFirstChild("Progress") or inst:FindFirstChild("ActivationProgress") then
return true
end
-- fallback: Model bernama "Generator" yang bukan wadah generator lain
if inst:FindFirstChild("Generator") then
return false
end
return true
end
local function getPosition(obj)
if not obj then
return nil
end
if obj:IsA("BasePart") then
return obj.Position
elseif obj:IsA("Model") then
local hrp = obj:FindFirstChild("HumanoidRootPart")
if hrp and hrp:IsA("BasePart") then
return hrp.Position
end
local pp = obj.PrimaryPart
if pp then
return pp.Position
end
local cachedPart = posPartCache[obj]
if cachedPart and cachedPart.Parent and cachedPart:IsDescendantOf(obj) then
return cachedPart.Position
end
local any = obj:FindFirstChildWhichIsA("BasePart") or obj:FindFirstChildWhichIsA("BasePart", true)
if any then
posPartCache[obj] = any
return any.Position
end
local cf = obj:GetPivot()
if cf then
return cf.Position
end
elseif obj:IsA("Attachment") then
return obj.WorldPosition
end
local cachedPart = posPartCache[obj]
if cachedPart and cachedPart.Parent then
return cachedPart.Position
end
local part = obj:FindFirstChildWhichIsA("BasePart", true)
if part then
posPartCache[obj] = part
return part.Position
end
return nil
end
local function getEspFont()
return Enum.Font.Arcade
end
local function syncMouseBehavior()
if Crown._SyncMouseImpl then
Crown._SyncMouseImpl()
end
end
Crown.SyncMouseBehavior = syncMouseBehavior
do
local GuiService = nil
pcall(function()
GuiService = game:GetService("GuiService")
end)
local cachedPlayerMouse = nil
pcall(function()
if LocalPlayer then
cachedPlayerMouse = LocalPlayer:GetMouse()
end
end)
local modalUnlockBtn = Instance.new("TextButton")
modalUnlockBtn.Name = "CrownModalUnlock"
modalUnlockBtn.Size = UDim2.new(0, 1, 0, 1)
modalUnlockBtn.Position = UDim2.new(0, 0, 0, 0)
modalUnlockBtn.BackgroundTransparency = 1
modalUnlockBtn.BorderSizePixel = 0
modalUnlockBtn.Text = ""
modalUnlockBtn.AutoButtonColor = false
modalUnlockBtn.Active = false
modalUnlockBtn.Modal = true
modalUnlockBtn.ZIndex = 1
modalUnlockBtn.Visible = false
modalUnlockBtn.Parent = ScreenGui
Crown.ModalUnlockBtn = modalUnlockBtn
local wasUiUnlockActive = false
local wasGameplayLockActive = false
local isSettingMouse = false
local signalFixesThisFrame = 0
local function isUiCursorNeeded()
if Crown._Unloaded or Crown._Teleporting then
return false
end
if MainFrame and MainFrame.Visible then
return true
end
if Crown.ColorPickerOverlay and Crown.ColorPickerOverlay.Parent then
return true
end
if Crown.GuiChanger and Crown.GuiChanger.MoveMode == true then
return true
end
return false
end
local function isGameplayMouseLockNeeded()
if Crown._Unloaded or Crown._Teleporting then
return false
end
if isUiCursorNeeded() then
return false
end
if GuiService and GuiService.MenuIsOpen then
return false
end
if UserInputService:GetFocusedTextBox() ~= nil then
return false
end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Scriptable then
return false
end
if not isInActiveGameTeam(LocalPlayer) then
return false
end
local char = LocalPlayer and LocalPlayer.Character
if not char or not char.Parent then
return false
end
local hum = char:FindFirstChildWhichIsA("Humanoid")
if not hum or hum.Health <= 0 then
return false
end
if
LocalPlayer:GetAttribute("Spectating") == true
or LocalPlayer:GetAttribute("Escaped") == true
or char:GetAttribute("Escaped") == true
then
return false
end
return true
end
local function hasCustomCrosshairMouseIcon()
local okUis, uisIcon = pcall(function()
return UserInputService.MouseIcon
end)
if okUis and type(uisIcon) == "string" and uisIcon ~= "" then
return true
end
if cachedPlayerMouse then
local okM, mIcon = pcall(function()
return cachedPlayerMouse.Icon
end)
if okM and type(mIcon) == "string" and mIcon ~= "" then
return true
end
end
return false
end
local function shouldUseModalUnlock()
if isInActiveGameTeam(LocalPlayer) then
return true
end
if LocalPlayer and LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
return true
end
return false
end
local function applyUnlockedState()
local useModal = shouldUseModalUnlock()
if modalUnlockBtn and modalUnlockBtn.Parent then
modalUnlockBtn.Modal = useModal
if modalUnlockBtn.Visible ~= useModal then
modalUnlockBtn.Visible = useModal
end
end
if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end
if not UserInputService.MouseIconEnabled then
UserInputService.MouseIconEnabled = true
end
end
local function enforceUnlockedCursor()
if isSettingMouse then
return
end
isSettingMouse = true
pcall(applyUnlockedState)
isSettingMouse = false
end
local pendingForceHideIcon = false
local function applyLockedState()
if modalUnlockBtn and modalUnlockBtn.Parent then
modalUnlockBtn.Modal = false
if modalUnlockBtn.Visible then
modalUnlockBtn.Visible = false
end
end
if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
end
if UserInputService.MouseIconEnabled then
if pendingForceHideIcon or not hasCustomCrosshairMouseIcon() then
UserInputService.MouseIconEnabled = false
end
end
end
local function enforceGameplayLock(forceHideIcon)
if isSettingMouse then
return
end
isSettingMouse = true
pendingForceHideIcon = (forceHideIcon == true)
pcall(applyLockedState)
isSettingMouse = false
end
local function applyNeutralState()
if modalUnlockBtn and modalUnlockBtn.Parent then
modalUnlockBtn.Modal = false
if modalUnlockBtn.Visible then
modalUnlockBtn.Visible = false
end
end
if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end
if not UserInputService.MouseIconEnabled then
UserInputService.MouseIconEnabled = true
end
end
local function enforceNeutralCursor()
if isSettingMouse then
return
end
isSettingMouse = true
pcall(applyNeutralState)
isSettingMouse = false
end
Crown._SyncMouseImpl = function()
isMobile = isPhoneClient()
if isMobile or Crown._Unloaded or Crown._Teleporting then
return
end
if isUiCursorNeeded() then
wasUiUnlockActive = true
wasGameplayLockActive = false
local useModal = shouldUseModalUnlock()
if
(
modalUnlockBtn
and modalUnlockBtn.Parent
and (modalUnlockBtn.Visible ~= useModal or modalUnlockBtn.Modal ~= useModal)
)
or UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default
or not UserInputService.MouseIconEnabled
then
enforceUnlockedCursor()
end
return
end
if modalUnlockBtn and modalUnlockBtn.Parent and (modalUnlockBtn.Visible or modalUnlockBtn.Modal) then
pcall(function()
modalUnlockBtn.Modal = false
modalUnlockBtn.Visible = false
end)
end
if isGameplayMouseLockNeeded() then
local forceHide = wasUiUnlockActive
or not wasGameplayLockActive
or (UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter)
wasUiUnlockActive = false
wasGameplayLockActive = true
if
UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter
or (UserInputService.MouseIconEnabled and (forceHide or not hasCustomCrosshairMouseIcon()))
then
enforceGameplayLock(forceHide)
end
return
end
if wasUiUnlockActive or wasGameplayLockActive then
wasUiUnlockActive = false
wasGameplayLockActive = false
if not (GuiService and GuiService.MenuIsOpen) then
enforceNeutralCursor()
end
end
end
pcall(function()
Crown.UnbindRender("Crown_MouseSyncPre")
end)
pcall(function()
Crown.UnbindRender("Crown_MouseSync")
end)
Crown.BindRender("Crown_MouseSync", Enum.RenderPriority.Camera.Value + 5, function()
signalFixesThisFrame = 0
isMobile = isPhoneClient()
if isMobile or Crown._Unloaded or Crown._Teleporting then
return
end
pcall(Crown._SyncMouseImpl)
end)
local mbConn = UserInputService:GetPropertyChangedSignal("MouseBehavior"):Connect(function()
if isMobile or isSettingMouse or Crown._Unloaded or Crown._Teleporting then
return
end
if signalFixesThisFrame >= 2 then
return
end
if isUiCursorNeeded() then
if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
signalFixesThisFrame = signalFixesThisFrame + 1
wasUiUnlockActive = true
wasGameplayLockActive = false
enforceUnlockedCursor()
end
elseif isGameplayMouseLockNeeded() then
if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
signalFixesThisFrame = signalFixesThisFrame + 1
wasUiUnlockActive = false
wasGameplayLockActive = true
enforceGameplayLock(true)
end
end
end)
table.insert(Crown.Connections, mbConn)
local miConn = UserInputService:GetPropertyChangedSignal("MouseIconEnabled"):Connect(function()
if isMobile or isSettingMouse or Crown._Unloaded or Crown._Teleporting then
return
end
if signalFixesThisFrame >= 2 then
return
end
if isUiCursorNeeded() then
if not UserInputService.MouseIconEnabled then
signalFixesThisFrame = signalFixesThisFrame + 1
wasUiUnlockActive = true
wasGameplayLockActive = false
enforceUnlockedCursor()
end
elseif isGameplayMouseLockNeeded() then
if UserInputService.MouseIconEnabled and not hasCustomCrosshairMouseIcon() then
signalFixesThisFrame = signalFixesThisFrame + 1
wasUiUnlockActive = false
wasGameplayLockActive = true
enforceGameplayLock(true)
end
end
end)
table.insert(Crown.Connections, miConn)
if GuiService then
pcall(function()
table.insert(Crown.Connections, GuiService.MenuOpened:Connect(syncMouseBehavior))
table.insert(Crown.Connections, GuiService.MenuClosed:Connect(syncMouseBehavior))
end)
end
end
MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
if not MainFrame.Visible then
local focused = UserInputService:GetFocusedTextBox()
if focused and ScreenGui and focused:IsDescendantOf(ScreenGui) then
pcall(function()
focused:ReleaseFocus()
end)
end
if Crown.hidePicker then
pcall(Crown.hidePicker)
end
end
syncMouseBehavior()
if Crown.SyncNotificationVisibility then
pcall(Crown.SyncNotificationVisibility)
end
end)
if LocalPlayer then
pcall(function()
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(syncMouseBehavior)
LocalPlayer:GetPropertyChangedSignal("CameraMode"):Connect(syncMouseBehavior)
LocalPlayer.CharacterAdded:Connect(function()
task.defer(syncMouseBehavior)
end)
end)
end
syncMouseBehavior()
MobileButton.MouseButton1Click:Connect(function()
if Crown._MobBtnDragged then
Crown._MobBtnDragged = false
return
end
if Crown.HideMobOpenHint then
pcall(Crown.HideMobOpenHint)
end
if Crown._KittyUIActive then
return
end
MainFrame.Visible = not MainFrame.Visible
if MainFrame.Visible then
local targetScale = MainUIScale.Scale
MainUIScale.Scale = targetScale * 0.9
anim(MainUIScale, { Scale = targetScale }, 0.32, Enum.EasingStyle.Back)
end
syncMouseBehavior()
end)
local menuToggleKey = Enum.KeyCode.K
Crown.MenuToggleKey = menuToggleKey
local menuKeyButtons = {}
local isRebindingMenuKey = false
local function setMenuToggleKey(newKeyCode)
local keyName = "K"
local keyCode = Enum.KeyCode.K
if typeof(newKeyCode) == "string" then
pcall(function()
keyCode = Enum.KeyCode[newKeyCode]
end)
keyName = newKeyCode
elseif typeof(newKeyCode) == "EnumItem" then
keyCode = newKeyCode
keyName = newKeyCode.Name
end
Crown.MenuToggleKey = keyCode
menuToggleKey = keyCode
Crown.Settings["Menu_ToggleKey"] = keyName
if ConfigManager.Active and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active]["Menu_ToggleKey"] = keyName
end
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
for _, btn in ipairs(menuKeyButtons) do
if btn and btn.Parent then
btn.Text = richItalic(keyName)
end
end
end
Crown.SetMenuToggleKey = setMenuToggleKey
local function startMenuRebind(sourceBtn)
if isRebindingMenuKey then
isRebindingMenuKey = false
local cur = Crown.MenuToggleKey or Enum.KeyCode.K
if sourceBtn then
sourceBtn.Text = richItalic(cur.Name)
end
return
end
isRebindingMenuKey = true
if sourceBtn then
sourceBtn.Text = richItalic("...")
end
local conn
conn = UserInputService.InputBegan:Connect(function(input)
local isKey = input.UserInputType == Enum.UserInputType.Keyboard
local isPad = input.UserInputType.Name:find("Gamepad")
if isKey or isPad then
if conn then
conn:Disconnect()
conn = nil
end
isRebindingMenuKey = false
if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
local cur = Crown.MenuToggleKey or Enum.KeyCode.K
if sourceBtn then
sourceBtn.Text = richItalic(cur.Name)
end
elseif
input.KeyCode == Enum.KeyCode.Backspace
or input.KeyCode == Enum.KeyCode.Delete
or input.KeyCode == Enum.KeyCode.ButtonSelect
then
setMenuToggleKey(Enum.KeyCode.K)
elseif input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
setMenuToggleKey(input.KeyCode)
else
local cur = Crown.MenuToggleKey or Enum.KeyCode.K
if sourceBtn then
sourceBtn.Text = richItalic(cur.Name)
end
end
end
end)
end
local pcToggleConn = UserInputService.InputBegan:Connect(function(input)
if isRebindingMenuKey or (Crown._ListeningBindCount or 0) > 0 then
return
end
if UserInputService:GetFocusedTextBox() then
return
end
if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType.Name:find("Gamepad") then
local targetKey = Crown.MenuToggleKey or menuToggleKey or Enum.KeyCode.K
if
input.KeyCode == targetKey or (
targetKey == Enum.KeyCode.RightShift and input.KeyCode == Enum.KeyCode.Insert
)
then
if not Crown._KittyUIActive then
MainFrame.Visible = not MainFrame.Visible
if MainFrame.Visible then
local targetScale = MainUIScale.Scale
MainUIScale.Scale = targetScale * 0.9
anim(MainUIScale, { Scale = targetScale }, 0.32, Enum.EasingStyle.Back)
end
syncMouseBehavior()
end
end
for _, bindData in ipairs(Crown.RegisteredKeybinds or {}) do
if bindData.Key == input.KeyCode and bindData.Toggle then
if Crown.FireKeybind then
Crown.FireKeybind(bindData)
else
bindData.Toggle()
end
end
end
end
end)
table.insert(Crown.Connections, pcToggleConn)
do
local MobileKeybindsContainer = Instance.new("Frame")
MobileKeybindsContainer.Name = "CrownMobileKeybinds"
MobileKeybindsContainer.Size = UDim2.new(1, 0, 1, 0)
MobileKeybindsContainer.Position = UDim2.new(0, 0, 0, 0)
MobileKeybindsContainer.BackgroundTransparency = 1
MobileKeybindsContainer.BorderSizePixel = 0
MobileKeybindsContainer.ZIndex = 115
MobileKeybindsContainer.Parent = ScreenGui
Crown.MobileKeybindsContainer = MobileKeybindsContainer
local activeEntriesById = {}
local SHORT_KEY_MAP = {
LeftShift = "LSH",
RightShift = "RSH",
LeftControl = "LCT",
RightControl = "RCT",
LeftAlt = "LAL",
RightAlt = "RAL",
BackSlash = "\\",
Backquote = "`",
ButtonL1 = "L1",
ButtonR1 = "R1",
ButtonL2 = "L2",
ButtonR2 = "R2",
ButtonX = "X",
ButtonY = "Y",
ButtonA = "A",
ButtonB = "B",
Space = "SPC",
}
local function formatCompactKeyBadge(keyName)
if not keyName or keyName == "None" or keyName == "Unknown" then
return "M"
end
return SHORT_KEY_MAP[keyName] or (#keyName <= 4 and keyName:upper() or keyName:sub(1, 3):upper())
end
local function formatMobileBtnTitle(name)
local clean = tostring(name or "Key")
clean = clean:gsub(" Engine$", ""):gsub(" & Max FPS Cap", "")
if #clean > 16 then
clean = clean:sub(1, 15) .. "."
end
return clean
end
local function getMobViewportSize()
local cam = workspace.CurrentCamera or Camera
return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
end
local function parseSavedMobFrac(raw)
if type(raw) ~= "string" or raw == "" then
return nil, nil
end
local sx, sy = raw:match("^([%d%.%-]+),([%d%.%-]+)$")
local fx, fy = tonumber(sx), tonumber(sy)
if fx and fy then
return math.clamp(fx, 0, 0.98), math.clamp(fy, 0, 0.98)
end
return nil, nil
end
local function clampMobXY(px, py, btnSize, vp)
local maxX = math.max(8, vp.X - btnSize - 6)
local maxY = math.max(8, vp.Y - btnSize - 6)
return math.clamp(math.floor(px + 0.5), 6, maxX), math.clamp(math.floor(py + 0.5), 6, maxY)
end
local function isBindDataCurrentlyActive(bindData)
if not bindData then
return false
end
if bindData.GetActive then
local ok, res = pcall(bindData.GetActive)
if ok then
return res == true
end
end
return (Crown.Settings[bindData.Name .. "_Enabled"] == true)
or (Crown.Settings[bindData.Name] == true)
or (bindData.DisplayName ~= nil and Crown.Settings[bindData.DisplayName] == true)
end
local function shouldShowMobileBind(bindData)
if Crown.Settings["Mobile Keybinds_Enabled"] ~= true then
return false
end
if not bindData then
return false
end
if bindData.MobPinned == true then
return true
end
local autoShow = Crown.Settings["Mobile Keybinds_AutoShow"]
if autoShow == nil then
autoShow = true
end
if autoShow and bindData.Key and bindData.Key ~= Enum.KeyCode.Unknown then
return true
end
return false
end
local function applyEntryVisuals(entry)
if not entry or not entry.Button or not entry.Button.Parent then
return
end
local isAct = isBindDataCurrentlyActive(entry.Bind)
local transpPct = tonumber(Crown.Settings["Mobile Keybinds_ButtonTransparency"]) or 15
local bgTransp = math.clamp(transpPct / 100, 0, 0.85)
local keyName = (entry.Bind and entry.Bind.Key and entry.Bind.Key ~= Enum.KeyCode.Unknown) and entry.Bind.Key.Name
or "None"
entry.Button.BackgroundColor3 = Palette.SidebarBg
entry.Button.BackgroundTransparency = bgTransp
entry.Stroke.Color = isAct and Palette.Accent or Palette.BorderActive
entry.Stroke.Thickness = isAct and 1.5 or 1
entry.Label.TextColor3 = isAct and Palette.TextActive or Palette.ButtonText
entry.StatusBar.BackgroundColor3 = isAct and Palette.Accent or Palette.Divider
entry.StatusBar.BackgroundTransparency = isAct and 0 or 0.45
entry.KeyBadge.Text = formatCompactKeyBadge(keyName)
entry.KeyBadge.TextColor3 = isAct and Palette.Accent or Palette.KeybindText
end
local function createMobileKeybindWidget(bindData)
local btnSize = math.clamp(tonumber(Crown.Settings["Mobile Keybinds_ButtonSize"]) or 46, 34, 72)
local btn = Instance.new("TextButton")
btn.Name = "MobBind_" .. tostring(bindData.SettingKey or bindData.Name)
btn.Size = UDim2.new(0, btnSize, 0, btnSize)
btn.BackgroundColor3 = Palette.SidebarBg
btn.BackgroundTransparency = 0.15
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Text = ""
btn.ZIndex = 116
btn.Parent = MobileKeybindsContainer
local corner = Instance.new("UICorner", btn)
corner.CornerRadius = UDim.new(0, 7)
local stroke = Instance.new("UIStroke", btn)
stroke.Color = Palette.BorderActive
stroke.Thickness = 1
local kBadge = Instance.new("TextLabel", btn)
kBadge.Name = "Badge"
kBadge.Size = UDim2.new(1, -6, 0, 10)
kBadge.Position = UDim2.new(0, 3, 0, 3)
kBadge.BackgroundTransparency = 1
kBadge.Font = Enum.Font.RobotoMono
kBadge.Text = "M"
kBadge.TextSize = 8
kBadge.TextXAlignment = Enum.TextXAlignment.Right
kBadge.ZIndex = 117
local lbl = Instance.new("TextLabel", btn)
lbl.Name = "Title"
lbl.Size = UDim2.new(1, -8, 1, -18)
lbl.Position = UDim2.new(0, 4, 0, 11)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBold
lbl.Text = formatMobileBtnTitle(bindData.DisplayName or bindData.Name)
lbl.TextWrapped = true
lbl.TextSize = math.clamp(math.floor(btnSize * 0.2 + 0.5), 8, 13)
lbl.LineHeight = 0.92
lbl.ZIndex = 117
local bar = Instance.new("Frame", btn)
bar.Name = "StatusBar"
bar.Size = UDim2.new(0.55, 0, 0, 2)
bar.Position = UDim2.new(0.225, 0, 1, -4)
bar.BorderSizePixel = 0
bar.ZIndex = 117
local barCorner = Instance.new("UICorner", bar)
barCorner.CornerRadius = UDim.new(0, 1)
local entry =
{ Button = btn, Stroke = stroke, Label = lbl, KeyBadge = kBadge, StatusBar = bar, Bind = bindData, SizePx = btnSize }
local pressMoveConn = nil
local isPressing = false
local wasDragged = false
local dragStartPos, startAbsX, startAbsY = nil, 0, 0
local pressInput = nil
local pressIsTouch = false
btn.InputBegan:Connect(function(input)
if
input.UserInputType ~= Enum.UserInputType.Touch
and input.UserInputType ~= Enum.UserInputType.MouseButton1
then
return
end
if pressMoveConn then
pressMoveConn:Disconnect()
pressMoveConn = nil
end
isPressing = true
wasDragged = false
dragStartPos = input.Position
pressInput = input
pressIsTouch = input.UserInputType == Enum.UserInputType.Touch
local curSize = entry.SizePx or btnSize
local vp = getMobViewportSize()
local cx, cy = clampMobXY(btn.Position.X.Offset, btn.Position.Y.Offset, curSize, vp)
startAbsX, startAbsY = cx, cy
pressMoveConn = UserInputService.InputChanged:Connect(function(chg)
if not isPressing then
return
end
if pressIsTouch then
if chg.UserInputType ~= Enum.UserInputType.Touch or chg ~= pressInput then
return
end
elseif chg.UserInputType ~= Enum.UserInputType.MouseMovement then
return
end
local delta = chg.Position - dragStartPos
if delta.Magnitude > 8 and Crown.Settings["Mobile Keybinds_LockPositions"] ~= true then
wasDragged = true
local liveVp = getMobViewportSize()
local nx, ny = clampMobXY(startAbsX + delta.X, startAbsY + delta.Y, entry.SizePx or btnSize, liveVp)
btn.Position = UDim2.new(0, nx, 0, ny)
end
end)
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End and isPressing then
isPressing = false
if pressMoveConn then
pressMoveConn:Disconnect()
pressMoveConn = nil
end
if wasDragged then
local liveVp = getMobViewportSize()
local settingId = (bindData.SettingKey or bindData.Name) .. "_MobPos"
local fx = math.clamp(btn.Position.X.Offset / math.max(1, liveVp.X), 0, 0.98)
local fy = math.clamp(btn.Position.Y.Offset / math.max(1, liveVp.Y), 0, 0.98)
setOpt(settingId, string.format("%.4f,%.4f", fx, fy))
else
if bindData.Toggle then
if Crown.FireKeybind then
Crown.FireKeybind(bindData)
else
bindData.Toggle()
end
end
applyEntryVisuals(entry)
end
end
end)
end)
applyEntryVisuals(entry)
return entry
end
function Crown.SyncBindStates()
for _, entry in pairs(activeEntriesById) do
applyEntryVisuals(entry)
end
end
function Crown.RefreshBindButtons()
for _, bindData in ipairs(Crown.RegisteredKeybinds or {}) do
if bindData.RefreshBindVisual then
pcall(bindData.RefreshBindVisual)
end
end
end
function Crown.RebuildBindWidgets()
local showUi = true
if MobileButton and MobileButton.Parent then
MobileButton.Visible = showUi
end
local btnSize = math.clamp(tonumber(Crown.Settings["Mobile Keybinds_ButtonSize"]) or 46, 34, 72)
local vp = getMobViewportSize()
local wantedIds = {}
local slotIdx = 0
local gap = 8
local step = btnSize + gap
local startY = math.max(48, math.floor(vp.Y * 0.18))
local maxPerCol = math.max(2, math.floor((vp.Y - startY - 24) / step))
for _, bindData in ipairs(Crown.RegisteredKeybinds or {}) do
local id = bindData.SettingKey or bindData.Name
if shouldShowMobileBind(bindData) and not wantedIds[id] then
wantedIds[id] = true
slotIdx = slotIdx + 1
local entry = activeEntriesById[id]
if not entry or not entry.Button or not entry.Button.Parent then
entry = createMobileKeybindWidget(bindData)
activeEntriesById[id] = entry
end
entry.Bind = bindData
entry.SizePx = btnSize
entry.Button.Size = UDim2.new(0, btnSize, 0, btnSize)
entry.Label.TextSize = math.clamp(math.floor(btnSize * 0.2 + 0.5), 8, 13)
entry.Label.Text = formatMobileBtnTitle(bindData.DisplayName or bindData.Name)
local posKey = id .. "_MobPos"
local fx, fy = parseSavedMobFrac(Crown.Settings[posKey])
local px, py
if fx and fy then
px, py = clampMobXY(fx * vp.X, fy * vp.Y, btnSize, vp)
else
local col = math.floor((slotIdx - 1) / maxPerCol)
local row = (slotIdx - 1) % maxPerCol
local rawX = vp.X - btnSize - 14 - (col * step)
local rawY = startY + (row * step)
px, py = clampMobXY(rawX, rawY, btnSize, vp)
end
entry.Button.Position = UDim2.new(0, px, 0, py)
applyEntryVisuals(entry)
end
end
for id, entry in pairs(activeEntriesById) do
if not wantedIds[id] then
if entry.Button and entry.Button.Parent then
pcall(function()
entry.Button:Destroy()
end)
end
activeEntriesById[id] = nil
end
end
end
function Crown.BindSyncTicker(changedKey)
if type(changedKey) == "string" and changedKey:sub(1, 15) == "Mobile Keybinds" then
if changedKey == "Mobile Keybinds_ButtonTransparency" then
Crown.SyncBindStates()
else
Crown.RebuildBindWidgets()
end
else
Crown.SyncBindStates()
end
end
function Crown.ResetBindPositions()
if MobileButton and MobileButton.Parent then
MobileButton.Position = UDim2.new(0, 14, 0.45, 0)
end
for _, bindData in ipairs(Crown.RegisteredKeybinds or {}) do
local posKey = (bindData.SettingKey or bindData.Name) .. "_MobPos"
if Crown.Settings[posKey] ~= nil and Crown.Settings[posKey] ~= "" then
setOpt(posKey, "")
end
end
Crown.RebuildBindWidgets()
toastMsg("Mobile Keybinds", "Reset mobile button positions to default layout.", "info", 2.0)
end
function Crown.HitBindArea(pos)
if not pos or Crown.Settings["Mobile Keybinds_Enabled"] ~= true then
return false
end
local inset = Vector2.zero
if GuiService then
local ok, gi = pcall(function()
return GuiService:GetGuiInset()
end)
if ok and gi then
inset = gi
end
end
for _, entry in pairs(activeEntriesById) do
local btn = entry.Button
if btn and btn.Parent and btn.Visible then
local p = btn.AbsolutePosition
local s = btn.AbsoluteSize
if s.X > 0 and s.Y > 0 then
if
(pos.X >= p.X and pos.X <= (p.X + s.X) and pos.Y >= p.Y and pos.Y <= (p.Y + s.Y))
or (
pos.X >= p.X
and pos.X <= (p.X + s.X)
and (pos.Y - inset.Y) >= p.Y
and (pos.Y - inset.Y) <= (p.Y + s.Y)
)
then
return true
end
end
end
end
return false
end
hookSkin(function()
Crown.SyncBindStates()
end)
regOpt("Mobile Keybinds_Enabled", isMobile, function()
Crown.RebuildBindWidgets()
end)
regOpt("Mobile Keybinds_AutoShow", true, function()
Crown.RebuildBindWidgets()
end)
regOpt("Mobile Keybinds_TapToPin", isMobile, function()
Crown.RefreshBindButtons()
end)
regOpt("Mobile Keybinds_LockPositions", false)
regOpt("Mobile Keybinds_ButtonSize", 46, function()
Crown.RebuildBindWidgets()
end)
regOpt("Mobile Keybinds_ButtonTransparency", 15, function()
Crown.SyncBindStates()
end)
end
Crown.DragHud(MainFrame, nil, {
CanBegin = function(input)
local mousePos = input.Position
local curScale = (Crown.MainUIScale and Crown.MainUIScale.Scale) or 1.0
return mousePos.Y <= MainFrame.AbsolutePosition.Y + (36 * curScale)
end,
})
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(1, -16, 0, Crown.TouchUI and 48 or 40)
Sidebar.Position = UDim2.new(0, 8, 0, 30)
Sidebar.BackgroundColor3 = Palette.SidebarBg
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
Crown.Sidebar = Sidebar
bindSkin(Sidebar, "BackgroundColor3", "SidebarBg")
do
local sideStroke = Instance.new("UIStroke", Sidebar)
sideStroke.Thickness = 1
sideStroke.Transparency = 0.35
bindSkin(sideStroke, "Color", "Border")
end
local sideCorner = Instance.new("UICorner", Sidebar)
sideCorner.CornerRadius = UDim.new(0, Crown.TouchUI and 12 or 8)
local RailStack = Instance.new("Frame")
RailStack.Name = "RailStack"
RailStack.Size = UDim2.new(1, 0, 1, 0)
RailStack.Position = UDim2.new(0, 4, 0, 0)
RailStack.BackgroundTransparency = 1
RailStack.Parent = Sidebar
local railFlow = Instance.new("UIListLayout", RailStack)
railFlow.HorizontalAlignment = Enum.HorizontalAlignment.Center
railFlow.FillDirection = Enum.FillDirection.Horizontal
railFlow.VerticalAlignment = Enum.VerticalAlignment.Center
railFlow.Padding = UDim.new(0, 3)
railFlow.SortOrder = Enum.SortOrder.LayoutOrder
local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Name = "HeaderTitle"
HeaderTitle.Size = UDim2.new(1, -190, 0, 20)
HeaderTitle.TextTruncate = Enum.TextTruncate.AtEnd
HeaderTitle.Position = UDim2.new(0, 38, 0, 7)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Font = Enum.Font.GothamBlack
HeaderTitle.RichText = true
HeaderTitle.Text = "<b>DASHBOARD</b>"
HeaderTitle.TextColor3 = Palette.TextActive
HeaderTitle.TextSize = 15
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = MainFrame
bindSkin(HeaderTitle, "TextColor3", "TextActive")
local brandChip = Instance.new("CanvasGroup")
brandChip.Name = "HRBrandChip"
brandChip.Size = UDim2.new(0, 24, 0, 24)
brandChip.Position = UDim2.new(0, 10, 0, 6)
brandChip.BackgroundColor3 = Color3.fromRGB(10, 8, 16)
brandChip.BorderSizePixel = 0
brandChip.ZIndex = 60
brandChip.Parent = MainFrame
local brandChipC = Instance.new("UICorner", brandChip)
brandChipC.CornerRadius = UDim.new(0, 5)
local brandChipStroke = Instance.new("UIStroke", brandChip)
brandChipStroke.Color = Color3.fromRGB(100, 150, 255)
brandChipStroke.Thickness = 1
brandChipStroke.Transparency = 0.35
Crown.bindSkin(brandChipStroke, "Color", "Accent")
local brandChipGrad = Instance.new("UIGradient", brandChip)
brandChipGrad.Rotation = 60
brandChipGrad.Color = ColorSequence.new(Color3.fromRGB(100, 150, 255), Color3.fromRGB(52, 86, 172))
local chipText = Instance.new("TextLabel")
chipText.Name = "CrownIcon"
chipText.BackgroundTransparency = 1
chipText.AnchorPoint = Vector2.new(0.5, 0.5)
chipText.Position = UDim2.new(0.5, 0, 0.5, 0)
chipText.Size = UDim2.new(1, 0, 1, 0)
chipText.Font = Enum.Font.GothamBlack
chipText.Text = "R"
chipText.TextColor3 = Color3.fromRGB(255, 255, 255)
chipText.TextSize = 11
chipText.ZIndex = 62
chipText.Parent = brandChip
local chipScale = Instance.new("UIScale")
chipScale.Scale = 1
chipScale.Parent = brandChip
sizeHook("button", function(bs)
local chipSz = math.clamp(math.floor(24 * bs + 0.5), 20, 44)
chipScale.Scale = chipSz / 24
HeaderTitle.Position = UDim2.new(0, chipSz + 16, 0, 7)
end)
Crown.attachLogoImage(brandChip, 2, 63, 0.2, { chipText })
bindSkin(brandChip, "BackgroundColor3", "Accent")
regOpt("Menu_ToggleKey", "K", function(v)
setMenuToggleKey(v)
end)
local Watermark = Instance.new("TextLabel")
Watermark.Name = "Watermark"
Watermark.Size = UDim2.new(0, 110, 0, 22)
Watermark.Position = UDim2.new(1, -122, 0, 8)
Watermark.BackgroundTransparency = 1
Watermark.Font = Enum.Font.GothamMedium
Watermark.Text = "RICK v1"
Watermark.TextColor3 = Palette.TextDim
Watermark.TextSize = 10
Watermark.TextXAlignment = Enum.TextXAlignment.Right
Watermark.Parent = MainFrame
bindSkin(Watermark, "TextColor3", "TextDim")
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -20, 1, Crown.TouchUI and -98 or -86)
ContentArea.Position = UDim2.new(0, 10, 0, Crown.TouchUI and 88 or 76)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent = MainFrame
local railIconTargets = {}
local function tintRailIcon(tabId, color, duration)
local targets = railIconTargets[tabId]
if not targets then
return
end
for i = 1, #targets.strokes do
local st = targets.strokes[i]
if duration and duration > 0 then
anim(st, { Color = color }, duration)
else
st.Color = color
end
end
for i = 1, #targets.fills do
local fl = targets.fills[i]
if duration and duration > 0 then
anim(fl, { BackgroundColor3 = color }, duration)
else
fl.BackgroundColor3 = color
end
end
end
local function buildRailIcon(parentBtn, tabId)
local holder = Instance.new("Frame")
holder.Name = "VectorIcon"
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.new(0.5, 0, 0.5, 0)
holder.Size = UDim2.new(0, 20, 0, 20)
holder.BackgroundTransparency = 1
holder.BorderSizePixel = 0
holder.Parent = parentBtn
local strokes = {}
local fills = {}
-- {kind, cx, cy, outerW, outerH, radius, thickness, zIndex, maskBg, rotation}; kind "s" = outline, "f" = solid
local RAIL_ICONS = {
ESP = {
{"s", 10, 10, 18, 10.4, 99, 1.4, 1, false, 0},
{"s", 10, 10, 6.4, 6.4, 99, 1.3, 2, false, 0},
{"f", 10, 10, 2.2, 2.2, 99, 0, 3, false, 0},
},
Combat = {
{"s", 10, 10, 13.6, 13.6, 99, 1.4, 1, false, 0},
{"f", 10, 3, 1.5, 4.2, 0.7, 0, 2, false, 0},
{"f", 10, 17, 1.5, 4.2, 0.7, 0, 2, false, 0},
{"f", 3, 10, 4.2, 1.5, 0.7, 0, 2, false, 0},
{"f", 17, 10, 4.2, 1.5, 0.7, 0, 2, false, 0},
{"f", 10, 10, 2.4, 2.4, 99, 0, 3, false, 0},
},
Killer = {
{"f", 11.54, 8.46, 2.4, 9.5, 1, 0, 2, false, 45},
{"f", 8, 12, 7.2, 1.8, 0.9, 0, 3, false, 45},
{"f", 6.23, 13.77, 1.9, 3.6, 0.9, 0, 2, false, 45},
{"f", 4.68, 15.32, 2.8, 2.8, 99, 0, 2, false, 0},
},
Misc = {
{"f", 10, 5, 14.5, 1.5, 99, 0, 1, false, 0},
{"s", 7, 5, 5.6, 5.6, 99, 1.3, 2, true, 0},
{"f", 10, 10, 14.5, 1.5, 99, 0, 1, false, 0},
{"s", 13.5, 10, 5.6, 5.6, 99, 1.3, 2, true, 0},
{"f", 10, 15, 14.5, 1.5, 99, 0, 1, false, 0},
{"s", 8.5, 15, 5.6, 5.6, 99, 1.3, 2, true, 0},
},
Dashboard = {
{"f", 5.6, 5.6, 7.2, 7.2, 2, 0, 1, false, 0},
{"s", 14.4, 5.6, 7.2, 7.2, 2, 1.3, 1, false, 0},
{"s", 5.6, 14.4, 7.2, 7.2, 2, 1.3, 1, false, 0},
{"f", 14.4, 14.4, 7.2, 7.2, 2, 0, 2, false, 0},
},
["Lobby Statistics"] = {
{"f", 4.5, 13.5, 3.2, 6, 1, 0, 1, false, 0},
{"f", 10, 11.5, 3.2, 10, 1, 0, 1, false, 0},
{"f", 15.5, 10, 3.2, 13, 1, 0, 1, false, 0},
{"f", 10, 18.2, 16, 1.2, 0.6, 0, 1, false, 0},
},
Configs = {
{"s", 10, 10, 12, 12, 99, 1.5, 1, false, 0},
{"f", 10, 3, 2.4, 3.2, 0.8, 0, 2, false, 0},
{"f", 14.95, 5.05, 2.4, 3.2, 0.8, 0, 2, false, 45},
{"f", 17, 10, 2.4, 3.2, 0.8, 0, 2, false, 90},
{"f", 14.95, 14.95, 2.4, 3.2, 0.8, 0, 2, false, 135},
{"f", 10, 17, 2.4, 3.2, 0.8, 0, 2, false, 180},
{"f", 5.05, 14.95, 2.4, 3.2, 0.8, 0, 2, false, 225},
{"f", 3, 10, 2.4, 3.2, 0.8, 0, 2, false, 270},
{"f", 5.05, 5.05, 2.4, 3.2, 0.8, 0, 2, false, 315},
{"f", 10, 10, 2.6, 2.6, 99, 0, 3, false, 0},
},
}
local spec = RAIL_ICONS[tabId] or RAIL_ICONS.Configs
for i = 1, #spec do
local p = spec[i]
local isStroke = p[1] == "s"
local thick = p[7]
local fw, fh = p[4], p[5]
if isStroke then
fw, fh = fw - 2 * thick, fh - 2 * thick
end
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.new(0, p[2], 0, p[3])
f.Size = UDim2.new(0, fw, 0, fh)
f.Rotation = p[10]
f.BorderSizePixel = 0
f.ZIndex = p[8]
if p[6] > 0 then
local c = Instance.new("UICorner", f)
c.CornerRadius = (p[6] >= 99) and UDim.new(1, 0) or UDim.new(0, p[6])
end
if isStroke then
if p[9] then
f.BackgroundColor3 = Palette.SidebarBg
f.BackgroundTransparency = 0
bindSkin(f, "BackgroundColor3", "SidebarBg")
else
f.BackgroundTransparency = 1
end
local s = Instance.new("UIStroke", f)
s.Color = Palette.TabDim
s.Thickness = thick
strokes[#strokes + 1] = s
else
f.BackgroundColor3 = Palette.TabDim
f.BackgroundTransparency = 0
fills[#fills + 1] = f
end
f.Parent = holder
end
railIconTargets[tabId] = { strokes = strokes, fills = fills }
return holder
end
local function focusRailTab(tabId)
if
Crown.CurrentTab == tabId
and Crown.TabPages[tabId]
and Crown.TabPages[tabId].Visible
and Crown.TabPages[tabId].GroupTransparency == 0
then
return
end
Crown.CurrentTab = tabId
if HeaderTitle then
HeaderTitle.Text = "<b>" .. string.upper(tostring(tabId)) .. "</b>"
end
for id, page in pairs(Crown.TabPages) do
if id == tabId then
page.Visible = true
local tabSearch = Crown.TabSearch[tabId]
if tabSearch then
pcall(tabSearch.Sync)
end
page.Position = UDim2.new(0, 0, 0, 20)
page.GroupTransparency = 0.7
anim(page, { GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, 0.34)
else
page.Visible = false
end
end
for id, btn in pairs(Crown.TabButtons) do
local isSel = (id == tabId)
tintRailIcon(id, isSel and Palette.TabActive or Palette.TabDim, 0.12)
local notch = btn:FindFirstChild("RailNotch")
if notch then
anim(notch, { BackgroundTransparency = isSel and 0 or 1 }, 0.14)
end
local chipFill = btn:FindFirstChild("RailFill")
if chipFill then
anim(chipFill, { BackgroundTransparency = isSel and 0.72 or 1 }, 0.2)
end
local chipScale = btn:FindFirstChild("RailScale")
if chipScale then
if isSel then
chipScale.Scale = 0.78
anim(chipScale, { Scale = 1 }, 0.36, Enum.EasingStyle.Back)
else
chipScale.Scale = 1
end
end
local tst = btn:FindFirstChildOfClass("UIStroke")
if tst then
anim(tst, { Transparency = isSel and 0.5 or 1 }, 0.14)
end
end
end
local function registerRailTab(id, iconAsset, order)
local btn = Instance.new("TextButton")
btn.Name = string.format("RailChip_%02d_%s", order or 1, id)
btn.LayoutOrder = order or 1
btn.Size = UDim2.new(0, 40, 0, Crown.TouchUI and 38 or 30)
local btnCorner = Instance.new("UICorner", btn)
btnCorner.CornerRadius = UDim.new(0, 10)
local btnStroke = Instance.new("UIStroke", btn)
btnStroke.Color = Palette.Accent
btnStroke.Thickness = 1
btnStroke.Transparency = 1
bindSkin(btnStroke, "Color", "Accent")
btn.BackgroundTransparency = 1
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Text = ""
btn.Parent = RailStack
local chipFill = Instance.new("Frame", btn)
chipFill.Name = "RailFill"
chipFill.Size = UDim2.new(1, -4, 1, -4)
chipFill.Position = UDim2.new(0, 2, 0, 2)
chipFill.BackgroundColor3 = Palette.Accent
chipFill.BackgroundTransparency = 1
chipFill.BorderSizePixel = 0
chipFill.ZIndex = 0
bindSkin(chipFill, "BackgroundColor3", "Accent")
local chipFillC = Instance.new("UICorner", chipFill)
chipFillC.CornerRadius = UDim.new(0, 9)
local notch = Instance.new("Frame", btn)
notch.Name = "RailNotch"
notch.AnchorPoint = Vector2.new(0, 0.5)
notch.Position = UDim2.new(0, 1, 0.5, 0)
notch.Size = UDim2.new(0, 2, 0, 12)
notch.BackgroundColor3 = Palette.Accent
notch.BackgroundTransparency = 1
notch.BorderSizePixel = 0
notch.ZIndex = 2
bindSkin(notch, "BackgroundColor3", "Accent")
local notchC = Instance.new("UICorner", notch)
notchC.CornerRadius = UDim.new(0, 1)
local chipScale = Instance.new("UIScale", btn)
chipScale.Name = "RailScale"
chipScale.Scale = 1
buildRailIcon(btn, id)
hookSkin(function()
if not btn or not btn.Parent then
return
end
tintRailIcon(id, (Crown.CurrentTab == id) and Palette.TabActive or Palette.TabDim, 0)
end)
sizeHook("button", function(bs)
if not btn or not btn.Parent then
return
end
btn.Size = UDim2.new(0, 40, 0, math.clamp(Crown.TF(math.floor(30 * bs + 0.5), 38), 26, 48))
end)
btn.MouseEnter:Connect(function()
if Crown.CurrentTab ~= id then
tintRailIcon(id, Palette.TabHover, 0.1)
end
end)
btn.MouseLeave:Connect(function()
if Crown.CurrentTab ~= id then
tintRailIcon(id, Palette.TabDim, 0.1)
end
end)
btn.MouseButton1Click:Connect(function()
focusRailTab(id)
end)
local page = Instance.new("CanvasGroup")
page.Name = "RailPage_" .. id
page.Size = UDim2.new(1, 0, 1, 0)
page.BackgroundTransparency = 1
page.BorderSizePixel = 0
page.Visible = false
page.Parent = ContentArea
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Scroll"
scroll.Size = UDim2.new(1, 0, 1, 0)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = Crown.TouchUI and 6 or 4
scroll.ScrollBarImageColor3 = Palette.Accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = page
bindSkin(scroll, "ScrollBarImageColor3", "Accent")
do
local SH = Crown.TouchUI and 36 or 28
local TXT = Crown.TouchUI and 14 or 12
local BW = Crown.TouchUI and 52 or 44
local bar = Instance.new("Frame")
bar.Name = "SearchBar"
bar.Size = UDim2.new(1, -8, 0, SH)
bar.Position = UDim2.new(0, 2, 0, 2)
bar.BackgroundColor3 = Palette.InputBg
bar.BorderSizePixel = 0
bar.Visible = false
bar.Parent = page
bindSkin(bar, "BackgroundColor3", "InputBg")
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, Crown.TouchUI and 10 or 6)
local barStroke = Instance.new("UIStroke", bar)
barStroke.Thickness = 1
barStroke.Color = Palette.Border
bindSkin(barStroke, "Color", "Border")
local function mkBtn(btnName, btnText, w, rightOff)
local b = Instance.new("TextButton")
b.Name = btnName
b.AutoButtonColor = false
b.AnchorPoint = Vector2.new(1, 0.5)
b.Size = UDim2.new(0, w, 1, -8)
b.Position = UDim2.new(1, rightOff, 0.5, 0)
b.BackgroundColor3 = Palette.ButtonBg
b.BorderSizePixel = 0
b.Font = Enum.Font.GothamMedium
b.Text = btnText
b.TextSize = TXT - 2
b.TextColor3 = Palette.ButtonText
b.Parent = bar
Instance.new("UICorner", b).CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
bindSkin(b, "BackgroundColor3", "ButtonBg")
bindSkin(b, "TextColor3", "ButtonText")
return b
end
local closeBtn = mkBtn("CollapseAll", "Close", BW, -4)
local openBtn = mkBtn("ExpandAll", "Open", BW, -(4 + BW + 4))
local clearBtn = mkBtn("ClearSearch", "X", 26, -(4 + BW + 4 + BW + 4))
clearBtn.Visible = false
local box = Instance.new("TextBox")
box.Name = "SearchBox"
box.BackgroundTransparency = 1
box.Position = UDim2.new(0, 10, 0, 0)
box.Size = UDim2.new(1, -(2 * BW + 46), 1, 0)
box.Font = Enum.Font.GothamMedium
box.TextSize = TXT
box.TextXAlignment = Enum.TextXAlignment.Left
box.ClearTextOnFocus = false
box.PlaceholderText = "Search features..."
box.Text = ""
box.TextColor3 = Palette.TextActive
box.PlaceholderColor3 = Palette.TextDim
box.TextTruncate = Enum.TextTruncate.AtEnd
box.Parent = bar
bindSkin(box, "TextColor3", "TextActive")
bindSkin(box, "PlaceholderColor3", "TextDim")
local emptyLbl = Instance.new("TextLabel")
emptyLbl.Name = "NoResults"
emptyLbl.BackgroundTransparency = 1
emptyLbl.Size = UDim2.new(1, 0, 0, 40)
emptyLbl.Position = UDim2.new(0, 0, 0, SH + 14)
emptyLbl.Font = Enum.Font.GothamMedium
emptyLbl.TextSize = TXT
emptyLbl.Text = "No features match"
emptyLbl.TextColor3 = Palette.TextDim
emptyLbl.Visible = false
emptyLbl.Parent = page
bindSkin(emptyLbl, "TextColor3", "TextDim")
local hasCards = false
local function syncBar()
if not hasCards then
for _, d in ipairs(scroll:GetDescendants()) do
if d:IsA("Frame") and d.Name:sub(1, 5) == "Card_" then
hasCards = true
break
end
end
end
bar.Visible = hasCards
local off = hasCards and (SH + 6) or 0
scroll.Position = UDim2.new(0, 0, 0, off)
scroll.Size = UDim2.new(1, 0, 1, -off)
end
box:GetPropertyChangedSignal("Text"):Connect(function()
local q = box.Text
clearBtn.Visible = (q ~= "")
local n = Crown.FilterTab(id, q)
emptyLbl.Visible = (q ~= "" and n == 0)
scroll.CanvasPosition = Vector2.new(0, 0)
end)
clearBtn.MouseButton1Click:Connect(function()
box.Text = ""
end)
openBtn.MouseButton1Click:Connect(function()
Crown.SetAllModules(id, true)
end)
closeBtn.MouseButton1Click:Connect(function()
Crown.SetAllModules(id, false)
end)
Crown.TabSearch[id] = { Sync = syncBar, Box = box }
end
local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
local padding = Instance.new("UIPadding", scroll)
padding.PaddingTop = UDim.new(0, 4)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 2)
padding.PaddingRight = UDim.new(0, 6)
Crown.TabPages[id] = page
Crown.TabButtons[id] = btn
return scroll
end
local activeColorPicker, activeOverlay = nil, nil
local function hidePicker()
if activeColorPicker then
activeColorPicker:Destroy()
activeColorPicker = nil
end
if activeOverlay then
activeOverlay:Destroy()
activeOverlay = nil
end
Crown.ColorPickerOverlay = nil
end
Crown.hidePicker = hidePicker
local function showPicker(anchorBtn, initialColor, onColorChanged)
if activeColorPicker then
hidePicker()
return
end
activeOverlay = Instance.new("TextButton", ScreenGui)
Crown.ColorPickerOverlay = activeOverlay
activeOverlay.Size = UDim2.new(1, 0, 1, 0)
activeOverlay.BackgroundTransparency = 1
activeOverlay.Text = ""
activeOverlay.ZIndex = 90
activeOverlay.MouseButton1Click:Connect(hidePicker)
local popup = Instance.new("Frame", ScreenGui)
popup.Name = "ColorPickerPopup"
popup.Size = UDim2.new(0, 140, 0, 145)
local ax, ay = anchorBtn.AbsolutePosition.X, anchorBtn.AbsolutePosition.Y
popup.Position = UDim2.new(
0,
math.clamp(ax + 20, 10, ScreenGui.AbsoluteSize.X - 150),
0,
math.clamp(ay - 20, 10, ScreenGui.AbsoluteSize.Y - 155)
)
popup.BackgroundColor3 = Palette.PopupBg
popup.BorderSizePixel = 0
popup.ZIndex = 95
activeColorPicker = popup
local popCorner = Instance.new("UICorner", popup)
popCorner.CornerRadius = UDim.new(0, 6)
local popStroke = Instance.new("UIStroke", popup)
popStroke.Color = Palette.PopupBorder
popStroke.Thickness = 1
local h, s, v = Color3.toHSV(initialColor or Color3.fromRGB(255, 255, 255))
local svBox = Instance.new("ImageButton", popup)
svBox.Size = UDim2.new(1, -16, 0, 75)
svBox.Position = UDim2.new(0, 8, 0, 8)
svBox.Image = "rbxassetid://4155801252"
svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
svBox.BorderSizePixel = 0
svBox.AutoButtonColor = false
svBox.ZIndex = 96
local svCursor = Instance.new("Frame", svBox)
svCursor.Size = UDim2.new(0, 5, 0, 5)
svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
svCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
svCursor.BorderSizePixel = 0
local svC = Instance.new("UICorner", svCursor)
svC.CornerRadius = UDim.new(1, 0)
local hueBar = Instance.new("TextButton", popup)
hueBar.Size = UDim2.new(1, -16, 0, 7)
hueBar.Position = UDim2.new(0, 8, 0, 88)
hueBar.BorderSizePixel = 0
hueBar.Text = ""
hueBar.AutoButtonColor = false
hueBar.ZIndex = 96
local hbC = Instance.new("UICorner", hueBar)
hbC.CornerRadius = UDim.new(1, 0)
local hueGrad = Instance.new("UIGradient", hueBar)
hueGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
})
local hexInput = Instance.new("TextBox", popup)
hexInput.Size = UDim2.new(1, -16, 0, 20)
hexInput.Position = UDim2.new(0, 8, 0, 102)
hexInput.BackgroundColor3 = Palette.InputBg
hexInput.BorderSizePixel = 0
hexInput.Font = Enum.Font.GothamMedium
hexInput.RichText = true
hexInput.Text = richItalic("#" .. (initialColor or Color3.fromRGB(255, 255, 255)):ToHex():upper())
hexInput.TextColor3 = Palette.TextActive
hexInput.TextSize = 10
hexInput.ZIndex = 96
local hiC = Instance.new("UICorner", hexInput)
hiC.CornerRadius = UDim.new(0, 4)
local function commitColor(c)
anchorBtn.BackgroundColor3 = c
hexInput.Text = richItalic("#" .. c:ToHex():upper())
if onColorChanged then
onColorChanged(c)
end
end
local function syncHSV()
local c = Color3.fromHSV(h, s, v)
svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
commitColor(c)
end
hexInput.FocusLost:Connect(function()
local raw = hexInput.Text:gsub("#", ""):gsub("%s+", "")
local success, newColor = pcall(function()
return Color3.fromHex(raw)
end)
if success and newColor then
h, s, v = Color3.toHSV(newColor)
syncHSV()
else
hexInput.Text = richItalic("#" .. Color3.fromHSV(h, s, v):ToHex():upper())
end
end)
local isDragSV, isDragHue = false, false
local svDragInput, hueDragInput = nil, nil
local svDragIsMouse, hueDragIsMouse = false, false
svBox.InputBegan:Connect(function(input)
if
input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch
then
isDragSV = true
isDragHue = false
svDragInput = input
svDragIsMouse = input.UserInputType == Enum.UserInputType.MouseButton1
s = math.clamp((input.Position.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
v = 1 - math.clamp((input.Position.Y - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
syncHSV()
end
end)
hueBar.InputBegan:Connect(function(input)
if
input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch
then
isDragHue = true
isDragSV = false
hueDragInput = input
hueDragIsMouse = input.UserInputType == Enum.UserInputType.MouseButton1
h = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
syncHSV()
end
end)
UserInputService.InputEnded:Connect(function(input)
if input == svDragInput then
isDragSV = false
svDragInput = nil
elseif input == hueDragInput then
isDragHue = false
hueDragInput = nil
elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
isDragSV = false
isDragHue = false
svDragInput = nil
hueDragInput = nil
end
end)
UserInputService.InputChanged:Connect(function(input)
if isDragSV then
if svDragIsMouse then
if input.UserInputType ~= Enum.UserInputType.MouseMovement then
return
end
elseif input ~= svDragInput then
return
end
s = math.clamp((input.Position.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
v = 1 - math.clamp((input.Position.Y - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
syncHSV()
elseif isDragHue then
if hueDragIsMouse then
if input.UserInputType ~= Enum.UserInputType.MouseMovement then
return
end
elseif input ~= hueDragInput then
return
end
h = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
syncHSV()
end
end)
end
Crown.WAlias = {
["Player ESP"] = "Player Vision",
["ESP Settings"] = "Vision Settings",
["Overlays"] = "HUD Overlays",
["Objective ESP"] = "Objective Tracker",
["World"] = "World Tracker",
["Master Switch"] = "Main Toggle",
["Survivor ESP"] = "Survivor Vision",
["Me ESP"] = "Self Vision",
["Killer ESP"] = "Killer Vision",
["Tracers"] = "Tracer Lines",
["Status Banner"] = "Match Status Bar",
["Keybinds Overlay"] = "Keybind List",
["Generator ESP"] = "Generator Tracker",
["Exit Gate ESP"] = "Exit Gate Tracker",
["Hook ESP"] = "Hook Tracker",
["Pallet ESP"] = "Pallet Tracker",
["Vaults ESP"] = "Vault Tracker",
["Bear Trap ESP"] = "Bear Trap Tracker",
["Zombie ESP"] = "Zombie Tracker",
["Hide Text"] = "Hide Labels",
["Highlight Silhouette"] = "Body Glow",
["Fill Color"] = "Glow Color",
["Fill Transparency"] = "Glow Opacity",
["Outline Color"] = "Edge Color",
["Outline Transparency"] = "Edge Opacity",
["Health State Colors"] = "Health Tint",
["Healthy Color"] = "Full HP Color",
["Injured Color"] = "Hurt Color",
["View Distance"] = "Show Distance",
["Hooks"] = "Show Hooks",
["View State"] = "Show State",
["View Item"] = "Show Items",
["View Survivor Elo"] = "Show Survivor Elo",
["View Killer Elo"] = "Show Killer Elo",
["Custom Name"] = "Custom Tag",
["Text Color"] = "Label Color",
["Text Stroke Color"] = "Label Outline",
["View Role & State"] = "Show Role & State",
["View Name"] = "Show Name",
["View Killer"] = "Show Killer Tag",
["Tracer Thickness"] = "Line Thickness",
["Tracer Transparency"] = "Line Opacity",
["Tracer Color"] = "Line Color",
["Team Adaptive Colors"] = "Auto Team Colors",
["Show Map"] = "Show Map Name",
["Show Killer"] = "Show Killer Name",
["Show Ability Cooldowns"] = "Show Skill Cooldowns",
["Show Performance Stats"] = "Show FPS Stats",
["Notification Duration"] = "Alert Duration",
["Show Visuals"] = "Show Visual Features",
["Show Bound Sub-Toggles"] = "Show Bound Toggles",
["Show Keybinds & Info"] = "Show Keys & Info",
["Show Title Header"] = "Show Panel Header",
["Show When Empty"] = "Show When Idle",
["Show Unbound / Inactive"] = "Show Idle Keys",
["Highlight Active State"] = "Mark Active Keys",
["Include Menu Key"] = "Add Menu Key",
["View Progress"] = "Show Progress",
["View Repairing Count"] = "Show Repair Count",
["View Completed Generators"] = "Show Done Generators",
["View Armed State"] = "Show Armed State",
["All Players"] = "Everyone",
["Killer"] = "Killer Only",
["Survivors"] = "Survivor Team",
["Objectives"] = "Objectives Only",
["Bottom"] = "Bottom Edge",
["Center"] = "Center Screen",
["Mouse"] = "Cursor",
["Top"] = "Top Edge",
}
Crown.WName = function(s)
if type(s) ~= "string" then
return s
end
return Crown.WAlias[s] or s
end
local Deck = {}
function Deck.makeTwoCols(scrollParent)
local pLayout = scrollParent:FindFirstChildOfClass("UIListLayout")
if pLayout then
pLayout:Destroy()
end
local leftCol = Instance.new("Frame", scrollParent)
leftCol.Name = "LeftColumn"
leftCol.Size = UDim2.new(0.5, -6, 1, 0)
leftCol.Position = UDim2.new(0, 0, 0, 0)
leftCol.BackgroundTransparency = 1
local leftLayout = Instance.new("UIListLayout", leftCol)
leftLayout.Padding = UDim.new(0, 10)
leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
local rightCol = Instance.new("Frame", scrollParent)
rightCol.Name = "RightColumn"
rightCol.Size = UDim2.new(0.5, -6, 1, 0)
rightCol.Position = UDim2.new(0.5, 6, 0, 0)
rightCol.BackgroundTransparency = 1
local rightLayout = Instance.new("UIListLayout", rightCol)
rightLayout.Padding = UDim.new(0, 10)
rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
return leftCol, rightCol
end
function Deck.makePanel(parent, titleText, layoutOrder)
local card = Instance.new("Frame", parent)
local hasTitle = (titleText ~= nil and titleText ~= "")
local safeName = hasTitle and titleText:gsub("%s+", "") or "Section"
card.Name = "Card_" .. safeName
card.Size = UDim2.new(1, 0, 0, hasTitle and 44 or 16)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = Palette.SidebarBg
card.BorderSizePixel = 0
card.LayoutOrder = layoutOrder or 1
bindSkin(card, "BackgroundColor3", "ModuleBg")
local corner = Instance.new("UICorner", card)
corner.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local stroke = Instance.new("UIStroke", card)
stroke.Color = Palette.Border
stroke.Thickness = 1
bindSkin(stroke, "Color", "Border")
local function hudMark(xS, xO, yS, yO, dirH)
local mkH = Instance.new("Frame", card)
mkH.AnchorPoint = Vector2.new(dirH < 0 and 1 or 0, 0)
mkH.Position = UDim2.new(xS, xO, yS, yO)
mkH.Size = UDim2.new(0, 9, 0, 1)
mkH.BackgroundColor3 = Palette.Accent
mkH.BackgroundTransparency = 0.35
mkH.BorderSizePixel = 0
mkH.ZIndex = 3
bindSkin(mkH, "BackgroundColor3", "Accent")
local mkV = Instance.new("Frame", card)
mkV.AnchorPoint = Vector2.new(0, 0)
mkV.Position = UDim2.new(xS, xO, yS, yO)
mkV.Size = UDim2.new(0, 1, 0, 9)
mkV.BackgroundColor3 = Palette.Accent
mkV.BackgroundTransparency = 0.35
mkV.BorderSizePixel = 0
mkV.ZIndex = 3
bindSkin(mkV, "BackgroundColor3", "Accent")
end
hudMark(0, 0, 0, 0, 1)
hudMark(1, -1, 0, 0, -1)
local contentY = 8
if hasTitle then
local header = Instance.new("TextLabel", card)
header.Name = "Header"
header.Size = UDim2.new(1, -34, 0, 14)
header.Position = UDim2.new(0, 22, 0, 10)
header.BackgroundTransparency = 1
header.Font = Enum.Font.GothamBold
header.Text = string.upper(Crown.WName(titleText))
header.TextSize = 12
header.TextColor3 = Palette.TextActive
header.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(header, "TextColor3", "TextActive")
local accentBar = Instance.new("Frame", card)
accentBar.Name = "AccentBar"
accentBar.Size = UDim2.new(0, 3, 0, 13)
accentBar.Position = UDim2.new(0, 12, 0, 11)
accentBar.BackgroundColor3 = Palette.Accent
accentBar.BorderSizePixel = 0
local accentBarC = Instance.new("UICorner", accentBar)
accentBarC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
bindSkin(accentBar, "BackgroundColor3", "Accent")
contentY = 32
end
local content = Instance.new("Frame", card)
content.Name = "Content"
content.Size = UDim2.new(1, -24, 0, 0)
content.Position = UDim2.new(0, 12, 0, contentY)
content.AutomaticSize = Enum.AutomaticSize.Y
content.BackgroundTransparency = 1
local pad = Instance.new("UIPadding", content)
pad.PaddingBottom = UDim.new(0, 8)
if not hasTitle then
pad.PaddingTop = UDim.new(0, 4)
end
local cLayout = Instance.new("UIListLayout", content)
cLayout.Padding = UDim.new(0, 6)
cLayout.SortOrder = Enum.SortOrder.LayoutOrder
return content, card
end
function Deck.makeGroup(parent, titleText)
local catFrame = Instance.new("Frame", parent)
catFrame.Name = "Cat_" .. titleText
catFrame.Size = UDim2.new(1, 0, 0, 22)
catFrame.BackgroundTransparency = 1
catFrame.BorderSizePixel = 0
catFrame.ClipsDescendants = true
local header = Instance.new("Frame", catFrame)
header.Size = UDim2.new(1, 0, 0, 20)
header.BackgroundTransparency = 1
local arrow = Instance.new("TextLabel", header)
arrow.Size = UDim2.new(0, 16, 0, 16)
arrow.Position = UDim2.new(0, 2, 0, 2)
arrow.BackgroundTransparency = 0.12
arrow.Font = Enum.Font.GothamMedium
arrow.Text = "▶"
arrow.BackgroundColor3 = Palette.ButtonBg
arrow.TextColor3 = Palette.TextActive
local arrowC = Instance.new("UICorner", arrow)
arrowC.CornerRadius = UDim.new(0, 4)
local arrowS = Instance.new("UIStroke", arrow)
arrowS.Color = Palette.Border
arrowS.Thickness = 1
bindSkin(arrow, "BackgroundColor3", "ButtonBg")
bindSkin(arrow, "TextColor3", "TextActive")
bindSkin(arrowS, "Color", "Border")
arrow.TextSize = 14
local titleLbl = Instance.new("TextLabel", header)
titleLbl.Size = UDim2.new(1, -26, 1, 0)
titleLbl.Position = UDim2.new(0, 24, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.RichText = true
titleLbl.Text = richItalic(Crown.WName(titleText))
titleLbl.TextColor3 = Palette.TextDim
titleLbl.TextSize = 12
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
local expandBtn = Instance.new("TextButton", header)
expandBtn.Size = UDim2.new(1, 0, 1, 0)
expandBtn.BackgroundTransparency = 1
expandBtn.Text = ""
local content = Instance.new("Frame", catFrame)
content.Size = UDim2.new(1, -4, 0, 0)
content.Position = UDim2.new(0, 4, 0, 22)
content.BackgroundTransparency = 1
content.Visible = false
local layout = Instance.new("UIListLayout", content)
layout.Padding = UDim.new(0, 4)
local isExpanded = false
local function catHdrH()
return math.floor(20 * (ScaleState.Toggle or 1) + 0.5)
end
hookSkin(function()
arrow.TextColor3 = Palette.TextActive
titleLbl.TextColor3 = isExpanded and Palette.TextActive or Palette.TextDim
end)
sizeHook("toggle", function(ts)
local hdrH = Crown.TF(math.floor(20 * ts + 0.5), 32)
header.Size = UDim2.new(1, 0, 0, hdrH)
titleLbl.TextSize = (math.clamp(math.floor(10 * (0.75 + 0.25 * ts) + 0.5), 9, 15) + (Crown.TouchUI and 2 or 0))
arrow.TextSize = math.clamp(math.floor(14 * ts + 0.5), 11, 20)
content.Position = UDim2.new(0, 4, 0, hdrH + 2)
catFrame.Size = UDim2.new(1, 0, 0, isExpanded and (layout.AbsoluteContentSize.Y + hdrH + 6) or (hdrH + 2))
end)
expandBtn.MouseButton1Click:Connect(function()
isExpanded = not isExpanded
content.Visible = isExpanded
local hdrH = catHdrH()
anim(arrow, { Rotation = isExpanded and 90 or 0 }, 0.28, Enum.EasingStyle.Back)
anim(titleLbl, { TextColor3 = isExpanded and Palette.TextActive or Palette.TextDim }, 0.15)
anim(
catFrame,
{ Size = UDim2.new(1, 0, 0, isExpanded and (layout.AbsoluteContentSize.Y + hdrH + 6) or (hdrH + 2)) },
0.15
)
end)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
if isExpanded then
local hdrH = catHdrH()
anim(catFrame, { Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + hdrH + 6) }, 0.1)
end
end)
return content
end
function Deck._setupBindBtn(cfg)
local bindKeyStr = (type(cfg.DefaultBind) == "string" and cfg.DefaultBind ~= "") and cfg.DefaultBind or "None"
local bindBtn = Instance.new("TextButton", cfg.Parent)
bindBtn.Size = UDim2.new(0, 42, 1, 0)
bindBtn.Position = UDim2.new(1, -45, 0, 0)
bindBtn.BackgroundTransparency = 1
bindBtn.Font = Enum.Font.GothamMedium
bindBtn.RichText = true
bindBtn.TextColor3 = Palette.KeybindText
bindBtn.TextSize = 9
bindBtn.TextXAlignment = Enum.TextXAlignment.Right
local parsedKey = Enum.KeyCode.Unknown
if bindKeyStr ~= "None" then
pcall(function()
parsedKey = Enum.KeyCode[bindKeyStr]
end)
end
local isListening = false
local listenConn = nil
local pressSeq = 0
local suppressClickOnce = false
local function setBindListen(active)
if active == isListening then
return
end
isListening = active
if active then
Crown._ListeningBindCount = (Crown._ListeningBindCount or 0) + 1
else
Crown._ListeningBindCount = math.max(0, (Crown._ListeningBindCount or 1) - 1)
end
end
local bindData = {
Name = cfg.BindName,
DisplayName = cfg.DisplayName,
SettingKey = cfg.SettingKey,
Key = parsedKey,
MobPinned = false,
Toggle = cfg.Toggle,
GetActive = cfg.GetActive,
}
local function syncBindVisual()
if not bindBtn or not bindBtn.Parent then
return
end
if isListening then
bindBtn.Text = richItalic("[...]")
bindBtn.TextColor3 = Palette.Accent
elseif bindData.MobPinned then
if bindKeyStr == "None" then
bindBtn.Text = richItalic("[Mob]")
else
bindBtn.Text = richItalic("[" .. bindKeyStr .. "|M]")
end
bindBtn.TextColor3 = Palette.Accent
else
bindBtn.Text = richItalic("[" .. bindKeyStr .. "]")
bindBtn.TextColor3 = Palette.KeybindText
end
end
bindData.RefreshBindVisual = syncBindVisual
table.insert(Crown.RegisteredKeybinds, bindData)
syncBindVisual()
regOpt(cfg.SettingKey .. "_Bind", bindKeyStr, function(v)
bindKeyStr = (type(v) == "string" and v ~= "") and v or "None"
local pk = Enum.KeyCode.Unknown
if bindKeyStr ~= "None" then
pcall(function()
pk = Enum.KeyCode[bindKeyStr]
end)
end
bindData.Key = pk
syncBindVisual()
if cfg.OnBindSet then
pcall(cfg.OnBindSet, pk)
end
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end)
regOpt(cfg.SettingKey .. "_MobBind", false, function(v)
bindData.MobPinned = (v == true)
syncBindVisual()
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end)
local function clearBind()
if listenConn then
listenConn:Disconnect()
listenConn = nil
end
setBindListen(false)
bindData.Key = Enum.KeyCode.Unknown
bindData.MobPinned = false
bindKeyStr = "None"
syncBindVisual()
setOpt(cfg.SettingKey .. "_Bind", "None")
setOpt(cfg.SettingKey .. "_MobBind", false)
if cfg.AltBindKey then
setOpt(cfg.AltBindKey, "None")
end
if cfg.OnBindSet then
pcall(cfg.OnBindSet, nil)
end
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end
bindBtn.InputBegan:Connect(function(input)
if input.UserInputType ~= Enum.UserInputType.Touch then
return
end
pressSeq = pressSeq + 1
local mySeq = pressSeq
local isDown = true
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
isDown = false
end
end)
task.delay(0.55, function()
if isDown and pressSeq == mySeq and (bindData.MobPinned or bindKeyStr ~= "None" or isListening) then
suppressClickOnce = true
clearBind()
toastMsg("Keybind", tostring(cfg.DisplayName or cfg.BindName) .. " bind cleared.", "info", 1.5)
end
end)
end)
bindBtn.MouseButton2Click:Connect(clearBind)
bindBtn.MouseButton1Click:Connect(function()
if suppressClickOnce then
suppressClickOnce = false
return
end
if Crown.Settings["Mobile Keybinds_TapToPin"] == true then
if listenConn then
listenConn:Disconnect()
listenConn = nil
end
setBindListen(false)
bindData.MobPinned = not bindData.MobPinned
setOpt(cfg.SettingKey .. "_MobBind", bindData.MobPinned)
if bindData.MobPinned and Crown.Settings["Mobile Keybinds_Enabled"] ~= true then
setOpt("Mobile Keybinds_Enabled", true)
if Crown.Setters["Mobile Keybinds_Enabled"] then
pcall(Crown.Setters["Mobile Keybinds_Enabled"], true)
end
end
syncBindVisual()
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
return
end
if isListening then
clearBind()
return
end
setBindListen(true)
syncBindVisual()
if listenConn then
listenConn:Disconnect()
end
listenConn = UserInputService.InputBegan:Connect(function(input)
local isKey = input.UserInputType == Enum.UserInputType.Keyboard
local isPad = input.UserInputType.Name:find("Gamepad")
if isKey or isPad then
if listenConn then
listenConn:Disconnect()
listenConn = nil
end
setBindListen(false)
if
input.KeyCode == Enum.KeyCode.Backspace
or input.KeyCode == Enum.KeyCode.Delete
or input.KeyCode == Enum.KeyCode.Escape
or input.KeyCode == Enum.KeyCode.ButtonSelect
or input.KeyCode == Enum.KeyCode.ButtonB
then
clearBind()
elseif input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
bindData.Key = input.KeyCode
bindKeyStr = input.KeyCode.Name
syncBindVisual()
setOpt(cfg.SettingKey .. "_Bind", bindKeyStr)
if cfg.AltBindKey then
setOpt(cfg.AltBindKey, bindKeyStr)
end
if cfg.OnBindSet then
pcall(cfg.OnBindSet, input.KeyCode)
end
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
else
clearBind()
end
end
end)
end)
return bindBtn, bindData
end
function Deck.makeModule(
parent,
titleText,
defaultBind,
onToggleCallback,
onBindSet,
defaultExpanded,
initialEnabled,
hideArrow
)
local modFrame = Instance.new("Frame", parent)
modFrame.Name = "Mod_" .. titleText
modFrame.Size = UDim2.new(1, 0, 0, 22)
modFrame.BackgroundColor3 = Palette.ModuleBg
modFrame.BackgroundTransparency = 1
modFrame.BorderSizePixel = 0
modFrame.ClipsDescendants = true
bindSkin(modFrame, "BackgroundColor3", "ModuleBg")
local mC = Instance.new("UICorner", modFrame)
mC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local mStroke = Instance.new("UIStroke", modFrame)
mStroke.Color = Palette.Border
mStroke.Thickness = 1
mStroke.Transparency = 1
bindSkin(mStroke, "Color", "Border")
local header = Instance.new("Frame", modFrame)
header.Size = UDim2.new(1, 0, 0, 20)
header.BackgroundTransparency = 1
local arrow = nil
local arrowHitbox = nil
if not hideArrow then
arrow = Instance.new("TextLabel", header)
arrow.Size = UDim2.new(0, 16, 0, 16)
arrow.Position = UDim2.new(0, 2, 0, 2)
arrow.BackgroundTransparency = 0.12
arrow.Font = Enum.Font.GothamMedium
arrow.Text = "▶"
arrow.BackgroundColor3 = Palette.ButtonBg
arrow.TextColor3 = Palette.TextActive
local arrowC = Instance.new("UICorner", arrow)
arrowC.CornerRadius = UDim.new(0, 4)
local arrowS = Instance.new("UIStroke", arrow)
arrowS.Color = Palette.Border
arrowS.Thickness = 1
bindSkin(arrow, "BackgroundColor3", "ButtonBg")
bindSkin(arrow, "TextColor3", "TextActive")
bindSkin(arrowS, "Color", "Border")
arrow.TextSize = 14
arrowHitbox = Instance.new("TextButton", header)
arrowHitbox.Size = UDim2.new(0, 30, 0, 30)
arrowHitbox.Position = UDim2.new(0, 0, 0, 0)
arrowHitbox.BackgroundTransparency = 1
arrowHitbox.Text = ""
end
local isEnabled = (initialEnabled == true)
local isExpanded = (defaultExpanded == true) and not hideArrow
local flipModule
local isPremMod = isFeaturePremiumRestricted(titleText) or isFeaturePremiumRestricted(titleText .. "_Enabled")
local function modTitleText()
if Crown.IsPremium == true then
return richItalic(Crown.WName(titleText))
elseif isPremMod then
return richItalic(Crown.WName(titleText) .. ' <font color="#8E8E9E">+</font>')
else
return richItalic(Crown.WName(titleText))
end
end
local titleBtn = Instance.new("TextButton", header)
titleBtn.Size = hideArrow and UDim2.new(1, -55, 1, 0) or UDim2.new(1, -69, 1, 0)
titleBtn.Position = hideArrow and UDim2.new(0, 6, 0, 0) or UDim2.new(0, 26, 0, 0)
titleBtn.BackgroundTransparency = 1
titleBtn.Font = Enum.Font.GothamMedium
titleBtn.RichText = true
titleBtn.Text = modTitleText()
Crown._PremiumBadgeButtons = Crown._PremiumBadgeButtons or {}
table.insert(Crown._PremiumBadgeButtons, { Btn = titleBtn, GetText = modTitleText })
titleBtn.TextColor3 = isEnabled and Palette.Accent or Palette.TextMuted
titleBtn.TextSize = 13
titleBtn.TextXAlignment = Enum.TextXAlignment.Left
local bindBtn, bindData
local toggleModuleFn = function(forced)
local targetState = forced ~= nil and forced or not isEnabled
if
targetState == true
and (not Crown.FeatureOK(titleText .. "_Enabled") or not Crown.FeatureOK(titleText))
then
toastMsg("Premium Required", Crown.WName(titleText) .. " is exclusive to Premium tier users.", "warning")
isEnabled = false
anim(titleBtn, { TextColor3 = Palette.TextMuted }, 0.12)
setOpt(titleText .. "_Enabled", false)
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
return
end
isEnabled = targetState
anim(titleBtn, { TextColor3 = isEnabled and Palette.Accent or Palette.TextMuted }, 0.12)
setOpt(titleText .. "_Enabled", isEnabled)
if onToggleCallback then
onToggleCallback(isEnabled)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
if flipModule and not hideArrow and isEnabled ~= isExpanded then
flipModule()
end
end
bindBtn, bindData = Deck._setupBindBtn({
Parent = header,
BindName = titleText,
SettingKey = titleText,
DefaultBind = defaultBind,
OnBindSet = onBindSet,
Toggle = toggleModuleFn,
GetActive = function()
return isEnabled
end,
})
if Crown.RegisteredModules then
local visPage = Crown.TabPages and Crown.TabPages["ESP"]
local isVisualCard = (visPage and parent and parent:IsDescendantOf(visPage)) == true
table.insert(Crown.RegisteredModules, {
Name = titleText,
SettingKey = titleText .. "_Enabled",
BindData = bindData,
GetActive = function()
return isEnabled
end,
IsVisual = isVisualCard,
})
end
regOpt(titleText .. "_Enabled", isEnabled, function(v)
if
v == true
and (not Crown.FeatureOK(titleText .. "_Enabled") or not Crown.FeatureOK(titleText))
then
v = false
end
isEnabled = v
titleBtn.TextColor3 = isEnabled and Palette.Accent or Palette.TextMuted
if onToggleCallback then
pcall(onToggleCallback, isEnabled)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
if flipModule and not hideArrow and isEnabled ~= isExpanded then
flipModule()
end
end)
local content = Instance.new("Frame", modFrame)
content.Size = UDim2.new(1, -12, 0, 0)
content.Position = UDim2.new(0, 6, 0, 22)
content.BackgroundTransparency = 1
content.Visible = isExpanded
local layout = Instance.new("UIListLayout", content)
layout.Padding = UDim.new(0, 4)
if isExpanded then
arrow.Rotation = 90
mStroke.Transparency = 0
modFrame.BackgroundTransparency = 0
modFrame.Size = UDim2.new(1, 0, 0, 50)
end
local function modHdrH()
return math.floor(20 * (ScaleState.Toggle or 1) + 0.5)
end
hookSkin(function()
if arrow then
arrow.TextColor3 = Palette.TextActive
end
titleBtn.TextColor3 = isEnabled and Palette.Accent or Palette.TextMuted
if bindData and bindData.RefreshBindVisual then
bindData.RefreshBindVisual()
end
end)
sizeHook("toggle", function(ts)
local hdrH = Crown.TF(math.floor(20 * ts + 0.5), 32)
local hitW = Crown.TF(math.floor(26 * ts + 0.5), 34)
local bindW = math.floor(42 * (0.8 + 0.2 * ts) + 0.5)
local leftOff = hideArrow and 6 or math.max(26, hitW)
header.Size = UDim2.new(1, 0, 0, hdrH)
if arrow and arrowHitbox then
arrow.TextSize = math.clamp(math.floor(14 * ts + 0.5), 11, 20)
arrowHitbox.Size = UDim2.new(0, hitW, 0, hdrH)
end
bindBtn.Size = UDim2.new(0, bindW, 1, 0)
bindBtn.Position = UDim2.new(1, -(bindW + 3), 0, 0)
bindBtn.TextSize = (math.clamp(math.floor(9 * (0.75 + 0.25 * ts) + 0.5), 8, 13) + (Crown.TouchUI and 2 or 0))
titleBtn.Position = UDim2.new(0, leftOff, 0, 0)
titleBtn.Size = UDim2.new(1, -(leftOff + bindW + 7), 1, 0)
titleBtn.TextSize = (math.clamp(math.floor(10 * (0.75 + 0.25 * ts) + 0.5), 9, 15) + (Crown.TouchUI and 2 or 0))
content.Position = UDim2.new(0, 6, 0, hdrH + 2)
modFrame.Size = UDim2.new(1, 0, 0, isExpanded and (layout.AbsoluteContentSize.Y + hdrH + 8) or (hdrH + 2))
end)
flipModule = function()
if hideArrow then
return
end
isExpanded = not isExpanded
content.Visible = isExpanded
local hdrH = modHdrH()
anim(arrow, { Rotation = isExpanded and 90 or 0 }, 0.28, Enum.EasingStyle.Back)
anim(mStroke, { Transparency = isExpanded and 0 or 1 }, 0.15)
anim(
modFrame,
{
BackgroundTransparency = isExpanded and 0 or 1,
Size = UDim2.new(1, 0, 0, isExpanded and (layout.AbsoluteContentSize.Y + hdrH + 8) or (hdrH + 2)),
},
0.28
)
end
if not hideArrow then
Crown.ModuleFlip[modFrame] = function(want)
if isExpanded == want or not flipModule then
return false
end
flipModule()
return true
end
end
titleBtn.MouseButton1Click:Connect(function()
bindData.Toggle()
end)
if not hideArrow then
titleBtn.MouseButton2Click:Connect(flipModule)
if arrowHitbox then
arrowHitbox.MouseButton1Click:Connect(flipModule)
end
end
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
if isExpanded then
local hdrH = modHdrH()
anim(modFrame, { Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + hdrH + 8) }, 0.1)
end
end)
if flipModule and not hideArrow and isEnabled ~= isExpanded then
flipModule()
end
return content, modFrame
end
function Deck.makeSwitch(parent, labelText, defaultState, callback, customKey, defaultBind)
local row = Instance.new("Frame", parent)
row.Size = UDim2.new(1, 0, 0, 20)
row.BackgroundTransparency = 1
local rowGlow = Instance.new("Frame", row)
rowGlow.Name = "RowGlow"
rowGlow.Size = UDim2.new(1, 0, 1, 0)
rowGlow.BackgroundColor3 = Palette.Accent
rowGlow.BackgroundTransparency = (defaultState == true) and 0.9 or 1
rowGlow.BorderSizePixel = 0
rowGlow.ZIndex = 0
Instance.new("UICorner", rowGlow).CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
bindSkin(rowGlow, "BackgroundColor3", "Accent")
local hasBind = (defaultBind ~= nil)
local btn = Instance.new("TextButton", row)
btn.Size = UDim2.new(1, hasBind and -68 or -(Crown.TouchUI and 42 or 20), 1, 0)
btn.Position = UDim2.new(0, Crown.TouchUI and 42 or 20, 0, 0)
btn.BackgroundTransparency = 1
btn.Font = Enum.Font.GothamMedium
btn.RichText = true
btn.TextXAlignment = Enum.TextXAlignment.Left
btn.TextSize = 11
btn.Text = richItalic(Crown.WName(labelText))
local isAct = (defaultState == true)
btn.TextColor3 = isAct and Palette.Accent or Palette.TextMuted
local dot = Instance.new("Frame", row)
dot.Name = "StatusDot"
dot.AnchorPoint = Vector2.new(0, 0.5)
dot.Size = UDim2.new(0, Crown.TouchUI and 28 or 12, 0, Crown.TouchUI and 16 or 8)
dot.Position = UDim2.new(0, 6, 0.5, 0)
dot.BackgroundColor3 = isAct and Palette.Accent or Palette.ButtonBg
dot.BackgroundTransparency = isAct and 0.45 or 0
dot.BorderSizePixel = 0
local dotC = Instance.new("UICorner", dot)
dotC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local dotStroke = Instance.new("UIStroke", dot)
dotStroke.Color = isAct and Palette.Accent or Palette.Border
dotStroke.Thickness = 1
local knob = Instance.new("Frame", dot)
knob.Name = "StatusKnob"
knob.AnchorPoint = Vector2.new(0, 0.5)
knob.Size = UDim2.new(0, Crown.TouchUI and 12 or 6, 0, Crown.TouchUI and 12 or 6)
knob.Position = isAct and UDim2.new(1, -(Crown.TouchUI and 14 or 7), 0.5, 0) or UDim2.new(0, Crown.TouchUI and 2 or 1, 0.5, 0)
knob.BackgroundColor3 = isAct and Palette.Accent or Palette.TextMuted
knob.BorderSizePixel = 0
local knobC = Instance.new("UICorner", knob)
knobC.CornerRadius = UDim.new(0, Crown.TouchUI and 6 or 1)
local function syncDot()
local on = (isAct == true)
anim(dot, {
BackgroundColor3 = on and Palette.Accent or Palette.ButtonBg,
BackgroundTransparency = on and 0.3 or 0,
}, 0.2)
anim(dotStroke, { Color = on and Palette.Accent or Palette.Border }, 0.2)
anim(rowGlow, { BackgroundTransparency = on and 0.9 or 1 }, 0.25)
anim(knob, {
Position = on and UDim2.new(1, -(Crown.TouchUI and 14 or 7), 0.5, 0) or UDim2.new(0, Crown.TouchUI and 2 or 1, 0.5, 0),
BackgroundColor3 = on and Palette.Accent or Palette.TextMuted,
}, 0.3, Enum.EasingStyle.Back)
end
local bindBtnRef = nil
local prefix = (parent and parent.Parent and parent.Parent.Name:match("^Mod_(.+)"))
local settingKey = customKey or (prefix and (prefix .. "_" .. labelText)) or labelText
local isPremText = isFeaturePremiumRestricted(settingKey) or isFeaturePremiumRestricted(labelText)
local function rowLabel()
if Crown.IsPremium == true then
return richItalic(Crown.WName(labelText))
elseif isPremText then
return richItalic(Crown.WName(labelText) .. ' <font color="#8E8E9E">+</font>')
else
return richItalic(Crown.WName(labelText))
end
end
btn.Text = rowLabel()
Crown._PremiumBadgeButtons = Crown._PremiumBadgeButtons or {}
table.insert(Crown._PremiumBadgeButtons, { Btn = btn, GetText = rowLabel })
regOpt(settingKey, isAct, function(v)
if v == true and (not Crown.FeatureOK(settingKey) or not Crown.FeatureOK(labelText)) then
v = false
end
isAct = v
btn.TextColor3 = isAct and Palette.Accent or Palette.TextMuted
syncDot()
if callback then
pcall(callback, isAct)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end)
if Crown.Settings[labelText] == nil then
Crown.Settings[labelText] = isAct
end
local function fireRow(forced)
local targetState = forced ~= nil and forced or not isAct
if
targetState == true and (
not Crown.FeatureOK(settingKey) or not Crown.FeatureOK(labelText)
)
then
toastMsg("Premium Required", Crown.WName(labelText) .. " is exclusive to Premium tier users.", "warning")
isAct = false
anim(btn, { TextColor3 = Palette.TextMuted }, 0.12)
syncDot()
setOpt(settingKey, false)
setOpt(labelText, false)
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
return
end
isAct = targetState
anim(btn, { TextColor3 = isAct and Palette.Accent or Palette.TextMuted }, 0.12)
syncDot()
setOpt(settingKey, isAct)
setOpt(labelText, isAct)
if isAct and prefix and prefix ~= "GUI Changer" and settingKey:sub(1, 29) ~= "Twist of Fate Instant Charge_" and Crown.Settings[prefix .. "_Enabled"] == false then
setOpt(prefix .. "_Enabled", true)
if Crown.Setters[prefix .. "_Enabled"] then
pcall(Crown.Setters[prefix .. "_Enabled"], true)
end
end
if callback then
callback(isAct)
end
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end
btn.MouseButton1Click:Connect(function()
fireRow()
end)
local bindDataRef = nil
if hasBind then
bindBtnRef, bindDataRef = Deck._setupBindBtn({
Parent = row,
BindName = settingKey,
DisplayName = labelText,
SettingKey = settingKey,
AltBindKey = labelText .. "_Bind",
DefaultBind = defaultBind,
Toggle = fireRow,
GetActive = function()
return isAct
end,
})
end
hookSkin(function()
btn.TextColor3 = isAct and Palette.Accent or Palette.TextMuted
syncDot()
if bindDataRef and bindDataRef.RefreshBindVisual then
bindDataRef.RefreshBindVisual()
end
end)
sizeHook("toggle", function(ts)
row.Size = UDim2.new(1, 0, 0, Crown.TF(math.floor(20 * ts + 0.5), 32))
btn.TextSize = (math.clamp(math.floor(10 * (0.75 + 0.25 * ts) + 0.5), 9, 15) + (Crown.TouchUI and 2 or 0))
if bindBtnRef then
local bindW = math.floor(42 * (0.8 + 0.2 * ts) + 0.5)
bindBtnRef.Size = UDim2.new(0, bindW, 1, 0)
bindBtnRef.Position = UDim2.new(1, -(bindW + 3), 0, 0)
bindBtnRef.TextSize = (math.clamp(math.floor(9 * (0.75 + 0.25 * ts) + 0.5), 8, 13) + (Crown.TouchUI and 2 or 0))
btn.Size = UDim2.new(1, -((Crown.TouchUI and 46 or 24) + bindW), 1, 0)
end
end)
return row
end
function Deck.makeChoices(parent, items, defaultIndex, callback, customKey)
local row = Instance.new("Frame", parent)
row.Size = UDim2.new(1, 0, 0, 16)
row.BackgroundTransparency = 1
local l = Instance.new("UIListLayout", row)
l.FillDirection = Enum.FillDirection.Horizontal
l.Padding = UDim.new(0, 8)
local activeIdx = defaultIndex or 1
local btnRefs = {}
local choiceKey = customKey or ("Choice_" .. table.concat(items, "_"))
regOpt(choiceKey, activeIdx, function(v)
activeIdx = math.clamp(v, 1, #items)
for idx, ref in ipairs(btnRefs) do
ref.TextColor3 = (idx == activeIdx) and Palette.Accent or Palette.TextMuted
end
if callback then
callback(items[activeIdx], activeIdx)
end
end)
for i, name in ipairs(items) do
local b = Instance.new("TextButton", row)
b.Size = UDim2.new(0, 0, 1, 0)
b.AutomaticSize = Enum.AutomaticSize.X
b.BackgroundTransparency = 1
b.Font = Enum.Font.GothamMedium
b.RichText = true
b.Text = richItalic(Crown.WName(name))
b.TextSize = 10
b.TextColor3 = (i == activeIdx) and Palette.Accent or Palette.TextMuted
table.insert(btnRefs, b)
b.MouseButton1Click:Connect(function()
activeIdx = i
for idx, ref in ipairs(btnRefs) do
anim(ref, { TextColor3 = (idx == activeIdx) and Palette.Accent or Palette.TextMuted }, 0.12)
end
setOpt(choiceKey, i)
if callback then
callback(name, i)
end
end)
end
hookSkin(function()
for idx, ref in ipairs(btnRefs) do
ref.TextColor3 = (idx == activeIdx) and Palette.Accent or Palette.TextMuted
end
end)
sizeHook("toggle", function(ts)
row.Size = UDim2.new(1, 0, 0, Crown.TF(math.floor(18 * ts + 0.5), 30))
local sz = (math.clamp(math.floor(10 * (0.75 + 0.25 * ts) + 0.5), 9, 15) + (Crown.TouchUI and 2 or 0))
for _, ref in ipairs(btnRefs) do
ref.TextSize = sz
end
end)
return row
end
function Deck.makeSlider(parent, labelText, minVal, maxVal, defaultVal, isFloat, callback, customKey, opts)
opts = opts or {}
local step = opts.step or (isFloat and 0.01 or 1)
local snapStep = opts.snapStep
local relToVal = opts.relToVal
local valToRel = opts.valToRel
local function fmtSliderVal(num)
if opts.fmt then
return opts.fmt(num)
end
if isFloat then
return string.format("%.2f", num)
end
return tostring(math.floor(num + 0.5))
end
local function normSliderVal(num, applySnap)
local clamped = math.clamp(num, minVal, maxVal)
if applySnap and snapStep and snapStep > 0 then
clamped = math.clamp(math.floor(clamped / snapStep + 0.5) * snapStep, minVal, maxVal)
end
if isFloat then
clamped = math.floor(clamped * 1000 + 0.5) / 1000
else
clamped = math.floor(clamped + 0.5)
end
return math.clamp(clamped, minVal, maxVal)
end
local function resolveRel(rel)
rel = math.clamp(rel, 0, 1)
if relToVal then
return relToVal(rel)
end
return minVal + (rel * (maxVal - minVal))
end
local function resolveVal(val)
if valToRel then
return math.clamp(valToRel(val), 0, 1)
end
local span = maxVal - minVal
if span == 0 then
return 0
end
return math.clamp((val - minVal) / span, 0, 1)
end
local s = Instance.new("Frame", parent)
s.Size = UDim2.new(1, 0, 0, 28)
s.Position = UDim2.new(0, 0, 0, 0)
s.BackgroundTransparency = 1
local titleLbl = Instance.new("TextLabel", s)
titleLbl.Size = UDim2.new(0.60, 0, 0, 12)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamMedium
titleLbl.RichText = true
titleLbl.Text = richItalic(Crown.WName(labelText))
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
titleLbl.TextColor3 = Palette.TextDim
titleLbl.TextSize = 9
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(titleLbl, "TextColor3", "TextDim")
local valWrap = Instance.new("Frame", s)
valWrap.Size = UDim2.new(0.40, 0, 0, 12)
valWrap.Position = UDim2.new(0.60, 0, 0, 0)
valWrap.BackgroundTransparency = 1
local valLayout = Instance.new("UIListLayout", valWrap)
valLayout.FillDirection = Enum.FillDirection.Horizontal
valLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
valLayout.VerticalAlignment = Enum.VerticalAlignment.Center
valLayout.SortOrder = Enum.SortOrder.LayoutOrder
valLayout.Padding = UDim.new(0, 2)
local decBtn = Instance.new("TextButton", valWrap)
decBtn.LayoutOrder = 1
decBtn.Size = UDim2.new(0, 11, 1, 0)
decBtn.BackgroundTransparency = 1
decBtn.AutoButtonColor = false
decBtn.Font = Enum.Font.GothamBold
decBtn.Text = "-"
decBtn.TextColor3 = Palette.TextMuted
decBtn.TextSize = 10
bindSkin(decBtn, "TextColor3", "TextMuted")
local valLbl = Instance.new("TextButton", valWrap)
valLbl.LayoutOrder = 2
valLbl.Size = UDim2.new(0, 0, 1, 0)
valLbl.AutomaticSize = Enum.AutomaticSize.X
valLbl.BackgroundTransparency = 1
valLbl.AutoButtonColor = false
valLbl.Font = Enum.Font.GothamMedium
valLbl.RichText = true
valLbl.Text = richItalic(fmtSliderVal(defaultVal))
valLbl.TextColor3 = Palette.TextActive
valLbl.TextSize = 9
valLbl.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(valLbl, "TextColor3", "TextActive")
local valBox = Instance.new("TextBox", valWrap)
valBox.LayoutOrder = 3
valBox.Visible = false
valBox.Size = UDim2.new(0, 34, 1, 0)
valBox.BackgroundColor3 = Palette.ButtonBg
valBox.BorderSizePixel = 0
valBox.ClearTextOnFocus = false
valBox.Font = Enum.Font.GothamMedium
valBox.Text = fmtSliderVal(defaultVal)
valBox.TextColor3 = Palette.TextActive
valBox.TextSize = 9
valBox.TextXAlignment = Enum.TextXAlignment.Right
local vbC = Instance.new("UICorner", valBox)
vbC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
bindSkin(valBox, "BackgroundColor3", "ButtonBg")
bindSkin(valBox, "TextColor3", "TextActive")
local incBtn = Instance.new("TextButton", valWrap)
incBtn.LayoutOrder = 4
incBtn.Size = UDim2.new(0, 11, 1, 0)
incBtn.BackgroundTransparency = 1
incBtn.AutoButtonColor = false
incBtn.Font = Enum.Font.GothamBold
incBtn.Text = "+"
incBtn.TextColor3 = Palette.TextMuted
incBtn.TextSize = 10
bindSkin(incBtn, "TextColor3", "TextMuted")
local track = Instance.new("Frame", s)
track.Size = UDim2.new(1, -16, 0, 6)
track.Position = UDim2.new(0, 8, 0, 19)
track.BackgroundColor3 = Palette.TrackBg
track.BorderSizePixel = 0
bindSkin(track, "BackgroundColor3", "TrackBg")
local trackC = Instance.new("UICorner", track)
trackC.CornerRadius = UDim.new(1, 0)
local currentPct = resolveVal(defaultVal)
local fill = Instance.new("Frame", track)
fill.Size = UDim2.new(currentPct, 0, 1, 0)
fill.BackgroundColor3 = Palette.TrackFill
fill.BorderSizePixel = 0
bindSkin(fill, "BackgroundColor3", "TrackFill")
local fillC = Instance.new("UICorner", fill)
fillC.CornerRadius = UDim.new(1, 0)
local fillG = Instance.new("UIGradient", fill)
fillG.Rotation = 90
fillG.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 165, 185))
local thumb = Instance.new("Frame", track)
thumb.Size = UDim2.new(0, 14, 0, 14)
thumb.AnchorPoint = Vector2.new(0.5, 0.5)
thumb.Position = UDim2.new(currentPct, 0, 0.5, 0)
thumb.BackgroundColor3 = Palette.ThumbWhite
thumb.BorderSizePixel = 0
local thumbPop = Instance.new("UIScale", thumb)
local thC = Instance.new("UICorner", thumb)
thC.CornerRadius = UDim.new(1, 0)
bindSkin(thumb, "BackgroundColor3", "ThumbWhite")
local thStroke = Instance.new("UIStroke", thumb)
thStroke.Color = Palette.Accent
thStroke.Thickness = 2
thStroke.Transparency = 0.05
bindSkin(thStroke, "Color", "Accent")
local thDot = Instance.new("Frame", thumb)
thDot.AnchorPoint = Vector2.new(0.5, 0.5)
thDot.Position = UDim2.new(0.5, 0, 0.5, 0)
thDot.Size = UDim2.new(0, 4, 0, 4)
thDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
thDot.BorderSizePixel = 0
local thDotC = Instance.new("UICorner", thDot)
thDotC.CornerRadius = UDim.new(1, 0)
local hitZone = Instance.new("TextButton", track)
hitZone.Name = "DragHitZone"
hitZone.AnchorPoint = Vector2.new(0.5, 0.5)
hitZone.Position = UDim2.new(0.5, 0, 0.5, 0)
hitZone.Size = UDim2.new(1, 2, 0, 18)
hitZone.BackgroundTransparency = 1
hitZone.Text = ""
hitZone.AutoButtonColor = false
hitZone.ZIndex = track.ZIndex + 1
local prefix = (parent and parent.Parent and parent.Parent.Name:match("^Mod_(.+)"))
local settingKey = customKey or (prefix and (prefix .. "_" .. labelText)) or labelText
local currentNum = normSliderVal(defaultVal, false)
local currentRel = resolveVal(currentNum)
local isDrag = false
local sliderDragInput = nil
local dragTrackX = nil
local dragTrackW = nil
local lastPointerX = nil
local function commitSlider(newNum, visualRel, useTween)
currentNum = newNum
currentRel = math.clamp(visualRel or resolveVal(newNum), 0, 1)
if useTween then
anim(fill, { Size = UDim2.new(currentRel, 0, 1, 0) }, 0.07)
anim(thumb, { Position = UDim2.new(currentRel, 0, 0.5, 0) }, 0.07)
else
fill.Size = UDim2.new(currentRel, 0, 1, 0)
thumb.Position = UDim2.new(currentRel, 0, 0.5, 0)
end
valLbl.Text = richItalic(fmtSliderVal(currentNum))
setOpt(settingKey, currentNum)
setOpt(labelText, currentNum)
if callback then
callback(currentNum)
end
end
local function glideSlider(inp, isInitialClick)
local tX = dragTrackX or track.AbsolutePosition.X
local tW = dragTrackW or math.max(1, track.AbsoluteSize.X)
local fineHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
local rel
if (not isInitialClick) and fineHeld and lastPointerX ~= nil then
rel = math.clamp(currentRel + (((inp.Position.X - lastPointerX) / tW) * 0.2), 0, 1)
else
rel = math.clamp((inp.Position.X - tX) / tW, 0, 1)
end
lastPointerX = inp.Position.X
local targetVal = normSliderVal(resolveRel(rel), true)
local dispRel = snapStep and resolveVal(targetVal) or rel
commitSlider(targetVal, dispRel, true)
end
regOpt(settingKey, defaultVal, function(v)
local numV = tonumber(v)
if numV == nil then
numV = defaultVal
end
currentNum = normSliderVal(numV, false)
currentRel = resolveVal(currentNum)
fill.Size = UDim2.new(currentRel, 0, 1, 0)
thumb.Position = UDim2.new(currentRel, 0, 0.5, 0)
valLbl.Text = richItalic(fmtSliderVal(currentNum))
if labelText ~= settingKey then
Crown.Settings[labelText] = currentNum
end
if callback then
callback(currentNum)
end
end)
if labelText ~= settingKey and Crown.Settings[labelText] == nil then
Crown.Settings[labelText] = currentNum
end
local function bumpSlider(delta)
local raw = currentNum + delta
local aligned = math.floor(raw / step + 0.5) * step
local targetVal = normSliderVal(aligned, false)
commitSlider(targetVal, resolveVal(targetVal), true)
end
decBtn.MouseEnter:Connect(function()
decBtn.TextColor3 = Palette.TextActive
end)
decBtn.MouseLeave:Connect(function()
decBtn.TextColor3 = Palette.TextMuted
end)
incBtn.MouseEnter:Connect(function()
incBtn.TextColor3 = Palette.TextActive
end)
incBtn.MouseLeave:Connect(function()
incBtn.TextColor3 = Palette.TextMuted
end)
decBtn.MouseButton1Click:Connect(function()
bumpSlider(-step)
end)
incBtn.MouseButton1Click:Connect(function()
bumpSlider(step)
end)
valLbl.MouseButton1Click:Connect(function()
valBox.Text = fmtSliderVal(currentNum)
valLbl.Visible = false
valBox.Visible = true
valBox:CaptureFocus()
end)
valBox.FocusLost:Connect(function(enterPressed)
local txt = valBox.Text
valBox.Visible = false
valLbl.Visible = true
local parsed = opts.parse and opts.parse(txt) or tonumber(txt)
if parsed ~= nil then
local targetVal = normSliderVal(parsed, false)
commitSlider(targetVal, resolveVal(targetVal), true)
end
end)
hitZone.InputBegan:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
isDrag = true
anim(thumbPop, { Scale = 1.3 }, 0.2, Enum.EasingStyle.Back)
sliderDragInput = inp
dragTrackX = track.AbsolutePosition.X
dragTrackW = math.max(1, track.AbsoluteSize.X)
lastPointerX = inp.Position.X
glideSlider(inp, true)
end
end)
UserInputService.InputEnded:Connect(function(inp)
if inp == sliderDragInput then
isDrag = false
anim(thumbPop, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
sliderDragInput = nil
dragTrackX = nil
dragTrackW = nil
lastPointerX = nil
end
end)
UserInputService.InputChanged:Connect(function(inp)
if
isDrag
and sliderDragInput
and (
(sliderDragInput.UserInputType == Enum.UserInputType.Touch and inp == sliderDragInput)
or (sliderDragInput.UserInputType == Enum.UserInputType.MouseButton1
and inp.UserInputType == Enum.UserInputType.MouseMovement)
)
then
glideSlider(inp, false)
end
end)
sizeHook("toggle", function(ts)
local rowH = Crown.TF(math.floor(24 * (0.8 + 0.2 * ts) + 0.5), 44)
local lblH = Crown.TF(math.floor(12 * (0.85 + 0.15 * ts) + 0.5), 17)
local txtSz = (math.clamp(math.floor(9 * (0.8 + 0.2 * ts) + 0.5), 9, 13) + (Crown.TouchUI and 2 or 0))
local stepW = Crown.TF(math.clamp(math.floor(11 * (0.85 + 0.15 * ts) + 0.5), 10, 18), 26)
s.Size = UDim2.new(1, 0, 0, rowH)
titleLbl.Size = UDim2.new(0.60, 0, 0, lblH)
valWrap.Size = UDim2.new(0.40, 0, 0, lblH)
valWrap.Position = UDim2.new(0.60, 0, 0, 0)
titleLbl.TextSize = txtSz
valLbl.TextSize = txtSz
valBox.TextSize = txtSz
valBox.Size = UDim2.new(0, Crown.TF(math.clamp(math.floor(34 * (0.85 + 0.15 * ts) + 0.5), 30, 52), 46), 1, 0)
decBtn.Size = UDim2.new(0, stepW, 1, 0)
incBtn.Size = UDim2.new(0, stepW, 1, 0)
decBtn.TextSize = math.clamp(txtSz + 1, 10, 16)
incBtn.TextSize = math.clamp(txtSz + 1, 10, 16)
track.Position = UDim2.new(0, 0, 0, math.floor(rowH * 0.67 + 0.5))
hitZone.Size = UDim2.new(1, 0, 0, Crown.TF(math.floor(14 * ts + 0.5), 32))
track.Size = UDim2.new(1, -16, 0, Crown.TouchUI and 8 or 6)
thumb.Size = UDim2.new(0, Crown.TouchUI and 20 or 14, 0, Crown.TouchUI and 20 or 14)
end)
return s
end
function Deck.makeColorRow(parent, labelText, defaultColor, callback, customKey)
local row = Instance.new("Frame", parent)
row.Size = UDim2.new(1, 0, 0, 16)
row.BackgroundTransparency = 1
local lbl = Instance.new("TextLabel", row)
lbl.Size = UDim2.new(1, -20, 1, 0)
lbl.Position = UDim2.new(0, 0, 0, 0)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamMedium
lbl.RichText = true
lbl.Text = richItalic(Crown.WName(labelText))
lbl.TextColor3 = Palette.TextDim
lbl.TextSize = 10
lbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(lbl, "TextColor3", "TextDim")
local currentColor = defaultColor or Color3.fromRGB(255, 255, 255)
local colorBtn = Instance.new("TextButton", row)
colorBtn.Size = UDim2.new(0, 10, 0, 10)
colorBtn.Position = UDim2.new(1, -12, 0.5, -5)
colorBtn.BackgroundColor3 = currentColor
colorBtn.BorderSizePixel = 0
colorBtn.Text = ""
local cbC = Instance.new("UICorner", colorBtn)
cbC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local cbStroke = Instance.new("UIStroke", colorBtn)
cbStroke.Color = Palette.Border
cbStroke.Thickness = 1
bindSkin(cbStroke, "Color", "Border")
local prefix = (parent and parent.Parent and parent.Parent.Name:match("^Mod_(.+)"))
local settingKey = customKey or (prefix and (prefix .. "_" .. labelText .. "_Color")) or (labelText .. "_Color")
regOpt(settingKey, { currentColor.R, currentColor.G, currentColor.B }, function(v)
if type(v) == "table" and #v >= 3 then
currentColor = Color3.new(v[1], v[2], v[3])
colorBtn.BackgroundColor3 = currentColor
if callback then
pcall(callback, currentColor, false)
end
end
end)
colorBtn.MouseButton1Click:Connect(function()
showPicker(colorBtn, colorBtn.BackgroundColor3, function(newC)
currentColor = newC
colorBtn.BackgroundColor3 = newC
setOpt(settingKey, { newC.R, newC.G, newC.B })
if callback then
callback(newC, true)
end
end)
end)
sizeHook("toggle", function(ts)
local rowH = Crown.TF(math.floor(18 * ts + 0.5), 30)
local sw = math.clamp(Crown.TF(math.floor(11 * ts + 0.5), 20), 10, 22)
row.Size = UDim2.new(1, 0, 0, rowH)
lbl.Size = UDim2.new(1, -(sw + 10), 1, 0)
lbl.TextSize = (math.clamp(math.floor(10 * (0.75 + 0.25 * ts) + 0.5), 9, 15) + (Crown.TouchUI and 2 or 0))
colorBtn.Size = UDim2.new(0, sw, 0, sw)
colorBtn.Position = UDim2.new(1, -(sw + 2), 0.5, -math.floor(sw * 0.5))
end)
return row
end
function Deck.makeButton(parent, labelText, callback)
local btn = Instance.new("TextButton", parent)
btn.Size = UDim2.new(1, 0, 0, 22)
btn.BackgroundColor3 = Palette.ButtonBg
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Font = Enum.Font.GothamMedium
btn.RichText = false
btn.Text = tostring(labelText)
btn.TextColor3 = Palette.ButtonText
btn.TextSize = 10
local bC = Instance.new("UICorner", btn)
bC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local bS = Instance.new("UIStroke", btn)
bS.Color = Palette.Border
bS.Thickness = 1
local isHovered = false
local pressScale = Instance.new("UIScale", btn)
local function releasePress()
anim(pressScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
end
btn.MouseButton1Down:Connect(function()
anim(pressScale, { Scale = 0.94 }, 0.07)
end)
btn.MouseButton1Up:Connect(releasePress)
btn.MouseLeave:Connect(releasePress)
btn.MouseEnter:Connect(function()
isHovered = true
anim(btn, { BackgroundColor3 = Palette.HoverBg, TextColor3 = Palette.TextActive }, 0.1)
anim(bS, { Color = Palette.BorderActive }, 0.1)
end)
btn.MouseLeave:Connect(function()
isHovered = false
anim(btn, { BackgroundColor3 = Palette.ButtonBg, TextColor3 = Palette.ButtonText }, 0.1)
anim(bS, { Color = Palette.Border }, 0.1)
end)
btn.MouseButton1Click:Connect(function()
anim(btn, { BackgroundColor3 = Palette.BorderActive, TextColor3 = Palette.TextActive }, 0.08)
anim(bS, { Color = Palette.BorderActive }, 0.08)
task.delay(0.1, function()
if not btn or not btn.Parent then
return
end
local targetBg = isHovered and Palette.HoverBg or Palette.ButtonBg
local targetText = isHovered and Palette.TextActive or Palette.ButtonText
local targetStroke = isHovered and Palette.BorderActive or Palette.Border
anim(btn, { BackgroundColor3 = targetBg, TextColor3 = targetText }, 0.14)
anim(bS, { Color = targetStroke }, 0.14)
end)
if callback then
callback()
end
end)
hookSkin(function()
btn.BackgroundColor3 = isHovered and Palette.HoverBg or Palette.ButtonBg
btn.TextColor3 = isHovered and Palette.TextActive or Palette.ButtonText
bS.Color = isHovered and Palette.BorderActive or Palette.Border
end)
sizeHook("button", function(bs)
btn.Size = UDim2.new(1, 0, 0, Crown.TF(math.floor(22 * bs + 0.5), 34))
btn.TextSize = (math.clamp(math.floor(10 * (0.78 + 0.22 * bs) + 0.5), 9, 15) + (Crown.TouchUI and 2 or 0))
end)
return btn
end
function Deck.makePicker(parent, labelText, getItemsFunc, defaultChoice, onSelectCallback, customKey)
local frame = Instance.new("Frame", parent)
frame.Name = "Dropdown_" .. labelText
frame.Size = UDim2.new(1, -16, 0, 22)
frame.Position = UDim2.new(0, 16, 0, 0)
frame.BackgroundColor3 = Palette.InputBg
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
local fC = Instance.new("UICorner", frame)
fC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local fS = Instance.new("UIStroke", frame)
fS.Color = Palette.Border
fS.Thickness = 1
bindSkin(frame, "BackgroundColor3", "InputBg")
bindSkin(fS, "Color", "Border")
local header = Instance.new("TextButton", frame)
header.Size = UDim2.new(1, 0, 0, 22)
header.BackgroundTransparency = 1
header.Text = ""
local titleLbl = Instance.new("TextLabel", header)
titleLbl.Size = UDim2.new(0.35, 0, 1, 0)
titleLbl.Position = UDim2.new(0, 6, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamMedium
titleLbl.RichText = true
titleLbl.Text = richItalic(Crown.WName(labelText))
titleLbl.TextColor3 = Palette.TextMuted
titleLbl.TextSize = 9
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(titleLbl, "TextColor3", "TextMuted")
local selectedLbl = Instance.new("TextLabel", header)
selectedLbl.Size = UDim2.new(0.60, -20, 1, 0)
selectedLbl.Position = UDim2.new(0.37, 0, 0, 0)
selectedLbl.BackgroundTransparency = 1
selectedLbl.Font = Enum.Font.GothamMedium
selectedLbl.RichText = true
selectedLbl.Text = richItalic(tostring(defaultChoice or "All"))
selectedLbl.TextColor3 = Palette.TextActive
selectedLbl.TextSize = 9
selectedLbl.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(selectedLbl, "TextColor3", "TextActive")
local arrow = Instance.new("ImageLabel", header)
arrow.Size = UDim2.new(0, 8, 0, 8)
arrow.Position = UDim2.new(1, -14, 0.5, -4)
arrow.BackgroundTransparency = 1
arrow.Image = "rbxassetid://7733717755"
arrow.ImageColor3 = Palette.TextMuted
arrow.ScaleType = Enum.ScaleType.Fit
local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(1, -4, 0, 100)
scroll.Position = UDim2.new(0, 2, 0, 24)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = Crown.TouchUI and 6 or 4
scroll.ScrollBarImageColor3 = Palette.Accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
bindSkin(scroll, "ScrollBarImageColor3", "Accent")
local sLayout = Instance.new("UIListLayout", scroll)
sLayout.Padding = UDim.new(0, 2)
sLayout.SortOrder = Enum.SortOrder.LayoutOrder
local isExpanded = false
local currentChoice = tostring(defaultChoice or "All")
local prefix = (parent and parent.Parent and parent.Parent.Name:match("^Mod_(.+)"))
local settingKey = customKey or (prefix and (prefix .. "_" .. labelText)) or labelText
local function pickerMetrics()
local bs = ScaleState.Buttons or 1
local hdrH = Crown.TF(math.floor(22 * bs + 0.5), 34)
local itemH = Crown.TF(math.floor(18 * bs + 0.5), 30)
local txtSz = (math.clamp(math.floor(9 * (0.8 + 0.2 * bs) + 0.5), 9, 14) + (Crown.TouchUI and 2 or 0))
return bs, hdrH, itemH, txtSz
end
local function fillPicker()
for _, child in ipairs(scroll:GetChildren()) do
if child:IsA("TextButton") then
child:Destroy()
end
end
local _, hdrH, itemH, txtSz = pickerMetrics()
local items = (type(getItemsFunc) == "function") and getItemsFunc()
or (type(getItemsFunc) == "table" and getItemsFunc or {})
for _, item in ipairs(items) do
local itemStr = tostring(item)
local itemBtn = Instance.new("TextButton", scroll)
itemBtn.Size = UDim2.new(1, -4, 0, itemH)
itemBtn.BackgroundColor3 = (itemStr == currentChoice) and Palette.BorderActive or Palette.ModuleBg
itemBtn.BackgroundTransparency = (itemStr == currentChoice) and 0.5 or 0.8
itemBtn.BorderSizePixel = 0
itemBtn.Font = Enum.Font.GothamMedium
itemBtn.RichText = true
itemBtn.Text = "  " .. itemStr
itemBtn.TextColor3 = (itemStr == currentChoice) and Palette.TextActive or Palette.TextMuted
itemBtn.TextSize = txtSz
itemBtn.TextXAlignment = Enum.TextXAlignment.Left
local ibC = Instance.new("UICorner", itemBtn)
ibC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
itemBtn.MouseEnter:Connect(function()
if itemStr ~= currentChoice then
anim(itemBtn, { BackgroundTransparency = 0.4, TextColor3 = Palette.TextActive }, 0.1)
end
end)
itemBtn.MouseLeave:Connect(function()
if itemStr ~= currentChoice then
anim(itemBtn, { BackgroundTransparency = 0.8, TextColor3 = Palette.TextMuted }, 0.1)
end
end)
itemBtn.MouseButton1Click:Connect(function()
currentChoice = itemStr
selectedLbl.Text = richItalic(itemStr)
isExpanded = false
local _, curHdrH = pickerMetrics()
anim(arrow, { Rotation = 0, ImageColor3 = Palette.TextMuted }, 0.12)
anim(frame, { Size = UDim2.new(1, -16, 0, curHdrH) }, 0.15)
setOpt(settingKey, itemStr)
if onSelectCallback then
onSelectCallback(itemStr, true)
end
end)
end
scroll.CanvasSize = UDim2.new(0, 0, 0, sLayout.AbsoluteContentSize.Y + 4)
return hdrH
end
header.MouseButton1Click:Connect(function()
isExpanded = not isExpanded
local bs, hdrH = pickerMetrics()
if isExpanded then
fillPicker()
local listHeight = math.clamp(sLayout.AbsoluteContentSize.Y + 8, 20, math.floor(110 * bs + 0.5))
scroll.Size = UDim2.new(1, -4, 0, listHeight)
anim(arrow, { Rotation = 180, ImageColor3 = Palette.TextActive }, 0.12)
anim(frame, { Size = UDim2.new(1, -16, 0, hdrH + 4 + listHeight) }, 0.15)
else
anim(arrow, { Rotation = 0, ImageColor3 = Palette.TextMuted }, 0.12)
anim(frame, { Size = UDim2.new(1, -16, 0, hdrH) }, 0.15)
end
end)
hookSkin(function()
arrow.ImageColor3 = isExpanded and Palette.TextActive or Palette.TextMuted
if isExpanded then
fillPicker()
end
end)
sizeHook("button", function(bs)
local _, hdrH, _, txtSz = pickerMetrics()
header.Size = UDim2.new(1, 0, 0, hdrH)
titleLbl.TextSize = txtSz
selectedLbl.TextSize = txtSz
scroll.Position = UDim2.new(0, 2, 0, hdrH + 2)
if isExpanded then
fillPicker()
local listHeight = math.clamp(sLayout.AbsoluteContentSize.Y + 8, 20, math.floor(110 * bs + 0.5))
scroll.Size = UDim2.new(1, -4, 0, listHeight)
frame.Size = UDim2.new(1, -16, 0, hdrH + 4 + listHeight)
else
frame.Size = UDim2.new(1, -16, 0, hdrH)
end
end)
regOpt(settingKey, currentChoice, function(v)
currentChoice = tostring(v)
selectedLbl.Text = richItalic(currentChoice)
if onSelectCallback then
onSelectCallback(currentChoice, false)
end
end)
return frame
end
function Deck.makeInput(parent, placeholder, defaultVal, onFocusLost, customKey)
local frame = Instance.new("Frame", parent)
frame.Size = UDim2.new(1, -16, 0, 22)
frame.Position = UDim2.new(0, 16, 0, 0)
frame.BackgroundColor3 = Palette.InputBg
frame.BorderSizePixel = 0
local fC = Instance.new("UICorner", frame)
fC.CornerRadius = UDim.new(0, Crown.TouchUI and 8 or 5)
local fS = Instance.new("UIStroke", frame)
fS.Color = Palette.Border
fS.Thickness = 1
bindSkin(frame, "BackgroundColor3", "InputBg")
bindSkin(fS, "Color", "Border")
local box = Instance.new("TextBox", frame)
box.Size = UDim2.new(1, -12, 1, 0)
box.Position = UDim2.new(0, 6, 0, 0)
box.BackgroundTransparency = 1
box.Font = Enum.Font.GothamMedium
box.RichText = false
box.Text = defaultVal or ""
box.PlaceholderText = Crown.WName(placeholder) or "Custom Name..."
box.PlaceholderColor3 = Palette.TextDim
box.TextColor3 = Palette.TextActive
box.TextSize = 9
box.TextXAlignment = Enum.TextXAlignment.Left
box.ClearTextOnFocus = false
bindSkin(box, "PlaceholderColor3", "TextDim")
bindSkin(box, "TextColor3", "TextActive")
sizeHook("button", function(bs)
frame.Size = UDim2.new(1, -16, 0, Crown.TF(math.floor(22 * bs + 0.5), 34))
box.TextSize = (math.clamp(math.floor(9 * (0.8 + 0.2 * bs) + 0.5), 9, 14) + (Crown.TouchUI and 2 or 0))
end)
local prefix = (parent and parent.Parent and parent.Parent.Name:match("^Mod_(.+)"))
local settingKey = customKey or (prefix and (prefix .. "_" .. (placeholder or "CustomName"))) or placeholder
if settingKey then
regOpt(settingKey, defaultVal or "", function(v)
box.Text = tostring(v)
if onFocusLost then
pcall(onFocusLost, box.Text, false)
end
end)
end
box.FocusLost:Connect(function(enterPressed)
if settingKey then
setOpt(settingKey, box.Text)
end
if onFocusLost then
onFocusLost(box.Text, enterPressed)
end
end)
return frame, box
end
function Deck.makeNameInput(parent, placeholder, defaultVal, onFocusLost, customKey)
return Deck.makeInput(parent, placeholder, defaultVal, onFocusLost, customKey)
end
(function()
local Spec = Crown.CrownUISpec or {}
Crown.CrownUISpec = Spec
local function kittyTab(inst)
local cur = inst
while cur and cur.Parent do
local nm = cur.Name
if type(nm) == "string" and string.sub(nm, 1, 9) == "RailPage_" then
return string.sub(nm, 10)
end
cur = cur.Parent
end
return "Misc"
end
local function kittySide(inst)
local cur = inst
while cur and cur.Parent do
local nm = cur.Name
if nm == "LeftColumn" then
return "left"
elseif nm == "RightColumn" then
return "right"
end
cur = cur.Parent
end
return "left"
end
local function kittyPanel(inst)
local cur = inst
while cur and cur.Parent do
local nm = cur.Name
if type(nm) == "string" and string.sub(nm, 1, 5) == "Card_" then
local hdr = cur:FindFirstChild("Header")
if hdr and hdr.Text and hdr.Text ~= "" then
return hdr.Text
end
return string.sub(nm, 6)
end
cur = cur.Parent
end
return "Panel"
end
local function kittyMod(inst)
local cur = inst
while cur and cur.Parent do
local nm = cur.Name
if type(nm) == "string" then
if string.sub(nm, 1, 5) == "Card_" or string.sub(nm, 1, 9) == "RailPage_" then
return nil
end
local mm = string.match(nm, "^Mod_(.+)")
if mm then
return mm
end
end
cur = cur.Parent
end
return nil
end
local function kittyCtx(parent, entry)
entry.Order = #Spec + 1
entry.Tab = kittyTab(parent)
entry.Side = kittySide(parent)
entry.Panel = kittyPanel(parent)
table.insert(Spec, entry)
end
local origPanel = Deck.makePanel
Deck.makePanel = function(parent, titleText, layoutOrder)
local sm0 = (getgenv and getgenv() or _G).RICK_SMOOTH if sm0 then sm0() end
local card = origPanel(parent, titleText, layoutOrder)
pcall(kittyCtx, parent, { Kind = "Panel", Title = tostring((titleText ~= nil and titleText ~= "") and titleText or "Panel"), LayoutOrder = layoutOrder })
return card
end
local origModule = Deck.makeModule
Deck.makeModule = function(parent, titleText, defaultBind, onToggleCallback, onBindSet, defaultExpanded, initialEnabled, hideArrow)
local sm0 = (getgenv and getgenv() or _G).RICK_SMOOTH if sm0 then sm0() end
local content, modFrame = origModule(parent, titleText, defaultBind, onToggleCallback, onBindSet, defaultExpanded, initialEnabled, hideArrow)
pcall(kittyCtx, parent, {
Kind = "Module",
Title = tostring(titleText),
Key = tostring(titleText) .. "_Enabled",
InitialEnabled = (initialEnabled == true),
})
return content, modFrame
end
local origSwitch = Deck.makeSwitch
Deck.makeSwitch = function(parent, labelText, defaultState, callback, customKey, defaultBind)
local sm0 = (getgenv and getgenv() or _G).RICK_SMOOTH if sm0 then sm0() end
local row = origSwitch(parent, labelText, defaultState, callback, customKey, defaultBind)
pcall(function()
local prefix = kittyMod(parent)
local key = customKey or (prefix and (prefix .. "_" .. labelText)) or labelText
kittyCtx(parent, {
Kind = "Switch",
Label = tostring(labelText),
Key = key,
AliasKey = tostring(labelText),
Default = (defaultState == true),
Callback = callback,
HasBind = (defaultBind ~= nil),
ModuleKey = prefix,
})
end)
return row
end
local origChoices = Deck.makeChoices
Deck.makeChoices = function(parent, items, defaultIndex, callback, customKey)
local row = origChoices(parent, items, defaultIndex, callback, customKey)
pcall(function()
local itemsCopy = {}
for _, nm in ipairs(items or {}) do
itemsCopy[#itemsCopy + 1] = tostring(nm)
end
local key = customKey or ("Choice_" .. table.concat(itemsCopy, "_"))
local label = "Mode"
if type(customKey) == "string" and #customKey > 0 then
label = customKey:match("([^_]+)$") or "Mode"
end
kittyCtx(parent, {
Kind = "Choices",
Label = label,
Key = key,
Items = itemsCopy,
DefaultIndex = defaultIndex or 1,
Callback = callback,
})
end)
return row
end
local origSlider = Deck.makeSlider
Deck.makeSlider = function(parent, labelText, minVal, maxVal, defaultVal, isFloat, callback, customKey, opts)
local sm0 = (getgenv and getgenv() or _G).RICK_SMOOTH if sm0 then sm0() end
local s = origSlider(parent, labelText, minVal, maxVal, defaultVal, isFloat, callback, customKey, opts)
pcall(function()
local prefix = kittyMod(parent)
local key = customKey or (prefix and (prefix .. "_" .. labelText)) or labelText
kittyCtx(parent, {
Kind = "Slider",
Label = tostring(labelText),
Key = key,
AliasKey = tostring(labelText),
Min = minVal,
Max = maxVal,
Default = defaultVal,
IsFloat = (isFloat == true),
Callback = callback,
Fmt = (opts and opts.fmt) or nil,
Parse = (opts and opts.parse) or nil,
Step = (opts and opts.step) or nil,
})
end)
return s
end
local origColor = Deck.makeColorRow
Deck.makeColorRow = function(parent, labelText, defaultColor, callback, customKey)
local row = origColor(parent, labelText, defaultColor, callback, customKey)
pcall(function()
local prefix = kittyMod(parent)
local key = customKey or (prefix and (prefix .. "_" .. labelText .. "_Color")) or (labelText .. "_Color")
kittyCtx(parent, {
Kind = "Color",
Label = tostring(labelText),
Key = key,
Default = defaultColor or Color3.fromRGB(255, 255, 255),
Callback = callback,
})
end)
return row
end
local origButton = Deck.makeButton
Deck.makeButton = function(parent, labelText, callback)
local sm0 = (getgenv and getgenv() or _G).RICK_SMOOTH if sm0 then sm0() end
local btn = origButton(parent, labelText, callback)
pcall(kittyCtx, parent, { Kind = "Button", Label = tostring(labelText), Callback = callback })
return btn
end
local origPicker = Deck.makePicker
Deck.makePicker = function(parent, labelText, getItemsFunc, defaultChoice, onSelectCallback, customKey)
local sm0 = (getgenv and getgenv() or _G).RICK_SMOOTH if sm0 then sm0() end
local frame = origPicker(parent, labelText, getItemsFunc, defaultChoice, onSelectCallback, customKey)
pcall(function()
local prefix = kittyMod(parent)
local key = customKey or (prefix and (prefix .. "_" .. labelText)) or labelText
kittyCtx(parent, {
Kind = "Picker",
Label = tostring(labelText),
Key = key,
GetItems = getItemsFunc,
Default = tostring(defaultChoice or "All"),
OnSelect = onSelectCallback,
})
end)
return frame
end
local origInput = Deck.makeInput
Deck.makeInput = function(parent, placeholder, defaultVal, onFocusLost, customKey)
local frame = origInput(parent, placeholder, defaultVal, onFocusLost, customKey)
pcall(function()
local prefix = kittyMod(parent)
local key = customKey or (prefix and (prefix .. "_" .. (placeholder or "CustomName"))) or placeholder
kittyCtx(parent, {
Kind = "Input",
Label = (type(customKey) == "string" and #customKey > 0 and customKey:match("([^_]+)$")) or tostring(placeholder or "Input"),
Key = key,
Default = tostring(defaultVal or ""),
OnInput = onFocusLost,
Placeholder = tostring(placeholder or ""),
})
end)
return frame
end
Crown._DeckOrig = {
Panel = origPanel,
Module = origModule,
Switch = origSwitch,
Choices = origChoices,
Slider = origSlider,
Color = origColor,
Button = origButton,
Picker = origPicker,
Input = origInput,
}
end)()
local RailDefinitions =
{ { Id = "ESP" }, { Id = "Combat" }, { Id = "Killer" }, { Id = "Misc" }, { Id = "Dashboard" }, {
Id = "Lobby Statistics",
}, { Id = "Configs" } }
for order, def in ipairs(RailDefinitions) do
registerRailTab(def.Id, nil, order)
end
focusRailTab("ESP")
local pageDashboard = Crown.TabPages["Dashboard"]:FindFirstChild("Scroll")
local function __RICK43_SCOPE_UI()
if pageDashboard then
local dLayout = pageDashboard:FindFirstChildOfClass("UIListLayout")
if dLayout then
dLayout:Destroy()
end
local leftCol = Instance.new("Frame", pageDashboard)
leftCol.Name = "LeftColumn"
leftCol.Size = UDim2.new(0.5, -6, 1, 0)
leftCol.Position = UDim2.new(0, 0, 0, 0)
leftCol.BackgroundTransparency = 1
local leftLayout = Instance.new("UIListLayout", leftCol)
leftLayout.Padding = UDim.new(0, 10)
leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
local rightCol = Instance.new("Frame", pageDashboard)
rightCol.Name = "RightColumn"
rightCol.Size = UDim2.new(0.5, -6, 1, 0)
rightCol.Position = UDim2.new(0.5, 6, 0, 0)
rightCol.BackgroundTransparency = 1
local rightLayout = Instance.new("UIListLayout", rightCol)
rightLayout.Padding = UDim.new(0, 10)
rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
local cardProfile = Instance.new("Frame", leftCol)
cardProfile.Name = "Card_UserProfile"
cardProfile.Size = UDim2.new(1, 0, 0, 115)
cardProfile.BackgroundColor3 = Palette.SidebarBg
cardProfile.BorderSizePixel = 0
cardProfile.LayoutOrder = 1
bindSkin(cardProfile, "BackgroundColor3", "SidebarBg")
local cpCorner = Instance.new("UICorner", cardProfile)
cpCorner.CornerRadius = UDim.new(0, 3)
local cpStroke = Instance.new("UIStroke", cardProfile)
cpStroke.Color = Palette.Border
cpStroke.Thickness = 1
bindSkin(cpStroke, "Color", "Border")
local cpHeader = Instance.new("TextLabel", cardProfile)
cpHeader.Name = "Header"
cpHeader.Size = UDim2.new(1, -24, 0, 14)
cpHeader.Position = UDim2.new(0, 12, 0, 10)
cpHeader.BackgroundTransparency = 1
cpHeader.Font = Enum.Font.GothamBold
cpHeader.Text = "Account Overview"
cpHeader.TextSize = 11
cpHeader.TextColor3 = Palette.TextDim
cpHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cpHeader, "TextColor3", "TextDim")
local userRow = Instance.new("Frame", cardProfile)
userRow.Name = "UserRow"
userRow.Size = UDim2.new(1, -24, 0, 18)
userRow.Position = UDim2.new(0, 12, 0, 28)
userRow.BackgroundTransparency = 1
local userNameLbl = Instance.new("TextLabel", userRow)
userNameLbl.Name = "Username"
userNameLbl.Size = UDim2.new(1, -70, 1, 0)
userNameLbl.Position = UDim2.new(0, 0, 0, 0)
userNameLbl.BackgroundTransparency = 1
userNameLbl.Font = Enum.Font.GothamBold
userNameLbl.Text = (Crown.Username and Crown.Username ~= "Operator" and Crown.Username ~= "")
and Crown.Username
or "aSgarraComunisT26"
userNameLbl.TextSize = 13
userNameLbl.TextColor3 = Palette.TextActive
userNameLbl.TextXAlignment = Enum.TextXAlignment.Left
userNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
bindSkin(userNameLbl, "TextColor3", "TextActive")
local badge = Instance.new("Frame", userRow)
badge.Name = "Badge"
badge.Size = UDim2.new(0, 64, 0, 16)
badge.Position = UDim2.new(1, -64, 0, 1)
badge.BackgroundColor3 = Palette.ButtonBg
badge.BorderSizePixel = 0
bindSkin(badge, "BackgroundColor3", "ButtonBg")
local badgeCorner = Instance.new("UICorner", badge)
badgeCorner.CornerRadius = UDim.new(0, 2)
local badgeStroke = Instance.new("UIStroke", badge)
badgeStroke.Color = Palette.Border
badgeStroke.Thickness = 1
bindSkin(badgeStroke, "Color", "Border")
local badgeLbl = Instance.new("TextLabel", badge)
badgeLbl.Name = "Label"
badgeLbl.Size = UDim2.new(1, 0, 1, 0)
badgeLbl.BackgroundTransparency = 1
badgeLbl.Font = Enum.Font.RobotoMono
badgeLbl.Text = "PREMIUM"
badgeLbl.TextSize = 9
badgeLbl.TextColor3 = Palette.ButtonText
badgeLbl.TextXAlignment = Enum.TextXAlignment.Center
bindSkin(badgeLbl, "TextColor3", "ButtonText")
local cpDivider = Instance.new("Frame", cardProfile)
cpDivider.Name = "Divider"
cpDivider.Size = UDim2.new(1, -24, 0, 1)
cpDivider.Position = UDim2.new(0, 12, 0, 52)
cpDivider.BackgroundColor3 = Palette.Divider
cpDivider.BorderSizePixel = 0
bindSkin(cpDivider, "BackgroundColor3", "Divider")
local row1 = Instance.new("Frame", cardProfile)
row1.Name = "Row_Subscription"
row1.Size = UDim2.new(1, -24, 0, 24)
row1.Position = UDim2.new(0, 12, 0, 58)
row1.BackgroundTransparency = 1
local row1Label = Instance.new("TextLabel", row1)
row1Label.Name = "Label"
row1Label.Size = UDim2.new(0.5, 0, 1, 0)
row1Label.BackgroundTransparency = 1
row1Label.Font = Enum.Font.GothamMedium
row1Label.Text = "Subscription"
row1Label.TextSize = 10
row1Label.TextColor3 = Palette.TextDim
row1Label.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(row1Label, "TextColor3", "TextDim")
local row1Value = Instance.new("TextLabel", row1)
row1Value.Name = "Value"
row1Value.Size = UDim2.new(0.5, 0, 1, 0)
row1Value.Position = UDim2.new(0.5, 0, 0, 0)
row1Value.BackgroundTransparency = 1
row1Value.Font = Enum.Font.RobotoMono
row1Value.Text = (Crown.ExpiryDays and Crown.ExpiryDays ~= "N/A" and Crown.ExpiryDays ~= "")
and Crown.ExpiryDays
or "Expired (0 Days)"
row1Value.TextSize = 10
row1Value.TextColor3 = Palette.TextActive
row1Value.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(row1Value, "TextColor3", "TextActive")
local row2 = Instance.new("Frame", cardProfile)
row2.Name = "Row_ActiveKey"
row2.Size = UDim2.new(1, -24, 0, 24)
row2.Position = UDim2.new(0, 12, 0, 84)
row2.BackgroundTransparency = 1
local row2Label = Instance.new("TextLabel", row2)
row2Label.Name = "Label"
row2Label.Size = UDim2.new(0.35, 0, 1, 0)
row2Label.BackgroundTransparency = 1
row2Label.Font = Enum.Font.GothamMedium
row2Label.Text = "Active Key"
row2Label.TextSize = 10
row2Label.TextColor3 = Palette.TextDim
row2Label.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(row2Label, "TextColor3", "TextDim")
local row2Value = Instance.new("TextLabel", row2)
row2Value.Name = "Value"
row2Value.Size = UDim2.new(0.65, 0, 1, 0)
row2Value.Position = UDim2.new(0.35, 0, 0, 0)
row2Value.BackgroundTransparency = 1
row2Value.Font = Enum.Font.RobotoMono
row2Value.Text = (
Crown.ActiveLicense
and Crown.ActiveLicense ~= "None"
and Crown.ActiveLicense ~= "UNLICENSED"
)
and Crown.ActiveLicense
or "None"
row2Value.TextSize = 10
row2Value.TextColor3 = Palette.TextMuted
row2Value.TextXAlignment = Enum.TextXAlignment.Right
row2Value.TextTruncate = Enum.TextTruncate.AtEnd
bindSkin(row2Value, "TextColor3", "TextMuted")
local cardAuth = Instance.new("Frame", leftCol)
cardAuth.Name = "Card_LicenseAuth"
cardAuth.Size = UDim2.new(1, 0, 0, 105)
cardAuth.BackgroundColor3 = Palette.SidebarBg
cardAuth.BorderSizePixel = 0
cardAuth.LayoutOrder = 2
bindSkin(cardAuth, "BackgroundColor3", "SidebarBg")
local caCorner = Instance.new("UICorner", cardAuth)
caCorner.CornerRadius = UDim.new(0, 3)
local caStroke = Instance.new("UIStroke", cardAuth)
caStroke.Color = Palette.Border
caStroke.Thickness = 1
bindSkin(caStroke, "Color", "Border")
local caHeader = Instance.new("TextLabel", cardAuth)
caHeader.Name = "Header"
caHeader.Size = UDim2.new(1, -24, 0, 14)
caHeader.Position = UDim2.new(0, 12, 0, 10)
caHeader.BackgroundTransparency = 1
caHeader.Font = Enum.Font.GothamBold
caHeader.Text = "License Authentication"
caHeader.TextSize = 11
caHeader.TextColor3 = Palette.TextDim
caHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(caHeader, "TextColor3", "TextDim")
local caDivider = Instance.new("Frame", cardAuth)
caDivider.Name = "Divider"
caDivider.Size = UDim2.new(1, -24, 0, 1)
caDivider.Position = UDim2.new(0, 12, 0, 29)
caDivider.BackgroundColor3 = Palette.Divider
caDivider.BorderSizePixel = 0
bindSkin(caDivider, "BackgroundColor3", "Divider")
local authRow = Instance.new("Frame", cardAuth)
authRow.Name = "AuthRow"
authRow.Size = UDim2.new(1, -24, 0, 26)
authRow.Position = UDim2.new(0, 12, 0, 36)
authRow.BackgroundTransparency = 1
local inputContainer = Instance.new("Frame", authRow)
inputContainer.Name = "InputContainer"
inputContainer.Size = UDim2.new(1, -74, 1, 0)
inputContainer.Position = UDim2.new(0, 0, 0, 0)
inputContainer.BackgroundColor3 = Palette.InputBg
inputContainer.BorderSizePixel = 0
bindSkin(inputContainer, "BackgroundColor3", "InputBg")
local icC = Instance.new("UICorner", inputContainer)
icC.CornerRadius = UDim.new(0, 3)
local icS = Instance.new("UIStroke", inputContainer)
icS.Color = Palette.Border
icS.Thickness = 1
bindSkin(icS, "Color", "Border")
local keyBox = Instance.new("TextBox", inputContainer)
keyBox.Name = "KeyBox"
keyBox.Size = UDim2.new(1, -12, 1, 0)
keyBox.Position = UDim2.new(0, 6, 0, 0)
keyBox.BackgroundTransparency = 1
keyBox.Font = Enum.Font.RobotoMono
keyBox.Text = ""
keyBox.PlaceholderText = "Enter license key..."
keyBox.PlaceholderColor3 = Palette.TextDim
keyBox.TextColor3 = Palette.TextActive
keyBox.TextSize = 10
keyBox.TextXAlignment = Enum.TextXAlignment.Left
keyBox.ClearTextOnFocus = false
bindSkin(keyBox, "PlaceholderColor3", "TextDim")
bindSkin(keyBox, "TextColor3", "TextActive")
local redeemBtn = Instance.new("TextButton", authRow)
redeemBtn.Name = "RedeemBtn"
redeemBtn.Size = UDim2.new(0, 68, 1, 0)
redeemBtn.Position = UDim2.new(1, -68, 0, 0)
redeemBtn.BackgroundColor3 = Palette.ButtonBg
redeemBtn.BorderSizePixel = 0
redeemBtn.AutoButtonColor = false
redeemBtn.Font = Enum.Font.GothamBold
redeemBtn.Text = "Redeem"
redeemBtn.TextColor3 = Palette.ButtonText
redeemBtn.TextSize = 10
bindSkin(redeemBtn, "BackgroundColor3", "ButtonBg")
bindSkin(redeemBtn, "TextColor3", "ButtonText")
local rC = Instance.new("UICorner", redeemBtn)
rC.CornerRadius = UDim.new(0, 3)
local rS = Instance.new("UIStroke", redeemBtn)
rS.Color = Palette.BorderActive
rS.Thickness = 1
bindSkin(rS, "Color", "BorderActive")
redeemBtn.MouseEnter:Connect(function()
anim(redeemBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
redeemBtn.MouseLeave:Connect(function()
anim(redeemBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
redeemBtn.MouseButton1Click:Connect(function()
local raw = keyBox.Text
Crown.CheckKey(raw, nil, function(success)
if success then
keyBox.Text = ""
end
end)
end)
local unlinkBtn = Instance.new("TextButton", cardAuth)
unlinkBtn.Name = "UnlinkBtn"
unlinkBtn.Size = UDim2.new(1, -24, 0, 24)
unlinkBtn.Position = UDim2.new(0, 12, 0, 68)
unlinkBtn.BackgroundColor3 = Palette.ButtonBg
unlinkBtn.BorderSizePixel = 0
unlinkBtn.AutoButtonColor = false
unlinkBtn.Font = Enum.Font.GothamMedium
unlinkBtn.Text = "Unlink License Key"
unlinkBtn.TextColor3 = Palette.ButtonText
unlinkBtn.TextSize = 11
bindSkin(unlinkBtn, "BackgroundColor3", "ButtonBg")
bindSkin(unlinkBtn, "TextColor3", "ButtonText")
local uC = Instance.new("UICorner", unlinkBtn)
uC.CornerRadius = UDim.new(0, 2)
local uS = Instance.new("UIStroke", unlinkBtn)
uS.Color = Palette.Border
uS.Thickness = 1
bindSkin(uS, "Color", "Border")
unlinkBtn.MouseEnter:Connect(function()
anim(unlinkBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
unlinkBtn.MouseLeave:Connect(function()
anim(unlinkBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
sizeHook("button", function(bs)
local authH = math.floor(26 * bs + 0.5)
local unlinkH = math.floor(24 * bs + 0.5)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
authRow.Size = UDim2.new(1, -24, 0, authH)
redeemBtn.TextSize = txtSz
unlinkBtn.Position = UDim2.new(0, 12, 0, 36 + authH + 6)
unlinkBtn.Size = UDim2.new(1, -24, 0, unlinkH)
unlinkBtn.TextSize = math.clamp(math.floor(11 * (0.8 + 0.2 * bs) + 0.5), 10, 15)
cardAuth.Size = UDim2.new(1, 0, 0, 36 + authH + 6 + unlinkH + 10)
end)
unlinkBtn.MouseButton1Click:Connect(function()
Crown.DropKey()
keyBox.Text = ""
end)
local cardEnv = Instance.new("Frame", rightCol)
cardEnv.Name = "Card_EnvironmentBuild"
cardEnv.Size = UDim2.new(1, 0, 0, 115)
cardEnv.BackgroundColor3 = Palette.SidebarBg
cardEnv.BorderSizePixel = 0
cardEnv.LayoutOrder = 1
bindSkin(cardEnv, "BackgroundColor3", "SidebarBg")
local ceCorner = Instance.new("UICorner", cardEnv)
ceCorner.CornerRadius = UDim.new(0, 3)
local ceStroke = Instance.new("UIStroke", cardEnv)
ceStroke.Color = Palette.Border
ceStroke.Thickness = 1
bindSkin(ceStroke, "Color", "Border")
local ceHeader = Instance.new("TextLabel", cardEnv)
ceHeader.Name = "Header"
ceHeader.Size = UDim2.new(1, -24, 0, 14)
ceHeader.Position = UDim2.new(0, 12, 0, 10)
ceHeader.BackgroundTransparency = 1
ceHeader.Font = Enum.Font.GothamBold
ceHeader.Text = "Client Environment"
ceHeader.TextSize = 11
ceHeader.TextColor3 = Palette.TextDim
ceHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(ceHeader, "TextColor3", "TextDim")
local ceDivider = Instance.new("Frame", cardEnv)
ceDivider.Name = "Divider"
ceDivider.Size = UDim2.new(1, -24, 0, 1)
ceDivider.Position = UDim2.new(0, 12, 0, 29)
ceDivider.BackgroundColor3 = Palette.Divider
ceDivider.BorderSizePixel = 0
bindSkin(ceDivider, "BackgroundColor3", "Divider")
local envRow1 = Instance.new("Frame", cardEnv)
envRow1.Name = "Row_Executor"
envRow1.Size = UDim2.new(1, -24, 0, 22)
envRow1.Position = UDim2.new(0, 12, 0, 36)
envRow1.BackgroundTransparency = 1
local envLbl1 = Instance.new("TextLabel", envRow1)
envLbl1.Size = UDim2.new(0.4, 0, 1, 0)
envLbl1.BackgroundTransparency = 1
envLbl1.Font = Enum.Font.GothamMedium
envLbl1.Text = "Executor"
envLbl1.TextSize = 11
envLbl1.TextColor3 = Palette.TextDim
envLbl1.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(envLbl1, "TextColor3", "TextDim")
local envVal1 = Instance.new("TextLabel", envRow1)
envVal1.Size = UDim2.new(0.6, 0, 1, 0)
envVal1.Position = UDim2.new(0.4, 0, 0, 0)
envVal1.BackgroundTransparency = 1
envVal1.Font = Enum.Font.RobotoMono
envVal1.Text = (
Crown.Executor
and Crown.Executor ~= "Standard"
and Crown.Executor ~= "Native / Studio"
and Crown.Executor
) or "Volt"
envVal1.TextSize = 11
envVal1.TextColor3 = Palette.TextActive
envVal1.TextXAlignment = Enum.TextXAlignment.Right
envVal1.TextTruncate = Enum.TextTruncate.AtEnd
bindSkin(envVal1, "TextColor3", "TextActive")
local envRow2 = Instance.new("Frame", cardEnv)
envRow2.Name = "Row_BuildType"
envRow2.Size = UDim2.new(1, -24, 0, 22)
envRow2.Position = UDim2.new(0, 12, 0, 60)
envRow2.BackgroundTransparency = 1
local envLbl2 = Instance.new("TextLabel", envRow2)
envLbl2.Size = UDim2.new(0.4, 0, 1, 0)
envLbl2.BackgroundTransparency = 1
envLbl2.Font = Enum.Font.GothamMedium
envLbl2.Text = "Build Type"
envLbl2.TextSize = 11
envLbl2.TextColor3 = Palette.TextDim
envLbl2.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(envLbl2, "TextColor3", "TextDim")
local envVal2 = Instance.new("TextLabel", envRow2)
envVal2.Size = UDim2.new(0.6, 0, 1, 0)
envVal2.Position = UDim2.new(0.4, 0, 0, 0)
envVal2.BackgroundTransparency = 1
envVal2.Font = Enum.Font.RobotoMono
envVal2.Text = "v21.15"
envVal2.TextSize = 11
envVal2.TextColor3 = Palette.TextActive
envVal2.TextXAlignment = Enum.TextXAlignment.Right
envVal2.TextTruncate = Enum.TextTruncate.AtEnd
bindSkin(envVal2, "TextColor3", "TextActive")
local envRow3 = Instance.new("Frame", cardEnv)
envRow3.Name = "Row_HwidStatus"
envRow3.Size = UDim2.new(1, -24, 0, 22)
envRow3.Position = UDim2.new(0, 12, 0, 84)
envRow3.BackgroundTransparency = 1
local envLbl3 = Instance.new("TextLabel", envRow3)
envLbl3.Size = UDim2.new(0.5, 0, 1, 0)
envLbl3.BackgroundTransparency = 1
envLbl3.Font = Enum.Font.GothamMedium
envLbl3.Text = "HWID Status"
envLbl3.TextSize = 11
envLbl3.TextColor3 = Palette.TextDim
envLbl3.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(envLbl3, "TextColor3", "TextDim")
local envVal3 = Instance.new("TextLabel", envRow3)
envVal3.Size = UDim2.new(0.5, 0, 1, 0)
envVal3.Position = UDim2.new(0.5, 0, 0, 0)
envVal3.BackgroundTransparency = 1
envVal3.Font = Enum.Font.RobotoMono
envVal3.Text = "Locked"
envVal3.TextSize = 11
envVal3.TextColor3 = Palette.TextMuted
envVal3.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(envVal3, "TextColor3", "TextMuted")
local cardLinks = Instance.new("Frame", rightCol)
cardLinks.Name = "Card_LinksResources"
cardLinks.Size = UDim2.new(1, 0, 0, 72)
cardLinks.BackgroundColor3 = Palette.SidebarBg
cardLinks.BorderSizePixel = 0
cardLinks.LayoutOrder = 2
bindSkin(cardLinks, "BackgroundColor3", "SidebarBg")
local clCorner = Instance.new("UICorner", cardLinks)
clCorner.CornerRadius = UDim.new(0, 3)
local clStroke = Instance.new("UIStroke", cardLinks)
clStroke.Color = Palette.Border
clStroke.Thickness = 1
bindSkin(clStroke, "Color", "Border")
local clHeader = Instance.new("TextLabel", cardLinks)
clHeader.Name = "Header"
clHeader.Size = UDim2.new(1, -24, 0, 14)
clHeader.Position = UDim2.new(0, 12, 0, 10)
clHeader.BackgroundTransparency = 1
clHeader.Font = Enum.Font.GothamBold
clHeader.Text = "Links & Resources"
clHeader.TextSize = 11
clHeader.TextColor3 = Palette.TextDim
clHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(clHeader, "TextColor3", "TextDim")
local clDivider = Instance.new("Frame", cardLinks)
clDivider.Name = "Divider"
clDivider.Size = UDim2.new(1, -24, 0, 1)
clDivider.Position = UDim2.new(0, 12, 0, 29)
clDivider.BackgroundColor3 = Palette.Divider
clDivider.BorderSizePixel = 0
bindSkin(clDivider, "BackgroundColor3", "Divider")
local discordBtn = Instance.new("TextButton", cardLinks)
discordBtn.Name = "DiscordBtn"
discordBtn.Size = UDim2.new(1, -24, 0, 24)
discordBtn.Position = UDim2.new(0, 12, 0, 38)
discordBtn.BackgroundColor3 = Palette.ButtonBg
discordBtn.BorderSizePixel = 0
discordBtn.AutoButtonColor = false
discordBtn.Font = Enum.Font.GothamMedium
discordBtn.Text = "Copy Discord Invite"
discordBtn.TextSize = 11
discordBtn.TextColor3 = Palette.ButtonText
bindSkin(discordBtn, "BackgroundColor3", "ButtonBg")
bindSkin(discordBtn, "TextColor3", "ButtonText")
local dbCorner = Instance.new("UICorner", discordBtn)
dbCorner.CornerRadius = UDim.new(0, 2)
local dbStroke = Instance.new("UIStroke", discordBtn)
dbStroke.Color = Palette.Border
dbStroke.Thickness = 1
bindSkin(dbStroke, "Color", "Border")
discordBtn.MouseEnter:Connect(function()
anim(discordBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
discordBtn.MouseLeave:Connect(function()
anim(discordBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
discordBtn.MouseButton1Click:Connect(function()
local copied = false
if type(setclipboard) == "function" then
copied = pcall(setclipboard, "https://discord.gg/XG6wqCKcc")
elseif type(toclipboard) == "function" then
copied = pcall(toclipboard, "https://discord.gg/XG6wqCKcc")
end
if copied then
pcall(toastMsg, "Community", "Discord invite copied - see you there!", "success")
else
pcall(toastMsg, "Community", "Discord: discord.gg/XG6wqCKcc", "info")
end
end)
sizeHook("button", function(bs)
local btnH = math.floor(24 * bs + 0.5)
local txtSz = math.clamp(math.floor(11 * (0.8 + 0.2 * bs) + 0.5), 10, 15)
discordBtn.Size = UDim2.new(1, -24, 0, btnH)
discordBtn.TextSize = txtSz
discordBtn.Position = UDim2.new(0, 12, 0, 38)
cardLinks.Size = UDim2.new(1, 0, 0, 38 + btnH + 10)
end)

Crown.OnUiRefresh(function()
local userDisplay = (Crown.Username and Crown.Username ~= "Operator" and Crown.Username ~= "")
and Crown.Username
or "aSgarraComunisT26"
userNameLbl.Text = userDisplay
local isExpired = (Crown.SubscriptionStatus == "Expired")
badgeLbl.Text = Crown.IsPremium and "PREMIUM" or (isExpired and "EXPIRED" or "FREE USER")
badgeLbl.TextColor3 = Crown.IsPremium and Palette.ButtonText
or (isExpired and Color3.fromRGB(240, 80, 80) or Palette.TextMuted)
badgeStroke.Color = Crown.IsPremium and Palette.BorderActive
or (isExpired and Color3.fromRGB(60, 20, 20) or Palette.Border)
row1Value.Text = (Crown.ExpiryDays and Crown.ExpiryDays ~= "N/A" and Crown.ExpiryDays ~= "")
and Crown.ExpiryDays
or "Expired (0 Days)"
row2Value.Text = (
Crown.ActiveLicense
and Crown.ActiveLicense ~= "None"
and Crown.ActiveLicense ~= "UNLICENSED"
)
and Crown.ActiveLicense
or "None"
envVal1.Text = (
Crown.Executor
and Crown.Executor ~= "Standard"
and Crown.Executor ~= "Native / Studio"
and Crown.Executor
) or "Volt"
end)
end
end
__RICK43_SCOPE_UI()
local pageVisuals = Crown.TabPages["ESP"]:FindFirstChild("Scroll")
if pageVisuals then
local leftCol, rightCol = Deck.makeTwoCols(pageVisuals)
local cPlayers = Deck.makePanel(leftCol, "Player ESP", 1)
local modMaster = Deck.makeModule(cPlayers, "Master Switch", "None", nil, nil, nil, true)
regOpt("Master Switch_Enabled", true)
Deck.makeSwitch(modMaster, "Hide Text", false, nil, "Master Switch_Hide Text")
local modSurv = Deck.makeModule(cPlayers, "Survivor ESP", "None", nil, nil, nil, false)
regOpt("Survivor ESP_Enabled", false)
Deck.makeSwitch(modSurv, "Highlight Silhouette", true)
Deck.makeColorRow(modSurv, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modSurv, "Fill Transparency", 0, 100, 75, false)
Deck.makeColorRow(modSurv, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modSurv, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modSurv, "Health State Colors", false, nil, "Survivor ESP_Health State Colors")
Deck.makeColorRow(modSurv, "Healthy Color", Color3.fromRGB(84, 186, 112), nil, "Survivor ESP_Healthy Color_Color")
Deck.makeColorRow(modSurv, "Injured Color", Color3.fromRGB(205, 86, 78), nil, "Survivor ESP_Injured Color_Color")
Deck.makeSwitch(modSurv, "Hide Text", false)
Deck.makeSwitch(modSurv, "View Distance", false)
Deck.makeSwitch(modSurv, "Hooks", false)
Deck.makeSwitch(modSurv, "View State", true)
Deck.makeSwitch(modSurv, "View Item", false)
Deck.makeSwitch(modSurv, "View Survivor Elo", false)
Deck.makeSwitch(modSurv, "View Killer Elo", false)
Deck.makeNameInput(modSurv, "Custom Name", "Survivor")
Deck.makeColorRow(modSurv, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modSurv, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modMe = Deck.makeModule(cPlayers, "Me ESP", "None")
regOpt("Me ESP_Enabled", false)
Deck.makeSwitch(modMe, "Highlight Silhouette", true)
Deck.makeColorRow(modMe, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modMe, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modMe, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modMe, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modMe, "Hide Text", false)
Deck.makeSwitch(modMe, "View Role & State", true)
Deck.makeNameInput(modMe, "Custom Name", "Me")
Deck.makeColorRow(modMe, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modMe, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modKill = Deck.makeModule(cPlayers, "Killer ESP", "None", nil, nil, nil, false)
regOpt("Killer ESP_Enabled", false)
Deck.makeSwitch(modKill, "Highlight Silhouette", true)
Deck.makeColorRow(modKill, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modKill, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modKill, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modKill, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modKill, "Hide Text", false)
Deck.makeSwitch(modKill, "View Name", true, nil, "Killer ESP_View Name")
Deck.makeSwitch(modKill, "View Distance", false)
Deck.makeSwitch(modKill, "View Killer", false)
Deck.makeNameInput(modKill, "Custom Name", "Killer")
Deck.makeColorRow(modKill, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modKill, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modTracers = Deck.makeModule(cPlayers, "Tracers", "None")
regOpt("Tracers_Enabled", false)
Deck.makeChoices(modTracers, { "Bottom", "Center", "Mouse", "Top" }, 1, nil, "Tracers_Origin")
Deck.makeChoices(modTracers, { "All Players", "Killer", "Survivors", "Objectives" }, 1, nil, "Tracers_Filter")
Deck.makeSlider(modTracers, "Tracer Thickness", 1, 5, 1, false)
Deck.makeSlider(modTracers, "Tracer Transparency", 0, 100, 30, false)
Deck.makeColorRow(modTracers, "Tracer Color", Color3.fromRGB(255, 255, 255))
Deck.makeSwitch(modTracers, "Team Adaptive Colors", true)
local cOverlays = Deck.makePanel(leftCol, "Overlays", 3)
local modBanner = Deck.makeModule(cOverlays, "Status Banner", "None", function(state)
if Crown.ToggleStatusBanner then
Crown.ToggleStatusBanner(state)
end
end, nil, nil, true)
regOpt("Status Banner_Enabled", false)
Deck.makeSwitch(modBanner, "Show Map", true, nil, "Status Banner_Show Map")
Deck.makeSwitch(modBanner, "Show Killer", true, nil, "Status Banner_Show Killer")
Deck.makeSwitch(modBanner, "Show Ability Cooldowns", true, nil, "Status Banner_Show Ability Cooldowns")
Deck.makeSwitch(modBanner, "Show Performance Stats", true, nil, "Status Banner_Show Performance Stats")
do
local modKeybindsHud = Deck.makeModule(cOverlays, "Keybinds Overlay", "None", function()
if Crown.SyncFeatureOverlays then
pcall(Crown.SyncFeatureOverlays)
end
end)
regOpt("Keybinds Overlay_Enabled", false)
Deck.makeSwitch(
modKeybindsHud,
"Show Unbound / Inactive",
false,
nil,
"Keybinds Overlay_Show Unbound / Inactive"
)
Deck.makeSwitch(modKeybindsHud, "Show Title Header", true, nil, "Keybinds Overlay_Show Title Header")
Deck.makeSwitch(modKeybindsHud, "Highlight Active State", true, nil, "Keybinds Overlay_Highlight Active State")
Deck.makeSwitch(modKeybindsHud, "Include Menu Key", true, nil, "Keybinds Overlay_Include Menu Key")
end
local cObjectives = Deck.makePanel(rightCol, "Objective ESP", 1)
local modGen = Deck.makeModule(cObjectives, "Generator ESP", "None", nil, nil, nil, false)
regOpt("Generator ESP_Enabled", false)
Deck.makeSwitch(modGen, "Highlight Silhouette", true)
Deck.makeColorRow(modGen, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modGen, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modGen, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modGen, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modGen, "Hide Text", false)
Deck.makeSwitch(modGen, "View Name", true, nil, "Generator ESP_View Name")
Deck.makeSwitch(modGen, "View Progress", true)
Deck.makeSwitch(modGen, "View Repairing Count", true)
Deck.makeSwitch(modGen, "View Distance", false)
Deck.makeSwitch(modGen, "View Completed Generators", false)
Deck.makeNameInput(modGen, "Custom Name", "Generator")
Deck.makeColorRow(modGen, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modGen, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
Deck.makeSwitch(modGen, "Text Follow Color", true, nil, "Generator ESP_Text Follow Color")
local modGate = Deck.makeModule(cObjectives, "Exit Gate ESP", "None", nil, nil, nil, false)
regOpt("Exit Gate ESP_Enabled", false)
Deck.makeSwitch(modGate, "Highlight Silhouette", true)
Deck.makeColorRow(modGate, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modGate, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modGate, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modGate, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modGate, "Hide Text", false)
Deck.makeSwitch(modGate, "View Name", true, nil, "Exit Gate ESP_View Name")
Deck.makeSwitch(modGate, "View Progress", true)
Deck.makeSwitch(modGate, "View Distance", false)
Deck.makeNameInput(modGate, "Custom Name", "Exit Gate")
Deck.makeColorRow(modGate, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modGate, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modHook = Deck.makeModule(cObjectives, "Hook ESP", "None")
regOpt("Hook ESP_Enabled", false)
Deck.makeSwitch(modHook, "Highlight Silhouette", true)
Deck.makeColorRow(modHook, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modHook, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modHook, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modHook, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modHook, "Hide Text", false)
Deck.makeSwitch(modHook, "View Distance", false)
Deck.makeNameInput(modHook, "Custom Name", "Hook")
Deck.makeColorRow(modHook, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modHook, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local cWorld = Deck.makePanel(rightCol, "World", 2)
local modPallet = Deck.makeModule(cWorld, "Pallet ESP", "None")
regOpt("Pallet ESP_Enabled", false)
Deck.makeSwitch(modPallet, "Highlight Silhouette", true)
Deck.makeColorRow(modPallet, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modPallet, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modPallet, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modPallet, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modPallet, "Hide Text", false)
Deck.makeSwitch(modPallet, "View Distance", false)
Deck.makeNameInput(modPallet, "Custom Name", "Pallet")
Deck.makeColorRow(modPallet, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modPallet, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modVault = Deck.makeModule(cWorld, "Vaults ESP", "None")
regOpt("Vaults ESP_Enabled", false)
Deck.makeSwitch(modVault, "Highlight Silhouette", true)
Deck.makeColorRow(modVault, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modVault, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modVault, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modVault, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modVault, "Hide Text", false)
Deck.makeSwitch(modVault, "View Distance", false)
Deck.makeNameInput(modVault, "Custom Name", "Vault")
Deck.makeColorRow(modVault, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modVault, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modTrap = Deck.makeModule(cWorld, "Bear Trap ESP", "None")
regOpt("Bear Trap ESP_Enabled", false)
Deck.makeSwitch(modTrap, "Highlight Silhouette", true)
Deck.makeColorRow(modTrap, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modTrap, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modTrap, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modTrap, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modTrap, "Hide Text", false)
Deck.makeSwitch(modTrap, "View Distance", false)
Deck.makeSwitch(modTrap, "View Armed State", true)
Deck.makeNameInput(modTrap, "Custom Name", "Bear Trap")
Deck.makeColorRow(modTrap, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modTrap, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
local modZombie = Deck.makeModule(cWorld, "Zombie ESP", "None")
regOpt("Zombie ESP_Enabled", false)
Deck.makeSwitch(modZombie, "Highlight Silhouette", true)
Deck.makeColorRow(modZombie, "Fill Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modZombie, "Fill Transparency", 0, 100, 50, false)
Deck.makeColorRow(modZombie, "Outline Color", Color3.fromRGB(255, 255, 255))
Deck.makeSlider(modZombie, "Outline Transparency", 0, 100, 0, false)
Deck.makeSwitch(modZombie, "Hide Text", false)
Deck.makeSwitch(modZombie, "View Distance", false)
Deck.makeNameInput(modZombie, "Custom Name", "Zombie")
Deck.makeColorRow(modZombie, "Text Color", Color3.fromRGB(255, 255, 255))
Deck.makeColorRow(modZombie, "Text Stroke Color", Color3.fromRGB(0, 0, 0))
end
local pageKiller = Crown.TabPages["Killer"]:FindFirstChild("Scroll")
if pageKiller then
local leftColK, rightColK = Deck.makeTwoCols(pageKiller)
local cKill = Deck.makePanel(leftColK, "Killer", 1)
local cEnvK = Deck.makePanel(rightColK, "Environment", 1)
local modEnv = Deck.makeModule(cEnvK, "Environment Overrides", "None")
regOpt("Environment Overrides_Enabled", false)
Deck.makeSwitch(modEnv, "Field of View", true, nil, "Environment Overrides_FOV_Enabled")
Deck.makeSlider(modEnv, "Field of View", 70, 120, 96, false)
Deck.makeSlider(modEnv, "Aspect Ratio", 0.2, 2.0, 1.0, true)
Deck.makeSwitch(modEnv, "Full Bright", false)
Deck.makeSwitch(modEnv, "No Fog", false)
Deck.makeSwitch(modEnv, "Infinite Zoom", false)
Deck.makeSwitch(modEnv, "No Depth of Field (DOF)", false)
Deck.makeSwitch(modEnv, "Camera Stiffness", false, nil, "Environment Overrides_Camera Stiffness_Enabled")
Deck.makeSlider(
modEnv,
"Camera Stiffness",
0.00,
1.00,
0.50,
true,
nil,
"Environment Overrides_Camera Stiffness_Value"
)
local modAbyss = Deck.makeModule(cKill, "Abysswalker", "None")
regOpt("Abysswalker_Enabled", false)
Deck.makeSwitch(modAbyss, "Auto Dodge", true)
Deck.makeSlider(modAbyss, "Dodge Radius", 10, 50, 28, false)
Deck.makeSwitch(modAbyss, "Visualize Radius", false)
Deck.makeColorRow(modAbyss, "Radius Color", Color3.fromRGB(150, 200, 255))
Deck.makeSwitch(modAbyss, "Abysswalker Trajectory", true)
Deck.makeColorRow(modAbyss, "Windup Color", Color3.fromRGB(255, 170, 0))
Deck.makeColorRow(modAbyss, "Lunge Color", Color3.fromRGB(255, 50, 50))
local modCure = Deck.makeModule(cKill, "The Cure", "None")
regOpt("The Cure_Enabled", false)
Deck.makeSwitch(modCure, "Bottle Trajectory", true)
Deck.makeSwitch(modCure, "Flask Silent Aim", false, nil, "The Cure_Flask Silent Aim")
Deck.makeSlider(modCure, "Flask Max Range", 40, 400, 220, false, nil, "The Cure_Flask Max Range")
Deck.makeSlider(modCure, "Flask Max Miss (stud)", 2, 20, 9, false, nil, "The Cure_Flask Max Miss (stud)")
Deck.makeSwitch(modCure, "Flask Predict Move", true, nil, "The Cure_Flask Predict Move")
Deck.makeSwitch(modCure, "Flask Debug Log", false, nil, "The Cure_Flask Debug Log")
Deck.makeColorRow(modCure, "Trajectory Color", Color3.fromRGB(80, 220, 120))
Deck.makeColorRow(modCure, "Impact Ring Color", Color3.fromRGB(255, 230, 80))
local modVeil = Deck.makeModule(cKill, "Veil", "None")
regOpt("Veil_Enabled", false)
Deck.makeSwitch(modVeil, "Spear Silent Aim", true)
Deck.makeSwitch(modVeil, "Veil 360 Aim", false, nil, "Veil_360 Aim")
Deck.makeSwitch(modVeil, "Long Range Mode", true, nil, "Veil_Long Range Mode")
regOpt("Veil_Wall Lob", "Fixed Speed")
Deck.makePicker(modVeil, "Wall Lob", { "Off", "Fixed Speed", "Adaptive Speed" }, "Fixed Speed", nil, "Veil_Wall Lob")
regOpt("Veil_Aim Part", "Auto")
Deck.makePicker(modVeil, "Aim Part", { "Auto", "Head", "Torso" }, "Auto", nil, "Veil_Aim Part")
Deck.makeSwitch(modVeil, "Spear Moon", false, nil, "Veil_Spear Moon")
Deck.makeSlider(modVeil, "Moon Min Distance", 40, 300, 80, false, nil, "Veil_Moon Min Distance")
Deck.makeSlider(modVeil, "Silent Aim FOV", 40, 300, 140, false)
regOpt("Veil_Target Priority", "Nearest")
Deck.makePicker(modVeil, "Target Priority", { "Nearest", "Crosshair", "Injured", "Healed", "Furthest" }, "Nearest", nil, "Veil_Target Priority")
Deck.makeSwitch(modVeil, "3D Spear Trajectory", true)
Deck.makeSwitch(modVeil, "Noclip Trajectory", true)
Deck.makeSlider(modVeil, "Spear Gravity % (0=Auto)", 0, 100, 0, false, nil, "Veil_Spear Gravity %")
Deck.makeSlider(modVeil, "Spear Speed (0=Auto)", 0, 300, 0, false, nil, "Veil_Spear Speed")
Deck.makeSlider(modVeil, "Lead Trim % (100=Auto)", 50, 150, 100, false, nil, "Veil_Lead Trim %")
Deck.makeColorRow(modVeil, "Trajectory Color", Color3.fromRGB(215, 225, 235))
Deck.makeColorRow(modVeil, "On-Target Color", Color3.fromRGB(0, 255, 0))
Deck.makeSwitch(modVeil, "Highlight Target", true, nil, "Veil_Highlight Target")
modVeil = Deck.makeModule(cKill, "Veil SFX", "None", nil, nil, nil, true)
regOpt("Veil SFX_Enabled", true)
Deck.makeSwitch(modVeil, "Spear FX", true, nil, "Veil_Comet FX")
Deck.makeSwitch(modVeil, "Held Spear Lightning", true, nil, "Veil_Held Lightning")
Deck.makeSwitch(modVeil, "Hit Lightning Strike", true, nil, "Veil_Hit Lightning")
Deck.makeSwitch(modVeil, "Hit Thunder Sound", true, nil, "Veil_Hit Sound")
Deck.makeInput(modVeil, "Hit Sound ID (empty = thunder)", "", nil, "Veil_Hit Sound ID")
Deck.makeButton(modVeil, "Test Hit Sound", function()
local test = ((getgenv and getgenv()) or _G).RickThunderTest
if test then test() end
end)
Deck.makeSwitch(modVeil, "Hook Death Lightning", true, nil, "Veil_Hook Death FX")
regOpt("Veil_FX Mode", "Plasma Comet")
Deck.makePicker(modVeil, "FX Mode", { "Plasma Comet", "Galaxy Vortex" }, "Plasma Comet", nil, "Veil_FX Mode")
regOpt("Veil_FX Thickness", "Thick")
Deck.makePicker(modVeil, "FX Thickness", { "Normal", "Thick", "Heavy", "Extreme" }, "Thick", nil, "Veil_FX Thickness")
local modKillFx = Deck.makeModule(cKill, "Kill Effect", "None", nil, nil, nil, true)
regOpt("Kill Effect_Enabled", true)
Deck.makeSwitch(modKillFx, "Aktifkan", false, nil, "Kill Effect_Hell Hands")
regOpt("Kill Effect_Style", "Hell Hands")
Deck.makePicker(modKillFx, "Style", { "Hell Hands", "Abyss Hands" }, "Hell Hands", nil, "Kill Effect_Style")
Deck.makeSlider(modKillFx, "Hands", 3, 9, 7, false, nil, "Kill Effect_Hands")
Deck.makeButton(modKillFx, "Test (diri sendiri)", function()
if Crown.TestKillEffect then pcall(Crown.TestKillEffect) end
end)
local modLunge = Deck.makeModule(cKill, "Infinite Lunge", "None")
regOpt("Infinite Lunge_Enabled", false)
Deck.makeSwitch(modLunge, "Infinite Lunge", false, nil, "Infinite Lunge_Infinite Lunge")
local modStun = Deck.makeModule(cKill, "Jason Anti Stun", "None")
regOpt("Jason Anti Stun_Enabled", false)
Deck.makeSwitch(modStun, "Jason Anti Stun", false, nil, "Jason Anti Stun_Jason Anti Stun")
Deck.makeSlider(modStun, "Stun Delay", 0, 2, 0, true, nil, "Jason Anti Stun_Stun Delay")
local modButcher = Deck.makeModule(cKill, "Butcher", "None")
regOpt("Butcher_Enabled", false)
regOpt("Butcher_Aim Type", "Camera")
Deck.makeSwitch(modButcher, "Chain Silent Aim", true, nil, "Butcher_Chain Silent Aim")
Deck.makePicker(modButcher, "Aim Type", { "Camera", "360°" }, "Camera", nil, "Butcher_Aim Type")
do
local okBC, errBC = pcall(function()
local G = (getgenv and getgenv()) or _G
local BPlayers = game:GetService("Players")
local BLP = BPlayers.LocalPlayer
local BWS = game:GetService("Workspace")
local BRS = game:GetService("ReplicatedStorage")
local BC = { chain = nil, stats = { throws = 0, aimed = 0, none = 0, errors = 0 } }
Crown.ButcherChain = BC
local BCFG = {
        AimPart = "HumanoidRootPart",
        AimYOffset = 0,
        KillerTeamPattern = "killer",
        SkipStates = { "Knocked", "IsHooked", "IsCarried", "IsDead" },
        FrontAngle = 90,
}
local function bcLog(...)
print("[CHAIN]", ...)
end
local function bcActive()
local s = Crown.Settings
if not s then return false end
return s["Butcher_Enabled"] == true and s["Butcher_Chain Silent Aim"] ~= false
end
local function bcMode()
local v = Crown.Settings and Crown.Settings["Butcher_Aim Type"]
if string.find(tostring(v), "360", 1, true) then return "360" end
return "camera"
end
local function bcRoot()
local ch = BLP.Character
return ch and ch:FindFirstChild("HumanoidRootPart")
end
local function bcIsKillerPlr(player)
local team = player.Team
if not team then return false end
return string.find(string.lower(team.Name), BCFG.KillerTeamPattern, 1, true) ~= nil
end
local function bcBadState(player, character)
for _, attribute in ipairs(BCFG.SkipStates) do
if character:GetAttribute(attribute) or player:GetAttribute(attribute) then
return true
end
end
return false
end
local function bcPickTarget(origin, referenceDirection, mode)
if typeof(origin) ~= "Vector3" or typeof(referenceDirection) ~= "Vector3"
or referenceDirection.Magnitude < 0.01 then
return nil
end
referenceDirection = referenceDirection.Unit
local best = nil
for _, player in ipairs(BPlayers:GetPlayers()) do
if player ~= BLP and not bcIsKillerPlr(player) then
local character = player.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local part = character and character:FindFirstChild(BCFG.AimPart)
if part and humanoid and humanoid.Health > 0 and not bcBadState(player, character) then
local position = part.Position + Vector3.new(0, BCFG.AimYOffset, 0)
local difference = position - origin
local distance = difference.Magnitude
if distance > 0.01 then
local direction = difference.Unit
local dot = math.clamp(direction:Dot(referenceDirection), -1, 1)
local angle = math.deg(math.acos(dot))
local eligible = (mode == "360") or (angle <= BCFG.FrontAngle)
if eligible then
local score = (mode == "360") and distance or angle
if not best or score < best.score then
best = { player = player, dir = direction, dist = distance, angle = angle, score = score, name = player.Name }
end
end
end
end
end
end
return best
end
local function bcResolveOrigin(info)
if type(info) == "table" and typeof(info.Origin) == "Vector3" then
return info.Origin, false
end
local root = bcRoot()
if root then return root.Position, true end
return nil, true
end
local function bcRewrite(args)
local reference = args[1]
if typeof(reference) ~= "Vector3" or reference.Magnitude < 0.01 then return end
BC.stats.throws = BC.stats.throws + 1
local origin, originApprox = bcResolveOrigin(args[3])
if not origin then return end
local mode = bcMode()
local target = bcPickTarget(origin, reference.Unit, mode)
if not target then
BC.stats.none = BC.stats.none + 1
bcLog(string.format("throw #%d | mode=%s | tidak ada target", BC.stats.throws, mode))
return
end
args[1] = target.dir
BC.stats.aimed = BC.stats.aimed + 1
bcLog(string.format("throw #%d | mode=%s | aim -> %s | dist=%.1f | koreksi=%.1f deg | origin=%s",
BC.stats.throws, mode, target.name, target.dist, target.angle, originApprox and "root-fallback" or "remote"))
end
task.spawn(function()
local ok, r = pcall(function()
local remotes = BRS:WaitForChild("Remotes", 15)
local killers = remotes and remotes:WaitForChild("Killers", 15)
local butcher = killers and killers:WaitForChild("Butcher", 15)
return butcher and butcher:WaitForChild("ChainThrow", 15)
end)
if ok and r then
BC.chain = r
else
bcLog("ChainThrow remote TIDAK ketemu - Butcher Silent Aim idle")
end
end)
G.RICK_BUTCHER_REWRITE = {
chain = function() return BC.chain end,
fn = function(args)
if bcActive() then bcRewrite(args) end
end,
}
if not G.RICK_BUTCHER_HOOKED then
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
local nc = (type(newcclosure) == "function" and newcclosure) or function(f) return f end
local old
local okHook = pcall(function()
old = hookmetamethod(game, "__namecall", nc(function(self, ...)
local rw = G.RICK_BUTCHER_REWRITE
if rw and rw.chain() and self == rw.chain() and getnamecallmethod() == "FireServer" then
local args = table.pack(...)
local ok2 = pcall(rw.fn, args)
if not ok2 then
BC.stats.errors = BC.stats.errors + 1
args = table.pack(...)
end
if type(setnamecallmethod) == "function" then
setnamecallmethod("FireServer")
end
return old(self, table.unpack(args, 1, args.n))
end
return old(self, ...)
end))
end)
if okHook and old then
G.RICK_BUTCHER_HOOKED = true
else
bcLog("hook gagal - Butcher Silent Aim mati")
end
else
bcLog("hookmetamethod/getnamecallmethod tidak ada - Butcher Silent Aim mati")
end
end
end)
if not okBC then
warn("[RICK v56] Butcher Chain Silent Aim gagal dipasang: " .. tostring(errBC))
end
end
local modCam = Deck.makeModule(cKill, "Killer Third-Person", "None", function(state)
if Crown.ToggleKillerThirdPerson then
Crown.ToggleKillerThirdPerson(state)
end
end)
regOpt("Killer Third-Person_Enabled", false)
Deck.makeSlider(modCam, "Camera Distance", 5, 25, 12, false, function(val)
if Crown.SetKillerCamDistance then
Crown.SetKillerCamDistance(val)
end
end, "Killer Third-Person_Camera Distance")
Deck.makeSwitch(modCam, "Auto Detect Killer", true, nil, "Killer Third-Person_Auto Detect Killer")
Deck.makeSwitch(modCam, "Always Third-Person", false, nil, "Killer Third-Person_Always Third-Person")
Deck.makeSwitch(modCam, "Make Killer Visible", true, nil, "Killer Third-Person_Make Killer Visible")
do
local modAntiBlind = Deck.makeModule(cKill, "Anti Blind", "None", function(state)
if Crown.ToggleAntiBlind then
Crown.ToggleAntiBlind(state)
end
end)
regOpt("Anti Blind_Enabled", false)
Deck.makeSwitch(modAntiBlind, "Killer Only", true, nil, "Anti Blind_Killer Only")
Deck.makeSwitch(modAntiBlind, "Clean Blind Screen", true, nil, "Anti Blind_Clean Blind Screen")
end
local modBreak = Deck.makeModule(cKill, "Break Pallet/Generator Speed", "None", function(state)
if Crown.ToggleBreakSpeed then
Crown.ToggleBreakSpeed(state)
end
end)
regOpt("Break Pallet/Generator Speed_Enabled", false)
Deck.makeSlider(modBreak, "Speed Multiplier", 1.00, 10.00, 2.50, true, function(val)
if Crown.SetBreakSpeedMultiplier then
Crown.SetBreakSpeedMultiplier(val)
end
end, "Break Pallet/Generator Speed_Speed Multiplier")
Deck.makeSwitch(modBreak, "Break Pallets", true, nil, "Break Pallet/Generator Speed_Break Pallets")
Deck.makeSwitch(modBreak, "Damage Generators", true, nil, "Break Pallet/Generator Speed_Damage Generators")
Deck.makeSwitch(modBreak, "Fast Endlag Recovery", true, nil, "Break Pallet/Generator Speed_Fast Endlag Recovery")
Deck.makeSwitch(
modBreak,
"Unblock Generator Kick",
true,
nil,
"Break Pallet/Generator Speed_Unblock Generator Kick"
)
local modArms = Deck.makeModule(cKill, "Killer Arm Visuals", "None", function(state)
if Crown.ToggleKillerArmVisuals then
Crown.ToggleKillerArmVisuals(state)
end
end)
regOpt("Killer Arm Visuals_Enabled", false)
Deck.makeSwitch(modArms, "Arm Stretch", false, nil, "Killer Arm Visuals_Arm Stretch")
Deck.makeSlider(modArms, "Arm Length", 0.5, 3.0, 1.0, true, nil, "Killer Arm Visuals_Arm Length")
Deck.makeSlider(modArms, "Arm Thickness", 0.2, 2.0, 1.0, true, nil, "Killer Arm Visuals_Arm Thickness")
Deck.makeSwitch(modArms, "Material Chams", false, nil, "Killer Arm Visuals_Material Chams")
Deck.makeChoices(modArms, { "ForceField", "Glass", "Neon" }, 1, nil, "Killer Arm Visuals_Chams Material")
Deck.makeSlider(modArms, "Chams Transparency", 0, 100, 75, false, nil, "Killer Arm Visuals_Chams Transparency")
Deck.makeColorRow(modArms, "Chams Color", Color3.fromRGB(255, 255, 255), nil, "Killer Arm Visuals_Chams Color")
Deck.makeSwitch(modArms, "Affect Weapon", false, nil, "Killer Arm Visuals_Affect Weapon")
local modStalker = Deck.makeModule(cKill, "Stalker", "None")
regOpt("Stalker_Enabled", false)
Deck.makeSwitch(modStalker, "Auto Stalk", false, nil, "Auto Stalk_Enabled")
Deck.makeSlider(modStalker, "Stalk Range", 50, 400, 150, false, nil, "Auto Stalk_Stalk Range")
local modNoSlow = Deck.makeModule(cKill, "No Slowdown Killer", "None", nil, nil, nil, nil, true)
regOpt("No Slowdown Killer_Enabled", false)
end
local pageCombat = Crown.TabPages["Combat"]:FindFirstChild("Scroll")
if pageCombat then
local leftCol, rightCol = Deck.makeTwoCols(pageCombat)
local cSurvivors = Deck.makePanel(leftCol, "Survivors", 1)
local modSkill = Deck.makeModule(cSurvivors, "Auto Skill Check", "None")
regOpt("Auto Skill Check_Enabled", false)
Deck.makeChoices(modSkill, { "Perfect", "Normal", "Custom" }, 1)
Deck.makeSlider(
modSkill,
"Custom Perfect Chance %",
0,
100,
24,
false,
nil,
"Auto Skill Check_Custom Perfect Chance %"
)
Deck.makeSwitch(modSkill, "During King's Scourge", true, nil, "Auto Skill Check_During Kings Scourge")
Deck.makeChoices(
modSkill,
{ "Match Main", "Perfect", "Normal", "Custom" },
2,
nil,
"Auto Skill Check_Scourge Mode"
)
Deck.makeSlider(
modSkill,
"Scourge Perfect Chance %",
0,
100,
50,
false,
nil,
"Auto Skill Check_Scourge Perfect Chance %"
)
Deck.makeSwitch(modSkill, "Hide Skill UI", false, nil, "Auto Skill Check_Hide Skill UI")
Deck.makeSwitch(modSkill, "Direct Perfect", false, nil, "Auto Skill Check_Instant")
regOpt("Auto Skill Check_Needle Speed", "Very Fast")
Deck.makePicker(modSkill, "Needle Speed", { "Normal", "Fast", "Very Fast", "Max" }, "Very Fast", nil, "Auto Skill Check_Needle Speed")
-- Slider Skill Check Speed disembunyikan: kecepatan otomatis 0.50 (fungsi atribut skillcheckspeed tetap jalan)
Crown.SC_FORCED_SPEED = 0.50
regOpt("Auto Skill Check_Skill Check Speed", 0.50)
Crown.Settings["Auto Skill Check_Skill Check Speed"] = 0.50
local modParry = Deck.makeModule(cSurvivors, "Auto Parry", "None")
regOpt("Auto Parry_Enabled", false)
regOpt("Auto Parry_Face Directional Check", true)
regOpt("Auto Parry_Directional Angle", 110)
Deck.makeSlider(modParry, "Parry Radius", 5, 12, 12, false, function(v)
pcall(function()
if Crown.HR7SyncRadius then
Crown.HR7SyncRadius(v)
end
local pe = Crown.ParryEngine
if pe and pe.SetRange then
pe.SetRange(v)
end
end)
end)
Deck.makeSlider(modParry, "Cone Angle", 60, 180, 110, false, nil, "Auto Parry_Directional Angle")
Deck.makeSwitch(modParry, "View Radius In-Range", true)
Deck.makeButton(modParry, "Parry Doctor (print ke konsol)", function()
if Crown.ParryDoctor then
pcall(Crown.ParryDoctor)
end
end)
Deck.makeColorRow(modParry, "Radius Color", Color3.fromRGB(0, 255, 255))
-- 8 toggle Auto Parry disembunyikan dari UI; fungsinya tetap ON (hanya jika FeatureOK mengizinkan)
for _, apName in ipairs({
	"Anti Fake Hit",
	"Skill Track",
	"Detect All Animations",
	"Contact Trigger (Close Range)",
	"Super Sensor Fusion",
	"Wall Check 2.0",
	"Parry Kilat 3.0",
}) do
	local apKey = "Auto Parry_" .. apName
	regOpt(apKey, true)
	if Crown.FeatureOK(apKey) then
		Crown.Settings[apKey] = true
	end
end
Deck.makeSlider(modParry, "Normal Attack Reach", 4, 10, 6.5, true, nil, "Auto Parry_Normal Reach")
local modMSA = Deck.makeModule(cSurvivors, "Silent Aim", "None")
regOpt("Silent Aim_Enabled", false)
regOpt("Silent Aim_Aim Target", "Killer")
Deck.makePicker(modMSA, "Aim Target", { "Killer", "Survivor", "Both" }, "Killer", nil, "Silent Aim_Aim Target")
Deck.makeSwitch(modMSA, "Twist of Fate Silent Aim", true, nil, "Silent Aim_TOF Silent Aim")
Deck.makeSwitch(modMSA, "TOF 360 Aim", false, nil, "Silent Aim_TOF 360")
Deck.makeSlider(modMSA, "TOF FOV", 10, 360, 120, false, nil, "Silent Aim_TOF FOV")
Deck.makeSwitch(modMSA, "TOF Trust Validator", true, nil, "Silent Aim_TOF Trust Validator")
Deck.makeSlider(modMSA, "Aim Spread (stud)", 0, 1.0, 0.35, true, nil, "Silent Aim_Aim Spread")
Deck.makeSlider(modMSA, "Hit Chance %", 10, 100, 100, false, nil, "Silent Aim_Hit Chance %")
Deck.makeChoices(modMSA, { "Nearest", "Injured", "Healed", "Furthest", "FurthestInjured" }, 1, nil, "Silent Aim_Spear Target Priority")
Deck.makeSwitch(modMSA, "TOF Predict Move", true, nil, "Silent Aim_TOF Predict")
Deck.makeSwitch(modMSA, "TOF Wall Check", true, nil, "Silent Aim_TOF Wall Check")
Deck.makeSwitch(modMSA, "Show Aim Laser", false, nil, "Silent Aim_Show Laser")
Deck.makeSwitch(modMSA, "Show FOV Circle", true, nil, "Silent Aim_Show FOV Circle")
Deck.makeSwitch(modMSA, "TOF Lightning Visual", true, nil, "TOF_Lightning")
Deck.makeSwitch(modMSA, "Twist of Fate Instant Charge", false, function(state)
if Crown.ToggleTwistOfFateInstantCharge then
Crown.ToggleTwistOfFateInstantCharge(state)
end
end, "Twist of Fate Instant Charge_Enabled")
Deck.makeSwitch(modMSA, "Enforce Stage 3", true, nil, "Twist of Fate Instant Charge_Enforce Stage 3")
local modSpeed = Deck.makeModule(cSurvivors, "Speed Boost", "None", function(state)
if Crown.ToggleSpeedBoost then
Crown.ToggleSpeedBoost(state)
end
end)
regOpt("Speed Boost_Enabled", false)
Deck.makeChoices(modSpeed, { "Legit", "Agresif" }, 1, nil, "Speed Boost_Mode")
Deck.makeSlider(modSpeed, "Speed Boost %", 0, 5, 5, false, nil, "Speed Boost_Speed Multiplier", {
step = 1,
snapStep = 1,
fmt = function(v)
return tostring(math.floor(v + 0.5)) .. "%"
end,
parse = function(txt)
local n = tonumber((tostring(txt):gsub("%%", "")))
if n == nil then
return nil
end
return math.floor(n + 0.5)
end,
})
regOpt("Speed Boost_PctFmt", true)
-- batas 5%: nilai lama dari config yang lebih besar ikut dipotong
if (tonumber(Crown.Settings["Speed Boost_Speed Multiplier"]) or 0) > 5 then
Crown.Settings["Speed Boost_Speed Multiplier"] = 5
end
local modMoonwalk = Deck.makeModule(cSurvivors, "Moonwalk", "None", function(state)
if Crown.ToggleMoonwalk then
Crown.ToggleMoonwalk(state)
end
end)
regOpt("Moonwalk_Enabled", false)
Deck.makeChoices(
modMoonwalk,
{ "Opposite Move", "Camera Back", "Camera Look" },
1,
nil,
"Moonwalk_Direction Mode"
)
Deck.makeSlider(modMoonwalk, "Angle Offset", -180, 180, 0, false, nil, "Moonwalk_Angle Offset")
Deck.makeSlider(modMoonwalk, "Turn Smoothness", 0.0, 1.0, 0.30, true, nil, "Moonwalk_Turn Smoothness")
Deck.makeSwitch(modMoonwalk, "Legit A/D Sway", true, nil, "Moonwalk_Legit A/D Sway")
Deck.makeSlider(modMoonwalk, "A/D Sway Angle", 0, 70, 44, false, nil, "Moonwalk_A/D Sway Angle")
Deck.makeSlider(modMoonwalk, "A/D Sway Speed", 1.0, 10.0, 3.9, true, nil, "Moonwalk_A/D Sway Speed")
Deck.makeSlider(modMoonwalk, "A/D Path Weave", 0, 28, 12, false, nil, "Moonwalk_A/D Path Weave")
Deck.makeSwitch(modMoonwalk, "Movement-Based", true, nil, "Moonwalk_Movement-Based")
Deck.makeSwitch(modMoonwalk, "Only While Sprinting", false, nil, "Moonwalk_Only While Sprinting")
Deck.makeSwitch(modMoonwalk, "Disable Near Vaults", true, nil, "Moonwalk_Disable Near Vaults")
Deck.makeSlider(modMoonwalk, "Vault Disable Radius", 4, 25, 12, false, nil, "Moonwalk_Vault Disable Radius")
Deck.makeSwitch(modMoonwalk, "Disable Near Pallets", false, nil, "Moonwalk_Disable Near Pallets")
Deck.makeSwitch(modMoonwalk, "Lock Head Look", false, nil, "Moonwalk_Lock Head Look")
Deck.makeSwitch(modMoonwalk, "Work As Killer", false, nil, "Moonwalk_Work As Killer")
local modFlowstate = Deck.makeModule(cSurvivors, "Flowstate", "None", function(state)
if Crown.ToggleFlowstate then
Crown.ToggleFlowstate(state)
end
end)
regOpt("Flowstate_Enabled", false)
Deck.makeSlider(modFlowstate, "Cooldown (s)", 1, 60, 15, false, nil, "Flowstate_Cooldown")
Deck.makeSwitch(modFlowstate, "Cooldown Overlay", true, nil, "Flowstate_Cooldown Overlay")
Deck.makeChoices(modFlowstate, { "Bar", "Keybinds" }, 1, nil, "Flowstate_Overlay Type")
local modVault = Deck.makeModule(cSurvivors, "Vault Settings", "None", function(state)
if Crown.ToggleVaultSettings then
Crown.ToggleVaultSettings(state)
end
end)
regOpt("Vault Settings_Enabled", false)
Deck.makeSwitch(modVault, "Fast Vault", false, nil, nil, "None")
Deck.makeSwitch(modVault, "Always Vault", false, nil, nil, "None")
Deck.makeSwitch(modVault, "Never Block", false, nil, nil, "None")
Deck.makeSlider(modVault, "Vault Speed", 1.0, 2.5, 1.0, true)
Deck.makeSlider(modVault, "Vault Endlag (s)", 0.0, 0.25, 0.0, true)
local modDisarm = Deck.makeModule(cSurvivors, "Auto Disarm Trap", "None")
regOpt("Auto Disarm Trap_Enabled", false)
Deck.makeSwitch(modDisarm, "Auto Disarm Trap", false, nil, "Auto Disarm Trap_Auto Disarm Trap")
Deck.makeSlider(modDisarm, "Disarm Range", 1, 5, 5, false, nil, "Auto Disarm Trap_Disarm Range")
Deck.makeSwitch(modDisarm, "Disarm Timer Overlay", true, nil, "Auto Disarm Trap_Timer Overlay")
Deck.makeSlider(modDisarm, "Disarm Hold (s)", 0.2, 8, 1.5, true, nil, "Auto Disarm Trap_Disarm Hold")
regOpt("Auto Disarm Trap_Fallback Signature", "Off")
-- UI "Fallback Signature" disembunyikan; opsi tetap terdaftar (regOpt di atas) dan fungsinya tidak berubah
Deck.makeButton(modDisarm, "Learn Disarm (disarm 1 trap yourself)", function()
if Crown.AutoDisarmLearn then
Crown.AutoDisarmLearn()
end
end)
Deck.makeButton(modDisarm, "Forget Learned Disarm", function()
if Crown.AutoDisarmForget then
Crown.AutoDisarmForget()
end
end)
local modHeal = Deck.makeModule(cSurvivors, "Heal", "None")
regOpt("Heal_Enabled", false)
Deck.makeSwitch(modHeal, "Heal Aura Team", false, nil, "Heal_Aura Team")
local modPalletDrop = Deck.makeModule(cSurvivors, "Auto Drop Pallet", "None")
regOpt("Auto Drop Pallet_Enabled", false)
Deck.makeSwitch(modPalletDrop, "Auto Drop", false, nil, "Auto Drop Pallet_Auto Drop")
Deck.makeSlider(modPalletDrop, "Killer Distance", 4, 20, 9, false, nil, "Auto Drop Pallet_Killer Distance")
local modFlashAim = Deck.makeModule(cSurvivors, "Flashlight Aimbot", "None", function(state)
if Crown.SetFlashAim then
Crown.SetFlashAim(state)
end
end)
regOpt("Flashlight Aimbot_Enabled", false)
Deck.makeSwitch(modFlashAim, "Flashlight Trigger (Auto Lock)", true, nil, "Flashlight Aimbot_Flashlight Trigger")
Deck.makeSwitch(modFlashAim, "Prediction", true, nil, "Flashlight Aimbot_Prediction")
Deck.makeSlider(modFlashAim, "Track Speed", 3, 10, 6, false, nil, "Flashlight Aimbot_Track Speed")
Deck.makeSlider(modFlashAim, "Prediction Strength", 0.5, 1.5, 1.0, true, nil, "Flashlight Aimbot_Prediction Strength")
Deck.makeSlider(modFlashAim, "Aim Height Offset", 0, 3, 1.0, true, nil, "Flashlight Aimbot_Aim Height")
Deck.makeSlider(modFlashAim, "Lock Range", 100, 1000, 500, false, nil, "Flashlight Aimbot_Range")
local modShield = Deck.makeModule(cSurvivors, "Riot Shield", "None")
regOpt("Riot Shield_Enabled", false)
Deck.makeSwitch(modShield, "Enhanced Steering", true)
regOpt("Riot Shield_Steer Mode", "Follow Killer")
Deck.makePicker(modShield, "Steer Mode", { "Manual", "Follow Killer", "Flee Killer" }, "Follow Killer", nil, "Riot Shield_Steer Mode")
Deck.makeSwitch(modShield, "Smart Path", true)
regOpt("Riot Shield_Toggle Key", "None")
Deck.makePicker(modShield, "Toggle Key", { "None", "V", "B", "X", "Z", "G", "H" }, "None", nil, "Riot Shield_Toggle Key")
Deck.makeSlider(modShield, "Rush Speed Multiplier", 1.00, 2.50, 1.35, true)
end
local pageMisc = Crown.TabPages["Misc"]:FindFirstChild("Scroll")
if pageMisc then
local leftCol, rightCol = Deck.makeTwoCols(pageMisc)
local cCustomizer = Deck.makePanel(leftCol, "Player Customizer", 1)
local modCust = Deck.makeModule(cCustomizer, "Player Customizer", "None")
regOpt("Player Customizer_Enabled", false)
Deck.makeChoices(modCust, { "SmoothPlastic", "Neon", "ForceField", "Glass" }, 1)
Deck.makeSlider(modCust, "Body Transparency", 0, 100, 0, false)
Deck.makeColorRow(modCust, "Body Color Tint", Color3.fromRGB(255, 255, 255))
Deck.makeSwitch(modCust, "Rainbow", false)
Deck.makeSlider(modCust, "Rainbow Speed", 1, 20, 5, false)
Deck.makeSwitch(modCust, "Apply To Accessories", true)
local cNameSpoofer = Deck.makePanel(leftCol, "Player Identity & Name Spoof", 2)
local modSpoof = Deck.makeModule(cNameSpoofer, "Spoof Names", "None", function(state)
if Crown.ToggleNameSpoofer then
Crown.ToggleNameSpoofer(state)
end
end)
regOpt("Spoof Names_Enabled", false)
Deck.makeNameInput(modSpoof, "Spoofed Name", "CrownUser", function(text)
if Crown.SetNameSpooferTarget then
Crown.SetNameSpooferTarget(text)
end
end, "Spoof Names_Spoofed Name")
Deck.makeSwitch(modSpoof, "Overhead Nametags", true, nil, "Spoof Names_Overhead Nametags")
Deck.makeSwitch(modSpoof, "PlayerGui & In-Game HUD", true, nil, "Spoof Names_PlayerGui & In-Game HUD")
Deck.makeSwitch(modSpoof, "CoreGui Leaderboard", true, nil, "Spoof Names_CoreGui Leaderboard")
Deck.makeButton(modSpoof, "Apply / Refresh Names", function()
if Crown.ApplyNameSpooferImmediate then
Crown.ApplyNameSpooferImmediate()
toastMsg("Name Spoofer", "Spoofed identity active across all game labels.", "success", 2.0)
end
end)
Deck.makeButton(modSpoof, "Reset To Real Names", function()
if Crown.ResetNameSpooferImmediate then
Crown.ResetNameSpooferImmediate()
toastMsg("Name Spoofer", "Restored authentic character identity.", "info", 2.0)
end
end)
local cMenuSettings = Deck.makePanel(rightCol, "Menu Settings", 2)
local modPerf = Deck.makeModule(cMenuSettings, "Performance Mode & Max FPS Cap", "None")
regOpt("Performance Mode & Max FPS Cap_Enabled", false)
Deck.makeSlider(modPerf, "Max FPS Cap", 30, 240, 144, false)
Deck.makeSwitch(modPerf, "Performance Mode (Low Graphics)", false)
Deck.makeSwitch(modPerf, "Smooth Plastic Textures", false)
Deck.makeSwitch(modPerf, "Disable Shadows & CastShadow", false)
Deck.makeSwitch(modPerf, "Disable Particles & Emitters", false)
Deck.makeSwitch(modPerf, "No Render ClientFX (Hard Perf)", false)
Deck.makeSwitch(modPerf, "Low Water Detail", false)
do
local mobDefaultOn = (Crown.Settings["Mobile Keybinds_Enabled"] == true)
local modMobBinds = Deck.makeModule(cMenuSettings, "Mobile Keybinds", "None", function(state)
if Crown.RebuildBindWidgets then
Crown.RebuildBindWidgets()
end
end, nil, nil, mobDefaultOn)
regOpt("Mobile Keybinds_Enabled", isMobile)
Deck.makeSwitch(modMobBinds, "Auto-Show Bound Keys", true, function()
if Crown.RebuildBindWidgets then
Crown.RebuildBindWidgets()
end
end, "Mobile Keybinds_AutoShow")
Deck.makeSwitch(modMobBinds, "Tap Bind Button to Pin", isMobile, function()
if Crown.RefreshBindButtons then
Crown.RefreshBindButtons()
end
end, "Mobile Keybinds_TapToPin")
Deck.makeSwitch(modMobBinds, "Lock Button Positions", false, nil, "Mobile Keybinds_LockPositions")
Deck.makeSlider(modMobBinds, "Button Size", 34, 72, 46, false, function()
if Crown.RebuildBindWidgets then
Crown.RebuildBindWidgets()
end
end, "Mobile Keybinds_ButtonSize")
Deck.makeSlider(modMobBinds, "Button Transparency", 0, 80, 15, false, function()
if Crown.SyncBindStates then
Crown.SyncBindStates()
end
end, "Mobile Keybinds_ButtonTransparency")
Deck.makeButton(modMobBinds, "Reset Mobile Positions", function()
if Crown.ResetBindPositions then
Crown.ResetBindPositions()
end
end)
local cTeleport = Deck.makePanel(rightCol, "Teleport", 3)
local modTp = Deck.makeModule(cTeleport, "Teleport Map", "None", function(state)
if state and Crown.TeleportScan then
pcall(Crown.TeleportScan)
end
end)
regOpt("Teleport Map_Enabled", false)
Deck.makeSwitch(modTp, "Fast Teleport (No Tween)", true, nil, "Teleport_Fast No Tween")
Deck.makeButton(modTp, "TELEPORT TO GENERATOR", function()
if Crown.TeleportCycle then
pcall(Crown.TeleportCycle, "Generators")
end
end)
Deck.makeButton(modTp, "TELEPORT TO HOOK", function()
if Crown.TeleportCycle then
pcall(Crown.TeleportCycle, "Hooks")
end
end)
Deck.makeButton(modTp, "TELEPORT TO GATE", function()
if Crown.TeleportCycle then
pcall(Crown.TeleportCycle, "Gates")
end
end)
Deck.makeButton(modTp, "TELEPORT TO PALLET", function()
if Crown.TeleportCycle then
pcall(Crown.TeleportCycle, "Pallets")
end
end)
Deck.makeButton(modTp, "TELEPORT TO WINDOW", function()
if Crown.TeleportCycle then
pcall(Crown.TeleportCycle, "Windows")
end
end)
local modTpPlayer = Deck.makeModule(cTeleport, "Teleport Player", "None")
regOpt("Teleport Player_Enabled", false)
Deck.makeButton(modTpPlayer, "TELEPORT TO PLAYER (Cycle)", function()
if Crown.TeleportPlayerCycle then
pcall(Crown.TeleportPlayerCycle)
end
end)
local cUtility42 = Deck.makePanel(leftCol, "Utility & Server", 3)
local modUtil42 = Deck.makeModule(cUtility42, "Utility & Server", "None")
regOpt("Utility & Server_Enabled", false)
Deck.makeSwitch(modUtil42, "Anti AFK (Anti Idle)", true, nil, "Utility & Server_Anti AFK")
Deck.makeSwitch(modUtil42, "Kick Guard (Blokir Kick Client)", false, function(v)
if Crown.ApplyKickGuard42 then
pcall(Crown.ApplyKickGuard42, v)
end
end, "Utility & Server_Kick Guard")
Deck.makeSwitch(modUtil42, "Time of Day Custom", false, nil, "Utility & Server_Time of Day Custom")
Deck.makeSlider(modUtil42, "Time of Day (Jam)", 0, 24, 14, true, nil, "Utility & Server_Time of Day")
Deck.makeButton(modUtil42, "REJOIN SERVER", function()
if Crown.RejoinServer42 then
pcall(Crown.RejoinServer42)
end
end)
Deck.makeButton(modUtil42, "CLEAR ALL ESP", function()
if Crown.ClearAllEsp42 then
pcall(Crown.ClearAllEsp42)
end
end)
end
do
local notifUiReady = false
local dragBox = nil
local dragBoxStroke = nil
local dragBoxBar = nil
local dragBoxTitle = nil
local dragBoxSub = nil
local dragBoxClose = nil
local isDraggingNotifBox = false
regOpt("Notifications_CustomAnchor", false, function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end)
local function syncDragBox()
if not dragBox or not dragBox.Parent or isDraggingNotifBox then
return
end
local w, anchor, pos, _, _, _, vp = Crown.ComputeNotifLayoutMetrics()
local left = (pos.X.Scale * vp.X) + pos.X.Offset - (anchor.X * w)
local top = (pos.Y.Scale * vp.Y) + pos.Y.Offset - (anchor.Y == 1 and 46 or 0)
left = math.clamp(math.floor(left + 0.5), 6, math.max(6, vp.X - w - 6))
top = math.clamp(math.floor(top + 0.5), 6, math.max(6, vp.Y - 46 - 6))
dragBox.Size = UDim2.new(0, w, 0, 46)
dragBox.Position = UDim2.new(0, left, 0, top)
end
if Crown.SetNotifDragPreviewSync then
Crown.SetNotifDragPreviewSync(syncDragBox)
end
local function makeDragBox()
if dragBox and dragBox.Parent then
return dragBox
end
dragBox = Instance.new("Frame")
dragBox.Name = "CrownNotifDragBox"
dragBox.AnchorPoint = Vector2.new(0, 0)
dragBox.Size = UDim2.new(0, 284, 0, 46)
dragBox.BackgroundColor3 = Palette.WindowBg:Lerp(Palette.ModuleBg, 0.55)
dragBox.BackgroundTransparency = 0.08
dragBox.BorderSizePixel = 0
dragBox.Active = true
dragBox.Visible = false
dragBox.ZIndex = 199
dragBox.Parent = ScreenGui
local dbCorner = Instance.new("UICorner", dragBox)
dbCorner.CornerRadius = UDim.new(0, 7)
dragBoxStroke = Instance.new("UIStroke", dragBox)
dragBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
dragBoxStroke.Color = Palette.Border:Lerp(Palette.Accent, 0.55)
dragBoxStroke.Thickness = 1
dragBoxBar = Instance.new("Frame", dragBox)
dragBoxBar.AnchorPoint = Vector2.new(0, 0.5)
dragBoxBar.Size = UDim2.new(0, 3, 1, -18)
dragBoxBar.Position = UDim2.new(0, 9, 0.5, 0)
dragBoxBar.BackgroundColor3 = Palette.Accent
dragBoxBar.BorderSizePixel = 0
dragBoxBar.ZIndex = 200
local dbbCorner = Instance.new("UICorner", dragBoxBar)
dbbCorner.CornerRadius = UDim.new(1, 0)
dragBoxTitle = Instance.new("TextLabel", dragBox)
dragBoxTitle.Size = UDim2.new(1, -44, 0, 14)
dragBoxTitle.Position = UDim2.new(0, 20, 0, 8)
dragBoxTitle.BackgroundTransparency = 1
dragBoxTitle.Font = Enum.Font.GothamBold
dragBoxTitle.Text = "Notification Placement"
dragBoxTitle.TextColor3 = Palette.TextActive
dragBoxTitle.TextSize = 11
dragBoxTitle.TextXAlignment = Enum.TextXAlignment.Left
dragBoxTitle.ZIndex = 200
dragBoxSub = Instance.new("TextLabel", dragBox)
dragBoxSub.Size = UDim2.new(1, -44, 0, 12)
dragBoxSub.Position = UDim2.new(0, 20, 0, 25)
dragBoxSub.BackgroundTransparency = 1
dragBoxSub.Font = Enum.Font.GothamMedium
dragBoxSub.Text = "Drag anywhere • Release to snap"
dragBoxSub.TextColor3 = Palette.TextDim
dragBoxSub.TextSize = 9
dragBoxSub.TextXAlignment = Enum.TextXAlignment.Left
dragBoxSub.ZIndex = 200
dragBoxClose = Instance.new("TextButton", dragBox)
dragBoxClose.AnchorPoint = Vector2.new(1, 0)
dragBoxClose.Size = UDim2.new(0, 18, 0, 18)
dragBoxClose.Position = UDim2.new(1, -6, 0, 5)
dragBoxClose.BackgroundTransparency = 1
dragBoxClose.Font = Enum.Font.GothamMedium
dragBoxClose.Text = "×"
dragBoxClose.TextColor3 = Palette.TextMuted
dragBoxClose.TextSize = 13
dragBoxClose.ZIndex = 202
hookSkin(function()
if not dragBox or not dragBox.Parent then
return
end
dragBox.BackgroundColor3 = Palette.WindowBg:Lerp(Palette.ModuleBg, 0.55)
if dragBoxStroke then
dragBoxStroke.Color = Palette.Border:Lerp(Palette.Accent, 0.55)
end
if dragBoxBar then
dragBoxBar.BackgroundColor3 = Palette.Accent
end
if dragBoxTitle then
dragBoxTitle.TextColor3 = Palette.TextActive
end
if dragBoxSub then
dragBoxSub.TextColor3 = Palette.TextDim
end
if dragBoxClose then
dragBoxClose.TextColor3 = Palette.TextMuted
end
end)
dragBoxClose.MouseButton1Click:Connect(function()
setOpt("Notifications_DragPreview", false)
if Crown.Setters["Notifications_DragPreview"] then
pcall(Crown.Setters["Notifications_DragPreview"], false)
elseif Crown.SetNotificationDragPreview then
Crown.SetNotificationDragPreview(false)
end
end)
local activeInput = nil
local startMouse = nil
local startLeft, startTop = 0, 0
local hasDragged = false
dragBox.InputBegan:Connect(function(input)
if
input.UserInputType ~= Enum.UserInputType.MouseButton1
and input.UserInputType ~= Enum.UserInputType.Touch
then
return
end
isDraggingNotifBox = true
activeInput = input
startMouse = input.Position
startLeft = dragBox.Position.X.Offset
startTop = dragBox.Position.Y.Offset
hasDragged = false
end)
table.insert(
Crown.Connections,
UserInputService.InputChanged:Connect(function(input)
if not isDraggingNotifBox then
return
end
if
input == activeInput
or (
input.UserInputType == Enum.UserInputType.MouseMovement
and activeInput
and activeInput.UserInputType == Enum.UserInputType.MouseButton1
)
then
local cam = workspace.CurrentCamera or Camera
local vp = cam and cam.ViewportSize or ViewportSize or Vector2.new(1280, 720)
local w = dragBox.Size.X.Offset
local delta = input.Position - startMouse
if math.abs(delta.X) > 2 or math.abs(delta.Y) > 2 then
hasDragged = true
end
local newLeft = math.clamp(math.floor(startLeft + delta.X + 0.5), 6, math.max(6, vp.X - w - 6))
local newTop = math.clamp(math.floor(startTop + delta.Y + 0.5), 6, math.max(6, vp.Y - 46 - 6))
dragBox.Position = UDim2.new(0, newLeft, 0, newTop)
end
end)
)
table.insert(
Crown.Connections,
UserInputService.InputEnded:Connect(function(input)
if not isDraggingNotifBox then
return
end
if
input ~= activeInput
and input.UserInputType ~= Enum.UserInputType.MouseButton1
and input.UserInputType ~= Enum.UserInputType.Touch
then
return
end
isDraggingNotifBox = false
activeInput = nil
if hasDragged and dragBox and dragBox.Parent then
local cam = workspace.CurrentCamera or Camera
local vp = cam and cam.ViewportSize or ViewportSize or Vector2.new(1280, 720)
local w = dragBox.Size.X.Offset
local left = dragBox.Position.X.Offset
local top = dragBox.Position.Y.Offset
local centerX = left + w * 0.5
local centerY = top + 23
local ax = (centerX < vp.X * 0.35 and 0) or (centerX > vp.X * 0.65 and 1) or 0.5
local ay = (centerY < vp.Y * 0.50 and 0) or 1
local edgeX = (ax == 0 and left) or (ax == 1 and (left + w)) or centerX
local edgeY = (ay == 0 and top) or (top + 46)
local xs = math.clamp(math.floor((edgeX / math.max(vp.X, 1)) * 10000 + 0.5) / 10000, 0, 1)
local ys = math.clamp(math.floor((edgeY / math.max(vp.Y, 1)) * 10000 + 0.5) / 10000, 0, 1)
setOpt(
"Notifications_CustomAnchor",
{ XScale = xs, YScale = ys, AlignX = ax, AlignY = ay }
)
setOpt("Notifications_OffsetX", 0)
setOpt("Notifications_OffsetY", 0)
setOpt("Notifications_Placement", "Custom")
if Crown.Setters["Notifications_OffsetX"] then
pcall(Crown.Setters["Notifications_OffsetX"], 0)
end
if Crown.Setters["Notifications_OffsetY"] then
pcall(Crown.Setters["Notifications_OffsetY"], 0)
end
if Crown.Setters["Notifications_Placement"] then
pcall(Crown.Setters["Notifications_Placement"], "Custom")
end
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end
end)
)
return dragBox
end
function Crown.SetNotificationDragPreview(enabled)
if enabled == true and not notifUiReady then
Crown.Settings["Notifications_DragPreview"] = false
if dragBox and dragBox.Parent then
dragBox.Visible = false
end
return
end
if enabled == true then
local box = makeDragBox()
syncDragBox()
box.Visible = true
else
isDraggingNotifBox = false
if dragBox and dragBox.Parent then
dragBox.Visible = false
end
end
end
function Crown.ResetNotificationSettings()
local defaults = {
["Notifications_Enabled"] = true,
["Notifications_OnlyWhenMenuOpen"] = false,
["Notifications_DragPreview"] = false,
["Notifications_Placement"] = "Bottom Right",
["Notifications_CustomAnchor"] = false,
["Notifications_OffsetX"] = 0,
["Notifications_OffsetY"] = 0,
["Notifications_MaxVisible"] = 4,
["Notifications_Duration"] = 3.2,
["Notifications_Transparency"] = 5,
["Notifications_ShowProgress"] = true,
}
for k, v in pairs(defaults) do
setOpt(k, v)
if Crown.Setters[k] then
pcall(Crown.Setters[k], v)
end
end
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs(true)
end
toastMsg("Notifications", "Restored default notification settings.", "info")
end
local modNotifUI = Deck.makeModule(cMenuSettings, "Notifications", "None", function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs(true)
end
end, nil, nil, true)
Deck.makePicker(
modNotifUI,
"Placement",
{ "Bottom Right", "Bottom Left", "Bottom Center", "Top Right", "Top Left", "Top Center", "Custom" },
"Bottom Right",
function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end,
"Notifications_Placement"
)
Deck.makeSwitch(modNotifUI, "Drag Placement", false, function(v)
if Crown.SetNotificationDragPreview then
Crown.SetNotificationDragPreview(v)
end
end, "Notifications_DragPreview")
Deck.makeSwitch(modNotifUI, "Only When Menu Open", false, function()
if Crown.SyncNotificationVisibility then
Crown.SyncNotificationVisibility()
end
end, "Notifications_OnlyWhenMenuOpen")
Deck.makeSwitch(modNotifUI, "Show Progress Bar", true, function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end, "Notifications_ShowProgress")
Deck.makeSlider(modNotifUI, "Offset X", -400, 400, 0, false, function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end, "Notifications_OffsetX")
Deck.makeSlider(modNotifUI, "Offset Y", -400, 400, 0, false, function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end, "Notifications_OffsetY")
Deck.makeSlider(modNotifUI, "Max Visible", 1, 8, 4, false, function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end, "Notifications_MaxVisible")
Deck.makeSlider(modNotifUI, "Duration (s)", 1.0, 10.0, 3.2, true, nil, "Notifications_Duration")
Deck.makeSlider(modNotifUI, "Transparency (%)", 0, 80, 5, false, function()
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs()
end
end, "Notifications_Transparency")
Deck.makeButton(modNotifUI, "Preview Notification", function()
if Crown.Settings["Notifications_Enabled"] == false then
return
end
toastMsg("Notifications", "Preview notification at active placement.", "info")
end)
Deck.makeButton(modNotifUI, "Reset Notification Settings", function()
if Crown.ResetNotificationSettings then
Crown.ResetNotificationSettings()
end
end)
Crown.DefaultSettings["Notifications_DragPreview"] = false
Crown.Settings["Notifications_DragPreview"] = false
if Crown.Setters["Notifications_DragPreview"] then
pcall(Crown.Setters["Notifications_DragPreview"], false)
end
if Crown.SyncToastPrefs then
Crown.SyncToastPrefs(true)
end
task.defer(function()
notifUiReady = true
end)
end
if Crown.RebuildBindWidgets then
pcall(Crown.RebuildBindWidgets)
end
end
local pageLobby = Crown.TabPages["Lobby Statistics"]:FindFirstChild("Scroll")
if pageLobby then
local pLayout = pageLobby:FindFirstChildOfClass("UIListLayout")
if pLayout then
pLayout:Destroy()
end
local leftCol = Instance.new("Frame", pageLobby)
leftCol.Name = "LeftColumn"
leftCol.Size = UDim2.new(0.38, -6, 1, 0)
leftCol.Position = UDim2.new(0, 0, 0, 0)
leftCol.BackgroundTransparency = 1
local leftLayout = Instance.new("UIListLayout", leftCol)
leftLayout.Padding = UDim.new(0, 8)
leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
local rightCol = Instance.new("Frame", pageLobby)
rightCol.Name = "RightColumn"
rightCol.Size = UDim2.new(0.62, -6, 1, 0)
rightCol.Position = UDim2.new(0.38, 6, 0, 0)
rightCol.BackgroundTransparency = 1
local rightLayout = Instance.new("UIListLayout", rightCol)
rightLayout.Padding = UDim.new(0, 8)
rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
local cardPlayers = Instance.new("Frame", leftCol)
cardPlayers.Name = "Card_PlayerList"
cardPlayers.Size = UDim2.new(1, 0, 0, 230)
cardPlayers.BackgroundColor3 = Palette.SidebarBg
cardPlayers.BorderSizePixel = 0
cardPlayers.LayoutOrder = 1
bindSkin(cardPlayers, "BackgroundColor3", "SidebarBg")
local cpCorner = Instance.new("UICorner", cardPlayers)
cpCorner.CornerRadius = UDim.new(0, 4)
local cpStroke = Instance.new("UIStroke", cardPlayers)
cpStroke.Color = Palette.Border
cpStroke.Thickness = 1
bindSkin(cpStroke, "Color", "Border")
local cpHeader = Instance.new("TextLabel", cardPlayers)
cpHeader.Size = UDim2.new(1, -20, 0, 16)
cpHeader.Position = UDim2.new(0, 10, 0, 8)
cpHeader.BackgroundTransparency = 1
cpHeader.Font = Enum.Font.GothamBold
cpHeader.RichText = true
cpHeader.Text = "Players in Session"
cpHeader.TextColor3 = Palette.TextActive
cpHeader.TextSize = 11
cpHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cpHeader, "TextColor3", "TextActive")
local cpSub = Instance.new("TextLabel", cardPlayers)
cpSub.Size = UDim2.new(1, -20, 0, 12)
cpSub.Position = UDim2.new(0, 10, 0, 24)
cpSub.BackgroundTransparency = 1
cpSub.Font = Enum.Font.GothamMedium
cpSub.RichText = true
cpSub.Text = "Click a player to inspect details"
cpSub.TextColor3 = Palette.TextMuted
cpSub.TextSize = 9
cpSub.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cpSub, "TextColor3", "TextMuted")
local playerScroll = Instance.new("ScrollingFrame", cardPlayers)
playerScroll.Name = "PlayerListScroll"
playerScroll.Size = UDim2.new(1, -16, 1, -44)
playerScroll.Position = UDim2.new(0, 8, 0, 38)
playerScroll.BackgroundTransparency = 1
playerScroll.BorderSizePixel = 0
playerScroll.ScrollBarThickness = 2
playerScroll.ScrollBarImageColor3 = Palette.BorderActive
playerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
bindSkin(playerScroll, "ScrollBarImageColor3", "BorderActive")
local pScrollLayout = Instance.new("UIListLayout", playerScroll)
pScrollLayout.Padding = UDim.new(0, 4)
pScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
local cardDossier = Instance.new("Frame", rightCol)
cardDossier.Name = "Card_PlayerOverview"
cardDossier.Size = UDim2.new(1, 0, 0, 230)
cardDossier.BackgroundColor3 = Palette.SidebarBg
cardDossier.BorderSizePixel = 0
cardDossier.LayoutOrder = 1
bindSkin(cardDossier, "BackgroundColor3", "SidebarBg")
local cdCorner = Instance.new("UICorner", cardDossier)
cdCorner.CornerRadius = UDim.new(0, 4)
local cdStroke = Instance.new("UIStroke", cardDossier)
cdStroke.Color = Palette.Border
cdStroke.Thickness = 1
bindSkin(cdStroke, "Color", "Border")
local cdHeader = Instance.new("TextLabel", cardDossier)
cdHeader.Name = "OverviewTitle"
cdHeader.Size = UDim2.new(1, -20, 0, 16)
cdHeader.Position = UDim2.new(0, 10, 0, 8)
cdHeader.BackgroundTransparency = 1
cdHeader.Font = Enum.Font.GothamBold
cdHeader.RichText = true
cdHeader.Text = "Player Overview"
cdHeader.TextColor3 = Palette.TextActive
cdHeader.TextSize = 11
cdHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cdHeader, "TextColor3", "TextActive")
local cdSub = Instance.new("TextLabel", cardDossier)
cdSub.Name = "TargetSub"
cdSub.Size = UDim2.new(1, -20, 0, 12)
cdSub.Position = UDim2.new(0, 10, 0, 24)
cdSub.BackgroundTransparency = 1
cdSub.Font = Enum.Font.GothamMedium
cdSub.RichText = true
cdSub.Text = "Selected player statistics and match status"
cdSub.TextColor3 = Palette.TextMuted
cdSub.TextSize = 9
cdSub.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cdSub, "TextColor3", "TextMuted")
local rowsContainer = Instance.new("Frame", cardDossier)
rowsContainer.Size = UDim2.new(1, -20, 1, -44)
rowsContainer.Position = UDim2.new(0, 10, 0, 38)
rowsContainer.BackgroundTransparency = 1
local rowsLayout = Instance.new("UIListLayout", rowsContainer)
rowsLayout.Padding = UDim.new(0, 2)
rowsLayout.SortOrder = Enum.SortOrder.LayoutOrder
local dossierLabels = {}
local statFields = {
{ Id = "Role", Label = "Role / Archetype" },
{ Id = "State", Label = "Health State" },
{ Id = "SurvElo", Label = "Survivor Elo" },
{ Id = "KillElo", Label = "Killer Elo" },
{ Id = "Item", Label = "Equipped Item" },
{ Id = "Gears", Label = "Gears" },
{ Id = "Screws", Label = "Screws" },
{ Id = "Chance", Label = "Killer Chance" },
{ Id = "Hooks", Label = "Hook Count" },
}
for order, field in ipairs(statFields) do
local row = Instance.new("Frame", rowsContainer)
row.Size = UDim2.new(1, 0, 0, 18)
local bgToken = (order % 2 == 1) and "ButtonBg" or "ModuleBg"
row.BackgroundColor3 = Palette[bgToken]
row.BorderSizePixel = 0
row.LayoutOrder = order
local rC = Instance.new("UICorner", row)
rC.CornerRadius = UDim.new(0, 3)
bindSkin(row, "BackgroundColor3", bgToken)
local titleLbl = Instance.new("TextLabel", row)
titleLbl.Size = UDim2.new(0.46, -4, 1, 0)
titleLbl.Position = UDim2.new(0, 8, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamMedium
titleLbl.RichText = true
titleLbl.Text = field.Label
titleLbl.TextColor3 = Palette.TextMuted
titleLbl.TextSize = 9
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(titleLbl, "TextColor3", "TextMuted")
local valLbl = Instance.new("TextLabel", row)
valLbl.Size = UDim2.new(0.54, -10, 1, 0)
valLbl.Position = UDim2.new(0.46, 0, 0, 0)
valLbl.BackgroundTransparency = 1
valLbl.Font = Enum.Font.GothamBold
valLbl.RichText = true
valLbl.Text = "—"
valLbl.TextColor3 = Palette.TextActive
valLbl.TextSize = 9
valLbl.TextXAlignment = Enum.TextXAlignment.Right
valLbl.TextTruncate = Enum.TextTruncate.AtEnd
if field.Id ~= "Role" then
bindSkin(valLbl, "TextColor3", "TextActive")
end
dossierLabels[field.Id] = valLbl
end
local selectedPlayer = LocalPlayer
local function refreshDossier()
if not selectedPlayer or not selectedPlayer.Parent then
selectedPlayer = LocalPlayer
end
if not selectedPlayer then
return
end
pcall(function()
if cdSub and cdSub.Parent then
cdSub.Text = tostring(selectedPlayer.DisplayName or "")
.. " (@"
.. tostring(selectedPlayer.Name or "")
.. ")"
end
local char = selectedPlayer.Character or (workspace and workspace:FindFirstChild(selectedPlayer.Name))
local killer = (isKiller and isKiller(selectedPlayer)) or false
if dossierLabels["Role"] then
if killer then
local arch = (getKillerArchetype and getKillerArchetype(char)) or "Killer"
dossierLabels["Role"].Text = "Killer (" .. tostring(arch) .. ")"
dossierLabels["Role"].TextColor3 = Palette.Accent
else
dossierLabels["Role"].Text = "Survivor"
dossierLabels["Role"].TextColor3 = Palette.TextActive
end
end
if dossierLabels["State"] then
local st = (getPlayerState and getPlayerState(char)) or "Unknown"
dossierLabels["State"].Text = tostring(st)
end
if dossierLabels["SurvElo"] then
dossierLabels["SurvElo"].Text = (getSurvivorElo and tostring(getSurvivorElo(selectedPlayer))) or "N/A"
end
if dossierLabels["KillElo"] then
dossierLabels["KillElo"].Text = (getKillerElo and tostring(getKillerElo(selectedPlayer))) or "N/A"
end
if dossierLabels["Item"] then
dossierLabels["Item"].Text = (getPlayerItem and tostring(getPlayerItem(selectedPlayer))) or "None"
end
if dossierLabels["Gears"] then
dossierLabels["Gears"].Text = (getGears and tostring(getGears(selectedPlayer))) or "0"
end
if dossierLabels["Screws"] then
dossierLabels["Screws"].Text = (getScrews and tostring(getScrews(selectedPlayer))) or "0"
end
if dossierLabels["Chance"] then
dossierLabels["Chance"].Text = (getKillerChance and tostring(getKillerChance(selectedPlayer))) or "0%"
end
if dossierLabels["Hooks"] then
dossierLabels["Hooks"].Text = (getPlayerHooks and tostring(getPlayerHooks(char))) or "0"
end
end)
end
local playerBtnRefs = {}
local function syncPlayerListAppearance()
local bs = ScaleState.Buttons or 1
local rowH = Crown.TF(math.floor(22 * bs + 0.5), 34)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
for _, entry in ipairs(playerBtnRefs) do
if entry.Btn and entry.Btn.Parent then
local isSel = (entry.Player == selectedPlayer)
entry.Btn.Size = UDim2.new(1, -2, 0, rowH)
entry.Btn.BackgroundColor3 = isSel and Palette.HoverBg or Palette.ButtonBg
entry.Stroke.Color = isSel and Palette.BorderActive or Palette.Border
entry.NameLbl.TextColor3 = isSel and Palette.TextActive or Palette.ButtonText
entry.NameLbl.TextSize = txtSz
entry.TagLbl.TextColor3 = entry.IsKiller and Palette.Accent or Palette.TextMuted
end
end
end
local function refreshPlayerList()
for _, child in ipairs(playerScroll:GetChildren()) do
if child:IsA("TextButton") or child:IsA("Frame") then
child:Destroy()
end
end
playerBtnRefs = {}
local bs = ScaleState.Buttons or 1
local rowH = Crown.TF(math.floor(22 * bs + 0.5), 34)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
local players = Players:GetPlayers()
for idx, p in ipairs(players) do
local isSel = (p == selectedPlayer)
local pIsKiller = isKiller(p)
local btn = Instance.new("TextButton", playerScroll)
btn.Name = "PItem_" .. p.Name
btn.Size = UDim2.new(1, -2, 0, rowH)
btn.BackgroundColor3 = isSel and Palette.HoverBg or Palette.ButtonBg
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Text = ""
btn.LayoutOrder = idx
local bC = Instance.new("UICorner", btn)
bC.CornerRadius = UDim.new(0, 3)
local bStroke = Instance.new("UIStroke", btn)
bStroke.Color = isSel and Palette.BorderActive or Palette.Border
bStroke.Thickness = 1
local nameLbl = Instance.new("TextLabel", btn)
nameLbl.Size = UDim2.new(1, -64, 1, 0)
nameLbl.Position = UDim2.new(0, 8, 0, 0)
nameLbl.BackgroundTransparency = 1
nameLbl.Font = Enum.Font.GothamBold
nameLbl.RichText = true
nameLbl.Text = p.DisplayName
nameLbl.TextColor3 = isSel and Palette.TextActive or Palette.ButtonText
nameLbl.TextSize = txtSz
nameLbl.TextXAlignment = Enum.TextXAlignment.Left
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
local tagLbl = Instance.new("TextLabel", btn)
tagLbl.Size = UDim2.new(0, 56, 1, 0)
tagLbl.Position = UDim2.new(1, -58, 0, 0)
tagLbl.BackgroundTransparency = 1
tagLbl.Font = Enum.Font.GothamBold
tagLbl.RichText = true
tagLbl.Text = pIsKiller and "[Killer]" or "[Survivor]"
tagLbl.TextColor3 = pIsKiller and Palette.Accent or Palette.TextMuted
tagLbl.TextSize = 8
tagLbl.TextXAlignment = Enum.TextXAlignment.Right
table.insert(
playerBtnRefs,
{ Player = p, IsKiller = pIsKiller, Btn = btn, Stroke = bStroke, NameLbl = nameLbl, TagLbl = tagLbl }
)
btn.MouseButton1Click:Connect(function()
selectedPlayer = p
syncPlayerListAppearance()
refreshDossier()
end)
end
end
hookSkin(function()
syncPlayerListAppearance()
pcall(refreshDossier)
end)
sizeHook("button", function()
syncPlayerListAppearance()
end)
pcall(refreshPlayerList)
pcall(refreshDossier)
local pAddConn = Players.PlayerAdded:Connect(function()
task.wait(0.5)
refreshPlayerList()
refreshDossier()
end)
local pRemConn = Players.PlayerRemoving:Connect(function(rp)
if selectedPlayer == rp then
selectedPlayer = LocalPlayer
end
refreshPlayerList()
refreshDossier()
end)
table.insert(Crown.Connections, pAddConn)
table.insert(Crown.Connections, pRemConn)
end
local function initConfigsTab()
local pageConfigs = Crown.TabPages["Configs"]:FindFirstChild("Scroll")
if not pageConfigs then
return
end
local cLayout = pageConfigs:FindFirstChildOfClass("UIListLayout")
if cLayout then
cLayout:Destroy()
end
local leftCol = Instance.new("Frame", pageConfigs)
leftCol.Name = "LeftColumn"
leftCol.Size = UDim2.new(0.5, -6, 0, 0)
leftCol.AutomaticSize = Enum.AutomaticSize.Y
leftCol.Position = UDim2.new(0, 0, 0, 0)
leftCol.BackgroundTransparency = 1
local leftLayout = Instance.new("UIListLayout", leftCol)
leftLayout.Padding = UDim.new(0, 10)
leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
local rightCol = Instance.new("Frame", pageConfigs)
rightCol.Name = "RightColumn"
rightCol.Size = UDim2.new(0.5, -6, 0, 0)
rightCol.AutomaticSize = Enum.AutomaticSize.Y
rightCol.Position = UDim2.new(0.5, 6, 0, 0)
rightCol.BackgroundTransparency = 1
local rightLayout = Instance.new("UIListLayout", rightCol)
rightLayout.Padding = UDim.new(0, 10)
rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
local cardActive = Instance.new("Frame", leftCol)
cardActive.Name = "Card_ActiveProfile"
cardActive.Size = UDim2.new(1, 0, 0, 115)
cardActive.BackgroundColor3 = Palette.SidebarBg
cardActive.BorderSizePixel = 0
cardActive.LayoutOrder = 1
bindSkin(cardActive, "BackgroundColor3", "SidebarBg")
local caCorner = Instance.new("UICorner", cardActive)
caCorner.CornerRadius = UDim.new(0, 3)
local caStroke = Instance.new("UIStroke", cardActive)
caStroke.Color = Palette.Border
caStroke.Thickness = 1
bindSkin(caStroke, "Color", "Border")
local caHeader = Instance.new("TextLabel", cardActive)
caHeader.Name = "Header"
caHeader.Size = UDim2.new(1, -24, 0, 14)
caHeader.Position = UDim2.new(0, 12, 0, 10)
caHeader.BackgroundTransparency = 1
caHeader.Font = Enum.Font.GothamBold
caHeader.Text = "Active Profile"
caHeader.TextSize = 11
caHeader.TextColor3 = Palette.TextDim
caHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(caHeader, "TextColor3", "TextDim")
local caDivider = Instance.new("Frame", cardActive)
caDivider.Name = "Divider"
caDivider.Size = UDim2.new(1, -24, 0, 1)
caDivider.Position = UDim2.new(0, 12, 0, 29)
caDivider.BackgroundColor3 = Palette.Divider
caDivider.BorderSizePixel = 0
bindSkin(caDivider, "BackgroundColor3", "Divider")
local profileRow = Instance.new("Frame", cardActive)
profileRow.Name = "ProfileRow"
profileRow.Size = UDim2.new(1, -24, 0, 18)
profileRow.Position = UDim2.new(0, 12, 0, 36)
profileRow.BackgroundTransparency = 1
local cfgNameLbl = Instance.new("TextLabel", profileRow)
cfgNameLbl.Name = "ProfileName"
cfgNameLbl.Size = UDim2.new(1, -64, 1, 0)
cfgNameLbl.Position = UDim2.new(0, 0, 0, 0)
cfgNameLbl.BackgroundTransparency = 1
cfgNameLbl.Font = Enum.Font.GothamBold
cfgNameLbl.Text = ConfigManager.Active:upper()
cfgNameLbl.TextSize = 13
cfgNameLbl.TextColor3 = Palette.TextActive
cfgNameLbl.TextXAlignment = Enum.TextXAlignment.Left
cfgNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
bindSkin(cfgNameLbl, "TextColor3", "TextActive")
local badgeActive = Instance.new("Frame", profileRow)
badgeActive.Name = "Badge"
badgeActive.Size = UDim2.new(0, 56, 0, 16)
badgeActive.Position = UDim2.new(1, -56, 0, 1)
badgeActive.BackgroundColor3 = Palette.ButtonBg
badgeActive.BorderSizePixel = 0
bindSkin(badgeActive, "BackgroundColor3", "ButtonBg")
local bCorner = Instance.new("UICorner", badgeActive)
bCorner.CornerRadius = UDim.new(0, 2)
local bStroke = Instance.new("UIStroke", badgeActive)
bStroke.Color = Palette.Border
bStroke.Thickness = 1
bindSkin(bStroke, "Color", "Border")
local badgeText = Instance.new("TextLabel", badgeActive)
badgeText.Size = UDim2.new(1, 0, 1, 0)
badgeText.BackgroundTransparency = 1
badgeText.Font = Enum.Font.GothamBold
badgeText.Text = "LOADED"
badgeText.TextSize = 8
badgeText.TextColor3 = Palette.ButtonText
bindSkin(badgeText, "TextColor3", "ButtonText")
local rowEngine = Instance.new("Frame", cardActive)
rowEngine.Name = "Row_Engine"
rowEngine.Size = UDim2.new(1, -24, 0, 22)
rowEngine.Position = UDim2.new(0, 12, 0, 60)
rowEngine.BackgroundTransparency = 1
local rowEngineLbl = Instance.new("TextLabel", rowEngine)
rowEngineLbl.Size = UDim2.new(0.45, 0, 1, 0)
rowEngineLbl.BackgroundTransparency = 1
rowEngineLbl.Font = Enum.Font.GothamMedium
rowEngineLbl.Text = "Engine Status"
rowEngineLbl.TextSize = 10
rowEngineLbl.TextColor3 = Palette.TextDim
rowEngineLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(rowEngineLbl, "TextColor3", "TextDim")
local rowEngineVal = Instance.new("TextLabel", rowEngine)
rowEngineVal.Size = UDim2.new(0.55, 0, 1, 0)
rowEngineVal.Position = UDim2.new(0.45, 0, 0, 0)
rowEngineVal.BackgroundTransparency = 1
rowEngineVal.Font = Enum.Font.RobotoMono
rowEngineVal.Text = "Auto-Save Active"
rowEngineVal.TextSize = 10
rowEngineVal.TextColor3 = Palette.TextActive
rowEngineVal.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(rowEngineVal, "TextColor3", "TextActive")
local rowProfiles = Instance.new("Frame", cardActive)
rowProfiles.Name = "Row_Profiles"
rowProfiles.Size = UDim2.new(1, -24, 0, 22)
rowProfiles.Position = UDim2.new(0, 12, 0, 84)
rowProfiles.BackgroundTransparency = 1
local rowProfilesLbl = Instance.new("TextLabel", rowProfiles)
rowProfilesLbl.Size = UDim2.new(0.45, 0, 1, 0)
rowProfilesLbl.BackgroundTransparency = 1
rowProfilesLbl.Font = Enum.Font.GothamMedium
rowProfilesLbl.Text = "Saved Profiles"
rowProfilesLbl.TextSize = 10
rowProfilesLbl.TextColor3 = Palette.TextDim
rowProfilesLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(rowProfilesLbl, "TextColor3", "TextDim")
local rowProfilesVal = Instance.new("TextLabel", rowProfiles)
rowProfilesVal.Size = UDim2.new(0.55, 0, 1, 0)
rowProfilesVal.Position = UDim2.new(0.45, 0, 0, 0)
rowProfilesVal.BackgroundTransparency = 1
rowProfilesVal.Font = Enum.Font.RobotoMono
rowProfilesVal.Text = "1 Profile"
rowProfilesVal.TextSize = 10
rowProfilesVal.TextColor3 = Palette.TextMuted
rowProfilesVal.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(rowProfilesVal, "TextColor3", "TextMuted")
local cardActions = Instance.new("Frame", leftCol)
cardActions.Name = "Card_ConfigActions"
cardActions.Size = UDim2.new(1, 0, 0, 135)
cardActions.BackgroundColor3 = Palette.SidebarBg
cardActions.BorderSizePixel = 0
cardActions.LayoutOrder = 2
bindSkin(cardActions, "BackgroundColor3", "SidebarBg")
local cmCorner = Instance.new("UICorner", cardActions)
cmCorner.CornerRadius = UDim.new(0, 3)
local cmStroke = Instance.new("UIStroke", cardActions)
cmStroke.Color = Palette.Border
cmStroke.Thickness = 1
bindSkin(cmStroke, "Color", "Border")
local cmHeader = Instance.new("TextLabel", cardActions)
cmHeader.Name = "Header"
cmHeader.Size = UDim2.new(1, -24, 0, 14)
cmHeader.Position = UDim2.new(0, 12, 0, 10)
cmHeader.BackgroundTransparency = 1
cmHeader.Font = Enum.Font.GothamBold
cmHeader.Text = "Config Management"
cmHeader.TextSize = 11
cmHeader.TextColor3 = Palette.TextDim
cmHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cmHeader, "TextColor3", "TextDim")
local cmDivider = Instance.new("Frame", cardActions)
cmDivider.Name = "Divider"
cmDivider.Size = UDim2.new(1, -24, 0, 1)
cmDivider.Position = UDim2.new(0, 12, 0, 29)
cmDivider.BackgroundColor3 = Palette.Divider
cmDivider.BorderSizePixel = 0
bindSkin(cmDivider, "BackgroundColor3", "Divider")
local inputRow = Instance.new("Frame", cardActions)
inputRow.Name = "InputRow"
inputRow.Size = UDim2.new(1, -24, 0, 26)
inputRow.Position = UDim2.new(0, 12, 0, 36)
inputRow.BackgroundTransparency = 1
local inputContainer = Instance.new("Frame", inputRow)
inputContainer.Name = "InputContainer"
inputContainer.Size = UDim2.new(1, -74, 1, 0)
inputContainer.Position = UDim2.new(0, 0, 0, 0)
inputContainer.BackgroundColor3 = Palette.InputBg
inputContainer.BorderSizePixel = 0
bindSkin(inputContainer, "BackgroundColor3", "InputBg")
local icC = Instance.new("UICorner", inputContainer)
icC.CornerRadius = UDim.new(0, 3)
local icS = Instance.new("UIStroke", inputContainer)
icS.Color = Palette.Border
icS.Thickness = 1
bindSkin(icS, "Color", "Border")
local nameBox = Instance.new("TextBox", inputContainer)
nameBox.Name = "NameBox"
nameBox.Size = UDim2.new(1, -12, 1, 0)
nameBox.Position = UDim2.new(0, 6, 0, 0)
nameBox.BackgroundTransparency = 1
nameBox.Font = Enum.Font.RobotoMono
nameBox.Text = ""
nameBox.PlaceholderText = "Enter config name..."
nameBox.PlaceholderColor3 = Palette.TextDim
nameBox.TextColor3 = Palette.TextActive
nameBox.TextSize = 10
nameBox.TextXAlignment = Enum.TextXAlignment.Left
nameBox.ClearTextOnFocus = false
bindSkin(nameBox, "PlaceholderColor3", "TextDim")
bindSkin(nameBox, "TextColor3", "TextActive")
local createBtn = Instance.new("TextButton", inputRow)
createBtn.Name = "CreateBtn"
createBtn.Size = UDim2.new(0, 68, 1, 0)
createBtn.Position = UDim2.new(1, -68, 0, 0)
createBtn.BackgroundColor3 = Palette.ButtonBg
createBtn.BorderSizePixel = 0
createBtn.AutoButtonColor = false
createBtn.Font = Enum.Font.GothamBold
createBtn.Text = "Create"
createBtn.TextColor3 = Palette.ButtonText
createBtn.TextSize = 10
bindSkin(createBtn, "BackgroundColor3", "ButtonBg")
bindSkin(createBtn, "TextColor3", "ButtonText")
local crC = Instance.new("UICorner", createBtn)
crC.CornerRadius = UDim.new(0, 3)
local crS = Instance.new("UIStroke", createBtn)
crS.Color = Palette.BorderActive
crS.Thickness = 1
bindSkin(crS, "Color", "BorderActive")
createBtn.MouseEnter:Connect(function()
anim(createBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
createBtn.MouseLeave:Connect(function()
anim(createBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
local saveBtn = Instance.new("TextButton", cardActions)
saveBtn.Name = "SaveBtn"
saveBtn.Size = UDim2.new(1, -24, 0, 24)
saveBtn.Position = UDim2.new(0, 12, 0, 70)
saveBtn.BackgroundColor3 = Palette.ButtonBg
saveBtn.BorderSizePixel = 0
saveBtn.AutoButtonColor = false
saveBtn.Font = Enum.Font.GothamMedium
saveBtn.Text = "Save Active Config"
saveBtn.Visible = false
saveBtn.TextColor3 = Palette.ButtonText
saveBtn.TextSize = 11
bindSkin(saveBtn, "BackgroundColor3", "ButtonBg")
bindSkin(saveBtn, "TextColor3", "ButtonText")
local svC = Instance.new("UICorner", saveBtn)
svC.CornerRadius = UDim.new(0, 2)
local svS = Instance.new("UIStroke", saveBtn)
svS.Color = Palette.Border
svS.Thickness = 1
bindSkin(svS, "Color", "Border")
saveBtn.MouseEnter:Connect(function()
anim(saveBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
saveBtn.MouseLeave:Connect(function()
anim(saveBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
local renameBtn = Instance.new("TextButton", cardActions)
renameBtn.Name = "RenameBtn"
renameBtn.Size = UDim2.new(1, -24, 0, 24)
renameBtn.Position = UDim2.new(0, 12, 0, 100)
renameBtn.BackgroundColor3 = Palette.ButtonBg
renameBtn.BorderSizePixel = 0
renameBtn.AutoButtonColor = false
renameBtn.Font = Enum.Font.GothamMedium
renameBtn.Text = "Rename Selected Config"
renameBtn.TextColor3 = Palette.ButtonText
renameBtn.TextSize = 11
bindSkin(renameBtn, "BackgroundColor3", "ButtonBg")
bindSkin(renameBtn, "TextColor3", "ButtonText")
local rnC = Instance.new("UICorner", renameBtn)
rnC.CornerRadius = UDim.new(0, 2)
local rnS = Instance.new("UIStroke", renameBtn)
rnS.Color = Palette.Border
rnS.Thickness = 1
bindSkin(rnS, "Color", "Border")
renameBtn.MouseEnter:Connect(function()
anim(renameBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
renameBtn.MouseLeave:Connect(function()
anim(renameBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
sizeHook("button", function(bs)
local inH = math.floor(26 * bs + 0.5)
local btnH = math.floor(24 * bs + 0.5)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
local actSz = math.clamp(math.floor(11 * (0.8 + 0.2 * bs) + 0.5), 10, 15)
inputRow.Size = UDim2.new(1, -24, 0, inH)
createBtn.TextSize = txtSz
saveBtn.Position = UDim2.new(0, 12, 0, 36 + inH + 8)
saveBtn.Size = UDim2.new(1, -24, 0, btnH)
saveBtn.TextSize = actSz
renameBtn.Position = UDim2.new(0, 12, 0, 36 + inH + 8 + btnH + 6)
renameBtn.Size = UDim2.new(1, -24, 0, btnH)
renameBtn.TextSize = actSz
cardActions.Size = UDim2.new(1, 0, 0, 36 + inH + 8 + btnH + 6 + btnH + 11)
end)
local cardDual = Instance.new("Frame", leftCol)
cardDual.Name = "Card_DualProfile"
cardDual.Size = UDim2.new(1, 0, 0, 114)
cardDual.BackgroundColor3 = Palette.SidebarBg
cardDual.BorderSizePixel = 0
cardDual.LayoutOrder = 3
bindSkin(cardDual, "BackgroundColor3", "SidebarBg")
local dCorner = Instance.new("UICorner", cardDual)
dCorner.CornerRadius = UDim.new(0, 3)
local dStroke = Instance.new("UIStroke", cardDual)
dStroke.Color = Palette.Border
dStroke.Thickness = 1
bindSkin(dStroke, "Color", "Border")
local dHeader = Instance.new("TextLabel", cardDual)
dHeader.Name = "Header"
dHeader.Size = UDim2.new(1, -24, 0, 14)
dHeader.Position = UDim2.new(0, 12, 0, 10)
dHeader.BackgroundTransparency = 1
dHeader.Font = Enum.Font.GothamBold
dHeader.Text = "Roles Config"
dHeader.TextSize = 11
dHeader.TextColor3 = Palette.TextDim
dHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(dHeader, "TextColor3", "TextDim")
local dDivider = Instance.new("Frame", cardDual)
dDivider.Name = "Divider"
dDivider.Size = UDim2.new(1, -24, 0, 1)
dDivider.Position = UDim2.new(0, 12, 0, 29)
dDivider.BackgroundColor3 = Palette.Divider
dDivider.BorderSizePixel = 0
bindSkin(dDivider, "BackgroundColor3", "Divider")
local survRow = Instance.new("Frame", cardDual)
survRow.Size = UDim2.new(1, -24, 0, 18)
survRow.Position = UDim2.new(0, 12, 0, 34)
survRow.BackgroundTransparency = 1
local survLbl = Instance.new("TextLabel", survRow)
survLbl.Size = UDim2.new(0.5, 0, 1, 0)
survLbl.BackgroundTransparency = 1
survLbl.Font = Enum.Font.GothamMedium
survLbl.Text = "Survivor Role"
survLbl.TextSize = 10
survLbl.TextColor3 = Palette.TextDim
survLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(survLbl, "TextColor3", "TextDim")
local survBindVal = Instance.new("TextLabel", survRow)
survBindVal.Size = UDim2.new(0.5, 0, 1, 0)
survBindVal.Position = UDim2.new(0.5, 0, 0, 0)
survBindVal.BackgroundTransparency = 1
survBindVal.Font = Enum.Font.RobotoMono
survBindVal.Text = (ConfigManager.SurvivorConfig or "Default"):upper()
survBindVal.TextSize = 10
survBindVal.TextColor3 = Palette.TextActive
survBindVal.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(survBindVal, "TextColor3", "TextActive")
local killRow = Instance.new("Frame", cardDual)
killRow.Size = UDim2.new(1, -24, 0, 18)
killRow.Position = UDim2.new(0, 12, 0, 54)
killRow.BackgroundTransparency = 1
local killLbl = Instance.new("TextLabel", killRow)
killLbl.Size = UDim2.new(0.5, 0, 1, 0)
killLbl.BackgroundTransparency = 1
killLbl.Font = Enum.Font.GothamMedium
killLbl.Text = "Killer Role"
killLbl.TextSize = 10
killLbl.TextColor3 = Palette.TextDim
killLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(killLbl, "TextColor3", "TextDim")
local killBindVal = Instance.new("TextLabel", killRow)
killBindVal.Size = UDim2.new(0.5, 0, 1, 0)
killBindVal.Position = UDim2.new(0.5, 0, 0, 0)
killBindVal.BackgroundTransparency = 1
killBindVal.Font = Enum.Font.RobotoMono
killBindVal.Text = (ConfigManager.KillerConfig or "Default"):upper()
killBindVal.TextSize = 10
killBindVal.TextColor3 = Palette.TextActive
killBindVal.TextXAlignment = Enum.TextXAlignment.Right
bindSkin(killBindVal, "TextColor3", "TextActive")
local bindRow = Instance.new("Frame", cardDual)
bindRow.Size = UDim2.new(1, -24, 0, 24)
bindRow.Position = UDim2.new(0, 12, 0, 78)
bindRow.BackgroundTransparency = 1
local bindSurvBtn = Instance.new("TextButton", bindRow)
bindSurvBtn.Name = "BindSurvBtn"
bindSurvBtn.Size = UDim2.new(0.5, -4, 1, 0)
bindSurvBtn.BackgroundColor3 = Palette.ButtonBg
bindSurvBtn.BorderSizePixel = 0
bindSurvBtn.AutoButtonColor = false
bindSurvBtn.Font = Enum.Font.GothamMedium
bindSurvBtn.Text = "Set Survivor"
bindSurvBtn.TextColor3 = Palette.ButtonText
bindSurvBtn.TextSize = 10
local bsC = Instance.new("UICorner", bindSurvBtn)
bsC.CornerRadius = UDim.new(0, 2)
local bsS = Instance.new("UIStroke", bindSurvBtn)
bsS.Color = Palette.Border
bsS.Thickness = 1
bindSkin(bindSurvBtn, "BackgroundColor3", "ButtonBg")
bindSkin(bindSurvBtn, "TextColor3", "ButtonText")
bindSkin(bsS, "Color", "Border")
bindSurvBtn.MouseEnter:Connect(function()
anim(bindSurvBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
bindSurvBtn.MouseLeave:Connect(function()
anim(bindSurvBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
bindSurvBtn.MouseButton1Click:Connect(function()
ConfigManager.SurvivorConfig = ConfigManager.Active
ConfigManager.PersistToDisk()
survBindVal.Text = (ConfigManager.SurvivorConfig):upper()
toastMsg("Roles Config", "Bound Survivor role to '" .. ConfigManager.Active .. "'.", "success")
end)
local bindKillBtn = Instance.new("TextButton", bindRow)
bindKillBtn.Name = "BindKillBtn"
bindKillBtn.Size = UDim2.new(0.5, -4, 1, 0)
bindKillBtn.Position = UDim2.new(0.5, 4, 0, 0)
bindKillBtn.BackgroundColor3 = Palette.ButtonBg
bindKillBtn.BorderSizePixel = 0
bindKillBtn.AutoButtonColor = false
bindKillBtn.Font = Enum.Font.GothamMedium
bindKillBtn.Text = "Set Killer"
bindKillBtn.TextColor3 = Palette.ButtonText
bindKillBtn.TextSize = 10
local bkC = Instance.new("UICorner", bindKillBtn)
bkC.CornerRadius = UDim.new(0, 2)
local bkS = Instance.new("UIStroke", bindKillBtn)
bkS.Color = Palette.Border
bkS.Thickness = 1
bindSkin(bindKillBtn, "BackgroundColor3", "ButtonBg")
bindSkin(bindKillBtn, "TextColor3", "ButtonText")
bindSkin(bkS, "Color", "Border")
bindKillBtn.MouseEnter:Connect(function()
anim(bindKillBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
bindKillBtn.MouseLeave:Connect(function()
anim(bindKillBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
bindKillBtn.MouseButton1Click:Connect(function()
ConfigManager.KillerConfig = ConfigManager.Active
ConfigManager.PersistToDisk()
killBindVal.Text = (ConfigManager.KillerConfig):upper()
toastMsg("Roles Config", "Bound Killer role to '" .. ConfigManager.Active .. "'.", "success")
end)
sizeHook("button", function(bs)
local btnH = math.floor(24 * bs + 0.5)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
bindRow.Size = UDim2.new(1, -24, 0, btnH)
bindSurvBtn.TextSize = txtSz
bindKillBtn.TextSize = txtSz
cardDual.Size = UDim2.new(1, 0, 0, 78 + btnH + 12)
end)
local cardList = Instance.new("Frame", rightCol)
cardList.Name = "Card_SavedProfiles"
cardList.Size = UDim2.new(1, 0, 0, 180)
cardList.BackgroundColor3 = Palette.SidebarBg
cardList.BorderSizePixel = 0
cardList.LayoutOrder = 1
bindSkin(cardList, "BackgroundColor3", "SidebarBg")
local clCorner = Instance.new("UICorner", cardList)
clCorner.CornerRadius = UDim.new(0, 3)
local clStroke = Instance.new("UIStroke", cardList)
clStroke.Color = Palette.Border
clStroke.Thickness = 1
bindSkin(clStroke, "Color", "Border")
local clHeader = Instance.new("TextLabel", cardList)
clHeader.Name = "Header"
clHeader.Size = UDim2.new(1, -24, 0, 14)
clHeader.Position = UDim2.new(0, 12, 0, 10)
clHeader.BackgroundTransparency = 1
clHeader.Font = Enum.Font.GothamBold
clHeader.Text = "Saved Configurations"
clHeader.TextSize = 11
clHeader.TextColor3 = Palette.TextDim
clHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(clHeader, "TextColor3", "TextDim")
local clDivider = Instance.new("Frame", cardList)
clDivider.Name = "Divider"
clDivider.Size = UDim2.new(1, -24, 0, 1)
clDivider.Position = UDim2.new(0, 12, 0, 29)
clDivider.BackgroundColor3 = Palette.Divider
clDivider.BorderSizePixel = 0
bindSkin(clDivider, "BackgroundColor3", "Divider")
local listScroll = Instance.new("ScrollingFrame", cardList)
listScroll.Name = "ListScroll"
listScroll.Size = UDim2.new(1, -24, 1, -42)
listScroll.Position = UDim2.new(0, 12, 0, 36)
listScroll.BackgroundTransparency = 1
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 2
listScroll.ScrollBarImageColor3 = Palette.BorderActive
listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
bindSkin(listScroll, "ScrollBarImageColor3", "BorderActive")
local scrollLayout = Instance.new("UIListLayout", listScroll)
scrollLayout.Padding = UDim.new(0, 4)
scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
local cardUtils = Instance.new("Frame", rightCol)
cardUtils.Name = "Card_ProfileUtils"
cardUtils.Size = UDim2.new(1, 0, 0, 130)
cardUtils.BackgroundColor3 = Palette.SidebarBg
cardUtils.BorderSizePixel = 0
cardUtils.LayoutOrder = 2
bindSkin(cardUtils, "BackgroundColor3", "SidebarBg")
local cuCorner = Instance.new("UICorner", cardUtils)
cuCorner.CornerRadius = UDim.new(0, 3)
local cuStroke = Instance.new("UIStroke", cardUtils)
cuStroke.Color = Palette.Border
cuStroke.Thickness = 1
bindSkin(cuStroke, "Color", "Border")
local cuHeader = Instance.new("TextLabel", cardUtils)
cuHeader.Name = "Header"
cuHeader.Size = UDim2.new(1, -24, 0, 14)
cuHeader.Position = UDim2.new(0, 12, 0, 10)
cuHeader.BackgroundTransparency = 1
cuHeader.Font = Enum.Font.GothamBold
cuHeader.Text = "Profile Utilities & JSON Exchange"
cuHeader.TextSize = 11
cuHeader.TextColor3 = Palette.TextDim
cuHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(cuHeader, "TextColor3", "TextDim")
local cuDivider = Instance.new("Frame", cardUtils)
cuDivider.Name = "Divider"
cuDivider.Size = UDim2.new(1, -24, 0, 1)
cuDivider.Position = UDim2.new(0, 12, 0, 29)
cuDivider.BackgroundColor3 = Palette.Divider
cuDivider.BorderSizePixel = 0
bindSkin(cuDivider, "BackgroundColor3", "Divider")
local utilRow = Instance.new("Frame", cardUtils)
utilRow.Name = "UtilRow"
utilRow.Size = UDim2.new(1, -24, 0, 24)
utilRow.Position = UDim2.new(0, 12, 0, 36)
utilRow.BackgroundTransparency = 1
local deleteBtn = Instance.new("TextButton", utilRow)
deleteBtn.Name = "DeleteBtn"
deleteBtn.Size = UDim2.new(0.5, -4, 1, 0)
deleteBtn.Position = UDim2.new(0, 0, 0, 0)
deleteBtn.BackgroundColor3 = Palette.ButtonBg
deleteBtn.BorderSizePixel = 0
deleteBtn.AutoButtonColor = false
deleteBtn.Font = Enum.Font.GothamMedium
deleteBtn.Text = "Delete Active"
deleteBtn.TextColor3 = Palette.ButtonText
deleteBtn.TextSize = 10
bindSkin(deleteBtn, "BackgroundColor3", "ButtonBg")
bindSkin(deleteBtn, "TextColor3", "ButtonText")
local delC = Instance.new("UICorner", deleteBtn)
delC.CornerRadius = UDim.new(0, 2)
local delS = Instance.new("UIStroke", deleteBtn)
delS.Color = Palette.Border
delS.Thickness = 1
bindSkin(delS, "Color", "Border")
deleteBtn.MouseEnter:Connect(function()
anim(deleteBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
deleteBtn.MouseLeave:Connect(function()
anim(deleteBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
local exportBtn = Instance.new("TextButton", utilRow)
exportBtn.Name = "ExportBtn"
exportBtn.Size = UDim2.new(0.5, -4, 1, 0)
exportBtn.Position = UDim2.new(0.5, 4, 0, 0)
exportBtn.BackgroundColor3 = Palette.ButtonBg
exportBtn.BorderSizePixel = 0
exportBtn.AutoButtonColor = false
exportBtn.Font = Enum.Font.GothamMedium
exportBtn.Text = "Export JSON"
exportBtn.TextColor3 = Palette.ButtonText
exportBtn.TextSize = 10
bindSkin(exportBtn, "BackgroundColor3", "ButtonBg")
bindSkin(exportBtn, "TextColor3", "ButtonText")
local expC = Instance.new("UICorner", exportBtn)
expC.CornerRadius = UDim.new(0, 2)
local expS = Instance.new("UIStroke", exportBtn)
expS.Color = Palette.Border
expS.Thickness = 1
bindSkin(expS, "Color", "Border")
exportBtn.MouseEnter:Connect(function()
anim(exportBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
exportBtn.MouseLeave:Connect(function()
anim(exportBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
local importRow = Instance.new("Frame", cardUtils)
importRow.Name = "ImportRow"
importRow.Size = UDim2.new(1, -24, 0, 24)
importRow.Position = UDim2.new(0, 12, 0, 66)
importRow.BackgroundTransparency = 1
local jsonContainer = Instance.new("Frame", importRow)
jsonContainer.Name = "JsonContainer"
jsonContainer.Size = UDim2.new(1, -74, 1, 0)
jsonContainer.Position = UDim2.new(0, 0, 0, 0)
jsonContainer.BackgroundColor3 = Palette.InputBg
jsonContainer.BorderSizePixel = 0
bindSkin(jsonContainer, "BackgroundColor3", "InputBg")
local jcC = Instance.new("UICorner", jsonContainer)
jcC.CornerRadius = UDim.new(0, 2)
local jcS = Instance.new("UIStroke", jsonContainer)
jcS.Color = Palette.Border
jcS.Thickness = 1
bindSkin(jcS, "Color", "Border")
local jsonBox = Instance.new("TextBox", jsonContainer)
jsonBox.Name = "JsonBox"
jsonBox.Size = UDim2.new(1, -12, 1, 0)
jsonBox.Position = UDim2.new(0, 6, 0, 0)
jsonBox.BackgroundTransparency = 1
jsonBox.Font = Enum.Font.RobotoMono
jsonBox.Text = ""
jsonBox.PlaceholderText = "Paste JSON config here..."
jsonBox.PlaceholderColor3 = Palette.TextDim
jsonBox.TextColor3 = Palette.TextActive
jsonBox.TextSize = 10
jsonBox.TextXAlignment = Enum.TextXAlignment.Left
jsonBox.ClearTextOnFocus = false
bindSkin(jsonBox, "PlaceholderColor3", "TextDim")
bindSkin(jsonBox, "TextColor3", "TextActive")
local importBtn = Instance.new("TextButton", importRow)
importBtn.Name = "ImportBtn"
importBtn.Size = UDim2.new(0, 68, 1, 0)
importBtn.Position = UDim2.new(1, -68, 0, 0)
importBtn.BackgroundColor3 = Palette.ButtonBg
importBtn.BorderSizePixel = 0
importBtn.AutoButtonColor = false
importBtn.Font = Enum.Font.GothamBold
importBtn.Text = "Import"
importBtn.TextColor3 = Palette.ButtonText
importBtn.TextSize = 10
bindSkin(importBtn, "BackgroundColor3", "ButtonBg")
bindSkin(importBtn, "TextColor3", "ButtonText")
local impC = Instance.new("UICorner", importBtn)
impC.CornerRadius = UDim.new(0, 2)
local impS = Instance.new("UIStroke", importBtn)
impS.Color = Palette.BorderActive
impS.Thickness = 1
bindSkin(impS, "Color", "BorderActive")
importBtn.MouseEnter:Connect(function()
anim(importBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
importBtn.MouseLeave:Connect(function()
anim(importBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
local clipRow = Instance.new("Frame", cardUtils)
clipRow.Name = "ClipRow"
clipRow.Size = UDim2.new(1, -24, 0, 22)
clipRow.Position = UDim2.new(0, 12, 0, 96)
clipRow.BackgroundTransparency = 1
local pasteClipBtn = Instance.new("TextButton", clipRow)
pasteClipBtn.Name = "PasteClipBtn"
pasteClipBtn.Size = UDim2.new(1, 0, 1, 0)
pasteClipBtn.Position = UDim2.new(0, 0, 0, 0)
pasteClipBtn.BackgroundColor3 = Palette.ButtonBg
pasteClipBtn.BorderSizePixel = 0
pasteClipBtn.AutoButtonColor = false
pasteClipBtn.Font = Enum.Font.GothamMedium
pasteClipBtn.Text = "Paste & Import from Clipboard"
pasteClipBtn.TextColor3 = Palette.ButtonText
pasteClipBtn.TextSize = 9
bindSkin(pasteClipBtn, "BackgroundColor3", "ButtonBg")
bindSkin(pasteClipBtn, "TextColor3", "ButtonText")
local pcC = Instance.new("UICorner", pasteClipBtn)
pcC.CornerRadius = UDim.new(0, 2)
local pcS = Instance.new("UIStroke", pasteClipBtn)
pcS.Color = Palette.Border
pcS.Thickness = 1
bindSkin(pcS, "Color", "Border")
pasteClipBtn.MouseEnter:Connect(function()
anim(pasteClipBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
pasteClipBtn.MouseLeave:Connect(function()
anim(pasteClipBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
sizeHook("button", function(bs)
local rowH = math.floor(24 * bs + 0.5)
local clipH = Crown.TF(math.floor(22 * bs + 0.5), 34)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
utilRow.Size = UDim2.new(1, -24, 0, rowH)
deleteBtn.TextSize = txtSz
exportBtn.TextSize = txtSz
importRow.Position = UDim2.new(0, 12, 0, 36 + rowH + 6)
importRow.Size = UDim2.new(1, -24, 0, rowH)
importBtn.TextSize = txtSz
clipRow.Position = UDim2.new(0, 12, 0, 36 + rowH + 6 + rowH + 6)
clipRow.Size = UDim2.new(1, -24, 0, clipH)
pasteClipBtn.TextSize = math.clamp(math.floor(9 * (0.8 + 0.2 * bs) + 0.5), 9, 13)
cardUtils.Size = UDim2.new(1, 0, 0, 36 + rowH + 6 + rowH + 6 + clipH + 10)
end)
local cardLifecycle = Instance.new("Frame", rightCol)
cardLifecycle.Name = "Card_ScriptLifecycle"
cardLifecycle.Size = UDim2.new(1, 0, 0, 160)
cardLifecycle.BackgroundColor3 = Palette.SidebarBg
cardLifecycle.BorderSizePixel = 0
cardLifecycle.LayoutOrder = 3
bindSkin(cardLifecycle, "BackgroundColor3", "SidebarBg")
local clcCorner = Instance.new("UICorner", cardLifecycle)
clcCorner.CornerRadius = UDim.new(0, 3)
local clcStroke = Instance.new("UIStroke", cardLifecycle)
clcStroke.Color = Palette.Border
clcStroke.Thickness = 1
bindSkin(clcStroke, "Color", "Border")
local clcHeader = Instance.new("TextLabel", cardLifecycle)
clcHeader.Name = "Header"
clcHeader.Size = UDim2.new(1, -24, 0, 14)
clcHeader.Position = UDim2.new(0, 12, 0, 10)
clcHeader.BackgroundTransparency = 1
clcHeader.Font = Enum.Font.GothamBold
clcHeader.Text = "Menu & Script Lifecycle"
clcHeader.TextSize = 11
clcHeader.TextColor3 = Palette.TextDim
clcHeader.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(clcHeader, "TextColor3", "TextDim")
local clcDivider = Instance.new("Frame", cardLifecycle)
clcDivider.Name = "Divider"
clcDivider.Size = UDim2.new(1, -24, 0, 1)
clcDivider.Position = UDim2.new(0, 12, 0, 29)
clcDivider.BackgroundColor3 = Palette.Divider
clcDivider.BorderSizePixel = 0
bindSkin(clcDivider, "BackgroundColor3", "Divider")
local menuKeyRow = Instance.new("Frame", cardLifecycle)
menuKeyRow.Name = "MenuKeyRow"
menuKeyRow.Size = UDim2.new(1, -24, 0, 24)
menuKeyRow.Position = UDim2.new(0, 12, 0, 36)
menuKeyRow.BackgroundTransparency = 1
local menuKeyLbl = Instance.new("TextLabel", menuKeyRow)
menuKeyLbl.Size = UDim2.new(0.55, 0, 1, 0)
menuKeyLbl.Position = UDim2.new(0, 0, 0, 0)
menuKeyLbl.BackgroundTransparency = 1
menuKeyLbl.Font = Enum.Font.GothamMedium
menuKeyLbl.Text = "Menu Toggle Keybind"
menuKeyLbl.TextColor3 = Palette.TextMuted
menuKeyLbl.TextSize = 10
menuKeyLbl.TextXAlignment = Enum.TextXAlignment.Left
bindSkin(menuKeyLbl, "TextColor3", "TextMuted")
local initialMenuKey = (Crown.MenuToggleKey and Crown.MenuToggleKey.Name)
or (Crown.Settings and Crown.Settings["Menu_ToggleKey"])
or "K"
local menuBindBtn = Instance.new("TextButton", menuKeyRow)
menuBindBtn.Name = "MenuToggleKeyBtn"
menuBindBtn.Size = UDim2.new(0, 102, 0, 22)
menuBindBtn.Position = UDim2.new(1, -102, 0, 1)
menuBindBtn.BackgroundColor3 = Palette.ButtonBg
menuBindBtn.BorderSizePixel = 0
menuBindBtn.AutoButtonColor = false
menuBindBtn.Font = Enum.Font.RobotoMono
menuBindBtn.Text = richItalic(initialMenuKey)
menuBindBtn.TextColor3 = Palette.TextActive
menuBindBtn.TextSize = 10
bindSkin(menuBindBtn, "BackgroundColor3", "ButtonBg")
bindSkin(menuBindBtn, "TextColor3", "TextActive")
local mbC = Instance.new("UICorner", menuBindBtn)
mbC.CornerRadius = UDim.new(0, 2)
local mbS = Instance.new("UIStroke", menuBindBtn)
mbS.Color = Palette.Border
mbS.Thickness = 1
bindSkin(mbS, "Color", "Border")
table.insert(menuKeyButtons, menuBindBtn)
menuBindBtn.MouseEnter:Connect(function()
anim(menuBindBtn, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end)
menuBindBtn.MouseLeave:Connect(function()
anim(menuBindBtn, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end)
menuBindBtn.MouseButton1Click:Connect(function()
startMenuRebind(menuBindBtn)
end)
local resetFactoryBtn = Instance.new("TextButton", cardLifecycle)
resetFactoryBtn.Name = "ResetFactoryBtn"
resetFactoryBtn.Size = UDim2.new(1, -24, 0, 24)
resetFactoryBtn.Position = UDim2.new(0, 12, 0, 66)
resetFactoryBtn.BackgroundColor3 = Palette.ButtonBg
resetFactoryBtn.BorderSizePixel = 0
resetFactoryBtn.AutoButtonColor = false
resetFactoryBtn.Font = Enum.Font.GothamMedium
resetFactoryBtn.Text = "Reset to Factory Settings"
resetFactoryBtn.TextColor3 = Palette.ButtonText
resetFactoryBtn.TextSize = 10
bindSkin(resetFactoryBtn, "BackgroundColor3", "ButtonBg")
bindSkin(resetFactoryBtn, "TextColor3", "ButtonText")
local rfC = Instance.new("UICorner", resetFactoryBtn)
rfC.CornerRadius = UDim.new(0, 2)
local rfS = Instance.new("UIStroke", resetFactoryBtn)
rfS.Color = Palette.Border
rfS.Thickness = 1
bindSkin(rfS, "Color", "Border")
resetFactoryBtn.MouseEnter:Connect(function()
anim(resetFactoryBtn, { BackgroundColor3 = Palette.HoverBg, TextColor3 = Palette.TextActive }, 0.1)
anim(rfS, { Color = Palette.BorderActive }, 0.1)
end)
resetFactoryBtn.MouseLeave:Connect(function()
anim(resetFactoryBtn, { BackgroundColor3 = Palette.ButtonBg, TextColor3 = Palette.ButtonText }, 0.1)
anim(rfS, { Color = Palette.Border }, 0.1)
end)
local resetModalOverlay = Instance.new("TextButton", MainFrame)
resetModalOverlay.Name = "FactoryResetWarningOverlay"
resetModalOverlay.Size = UDim2.new(1, 0, 1, 0)
resetModalOverlay.Position = UDim2.new(0, 0, 0, 0)
resetModalOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
resetModalOverlay.BackgroundTransparency = 0.35
resetModalOverlay.BorderSizePixel = 0
resetModalOverlay.AutoButtonColor = false
resetModalOverlay.Text = ""
resetModalOverlay.Visible = false
resetModalOverlay.ZIndex = 200
local rmoCorner = Instance.new("UICorner", resetModalOverlay)
rmoCorner.CornerRadius = UDim.new(0, 4)
local resetModalCard = Instance.new("Frame", resetModalOverlay)
resetModalCard.Name = "WarningDialog"
resetModalCard.Size = UDim2.new(0, 316, 0, 148)
resetModalCard.Position = UDim2.new(0.5, -158, 0.5, -74)
resetModalCard.BackgroundColor3 = Palette.SidebarBg
resetModalCard.BorderSizePixel = 0
resetModalCard.Active = true
resetModalCard.ZIndex = 201
bindSkin(resetModalCard, "BackgroundColor3", "SidebarBg")
local rmcCorner = Instance.new("UICorner", resetModalCard)
rmcCorner.CornerRadius = UDim.new(0, 3)
local rmcStroke = Instance.new("UIStroke", resetModalCard)
rmcStroke.Color = Palette.BorderActive
rmcStroke.Thickness = 1
bindSkin(rmcStroke, "Color", "BorderActive")
local rmTitle = Instance.new("TextLabel", resetModalCard)
rmTitle.Size = UDim2.new(1, -24, 0, 18)
rmTitle.Position = UDim2.new(0, 12, 0, 10)
rmTitle.BackgroundTransparency = 1
rmTitle.RichText = false
rmTitle.Font = Enum.Font.GothamBold
rmTitle.Text = "Factory Reset"
rmTitle.TextColor3 = Palette.TextActive
rmTitle.TextSize = 11
rmTitle.TextXAlignment = Enum.TextXAlignment.Left
rmTitle.ZIndex = 202
bindSkin(rmTitle, "TextColor3", "TextActive")
local rmDivider = Instance.new("Frame", resetModalCard)
rmDivider.Size = UDim2.new(1, -24, 0, 1)
rmDivider.Position = UDim2.new(0, 12, 0, 32)
rmDivider.BackgroundColor3 = Palette.Divider
rmDivider.BorderSizePixel = 0
rmDivider.ZIndex = 202
bindSkin(rmDivider, "BackgroundColor3", "Divider")
local rmBody = Instance.new("TextLabel", resetModalCard)
rmBody.Size = UDim2.new(1, -24, 0, 56)
rmBody.Position = UDim2.new(0, 12, 0, 41)
rmBody.BackgroundTransparency = 1
rmBody.Font = Enum.Font.GothamMedium
rmBody.Text =
"This will permanently delete all saved configs, custom profiles, and reset every setting and keybind (including the Menu Toggle Keybind) to factory defaults."
rmBody.TextColor3 = Palette.TextMuted
rmBody.TextSize = 10
rmBody.TextWrapped = true
rmBody.TextXAlignment = Enum.TextXAlignment.Left
rmBody.TextYAlignment = Enum.TextYAlignment.Top
rmBody.ZIndex = 202
bindSkin(rmBody, "TextColor3", "TextMuted")
local rmBtnRow = Instance.new("Frame", resetModalCard)
rmBtnRow.Size = UDim2.new(1, -24, 0, 24)
rmBtnRow.Position = UDim2.new(0, 12, 1, -36)
rmBtnRow.BackgroundTransparency = 1
rmBtnRow.ZIndex = 202
local rmCancelBtn = Instance.new("TextButton", rmBtnRow)
rmCancelBtn.Name = "CancelBtn"
rmCancelBtn.Size = UDim2.new(0.5, -4, 1, 0)
rmCancelBtn.Position = UDim2.new(0, 0, 0, 0)
rmCancelBtn.BackgroundColor3 = Palette.ButtonBg
rmCancelBtn.BorderSizePixel = 0
rmCancelBtn.AutoButtonColor = false
rmCancelBtn.Font = Enum.Font.GothamMedium
rmCancelBtn.Text = "Cancel"
rmCancelBtn.TextColor3 = Palette.ButtonText
rmCancelBtn.TextSize = 10
rmCancelBtn.ZIndex = 203
bindSkin(rmCancelBtn, "BackgroundColor3", "ButtonBg")
bindSkin(rmCancelBtn, "TextColor3", "ButtonText")
local rmc1 = Instance.new("UICorner", rmCancelBtn)
rmc1.CornerRadius = UDim.new(0, 2)
local rms1 = Instance.new("UIStroke", rmCancelBtn)
rms1.Color = Palette.Border
rms1.Thickness = 1
bindSkin(rms1, "Color", "Border")
local rmConfirmBtn = Instance.new("TextButton", rmBtnRow)
rmConfirmBtn.Name = "ConfirmResetBtn"
rmConfirmBtn.Size = UDim2.new(0.5, -4, 1, 0)
rmConfirmBtn.Position = UDim2.new(0.5, 4, 0, 0)
rmConfirmBtn.BackgroundColor3 = Palette.ButtonBg
rmConfirmBtn.BorderSizePixel = 0
rmConfirmBtn.AutoButtonColor = false
rmConfirmBtn.Font = Enum.Font.GothamBold
rmConfirmBtn.Text = "Confirm Reset"
rmConfirmBtn.TextColor3 = Palette.TextActive
rmConfirmBtn.TextSize = 10
rmConfirmBtn.ZIndex = 203
bindSkin(rmConfirmBtn, "BackgroundColor3", "ButtonBg")
bindSkin(rmConfirmBtn, "TextColor3", "TextActive")
local rmc2 = Instance.new("UICorner", rmConfirmBtn)
rmc2.CornerRadius = UDim.new(0, 2)
local rms2 = Instance.new("UIStroke", rmConfirmBtn)
rms2.Color = Palette.BorderActive
rms2.Thickness = 1
bindSkin(rms2, "Color", "BorderActive")
rmCancelBtn.MouseEnter:Connect(function()
anim(rmCancelBtn, { BackgroundColor3 = Palette.HoverBg, TextColor3 = Palette.TextActive }, 0.1)
anim(rms1, { Color = Palette.BorderActive }, 0.1)
end)
rmCancelBtn.MouseLeave:Connect(function()
anim(rmCancelBtn, { BackgroundColor3 = Palette.ButtonBg, TextColor3 = Palette.ButtonText }, 0.1)
anim(rms1, { Color = Palette.Border }, 0.1)
end)
rmConfirmBtn.MouseEnter:Connect(function()
anim(rmConfirmBtn, { BackgroundColor3 = Palette.HoverBg, TextColor3 = Palette.TextActive }, 0.1)
anim(rms2, { Color = Palette.BorderActive }, 0.1)
end)
rmConfirmBtn.MouseLeave:Connect(function()
anim(rmConfirmBtn, { BackgroundColor3 = Palette.ButtonBg, TextColor3 = Palette.TextActive }, 0.1)
anim(rms2, { Color = Palette.BorderActive }, 0.1)
end)
resetFactoryBtn.MouseButton1Click:Connect(function()
resetModalOverlay.Visible = true
end)
resetModalOverlay.MouseButton1Click:Connect(function()
resetModalOverlay.Visible = false
end)
rmCancelBtn.MouseButton1Click:Connect(function()
resetModalOverlay.Visible = false
end)
rmConfirmBtn.MouseButton1Click:Connect(function()
resetModalOverlay.Visible = false
if ConfigManager.ResetToFactory then
ConfigManager.ResetToFactory()
end
end)
local reopenLauncherBtn = Instance.new("TextButton", cardLifecycle)
reopenLauncherBtn.Name = "ReopenLauncherBtn"
reopenLauncherBtn.Size = UDim2.new(1, -24, 0, 24)
reopenLauncherBtn.Position = UDim2.new(0, 12, 0, 96)
reopenLauncherBtn.BackgroundColor3 = Palette.ButtonBg
reopenLauncherBtn.BorderSizePixel = 0
reopenLauncherBtn.AutoButtonColor = false
reopenLauncherBtn.Font = Enum.Font.GothamMedium
reopenLauncherBtn.Text = "Reopen Launcher"
reopenLauncherBtn.TextColor3 = Palette.ButtonText
reopenLauncherBtn.TextSize = 10
bindSkin(reopenLauncherBtn, "BackgroundColor3", "ButtonBg")
bindSkin(reopenLauncherBtn, "TextColor3", "ButtonText")
do
local rolC = Instance.new("UICorner", reopenLauncherBtn)
rolC.CornerRadius = UDim.new(0, 2)
local rolS = Instance.new("UIStroke", reopenLauncherBtn)
rolS.Color = Palette.Border
rolS.Thickness = 1
bindSkin(rolS, "Color", "Border")
reopenLauncherBtn.MouseEnter:Connect(function()
anim(reopenLauncherBtn, { BackgroundColor3 = Palette.HoverBg, TextColor3 = Palette.TextActive }, 0.1)
anim(rolS, { Color = Palette.BorderActive }, 0.1)
end)
reopenLauncherBtn.MouseLeave:Connect(function()
anim(reopenLauncherBtn, { BackgroundColor3 = Palette.ButtonBg, TextColor3 = Palette.ButtonText }, 0.1)
anim(rolS, { Color = Palette.Border }, 0.1)
end)
reopenLauncherBtn.MouseButton1Click:Connect(function()
pcall(toastMsg, "HR", "Reopen Launcher is not available in HR v7.", "info")
end)
end
local unloadBtn = Instance.new("TextButton", cardLifecycle)
unloadBtn.Name = "UnloadBtn"
unloadBtn.Size = UDim2.new(1, -24, 0, 24)
unloadBtn.Position = UDim2.new(0, 12, 0, 126)
unloadBtn.BackgroundColor3 = Palette.ButtonBg
unloadBtn.BorderSizePixel = 0
unloadBtn.AutoButtonColor = false
unloadBtn.Font = Enum.Font.GothamMedium
unloadBtn.Text = "Shutdown Script & Kill UI"
unloadBtn.TextColor3 = Palette.ButtonText
unloadBtn.TextSize = 10
bindSkin(unloadBtn, "BackgroundColor3", "ButtonBg")
bindSkin(unloadBtn, "TextColor3", "ButtonText")
local unlC = Instance.new("UICorner", unloadBtn)
unlC.CornerRadius = UDim.new(0, 2)
local unlS = Instance.new("UIStroke", unloadBtn)
unlS.Color = Palette.Border
unlS.Thickness = 1
bindSkin(unlS, "Color", "Border")
unloadBtn.MouseEnter:Connect(function()
anim(unloadBtn, { BackgroundColor3 = Palette.HoverBg, TextColor3 = Palette.TextActive }, 0.1)
anim(unlS, { Color = Palette.BorderActive }, 0.1)
end)
unloadBtn.MouseLeave:Connect(function()
anim(unloadBtn, { BackgroundColor3 = Palette.ButtonBg, TextColor3 = Palette.ButtonText }, 0.1)
anim(unlS, { Color = Palette.Border }, 0.1)
end)
unloadBtn.MouseButton1Click:Connect(function()
Crown.Shutdown()
end)
sizeHook("button", function(bs)
local keyH = math.floor(24 * bs + 0.5)
local btnH = math.floor(24 * bs + 0.5)
local txtSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
menuKeyRow.Size = UDim2.new(1, -24, 0, keyH)
menuBindBtn.Size = UDim2.new(0, math.floor(102 * (0.85 + 0.15 * bs) + 0.5), 0, math.max(18, keyH - 2))
menuBindBtn.Position = UDim2.new(1, -menuBindBtn.Size.X.Offset, 0, 1)
menuBindBtn.TextSize = txtSz
resetFactoryBtn.Position = UDim2.new(0, 12, 0, 36 + keyH + 6)
resetFactoryBtn.Size = UDim2.new(1, -24, 0, btnH)
resetFactoryBtn.TextSize = txtSz
reopenLauncherBtn.Position = UDim2.new(0, 12, 0, 36 + keyH + 6 + btnH + 6)
reopenLauncherBtn.Size = UDim2.new(1, -24, 0, btnH)
reopenLauncherBtn.TextSize = txtSz
unloadBtn.Position = UDim2.new(0, 12, 0, 36 + keyH + 6 + btnH + 6 + btnH + 6)
unloadBtn.Size = UDim2.new(1, -24, 0, btnH)
unloadBtn.TextSize = txtSz
cardLifecycle.Size = UDim2.new(1, 0, 0, 36 + keyH + 6 + btnH + 6 + btnH + 6 + btnH + 10)
end)
local cUIThemes = Deck.makePanel(leftCol, "UI Themes", 4)
local themePresetNames = { "Rick Hub", "Rick Neon", "Rick Crimson", "Obsidian", "Midnight", "Crimson", "Emerald", "Rick Blue", "Custom" }
local colorSlots = {
{ Slot = "Accent", Label = "Accent Color" },
{ Slot = "WindowBg", Label = "Window Background" },
{ Slot = "SidebarBg", Label = "Card & Sidebar Bg" },
{ Slot = "ButtonBg", Label = "Button Surface" },
{ Slot = "Border", Label = "Border Color" },
{ Slot = "TextMain", Label = "Primary Text" },
{ Slot = "TextDim", Label = "Muted Text" },
}
local isApplyingPreset = false
Deck.makePicker(
cUIThemes,
"Theme Preset",
themePresetNames,
ThemeState.Preset or "Rick Hub",
function(presetName, isInteractive)
presetName = ({ ["HR Crown"] = "Rick Hub", ["Crown Neon"] = "Rick Neon", ["Violet"] = "Rick Blue" })[presetName] or presetName
local presetData = ThemePresets[presetName]
if presetData then
isApplyingPreset = true
ThemeState.Preset = presetName
for _, info in ipairs(colorSlots) do
local col = presetData[info.Slot]
if col then
ThemeState[info.Slot] = col
local key = "UI_Color_" .. info.Slot
if isInteractive then
setOpt(key, { col.R, col.G, col.B })
else
Crown.Settings[key] = { col.R, col.G, col.B }
end
if Crown.Setters[key] then
pcall(Crown.Setters[key], { col.R, col.G, col.B })
end
end
end
isApplyingPreset = false
Crown.SyncSkin()
elseif presetName == "Custom" then
ThemeState.Preset = "Custom"
Crown.SyncSkin()
end
end,
"UI_ThemePreset"
)
for _, info in ipairs(colorSlots) do
local defaultCol = ThemePresets["Rick Hub"][info.Slot]
Deck.makeColorRow(cUIThemes, info.Label, defaultCol, function(newC, isFromPicker)
if not newC then
return
end
ThemeState[info.Slot] = newC
if isFromPicker and not isApplyingPreset then
ThemeState.Preset = "Custom"
setOpt("UI_ThemePreset", "Custom")
if Crown.Setters["UI_ThemePreset"] then
pcall(Crown.Setters["UI_ThemePreset"], "Custom")
end
end
if not isApplyingPreset then
Crown.SyncSkin()
end
end, "UI_Color_" .. info.Slot)
end
if ThemePresets[ThemeState.Preset] then
local activePresetTbl = ThemePresets[ThemeState.Preset]
isApplyingPreset = true
for _, info in ipairs(colorSlots) do
local key = "UI_Color_" .. info.Slot
local hasSaved = ConfigManager.Configs[ConfigManager.Active]
and ConfigManager.Configs[ConfigManager.Active][key] ~= nil
if not hasSaved and activePresetTbl[info.Slot] and Crown.Setters[key] then
local c = activePresetTbl[info.Slot]
pcall(Crown.Setters[key], { c.R, c.G, c.B })
end
end
isApplyingPreset = false
Crown.SyncSkin()
end
Deck.makeButton(cUIThemes, "Reset Theme to Default", function()
setOpt("UI_ThemePreset", "Rick Hub")
if Crown.Setters["UI_ThemePreset"] then
pcall(Crown.Setters["UI_ThemePreset"], "Rick Hub")
end
local obs = ThemePresets["Rick Hub"]
isApplyingPreset = true
for _, info in ipairs(colorSlots) do
local col = obs[info.Slot]
ThemeState[info.Slot] = col
local key = "UI_Color_" .. info.Slot
setOpt(key, { col.R, col.G, col.B })
if Crown.Setters[key] then
pcall(Crown.Setters[key], { col.R, col.G, col.B })
end
end
isApplyingPreset = false
Crown.SyncSkin()
toastMsg("UI Themes", "Restored default Rick Hub theme.", "info")
end)
local cUISettings = Deck.makePanel(rightCol, "UI Settings", 4)
Deck.makeSlider(cUISettings, "Menu Scale", 0.65, 1.40, 1.00, true, function(val)
if Crown.SetZoom then
Crown.SetZoom(val)
end
end, "UI_MenuScale")
Deck.makeSlider(cUISettings, "Buttons Scale", 0.75, 1.60, (Crown.TouchUI and 1.30 or 1.00), true, function(val)
if Crown.SetBtnScale then
Crown.SetBtnScale(val)
end
end, "UI_ButtonsScale")
Deck.makeSlider(cUISettings, "Toggles Scale", 0.75, 1.60, (Crown.TouchUI and 1.30 or 1.00), true, function(val)
if Crown.SetSwitchScale then
Crown.SetSwitchScale(val)
end
end, "UI_TogglesScale")
Deck.makeButton(cUISettings, "Mobile Comfort Preset (1.45x)", function()
setOpt("UI_ButtonsScale", 1.45)
setOpt("UI_TogglesScale", 1.45)
if Crown.Setters["UI_ButtonsScale"] then
pcall(Crown.Setters["UI_ButtonsScale"], 1.45)
end
if Crown.Setters["UI_TogglesScale"] then
pcall(Crown.Setters["UI_TogglesScale"], 1.45)
end
toastMsg("UI Settings", "Applied 1.45x mobile touch sizing.", "info")
end)
Deck.makeButton(cUISettings, "Reset UI Scales", function()
setOpt("UI_MenuScale", 1.00)
setOpt("UI_ButtonsScale", (Crown.TouchUI and 1.30 or 1.00))
setOpt("UI_TogglesScale", (Crown.TouchUI and 1.30 or 1.00))
if Crown.Setters["UI_MenuScale"] then
pcall(Crown.Setters["UI_MenuScale"], 1.00)
end
if Crown.Setters["UI_ButtonsScale"] then
pcall(Crown.Setters["UI_ButtonsScale"], (Crown.TouchUI and 1.30 or 1.00))
end
if Crown.Setters["UI_TogglesScale"] then
pcall(Crown.Setters["UI_TogglesScale"], (Crown.TouchUI and 1.30 or 1.00))
end
toastMsg("UI Settings", "Reset Menu, Buttons, and Toggles scales to 1.00x.", "info")
end)
local configItemRefs = {}
local function syncConfigListAppearance()
local bs = ScaleState.Buttons or 1
local rowH = math.floor(24 * bs + 0.5)
local nameSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
local tagSz = math.clamp(math.floor(9 * (0.8 + 0.2 * bs) + 0.5), 8, 13)
for _, entry in ipairs(configItemRefs) do
if entry.Item and entry.Item.Parent then
entry.Item.Size = UDim2.new(1, -4, 0, rowH)
entry.Item.BackgroundColor3 = entry.IsAct and Palette.HoverBg or Palette.ButtonBg
entry.Stroke.Color = entry.IsAct and Palette.BorderActive or Palette.Border
entry.NameLbl.TextColor3 = entry.IsAct and Palette.Accent or Palette.ButtonText
entry.NameLbl.TextSize = nameSz
entry.TagLbl.TextColor3 = entry.IsAct and Palette.TextActive or Palette.TextDim
entry.TagLbl.TextSize = tagSz
end
end
end
local function refreshConfigsUI()
local active = ConfigManager.Active or "DEFAULT"
cfgNameLbl.Text = active:upper()
if survBindVal then
survBindVal.Text = (ConfigManager.SurvivorConfig or "Default"):upper()
end
if killBindVal then
killBindVal.Text = (ConfigManager.KillerConfig or "Default"):upper()
end
local count = 0
for _ in pairs(ConfigManager.Configs) do
count = count + 1
end
rowProfilesVal.Text = tostring(count) .. (count == 1 and " Profile" or " Profiles")
for _, ch in ipairs(listScroll:GetChildren()) do
if ch:IsA("GuiObject") then
ch:Destroy()
end
end
configItemRefs = {}
local names = {}
for k in pairs(ConfigManager.Configs) do
table.insert(names, k)
end
table.sort(names, function(a, b)
if a == ConfigManager.Active then
return true
end
if b == ConfigManager.Active then
return false
end
return a < b
end)
local bs = ScaleState.Buttons or 1
local rowH = math.floor(24 * bs + 0.5)
local nameSz = math.clamp(math.floor(10 * (0.8 + 0.2 * bs) + 0.5), 9, 14)
local tagSz = math.clamp(math.floor(9 * (0.8 + 0.2 * bs) + 0.5), 8, 13)
for _, cfgName in ipairs(names) do
local isAct = (cfgName == ConfigManager.Active)
local item = Instance.new("TextButton", listScroll)
item.Size = UDim2.new(1, -4, 0, rowH)
item.BackgroundColor3 = isAct and Palette.HoverBg or Palette.ButtonBg
item.BorderSizePixel = 0
item.AutoButtonColor = false
item.Text = ""
local iCorner = Instance.new("UICorner", item)
iCorner.CornerRadius = UDim.new(0, 2)
local iStroke = Instance.new("UIStroke", item)
iStroke.Color = isAct and Palette.BorderActive or Palette.Border
iStroke.Thickness = 1
local nameLbl = Instance.new("TextLabel", item)
nameLbl.Size = UDim2.new(0.65, 0, 1, 0)
nameLbl.Position = UDim2.new(0, 8, 0, 0)
nameLbl.BackgroundTransparency = 1
nameLbl.Font = Enum.Font.GothamMedium
nameLbl.Text = (isAct and "• " or "  ") .. cfgName
nameLbl.TextColor3 = isAct and Palette.Accent or Palette.ButtonText
nameLbl.TextSize = nameSz
nameLbl.TextXAlignment = Enum.TextXAlignment.Left
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
local tagLbl = Instance.new("TextLabel", item)
tagLbl.Size = UDim2.new(0.35, -8, 1, 0)
tagLbl.Position = UDim2.new(0.65, 0, 0, 0)
tagLbl.BackgroundTransparency = 1
tagLbl.Font = Enum.Font.RobotoMono
tagLbl.Text = isAct and "[ACTIVE]" or "[LOAD]"
tagLbl.TextColor3 = isAct and Palette.TextActive or Palette.TextDim
tagLbl.TextSize = tagSz
tagLbl.TextXAlignment = Enum.TextXAlignment.Right
table.insert(
configItemRefs,
{ IsAct = isAct, Item = item, Stroke = iStroke, NameLbl = nameLbl, TagLbl = tagLbl }
)
item.MouseEnter:Connect(function()
if not isAct then
anim(item, { BackgroundColor3 = Palette.HoverBg }, 0.1)
end
end)
item.MouseLeave:Connect(function()
if not isAct then
anim(item, { BackgroundColor3 = Palette.ButtonBg }, 0.1)
end
end)
item.MouseButton1Click:Connect(function()
if not isAct then
ConfigManager.ApplyConfig(cfgName)
refreshConfigsUI()
end
end)
end
end
hookSkin(function()
syncConfigListAppearance()
end)
sizeHook("button", function()
syncConfigListAppearance()
end)
createBtn.MouseButton1Click:Connect(function()
local raw = nameBox.Text
if ConfigManager.CreateConfig(raw) then
nameBox.Text = ""
refreshConfigsUI()
end
end)
saveBtn.MouseButton1Click:Connect(function()
ConfigManager.SaveActive(false)
refreshConfigsUI()
end)
renameBtn.MouseButton1Click:Connect(function()
local raw = nameBox.Text
if ConfigManager.RenameConfig(raw) then
nameBox.Text = ""
refreshConfigsUI()
end
end)
deleteBtn.MouseButton1Click:Connect(function()
if ConfigManager.DeleteConfig() then
refreshConfigsUI()
end
end)
exportBtn.MouseButton1Click:Connect(function()
pcall(function()
local cfg = ConfigManager.Configs[ConfigManager.Active] or {}
local json = game:GetService("HttpService"):JSONEncode(cfg)
if setclipboard then
setclipboard(json)
elseif toclipboard then
toclipboard(json)
end
end)
toastMsg("Configs", "Config JSON copied to clipboard.", "info")
end)
importBtn.MouseButton1Click:Connect(function()
local raw = jsonBox.Text
if not raw or raw:match("^%s*$") then
pcall(function()
if getclipboard then
raw = getclipboard()
elseif syn and syn.getclipboard then
raw = syn.getclipboard()
elseif Clipboard and Clipboard.get then
raw = Clipboard.get()
end
end)
end
local customName = nameBox.Text
if ConfigManager.ImportJson(raw, customName) then
jsonBox.Text = ""
nameBox.Text = ""
refreshConfigsUI()
end
end)
pasteClipBtn.MouseButton1Click:Connect(function()
local raw = nil
pcall(function()
if getclipboard then
raw = getclipboard()
elseif syn and syn.getclipboard then
raw = syn.getclipboard()
elseif Clipboard and Clipboard.get then
raw = Clipboard.get()
end
end)
if not raw or type(raw) ~= "string" or raw:match("^%s*$") then
toastMsg("Configs", "Clipboard is empty. Copy JSON text or paste into the box above.", "warning")
return
end
local customName = nameBox.Text
if ConfigManager.ImportJson(raw, customName) then
jsonBox.Text = ""
nameBox.Text = ""
refreshConfigsUI()
end
end)
jsonBox.FocusLost:Connect(function(enterPressed)
if enterPressed then
local raw = jsonBox.Text
if raw and not raw:match("^%s*$") then
local customName = nameBox.Text
if ConfigManager.ImportJson(raw, customName) then
jsonBox.Text = ""
nameBox.Text = ""
refreshConfigsUI()
end
end
end
end)
Crown.RefreshConfigsUI = refreshConfigsUI
refreshConfigsUI()
end
initConfigsTab()
Crown._ModFns = Crown._ModFns or {}
Crown._RunMod = function(name, exporter)
local fn = Crown._ModFns[name]
if fn then return fn end
local env = (getgenv and getgenv() or _G)
local pre = env.RICK_PRE or {}
local code = pre.src and pre.src[name]
if not code then
local fetchFn = env.RICK_FETCH or function(u) return game:HttpGet(u) end
code = fetchFn((pre.base or "") .. (env.RICK_MAP and env.RICK_MAP[name] or name) .. ".lua")
if not code then error("[RICK] modul " .. name .. " gagal diunduh") end
end
if env.RICK_SMOOTH then env.RICK_SMOOTH() end
local chunk, err = loadstring(code, "=" .. name)
if not chunk then error("[RICK] modul " .. name .. " gagal compile: " .. tostring(err)) end
fn = chunk(exporter())
Crown._ModFns[name] = fn
return fn
end
function Crown.InitSkillCheck()
return Crown._RunMod("InitSkillCheck", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, RunService = RunService, UserInputService = UserInputService, getPosition = getPosition, isGeneratorModel = isGeneratorModel, isKiller = isKiller, isPhoneClient = isPhoneClient }
end)()
end
local function isMasterSwitchEnabled()
local s = Crown.Settings["Master Switch_Enabled"]
if s == nil then
return true
end
return s == true
end
local function getCustomName(moduleName, defaultName)
local v = Crown.Settings[moduleName .. "_Custom Name"]
if type(v) == "string" and v ~= "" then
return v
end
return defaultName or ""
end
local function toColor3(v, defaultColor)
if typeof(v) == "Color3" then
return v
elseif type(v) == "table" then
local r = tonumber(v[1] or v.R or v.r)
local g = tonumber(v[2] or v.G or v.g)
local b = tonumber(v[3] or v.B or v.b)
if r and g and b then
if r > 1 or g > 1 or b > 1 then
return Color3.fromRGB(r, g, b)
end
return Color3.new(r, g, b)
end
end
return defaultColor
end
local function getTextColor(moduleName)
local v = Crown.Settings[moduleName .. "_Text Color_Color"]
return toColor3(v, Color3.fromRGB(255, 255, 255))
end
local function getTextStrokeColor(moduleName)
local v = Crown.Settings[moduleName .. "_Text Stroke Color_Color"]
return toColor3(v, Color3.fromRGB(0, 0, 0))
end
local function getFillColor(moduleName)
local v = Crown.Settings[moduleName .. "_Fill Color_Color"]
or Crown.Settings[moduleName .. "_Highlight Color_Color"]
return toColor3(v, Color3.fromRGB(255, 255, 255))
end
local function getFillTrans(moduleName)
local v = Crown.Settings[moduleName .. "_Fill Transparency"]
or Crown.Settings[moduleName .. "_Highlight Transparency"]
if type(v) == "number" then
return math.clamp(v / 100, 0, 1)
end
return 0.5
end
local function getOutlineColor(moduleName)
local v = Crown.Settings[moduleName .. "_Outline Color_Color"]
return toColor3(v, Color3.fromRGB(255, 255, 255))
end
local function getOutlineTrans(moduleName)
local v = Crown.Settings[moduleName .. "_Outline Transparency"]
if type(v) == "number" then
return math.clamp(v / 100, 0, 1)
end
return 0.0
end
local getHighlightColor = getFillColor
function Crown.InitEspEngine()
return Crown._RunMod("InitEspEngine", function()
return { Camera = Camera, CollectionService = CollectionService, Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ScreenGui = ScreenGui, UserInputService = UserInputService, getCustomName = getCustomName, getEspFont = getEspFont, getFillColor = getFillColor, getFillTrans = getFillTrans, getKillerArchetype = getKillerArchetype, getKillerElo = getKillerElo, getOutlineColor = getOutlineColor, getOutlineTrans = getOutlineTrans, getPlayerHooks = getPlayerHooks, getPlayerItem = getPlayerItem, getPlayerState = getPlayerState, getPosition = getPosition, getSurvivorElo = getSurvivorElo, getTextColor = getTextColor, getTextStrokeColor = getTextStrokeColor, isGeneratorModel = isGeneratorModel, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isMasterSwitchEnabled = isMasterSwitchEnabled, isSettingActive = isSettingActive, toColor3 = toColor3 }
end)()
end
function Crown.InitEnvOverrides()
return Crown._RunMod("InitEnvOverrides", function()
return { Camera = Camera, Crown = Crown, Lighting = Lighting, LocalPlayer = LocalPlayer, isSettingActive = isSettingActive }
end)()
end
function Crown.InitOverlayEngine()
return Crown._RunMod("InitOverlayEngine", function()
return { Camera = Camera, ConfigManager = ConfigManager, Crown = Crown, LocalPlayer = LocalPlayer, MainFrame = MainFrame, Palette = Palette, Players = Players, RunService = RunService, ScreenGui = ScreenGui, anim = anim, isKiller = isKiller, isSettingActive = isSettingActive, isSurvivor = isSurvivor, toastMsg = toastMsg }
end)()
end
function Crown.InitPerfMode()
return Crown._RunMod("InitPerfMode", function()
return { Crown = Crown, Lighting = Lighting, LocalPlayer = LocalPlayer, RunService = RunService, isSettingActive = isSettingActive }
end)()
end
function Crown.InitCustomization()
return Crown._RunMod("InitCustomization", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, RunService = RunService, isKiller = isKiller, isSettingActive = isSettingActive }
end)()
end

pcall(function()
local genv = (typeof(getgenv) == "function") and getgenv() or nil
if genv then
genv.HR_AutoParry = nil
end
end)

local HR7TapState = {
        LastAttempt = 0, LastSuccess = 0,
        ActiveClient = nil, ClientModule = nil, ClientHooked = false,
        WarnedFallback = false, LastGcScan = 0,
        PromptHoldSince = nil,
}

local function HR7TapFindDagger()
        local lp = LocalPlayer
        if not lp then return nil end
        local ch = lp.Character
        local bp = lp:FindFirstChildOfClass("Backpack")
        local eq = ""
        pcall(function() eq = tostring(lp:GetAttribute("EquippedItem") or ""):lower() end)
        if eq:find("parry", 1, true) or eq:find("dagger", 1, true) then
                local t1 = ch and (ch:FindFirstChild("Parrying Dagger") or ch:FindFirstChild("Parry Dagger"))
                if t1 then return t1 end
                local t2 = bp and (bp:FindFirstChild("Parrying Dagger") or bp:FindFirstChild("Parry Dagger"))
                if t2 then return t2 end
                return true
        end
        for _, cont in ipairs({ ch, bp }) do
                if cont then
                        for _, it in ipairs(cont:GetChildren()) do
                                local n = tostring(it.Name or ""):lower()
                                if n:find("parry", 1, true) or n:find("dagger", 1, true) then return it end
                        end
                end
        end
        return nil
end

local function HR7TapValidClient(cl)
        return type(cl) == "table" and type(cl.Parry) == "function"
                and cl.tool ~= nil and cl.tool.Parent ~= nil
end

local function HR7TapGetClient()
        if HR7TapValidClient(HR7TapState.ActiveClient) then
                return HR7TapState.ActiveClient
        end
        if HR7TapValidClient(_G.HR_ActiveParryClient) then
                HR7TapState.ActiveClient = _G.HR_ActiveParryClient
                return HR7TapState.ActiveClient
        end
        if not HR7TapState.ClientModule then
                pcall(function()
                        local mods = ReplicatedStorage:FindFirstChild("Modules")
                        local items = mods and mods:FindFirstChild("Items")
                        local dag = items and items:FindFirstChild("ParryingDagger")
                        local cl = dag and dag:FindFirstChild("ParryClient")
                        if cl then HR7TapState.ClientModule = require(cl) end
                end)
        end
        if type(HR7TapState.ClientModule) == "table" and not HR7TapState.ClientHooked then
                HR7TapState.ClientHooked = true
                pcall(function()
                        local newFn = HR7TapState.ClientModule.new
                        if type(newFn) == "function" then
                                HR7TapState.ClientModule.new = function(...)
                                        local inst = newFn(...)
                                        HR7TapState.ActiveClient = inst
                                        _G.HR_ActiveParryClient = inst
                                        return inst
                                end
                        end
                end)
        end
        if type(getgc) == "function" and tick() - HR7TapState.LastGcScan > 3 then
                HR7TapState.LastGcScan = tick()
                local okGc, all = pcall(getgc, true)
                if okGc and type(all) == "table" then
                        for _, obj in ipairs(all) do
                                if type(obj) == "table" and type(obj.Parry) == "function"
                                        and obj.tool and obj.tool.Parent then
                                        if getmetatable(obj) == HR7TapState.ClientModule
                                                or rawget(obj, "parryEvent")
                                                or rawget(obj, "daggerFolder")
                                                or rawget(obj, "tool") then
                                                HR7TapState.ActiveClient = obj
                                                _G.HR_ActiveParryClient = obj
                                                return obj
                                        end
                                end
                        end
                end
        end
        return nil
end

local HR7TapBusyWords = { "repair", "generator", "unhook", "hooking",
        "rescu", "gate", "vault", "pallet", "dropping", "interact", "opening" }
local HR7TapAnimWords = { "repair", "generator", "unhook", "rescue", "hook",
        "gate", "exit", "vault", "window", "pallet", "drop" }
local function HR7TapIsBusyObj(obj)
        local ok, attrs = pcall(function() return obj:GetAttributes() end)
        if not ok or type(attrs) ~= "table" then return false end
        for k, v in pairs(attrs) do
                if v == true then
                        local kn = string.lower(tostring(k))
                        if not (kn:find("^can") or kn:find("^has") or kn:find("^allow")) then
                                for _, w in ipairs(HR7TapBusyWords) do
                                        if kn:find(w, 1, true) then return kn end
                                end
                        end
                end
        end
        return false
end
local function HR7TapIsBusy()
        local nowT = tick()
        HR7TapState.BusyWhy = nil
        if HR7TapState.PromptHoldSince
                and (nowT - HR7TapState.PromptHoldSince) < 0.9 then
                HR7TapState.BusyWhy = "prompt-hold"
                return true
        end
        local lp = LocalPlayer
        local ch = lp and lp.Character
        if not ch then return false end
        -- atribut true yang "nyangkut" (mis. nama mengandung gate/interact) dulu bisa membuat parry mati total;
        -- sekarang hanya dihitung bila _G.HR7_STRICT_BUSY = true. Animasi interaksi tetap dicek di bawah.
        if _G.HR7_STRICT_BUSY == true then
                local bc = HR7TapIsBusyObj(ch)
                if bc then HR7TapState.BusyWhy = "attr-char:" .. tostring(bc) return true end
                local bpl = lp and HR7TapIsBusyObj(lp)
                if bpl then HR7TapState.BusyWhy = "attr-player:" .. tostring(bpl) return true end
        end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local an = hum and hum:FindFirstChildOfClass("Animator")
        if an then
                local okT, tracks = pcall(function() return an:GetPlayingAnimationTracks() end)
                if okT and type(tracks) == "table" then
                        for _, tr in ipairs(tracks) do
                                local nm = ""
                                pcall(function()
                                        local pr = tr.Priority
                                        if pr == Enum.AnimationPriority.Action
                                                or pr == Enum.AnimationPriority.Action2
                                                or pr == Enum.AnimationPriority.Action3
                                                or pr == Enum.AnimationPriority.Action4 then
                                                nm = string.lower(tostring(tr.Name or "")
                                                        .. " " .. tostring(tr.Animation and tr.Animation.Name or ""))
                                        end
                                end)
                                if nm ~= "" and not nm:find("parry", 1, true)
                                        and not nm:find("dagger", 1, true) then
                                        for _, w in ipairs(HR7TapAnimWords) do
                                                if nm:find(w, 1, true) then
                                                        HR7TapState.BusyWhy = "anim:" .. nm
                                                        return true
                                                end
                                        end
                                end
                        end
                end
        end
        return false
end

local function HR7TapFaceLock()
        local ch = LocalPlayer and LocalPlayer.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if not hum then return nil end
        local prev = hum.AutoRotate
        pcall(function() hum.AutoRotate = false end)
        local done = false
        return function()
                if done then return end
                done = true
                task.delay(0.04, function()
                        local cur = LocalPlayer and LocalPlayer.Character
                        if cur == ch and hum and hum.Parent then
                                pcall(function() hum.AutoRotate = prev end)
                        end
                end)
        end
end

local function HR7TapGuiFallback()
        local fired = false
        pcall(function()
                local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if not pg then return end
                local surv = pg:FindFirstChild("Survivor-mob") or pg:FindFirstChild("Survivor")
                local ctl = surv and surv:FindFirstChild("Controls")
                local btn = ctl and (ctl:FindFirstChild("Gui-mob") or ctl:FindFirstChild("action"))
                if not btn then return end
                if type(firesignal) == "function" then
                        pcall(function() firesignal(btn.MouseButton1Down) end)
                        task.defer(function()
                                pcall(function() firesignal(btn.MouseButton1Up) end)
                        end)
                        fired = true
                end
                if type(getconnections) == "function" then
                        local okD, downs = pcall(function() return getconnections(btn.MouseButton1Down) end)
                        if okD and type(downs) == "table" then
                                for _, c in ipairs(downs) do
                                        pcall(function() c:Fire() fired = true end)
                                end
                        end
                        local okU, ups = pcall(function() return getconnections(btn.MouseButton1Up) end)
                        if okU and type(ups) == "table" then
                                task.defer(function()
                                        for _, c in ipairs(ups) do
                                                pcall(function() c:Fire() end)
                                        end
                                end)
                        end
                end
        end)
        if not fired then
                pcall(function()
                        local tl = HR7TapFindDagger()
                        local ch = LocalPlayer and LocalPlayer.Character
                        if typeof(tl) == "Instance" and tl:IsA("Tool") and tl.Parent == ch then
                                local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize)
                                        or Vector2.new(960, 540)
                                local vim = game:GetService("VirtualInputManager")
                                vim:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 0)
                                task.defer(function()
                                        pcall(function()
                                                vim:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 0)
                                        end)
                                end)
                                fired = true
                        end
                end)
        end
        pcall(function()
                local tl = HR7TapFindDagger()
                if typeof(tl) == "Instance" and tl:IsA("Tool") then
                        pcall(function() tl:Activate() end)
                        fired = true
                end
        end)
        return fired
end

pcall(function()
        local pps = game:GetService("ProximityPromptService")
        if pps then
                pcall(function()
                        pps.PromptButtonHoldBegan:Connect(function()
                                HR7TapState.PromptHoldSince = tick()
                        end)
                end)
                pcall(function()
                        pps.PromptButtonHoldEnded:Connect(function()
                                HR7TapState.PromptHoldSince = nil
                        end)
                end)
        end
end)

local function HR7TapBlock(pe, reason)
        pe.HRBlockState = { reason = reason, t = tick() }
        if HR7TapState.LastBlockWhy ~= reason or tick() - (HR7TapState.LastBlockLog or 0) > 1.0 then
                HR7TapState.LastBlockWhy = reason
                HR7TapState.LastBlockLog = tick()
                pcall(function() print("[HR7] TAP-BLOCK " .. tostring(reason)) end)
        end
        return false
end

Crown.HR7Tap = function(source)
        local pe = Crown.ParryEngine
        if not (pe and pe.Enabled == true) then return false end
        local okK37, k37 = pcall(isSettingActive, "Auto Parry",
                "Parry Kilat 3.0")
        local k3fast37 = not (okK37 and k37 == false)
        if tick() - HR7TapState.LastAttempt
                < (k3fast37 and 0.001 or 0.012) then return false end
        if not HR7TapFindDagger() then
                return HR7TapBlock(pe, "NO DAGGER")
        end
        if HR7TapIsBusy() then
                return HR7TapBlock(pe, "SIBUK (" .. tostring(HR7TapState.BusyWhy) .. ")")
        end
        local lp = LocalPlayer
        local ch = lp and lp.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if not ch or not hum or hum.Health <= 0 then return false end
        if ch:GetAttribute("Knocked") or (lp and lp:GetAttribute("Knocked"))
                or ch:GetAttribute("IsHooked") or (lp and lp:GetAttribute("IsHooked"))
                or ch:GetAttribute("IsCarried") or (lp and lp:GetAttribute("IsCarried"))
                or ch:GetAttribute("IsDead") or (lp and lp:GetAttribute("IsDead")) then
                return false
        end
        local cl = HR7TapGetClient()
        if cl and (cl.isParryOnCooldown or cl.isParryResolving) then
                return HR7TapBlock(pe, (cl.isParryResolving and "PARRYING") or "DAGGER CD")
        end
        if tick() - HR7TapState.LastSuccess
                < (k3fast37 and 0.001 or 0.1) then return false end
        HR7TapState.LastAttempt = tick()
        local faceLock = HR7TapFaceLock()
        if cl then
                local okP, res = pcall(function()
                        if cl.character ~= ch and type(cl._bindCharacter) == "function" then
                                pcall(function() cl:_bindCharacter(ch) end)
                        end
                        return cl:Parry()
                end)
                if okP and res ~= false then
                        HR7TapState.LastSuccess = tick()
                        if faceLock then faceLock() end
                        return true
                end
                if faceLock then faceLock() end
                return HR7TapBlock(pe, "GAME NOLAK (Parry() mengembalikan false)")
        end
        local okG, fired = pcall(HR7TapGuiFallback)
        if okG and fired then
                HR7TapState.LastSuccess = tick()
                if faceLock then faceLock() end
                if not HR7TapState.WarnedFallback then
                        HR7TapState.WarnedFallback = true
                        warn("[RICK HUB v56] fallback GUI/tool parry dipakai")
                end
                return true
        end
        if faceLock then faceLock() end
        return HR7TapBlock(pe, "NO PARRY CLIENT")
end

Crown.ParryDoctor = function()
        local lines = {}
        local function add(k, v) lines[#lines + 1] = ("%-22s %s"):format(k, tostring(v)) end
        local pe = Crown.ParryEngine
        local lp = LocalPlayer
        add("Auto Parry switch", Crown.Settings["Auto Parry_Enabled"] == true)
        add("Engine Enabled", pe and pe.Enabled)
        local okT, inTeam = pcall(isInActiveGameTeam, lp)
        add("In active team", okT and inTeam)
        local okK, kil = pcall(isKiller, lp)
        add("Is killer", okK and kil)
        local hr7 = _G.HR7_AP
        add("HR7 auto (P.auto)", hr7 and hr7.P and hr7.P.auto)
        local dg = HR7TapFindDagger()
        add("Dagger found", dg ~= nil and dg ~= false)
        local okC, cl = pcall(HR7TapGetClient)
        add("Parry client", okC and cl ~= nil)
        if okC and cl then
                add("  onCooldown", cl.isParryOnCooldown)
                add("  resolving", cl.isParryResolving)
        end
        local okB, busy = pcall(HR7TapIsBusy)
        add("Busy", (okB and busy) and ("YA: " .. tostring(HR7TapState.BusyWhy)) or false)
        add("getgc tersedia", type(getgc) == "function")
        local bs = pe and pe.HRBlockState
        add("Blok terakhir", bs and (tostring(bs.reason) .. " (" .. string.format("%.1f", tick() - (bs.t or 0)) .. "s lalu)") or "-")
        add("Serangan terakhir", pe and pe.HRAtkKind and (tostring(pe.HRAtkKind) .. " (" .. string.format("%.1f", tick() - (pe.HRAtkLast or 0)) .. "s lalu)") or "belum ada terdeteksi")
        local report = table.concat(lines, "\n")
        print("[HR7] ===== PARRY DOCTOR =====\n" .. report)
        pcall(function() toastMsg("Parry Doctor", "Laporan dicetak di konsol (F9)", "info") end)
        return report
end

Crown.ParryEngine = {
        Enabled = false,
        Range = 14,
        FaceSensitivity = 10,
        AggressiveMode = false,
        CircleVisible = false,
        RangeColor = Color3.fromRGB(255, 170, 60),
        Distance = 15,
        FaceBias = 10,
        HRAtkKind = nil,
        HRAtkLast = 0,
        HRFaceAngleOverride = nil,
        HRSkillTrack = false,
        HRFakeGuard = false,
        HRAllAnim = false,
        HRContactFire = false,
        HRBlockState = nil,
        SetEnabled = function(v)
                Crown.ParryEngine.Enabled = (v == true)
        end,
        SetRange = function(r)
                Crown.ParryEngine.Range = math.clamp(tonumber(r) or 14, 5, 35)
        end,
        SetRangeESP = function(v)
                Crown.ParryEngine.CircleVisible = (v == true)
        end,
        SetFaceSensitivity = function(v)
                Crown.ParryEngine.FaceSensitivity = math.clamp(tonumber(v) or 10, 0, 10)
        end,
        SetAggressiveMode = function(v)
                Crown.ParryEngine.AggressiveMode = (v == true)
        end,
        Destroy = function()
                Crown.ParryEngine.Enabled = false
                Crown.ParryEngine.CircleVisible = false
        end,
}
function Crown.InitParry()
return Crown._RunMod("InitParry", function()
return { CollectionService = CollectionService, ConfigManager = ConfigManager, Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunService, ScreenGui = ScreenGui, anim = anim, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isSettingActive = isSettingActive }
end)()
end
function Crown.InitTofSilentAim()
return Crown._RunMod("InitTofSilentAim", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunService, isKiller = isKiller, toastMsg = toastMsg }
end)()
end
function Crown.InitFlaskSilentAim()
return Crown._RunMod("InitFlaskSilentAim", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunService, isKiller = isKiller, toastMsg = toastMsg }
end)()
end
function Crown.InitShield()
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
pcall(function()
rayParams.RespectCanCollide = true
end)
local filterAt = 0
local filterChar = nil
local function ensureFilter(char, now)
if char == filterChar and (now - filterAt) < 0.5 then
return
end
filterChar = char
filterAt = now
local list = { char }
for _, pl in ipairs(Players:GetPlayers()) do
if pl.Character then
table.insert(list, pl.Character)
end
end
rayParams.FilterDescendantsInstances = list
end
local UP = Vector3.new(0, 1, 0)
local function flat(v)
return Vector3.new(v.X, 0, v.Z)
end
local function rotY(v, deg)
local c, sn = math.cos(math.rad(deg)), math.sin(math.rad(deg))
return Vector3.new(v.X * c - v.Z * sn, 0, v.X * sn + v.Z * c)
end
-- satu ray datar; permukaan yang mirip lantai/tanjakan (normal naik) TIDAK dianggap tembok
local function castFlat(o, dir, maxD)
local r = workspace:Raycast(o, dir * maxD, rayParams)
if r and r.Normal.Y < 0.5 then
return (r.Position - o).Magnitude, r.Normal
end
return maxD, nil
end
local CENTER_Y = { 0.8, -0.2, -1.2 }
local SIDE_OFFS = { 1.0, -1.0, 1.8, -1.8 }
local SIDE_Y = Vector3.new(0, -0.2, 0)
-- jarak bebas tembok: 3 tinggi di tengah + 4 ray samping (badan + margin)
local function wallDist(origin, dir, maxD)
local right = dir:Cross(UP)
right = right.Magnitude > 0.001 and right.Unit or Vector3.zero
local best, nrm = maxD, nil
for _, y in ipairs(CENTER_Y) do
local d, n = castFlat(origin + Vector3.new(0, y, 0), dir, maxD)
if d < best then
best, nrm = d, n
end
end
for _, off in ipairs(SIDE_OFFS) do
local d, n = castFlat(origin + right * off + SIDE_Y, dir, maxD)
if d < best then
best, nrm = d, n
end
end
return best, nrm
end
local MAGS = { 0, 15, 30, 50, 70, 95, 125, 155, 180 }
-- cari arah bebas terdekat dari arah yang diinginkan; bias = sisi belok terakhir (anti bolak-balik)
-- return: arah, tanda sisi (0 = tidak belok), jarak tembok di arah asli
local function pickSmartDir(origin, wanted, look, bias)
local bestDir, bestScore, bestSign = nil, -math.huge, 0
local wDist = look
for _, m in ipairs(MAGS) do
local signs = (m == 0) and { 0 } or ((bias >= 0) and { 1, -1 } or { -1, 1 })
for _, sg in ipairs(signs) do
local d = (m == 0) and wanted or rotY(wanted, m * sg)
local dist = wallDist(origin, d, look)
if m == 0 then
wDist = dist
end
if dist >= look * 0.98 then
return d, sg, wDist
end
local score = dist / look * 2 - m / 180
if score > bestScore then
bestScore, bestDir, bestSign = score, d, sg
end
end
end
return bestDir or wanted, bestSign, wDist
end
-- pathfinding roblox: dipakai saat killer tidak terlihat langsung (terhalang tembok)
local pathState = { wps = nil, idx = 1, at = 0, busy = false }
local function requestPath(from, to)
if pathState.busy then
return
end
pathState.busy = true
pathState.at = os.clock()
task.spawn(function()
local ok = pcall(function()
local service = game:GetService("PathfindingService")
local best, bestLen = nil, math.huge
-- wide agent first (safer); the slim one only wins when it is clearly shorter (tight doors, corners)
for _, radius in ipairs({ 2.2, 1.4 }) do
local path = service:CreatePath({
AgentRadius = radius,
AgentHeight = 5.5,
AgentCanJump = false,
AgentCanClimb = false,
WaypointSpacing = 3,
})
path:ComputeAsync(from, to)
if path.Status == Enum.PathStatus.Success then
local wps = path:GetWaypoints()
local len = 0
for i = 2, #wps do
len = len + (wps[i].Position - wps[i - 1].Position).Magnitude
end
if len < bestLen * 0.92 then
best, bestLen = wps, len
end
end
end
pathState.wps = best
if best then
pathState.idx = 1
end
end)
if not ok then
pathState.wps = nil
end
pathState.busy = false
end)
end
local function pathTarget(myPos, kPos, now)
if (now - pathState.at) > 0.35 and not pathState.busy then
requestPath(myPos, kPos)
end
local w = pathState.wps
if not w or #w < 2 then
return nil
end
local i = pathState.idx
local feetY = myPos.Y - (pathState.floorOffset or 3)
while i < #w and flat(w[i].Position - myPos).Magnitude < (pathState.reachR or 4) and math.abs(w[i].Position.Y - feetY) < 4 do
i = i + 1
end
pathState.idx = i
local best = w[i].Position
for j = math.min(#w, i + 14), i + 1, -1 do
local to = flat(w[j].Position - myPos)
local d = to.Magnitude
-- di tangga jangan potong jalan: ikuti waypoint satu per satu
local level = true
for k = i, j do
if math.abs(w[k].Position.Y - w[i].Position.Y) >= 1.5 then
level = false
break
end
end
if d > 0.5 and level and wallDist(myPos, to.Unit, d) >= d then
best = w[j].Position
break
end
end
return best
end
pathState.frame = function(rv)
if rv.RelativeTo == Enum.ActuatorRelativeTo.Attachment0 and rv.Attachment0 then
return rv.Attachment0.WorldCFrame
elseif rv.RelativeTo == Enum.ActuatorRelativeTo.Attachment1 and rv.Attachment1 then
return rv.Attachment1.WorldCFrame
end
return nil
end
pathState.read = function(rv)
local v = rv.VectorVelocity
if rv.VelocityConstraintMode == Enum.VelocityConstraintMode.Line then
v = rv.LineDirection * rv.LineVelocity
end
local cf = pathState.frame(rv)
return cf and cf:VectorToWorldSpace(v) or v
end
pathState.write = function(rv, world)
local cf = pathState.frame(rv)
local v = cf and cf:VectorToObjectSpace(world) or world
if rv.VelocityConstraintMode == Enum.VelocityConstraintMode.Line then
if v.Magnitude > 0.01 then
rv.LineDirection = v.Unit
rv.LineVelocity = v.Magnitude
end
else
rv.VectorVelocity = v
end
end
local function findKillerTarget(myPos, speed)
local br, bd
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LocalPlayer then
local okK, isK = pcall(isKiller, pl)
if okK and isK then
local c = pl.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
local h = c and c:FindFirstChildWhichIsA("Humanoid")
if r and h and h.Health > 0 then
local d = (r.Position - myPos).Magnitude
if not bd or d < bd then
bd, br = d, r
end
end
end
end
end
if not br then
return nil, nil
end
local lead = math.clamp(bd / math.max(speed, 1), 0, 0.5)
local v = br.AssemblyLinearVelocity
return br.Position + flat(v) * lead, bd
end
-- source: decompiled RiotShieldClient / RiotShieldHitbox. The game keeps its own heading, reads
-- Humanoid.MoveDirection in its "Rush" render step (priority Character + 1) and turns at
-- clamp(angle / 30 deg, -1, 1) * (3.5 .. 2 rad/s). So we steer by feeding MoveDirection just before it:
-- velocity, rotation and the game's own wall probe then all agree.
local PROBE_SIZE = Vector3.new(2.6, 1.5, 1.75) -- game probe is 1.25 wide; widened as safety margin
local STEPS, STEP_S = 10, 0.15
local TURN_FULL = math.rad(30)
local CANDIDATES = {
{ -1 }, { -0.6 }, { -0.3 }, { 0 }, { 0.3 }, { 0.6 }, { 1 },
{ 1, 0.45 }, { -1, 0.45 },
-- belok lalu balas belok: tikungan tangga dan masuk pintu dari samping
{ 1, 0.45, -1 }, { -1, 0.45, 1 }, { 0.6, 0.6, -0.6 }, { -0.6, 0.6, 0.6 },
}
local function turn(h, a)
local c, s = math.cos(a), math.sin(a)
return Vector3.new(h.X * c - h.Z * s, 0, h.X * s + h.Z * c)
end
-- tinggi undakan maksimum per ~1.3 stud yang masih dianggap bisa dinaiki (belum dikalibrasi)
pathState.MAX_RISE = 2.2
pathState.cache = {}
pathState.floorY = function(at)
local key = Vector3.new(math.floor(at.X + 0.5), math.floor(at.Y + 0.5), math.floor(at.Z + 0.5))
local cached = pathState.cache[key]
if cached ~= nil then
return cached or nil
end
local hit = workspace:Raycast(at, Vector3.new(0, -14, 0), rayParams)
if hit and hit.Instance.CollisionGroup ~= "Debris" then
pathState.cache[key] = hit.Position.Y
return hit.Position.Y
end
pathState.cache[key] = false
return nil
end
-- simulate one steering command with the game's turn rate; returns free time and the pose at ~0.45 s.
-- The probe follows the floor, so stairs and ramps are not reported as walls.
local function rollout(pos, heading, speed, rate, cmd, reach)
local u, hold, after = cmd[1], cmd[2], cmd[3]
local p, h = pos, heading
local midP, midH = pos, heading
local off = pathState.floorOffset or 3
local from = p + h * reach
local y = pos.Y
local subs = math.max(1, math.ceil(speed * STEP_S / 1.6))
for i = 1, STEPS do
local t = i * STEP_S
if not hold or t <= hold then
h = turn(h, u * rate * STEP_S)
elseif after then
h = turn(h, after * rate * STEP_S)
end
for _ = 1, subs do
p = p + h * (speed * STEP_S / subs)
local ahead = p + h * reach
local floor = pathState.floorY(Vector3.new(ahead.X, y, ahead.Z))
if floor then
if floor - (y - off) > pathState.MAX_RISE then
return (i - 1) * STEP_S, midP, midH, p
end
y = floor + off
end
local to = Vector3.new(ahead.X, y, ahead.Z)
local hit = workspace:Blockcast(CFrame.lookAt(from, from + h), pathState.probe or PROBE_SIZE, to - from, rayParams)
if hit and not hit.Instance:IsA("Terrain") and hit.Instance.CollisionGroup ~= "Debris" then
return (i - 1) * STEP_S, midP, midH, p
end
from = to
p = Vector3.new(p.X, y, p.Z)
end
if i == 3 then
midP, midH = p, h
end
end
return STEPS * STEP_S, midP, midH, p
end
local plan = { at = 0, u = 0, t0 = 0, active = false, logAt = 0 }
local function steer()
if Crown.IsPremium ~= true or Crown.Settings["Riot Shield_Enabled"] ~= true or isKiller(LocalPlayer) then
return
end
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildWhichIsA("Humanoid")
local rv = hrp and hrp:FindFirstChild("RushVelocity")
if not (hum and rv and rv:IsA("LinearVelocity")) then
plan.active = false
return
end
local speed = flat(rv.VectorVelocity).Magnitude
if speed < 1 then
return
end
local now = os.clock()
pathState.reachR = math.clamp(speed * 0.25, 4, 6)
if not plan.active then
plan.active, plan.t0, plan.u, plan.at = true, now, 0, 0
end
local mode = tostring(Crown.Settings["Riot Shield_Steer Mode"] or "Manual")
local smartOn = isSettingActive("Riot Shield", "Smart Path") ~= false
local enhanced = isSettingActive("Riot Shield", "Enhanced Steering") ~= false
local follow, flee = mode == "Follow Killer", mode == "Flee Killer"
if not (follow or flee or smartOn) or not enhanced then
return -- the player's own input reaches the game untouched
end
local heading = flat(hrp.CFrame.LookVector)
if heading.Magnitude < 0.01 then
return
end
heading = heading.Unit
local input = flat(hum.MoveDirection)
local pos = hrp.Position
if now - plan.at >= 0.08 then
plan.at = now
ensureFilter(char, now)
local goal, goalDir = nil, nil
local floorNow = pathState.floorY(pos)
if floorNow then
pathState.floorOffset = math.clamp(pos.Y - floorNow, 2, 5)
end
if follow or flee then
local kPos = findKillerTarget(pos, speed)
if kPos then
if follow then
local to = flat(kPos - pos)
goal = kPos
-- beda lantai juga pakai pathfinding, supaya lewat tangga dan tidak lari ke bawah killer
if to.Magnitude > 1 and (math.abs(kPos.Y - pos.Y) > 4 or wallDist(pos, to.Unit, to.Magnitude) < to.Magnitude - 1) then
goal = pathTarget(pos, kPos, now) or kPos
end
else
goal = pos + flat(pos - kPos)
end
end
end
if not goal then
goalDir = input.Magnitude > 0.2 and input.Unit or heading
end
local rate = 3.5 - 1.5 * math.clamp((now - plan.t0) / 4, 0, 1)
if speed > 17.5 then
rate = 2
end
local reach = hrp.Size.Z * 0.5 + 1.75 * 0.5 - 0.5
local best, bestScore, bestFree = 0, -math.huge, 0
table.clear(pathState.cache)
-- pass 1 pakai probe lebar (aman); kalau semua arah mentok (pintu/tangga sempit), pass 2 probe ramping
for pass = 1, 2 do
pathState.probe = pass == 2 and Vector3.new(1.45, 1.5, 1.75) or nil
best, bestScore, bestFree = 0, -math.huge, 0
for _, cmd in ipairs(CANDIDATES) do
local free, midP, midH, endP = rollout(pos, heading, speed, rate, cmd, reach)
local want = goalDir
local progress = 0
if goal then
local d = flat(goal - midP)
want = d.Magnitude > 0.5 and d.Unit or midH
-- seberapa jauh mendekati tujuan, tinggi ikut dihitung (naik tangga = maju)
progress = math.clamp(((goal - pos).Magnitude - (goal - endP).Magnitude) / (speed * STEPS * STEP_S), -1, 1)
end
-- staying off walls outranks pointing at the goal
local score = free * 10 + midH:Dot(want) + progress * 0.8 - math.abs(cmd[1] - plan.u) * 0.05
if score > bestScore then
best, bestScore, bestFree = cmd[1], score, free
end
end
if bestFree >= 0.45 then
break
end
end
pathState.probe = nil
plan.u = best
if now - plan.logAt > 2 then
plan.logAt = now
print(("[RICK-Shield] mode=%s speed=%.1f steer=%.1f wallFree=%.2fs goal=%s y=%.1f"):format(mode, speed, best, bestFree, tostring(goal ~= nil), pos.Y))
end
end
if math.abs(plan.u) < 0.16 then
hum:Move(heading, false) -- hold course
else
hum:Move(turn(heading, plan.u * TURN_FULL), false)
end
end
pcall(function()
RunService:UnbindFromRenderStep("CrownShieldSteer")
end)
RunService:BindToRenderStep("CrownShieldSteer", Enum.RenderPriority.Character.Value, function()
if Crown._Unloaded then
RunService:UnbindFromRenderStep("CrownShieldSteer")
return
end
pcall(steer)
end)
-- speed multiplier: the game rewrites the velocity every render step, so scaling here does not stack
local shieldConn = RunService.PreSimulation:Connect(function()
if Crown.IsPremium ~= true or Crown.Settings["Riot Shield_Enabled"] ~= true or isKiller(LocalPlayer) then
return
end
local mult = math.clamp(tonumber(Crown.Settings["Riot Shield_Rush Speed Multiplier"]) or 1, 1, 1.2)
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local rv = hrp and hrp:FindFirstChild("RushVelocity")
if mult > 1.001 and rv and rv:IsA("LinearVelocity") then
rv.VectorVelocity = rv.VectorVelocity * mult
end
end)
table.insert(Crown.Connections, shieldConn)
function Crown.ToggleRiotShield(state)
if state == true and Crown.IsPremium ~= true then
toastMsg("Premium Required", "Riot Shield is exclusive to Premium tier users.", "warning")
return
end
setOpt("Riot Shield_Enabled", state)
end
-- keybind toggle (PC)
do
local keyConn = UserInputService.InputBegan:Connect(function(input, processed)
if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then
return
end
local want = tostring(Crown.Settings["Riot Shield_Toggle Key"] or "None")
if want ~= "None" and input.KeyCode.Name == want then
if isKiller(LocalPlayer) then
return
end
Crown.ToggleRiotShield(not (Crown.Settings["Riot Shield_Enabled"] == true))
end
end)
table.insert(Crown.Connections, keyConn)
end
end
function Crown.InitAbyssDodge()
return Crown._RunMod("InitAbyssDodge", function()
return { Camera = Camera, Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunService, isKiller = isKiller, isSettingActive = isSettingActive }
end)()
end
function Crown.InitHellHands()
return Crown._RunMod("InitHellHands", function()
return { Crown = Crown }
end)()
end
function Crown.InitVeilSpearFx()
return Crown._RunMod("InitVeilSpearFx", function()
return { Crown = Crown, RunService = RunService }
end)()
end
function Crown.InitSpearEngine()
return Crown._RunMod("InitSpearEngine", function()
return { Camera = Camera, CollectionService = CollectionService, Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunService, ScreenGui = ScreenGui, getKillerArchetype = getKillerArchetype, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isSettingActive = isSettingActive }
end)()
end
local function __RICK43_SCOPE_ENGINE()
do
local _dH = getgenv ( )
if type ( _G . HRSilentSpearStandaloneUnload ) == "function" then pcall ( _G . HRSilentSpearStandaloneUnload )
end
do
local _dI = game : GetService ( "Players" )
local _dJ = game : GetService ( "UserInputService" )
local _dK = game : GetService ( "RunService" )
local _dL = game : GetService ( "ReplicatedStorage" )
local _dM = _dI . LocalPlayer
local _dN = "HR"
local _dO = ( getgenv and getgenv ( ) ) or _G
local _dP = _dO . HRSilentSpearV4 or { Installed = { } } _dO . HRSilentSpearV4 = _dP _dP . Installed = _dP . Installed or { } _dP . Enabled = false _dP . FOV = 240 _dP . MaxRange = 500 _dP . FovAim = true _dP . ShowAimFOV = true _dP . SpearSpeed = 180 _dP . SpeedCap = 300 _dP . SpeedOverride = false _dP . Drop = 0.5 _dP . Predict = true _dP . PredictScale = 1 _dP . Visuals = true _dP . Priority = "Nearest" _dP . Dead = false _dP . CurPart , _dP . CurPoint , _dP . CurOrigin = nil , nil , nil _dP . TargetChar = nil
local _dQ = { SpawnOffset = 3 , MinChargeTime = 0.3 , FullChargeTime = 1 , YVelClamp = 14 , VelMagCap = 32 , }
local _dS = newcclosure or function ( _dR )
return _dR
end
local function _dT ( )
local _dU = math . max ( 0 , tonumber ( workspace . Gravity ) or 196.2 )
return Vector3 . new ( 0 , - _dU * math . clamp ( tonumber ( _dP . Drop ) or 0.5 , 0 , 1.5 ) , 0 )
end
local function _dV ( )
local _dW , _dX = pcall ( function ( )
return _dM : GetNetworkPing ( )
end
)
if _dW and type ( _dX ) == "number" and _dX > 0 then
return math . clamp ( _dX * 0.5 , 0 , 0.25 )
end
return 0.035
end
local function _dY ( _dZ )
return Vector3 . new ( _dZ . X , math . clamp ( _dZ . Y , - _dQ . YVelClamp , _dQ . YVelClamp ) , _dZ . Z )
end
local function _ea ( _eb )
local _ec = _dI : GetPlayerFromCharacter ( _eb )
if _ec and _ec . Team and _ec . Team . Name == "Killer" then
return true
end
if _eb : GetAttribute ( "Role" ) == "Killer" then
return true
end
if _eb : GetAttribute ( "IsKiller" ) == true then
return true
end
return false
end
local function _ed ( _ee )
if not _ee then
return false
end
local _ef = _ee : GetAttribute ( "MorphedKiller" )
if _ef == "Veil" or _ee : GetAttribute ( "Veil" ) == true then
return true
end
if _ee : GetAttribute ( "spearmode" ) == true then
return true
end
if _ee : GetAttribute ( "VeilSpearEquipped" ) == true then
return true
end
local _eg = _ee : FindFirstChild ( "Spear" )
if _eg then
local _eh = _eg : FindFirstChild ( "Spear" )
if _eh and _eh : IsA ( "BasePart" ) then
return _eh . Transparency < 0.5
end
return true
end
return false
end
local function _ei ( _ej )
if not _ej then
return false
end
if _ej : GetAttribute ( "special" ) == true or _ej : GetAttribute ( "Aura" ) == true then
return true
end
return _ej : FindFirstChild ( "Aura" ) ~= nil
end
local _ek = setmetatable ( { } , { __mode = "k" } )
local function _el ( _em , _en )
local _eo = tick ( )
local _ep = _ek [ _em ]
local _eq
if _ep and _ep . lastPos and _eo - _ep . time > 0.001 and _eo - _ep . time < 0.5 then _eq = ( _en . Position - _ep . lastPos ) / ( _eo - _ep . time )
local _er = _en . AssemblyLinearVelocity or Vector3 . zero
if _eq . Magnitude > 60 then _eq = _er
end
local _es = _ep . velocity : Lerp ( _eq , 0.5 )
if _es . Magnitude > _dQ . VelMagCap then _es = _es . Unit * _dQ . VelMagCap
end
_ek [ _em ] = { velocity = _es , time = _eo , lastPos = _en . Position }
return _es
end
_eq = _en . AssemblyLinearVelocity or Vector3 . zero
if _eq . Magnitude > _dQ . VelMagCap then _eq = _eq . Unit * _dQ . VelMagCap
end
_ek [ _em ] = { velocity = _eq , time = _eo , lastPos = _en . Position }
return _eq
end
local _et = { char = nil , samples = { } }
local function _eu ( _ev , _ew )
local _ex = os . clock ( )
if _et . char ~= _ev then _et . char , _et . samples = _ev , { }
end
local _ey = _et . samples _ey [ # _ey + 1 ] = { t = _ex , p = _ew . Position }
while # _ey > 2 and _ex - _ey [ 1 ] . t > 0.32
do table . remove ( _ey , 1 )
end
end
local function _ez ( _eA , _eB )
local _eC = _eA [ # _eA ]
local _eD = _eA [ 1 ]
for _eE = # _eA , 1 , - 1
do
if _eC . t - _eA [ _eE ] . t >= _eB then _eD = _eA [ _eE ] ;
break
end
end
local _eF = _eC . t - _eD . t
if _eF < 0.04 then
return nil
end
return ( _eC . p - _eD . p ) / _eF
end
local function _eG ( _eH , _eI )
local _eJ = _eI . AssemblyLinearVelocity or Vector3 . zero
local _eK = Vector3 . new ( _eJ . X , 0 , _eJ . Z )
local _eL = _et . samples
if _et . char == _eH and # _eL >= 4 then
local _eM = _ez ( _eL , 0.30 )
local _eN = _ez ( _eL , 0.14 )
local _eO = _ez ( _eL , 0.10 ) or _eN
if _eM and _eN and _eO then
local _eP = Vector3 . new ( _eM . X , 0 , _eM . Z )
local _eQ = Vector3 . new ( _eN . X , 0 , _eN . Z )
local _eR = Vector3 . new ( _eO . X , 0 , _eO . Z )
local _eS = false
local _eT = _eH : FindFirstChildOfClass ( "Humanoid" )
if _eT then pcall ( function ( ) _eS = _eT . MoveDirection . Magnitude < 0.05
end
)
end
local _eU
if _eR . Magnitude < 1.2 and _eK . Magnitude < 2 then _eU = Vector3 . zero
elseif
_eS and _eQ . Magnitude < 4 and _eK . Magnitude < 4 then _eU = Vector3 . zero
elseif
_eQ . Magnitude < _eP . Magnitude * 0.45 and _eK . Magnitude < _eP . Magnitude * 0.6 then _eU = ( _eO + _eJ ) * 0.5
else
local _eV = 1
if _eP . Magnitude > 1 and _eQ . Magnitude > 1 then _eV = _eP . Unit : Dot ( _eQ . Unit )
end
if _eV < 0.5 and _eK . Magnitude > 1 and _eQ . Unit : Dot ( _eK . Unit ) > 0.5 then _eU = ( _eO + _eJ ) * 0.5
else
_eU = _eM * 0.3 + _eN * 0.7
if _eK . Magnitude > 2 then _eU = _eU * 0.6 + _eJ * 0.4
end
end
end
local _v3air = false
if _eT then pcall ( function ( ) local _v3st = _eT : GetState ( ) _v3air = ( _v3st == Enum . HumanoidStateType . Freefall or _v3st == Enum . HumanoidStateType . Jumping ) end ) end
if ( not _v3air ) and math . abs ( _eN . Y ) > 6 then _v3air = true end
if _v3air then
local _v3vy = _eN . Y
if math . abs ( _v3vy ) < 1.5 then _v3vy = _eM . Y end
_eU = Vector3 . new ( _eU . X , math . clamp ( _v3vy , - _dQ . YVelClamp , _dQ . YVelClamp ) , _eU . Z )
end
if _eU . Magnitude > _dQ . VelMagCap then _eU = _eU . Unit * _dQ . VelMagCap
end
return _eU
end
end
local _eW = _eJ
if _eW . Magnitude > _dQ . VelMagCap then _eW = _eW . Unit * _dQ . VelMagCap
end
return _eW
end
local _spRP = RaycastParams . new ( )
_spRP . FilterType = Enum . RaycastFilterType . Exclude
_spRP . IgnoreWater = true
local _spCache = setmetatable ( { } , { __mode = "k" } )
local function _spAlt ( _c , _hrp , _origin , _cur )
local _n = os . clock ( )
local _o = _spCache [ _c ]
if _o and _n - _o . t < 0.15 then
return _o . off and ( _hrp . Position + _o . off ) or nil
end
local _off = false
pcall ( function ( )
local _ex = { }
for _ , _pl in ipairs ( _dI : GetPlayers ( ) ) do
if _pl . Character then table . insert ( _ex , _pl . Character ) end
end
_spRP . FilterDescendantsInstances = _ex
local function _clear ( _p )
return workspace : Raycast ( _origin , _p - _origin , _spRP ) == nil
end
if _clear ( _cur ) then
return
end
local _tor = _c : FindFirstChild ( "UpperTorso" ) or _c : FindFirstChild ( "Torso" )
local _hd = _c : FindFirstChild ( "Head" )
local _cands = { }
if _tor and _tor : IsA ( "BasePart" ) then table . insert ( _cands , _tor . Position ) end
if _hd and _hd : IsA ( "BasePart" ) then table . insert ( _cands , _hd . Position ) end
table . insert ( _cands , _hrp . Position - Vector3 . new ( 0 , 1.6 , 0 ) )
for _ , _p in ipairs ( _cands ) do
if _clear ( _p ) then
_off = _p - _hrp . Position
return
end
end
end
)
_spCache [ _c ] = { t = _n , off = _off }
return _off and ( _hrp . Position + _off ) or nil
end
local function _eX ( _eY , _eZ , _fa , _faSpd ) if type ( _dP . MoonSolve ) == "function" then local _mA , _mB , _mC , _mD = _dP . MoonSolve ( _eY , _eZ , _fa , _faSpd ) if _mA then return _mA , _mB , _mC , _mD end end if _dP . LongRange == true and type ( _dP . LongRangeSolve ) == "function" then return _dP . LongRangeSolve ( _eY , _eZ , _fa , _faSpd ) end
local _fb = _eY and _eY : FindFirstChild ( "HumanoidRootPart" )
if not _fb then
return nil
end
local _fc = ( _fb . Position - _eZ ) . Magnitude
local _fd = math . clamp ( ( _fc - 40 ) / 40 , 0 , 1 )
local _fe = math . clamp ( tonumber ( _dP . SpearSpeed ) or 180 , 60 , tonumber ( _dP . SpeedCap ) or 300 )
local _ff = ( _fe > 180 ) and _fe or math . min ( _ei ( _dM . Character ) and 170 or 150 , _fe )
local _fg = _fe + ( _ff - _fe ) * _fd
local _fh = ( 0.85 + ( 1.5 - 0.85 ) * _fd ) * math . clamp ( tonumber ( _dP . PredictScale ) or 1 , 0 , 3 )
local _fi
if type ( _faSpd ) == "number" and _faSpd > 1 then _fi = math . clamp ( _faSpd , 1 , 180 ) else _fi = math . clamp ( ( _fa or _dQ . FullChargeTime ) * _fg , 1 , _fg ) end
if _dP . SpeedOverride == true then local _fr0 = ( type ( _faSpd ) == "number" and _faSpd > 1 ) and math . clamp ( _faSpd / 180 , 0.05 , 1 ) or math . clamp ( ( _fa or _dQ . FullChargeTime ) / math . max ( _dQ . FullChargeTime , 0.01 ) , 0.05 , 1 ) _fi = math . clamp ( _fr0 * _fg , 1 , tonumber ( _dP . SpeedCap ) or 300 ) end
local _fj = _dT ( )
local _fk = math . abs ( _fj . Y )
local _fl = _dV ( ) + 0.03 + 0.13 * _fd
local _fm = _fb . Position + Vector3 . new ( 0 , 0.2 , 0 )
if _fc > 100 then
local _fn = _eY : FindFirstChild ( "Head" )
if _fn and _fn : IsA ( "BasePart" ) then _fm = _fn . Position
end
end
do
local _spA = _spAlt ( _eY , _fb , _eZ , _fm )
if _spA then _fm = _spA end
end
local _fo = _dY ( _eG ( _eY , _fb ) ) * _fh
if _dP . Predict == false then _fo = Vector3 . zero
end
local _fp = ( _fm + _fo * _fl ) - _eZ
local _fq = math . max ( 0.04 , _fp . Magnitude / _fi )
local _fr = true
for _fs = 1 , 8
do
local _ft = _fm + _fo * ( _fq + _fl )
local _fu = _ft - _eZ
local _fv = Vector3 . new ( _fu . X , 0 , _fu . Z ) . Magnitude
local _fw = _fu . Y
local _fx = 0.25 * _fk * _fk
local _fy = _fw * _fk - _fi * _fi
local _fz = _fv * _fv + _fw * _fw
local _fA = _fy * _fy - 4 * _fx * _fz
if _fk < 0.001 then _fq = math . max ( 0.04 , _fu . Magnitude / _fi )
elseif
_fA >= 0 then
local _fB = ( - _fy - math . sqrt ( _fA ) ) / ( 2 * _fx )
if _fB > 0 then _fq = math . sqrt ( _fB )
else
_fq = math . max ( 0.04 , _fu . Magnitude / _fi )
end
else
_fr = false _fq = math . max ( 0.04 , _fu . Magnitude / _fi )
break
end
end
local _fC = _fm + _fo * ( _fq + _fl )
local _fD = _fC - _eZ
if not _fr and _fk > 0.001 then
local _fE = Vector3 . new ( _fD . X , 0 , _fD . Z )
local _fF = _fE . Magnitude > 1e-3 and _fE . Unit or Vector3 . new ( 0 , 0 , - 1 )
local _fG = _fi * _fi - 2 * _fk * _fD . Y
local _fH = _fG > 0 and math . atan ( _fi / math . sqrt ( _fG ) ) or math . rad ( 45 )
local _fI = ( _fF * math . cos ( _fH ) + Vector3 . new ( 0 , math . sin ( _fH ) , 0 ) ) . Unit
return _fI , _fI * _fi , _fi , _fC
end
local _fJ = ( _fD - 0.5 * _fj * _fq * _fq ) / _fq
return _fJ . Unit , _fJ , _fi , _fC
end
local _vC = setmetatable ( { } , { __mode = "k" } )
local _vP = RaycastParams . new ( )
_vP . FilterType = Enum . RaycastFilterType . Exclude
_vP . IgnoreWater = true
local function _vL ( _vM , _vN , _vO )
local _vQ = _vC [ _vN ]
local _vR = os . clock ( )
if _vQ and ( _vR - _vQ . t ) < 0.2 then return _vQ . v end
local _vS = true
pcall ( function ( )
local _vT = { }
for _vU , _vV in ipairs ( _dI : GetPlayers ( ) ) do
if _vV . Character then table . insert ( _vT , _vV . Character ) end
end
_vP . FilterDescendantsInstances = _vT
local _vW = _vM and workspace : Raycast ( _vM . CFrame . Position , _vO - _vM . CFrame . Position , _vP )
_vS = ( _vW == nil )
end )
_vC [ _vN ] = { t = _vR , v = _vS }
return _vS
end
local function _fK ( )
local _fL = { }
local _fM = workspace . CurrentCamera
if not _fM then
return _fL
end
local _fN = _fM . ViewportSize / 2
local _fO = _dM . Character
local _fP = _fO and _fO : FindFirstChild ( "HumanoidRootPart" )
if not _fP then
return _fL
end
for _fQ , _fR in ipairs ( _dI : GetPlayers ( ) )
do
if _fR ~= _dM and _fR . Character and _fR . Character ~= _fO then
local _fS = _fR . Character
if not _ea ( _fS ) then
local _fT = _fS : FindFirstChildOfClass ( "Humanoid" )
local _fU = _fS : FindFirstChild ( "HumanoidRootPart" )
if _fT and _fT . Health > 0 and _fU and not _fS : GetAttribute ( "Immobile" ) and not _fS : GetAttribute ( "IsHooked" ) and not _fS : GetAttribute ( "Knocked" ) then
local _fV = ( _fU . Position - _fP . Position ) . Magnitude
if _fV <= _dP . MaxRange then
local _fW , _fX = _fM : WorldToViewportPoint ( _fU . Position )
if _dP . Full360 or ( _fX and _fW . Z > 0 ) then
local _fY = ( Vector2 . new ( _fW . X , _fW . Y ) - _fN ) . Magnitude
if _dP . Full360 or ( not _dP . FovAim ) or _fY <= _dP . FOV then table . insert ( _fL , { char = _fS , hrp = _fU , hum = _fT , px = _fY , dist = _fV , health = _fT . Health , vis = _vL ( _fM , _fS , _fU . Position ) , } )
end
end
end
end
end
end
end
return _fL
end
local function _fZ ( _ga )
if # _ga == 0 then
return nil
end
local _gzA , _gzB = { } , { }
for _gzC , _gzD in ipairs ( _ga ) do
if _gzD . vis then table . insert ( _gzA , _gzD ) else table . insert ( _gzB , _gzD ) end
end
if # _gzA > 0 then _ga = _gzA else _ga = _gzB end
local _gb = tostring ( _dP . Priority or "Nearest" )
if _gb == "Crosshair" then
table . sort ( _ga , function ( _cA , _cB )
if math . abs ( _cA . px - _cB . px ) > 1 then
return _cA . px < _cB . px
end
return _cA . dist < _cB . dist
end
)
local _cP = _dP . TargetChar
if _cP and _ga [ 1 ] and _ga [ 1 ] . char ~= _cP then
for _ , _cE in ipairs ( _ga ) do
if _cE . char == _cP then
if _cE . px <= _ga [ 1 ] . px + 35 then
return _cE
end
break
end
end
end
return _ga [ 1 ]
end
if _gb == "Furthest" then table . sort ( _ga , function ( _gc , _gd )
return _gc . dist > _gd . dist
end
)
elseif
_gb == "Injured" or _gb == "NearestInjured" then table . sort ( _ga , function ( _ge , _gf )
if _ge . health ~= _gf . health then
return _ge . health < _gf . health
end
return _ge . dist < _gf . dist
end
)
elseif
_gb == "Healed" or _gb == "NearestHealed" then table . sort ( _ga , function ( _gg , _gh )
if _gg . health ~= _gh . health then
return _gg . health > _gh . health
end
return _gg . dist < _gh . dist
end
)
elseif
_gb == "FurthestInjured" then table . sort ( _ga , function ( _gi , _gj )
if _gi . health ~= _gj . health then
return _gi . health < _gj . health
end
return _gi . dist > _gj . dist
end
)
elseif
_gb == "FurthestHealed" then table . sort ( _ga , function ( _gk , _gl )
if _gk . health ~= _gl . health then
return _gk . health > _gl . health
end
return _gk . dist > _gl . dist
end
)
else
table . sort ( _ga , function ( _gm , _gn )
return _gm . dist < _gn . dist
end
)
end
local _stCur = _dP . TargetChar
if _stCur and _ga [ 1 ] and _ga [ 1 ] . char ~= _stCur then
for _ , _stE in ipairs ( _ga ) do
if _stE . char == _stCur then
local _stTop = _ga [ 1 ]
local _stKeep = ( os . clock ( ) - ( _dP . _lockAt or 0 ) ) < 0.35
if not _stKeep then
if _gb == "Nearest" or _gb == "Furthest" then
_stKeep = math . abs ( _stE . dist - _stTop . dist ) < math . max ( 6 , _stTop . dist * 0.12 )
else
_stKeep = math . abs ( _stE . health - _stTop . health ) < 10
end
end
if _stKeep then
return _stE
end
break
end
end
end
if _ga [ 1 ] and _ga [ 1 ] . char ~= _dP . TargetChar then _dP . _lockAt = os . clock ( )
end
return _ga [ 1 ]
end
local _go , _gp , _gq = nil , nil , false
local function _gr ( )
local _gs = _dM . Character
local _gt = _gs and _gs : FindFirstChild ( "Animations" )
if not _gt then
return
end
if type ( getgc ) ~= "function" or type ( getupvalues ) ~= "function" then
return
end
if _gp ~= _gt then _gp , _go , _gq = _gt , nil , false
end
if _go or _gq then
return
end
_gq = true pcall ( function ( )
for _gu , _gv in ipairs ( getgc ( ) )
do
if type ( _gv ) == "function" and ( not islclosure or islclosure ( _gv ) ) then
if debug . info ( _gv , "n" ) == "endAttack" and getfenv ( _gv ) . script == _gt then _go = _gv
break
end
end
end
end
)
end
local function _gw ( )
local _gwA , _gwB = false , nil
if type ( _dP . HRCharge ) == "function" then _gwA , _gwB = pcall ( _dP . HRCharge ) end
if not _go then
if _gwA and type ( _gwB ) == "number" and _gwB > 0 then
return math . max ( _dQ . MinChargeTime , _gwB )
end
return _dQ . FullChargeTime
end
local _gx , _gy = pcall ( getupvalues , _go )
if _gx and _gy then
local _gz = _gy [ 2 ] == true
local _gA = tonumber ( _gy [ 9 ] ) or 0 if _gz and _gA > 0 then
return math . max ( _dQ . MinChargeTime , workspace : GetServerTimeNow ( ) - _gA )
end
end
if _gwA and type ( _gwB ) == "number" and _gwB > 0 then
return math . max ( _dQ . MinChargeTime , _gwB )
end
return _dQ . FullChargeTime
end
task . spawn ( function ( )
while not _dP . Dead
do
if _dP . Enabled then pcall ( _gr )
end
task . wait ( 0.5 )
end
end
)
local _gB = nil task . spawn ( function ( )
for _gC = 1 , 40
do
if _dP . Dead or _gB then
return
end
pcall ( function ( )
local _gD = _dL : FindFirstChild ( "Modules" )
local _gE = _gD and _gD : FindFirstChild ( "World" )
local _gF = _gE and _gE : FindFirstChild ( "ProjectileVisualsClient" )
if _gF and _gF : IsA ( "ModuleScript" ) then
local _gG = require ( _gF )
if _gG and type ( _gG . viewDelay ) == "function" then _gB = _gG . viewDelay
end
end
end
) task . wait ( 0.25 )
end
end
)
local _gH = 1.5
local function _gI ( _gJ , _gK , _gL )
if not _dP . Visuals then
return
end
if typeof ( _gJ ) ~= "Vector3" or typeof ( _gK ) ~= "Vector3" or _gK . Magnitude < 0.01 then
return
end
_gL = tonumber ( _gL ) or 180 task . spawn ( function ( )
local _gM = _dT ( )
local _gN = _gK . Unit * _gL
local _gO = RaycastParams . new ( ) _gO . FilterType = Enum . RaycastFilterType . Exclude
local _gP = { }
if _dM . Character then table . insert ( _gP , _dM . Character )
end
_gO . FilterDescendantsInstances = _gP
local _gQ = { _gJ }
local _gR = _gJ
local _gS , _gT = 48 , 0.035
for _gU = 1 , _gS
do
local _gV = _gU * _gT
local _gW = _gJ + _gN * _gV + 0.5 * _gM * _gV * _gV
local _gX = _gW - _gR
local _gY = false
if _gX . Magnitude > 0.01 then
local _gZ = workspace : Raycast ( _gR , _gX , _gO )
if _gZ then _gW = _gZ . Position ; _gY = true
end
end
table . insert ( _gQ , _gW ) _gR = _gW
if _gY then
break
end
end
if # _gQ < 2 then
return
end
local _ha = Instance . new ( "Folder" ) _ha . Name = "KINON_SpearTrail" _ha . Parent = workspace
local _hb = workspace . Terrain
local _hc , _hd = { } , { }
for _he , _hf in ipairs ( _gQ )
do
local _hg = Instance . new ( "Attachment" ) _hg . Parent = _hb _hg . WorldPosition = _hf _hc [ _he ] = _hg
end
local _hh = # _gQ - 1
for _hi = 1 , _hh
do
local _hj = Instance . new ( "Beam" ) _hj . Attachment0 , _hj . Attachment1 = _hc [ _hi ] , _hc [ _hi + 1 ] _hj . Color = ColorSequence . new ( Color3 . fromRGB ( 168 , 85 , 247 ) ) _hj . LightEmission = 1 _hj . LightInfluence = 0 _hj . FaceCamera = true _hj . Segments = 1 _hj . Width0 = 0.5 * ( 1 - 0.5 * ( _hi - 1 ) / _hh ) _hj . Width1 = 0.5 * ( 1 - 0.5 * _hi / _hh ) _hj . Transparency = NumberSequence . new ( 0.05 ) _hj . Parent = _ha _hd [ _hi ] = _hj
end
local _hk = os . clock ( )
while _ha . Parent and not _dP . Dead
do
local _hl = ( os . clock ( ) - _hk ) / _gH
if _hl >= 1 then
break
end
local _hm = NumberSequence . new ( 0.05 + _hl * 0.95 )
for _hn , _ho in ipairs ( _hd )
do _ho . Transparency = _hm
end
_dK . Heartbeat : Wait ( )
end
if _ha . Parent then _ha : Destroy ( )
end
for _hp , _hq in ipairs ( _hc )
do _hq : Destroy ( )
end
end
)
end
local function _hr ( _hs , _ht , _hu , _hv ) _hs . Origin = _ht _hs . Direction = _hu
if _hs . Velocity ~= nil then _hs . Velocity = _hu * _hv
end
if _gB then pcall ( function ( ) _hs . ViewDelay = _gB ( _ht , _hu )
end
)
end
end
_dP . NamecallHandler = function ( _hw , _hx , ... )
local _hy = getnamecallmethod ( )
if not _dP . Enabled or ( _hy ~= "FireServer" and _hy ~= "fireServer" ) then
return _hw ( _hx , ... )
end
local _hz = false pcall ( function ( ) _hz = typeof ( _hx ) == "Instance" and string . lower ( _hx . Name ) == "spearthrow"
end
)
if not _hz then
if setnamecallmethod then pcall ( setnamecallmethod , _hy )
end
return _hw ( _hx , ... )
end
if checkcaller and checkcaller ( ) then
if setnamecallmethod then pcall ( setnamecallmethod , _hy )
end
return _hw ( _hx , ... )
end
local _hA = table . pack ( ... )
local _hB , _hC , _hD pcall ( function ( )
local _hE = _dM . Character
if not _hE or not _ed ( _hE ) then
return
end
local _hF = workspace . CurrentCamera
if not _hF then
return
end
local _hG = type ( _hA [ 1 ] ) == "table" and _hA [ 1 ] or nil
if _hG and table . clone then local _okC , _copy = pcall ( table . clone , _hG ) if _okC then _hA [ 1 ] , _hG = _copy , _copy end end
local _hH
if _hG and typeof ( _hG . Origin ) == "Vector3" then _hH = _hG . Origin
elseif
typeof ( _hA [ 1 ] ) == "Vector3" and typeof ( _hA [ 2 ] ) == "Vector3" then _hH = _hA [ 1 ]
else
_hH = _hF . CFrame . Position + _hF . CFrame . LookVector * _dQ . SpawnOffset
end
local _hI = _gw ( )
local _hI2 = nil
if _hG and typeof ( _hG . Velocity ) == "Vector3" and _hG . Velocity . Magnitude > 1 then
_hI2 = math . clamp ( _hG . Velocity . Magnitude , 1 , 180 )
end
local _hJ = _dP . TargetChar
local _hK = false
if _hJ and _hJ . Parent then
local _hL , _hM , _hN = _eX ( _hJ , _hH , _hI , _hI2 )
if _hL then _hB , _hC , _hD = _hH , _hL , _hN
if _hG then
local _hO = pcall ( _hr , _hG , _hH , _hL , _hN )
if _hO then _hK = true
else
local _hP = table . clone and table . clone ( _hG ) or nil
if _hP and pcall ( _hr , _hP , _hH , _hL , _hN ) then _hA [ 1 ] = _hP _hK = true
end
end
elseif
typeof ( _hA [ 1 ] ) == "Vector3" and typeof ( _hA [ 2 ] ) == "Vector3" then _hA [ 1 ] , _hA [ 2 ] = _hH , _hL _hK = true
elseif
typeof ( _hA [ 1 ] ) == "Vector3" then _hA [ 1 ] = _hL _hK = true
end
end
end
if not _hK then _hB , _hC , _hD = nil , nil , nil
if _hG and typeof ( _hG . Direction ) == "Vector3" then _hB = _hH _hC = _hG . Direction _hD = typeof ( _hG . Velocity ) == "Vector3" and _hG . Velocity . Magnitude or math . clamp ( _hI * ( tonumber ( _dP . SpearSpeed ) or 180 ) , 1 , tonumber ( _dP . SpeedCap ) or 300 )
elseif
typeof ( _hA [ 1 ] ) == "Vector3" and typeof ( _hA [ 2 ] ) == "Vector3" then _hB , _hC = _hA [ 1 ] , _hA [ 2 ] _hD = math . clamp ( _hI * ( tonumber ( _dP . SpearSpeed ) or 180 ) , 1 , tonumber ( _dP . SpeedCap ) or 300 )
end
end
end
)
if setnamecallmethod then pcall ( setnamecallmethod , _hy )
end
if setnamecallmethod then pcall ( setnamecallmethod , _hy )
end
local _hQ = _hw ( _hx , unpack ( _hA , 1 , _hA . n ) )
if _hB then task . defer ( _gI , _hB , _hC , _hD )
end
return _hQ
end
local _hR = Color3 . fromRGB ( 255 , 0 , 0 )
local _hS = Instance . new ( "Highlight" )
local _hT = Instance . new ( "ScreenGui" ) _hT . Name = "HR_SilentVeil_FOV" _hT . ResetOnSpawn = false _hT . IgnoreGuiInset = true _hT . DisplayOrder = 20 pcall ( function ( ) _hT . Parent = game : GetService ( "CoreGui" )
end
)
if not _hT . Parent then _hT . Parent = _dM : WaitForChild ( "PlayerGui" )
end
local function _hU ( _hV , _hW , _hX , _hY )
local _hZ = Instance . new ( "Frame" ) _hZ . Name = _hV _hZ . AnchorPoint = Vector2 . new ( 0.5 , 0.5 ) _hZ . Position = UDim2 . fromScale ( 0.5 , 0.5 ) _hZ . Size = UDim2 . fromOffset ( 480 + _hY , 480 + _hY ) _hZ . BackgroundTransparency = 1 _hZ . BorderSizePixel = 0 _hZ . Visible = false _hZ . Parent = _hT
local _ia = Instance . new ( "UICorner" ) _ia . CornerRadius = UDim . new ( 1 , 0 ) _ia . Parent = _hZ
local _ib = Instance . new ( "UIStroke" ) _ib . Color = Color3 . fromRGB ( 168 , 85 , 247 ) _ib . Thickness = _hW _ib . Transparency = _hX _ib . ApplyStrokeMode = Enum . ApplyStrokeMode . Border _ib . Parent = _hZ
return _hZ
end
local _ic = _hU ( "FOV_Ring" , 2 , 0.05 , 0 )
local function _id ( )
local _ie = workspace . CurrentCamera
local _if = _dP . Enabled == true and _dP . ShowAimFOV == true and _ie ~= nil _ic . Visible = false
if _if then
local _ig = _ie . ViewportSize
local _ih = math . clamp ( tonumber ( _dP . FOV ) or 240 , 30 , 600 ) * 2 _ic . Position = UDim2 . fromOffset ( _ig . X * 0.5 , _ig . Y * 0.5 ) _ic . Size = UDim2 . fromOffset ( _ih , _ih )
end
end
_hS . Name = "KINON_VeilTargetHighlight" _hS . Enabled = false _hS . DepthMode = Enum . HighlightDepthMode . AlwaysOnTop _hS . FillColor = _hR _hS . OutlineColor = _hR _hS . FillTransparency = 0.12 _hS . OutlineTransparency = 0
local function _ii ( ) pcall ( function ( ) _hS . Enabled = false _hS . Adornee = nil _hS . Parent = nil
end
)
end
_dP . DestroyEsp = function ( ) _dP . TargetChar = nil _dP . CurPart , _dP . CurPoint , _dP . CurOrigin = nil , nil , nil _ii ( ) _et . char , _et . samples = nil , { }
end
_dP . RenderConn = _dK . RenderStepped : Connect ( function ( ) _id ( )
if _dP . Dead or not _dP . Enabled then
if _dP . TargetChar or _hS . Enabled then _dP . DestroyEsp ( )
end
return
end
if not _dP . _hScanAt or os . clock ( ) - _dP . _hScanAt >= 0.05 then
_dP . _hScanAt = os . clock ( )
_dP . _hScanRes = _fZ ( _fK ( ) )
end
local _ij = _dP . _hScanRes
local _ik = os . clock ( )
if _ij then _dP . LastT , _dP . LastSeen = _ij , _ik
elseif
_dP . LastT and _ik - ( _dP . LastSeen or 0 ) < 0.3 then
local _il = _dP . LastT
local _im = _il . hum
if _il . hrp and _il . hrp . Parent and _im and _im . Parent and _im . Health > 0 then _ij = _il
end
end
_dP . TargetChar = _ij and _ij . char or nil _dP . CurPart = _ij and _ij . hrp or nil
if not ( _dM . Team and _dM . Team . Name == "Killer" ) then _ii ( )
return
end
if _dP . TargetChar and _ij and _ij . px <= ( tonumber ( _dP . FOV ) or 240 ) then
local _in = _ij . hrp _eu ( _dP . TargetChar , _in )
if _dP . Visuals then
if _hS . Adornee ~= _dP . TargetChar or _hS . Parent ~= _dP . TargetChar then _hS . Parent = _dP . TargetChar _hS . Adornee = _dP . TargetChar
end
_hS . Enabled = false
else
_ii ( )
end
else
_ii ( ) _et . char , _et . samples = nil , { }
end
end
)
if not _dP . Installed . namecall and hookmetamethod and getnamecallmethod then pcall ( function ( )
local _io _io = hookmetamethod ( game , "__namecall" , _dS ( function ( _ip , ... )
local _iq = _dP . NamecallHandler
if _iq then
return _iq ( _io , _ip , ... )
end
return _io ( _ip , ... )
end
) ) _dP . _OldNamecall = _io _dP . Installed . namecall = true
end
)
end
_dP . HookOk = _dP . Installed . namecall == true
if not _dP . HookOk then warn ( "[" .. _dN .. "] hookmetamethod/getnamecallmethod unavailable." )
end
local _it = _dJ . InputBegan : Connect ( function ( _ir , _is )
if _is then
return
end
if _ir . KeyCode == Enum . KeyCode . RightShift then _dP . Enabled = not _dP . Enabled print ( string . format ( "[%s] %s" , _dN , _dP . Enabled and "ENABLED" or "DISABLED" ) )
end
end
)
local function _iu ( )
if _dP . Dead then
return
end
_dP . Dead = true _dP . Enabled = false
if _dP . RenderConn then pcall ( function ( ) _dP . RenderConn : Disconnect ( )
end
) ; _dP . RenderConn = nil
end
if _it then pcall ( function ( ) _it : Disconnect ( )
end
) ; _it = nil
end
pcall ( function ( ) _hS : Destroy ( )
end
) pcall ( function ( ) _hT : Destroy ( )
end
)
if _dP . _OldNamecall and hookmetamethod then pcall ( function ( ) hookmetamethod ( game , "__namecall" , _dP . _OldNamecall )
end
) _dP . _OldNamecall = nil
end
_dP . TargetChar = nil _dP . CurPart , _dP . CurPoint , _dP . CurOrigin = nil , nil , nil
if _G . HRSilentSpearStandaloneUnload == _iu then _G . HRSilentSpearStandaloneUnload = nil
end
end
_G . HRSilentSpearStandaloneUnload = _iu
_dP . SolveSpear = _eX _dP . SolveParams = _dQ
end
do
local _iv = ( getgenv and getgenv ( ) ) or _G
local _iw = _iv . HRSilentSpearV4
if _iw then
local _iD = setmetatable ( { } , { __index = function ( _ix , _iy )
local _iz = { Enabled = _iw . Enabled , FOVRadius = _iw . FOV , ShowFOV = _iw . FovAim , TargetHighlightEnabled = _iw . Visuals , Priority = _iw . Priority or "Nearest" , }
return _iz [ _iy ]
end
, __newindex = function ( _iA , _iB , _iC )
if _iB == "Enabled" then _iw . Enabled = _iC == true
elseif
_iB == "FOVRadius" then _iw . FOV = math . clamp ( tonumber ( _iC ) or 240 , 30 , 600 )
elseif
_iB == "ShowFOV" then _iw . FovAim = _iC == true
elseif
_iB == "TargetHighlightEnabled" then _iw . Visuals = _iC == true
elseif
_iB == "Priority" then _iw . Priority = tostring ( _iC or "Nearest" )
end
end
, } ) _dH . HRSilentVeilSettings = _iD _dH . HRSilentSpearSettings = _iw
end
end
end
end
__RICK43_SCOPE_ENGINE()

local gcState
local function skinPhase1()
if Crown.GuiChangerContainer and Crown.GuiChangerContainer.Parent then
pcall(function()
Crown.GuiChangerContainer:Destroy()
end)
end
Crown.GuiChanger = {
Tracked = {},
HiddenList = {},
SelectedEntry = nil,
HoverEntry = nil,
ActiveCategory = "All",
MoveMode = false,
OutlinesVisible = true,
SnapGrid = 10,
CategoryOffsets = {
["All"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
["Item Slot"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
["Objectives"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
["Stamina Bar"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
["Health / State"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
["Controls"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
["Team Status"] = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 },
},
Toolbar = nil,
SelectionBox = nil,
HoverBox = nil,
ActionToolbar = nil,
HiddenDrawer = nil,
HitCatcher = nil,
Container = nil,
Connections = {},
}
 function gcState.isGuiChangerEnabled()
if Crown._Unloaded or Crown._Teleporting then
return false
end
return false
end
gcState.gcContainer = Instance.new("ScreenGui")
gcState.gcContainer.Name = "Crown_GuiChangerContainer"
gcState.gcContainer.ResetOnSpawn = false
gcState.gcContainer.DisplayOrder = 999900
gcState.gcContainer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gcState.gcContainer.IgnoreGuiInset = false
gcState.gcContainer.Enabled = false
if typeof(gethui) == "function" then
pcall(function()
gcState.gcContainer.Parent = gethui()
end)
end
if not gcState.gcContainer.Parent then
pcall(function()
gcState.gcContainer.Parent = CoreGui
end)
end
if not gcState.gcContainer.Parent then
local pgFallback = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pgFallback then
pcall(function()
gcState.gcContainer.Parent = pgFallback
end)
end
end
Crown.GuiChangerContainer = gcState.gcContainer
Crown.GuiChanger.Container = gcState.gcContainer
end
local function skinPhase2()
 function gcState.isBlacklistedGui(gui)
if not gui then
return true
end
if
gui == Crown.ScreenGui
or gui == Crown.GuiChangerContainer
or gui == Crown.OverlaysContainer
or gui == Crown.EspContainer
then
return true
end
if Crown.ScreenGui and gui:IsDescendantOf(Crown.ScreenGui) then
return true
end
if gcState.gcContainer and gui:IsDescendantOf(gcState.gcContainer) then
return true
end
if gui:FindFirstAncestorOfClass("BillboardGui") or gui:FindFirstAncestorOfClass("SurfaceGui") then
return true
end
local cur = gui
while cur and cur ~= game and not cur:IsA("PlayerGui") do
local name = cur.Name:lower()
if
name:find("crown")
or name:find("coregui")
or name:find("chat")
or name:find("freecam")
or name:find("robloxgui")
or name:find("devtools")
or name:find("console")
or name:find("prompt")
or name:find("skillcheck")
or name:find("loading")
or name:find("teleport")
or name:find("transition")
or name:find("cutscene")
or name:find("fade")
or name:find("touchgui")
then
return true
end
cur = cur.Parent
end
return false
end
 function gcState.isFullScreenWrapper(guiObj)
if not guiObj or not guiObj:IsA("GuiObject") then
return false
end
if guiObj.Size.X.Scale >= 0.85 and guiObj.Size.Y.Scale >= 0.85 then
return true
end
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
if vp.X > 0 and vp.Y > 0 then
local as = guiObj.AbsoluteSize
if as.X >= (vp.X * 0.85) and as.Y >= (vp.Y * 0.85) then
return true
end
end
return false
end
 function gcState.isLayoutManaged(guiObj)
local p = guiObj and guiObj.Parent
if not p then
return false
end
if
p:FindFirstChildOfClass("UIListLayout")
or p:FindFirstChildOfClass("UIGridLayout")
or p:FindFirstChildOfClass("UITableLayout")
or p:FindFirstChildOfClass("UIPageLayout")
then
return true
end
return false
end
 function gcState.isEligibleHudWidget(guiObj)
if not guiObj or not guiObj:IsA("GuiObject") or guiObj:IsA("UIComponent") then
return false
end
if gcState.isBlacklistedGui(guiObj) then
return false
end
if gcState.isLayoutManaged(guiObj) then
return false
end
if gcState.isFullScreenWrapper(guiObj) then
return false
end
local parent = guiObj.Parent
if not parent then
return false
end
if parent:IsA("ScreenGui") then
return not gcState.isBlacklistedGui(parent)
end
if parent:IsA("GuiObject") and gcState.isFullScreenWrapper(parent) then
local grandParent = parent.Parent
if grandParent and grandParent:IsA("ScreenGui") and not gcState.isBlacklistedGui(grandParent) then
return true
end
if grandParent and grandParent:IsA("GuiObject") and gcState.isFullScreenWrapper(grandParent) then
local ggp = grandParent.Parent
if ggp and ggp:IsA("ScreenGui") and not gcState.isBlacklistedGui(ggp) then
return true
end
end
end
return false
end
 function gcState.classifyElement(guiObj)
local cur = guiObj
while cur and cur ~= workspace and not cur:IsA("PlayerGui") do
local name = cur.Name:lower()
if
name:find("item")
or name:find("slot")
or name:find("inventory")
or name:find("tool")
or name:find("activeitem")
or name:find("ability")
or name:find("power")
or name:find("weapon")
then
return "Item Slot"
elseif
name:find("gen")
or name:find("generator")
or name:find("objective")
or name:find("progress")
or name:find("motor")
or name:find("machine")
or name:find("repair")
then
return "Objectives"
elseif
name:find("stamina")
or name:find("sprint")
or name:find("energy")
or name:find("run")
or name:find("exhaust")
then
return "Stamina Bar"
elseif
name:find("health")
or name:find("state")
or name:find("heart")
or name:find("terror")
or name:find("bleed")
or name:find("downed")
or name:find("wounded")
or name:find("injury")
or name:find("status")
or name:find("damage")
then
return "Health / State"
elseif
name:find("control")
or name:find("mob")
or name:find("touch")
or name:find("button")
or name:find("dpad")
or name:find("action")
or name:find("crouch")
or name:find("vault")
then
return "Controls"
elseif
name:find("team")
or name:find("survivor")
or name:find("teammate")
or name:find("playerlist")
or name:find("allies")
or name:find("party")
or name:find("portrait")
or name:find("spectate")
then
return "Team Status"
end
cur = cur.Parent
end
return "Other"
end
 function gcState.isPointInGui(point, guiObj)
if not guiObj or not guiObj.Parent or not guiObj.Visible then
return false
end
local p = guiObj.AbsolutePosition
local s = guiObj.AbsoluteSize
if point.X >= p.X and point.X <= (p.X + s.X) and point.Y >= p.Y and point.Y <= (p.Y + s.Y) then
return true
end
local mLoc = UserInputService:GetMouseLocation()
if mLoc.X >= p.X and mLoc.X <= (p.X + s.X) and mLoc.Y >= p.Y and mLoc.Y <= (p.Y + s.Y) then
return true
end
local ok, inset = pcall(function()
return game:GetService("GuiService"):GetGuiInset()
end)
if ok and inset then
local mAdj = mLoc - inset
if mAdj.X >= p.X and mAdj.X <= (p.X + s.X) and mAdj.Y >= p.Y and mAdj.Y <= (p.Y + s.Y) then
return true
end
end
return false
end
 function gcState.isPointOverCrownUi(pos)
if gcState.isPointInGui(pos, MainFrame) then
return true
end
if gcState.isPointInGui(pos, MobileButton) then
return true
end
if Crown.HitBindArea and Crown.HitBindArea(pos) then
return true
end
if gcState.isPointInGui(pos, Crown.ColorPickerOverlay) then
return true
end
if gcState.isPointInGui(pos, Crown.GuiChanger.Toolbar) then
return true
end
if gcState.isPointInGui(pos, Crown.GuiChanger.ActionToolbar) then
return true
end
if gcState.isPointInGui(pos, Crown.GuiChanger.HiddenDrawer) then
return true
end
return false
end
end
local function skinPhase3()
 function gcState.revertEntry(entry)
if not entry then
return
end
local elem = entry.Element
if elem and elem.Parent and entry.WasModifiedByUs then
if entry.AppliedOffsetX ~= 0 or entry.AppliedOffsetY ~= 0 then
local ox, oy = entry.AppliedOffsetX, entry.AppliedOffsetY
entry.AppliedOffsetX = 0
entry.AppliedOffsetY = 0
pcall(function()
local curPos = elem.Position
elem.Position =
UDim2.new(curPos.X.Scale, curPos.X.Offset - ox, curPos.Y.Scale, curPos.Y.Offset - oy)
end)
end
if entry.WasHiddenByUs then
entry.WasHiddenByUs = false
pcall(function()
elem.Visible = true
end)
end
if entry.UIScaleObj then
local sc = entry.UIScaleObj
entry.UIScaleObj = nil
pcall(function()
sc.Scale = 1.0
sc:Destroy()
end)
end
entry.AppliedScale = 1.0
if entry.AppliedTransDelta and entry.AppliedTransDelta ~= 0 then
local dt = entry.AppliedTransDelta
entry.AppliedTransDelta = 0
pcall(function()
if elem:IsA("CanvasGroup") then
elem.GroupTransparency = math.clamp(elem.GroupTransparency - dt, 0, 1)
elseif entry.BaseTransparency ~= nil then
elem.BackgroundTransparency = entry.BaseTransparency
end
end)
entry.BaseTransparency = nil
end
else
entry.AppliedOffsetX = 0
entry.AppliedOffsetY = 0
entry.WasHiddenByUs = false
entry.AppliedScale = 1.0
entry.AppliedTransDelta = 0
entry.BaseTransparency = nil
if entry.UIScaleObj then
local sc = entry.UIScaleObj
entry.UIScaleObj = nil
pcall(function()
sc:Destroy()
end)
end
end
entry.WasModifiedByUs = false
end
 function gcState.applyTransform(entry)
if not entry or not entry.Element or not entry.Element.Parent then
return
end
if gcState.isLayoutManaged(entry.Element) then
return
end
if not gcState.isGuiChangerEnabled() then
if entry.WasModifiedByUs then
gcState.revertEntry(entry)
end
return
end
local cat = entry.Category or "Other"
local catOffset = Crown.GuiChanger.CategoryOffsets[cat] or { X = 0, Y = 0, Scale = 1.0, Transparency = 0 }
local allOffset = Crown.GuiChanger.CategoryOffsets["All"] or { X = 0, Y = 0, Scale = 1.0, Transparency = 0 }
local totalOffsetX = (entry.DragOffsetX or 0) + (catOffset.X or 0) + (allOffset.X or 0)
local totalOffsetY = (entry.DragOffsetY or 0) + (catOffset.Y or 0) + (allOffset.Y or 0)
local totalScale = (catOffset.Scale or 1.0) * (allOffset.Scale or 1.0)
local totalTrans = math.clamp((catOffset.Transparency or 0) + (allOffset.Transparency or 0), 0, 0.9)
local hasAnyTransform = (totalOffsetX ~= 0)
or (totalOffsetY ~= 0)
or (math.abs(totalScale - 1.0) > 0.01)
or (totalTrans > 0.001)
or (entry.IsHidden == true)
if not hasAnyTransform then
if entry.WasModifiedByUs then
gcState.revertEntry(entry)
end
return
end
local elem = entry.Element
local dx = totalOffsetX - (entry.AppliedOffsetX or 0)
local dy = totalOffsetY - (entry.AppliedOffsetY or 0)
if dx ~= 0 or dy ~= 0 then
entry.AppliedOffsetX = totalOffsetX
entry.AppliedOffsetY = totalOffsetY
entry.WasModifiedByUs = true
pcall(function()
local curPos = elem.Position
elem.Position = UDim2.new(curPos.X.Scale, curPos.X.Offset + dx, curPos.Y.Scale, curPos.Y.Offset + dy)
end)
end
if entry.IsHidden then
entry.WasHiddenByUs = true
entry.WasModifiedByUs = true
if elem.Visible then
pcall(function()
elem.Visible = false
end)
end
elseif entry.WasHiddenByUs then
entry.WasHiddenByUs = false
pcall(function()
elem.Visible = true
end)
end
if math.abs(totalScale - 1.0) > 0.01 then
if not entry.UIScaleObj or not entry.UIScaleObj.Parent then
local sc = elem:FindFirstChild("Crown_UIScale") or Instance.new("UIScale")
sc.Name = "Crown_UIScale"
sc.Parent = elem
entry.UIScaleObj = sc
end
entry.UIScaleObj.Scale = totalScale
entry.AppliedScale = totalScale
entry.WasModifiedByUs = true
elseif entry.UIScaleObj then
local sc = entry.UIScaleObj
entry.UIScaleObj = nil
entry.AppliedScale = 1.0
pcall(function()
sc.Scale = 1.0
sc:Destroy()
end)
end
if totalTrans > 0.001 then
pcall(function()
if elem:IsA("CanvasGroup") then
local prevDelta = entry.AppliedTransDelta or 0
local base = math.clamp(elem.GroupTransparency - prevDelta, 0, 1)
local target = math.clamp(base + totalTrans, 0, 0.95)
elem.GroupTransparency = target
entry.AppliedTransDelta = target - base
entry.WasModifiedByUs = true
elseif elem.BackgroundTransparency < 0.99 then
if entry.BaseTransparency == nil then
entry.BaseTransparency = elem.BackgroundTransparency
end
local target = math.clamp(entry.BaseTransparency + totalTrans, 0, 0.95)
elem.BackgroundTransparency = target
entry.AppliedTransDelta = target - entry.BaseTransparency
entry.WasModifiedByUs = true
end
end)
elseif entry.AppliedTransDelta and entry.AppliedTransDelta ~= 0 then
local dt = entry.AppliedTransDelta
entry.AppliedTransDelta = 0
pcall(function()
if elem:IsA("CanvasGroup") then
elem.GroupTransparency = math.clamp(elem.GroupTransparency - dt, 0, 1)
elseif entry.BaseTransparency ~= nil then
elem.BackgroundTransparency = entry.BaseTransparency
end
end)
entry.BaseTransparency = nil
end
end
 function gcState.registerElement(guiObj, forcedCat, allowManualParent)
if not guiObj or not guiObj:IsA("GuiObject") or guiObj:IsA("UIComponent") then
return nil
end
if gcState.isBlacklistedGui(guiObj) then
return nil
end
if gcState.isLayoutManaged(guiObj) then
return nil
end
if not allowManualParent and not gcState.isEligibleHudWidget(guiObj) then
return nil
end
local existing = Crown.GuiChanger.Tracked[guiObj]
if existing then
return existing
end
local entry = {
Element = guiObj,
Category = forcedCat or gcState.classifyElement(guiObj),
DragOffsetX = 0,
DragOffsetY = 0,
AppliedOffsetX = 0,
AppliedOffsetY = 0,
AppliedScale = 1.0,
AppliedTransDelta = 0,
BaseTransparency = nil,
IsHidden = false,
WasHiddenByUs = false,
WasModifiedByUs = false,
UIScaleObj = nil,
AncestryConn = nil,
}
Crown.GuiChanger.Tracked[guiObj] = entry
entry.AncestryConn = guiObj.AncestryChanged:Connect(function(_, parent)
if not parent then
if entry.AncestryConn then
entry.AncestryConn:Disconnect()
entry.AncestryConn = nil
end
Crown.GuiChanger.Tracked[guiObj] = nil
Crown.GuiChanger.HiddenList[guiObj] = nil
if Crown.GuiChanger.SelectedEntry and Crown.GuiChanger.SelectedEntry.Element == guiObj then
Crown.GuiChanger.SelectedEntry = nil
if Crown.GuiChanger.SelectionBox then
Crown.GuiChanger.SelectionBox.Visible = false
end
if Crown.GuiChanger.ActionToolbar then
Crown.GuiChanger.ActionToolbar.Visible = false
end
end
end
end)
return entry
end
 function gcState.scanScreenGuiWidgets(screenGui)
if not screenGui or not screenGui:IsA("ScreenGui") or gcState.isBlacklistedGui(screenGui) then
return
end
for _, child in ipairs(screenGui:GetChildren()) do
if child:IsA("GuiObject") and not gcState.isBlacklistedGui(child) then
if gcState.isFullScreenWrapper(child) then
for _, sub in ipairs(child:GetChildren()) do
if sub:IsA("GuiObject") and not gcState.isBlacklistedGui(sub) then
if gcState.isFullScreenWrapper(sub) then
for _, sub2 in ipairs(sub:GetChildren()) do
if gcState.isEligibleHudWidget(sub2) then
gcState.registerElement(sub2)
end
end
elseif gcState.isEligibleHudWidget(sub) then
gcState.registerElement(sub)
end
end
end
elseif gcState.isEligibleHudWidget(child) then
gcState.registerElement(child)
end
end
end
end
 function gcState.scanPlayerGui()
if not gcState.isGuiChangerEnabled() then
return
end
local pGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if not pGui then
return
end
for _, screenGui in ipairs(pGui:GetChildren()) do
gcState.scanScreenGuiWidgets(screenGui)
end
end
 function gcState.getElementAtPosition(screenPos)
local candidates = {}
local curCat = Crown.GuiChanger.ActiveCategory or "All"
for elem, entry in pairs(Crown.GuiChanger.Tracked) do
if elem and elem.Parent and elem.Visible then
local sGui = elem:FindFirstAncestorOfClass("ScreenGui")
if not sGui or sGui.Enabled ~= false then
local absPos = elem.AbsolutePosition
local absSize = elem.AbsoluteSize
if
absSize.X >= 6
and absSize.Y >= 6
and screenPos.X >= absPos.X
and screenPos.X <= (absPos.X + absSize.X)
and screenPos.Y >= absPos.Y
and screenPos.Y <= (absPos.Y + absSize.Y)
then
local depth = 0
local cur = elem
while cur and cur ~= workspace and not cur:IsA("PlayerGui") do
depth = depth + 1
cur = cur.Parent
end
local area = absSize.X * absSize.Y
local catMatch = (curCat == "All" or entry.Category == curCat)
table.insert(
candidates,
{ Entry = entry, Area = area, Depth = depth, ZIndex = elem.ZIndex or 1, CatMatch = catMatch }
)
end
end
end
end
if #candidates == 0 then
return nil
end
table.sort(candidates, function(a, b)
if a.CatMatch ~= b.CatMatch then
return a.CatMatch == true
end
if math.abs(a.Area - b.Area) > 40 then
return a.Area < b.Area
end
if a.Depth ~= b.Depth then
return a.Depth > b.Depth
end
return a.ZIndex > b.ZIndex
end)
return candidates[1].Entry
end
gcState.updateSelectionBox = nil
gcState.updateHiddenDrawer = nil
gcState.deselectElement = nil
gcState.selectElement = nil
 function gcState.updateToolbarCount()
if Crown.GuiChanger.Toolbar then
local hBtn = Crown.GuiChanger.Toolbar:FindFirstChild("HiddenBtn")
if hBtn then
local count = 0
for _ in pairs(Crown.GuiChanger.HiddenList) do
count = count + 1
end
hBtn.Text = "Hidden: " .. count
hBtn.TextColor3 = (count > 0) and Color3.fromRGB(255, 180, 80) or Palette.TextMuted
end
end
end
gcState.isSyncingMoveUi = false
end
local function skinPhase4()
 function gcState.syncMoveModeUiSetting(val)
if gcState.isSyncingMoveUi then
return
end
gcState.isSyncingMoveUi = true
setOpt("GUI Changer_Interactive Move Mode", val)
local setter = Crown.Setters["GUI Changer_Interactive Move Mode"]
if setter then
pcall(setter, val)
end
gcState.isSyncingMoveUi = false
end
 function gcState.toggleHide(entry)
if not entry or not entry.Element then
return
end
entry.IsHidden = not entry.IsHidden
gcState.applyTransform(entry)
if entry.IsHidden then
Crown.GuiChanger.HiddenList[entry.Element] = entry
toastMsg(
"Element Hidden",
"Hidden: " .. entry.Element.Name .. " (" .. entry.Element.ClassName .. ")",
"Info",
2.2
)
else
Crown.GuiChanger.HiddenList[entry.Element] = nil
toastMsg("Element Visible", "Restored: " .. entry.Element.Name, "Info", 2.0)
end
gcState.updateToolbarCount()
if gcState.updateSelectionBox then
gcState.updateSelectionBox(entry)
end
if gcState.updateHiddenDrawer then
gcState.updateHiddenDrawer()
end
end
gcState.updateSelectionBox = function(entry)
entry = entry or Crown.GuiChanger.SelectedEntry
if not entry or not entry.Element or not entry.Element.Parent then
if Crown.GuiChanger.SelectionBox then
Crown.GuiChanger.SelectionBox.Visible = false
end
if Crown.GuiChanger.ActionToolbar then
Crown.GuiChanger.ActionToolbar.Visible = false
end
return
end
local elem = entry.Element
local absPos = elem.AbsolutePosition
local absSize = elem.AbsoluteSize
local sBox = Crown.GuiChanger.SelectionBox
if not sBox or not sBox.Parent then
sBox = Instance.new("Frame", gcState.gcContainer)
sBox.Name = "SelectionBox"
sBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
sBox.BackgroundTransparency = 0.88
sBox.BorderSizePixel = 0
sBox.ZIndex = 999995
local sbC = Instance.new("UICorner", sBox)
sbC.CornerRadius = UDim.new(0, 3)
local sbS = Instance.new("UIStroke", sBox)
sbS.Color = Palette.TextActive
sbS.Thickness = 1.2
Crown.GuiChanger.SelectionBox = sBox
end
local outlines = Crown.GuiChanger.OutlinesVisible
sBox.Visible = Crown.GuiChanger.MoveMode and outlines
sBox.Position = UDim2.new(0, absPos.X, 0, absPos.Y)
sBox.Size = UDim2.new(0, math.max(absSize.X, 16), 0, math.max(absSize.Y, 16))
local aBar = Crown.GuiChanger.ActionToolbar
if not aBar or not aBar.Parent then
aBar = Instance.new("Frame", gcState.gcContainer)
aBar.Name = "ActionToolbar"
aBar.Size = UDim2.new(0, 0, 0, 24)
aBar.AutomaticSize = Enum.AutomaticSize.X
aBar.BackgroundColor3 = Palette.WindowBg
aBar.BorderSizePixel = 0
aBar.ZIndex = 999999
local abC = Instance.new("UICorner", aBar)
abC.CornerRadius = UDim.new(0, 4)
local abS = Instance.new("UIStroke", aBar)
abS.Color = Palette.BorderActive
abS.Thickness = 1
local abL = Instance.new("UIListLayout", aBar)
abL.FillDirection = Enum.FillDirection.Horizontal
abL.VerticalAlignment = Enum.VerticalAlignment.Center
abL.Padding = UDim.new(0, 4)
local pad = Instance.new("UIPadding", aBar)
pad.PaddingLeft = UDim.new(0, 6)
pad.PaddingRight = UDim.new(0, 6)
pad.PaddingTop = UDim.new(0, 2)
pad.PaddingBottom = UDim.new(0, 2)
local nameBadge = Instance.new("TextLabel", aBar)
nameBadge.Name = "NameBadge"
nameBadge.Size = UDim2.new(0, 0, 1, 0)
nameBadge.AutomaticSize = Enum.AutomaticSize.X
nameBadge.BackgroundTransparency = 1
nameBadge.Font = Enum.Font.Ubuntu
nameBadge.RichText = true
nameBadge.Text = ""
nameBadge.TextColor3 = Palette.TextActive
nameBadge.TextSize = 9
local hideBtn = Instance.new("TextButton", aBar)
hideBtn.Name = "HideBtn"
hideBtn.Size = UDim2.new(0, 46, 0, 18)
hideBtn.BackgroundColor3 = Palette.ModuleBg
hideBtn.BorderSizePixel = 0
hideBtn.Active = true
hideBtn.ZIndex = 10
hideBtn.Font = Enum.Font.Ubuntu
hideBtn.RichText = true
hideBtn.Text = "Hide"
hideBtn.TextColor3 = Palette.TextMuted
hideBtn.TextSize = 9
local hbC = Instance.new("UICorner", hideBtn)
hbC.CornerRadius = UDim.new(0, 3)
local hbS = Instance.new("UIStroke", hideBtn)
hbS.Color = Palette.Border
hbS.Thickness = 1
hideBtn.MouseButton1Click:Connect(function()
if Crown.GuiChanger.SelectedEntry then
gcState.toggleHide(Crown.GuiChanger.SelectedEntry)
end
end)
local parentBtn = Instance.new("TextButton", aBar)
parentBtn.Name = "ParentBtn"
parentBtn.Size = UDim2.new(0, 48, 0, 18)
parentBtn.BackgroundColor3 = Palette.ModuleBg
parentBtn.BorderSizePixel = 0
parentBtn.Active = true
parentBtn.ZIndex = 10
parentBtn.Font = Enum.Font.Ubuntu
parentBtn.RichText = true
parentBtn.Text = "Parent"
parentBtn.TextColor3 = Palette.TextMuted
parentBtn.TextSize = 9
local pbC = Instance.new("UICorner", parentBtn)
pbC.CornerRadius = UDim.new(0, 3)
local pbS = Instance.new("UIStroke", parentBtn)
pbS.Color = Palette.Border
pbS.Thickness = 1
parentBtn.MouseButton1Click:Connect(function()
local cur = Crown.GuiChanger.SelectedEntry
if cur and cur.Element and cur.Element.Parent then
local p = cur.Element.Parent
while p and p ~= workspace and not p:IsA("PlayerGui") and not p:IsA("ScreenGui") do
if
p:IsA("GuiObject")
and not gcState.isBlacklistedGui(p)
and not gcState.isFullScreenWrapper(p)
and not gcState.isLayoutManaged(p)
then
local pEntry = gcState.registerElement(p, nil, true)
if pEntry then
gcState.selectElement(pEntry)
break
end
end
p = p.Parent
end
end
end)
local resetBtn = Instance.new("TextButton", aBar)
resetBtn.Name = "ResetBtn"
resetBtn.Size = UDim2.new(0, 42, 0, 18)
resetBtn.BackgroundColor3 = Palette.ModuleBg
resetBtn.BorderSizePixel = 0
resetBtn.Active = true
resetBtn.ZIndex = 10
resetBtn.Font = Enum.Font.Ubuntu
resetBtn.RichText = true
resetBtn.Text = "Reset"
resetBtn.TextColor3 = Palette.TextMuted
resetBtn.TextSize = 9
local rbC = Instance.new("UICorner", resetBtn)
rbC.CornerRadius = UDim.new(0, 3)
local rbS = Instance.new("UIStroke", resetBtn)
rbS.Color = Palette.Border
rbS.Thickness = 1
resetBtn.MouseButton1Click:Connect(function()
local cur = Crown.GuiChanger.SelectedEntry
if cur and cur.Element then
cur.DragOffsetX = 0
cur.DragOffsetY = 0
cur.IsHidden = false
Crown.GuiChanger.HiddenList[cur.Element] = nil
gcState.revertEntry(cur)
gcState.applyTransform(cur)
gcState.updateSelectionBox(cur)
gcState.updateToolbarCount()
if gcState.updateHiddenDrawer then
gcState.updateHiddenDrawer()
end
toastMsg("Element Reset", "Restored: " .. cur.Element.Name, "Info", 2.0)
end
end)
local closeBtn = Instance.new("TextButton", aBar)
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 18, 0, 18)
closeBtn.BackgroundColor3 = Palette.ModuleBg
closeBtn.BorderSizePixel = 0
closeBtn.Active = true
closeBtn.ZIndex = 10
closeBtn.Font = Enum.Font.Ubuntu
closeBtn.RichText = true
closeBtn.Text = "X"
closeBtn.TextColor3 = Palette.TextMuted
closeBtn.TextSize = 9
local xC = Instance.new("UICorner", closeBtn)
xC.CornerRadius = UDim.new(0, 3)
local xS = Instance.new("UIStroke", closeBtn)
xS.Color = Palette.Border
xS.Thickness = 1
closeBtn.MouseButton1Click:Connect(function()
gcState.deselectElement()
end)
Crown.GuiChanger.ActionToolbar = aBar
end
local nameBadge = aBar:FindFirstChild("NameBadge")
if nameBadge then
nameBadge.Text = "<b>" .. elem.ClassName .. ":</b> " .. elem.Name .. "  |"
end
local hideBtn = aBar:FindFirstChild("HideBtn")
if hideBtn then
hideBtn.Text = entry.IsHidden and "Unhide" or "Hide"
hideBtn.TextColor3 = entry.IsHidden and Color3.fromRGB(240, 160, 60) or Palette.TextMuted
end
aBar.Visible = Crown.GuiChanger.MoveMode
if absPos.Y < 32 then
aBar.Position = UDim2.new(0, math.max(4, absPos.X), 0, absPos.Y + absSize.Y + 4)
else
aBar.Position = UDim2.new(0, math.max(4, absPos.X), 0, absPos.Y - 28)
end
end
gcState.deselectElement = function()
Crown.GuiChanger.SelectedEntry = nil
if Crown.GuiChanger.SelectionBox then
Crown.GuiChanger.SelectionBox.Visible = false
end
if Crown.GuiChanger.ActionToolbar then
Crown.GuiChanger.ActionToolbar.Visible = false
end
if Crown.GuiChanger.Toolbar then
local statusLbl = Crown.GuiChanger.Toolbar:FindFirstChild("StatusLbl")
if statusLbl then
statusLbl.Text = "Click any HUD widget to drag & modify"
end
end
end
gcState.selectElement = function(entry)
if not entry or not entry.Element or not entry.Element.Parent then
gcState.deselectElement()
return
end
Crown.GuiChanger.SelectedEntry = entry
gcState.updateSelectionBox(entry)
if Crown.GuiChanger.Toolbar then
local statusLbl = Crown.GuiChanger.Toolbar:FindFirstChild("StatusLbl")
if statusLbl then
statusLbl.Text = "Selected: <b>" .. entry.Element.Name .. "</b> (" .. entry.Element.ClassName .. ")"
end
end
end
 function gcState.startDrag(entry, input)
if not entry or not entry.Element then
return
end
local dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
local startDragOffsetX = entry.DragOffsetX or 0
local startDragOffsetY = entry.DragOffsetY or 0
if Crown.GuiChanger.SelectionBox then
Crown.GuiChanger.SelectionBox.BackgroundTransparency = 0.65
local stroke = Crown.GuiChanger.SelectionBox:FindFirstChildOfClass("UIStroke")
if stroke then
stroke.Thickness = 1.8
end
end
if Crown.GuiChanger.ActionToolbar then
Crown.GuiChanger.ActionToolbar.Visible = false
end
if Crown.GuiChanger.HoverBox then
Crown.GuiChanger.HoverBox.Visible = false
end
local moveConn = nil
local endConn = nil
moveConn = UserInputService.InputChanged:Connect(function(moveInput)
if not Crown.GuiChanger.MoveMode or not gcState.isGuiChangerEnabled() then
if moveConn then
moveConn:Disconnect()
moveConn = nil
end
if endConn then
endConn:Disconnect()
endConn = nil
end
return
end
if
(
moveInput.UserInputType == Enum.UserInputType.MouseMovement
and input.UserInputType == Enum.UserInputType.MouseButton1
) or (moveInput.UserInputType == Enum.UserInputType.Touch and moveInput == input)
then
local deltaX = moveInput.Position.X - dragStartPos.X
local deltaY = moveInput.Position.Y - dragStartPos.Y
local snapEnabled = Crown.Settings["GUI Changer_Snap To Grid (10px)"]
if snapEnabled ~= false then
local grid = Crown.GuiChanger.SnapGrid or 10
deltaX = math.floor((deltaX + (grid / 2)) / grid) * grid
deltaY = math.floor((deltaY + (grid / 2)) / grid) * grid
end
entry.DragOffsetX = startDragOffsetX + deltaX
entry.DragOffsetY = startDragOffsetY + deltaY
gcState.applyTransform(entry)
gcState.updateSelectionBox(entry)
end
end)
endConn = UserInputService.InputEnded:Connect(function(endInput)
if
(
endInput.UserInputType == Enum.UserInputType.MouseButton1
and input.UserInputType == Enum.UserInputType.MouseButton1
) or (endInput.UserInputType == Enum.UserInputType.Touch and endInput == input)
then
if moveConn then
moveConn:Disconnect()
moveConn = nil
end
if endConn then
endConn:Disconnect()
endConn = nil
end
if Crown.GuiChanger.SelectionBox then
Crown.GuiChanger.SelectionBox.BackgroundTransparency = 0.88
local stroke = Crown.GuiChanger.SelectionBox:FindFirstChildOfClass("UIStroke")
if stroke then
stroke.Thickness = 1.2
end
end
gcState.updateSelectionBox(entry)
end
end)
end
end
local function skinPhase5()
gcState.lastHoverCheck = 0
 function gcState.updateHover(mousePos)
if not Crown.GuiChanger.MoveMode or not gcState.isGuiChangerEnabled() then
return
end
local now = tick()
if (now - gcState.lastHoverCheck) < 0.04 then
return
end
gcState.lastHoverCheck = now
if
gcState.isPointInGui(mousePos, MainFrame)
or gcState.isPointInGui(mousePos, MobileButton)
or (Crown.HitBindArea and Crown.HitBindArea(mousePos))
or gcState.isPointInGui(mousePos, Crown.ColorPickerOverlay)
or gcState.isPointInGui(mousePos, Crown.GuiChanger.Toolbar)
or gcState.isPointInGui(mousePos, Crown.GuiChanger.ActionToolbar)
or gcState.isPointInGui(mousePos, Crown.GuiChanger.HiddenDrawer)
then
if Crown.GuiChanger.HoverBox then
Crown.GuiChanger.HoverBox.Visible = false
end
return
end
local target = gcState.getElementAtPosition(mousePos)
if target and target ~= Crown.GuiChanger.SelectedEntry and target.Element and target.Element.Parent then
local hBox = Crown.GuiChanger.HoverBox
if not hBox or not hBox.Parent then
hBox = Instance.new("Frame", gcState.gcContainer)
hBox.Name = "HoverBox"
hBox.BackgroundTransparency = 1
hBox.BorderSizePixel = 0
hBox.ZIndex = 999992
local hC = Instance.new("UICorner", hBox)
hC.CornerRadius = UDim.new(0, 3)
local hS = Instance.new("UIStroke", hBox)
hS.Color = Color3.fromRGB(75, 75, 75)
hS.Thickness = 1
Crown.GuiChanger.HoverBox = hBox
end
local ap = target.Element.AbsolutePosition
local as = target.Element.AbsoluteSize
hBox.Position = UDim2.new(0, ap.X, 0, ap.Y)
hBox.Size = UDim2.new(0, math.max(as.X, 16), 0, math.max(as.Y, 16))
hBox.Visible = Crown.GuiChanger.OutlinesVisible
else
if Crown.GuiChanger.HoverBox then
Crown.GuiChanger.HoverBox.Visible = false
end
end
end
 function gcState.createHiddenDrawer()
if Crown.GuiChanger.HiddenDrawer and Crown.GuiChanger.HiddenDrawer.Parent then
return Crown.GuiChanger.HiddenDrawer
end
local drawer = Instance.new("Frame", gcState.gcContainer)
drawer.Name = "Crown_HiddenDrawer"
drawer.Size = UDim2.new(0, 360, 0, 220)
drawer.Position = UDim2.new(0.5, 0, 0, 56)
drawer.AnchorPoint = Vector2.new(0.5, 0)
drawer.BackgroundColor3 = Palette.WindowBg
drawer.BorderSizePixel = 0
drawer.Visible = false
drawer.ZIndex = 999999
local dCorner = Instance.new("UICorner", drawer)
dCorner.CornerRadius = UDim.new(0, 6)
local dStroke = Instance.new("UIStroke", drawer)
dStroke.Color = Palette.BorderActive
dStroke.Thickness = 1
local topRow = Instance.new("Frame", drawer)
topRow.Size = UDim2.new(1, 0, 0, 28)
topRow.BackgroundTransparency = 1
local dTitle = Instance.new("TextLabel", topRow)
dTitle.Size = UDim2.new(0.55, 0, 1, 0)
dTitle.Position = UDim2.new(0, 10, 0, 0)
dTitle.BackgroundTransparency = 1
dTitle.Font = Enum.Font.Ubuntu
dTitle.RichText = true
dTitle.Text = "<b>[HIDDEN HUD ELEMENTS]</b>"
dTitle.TextColor3 = Palette.TextActive
dTitle.TextSize = 10
dTitle.TextXAlignment = Enum.TextXAlignment.Left
local unhideAllBtn = Instance.new("TextButton", topRow)
unhideAllBtn.Size = UDim2.new(0, 75, 0, 20)
unhideAllBtn.Position = UDim2.new(1, -110, 0, 4)
unhideAllBtn.BackgroundColor3 = Palette.ModuleBg
unhideAllBtn.BorderSizePixel = 0
unhideAllBtn.Font = Enum.Font.Ubuntu
unhideAllBtn.RichText = true
unhideAllBtn.Text = "Unhide All"
unhideAllBtn.TextColor3 = Palette.TextActive
unhideAllBtn.TextSize = 9
local ubC = Instance.new("UICorner", unhideAllBtn)
ubC.CornerRadius = UDim.new(0, 4)
local ubS = Instance.new("UIStroke", unhideAllBtn)
ubS.Color = Palette.Border
ubS.Thickness = 1
unhideAllBtn.MouseButton1Click:Connect(function()
Crown.UnhideAllGuiElements()
end)
local closeBtn = Instance.new("TextButton", topRow)
closeBtn.Size = UDim2.new(0, 24, 0, 20)
closeBtn.Position = UDim2.new(1, -30, 0, 4)
closeBtn.BackgroundColor3 = Palette.ModuleBg
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.Ubuntu
closeBtn.RichText = true
closeBtn.Text = "X"
closeBtn.TextColor3 = Palette.TextMuted
closeBtn.TextSize = 9
local cbC = Instance.new("UICorner", closeBtn)
cbC.CornerRadius = UDim.new(0, 4)
local cbS = Instance.new("UIStroke", closeBtn)
cbS.Color = Palette.Border
cbS.Thickness = 1
closeBtn.MouseButton1Click:Connect(function()
drawer.Visible = false
end)
local scroll = Instance.new("ScrollingFrame", drawer)
scroll.Name = "Scroll"
scroll.Size = UDim2.new(1, -16, 1, -36)
scroll.Position = UDim2.new(0, 8, 0, 30)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = Crown.TouchUI and 6 or 4
scroll.ScrollBarImageColor3 = Palette.Accent
local sLayout = Instance.new("UIListLayout", scroll)
sLayout.Padding = UDim.new(0, 4)
local emptyLbl = Instance.new("TextLabel", scroll)
emptyLbl.Name = "EmptyLbl"
emptyLbl.Size = UDim2.new(1, 0, 0, 40)
emptyLbl.BackgroundTransparency = 1
emptyLbl.Font = Enum.Font.Ubuntu
emptyLbl.RichText = true
emptyLbl.Text = "<i>No hidden HUD elements</i>"
emptyLbl.TextColor3 = Palette.TextMuted
emptyLbl.TextSize = 9
sLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
scroll.CanvasSize = UDim2.new(0, 0, 0, sLayout.AbsoluteContentSize.Y + 10)
end)
Crown.GuiChanger.HiddenDrawer = drawer
return drawer
end
gcState.updateHiddenDrawer = function()
local drawer = gcState.createHiddenDrawer()
local scroll = drawer:FindFirstChild("Scroll")
if not scroll then
return
end
for _, c in ipairs(scroll:GetChildren()) do
if c:IsA("GuiObject") and c.Name:find("Row_") then
c:Destroy()
end
end
local count = 0
for elem, entry in pairs(Crown.GuiChanger.HiddenList) do
if elem and elem.Parent then
count = count + 1
local row = Instance.new("Frame", scroll)
row.Name = "Row_" .. elem.Name
row.Size = UDim2.new(1, 0, 0, 24)
row.BackgroundColor3 = Palette.ModuleBg
row.BorderSizePixel = 0
local rC = Instance.new("UICorner", row)
rC.CornerRadius = UDim.new(0, 3)
local rS = Instance.new("UIStroke", row)
rS.Color = Palette.Border
rS.Thickness = 1
local lbl = Instance.new("TextLabel", row)
lbl.Size = UDim2.new(1, -70, 1, 0)
lbl.Position = UDim2.new(0, 8, 0, 0)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.Ubuntu
lbl.RichText = true
lbl.Text = "<b>" .. elem.Name .. '</b> <font color="#737373">(' .. elem.ClassName .. ")</font>"
lbl.TextColor3 = Palette.TextActive
lbl.TextSize = 9
lbl.TextXAlignment = Enum.TextXAlignment.Left
local unhideBtn = Instance.new("TextButton", row)
unhideBtn.Size = UDim2.new(0, 56, 0, 18)
unhideBtn.Position = UDim2.new(1, -62, 0, 3)
unhideBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
unhideBtn.BorderSizePixel = 0
unhideBtn.Font = Enum.Font.Ubuntu
unhideBtn.RichText = true
unhideBtn.Text = "Unhide"
unhideBtn.TextColor3 = Palette.TextActive
unhideBtn.TextSize = 9
local ubC = Instance.new("UICorner", unhideBtn)
ubC.CornerRadius = UDim.new(0, 3)
local ubS = Instance.new("UIStroke", unhideBtn)
ubS.Color = Palette.BorderActive
ubS.Thickness = 1
unhideBtn.MouseButton1Click:Connect(function()
gcState.toggleHide(entry)
end)
else
Crown.GuiChanger.HiddenList[elem] = nil
end
end
local emptyLbl = scroll:FindFirstChild("EmptyLbl")
if emptyLbl then
emptyLbl.Visible = (count == 0)
end
end
end
local function skinPhase6()
gcState.gcInputBeganConn = nil
gcState.gcInputChangedConn = nil
 function gcState.createHitCatcher()
if Crown.GuiChanger.HitCatcher and Crown.GuiChanger.HitCatcher.Parent then
return Crown.GuiChanger.HitCatcher
end
local hc = Instance.new("Frame", gcState.gcContainer)
hc.Name = "HitCatcher"
hc.Size = UDim2.new(0, 0, 0, 0)
hc.BackgroundTransparency = 1
hc.ZIndex = 1
hc.Active = false
hc.Visible = false
if not gcState.gcInputBeganConn then
gcState.gcInputBeganConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
if input.KeyCode == Enum.KeyCode.Escape then
if Crown.GuiChanger.MoveMode then
Crown.SetGuiMoveMode(false)
gcState.syncMoveModeUiSetting(false)
toastMsg(
"HUD Layout Locked",
"Interactive move mode exited via Escape key.",
"Info",
2.2
)
return
end
end
if
input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch
then
if not gcState.isGuiChangerEnabled() or not Crown.GuiChanger.MoveMode then
return
end
if gameProcessed then
return
end
local clickPos = Vector2.new(input.Position.X, input.Position.Y)
if gcState.isPointOverCrownUi(clickPos) then
return
end
if MainFrame and MainFrame.Visible and gcState.isPointInGui(clickPos, MainFrame) then
return
end
gcState.scanPlayerGui()
local target = gcState.getElementAtPosition(clickPos)
if target then
gcState.selectElement(target)
if Crown.Settings["GUI Changer_Lock Dragging"] then
toastMsg(
"HUD Locked",
"Unlock dragging in the GUI Changer menu to reposition.",
"Warning",
2.2
)
return
end
gcState.startDrag(target, input)
else
gcState.deselectElement()
end
end
end)
table.insert(Crown.Connections, gcState.gcInputBeganConn)
end
if not gcState.gcInputChangedConn then
gcState.gcInputChangedConn = UserInputService.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement then
if not gcState.isGuiChangerEnabled() or not Crown.GuiChanger.MoveMode then
return
end
local pos = Vector2.new(input.Position.X, input.Position.Y)
if
not gcState.isPointOverCrownUi(pos)
and not (MainFrame and MainFrame.Visible and gcState.isPointInGui(pos, MainFrame))
then
gcState.updateHover(pos)
elseif Crown.GuiChanger.HoverBox then
Crown.GuiChanger.HoverBox.Visible = false
end
end
end)
table.insert(Crown.Connections, gcState.gcInputChangedConn)
end
Crown.GuiChanger.HitCatcher = hc
return hc
end
 function gcState.createToolbar()
if Crown.GuiChanger.Toolbar and Crown.GuiChanger.Toolbar.Parent then
return Crown.GuiChanger.Toolbar
end
local tb = Instance.new("Frame", gcState.gcContainer)
tb.Name = "Crown_GuiChangerToolbar"
tb.Size = UDim2.new(0, 520, 0, 34)
tb.Position = UDim2.new(0.5, 0, 0, 16)
tb.AnchorPoint = Vector2.new(0.5, 0)
tb.BackgroundColor3 = Palette.WindowBg
tb.BorderSizePixel = 0
tb.ZIndex = 999999
local tbCorner = Instance.new("UICorner", tb)
tbCorner.CornerRadius = UDim.new(0, 6)
local tbStroke = Instance.new("UIStroke", tb)
tbStroke.Color = Palette.BorderActive
tbStroke.Thickness = 1
local tbLayout = Instance.new("UIListLayout", tb)
tbLayout.FillDirection = Enum.FillDirection.Horizontal
tbLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tbLayout.Padding = UDim.new(0, 8)
local titleLbl = Instance.new("TextLabel", tb)
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(0, 110, 1, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.Ubuntu
titleLbl.RichText = true
titleLbl.Text = "<b>[GUI CHANGER]</b>"
titleLbl.TextColor3 = Palette.TextActive
titleLbl.TextSize = 10
titleLbl.TextXAlignment = Enum.TextXAlignment.Center
local statusLbl = Instance.new("TextLabel", tb)
statusLbl.Name = "StatusLbl"
statusLbl.Size = UDim2.new(0, 120, 1, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.Ubuntu
statusLbl.RichText = true
statusLbl.Text = "Click any HUD widget to drag & modify"
statusLbl.TextColor3 = Palette.TextMuted
statusLbl.TextSize = 8
statusLbl.TextXAlignment = Enum.TextXAlignment.Center
local snapBtn = Instance.new("TextButton", tb)
snapBtn.Name = "SnapBtn"
snapBtn.Size = UDim2.new(0, 68, 0, 22)
local isSnap = Crown.Settings["GUI Changer_Snap To Grid (10px)"] ~= false
snapBtn.BackgroundColor3 = isSnap and Color3.fromRGB(26, 26, 26) or Palette.ModuleBg
snapBtn.BorderSizePixel = 0
snapBtn.AutoButtonColor = false
snapBtn.Active = true
snapBtn.ZIndex = 10
snapBtn.Font = Enum.Font.Ubuntu
snapBtn.RichText = true
snapBtn.Text = "Snap: 10px"
snapBtn.TextColor3 = isSnap and Palette.TextActive or Palette.TextMuted
snapBtn.TextSize = 9
local sbC = Instance.new("UICorner", snapBtn)
sbC.CornerRadius = UDim.new(0, 4)
local sbS = Instance.new("UIStroke", snapBtn)
sbS.Color = isSnap and Palette.BorderActive or Palette.Border
sbS.Thickness = 1
snapBtn.MouseButton1Click:Connect(function()
local curSnap = Crown.Settings["GUI Changer_Snap To Grid (10px)"] ~= false
local newSnap = not curSnap
setOpt("GUI Changer_Snap To Grid (10px)", newSnap)
snapBtn.TextColor3 = newSnap and Palette.TextActive or Palette.TextMuted
snapBtn.BackgroundColor3 = newSnap and Color3.fromRGB(26, 26, 26) or Palette.ModuleBg
sbS.Color = newSnap and Palette.BorderActive or Palette.Border
end)
local hiddenBtn = Instance.new("TextButton", tb)
hiddenBtn.Name = "HiddenBtn"
hiddenBtn.Size = UDim2.new(0, 65, 0, 22)
hiddenBtn.BackgroundColor3 = Palette.ModuleBg
hiddenBtn.BorderSizePixel = 0
hiddenBtn.AutoButtonColor = false
hiddenBtn.Active = true
hiddenBtn.ZIndex = 10
hiddenBtn.Font = Enum.Font.Ubuntu
hiddenBtn.RichText = true
hiddenBtn.Text = "Hidden: 0"
hiddenBtn.TextColor3 = Palette.TextMuted
hiddenBtn.TextSize = 9
local hbC = Instance.new("UICorner", hiddenBtn)
hbC.CornerRadius = UDim.new(0, 4)
local hbS = Instance.new("UIStroke", hiddenBtn)
hbS.Color = Palette.Border
hbS.Thickness = 1
hiddenBtn.MouseButton1Click:Connect(function()
local drawer = gcState.createHiddenDrawer()
drawer.Visible = not drawer.Visible
if drawer.Visible then
gcState.updateHiddenDrawer()
end
end)
local resetBtn = Instance.new("TextButton", tb)
resetBtn.Name = "ResetBtn"
resetBtn.Size = UDim2.new(0, 60, 0, 22)
resetBtn.BackgroundColor3 = Palette.ModuleBg
resetBtn.BorderSizePixel = 0
resetBtn.AutoButtonColor = false
resetBtn.Active = true
resetBtn.ZIndex = 10
resetBtn.Font = Enum.Font.Ubuntu
resetBtn.RichText = true
resetBtn.Text = "Reset All"
resetBtn.TextColor3 = Palette.TextMuted
resetBtn.TextSize = 9
local rbC = Instance.new("UICorner", resetBtn)
rbC.CornerRadius = UDim.new(0, 4)
local rbS = Instance.new("UIStroke", resetBtn)
rbS.Color = Palette.Border
rbS.Thickness = 1
resetBtn.MouseButton1Click:Connect(function()
Crown.ResetSkinChanger()
end)
local doneBtn = Instance.new("TextButton", tb)
doneBtn.Name = "DoneBtn"
doneBtn.Size = UDim2.new(0, 75, 0, 22)
doneBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
doneBtn.BorderSizePixel = 0
doneBtn.AutoButtonColor = false
doneBtn.Active = true
doneBtn.ZIndex = 10
doneBtn.Font = Enum.Font.Ubuntu
doneBtn.RichText = true
doneBtn.Text = "Done & Lock"
doneBtn.TextColor3 = Palette.TextActive
doneBtn.TextSize = 9
local dbC = Instance.new("UICorner", doneBtn)
dbC.CornerRadius = UDim.new(0, 4)
local dbS = Instance.new("UIStroke", doneBtn)
dbS.Color = Palette.BorderActive
dbS.Thickness = 1
doneBtn.MouseButton1Click:Connect(function()
Crown.SetGuiMoveMode(false)
gcState.syncMoveModeUiSetting(false)
toastMsg(
"HUD Layout Locked",
"Interactive move mode exited. Custom positions preserved.",
"Info",
2.6
)
end)
local tbDragging = false
local tbStartPos, tbDragStart
tb.InputBegan:Connect(function(input)
if
input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch
then
tbDragging = true
tbDragStart = input.Position
tbStartPos = tb.Position
local moveC, endC
moveC = UserInputService.InputChanged:Connect(function(moveInput)
if
tbDragging
and (
(
moveInput.UserInputType == Enum.UserInputType.MouseMovement
and input.UserInputType == Enum.UserInputType.MouseButton1
) or (moveInput.UserInputType == Enum.UserInputType.Touch and moveInput == input)
)
then
local delta = moveInput.Position - tbDragStart
tb.Position = UDim2.new(
tbStartPos.X.Scale,
tbStartPos.X.Offset + delta.X,
tbStartPos.Y.Scale,
tbStartPos.Y.Offset + delta.Y
)
end
end)
endC = UserInputService.InputEnded:Connect(function(endInput)
if endInput == input then
tbDragging = false
if moveC then
moveC:Disconnect()
end
if endC then
endC:Disconnect()
end
end
end)
end
end)
Crown.GuiChanger.Toolbar = tb
gcState.updateToolbarCount()
return tb
end
gcState.pGuiDescConn = nil
 function gcState.disconnectPlayerGuiWatcher()
if gcState.pGuiDescConn then
pcall(function()
gcState.pGuiDescConn:Disconnect()
end)
gcState.pGuiDescConn = nil
end
end
 function gcState.connectPlayerGuiWatcher()
gcState.disconnectPlayerGuiWatcher()
if not gcState.isGuiChangerEnabled() then
return
end
local pGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if not pGui then
return
end
gcState.pGuiDescConn = pGui.DescendantAdded:Connect(function(desc)
if not gcState.isGuiChangerEnabled() then
return
end
task.defer(function()
if not gcState.isGuiChangerEnabled() then
return
end
if not desc or not desc.Parent then
return
end
if desc:IsA("ScreenGui") then
gcState.scanScreenGuiWidgets(desc)
for _, entry in pairs(Crown.GuiChanger.Tracked) do
gcState.applyTransform(entry)
end
elseif gcState.isEligibleHudWidget(desc) then
local entry = gcState.registerElement(desc)
if entry then
gcState.applyTransform(entry)
end
end
end)
end)
end
end
local function skinPhase7()
function Crown.SetGuiMoveMode(enabled)
if gcState.isSyncingMoveUi and Crown.GuiChanger.MoveMode == (enabled == true) then
return
end
if enabled and Crown.IsPremium ~= true then
toastMsg("Premium Required", "GUI Changer is exclusive to Premium tier users.", "warning")
gcState.syncMoveModeUiSetting(false)
enabled = false
end
if enabled and not gcState.isGuiChangerEnabled() then
toastMsg(
"GUI Changer Disabled",
"Enable GUI Changer first before entering Interactive Move Mode.",
"info",
2.2
)
gcState.syncMoveModeUiSetting(false)
enabled = false
end
Crown.GuiChanger.MoveMode = (enabled == true)
gcState.gcContainer.Enabled = (enabled == true)
if enabled then
gcState.scanPlayerGui()
gcState.createHitCatcher()
gcState.createToolbar()
gcState.createHiddenDrawer()
if Crown.GuiChanger.Toolbar then
Crown.GuiChanger.Toolbar.Visible = true
end
else
gcState.deselectElement()
if Crown.GuiChanger.Toolbar and Crown.GuiChanger.Toolbar.Parent then
Crown.GuiChanger.Toolbar.Visible = false
end
if Crown.GuiChanger.HiddenDrawer and Crown.GuiChanger.HiddenDrawer.Parent then
Crown.GuiChanger.HiddenDrawer.Visible = false
end
if Crown.GuiChanger.HoverBox and Crown.GuiChanger.HoverBox.Parent then
Crown.GuiChanger.HoverBox.Visible = false
end
if Crown.GuiChanger.SelectionBox and Crown.GuiChanger.SelectionBox.Parent then
Crown.GuiChanger.SelectionBox.Visible = false
end
if Crown.GuiChanger.ActionToolbar and Crown.GuiChanger.ActionToolbar.Parent then
Crown.GuiChanger.ActionToolbar.Visible = false
end
end
if Crown.SyncMouseBehavior then
pcall(Crown.SyncMouseBehavior)
end
end
function Crown.SetGuiTargetCategory(category)
Crown.GuiChanger.ActiveCategory = category
if Crown.GuiChanger.Toolbar and Crown.GuiChanger.Toolbar.Parent then
local statusLbl = Crown.GuiChanger.Toolbar:FindFirstChild("StatusLbl")
if statusLbl then
statusLbl.Text = "Filter: " .. category
end
end
end
function Crown.SetGuiOutlineVisible(visible)
Crown.GuiChanger.OutlinesVisible = visible
if Crown.GuiChanger.SelectionBox then
Crown.GuiChanger.SelectionBox.Visible = visible
and Crown.GuiChanger.MoveMode
and (Crown.GuiChanger.SelectedEntry ~= nil)
end
end
function Crown.UnhideAllGuiElements()
for _, entry in pairs(Crown.GuiChanger.HiddenList) do
entry.IsHidden = false
gcState.applyTransform(entry)
end
table.clear(Crown.GuiChanger.HiddenList)
gcState.updateToolbarCount()
if gcState.updateSelectionBox then
gcState.updateSelectionBox()
end
if gcState.updateHiddenDrawer then
gcState.updateHiddenDrawer()
end
toastMsg("All Elements Restored", "All game interface elements are now visible.", "Info", 2.5)
end
function Crown.ApplyGuiSliderTransform(transformType, value)
if Crown.IsPremium ~= true then
return
end
local cat = Crown.GuiChanger.ActiveCategory or "All"
local offsets = Crown.GuiChanger.CategoryOffsets[cat]
if not offsets then
offsets = { X = 0, Y = 0, Scale = 1.0, Transparency = 0 }
Crown.GuiChanger.CategoryOffsets[cat] = offsets
end
if transformType == "X" then
offsets.X = value
elseif transformType == "Y" then
offsets.Y = value
elseif transformType == "Scale" then
offsets.Scale = value
elseif transformType == "Transparency" then
offsets.Transparency = value
end
if not gcState.isGuiChangerEnabled() then
return
end
gcState.scanPlayerGui()
for _, entry in pairs(Crown.GuiChanger.Tracked) do
if cat == "All" or entry.Category == cat then
gcState.applyTransform(entry)
end
end
if Crown.GuiChanger.SelectedEntry then
gcState.updateSelectionBox(Crown.GuiChanger.SelectedEntry)
end
end
 function gcState.clearAllTrackedAndRevert()
for _, entry in pairs(Crown.GuiChanger.Tracked) do
gcState.revertEntry(entry)
if entry.AncestryConn then
pcall(function()
entry.AncestryConn:Disconnect()
end)
entry.AncestryConn = nil
end
end
table.clear(Crown.GuiChanger.Tracked)
table.clear(Crown.GuiChanger.HiddenList)
gcState.deselectElement()
gcState.updateToolbarCount()
if gcState.updateHiddenDrawer then
pcall(gcState.updateHiddenDrawer)
end
end
function Crown.ToggleGuiChanger(state)
if state == true and Crown.IsPremium ~= true then
toastMsg("Premium Required", "GUI Changer is exclusive to Premium tier users.", "warning")
return
end
if state == true then
gcState.connectPlayerGuiWatcher()
gcState.scanPlayerGui()
for _, entry in pairs(Crown.GuiChanger.Tracked) do
gcState.applyTransform(entry)
end
if Crown.Settings["GUI Changer_Interactive Move Mode"] == true then
Crown.SetGuiMoveMode(true)
end
else
gcState.disconnectPlayerGuiWatcher()
Crown.SetGuiMoveMode(false)
gcState.syncMoveModeUiSetting(false)
gcState.clearAllTrackedAndRevert()
end
end
function Crown.ResetSkinChanger()
for _, offsets in pairs(Crown.GuiChanger.CategoryOffsets) do
offsets.X = 0
offsets.Y = 0
offsets.Scale = 1.0
offsets.Transparency = 0
end
for _, entry in pairs(Crown.GuiChanger.Tracked) do
entry.DragOffsetX = 0
entry.DragOffsetY = 0
entry.IsHidden = false
gcState.revertEntry(entry)
end
table.clear(Crown.GuiChanger.HiddenList)
gcState.deselectElement()
gcState.updateToolbarCount()
if gcState.updateHiddenDrawer then
pcall(gcState.updateHiddenDrawer)
end
setOpt("GUI Changer_Offset X", 0)
setOpt("GUI Changer_Offset Y", 0)
setOpt("GUI Changer_Scale Multiplier", 1.0)
setOpt("GUI Changer_HUD Transparency", 0)
if Crown.Setters["GUI Changer_Offset X"] then
pcall(Crown.Setters["GUI Changer_Offset X"], 0)
end
if Crown.Setters["GUI Changer_Offset Y"] then
pcall(Crown.Setters["GUI Changer_Offset Y"], 0)
end
if Crown.Setters["GUI Changer_Scale Multiplier"] then
pcall(Crown.Setters["GUI Changer_Scale Multiplier"], 1.0)
end
if Crown.Setters["GUI Changer_HUD Transparency"] then
pcall(Crown.Setters["GUI Changer_HUD Transparency"], 0)
end
if not Crown._Teleporting and not Crown._Unloaded then
toastMsg(
"HUD Positions Reset",
"All game interface elements restored to stock positions & visibility.",
"Info",
3.0
)
end
end
end
local function skinPhase8()
gcState.lastScanTick = 0
 function gcState.throttledScan()
if not gcState.isGuiChangerEnabled() then
if Crown.GuiChanger.MoveMode or gcState.gcContainer.Enabled then
Crown.SetGuiMoveMode(false)
end
return
end
local now = tick()
if (now - gcState.lastScanTick) < 0.8 then
return
end
gcState.lastScanTick = now
gcState.connectPlayerGuiWatcher()
gcState.scanPlayerGui()
for _, entry in pairs(Crown.GuiChanger.Tracked) do
gcState.applyTransform(entry)
end
end
if LocalPlayer then
local charConn = LocalPlayer.CharacterAdded:Connect(function()
task.delay(1.0, gcState.throttledScan)
end)
table.insert(Crown.Connections, charConn)
local childConn = LocalPlayer.ChildAdded:Connect(function(ch)
if ch and ch:IsA("PlayerGui") and gcState.isGuiChangerEnabled() then
task.defer(gcState.throttledScan)
end
end)
table.insert(Crown.Connections, childConn)
end
local cam = workspace.CurrentCamera
if cam then
local camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
if Crown.GuiChanger.MoveMode and Crown.GuiChanger.SelectedEntry then
gcState.updateSelectionBox(Crown.GuiChanger.SelectedEntry)
end
end)
table.insert(Crown.Connections, camConn)
end
if gcState.isGuiChangerEnabled() then
gcState.connectPlayerGuiWatcher()
gcState.scanPlayerGui()
for _, entry in pairs(Crown.GuiChanger.Tracked) do
gcState.applyTransform(entry)
end
end
end
function Crown.InitSkinChanger()
gcState = {}
skinPhase1()
skinPhase2()
skinPhase3()
skinPhase4()
skinPhase5()
skinPhase6()
skinPhase7()
skinPhase8()
end
function Crown.InitKillerCam()
return Crown._RunMod("InitKillerCam", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isSettingActive = isSettingActive, toastMsg = toastMsg }
end)()
end
function Crown.InitAntiBlind()
return Crown._RunMod("InitAntiBlind", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, RunService = RunService, Lighting = Lighting, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller, toastMsg = toastMsg }
end)()
end
function Crown.InitBreakSpd()
return Crown._RunMod("InitBreakSpd", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, isKiller = isKiller, setOpt = setOpt }
end)()
end
function Crown.InitSpoof()
return Crown._RunMod("InitSpoof", function()
return { CoreGui = CoreGui, Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ScreenGui = ScreenGui, isKiller = isKiller, isSettingActive = isSettingActive, toastMsg = toastMsg }
end)()
end
function Crown.InitFlowstate()
return Crown._RunMod("InitFlowstate", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, RunService = RunService, ScreenGui = ScreenGui, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isSettingActive = isSettingActive, toastMsg = toastMsg }
end)()
end
function Crown.InitTraversal()
return Crown._RunMod("InitTraversal", function()
return { CollectionService = CollectionService, Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, RunService = RunService, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isSettingActive = isSettingActive, setOpt = setOpt, toastMsg = toastMsg }
end)()
end
function Crown.InitTrajectories()
return Crown._RunMod("InitTrajectories", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunService, isKiller = isKiller, isSettingActive = isSettingActive }
end)()
end
function Crown.InitLocoEngine()
return Crown._RunMod("InitLocoEngine", function()
return { CollectionService = CollectionService, Crown = Crown, LocalPlayer = LocalPlayer, RunService = RunService, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, setOpt = setOpt }
end)()
end
function Crown.InitTwistCharge()
return Crown._RunMod("InitTwistCharge", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, RunService = RunService, setOpt = setOpt }
end)()
end
function Crown.InitArmVisuals()
return Crown._RunMod("InitArmVisuals", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, RunService = RunService, setOpt = setOpt }
end)()
end
function Crown.InitTrajectoryLine()
return Crown._RunMod("InitTrajectoryLine", function()
return { Crown = Crown }
end)()
end
function Crown.InitAbilityEngine()
return Crown._RunMod("InitAbilityEngine", function()
return { Crown = Crown, KILLER_DEFS = KILLER_DEFS, Players = Players, RunService = RunService, getKillerArchetype = getKillerArchetype, isKiller = isKiller, toastMsg = toastMsg }
end)()
end
function Crown.InitBanner()
return Crown._RunMod("InitBanner", function()
return { Crown = Crown, KILLER_DEFS = KILLER_DEFS, LocalPlayer = LocalPlayer, Palette = Palette, Players = Players, RunService = RunService, ScreenGui = ScreenGui, bindSkin = bindSkin, getKillerArchetype = getKillerArchetype, isKiller = isKiller, setOpt = setOpt }
end)()
end
function Crown.InitMwEngine()
return Crown._RunMod("InitMwEngine", function()
return { CollectionService = CollectionService, Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, RunService = RunService, UserInputService = UserInputService, isInActiveGameTeam = isInActiveGameTeam, isKiller = isKiller, isSettingActive = isSettingActive, setOpt = setOpt, toastMsg = toastMsg }
end)()
end
focusRailTab("Dashboard")
function Crown.InitFlashAim()
return Crown._RunMod("InitFlashAim", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, RunService = RunService, isKiller = isKiller, setOpt = setOpt }
end)()
end
Crown.ShuffleMenuOrder = function()
local rngState = 7301145
local function nextRand()
rngState = (rngState * 48271) % 2147483647
return rngState / 2147483647
end
local function shuffleItems(items)
for i = #items, 2, -1 do
local j = math.floor(nextRand() * i) + 1
if j < 1 then
j = 1
end
items[i], items[j] = items[j], items[i]
end
return items
end
local touched = 0
for tabId, page in pairs(Crown.TabPages or {}) do
if tabId ~= "Configs" then
local scroll = page and page:FindFirstChild("Scroll")
if scroll then
for _, layout in ipairs(scroll:GetDescendants()) do
if layout:IsA("UIListLayout") then
local holder = layout.Parent
if holder then
local isColumn = (holder.Name == "LeftColumn" or holder.Name == "RightColumn")
local isCardBody = (holder.Name == "Content" and holder.Parent ~= nil and string.sub(tostring(holder.Parent.Name), 1, 5) == "Card_")
if isColumn or isCardBody then
local kids = {}
for _, ch in ipairs(holder:GetChildren()) do
if ch:IsA("GuiObject") then
kids[#kids + 1] = ch
end
end
if #kids > 1 then
shuffleItems(kids)
for idx, kid in ipairs(kids) do
kid.LayoutOrder = idx
end
touched = touched + 1
end
end
end
end
end
end
end
end
print("[RICK v1] order shuffle applied to " .. tostring(touched) .. " containers")
end
function Crown.InitMatchSync()
return Crown._RunMod("InitMatchSync", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, RunService = RunService, isInActiveGameTeam = isInActiveGameTeam, toastMsg = toastMsg }
end)()
end
function Crown.InitV42Utility()
local afkConn42 = nil
local function afkSet42(on42)
if afkConn42 then
pcall(function()
afkConn42:Disconnect()
end)
afkConn42 = nil
end
if on42 and LocalPlayer then
pcall(function()
afkConn42 = LocalPlayer.Idled:Connect(function()
pcall(function()
local vu42 = game:GetService("VirtualUser")
vu42:CaptureController()
vu42:ClickButton2(Vector2.new())
end)
end)
table.insert(Crown.Connections, afkConn42)
end)
end
end
task.spawn(function()
local last42 = nil
while not Crown._Unloaded do
local on42 = Crown.Settings["Utility & Server_Anti AFK"] == true
if on42 ~= (last42 == true) then
afkSet42(on42)
last42 = on42
end
task.wait(2)
end
afkSet42(false)
end)
task.spawn(function()
local todOrig42 = nil
while not Crown._Unloaded do
local on42 = Crown.Settings["Utility & Server_Time of Day Custom"] == true
if on42 then
if todOrig42 == nil then
pcall(function()
todOrig42 = Lighting.ClockTime
end)
end
local v42 = tonumber(Crown.Settings["Utility & Server_Time of Day"]) or 14
pcall(function()
if math.abs(Lighting.ClockTime - v42) > 0.01 then
Lighting.ClockTime = v42
end
end)
elseif todOrig42 ~= nil then
pcall(function()
Lighting.ClockTime = todOrig42
end)
todOrig42 = nil
end
task.wait(0.5)
end
end)
function Crown.RejoinServer42()
pcall(function()
toastMsg("Utility", "Rejoin server...", "info")
end)
task.delay(0.2, function()
local ts42 = game:GetService("TeleportService")
local ok42 = pcall(function()
ts42:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)
if not ok42 then
pcall(function()
ts42:TeleportAsync(game.PlaceId, { LocalPlayer }, nil)
end)
end
end)
end
local espKeys42 = {
"Survivor ESP_Enabled", "Me ESP_Enabled", "Generator ESP_Enabled",
"Exit Gate ESP_Enabled", "Hook ESP_Enabled", "Pallet ESP_Enabled",
"Vaults ESP_Enabled", "Bear Trap ESP_Enabled", "Zombie ESP_Enabled",
}
function Crown.ClearAllEsp42()
for _, k42 in ipairs(espKeys42) do
if Crown.ApplyOpt then
pcall(Crown.ApplyOpt, k42, false)
else
Crown.Settings[k42] = false
end
end
if Crown.RefreshEspWorld then
pcall(Crown.RefreshEspWorld)
end
pcall(function()
toastMsg("ESP", "All ESP disabled.", "info")
end)
end
end
function Crown.InitV42SkillSpeed()
task.spawn(function()
while not Crown._Unloaded do
-- the game's generator needle lasts 1.3s * skillcheckspeed, so a smaller number spins faster
local v42 = ({ ["Normal"] = 1, ["Fast"] = 0.5, ["Very Fast"] = 0.3, ["Max"] = 0.2 })[Crown.Settings["Auto Skill Check_Needle Speed"]] or 0.5
Crown.SC_FORCED_SPEED = v42
local on42 = (v42 < 0.999 or v42 > 1.001)
and (Crown.Settings["Auto Skill Check_Enabled"] == true
or Crown.Settings["Auto Skill Check Engine_Enabled"] == true)
local ch42 = LocalPlayer and LocalPlayer.Character
if ch42 then
pcall(function()
if on42 then
if ch42:GetAttribute("skillcheckspeed") ~= v42 then
ch42:SetAttribute("skillcheckspeed", v42)
ch42:SetAttribute("SkillCheckSpeed", v42)
end
else
if ch42:GetAttribute("skillcheckspeed") ~= nil then
ch42:SetAttribute("skillcheckspeed", nil)
ch42:SetAttribute("SkillCheckSpeed", nil)
end
end
end)
end
task.wait(0.5)
end
end)
end
function Crown.InitV42AutoPallet()
return Crown._RunMod("InitV42AutoPallet", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller, toastMsg = toastMsg }
end)()
end
function Crown.InitSpearLongRange()
return Crown._RunMod("InitSpearLongRange", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, Players = Players, RunService = RunService, toastMsg = toastMsg }
end)()
end
function Crown.InitAntiStun()
return Crown._RunMod("InitAntiStun", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller }
end)()
end
function Crown.InitAutoDisarm()
return Crown._RunMod("InitAutoDisarm", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller, toastMsg = toastMsg }
end)()
end
function Crown.InitAntiStun()
return Crown._RunMod("InitAntiStun", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller }
end)()
end
function Crown.InitInfiniteLunge()
return Crown._RunMod("InitInfiniteLunge", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller }
end)()
end
function Crown.InitAutoPalletDrop()
return Crown._RunMod("InitAutoPalletDrop", function()
return { Crown = Crown, LocalPlayer = LocalPlayer, ReplicatedStorage = ReplicatedStorage, isKiller = isKiller }
end)()
end
function Crown.InitV42TofValidator()
if Crown._TofValidatorOn42 then
return
end
Crown._TofValidatorOn42 = true
Crown._TofTrust42 = "BELUM DIUKUR"
task.spawn(function()
local vb42 = nil
pcall(function()
local rem42 = ReplicatedStorage:FindFirstChild("Remotes")
vb42 = rem42 and rem42:FindFirstChild("VisualizeBullet")
if not vb42 and rem42 then
vb42 = rem42:FindFirstChild("VisualizeBullet", true)
end
end)
if not vb42 then
Crown._TofTrust42 = "REMOTE GAK KETEMU"
print("[RICK v1] C3.1 TOF validator: Remotes.VisualizeBullet gak ketemu - status MATI (hitreg pindah remote)")
return
end
pcall(function()
vb42.OnClientEvent:Connect(function(origin42, endpoint42)
if Crown.Settings["Silent Aim_TOF Trust Validator"] == false then
return
end
local last42 = Crown._TofLastAim42
if not last42 or (os.clock() - last42.t) > 1.0 then
return
end
pcall(function()
if typeof(endpoint42) ~= "Vector3" then
return
end
local d42 = (endpoint42 - last42.pos).Magnitude
local prev42 = Crown._TofTrust42
if d42 <= 4 then
Crown._TofTrust42 = "TRUST ENDPOINT"
elseif typeof(origin42) == "Vector3" and last42.dir then
local sv42 = (endpoint42 - origin42)
if sv42.Magnitude > 0.01 then
local ang42 = math.deg(math.acos(math.clamp(sv42.Unit:Dot(last42.dir), -1, 1)))
Crown._TofTrust42 = (ang42 <= 5) and "TRUST DIRECTION" or "TOF MATI"
else
Crown._TofTrust42 = "TOF MATI"
end
else
Crown._TofTrust42 = "TOF MATI"
end
if Crown._TofTrust42 ~= prev42 then
print("[RICK v1] C3.1 TOF trust status: " .. Crown._TofTrust42)
end
end)
end)
end)
end)
end
function Crown.InitV42KickGuard()
Crown._KickGuardOn42 = false
Crown.ApplyKickGuard42 = function(on42)
on42 = (on42 == true)
if on42 == Crown._KickGuardOn42 then
return
end
if on42 then
if type(hookfunction) ~= "function" then
pcall(function()
toastMsg("Kick Guard", "Executor does not support hookfunction - guard cannot be enabled.", "error")
end)
Crown.Settings["Utility & Server_Kick Guard"] = false
return
end
local ok42 = pcall(function()
Crown._KickGuardOld42 = hookfunction(LocalPlayer.Kick, function(self42, reason42)
task.spawn(function()
pcall(function()
toastMsg("Kick Guard", "Client kick BLOCKED - reason: " .. tostring(reason42 or "?"), "warning")
end)
end)
return nil
end)
end)
Crown._KickGuardOn42 = ok42 and Crown._KickGuardOld42 ~= nil
if Crown._KickGuardOn42 then
pcall(function()
toastMsg("Kick Guard", "Active - client-side anti-cheat kicks are blocked (server kicks still go through).", "success")
end)
else
Crown.Settings["Utility & Server_Kick Guard"] = false
end
else
pcall(function()
if Crown._KickGuardOld42 and type(hookfunction) == "function" then
hookfunction(LocalPlayer.Kick, Crown._KickGuardOld42)
end
end)
Crown._KickGuardOld42 = nil
Crown._KickGuardOn42 = false
end
end
end
function Crown.InitV42ClientFx()
local applied42 = false
local conn42 = nil
local function cfPath42()
local ps42 = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
local es42 = ps42 and ps42:FindFirstChild("EffectScripts")
return es42 and es42:FindFirstChild("ClientFX")
end
task.spawn(function()
while not Crown._Unloaded do
local on42 = Crown.Settings["Performance Mode & Max FPS Cap_No Render ClientFX (Hard Perf)"] == true
if on42 and not applied42 then
pcall(function()
local cf42 = cfPath42()
if cf42 then
cf42.Disabled = true
applied42 = true
end
end)
if applied42 and not conn42 then
pcall(function()
conn42 = workspace.DescendantAdded:Connect(function(ch42)
if ch42.Parent and ch42.Parent.Name == "Runtime" then
task.defer(function()
pcall(function()
if ch42:IsA("ParticleEmitter") or ch42:IsA("Beam") or ch42:IsA("Trail")
or ch42:IsA("Fire") or ch42:IsA("Smoke") or ch42:IsA("Sparkles") then
ch42.Enabled = false
end
end)
end)
end
end)
end)
if conn42 then
table.insert(Crown.Connections, conn42)
end
end
elseif not on42 and applied42 then
pcall(function()
local cf42 = cfPath42()
if cf42 then
cf42.Disabled = false
end
end)
if conn42 then
pcall(function()
conn42:Disconnect()
end)
conn42 = nil
end
applied42 = false
end
task.wait(1)
end
end)
end
function Crown.InitV42Boot42()
task.delay(1.5, function()
if Crown.Settings["Utility & Server_Kick Guard"] == true then
pcall(Crown.ApplyKickGuard42, true)
end
end)
end
local function runInit(fn)
if type(fn) == "function" then
pcall(fn)
end
local sm = (getgenv and getgenv() or _G).RICK_SMOOTH
if sm then sm() end
end
runInit(Crown.RestoreKey)
runInit(Crown.InitTwistCharge)
runInit(Crown.InitArmVisuals)
runInit(Crown.InitTrajectoryLine)
runInit(Crown.InitAbilityEngine)
runInit(Crown.InitBanner)
runInit(Crown.InitSkillCheck)
runInit(Crown.InitEnvOverrides)
runInit(Crown.InitEspEngine)
runInit(Crown.InitOverlayEngine)
runInit(Crown.InitPerfMode)
runInit(Crown.InitCustomization)
runInit(Crown.InitParry)
runInit(Crown.InitTofSilentAim)
runInit(Crown.InitFlaskSilentAim)
runInit(Crown.InitShield)
runInit(Crown.InitAbyssDodge)
runInit(Crown.InitSpearEngine)
runInit(Crown.InitSpearLongRange)
runInit(Crown.InitVeilSpearFx)
runInit(Crown.InitHellHands)
runInit(Crown.InitSkinChanger)
runInit(Crown.InitLocoEngine)
runInit(Crown.InitKillerCam)
runInit(Crown.InitAntiBlind)
runInit(Crown.InitBreakSpd)
runInit(Crown.InitSpoof)
runInit(Crown.InitFlowstate)
runInit(Crown.InitTraversal)
runInit(Crown.InitTrajectories)
runInit(Crown.InitMwEngine)
runInit(Crown.InitFlashAim)
runInit(Crown.InitMatchSync)
runInit(Crown.InitV42Utility)
runInit(Crown.InitV42SkillSpeed)
runInit(Crown.InitAutoDisarm)
runInit(Crown.InitAutoPalletDrop)
runInit(Crown.InitInfiniteLunge)
runInit(Crown.InitAntiStun)
runInit(Crown.InitV42TofValidator)
runInit(Crown.InitV42KickGuard)
runInit(Crown.InitV42ClientFx)
runInit(Crown.InitV42Boot42)

local HR_ADMIN_KEY = "ADMIN481"
local HR_CLOUD_URL = _G.HR_CLOUD_URL or ""
local HR_LOG_WEBHOOK = _G.HR_LOG_WEBHOOK or ""
local HR_ONLINE_WINDOW = 120
local HR_SYNC_INTERVAL = 60

function Crown.InitControlCenter()
return Crown._RunMod("InitControlCenter", function()
return { Crown = Crown, HR_CLOUD_URL = HR_CLOUD_URL, HR_LOG_WEBHOOK = HR_LOG_WEBHOOK, HR_ONLINE_WINDOW = HR_ONLINE_WINDOW, HR_SYNC_INTERVAL = HR_SYNC_INTERVAL, LocalPlayer = LocalPlayer, UserInputService = UserInputService, getHWID = getHWID, getRequestFunction = getRequestFunction, toastMsg = toastMsg }
end)()
end

runInit(function()
local okFX, errFX = pcall(function()
local TweenService = game:GetService("TweenService")
local function fxTween(inst, props, dur, style, dir)
local t = TweenService:Create(
inst,
TweenInfo.new(dur or 0.25, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
props
)
t:Play()
return t
end
local mf = Crown.MainFrame
if not mf or not mf.Parent then
return
end
local NEON1 = Color3.fromRGB(96, 178, 255)
local NEON2 = Color3.fromRGB(74, 148, 240)
local SILVER = Color3.fromRGB(234, 240, 244)
local alive = function(obj)
return obj and obj.Parent ~= nil and (not Crown._Unloaded)
end
local sweepSeq = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.5, 0.15),
NumberSequenceKeypoint.new(1, 1),
})
pcall(function()
local stroke = Instance.new("UIStroke")
stroke.Name = "CrownNeonBorder"
stroke.Color = NEON1
stroke.Thickness = 1.6
stroke.Transparency = 0.08
stroke.Parent = mf
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, NEON1),
ColorSequenceKeypoint.new(0.30, SILVER),
ColorSequenceKeypoint.new(0.55, NEON2),
ColorSequenceKeypoint.new(0.80, Color3.fromRGB(90, 160, 255)),
ColorSequenceKeypoint.new(1.00, SILVER),
})
grad.Rotation = 35
grad.Parent = stroke
Crown._NeonBorder = stroke
Crown._NeonBorderGrad = grad
task.spawn(function()
while alive(stroke) do
local t = fxTween(grad, { Offset = Vector2.new(1, 0.15) }, 2.6, Enum.EasingStyle.Linear)
t.Completed:Wait()
if alive(stroke) then
grad.Offset = Vector2.new(-1, -0.15)
end
end
end)
end)
pcall(function()
local sb = Crown.Sidebar
if sb and sb.Parent then
local ss = Instance.new("UIStroke")
ss.Name = "CrownSidebarGlow"
ss.Color = Color3.fromRGB(96, 66, 150)
ss.Thickness = 1
ss.Transparency = 0.55
ss.Parent = sb
end
end)
pcall(function()
local bar = mf:FindFirstChild("TopAccentBar")
if bar then
local g = bar:FindFirstChildOfClass("UIGradient")
if g then
g.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(0.45, NEON1),
ColorSequenceKeypoint.new(0.65, NEON2),
ColorSequenceKeypoint.new(1.00, SILVER),
})
task.spawn(function()
while alive(bar) do
local t = fxTween(g, { Offset = Vector2.new(1, 0) }, 3.2, Enum.EasingStyle.Linear)
t.Completed:Wait()
if alive(bar) then
g.Offset = Vector2.new(-1, 0)
end
end
end)
end
end
end)
pcall(function()
local ht = mf:FindFirstChild("HeaderTitle")
if ht then
local g = Instance.new("UIGradient")
g.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(0.42, Color3.fromRGB(214, 200, 255)),
ColorSequenceKeypoint.new(0.50, SILVER),
ColorSequenceKeypoint.new(1.00, Color3.fromRGB(196, 170, 255)),
})
g.Offset = Vector2.new(-1, 0)
g.Parent = ht
task.spawn(function()
while alive(ht) do
local t = fxTween(g, { Offset = Vector2.new(1, 0) }, 2.4, Enum.EasingStyle.Linear)
t.Completed:Wait()
if alive(ht) then
task.wait(2.5)
end
end
end)
end
end)
pcall(function()
local layer = Instance.new("Frame")
layer.Name = "CrownDustLayer"
layer.Size = UDim2.fromScale(1, 1)
layer.BackgroundTransparency = 1
layer.ClipsDescendants = true
layer.ZIndex = 0
layer.Parent = mf
local dustColors = { NEON1, NEON2, SILVER }
task.spawn(function()
while alive(layer) do
local p = Instance.new("Frame")
local sz = math.random(3, 6)
p.Name = "CrownDust"
p.Size = UDim2.fromOffset(sz, sz)
p.BackgroundColor3 = dustColors[math.random(1, #dustColors)]
p.BackgroundTransparency = math.random(35, 70) / 100
p.BorderSizePixel = 0
p.ZIndex = 1
local pc = Instance.new("UICorner", p)
pc.CornerRadius = UDim.new(1, 0)
local startX = math.random(8, 92) / 100
p.Position = UDim2.new(startX, 0, 1.05, 0)
p.Parent = layer
local drift = (math.random() - 0.5) * 0.3
local endX = math.clamp(startX + drift, 0.06, 0.94)
local dur = math.random(50, 90) / 10
local t = fxTween(p, {
Position = UDim2.new(endX, 0, -0.08, 0),
BackgroundTransparency = 0.95,
}, dur, Enum.EasingStyle.Linear)
t.Completed:Connect(function()
pcall(function()
p:Destroy()
end)
end)
task.wait(math.random(7, 15) / 10)
end
end)
end)
pcall(function()
local conn
conn = mf:GetPropertyChangedSignal("Visible"):Connect(function()
if not mf.Visible then
return
end
pcall(function()
local basePos = mf.Position
mf.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset, basePos.Y.Scale, basePos.Y.Offset + 10)
fxTween(mf, { Position = basePos }, 0.32, Enum.EasingStyle.Back)
end)
pcall(function()
if Crown._NeonBorder then
Crown._NeonBorder.Thickness = 3.2
fxTween(Crown._NeonBorder, { Thickness = 1.6 }, 0.55)
end
end)
end)
pcall(function()
if Crown.Connections then
table.insert(Crown.Connections, conn)
end
end)
end)
pcall(function()
local mb = Crown.MobileButton
if mb then
local mbs = mb:FindFirstChildOfClass("UIStroke")
if mbs then
local up = true
task.spawn(function()
while alive(mb) do
if mf.Visible then
task.wait(0.6)
else
local target = up and { Thickness = 3.2, Transparency = 0.05 } or { Thickness = 1.6, Transparency = 0.45 }
local t = fxTween(mbs, target, 0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
t.Completed:Wait()
up = not up
end
end
end)
end
end
end)
pcall(function()
for _, btn in pairs(Crown.TabButtons or {}) do
pcall(function()
btn.MouseButton1Click:Connect(function()
local tst = btn:FindFirstChildOfClass("UIStroke")
if tst then
tst.Thickness = 2.6
fxTween(tst, { Thickness = 1 }, 0.35)
end
end)
end)
end
end)
pcall(function()
local wm = mf:FindFirstChild("Watermark")
if wm then
wm.Text = "RICK v1"
end
end)
pcall(function()
local oldSync = Crown.SyncSkin
if type(oldSync) == "function" then
Crown.SyncSkin = function()
pcall(oldSync)
pcall(function()
if Crown._NeonBorder and Crown.ThemeState and Crown.ThemeState.Accent then
Crown._NeonBorder.Color = Crown.ThemeState.Accent:Lerp(Color3.fromRGB(255, 255, 255), 0.12)
end
end)
end
end
end)
end)
if not okFX then
pcall(function()
warn("[HR] Crown Neon FX layer error: " .. tostring(errFX))
end)
end
end)
runInit(function()
end)
runInit(function()
local okTE, errTE = pcall(function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local function safeToast(title, msg, ttype, dur)
pcall(function()
local kind = (ttype == "success" and "ok") or ((ttype == "warning" or ttype == "error") and "off") or "info"
if _G.Notif then
_G.Notif(title, msg, kind)
elseif Crown.Notify then
Crown.Notify(title, msg, ttype or "info")
end
end)
end
local function isKillerRole()
local isK = false
pcall(function()
if LocalPlayer.Team then
local tL = string.lower(LocalPlayer.Team.Name or "")
if tL == "killer" or string.find(tL, "killer", 1, true) or string.find(tL, "slasher", 1, true) then
isK = true
end
end
if not isK then
if LocalPlayer:GetAttribute("Role") == "Killer" or LocalPlayer:GetAttribute("IsKiller") == true or LocalPlayer:GetAttribute("Killer") == true then
isK = true
end
end
end)
return isK
end
local function myHrp()
local ch = LocalPlayer and LocalPlayer.Character
return ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
end
local function myHuman()
local ch = LocalPlayer and LocalPlayer.Character
return ch and ch:FindFirstChildOfClass("Humanoid")
end
local tpLists = { Generators = {}, Hooks = {}, Gates = {}, Pallets = {}, Windows = {} }
local tpIdx = { Generators = 0, Hooks = 0, Gates = 0, Pallets = 0, Windows = 0 }
local tpScanAt = 0
local function scanTeleportRaw(force)
local now = os.clock()
if not force and (now - tpScanAt) < 2 then
return
end
tpScanAt = now
for k in pairs(tpLists) do
table.clear(tpLists[k])
end
local root = workspace:FindFirstChild("Map") or workspace
local seenPallet = {}
local count = 0
for _, obj in ipairs(root:GetDescendants()) do
count = count + 1
if count % 200 == 0 then
task.wait()
end
if obj:IsA("Model") then
local nL = string.lower(obj.Name or "")
if string.find(nL, "generator", 1, true) or string.find(nL, "gen", 1, true) then
local part = obj:FindFirstChild("GeneratorBody") or obj:FindFirstChild("Hitbox") or obj:FindFirstChildWhichIsA("BasePart")
if part then
table.insert(tpLists.Generators, part)
end
elseif string.find(nL, "hook", 1, true) then
local part = obj:FindFirstChild("HookPoint") or obj:FindFirstChildWhichIsA("BasePart")
if part then
table.insert(tpLists.Hooks, part)
end
elseif string.find(nL, "gate", 1, true) or string.find(nL, "exit", 1, true) then
local part = obj:FindFirstChild("ExitLever") or obj:FindFirstChild("Hitbox") or obj:FindFirstChildWhichIsA("BasePart")
if part then
table.insert(tpLists.Gates, part)
end
elseif string.find(nL, "window", 1, true) then
local part = obj:FindFirstChild("Bottom") or obj:FindFirstChildWhichIsA("BasePart")
if part then
table.insert(tpLists.Windows, part)
end
end
elseif obj:IsA("BasePart") and string.find(string.lower(obj.Name or ""), "pallet", 1, true) then
local mdl = obj.Parent
if mdl and mdl:IsA("Model") and not seenPallet[mdl] then
seenPallet[mdl] = true
table.insert(tpLists.Pallets, mdl:FindFirstChild("PrimaryPartPallet") or obj)
end
end
end
end
local tpScanning = false
local function scanTeleport(force)
if tpScanning then
local t0 = os.clock()
while tpScanning and os.clock() - t0 < 15 do
task.wait(0.05)
end
return
end
tpScanning = true
pcall(scanTeleportRaw, force)
tpScanning = false
end
local function doTeleport(part)
local hrp = myHrp()
if not hrp or not part or not part:IsA("BasePart") then
return false
end
local target = part.Position + Vector3.new(0, 3, 0)
local hum = myHuman()
if Crown.Settings["Teleport_Fast No Tween"] == false then
pcall(function()
hrp.Anchored = true
local tw = TweenService:Create(hrp, TweenInfo.new(0.4, Enum.EasingStyle.Linear), { CFrame = CFrame.new(target) })
tw:Play()
tw.Completed:Wait()
hrp.Anchored = false
if hum then
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end
end)
else
pcall(function()
hrp.Anchored = true
hrp.CFrame = CFrame.new(target)
task.wait(0.1)
hrp.Anchored = false
if hum then
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end
end)
end
return true
end
local tpBusy = false
function Crown.TeleportCycle(listKey)
-- Dulu: entri map lama (part sudah hancur) hanya dibuang satu per tekan tanpa teleport, jadi harus ditekan berkali-kali;
-- scan juga bisa berjalan dobel kalau ditekan lagi saat scan belum selesai. Sekarang: buang entri mati sekaligus,
-- scan ulang bila kosong, abaikan tekanan selagi teleport berjalan, dan beri notifikasi.
if tpBusy then
return
end
tpBusy = true
local okC, errC = pcall(function()
local list = tpLists[listKey]
local function alive(pt)
return pt ~= nil and pt.Parent ~= nil and pt:IsDescendantOf(workspace)
end
local function prune()
if not list then
return
end
for i = #list, 1, -1 do
if not alive(list[i]) then
table.remove(list, i)
end
end
end
prune()
if not list or #list == 0 then
scanTeleport(true)
list = tpLists[listKey]
prune()
end
if not list or #list == 0 then
safeToast("Teleport", tostring(listKey) .. " not found on the map.", "warning", 2.5)
return
end
local i = (tpIdx[listKey] or 0) % #list + 1
tpIdx[listKey] = i
if doTeleport(list[i]) then
safeToast("Teleport", "TP to " .. tostring(listKey) .. " #" .. i .. "/" .. #list, "success", 1.5)
end
end)
tpBusy = false
if not okC then
warn("[Teleport] " .. tostring(errC))
end
end
function Crown.TeleportScan()
scanTeleport(true)
local total = 0
for _, v in pairs(tpLists) do
total = total + #v
end
safeToast("Teleport", "Scan done: " .. total .. " objects found.", "info", 2)
end
local playerIdx = 0
function Crown.TeleportPlayerCycle()
local names = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LocalPlayer and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
table.insert(names, pl.Name)
end
end
table.sort(names)
if #names == 0 then
safeToast("Teleport", "No other players to teleport to.", "warning", 2)
return
end
playerIdx = (playerIdx % #names) + 1
local target = Players:FindFirstChild(names[playerIdx])
local tHrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
local hrp = myHrp()
if tHrp and hrp then
pcall(function()
hrp.Anchored = true
hrp.CFrame = CFrame.new(tHrp.Position + Vector3.new(0, 3, 0))
task.wait(0.15)
hrp.Anchored = false
hrp.AssemblyLinearVelocity = Vector3.zero
local hum = myHuman()
if hum then
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end
end)
safeToast("Teleport", "TP to " .. names[playerIdx], "success", 1.5)
end
end
local stalkRemote = nil
local stalkRemoteChecked = 0
local function findStalkRemote()
if stalkRemote and stalkRemote.Parent then
return stalkRemote
end
local now = os.clock()
if now - stalkRemoteChecked < 3 then
return nil
end
stalkRemoteChecked = now
pcall(function()
local roots = { ReplicatedStorage, workspace }
for _, root in ipairs(roots) do
local rem = root and root:FindFirstChild("Remotes")
local killers = rem and rem:FindFirstChild("Killers")
local stalker = killers and killers:FindFirstChild("Stalker")
local remote = stalker and stalker:FindFirstChild("StartStalking")
if remote then
stalkRemote = remote
break
end
end
end)
return stalkRemote
end
local lastStalkFire = 0
local stalkConn = RunService.Heartbeat:Connect(function()
if Crown._Unloaded then
return
end
if Crown.Settings["Auto Stalk_Enabled"] ~= true then
return
end
if not isKillerRole() then
return
end
local now = os.clock()
if now - lastStalkFire < 0.35 then
return
end
local hrp = myHrp()
if not hrp then
return
end
local range = tonumber(Crown.Settings["Auto Stalk_Stalk Range"]) or 150
local best, bestDist = nil, math.huge
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LocalPlayer and pl.Character then
local skip = false
pcall(function()
if pl.Team then
local tL = string.lower(pl.Team.Name or "")
if string.find(tL, "killer", 1, true) or string.find(tL, "slasher", 1, true) then
skip = true
end
end
end)
if not skip then
local hum = pl.Character:FindFirstChildOfClass("Humanoid")
local pHrp = pl.Character:FindFirstChild("HumanoidRootPart")
if hum and pHrp and hum.Health > 30 then
local d = (pHrp.Position - hrp.Position).Magnitude
if d <= range and d < bestDist then
bestDist = d
best = pl
end
end
end
end
end
if not best then
return
end
local remote = findStalkRemote()
if not remote then
return
end
lastStalkFire = now
pcall(function()
remote:FireServer(best)
end)
end)
pcall(function()
if Crown.Connections then
table.insert(Crown.Connections, stalkConn)
end
end)
task.spawn(function()
while not Crown._Unloaded do
pcall(function()
if Crown.Settings["No Slowdown Killer_Enabled"] == true and isKillerRole() then
local hum = myHuman()
if hum and hum.WalkSpeed < 16 then
hum.WalkSpeed = 16
end
end
end)
task.wait(0.2)
end
end)
task.spawn(function()
while not Crown._Unloaded do
pcall(function()
local hide = Crown.Settings["Auto Skill Check_Hide Skill UI"] == true
local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg and (hide or Crown._SkillUiHidden) then
Crown._SkillUiHidden = hide
for _, nm in ipairs({ "SkillCheckPromptGui", "SkillCheckPromptGui-con" }) do
local g = pg:FindFirstChild(nm, true)
if g then
if g:IsA("ScreenGui") then
g.Enabled = not hide
else
for _, d in ipairs(g:GetDescendants()) do
if d:IsA("GuiObject") then
d.Visible = not hide
end
end
end
end
end
end
end)
task.wait(0.5)
end
end)
end)
if not okTE then
pcall(function()
warn("[HR] HanX port engine error: " .. tostring(errTE))
end)
end
end)
print("[RICK v1] engine loaded - SKILL TRACK (track head killer + kalkulasi bakal kena, read-only gak sentuh parry) + AUTO PARRY = ENGINE v21.11 yang bekerja (jarak mepet 5.5 langsung + slider Parry Radius) + veil silent aim engine 100% + SPEED BOOST ANTI-TP (grace pakai jam game - fix ke-TP di atas 5%) + FORMAT PERSEN slider speed (1.01 -> 1%) + PERSEN-NATIVE v42 (nilai tersimpan persen murni 35 = 35%, migrasi config otomatis, shell tampil persen) | Clean source, no encryption")
local diagDelay42 = 4
pcall(function()
local rf42 = readfile or (syn and syn.readfile)
local isf42 = isfile or (syn and syn.isfile)
local wf42 = writefile or (syn and syn.writefile)
if rf42 and isf42 and wf42 then
if isf42("RICK_HUB/init_cache_v43.txt") then
local ts42 = tonumber(rf42("RICK_HUB/init_cache_v43.txt"))
if ts42 and (os.time() - ts42) < 3600 then
diagDelay42 = 0.1
end
end
if isfolder and not isfolder("RICK_HUB") then
pcall(makefolder, "RICK_HUB")
end
pcall(wf42, "RICK_HUB/init_cache_v43.txt", tostring(os.time()))
end
end)
task.delay(diagDelay42, function()
pcall(function()
local hist = game:GetService("LogService"):GetLogHistory()
local shown = 0
for i = #hist, 1, -1 do
if shown >= 8 then
break
end
local entry = hist[i]
if entry and entry.message and entry.messageType == Enum.MessageType.Error then
shown = shown + 1
print("[HR-BOOT-DIAG] Error: " .. tostring(entry.message):sub(1, 220))
end
end
if shown == 0 then
print("[HR-BOOT-DIAG] First 4 seconds clean, no errors in the game log.")
end
end)
end)
Crown._KittyUIActive = true
pcall(function()
        if Crown.HideMobOpenHint then
                pcall(Crown.HideMobOpenHint)
        end
end)
pcall(function()
        if Crown.MainFrame then
                Crown.MainFrame.Visible = false
        end
end)
pcall(function()
        if Crown.MobileButton and Crown.MobileButton.Parent then
                Crown.MobileButton:Destroy()
        end
end)
pcall(function()
        if Crown.ScreenGui then
                for _, d in ipairs(Crown.ScreenGui:GetDescendants()) do
                        if d.Name == "OpenHint" then
                                d:Destroy()
                        end
                end
        end
end)

Crown._KittyOpen = false
Crown.KittyUI = {
        _ui = nil,
        kt_apply = function() end,
        _apply_scale = function() end,
}

local TAB_RICK = { "ESP", "Combat", "Killer", "World", "Misc", "Configs" }
local TAB_FOLD = {
        ESP = "ESP",
        Combat = "Combat",
        Killer = "Killer",
        World = "World",
        Misc = "Misc",
        Configs = "Configs",
        Dashboard = "Misc",
        ["Lobby Statistics"] = "Misc",
}
local function tabFor(nama)
        return TAB_FOLD[tostring(nama)] or "Misc"
end

function Crown.BuildKittyUI()
        local spec = Crown.CrownUISpec or {}
        if Crown._KittySpecCount == nil then
                Crown._KittySpecCount = -1
        end
        local RUI = _G.RICKUI
        if not RUI then
                local tenggat = os.clock() + 15
                while not _G.RICKUI and not Crown._Unloaded and os.clock() < tenggat do
                        task.wait(0.25)
                end
                RUI = _G.RICKUI
                if not RUI then
                        warn("[RICK v1] RICK UI shell not found after 15s - refire akan mencoba lagi")
                        return
                end
        end
        pcall(function()
                if RUI.reset then
                        RUI.reset()
                end
        end)

        local function rickNotify(judul, pesan, jenis)
                if _G.Notif then
                        pcall(function()
                                local jns = (jenis == "success" and "ok") or (jenis == "error" or jenis == "off") and "off" or "info"
                                _G.Notif(judul, pesan, jns)
                        end)
                        return
                end
                if Crown.Notify then
                        pcall(function()
                                Crown.Notify(judul, pesan, jenis or "info")
                        end)
                end
        end

        local function optVal(key, fallback)
                local v = Crown.Settings and Crown.Settings[key]
                if v == nil then
                        return fallback
                end
                return v
        end

        local function warnaToC3(v, fallback)
                if type(v) == "table" and v.R and v.G and v.B then
                        return v
                end
                if type(v) == "table" and #v >= 3 then
                        return Color3.new(tonumber(v[1]) or 1, tonumber(v[2]) or 1, tonumber(v[3]) or 1)
                end
                return fallback
        end

        local function syncOverlays()
                if Crown.SyncFeatureOverlays then
                        pcall(Crown.SyncFeatureOverlays)
                end
        end

        local elems = {}
        local cardByModule = {}
        local lastModByPanel = {}
        local pseudoByPanel = {}
        local function hostFor(e, tab)
                if e.ModuleKey and cardByModule[e.ModuleKey] then
                        return cardByModule[e.ModuleKey]
                end
                local pk = tab .. "|" .. tostring(e.Panel or "Panel")
                local host = lastModByPanel[pk] or pseudoByPanel[pk]
                if not host then
                        host = {
                                elem = "card",
                                nama = tostring((e.Panel and e.Panel ~= "") and e.Panel or "SETTINGS"),
                                key = nil,
                                rows = {},
                                statis = true,
                                tab = tabFor(tab),
                        }
                        pseudoByPanel[pk] = host
                        table.insert(elems, host)
                end
                return host
        end

        local MOVE_TO_COMBAT = { ["Environment Overrides"] = 1 } -- dipindah ke tab World
        -- Environment Overrides dipecah per fitur (1 fitur = 1 card). Master "Environment Overrides_Enabled" dipakai engine
        -- sebagai gerbang, jadi dibuat selalu aktif; tiap fitur punya toggle sendiri. FOV_Enabled (default true di Deck)
        -- dimatikan sekali bila master sebelumnya OFF, supaya FOV tidak tiba-tiba terpaksa aktif.
        pcall(function()
                if Crown.Settings and Crown.Settings["Environment Overrides_Enabled"] ~= true then
                        Crown.SetOptOnly("Environment Overrides_FOV_Enabled", false)
                        Crown.SetOptOnly("Environment Overrides_Enabled", true)
                end
        end)
        local function splitEnvCard(card)
                local function findRow(kind, label)
                        for _, d in ipairs(card.rows) do
                                if d.spec and d.spec.Kind == kind and tostring(d.spec.Label) == label then
                                        return d
                                end
                        end
                end
                local out = {}
                local function add(nama, switchLabel, sliderLabels)
                        local sw = switchLabel and findRow("Switch", switchLabel) or nil
                        local rows = {}
                        for _, lb in ipairs(sliderLabels or {}) do
                                local sl = findRow("Slider", lb)
                                if sl then
                                        rows[#rows + 1] = sl
                                end
                        end
                        if switchLabel and not sw then
                                return
                        end
                        out[#out + 1] = {
                                elem = "card",
                                nama = nama,
                                key = sw and tostring(sw.spec.Key) or nil,
                                rows = rows,
                                statis = (sw == nil),
                                tab = card.tab,
                                rank = (card.rank or 1) + #out / 100,
                        }
                end
                add("Field of View", "Field of View", { "Field of View" })
                add("Aspect Ratio", nil, { "Aspect Ratio" })
                add("Full Bright", "Full Bright", {})
                add("No Fog", "No Fog", {})
                add("Infinite Zoom", "Infinite Zoom", {})
                add("No Depth of Field (DOF)", "No Depth of Field (DOF)", {})
                add("Camera Stiffness", "Camera Stiffness", { "Camera Stiffness" })
                return out
        end
        local HIDE_MODULE = { ["Status Banner"] = true }
        local moveRank, hideRows = nil, false
        local movedCards = {}

        for _, e in ipairs(spec) do
                local okE, errE = pcall(function()
                        local tab = tostring(e.Tab or "Misc")
                        if e.Kind == "Panel" then
                                moveRank, hideRows = nil, false
                                return
                        end
                        if string.find(string.lower(tostring(e.Panel or "")), "ui theme", 1, true) then
                                return -- kartu UI Themes dihapus dari menu
                        end
                        if e.Kind == "Module" then
                                local title = tostring(e.Title)
                                moveRank = MOVE_TO_COMBAT[title]
                                hideRows = HIDE_MODULE[title] == true
                        end
                        if hideRows then
                                return
                        end
                        if moveRank then
                                tab = "World"
                        end
                        if e.Kind == "Module" then
                                local card = {
                                        elem = "card",
                                        nama = tostring(e.Title),
                                        key = tostring(e.Key or (tostring(e.Title) .. "_Enabled")),
                                        rows = {},
                                        statis = false,
                                        tab = tabFor(tab),
                                        rank = moveRank,
                                }
                                cardByModule[tostring(e.Title)] = card
                                table.insert(moveRank and movedCards or elems, card)
                                lastModByPanel[tab .. "|" .. tostring(e.Panel or "Panel")] = card
                                return
                        end
                        local host = hostFor(e, tab)
                        if e.Kind == "Switch" then
                                table.insert(host.rows, {
                                        tipe = "sakelar2",
                                        nama = tostring(e.Label),
                                        awal = (optVal(e.Key, e.Default) == true),
                                        spec = e,
                                })
                        elseif e.Kind == "Slider" then
                                local mn = tonumber(e.Min) or 0
                                local mx = tonumber(e.Max) or 100
                                local def = tonumber(optVal(e.Key, e.Default)) or tonumber(e.Default) or mn
                                local isF = (e.IsFloat == true)
                                local step = 1
                                local fmt = function(v)
                                        return tostring(math.floor(v + 0.5))
                                end
                                if e.Fmt then
                                        fmt = e.Fmt
                                        if e.Step then
                                                step = tonumber(e.Step) or step
                                        end
                                elseif isF then
                                        local range = mx - mn
                                        step = (range <= 10) and 0.01 or ((range <= 50) and 0.05 or 0.1)
                                        if range <= 10 then
                                                fmt = function(v)
                                                        return string.format("%.2f", v)
                                                end
                                        else
                                                fmt = function(v)
                                                        return string.format("%.1f", v)
                                                end
                                        end
                                end
                                table.insert(host.rows, {
                                        nama = tostring(e.Label),
                                        min = mn,
                                        max = mx,
                                        awal = math.clamp(def, mn, mx),
                                        langkah = step,
                                        format = fmt,
                                        spec = e,
                                })
                        elseif e.Kind == "Choices" then
                                local items = {}
                                for _, nm in ipairs(e.Items or {}) do
                                        items[#items + 1] = tostring(nm)
                                end
                                if #items > 0 then
                                        local idx = math.clamp(math.floor(tonumber(optVal(e.Key, e.DefaultIndex)) or (e.DefaultIndex or 1)), 1, #items)
                                        table.insert(host.rows, {
                                                tipe = "siklus",
                                                nama = tostring(e.Label or "Mode"),
                                                items = items,
                                                awalIdx = idx,
                                                spec = e,
                                        })
                                end
                        elseif e.Kind == "Picker" then
                                local items = {}
                                local okItems, itemsRaw = pcall(function()
                                        if type(e.GetItems) == "function" then
                                                return e.GetItems()
                                        end
                                        return e.GetItems
                                end)
                                if okItems and type(itemsRaw) == "table" then
                                        for _, it in ipairs(itemsRaw) do
                                                items[#items + 1] = tostring(it)
                                        end
                                end
                                if #items > 0 then
                                        local cur = tostring(optVal(e.Key, e.Default))
                                        local idx = table.find(items, cur) or 1
                                        table.insert(host.rows, {
                                                tipe = "siklus",
                                                nama = tostring(e.Label),
                                                items = items,
                                                awalIdx = idx,
                                                spec = e,
                                        })
                                end
                        elseif e.Kind == "Color" then
                                table.insert(host.rows, {
                                        tipe = "warna",
                                        nama = tostring(e.Label),
                                        awalWarna = warnaToC3(optVal(e.Key, e.Default), e.Default),
                                        spec = e,
                                })
                        elseif e.Kind == "Button" then
                                table.insert(host.rows, { tipe = "aksi", nama = tostring(e.Label), spec = e })
                        end
                end)
                if not okE then
                        warn("[RICK v1] spec entry failed: " .. tostring(e and e.Kind) .. " - " .. tostring(errE))
                end
        end
        table.sort(movedCards, function(a, b)
                return a.rank < b.rank
        end)
        for _, c in ipairs(movedCards) do
                if c.nama == "Environment Overrides" then
                        for _, nc in ipairs(splitEnvCard(c)) do
                                table.insert(elems, nc)
                        end
                else
                        table.insert(elems, c)
                end
        end

        pcall(function()
                local tabObj = RUI.tab("Misc")
                if not tabObj then
                        return
                end
                local island = _G.RICK_Island
                local idTeks = ""
                local rowsIsland = {
                        {
                                tipe = "masukan",
                                nama = "Music ID",
                                placeholder = "Enter audio ID",
                                fungsi = function(v)
                                        idTeks = tostring(v or "")
                                end,
                        },
                        {
                                tipe = "aksi",
                                nama = "Play Song",
                                fungsi = function()
                                        local id = tonumber((idTeks:match("%d+")))
                                        if not id or id <= 0 then
                                                rickNotify("RICK v1", "Type a music ID in the field first", "error")
                                                return
                                        end
                                        if island and island.play then
                                                island.play(id)
                                        end
                                end,
                        },
                        {
                                nama = "Island Volume",
                                min = 0,
                                max = 100,
                                awal = 60,
                                langkah = 1,
                                format = function(v)
                                        return math.floor(v + 0.5) .. "%"
                                end,
                                ubah = function(v)
                                        if island and island.setVolume then
                                                island.setVolume((tonumber(v) or 60) / 100)
                                        end
                                end,
                        },
                        {
                                tipe = "aksi",
                                nama = "Hide Island",
                                fungsi = function()
                                        if island and island.hide then
                                                island.hide()
                                        end
                                end,
                        },
                }
                RUI.kartu(tabObj, "Dynamic Island", false, nil, rowsIsland, true)
        end)

        -- ===== SPECTATOR COUNTER (dari jin v3) - overlay + kartu di tab Misc =====
        pcall(function()
                local tabObj = RUI.tab("Misc")
                if not tabObj then
                        return
                end
                local SPEC_ICON = "👁️" -- ganti ikon overlay di sini (teks/emoji apa aja)
                local SP = Crown._RickSpec
                if not SP then
                        SP = { on = true, count = 0, prev = 0, st = {}, hist = {} }
                        Crown._RickSpec = SP
                        local UIS = game:GetService("UserInputService")
                        local PlayersS = game:GetService("Players")
                        local lpS = PlayersS.LocalPlayer
                        local isTouch = UIS.TouchEnabled and not UIS.KeyboardEnabled

                        -- deteksi spectator (logika sama dengan jin)
                        local SPEC_WORDS = { "spectat", "lobby", "waiting", "queue", "intermission", "dead", "eliminat" }
                        local ROLE_KEYS = { role = 1, team = 1, class = 1, type = 1, side = 1, faction = 1, roletype = 1, playertype = 1 }
                        local function specWord(str)
                                str = str:lower()
                                for _, w in ipairs(SPEC_WORDS) do
                                        if str:find(w, 1, true) then
                                                return true
                                        end
                                end
                                return false
                        end
                        local function isSpec(plr)
                                if plr.Team and specWord(plr.Team.Name) then
                                        return true
                                end
                                local ch = plr.Character
                                local list = { plr }
                                if ch then
                                        list[2] = ch
                                end
                                for _, inst in ipairs(list) do
                                        for k, v in pairs(inst:GetAttributes()) do
                                                local kl = k:lower()
                                                if type(v) == "boolean" and v and (kl:find("spectat", 1, true) or kl:find("lobby", 1, true)) then
                                                        return true
                                                end
                                                if type(v) == "string" and ROLE_KEYS[kl] and specWord(v) then
                                                        return true
                                                end
                                        end
                                end
                                return false
                        end

                        -- overlay: ikon + angka, kecil & bulat, teks putih biar kebaca
                        local gui = Instance.new("ScreenGui")
                        gui.Name = "RICKSpec"
                        gui.ResetOnSpawn = false
                        gui.IgnoreGuiInset = true
                        gui.DisplayOrder = 21
                        local okP = pcall(function()
                                gui.Parent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
                        end)
                        if not okP or not gui.Parent then
                                gui.Parent = lpS:WaitForChild("PlayerGui")
                        end
                        local bh = isTouch and 38 or 34
                        local bw = isTouch and 86 or 76
                        local box = Instance.new("Frame")
                        box.Size = UDim2.fromOffset(bw, bh)
                        box.Position = UDim2.new(0.5, 60, 0, 54)
                        box.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
                        box.BackgroundTransparency = 0.1
                        box.BorderSizePixel = 0
                        box.Active = true
                        box.Parent = gui
                        local bc = Instance.new("UICorner")
                        bc.CornerRadius = UDim.new(1, 0)
                        bc.Parent = box
                        local bs = Instance.new("UIStroke")
                        bs.Color = Color3.fromRGB(255, 255, 255)
                        bs.Transparency = 0.65
                        bs.Thickness = 1.5
                        bs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                        bs.Parent = box
                        local ico = Instance.new("TextLabel")
                        ico.Size = UDim2.fromOffset(bh, bh)
                        ico.Position = UDim2.fromOffset(4, 0)
                        ico.BackgroundTransparency = 1
                        ico.Font = Enum.Font.GothamBold
                        ico.TextSize = isTouch and 21 or 19
                        ico.TextColor3 = Color3.fromRGB(255, 255, 255)
                        ico.Text = SPEC_ICON
                        ico.Parent = box
                        local num = Instance.new("TextLabel")
                        num.Size = UDim2.fromOffset(bw - bh - 6, bh)
                        num.Position = UDim2.fromOffset(bh, 0)
                        num.BackgroundTransparency = 1
                        num.Font = Enum.Font.GothamBold
                        num.TextSize = isTouch and 22 or 20
                        num.TextColor3 = Color3.fromRGB(255, 255, 255)
                        num.TextStrokeTransparency = 0.6
                        num.Text = "0"
                        num.Parent = box
                        local function paint(n)
                                num.TextColor3 = (n > 0) and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 255, 255)
                                num.Text = tostring(n)
                        end
                        SP.box, SP.paint = box, paint

                        -- drag: cuma 1 jari (jari ke-2 diabaikan, gak teleport)
                        local drag = { input = nil, from = nil, start = nil }
                        local c1 = box.InputBegan:Connect(function(i)
                                if drag.input then
                                        return
                                end
                                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                                        drag.input, drag.from, drag.start = i, i.Position, box.AbsolutePosition
                                end
                        end)
                        local c2 = UIS.InputChanged:Connect(function(i)
                                local d = drag.input
                                if not d then
                                        return
                                end
                                local isMouse = d.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement
                                if not (isMouse or i == d) then
                                        return
                                end
                                local delta = i.Position - drag.from
                                local cam = workspace.CurrentCamera
                                local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
                                box.Position = UDim2.fromOffset(
                                        math.clamp(drag.start.X + delta.X, 0, math.max(0, vp.X - bw)),
                                        math.clamp(drag.start.Y + delta.Y, 0, math.max(0, vp.Y - bh))
                                )
                        end)
                        local c3 = UIS.InputEnded:Connect(function(i)
                                local d = drag.input
                                if d and (i == d or (d.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1)) then
                                        drag.input = nil
                                end
                        end)
                        table.insert(Crown.Connections, c1)
                        table.insert(Crown.Connections, c2)
                        table.insert(Crown.Connections, c3)

                        local function evaluate()
                                local okMe, meSpec = pcall(isSpec, lpS)
                                if okMe and meSpec then
                                        return 0, {}
                                end
                                local n, names, alive = 0, {}, {}
                                for _, p in ipairs(PlayersS:GetPlayers()) do
                                        if p ~= lpS then
                                                local okS, spec = pcall(isSpec, p)
                                                local cl = okS and spec and p.Character and p.Character:GetAttribute("CamLook")
                                                if typeof(cl) == "Vector3" and cl.Magnitude > 0.5 then
                                                        alive[p] = true
                                                        local u = cl.Unit
                                                        local best = -1
                                                        for _, h in ipairs(SP.hist) do
                                                                local dd = u:Dot(h.v)
                                                                if dd > best then
                                                                        best = dd
                                                                end
                                                        end
                                                        local st = SP.st[p]
                                                        if not st then
                                                                st = {}
                                                                SP.st[p] = st
                                                        end
                                                        st[#st + 1] = best >= 0.985 and 1 or 0
                                                        if #st > 8 then
                                                                table.remove(st, 1)
                                                        end
                                                        local sum = 0
                                                        for _, x in ipairs(st) do
                                                                sum = sum + x
                                                        end
                                                        if #st >= 4 and sum >= #st * 0.6 then
                                                                n = n + 1
                                                                names[#names + 1] = p.DisplayName
                                                        end
                                                end
                                        end
                                end
                                for p in pairs(SP.st) do
                                        if not alive[p] then
                                                SP.st[p] = nil
                                        end
                                end
                                return n, names
                        end

                        task.spawn(function()
                                local lastEval = 0
                                while not Crown._Unloaded do
                                        local now = os.clock()
                                        local cam = workspace.CurrentCamera
                                        if cam then
                                                SP.hist[#SP.hist + 1] = { t = now, v = cam.CFrame.LookVector }
                                        end
                                        local mine = lpS.Character and lpS.Character:GetAttribute("CamLook")
                                        if typeof(mine) == "Vector3" and mine.Magnitude > 0.5 then
                                                SP.hist[#SP.hist + 1] = { t = now, v = mine.Unit }
                                        end
                                        while #SP.hist > 0 and now - SP.hist[1].t > 2.5 do
                                                table.remove(SP.hist, 1)
                                        end
                                        if SP.on and now - lastEval >= 0.25 then
                                                lastEval = now
                                                local ok, n, names = pcall(evaluate)
                                                if ok then
                                                        SP.count = n
                                                        paint(n)
                                                        if n > SP.prev then
                                                                pcall(rickNotify, "Spectator", table.concat(names, ", ") .. " is watching you", "info")
                                                        end
                                                        SP.prev = n
                                                end
                                        end
                                        task.wait(0.1)
                                end
                                pcall(function()
                                        gui:Destroy()
                                end)
                                Crown._RickSpec = nil
                        end)
                end

                local rowsSpec = {
                        {
                                tipe = "sakelar",
                                nama = "Spectator Counter",
                                awal = SP.on,
                                fungsi = function(v)
                                        SP.on = v and true or false
                                        if SP.box then
                                                SP.box.Visible = SP.on
                                        end
                                        if not SP.on then
                                                SP.count, SP.prev, SP.st = 0, 0, {}
                                                if SP.paint then
                                                        SP.paint(0)
                                                end
                                        end
                                end,
                        },
                        {
                                tipe = "judul",
                                nama = "Red number = someone is watching you. The overlay can be dragged.",
                        },
                }
                RUI.kartu(tabObj, "Spectator", false, nil, rowsSpec, true)
        end)

        -- ===== PARRY STATS (data miss auto parry, tampil di layar) =====
        pcall(function()
                local tabObj = RUI.tab("Misc")
                if not tabObj then
                        return
                end
                local rowsPS = {
                        {
                                tipe = "aksi",
                                nama = "Show Parry Stats",
                                fungsi = function()
                                        local ms = _G.HR7_MISS_STATS
                                        if type(ms) ~= "table" then
                                                rickNotify("Parry Stats", "No data yet. Enable Auto Parry first.", "info")
                                                return
                                        end
                                        local ok, tm, cd, tl, ws = ms.ok or 0, ms.timing or 0, ms.cd or 0, ms.telat or 0, ms.wasted or 0
                                        local total = ok + tm + cd + tl + ws
                                        local pct = total > 0 and math.floor(ok / total * 100 + 0.5) or 0
                                        rickNotify("Parry Stats", ("OK %d (%d%%) | Timing %d | Late %d | CD %d | Wasted %d"):format(ok, pct, tm, tl, cd, ws), "info")
                                end,
                        },
                        {
                                tipe = "aksi",
                                nama = "Copy Parry Log",
                                fungsi = function()
                                        local tele = _G.HR7_TELE
                                        if type(tele) ~= "table" or type(tele.csv) ~= "function" then
                                                rickNotify("Parry Stats", "No telemetry data yet", "info")
                                                return
                                        end
                                        local okC = pcall(function()
                                                local csv = tele.csv()
                                                local ms = _G.HR7_MISS_STATS or {}
                                                local head = ("# ok=%s timing=%s telat=%s cd=%s wasted=%s\n"):format(
                                                        tostring(ms.ok or 0), tostring(ms.timing or 0), tostring(ms.telat or 0),
                                                        tostring(ms.cd or 0), tostring(ms.wasted or 0))
                                                setclipboard(head .. csv)
                                        end)
                                        rickNotify("Parry Stats", okC and "Log copied to clipboard" or "Executor does not support clipboard", okC and "success" or "error")
                                end,
                        },
                        {
                                tipe = "aksi",
                                nama = "Reset Parry Stats",
                                fungsi = function()
                                        local ms = _G.HR7_MISS_STATS
                                        if type(ms) == "table" then
                                                ms.ok, ms.timing, ms.cd, ms.telat, ms.wasted = 0, 0, 0, 0, 0
                                        end
                                        local tele = _G.HR7_TELE
                                        if type(tele) == "table" and type(tele.reset) == "function" then
                                                pcall(tele.reset)
                                        end
                                        rickNotify("Parry Stats", "Stats reset", "info")
                                end,
                        },
                }
                RUI.kartu(tabObj, "Parry Stats", false, nil, rowsPS, true)
        end)

        table.sort(elems, function(a, b)
			local ta, tb = tostring(a.tab), tostring(b.tab)
			if ta ~= tb then return ta < tb end
			local na, nb = string.lower(tostring(a.nama)), string.lower(tostring(b.nama))
			local ma, mb = na == "master switch", nb == "master switch"
			if ma ~= mb then return ma end
			local ra = _G.RICK_KILLER_URUT[na] or _G.RICK_COMBAT_URUT[na] or 100
			local rb = _G.RICK_KILLER_URUT[nb] or _G.RICK_COMBAT_URUT[nb] or 100
			if ra ~= rb then return ra < rb end
			return na < nb
		end)

		for _, el in ipairs(elems) do
                pcall(function()
                        if el.elem ~= "card" then
                                return
                        end
                        local tabObj = RUI.tab((el.nama == "Veil SFX" or el.nama == "Kill Effect") and "SFX" or el.tab)
                        if not tabObj then
                                return
                        end
                        local rows = {}
                        for _, d in ipairs(el.rows) do
                                local e = d.spec
                                local row = {}
                                for k, v in pairs(d) do
                                        if k ~= "spec" then
                                                row[k] = v
                                        end
                                end
                                if e.Kind == "Switch" then
local kunci = "want:" .. tostring(e.Key)
row.simpan = e.Key and {
get = function() return Crown.Settings[kunci] end,
set = function(v) Crown.SetOptOnly(kunci, v) end,
} or nil
                                        row.fungsi = function(state)
                                                if Crown.Settings and Crown.Settings[e.Key] == state then
                                                        syncOverlays()
                                                        return
                                                end
                                                Crown.ApplyOpt(e.Key, state)
                                                local eff = Crown.Settings and Crown.Settings[e.Key]
                                                if eff ~= state then
                                                        syncOverlays()
                                                        return
                                                end
                                                if e.AliasKey then
                                                        Crown.SetOptOnly(e.AliasKey, state)
                                                end
                                                syncOverlays()
                                        end
                                        table.insert(rows, row)
                                elseif e.Kind == "Slider" then
                                        row.ubah = function(v)
                                                local real = math.clamp(tonumber(v) or 0, tonumber(e.Min) or 0, tonumber(e.Max) or 100)
                                                if e.IsFloat then
                                                        real = math.floor(real * 1000 + 0.5) / 1000
                                                else
                                                        real = math.floor(real + 0.5)
                                                end
                                                Crown.SetOptOnly(e.Key, real)
                                                if e.AliasKey then
                                                        Crown.SetOptOnly(e.AliasKey, real)
                                                end
                                                if e.Callback then
                                                        pcall(e.Callback, real)
                                                end
                                                syncOverlays()
                                        end
                                        table.insert(rows, row)
                                elseif e.Kind == "Choices" then
                                        row.fungsi = function(idx)
                                                Crown.ApplyOpt(e.Key, idx)
                                                syncOverlays()
                                        end
                                        table.insert(rows, row)
                                elseif e.Kind == "Picker" then
                                        row.fungsi = function(idx)
                                                local value = (row.items or {})[idx]
                                                if value == nil then
                                                        return
                                                end
                                                Crown.SetOptOnly(e.Key, value)
                                                if e.OnSelect then
                                                        pcall(e.OnSelect, value, true)
                                                end
                                                syncOverlays()
                                        end
                                        table.insert(rows, row)
                                elseif e.Kind == "Color" then
                                        row.kunciWarna = e.Key
                                        row.fungsi = function(c)
                                                local function asC3(v, fb)
                                                        if typeof(v) == "Color3" then return v end
                                                        if type(v) == "table" then
                                                                if v.R and v.G and v.B then return Color3.new(v.R, v.G, v.B) end
                                                                if #v >= 3 then
                                                                        return Color3.new(tonumber(v[1]) or 1, tonumber(v[2]) or 1, tonumber(v[3]) or 1)
                                                                end
                                                        end
                                                        return fb
                                                end
                                                local followKeys = {}
                                                local modName = type(e.Key) == "string" and string.match(e.Key, "^(.+)_Fill Color_Color$")
                                                if modName and Crown.Settings then
                                                        local white = Color3.new(1, 1, 1)
                                                        local oldFill = asC3(Crown.Settings[e.Key], asC3(e.Default, white))
                                                        for _, nm in ipairs({ "Outline Color", "Text Color" }) do
                                                                local sk = modName .. "_" .. nm .. "_Color"
                                                                local curSib = asC3(Crown.Settings[sk], white)
                                                                if math.abs(curSib.R - oldFill.R) < 0.012
                                                                        and math.abs(curSib.G - oldFill.G) < 0.012
                                                                        and math.abs(curSib.B - oldFill.B) < 0.012 then
                                                                        followKeys[#followKeys + 1] = sk
                                                                end
                                                        end
                                                end
                                                Crown.SetOptOnly(e.Key, { c.R, c.G, c.B })
                                                for _, sk in ipairs(followKeys) do
                                                        Crown.SetOptOnly(sk, { c.R, c.G, c.B })
                                                        local setUi = _G.RICK_COLOR_ROWS and _G.RICK_COLOR_ROWS[sk]
                                                        if setUi then pcall(setUi, c) end
                                                end
                                                if e.Callback then
                                                        pcall(e.Callback, c, true)
                                                end
                                                syncOverlays()
                                        end
                                        table.insert(rows, row)
                                elseif e.Kind == "Button" then
                                        row.fungsi = function()
                                                if e.Callback then
                                                        pcall(e.Callback)
                                                end
                                        end
                                        table.insert(rows, row)
                                end
                        end
                        if el.key then
                                local cur = (optVal(el.key, false) == true)
                                RUI.kartu(tabObj, el.nama, cur, function(nyala)
                                        if Crown.Settings and Crown.Settings[el.key] == nyala then
                                                syncOverlays()
                                                return
                                        end
                                        Crown.ApplyOpt(el.key, nyala)
                                        syncOverlays()
                                end, rows)
                        elseif #rows > 0 then
                                RUI.kartu(tabObj, el.nama, false, nil, rows, true)
                        end
                end)
        end

        pcall(function()
                local tabObj = RUI.tab("Configs")
                if not tabObj then
                        return
                end
                local cm = Crown.ConfigManager
                RUI.onSave = function()
                        if cm and cm.SaveActive then
                                pcall(cm.SaveActive, true)
                                rickNotify("RICK v1", "Config saved", "success")
                        end
                end
                local function cfgNames()
                        local names = {}
                        if cm and cm.Configs then
                                for name in pairs(cm.Configs) do
                                        names[#names + 1] = tostring(name)
                                end
                        end
                        table.sort(names)
                        return names
                end
                local newCfgName = ""
                local rowsCfg = {
                        { tipe = "masukan", nama = "New Config Name", placeholder = "Type a config name", fungsi = function(v)
                                newCfgName = tostring(v or "")
                        end },
                        { tipe = "aksi", nama = "Create Config", fungsi = function()
                                if cm and cm.CreateConfig and cm.CreateConfig(newCfgName) then
                                        task.delay(0.3, function()
                                                pcall(Crown.BuildKittyUI)
                                        end)
                                end
                        end },
                        { tipe = "aksi", nama = "Delete Active Config", fungsi = function()
                                if cm and cm.DeleteConfig and cm.DeleteConfig() then
                                        task.delay(0.6, function()
                                                pcall(Crown.BuildKittyUI)
                                        end)
                                end
                        end },
                        { tipe = "aksi", nama = "Reload RICK UI", fungsi = function()
                                rickNotify("RICK v1", "Reloading RICK UI...", "info")
                                task.delay(0.3, function()
                                        pcall(Crown.BuildKittyUI)
                                end)
                        end },
                        { tipe = "aksi", nama = "Unload Script (Exit)", fungsi = function()
                                rickNotify("RICK v1", "RICK v1 unloaded - bye!", "off")
                                pcall(function()
                                        if Crown.KittyDestroyUI then
                                                Crown.KittyDestroyUI()
                                        end
                                end)
                                pcall(function()
                                        if _G.Crown_Cleanup then
                                                _G.Crown_Cleanup()
                                        end
                                end)
                        end },
                }
                local names = cfgNames()
                if #names > 0 then
                        local active = (cm and cm.Active and tostring(cm.Active)) or names[1]
                        local curIdx = table.find(names, active) or 1
                        table.insert(rowsCfg, 2, {
                                tipe = "siklus",
                                nama = "Load Config",
                                items = names,
                                awalIdx = curIdx,
                                fungsi = function(idx)
                                        local nm = names[idx]
                                        if cm and cm.ApplyConfig then
                                                pcall(cm.ApplyConfig, nm)
                                                rickNotify("RICK v1", "Config '" .. tostring(nm) .. "' applied", "info")
                                                task.delay(0.6, function()
                                                        pcall(Crown.BuildKittyUI)
                                                end)
                                        end
                                end,
                        })
                end
                RUI.kartu(tabObj, "Config & System", false, nil, rowsCfg, true)
        end)

        pcall(function()
                if RUI.perbaruiHitungan then
                        RUI.perbaruiHitungan()
                end
        end)
        Crown._KittySpecCount = #spec
end

function Crown.KittyDestroyUI()
        if Crown._RickKeyConn then
                pcall(function()
                        Crown._RickKeyConn:Disconnect()
                end)
                Crown._RickKeyConn = nil
        end
        local RUI = _G.RICKUI
        if RUI and RUI.gui then
                pcall(function()
                        RUI.gui.Enabled = false
                end)
        end
end

do
        local function rickSetOpen(open)
                if Crown._Unloaded then
                        return
                end
                open = open and true or false
                if open == Crown._KittyOpen then
                        return
                end
                Crown._KittyOpen = open
                local RUI = _G.RICKUI
                if not RUI then
                        return
                end
                if open then
                        pcall(function()
                                RUI.buka()
                        end)
                else
                        pcall(function()
                                RUI.tutup()
                        end)
                end
        end

        function Crown.KittySetOpen(open)
                rickSetOpen(open)
        end
        Crown.KittyToggleWindow = function()
                rickSetOpen(not Crown._KittyOpen)
        end
        Crown.ToggleMenu = Crown.KittyToggleWindow
        Crown.OpenMenu = function()
                rickSetOpen(true)
        end
        Crown.CloseMenu = function()
                rickSetOpen(false)
        end

        local rickMenuConn
        rickMenuConn = UserInputService.InputBegan:Connect(function(input, processed)
                if processed then
                        return
                end
                if Crown._Unloaded then
                        if rickMenuConn then
                                rickMenuConn:Disconnect()
                        end
                        return
                end
                if UserInputService:GetFocusedTextBox() then
                        return
                end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                        local targetKey = Crown.MenuToggleKey or Enum.KeyCode.K
                        if
                                input.KeyCode == targetKey
                                or input.KeyCode == Enum.KeyCode.Insert
                        then
                                Crown.KittyToggleWindow()
                        end
                end
        end)
        if Crown._RickKeyConn then
                pcall(function()
                        Crown._RickKeyConn:Disconnect()
                end)
        end
        Crown._RickKeyConn = rickMenuConn
        table.insert(Crown.Connections, rickMenuConn)
end
task.spawn(function()
task.wait(0.3)
pcall(function()
Crown.BuildKittyUI()
end)
end)
task.spawn(function()
while not Crown._Unloaded do
task.wait(2)
if Crown._Unloaded then
break
end
if
Crown.CrownUISpec and Crown._KittySpecCount
and #Crown.CrownUISpec ~= Crown._KittySpecCount
then
pcall(function()
Crown.BuildKittyUI()
end)
end
end
end)
-- auto save: every change is written within a second, and once more while leaving
task.spawn(function()
local Players = game:GetService("Players")
local function snapshot()
local keys = {}
for k in pairs(Crown.Settings) do
table.insert(keys, tostring(k))
end
table.sort(keys)
for i, k in ipairs(keys) do
keys[i] = k .. "=" .. tostring(Crown.Settings[k])
end
return table.concat(keys, ";")
end
local function save()
if Crown._Unloaded or Crown._AwaitingStartupAuth then
return
end
pcall(Crown.ConfigManager.SaveActive, true)
end
table.insert(Crown.Connections, Players.PlayerRemoving:Connect(function(player)
if player == Players.LocalPlayer then
save()
end
end))
table.insert(Crown.Connections, Players.LocalPlayer.OnTeleport:Connect(save))
local last = snapshot()
while not Crown._Unloaded do
task.wait(1)
local now = snapshot()
if now ~= last and not Crown._AwaitingStartupAuth then
last = now
save()
end
end
end)
task.spawn(function()
while not Crown._Unloaded do
task.wait(1)
end
pcall(function()
if Crown.KittyDestroyUI then
Crown.KittyDestroyUI()
end
end)
end)
return Crown
