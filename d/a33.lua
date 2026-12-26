-- RICK module: InitVeilSpearFx (Plasma Comet spear visuals)
local E = ...
local Crown = E.Crown
local RunService = E.RunService
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

return function()
local G = (getgenv and getgenv()) or _G
if G.VeilFxStop then pcall(G.VeilFxStop) end

local function isOn()
	return not Crown.Settings or Crown.Settings["Veil_Comet FX"] ~= false
end
local terrain = workspace.Terrain
local active = {}  -- [model] = state
local conns = {}

local NORMAL = { glow = Color3.fromRGB(30, 110, 255), core = Color3.fromRGB(190, 225, 255) }
local PIERCE = { glow = Color3.fromRGB(0, 220, 255), core = Color3.fromRGB(255, 255, 255) }

-- thickness presets (F8 or the on-screen button to switch)
local LEVELS = {
	{ name = "Normal",  w = 1,   spark = 1,   rate = 70,  bolt = 0.09, ring = 1 },
	{ name = "Thick",   w = 1.8, spark = 1.5, rate = 110, bolt = 0.18, ring = 1.3 },
	{ name = "Heavy",   w = 2.8, spark = 2.2, rate = 160, bolt = 0.3,  ring = 1.7 },
	{ name = "Extreme", w = 4.2, spark = 3,   rate = 240, bolt = 0.48, ring = 2.3 },
}
local level = 2
local function readLevel()
	local name = Crown.Settings and Crown.Settings["Veil_FX Thickness"]
	for i, L in ipairs(LEVELS) do
		if L.name == name then return i end
	end
	return 2
end

local function style(st)
	local L = LEVELS[level]
	st.spark.Size = NumberSequence.new(0.35 * L.spark, 0)
	st.spark.Rate = L.rate
	for _, bolt in ipairs(st.bolts) do
		bolt[3].Width0, bolt[3].Width1 = L.bolt, L.bolt
	end
	st.head.Size = Vector3.one * 0.55 * L.w ^ 0.6
	st.light.Range = 10 + 4 * L.w
end

-- second mode: Galaxy Vortex
local GALAXY = { glow = Color3.fromRGB(130, 60, 255), core = Color3.fromRGB(120, 210, 255), galaxy = true }
local GALAXY_PIERCE = { glow = Color3.fromRGB(230, 80, 255), core = Color3.fromRGB(255, 255, 255), galaxy = true }

local function att()
	local a = Instance.new("Attachment")
	a.Parent = terrain
	return a
end

local function trail(st, color, life, fade)
	local a0, a1 = att(), att()
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = a0, a1
	t.Color = ColorSequence.new(color)
	t.Transparency = NumberSequence.new(fade, 1)
	t.WidthScale = NumberSequence.new(1, 0)
	t.Lifetime = life
	t.LightEmission = 1
	t.LightInfluence = 0
	t.FaceCamera = true
	t.MinLength = 0.05
	t.Parent = a0
	table.insert(st.parts, a0)
	table.insert(st.parts, a1)
	return { a0, a1, t }
end

local function isPiercing(model)
	local aura = model:FindFirstChild("Aura")
	if not aura then return false end
	for _, d in ipairs(aura:GetDescendants()) do
		if (d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")) and d.Enabled then
			return true
		end
	end
	return false
end

local function palette(model)
	local pierce = model ~= nil and isPiercing(model)
	if Crown.Settings and Crown.Settings["Veil_FX Mode"] == "Galaxy Vortex" then
		return pierce and GALAXY_PIERCE or GALAXY
	end
	return pierce and PIERCE or NORMAL
end

local function start(model)
	local pal = palette(model)
	local pos = model:GetPivot().Position
	local st = { parts = {}, pal = pal, last = pos, dir = Vector3.new(0, 0, -1), history = { pos }, t = 0, boltAt = 0, bolts = {} }
	-- 1. komet: glow lebar + inti tipis
	st.glow = trail(st, pal.glow, 0.9, 0.2)
	st.core = trail(st, Color3.new(1, 1, 1), 0.5, 0)
	st.aura = trail(st, pal.glow, 0.75, 0.7) -- soft outer layer
	-- two plasma ribbons spiralling around the tail
	st.ribbons = { trail(st, pal.core, 0.6, 0.15), trail(st, pal.glow, 0.6, 0.15) }
	-- plasma head
	local head = Instance.new("Part")
	head.Shape, head.Material = Enum.PartType.Ball, Enum.Material.Neon
	head.Anchored, head.CanCollide, head.CanQuery, head.CanTouch = true, false, false, false
	head.CastShadow = false
	head.Color = pal.core
	head.CFrame = CFrame.new(pos)
	head.Parent = workspace.CurrentCamera
	st.head = head
	local light = Instance.new("PointLight")
	light.Color = pal.glow
	light.Brightness = 5
	light.Parent = head
	st.light = light
	table.insert(st.parts, head)
	-- percikan (3)
	st.sparkAtt = att()
	table.insert(st.parts, st.sparkAtt)
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	p.Color = ColorSequence.new(pal.core, pal.glow)
	p.Size = NumberSequence.new(0.35, 0)
	p.Lifetime = NumberRange.new(0.25, 0.5)
	p.Speed = NumberRange.new(1, 4)
	p.SpreadAngle = Vector2.new(180, 180)
	p.Rate = 70
	p.LightEmission = 1
	p.Parent = st.sparkAtt
	st.spark = p
	-- petir pendek (4)
	for i = 1, 5 do
		local a0, a1 = att(), att()
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = a0, a1
		b.Color = ColorSequence.new(pal.core)
		b.Width0, b.Width1 = 0.09, 0.09
		b.LightEmission = 1
		b.FaceCamera = true
		b.Segments = 1
		b.Enabled = false
		b.Parent = a0
		table.insert(st.parts, a0)
		table.insert(st.parts, a1)
		st.bolts[i] = { a0, a1, b }
	end
	if pal.galaxy then
		-- third spiral arm and a wide cloud of stars
		table.insert(st.ribbons, trail(st, Color3.fromRGB(255, 120, 230), 0.6, 0.15))
		st.spark.Color = ColorSequence.new(Color3.new(1, 1, 1), pal.glow)
		st.spark.Lifetime = NumberRange.new(0.6, 1.1)
		st.spark.Speed = NumberRange.new(3, 9)
	end
	style(st)
	active[model] = st
end

local function impact(position, pal)
	local anchor = Instance.new("Part")
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.lookAt(position, workspace.CurrentCamera.CFrame.Position)
	anchor.Parent = workspace
	local ring = Instance.new("CylinderHandleAdornment")
	ring.Adornee = anchor
	ring.Color3 = pal.glow
	local k = LEVELS[level].ring
	ring.Height = 0.1 * k
	ring.Radius, ring.InnerRadius = 0.8 * k, 0.5 * k
	ring.Parent = anchor
	local light = Instance.new("PointLight")
	light.Color = pal.glow
	light.Brightness, light.Range = 6 * k, 16 * k
	light.Parent = anchor
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ring, info, { Radius = 7 * k, InnerRadius = 7 * k - 0.2 * k * k, Transparency = 1 }):Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	local flash = Instance.new("Part")
	flash.Shape, flash.Material = Enum.PartType.Ball, Enum.Material.Neon
	flash.Anchored, flash.CanCollide, flash.CanQuery, flash.CanTouch = true, false, false, false
	flash.CastShadow = false
	flash.Color = pal.core
	flash.Size = Vector3.one * k
	flash.CFrame = CFrame.new(position)
	flash.Parent = anchor
	TweenService:Create(flash, info, { Size = Vector3.one * 6 * k, Transparency = 1 }):Play()
	if pal.galaxy then
		local outer = ring:Clone()
		outer.Adornee, outer.Color3 = anchor, pal.core
		outer.Radius, outer.InnerRadius = 0.5 * k, 0.3 * k
		outer.Transparency = 0
		outer.Parent = anchor
		TweenService:Create(outer, TweenInfo.new(0.6), { Radius = 11 * k, InnerRadius = 11 * k - 0.2, Transparency = 1 }):Play()
		local stars = Instance.new("ParticleEmitter")
		stars.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		stars.Color = ColorSequence.new(pal.core, pal.glow)
		stars.Size = NumberSequence.new(0.6 * k, 0)
		stars.Lifetime = NumberRange.new(0.4, 0.8)
		stars.Speed = NumberRange.new(10 * k, 22 * k)
		stars.SpreadAngle = Vector2.new(180, 180)
		stars.Drag, stars.Rate, stars.LightEmission = 3, 0, 1
		stars.Parent = anchor
		stars:Emit(60)
	end
	Debris:AddItem(anchor, 0.9)
end

-- blue lightning strike on a survivor hit by the spear
local function survivorNear(pos, dir)
	for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root and not (plr.Team and plr.Team.Name == "Killer") then
			-- the spear can vanish a few studs before reaching the body
			local along = math.clamp((root.Position - pos):Dot(dir), -2, 7)
			if (root.Position - (pos + dir * along)).Magnitude < 4 then return root end
		end
	end
end

-- fractal path: split every segment in the middle and push it sideways, like real lightning
local function fractal(from, to, rough, depth)
	local pts = { from, to }
	local offset = (to - from).Magnitude * rough
	for _ = 1, depth do
		local nextPts = { pts[1] }
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local dir = (b - a).Unit
			local rand = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			rand -= dir * rand:Dot(dir)
			nextPts[#nextPts + 1] = a:Lerp(b, 0.35 + math.random() * 0.3) + rand * offset
			nextPts[#nextPts + 1] = b
		end
		pts, offset = nextPts, offset * 0.5
	end
	return pts
end

-- draws a path with a soft glow and a hot core, getting thinner towards the end
local function drawBolt(parts, pts, width, color)
	local atts = {}
	for i, p in ipairs(pts) do
		local a = att()
		a.WorldPosition = p
		atts[i], parts[#parts + 1] = a, a
	end
	local n = #pts - 1
	for i = 1, n do
		local w0, w1 = width * (1 - 0.7 * (i - 1) / n), width * (1 - 0.7 * i / n)
		for layer = 1, 2 do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = atts[i], atts[i + 1]
			local glow = layer == 1
			b.Color = ColorSequence.new(glow and color or Color3.fromRGB(235, 246, 255))
			b.Width0, b.Width1 = w0 * (glow and 4 or 1), w1 * (glow and 4 or 1)
			b.Transparency = NumberSequence.new(glow and 0.7 or 0)
			b.LightEmission, b.LightInfluence = 1, 0
			b.FaceCamera, b.Segments = true, 1
			b.Parent = atts[i]
		end
	end
end

local function destroyAll(parts)
	for _, a in ipairs(parts) do a:Destroy() end
end

-- thunder sound: the first ID that loads is used, put your own ID first to change it
local THUNDER_IDS = { 6955233353, 6734393210, 6458307118 }
local thunderId = nil
task.spawn(function()
	for _, id in ipairs(THUNDER_IDS) do
		local probe = Instance.new("Sound")
		probe.SoundId = "rbxassetid://" .. id
		probe.Parent = game:GetService("SoundService")
		local t0 = os.clock()
		while not probe.IsLoaded and os.clock() - t0 < 4 do task.wait(0.1) end
		local ok = probe.IsLoaded and probe.TimeLength > 0
		probe:Destroy()
		if ok then
			thunderId = "rbxassetid://" .. id
			return
		end
	end
	warn("[RICK] no thunder sound could be loaded")
end)

local function thunder(root)
	if Crown.Settings and Crown.Settings["Veil_Hit Sound"] == false then return end
	-- the user's own ID wins, empty box = default thunder
	local custom = string.match(tostring(Crown.Settings and Crown.Settings["Veil_Hit Sound ID"] or ""), "%d+")
	local id = custom and ("rbxassetid://" .. custom) or thunderId
	if not id then return end
	local s = Instance.new("Sound")
	s.SoundId, s.Volume = id, 1
	s.RollOffMaxDistance = 250
	local anchor = att()
	anchor.WorldPosition = root.Position
	s.Parent = anchor
	Debris:AddItem(anchor, 3.2)
	s:Play()
	if custom then
		task.delay(1.5, function()
			if s.Parent and not s.IsLoaded then
				warn("[RICK] sound ID " .. custom .. " did not load (private or wrong ID)")
			end
		end)
	end
	-- cut long tracks short with a quick fade
	task.delay(2.5, function()
		TweenService:Create(s, TweenInfo.new(0.5), { Volume = 0 }):Play()
	end)
	Debris:AddItem(s, 3.1)
end

local function screenFlash(pos)
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - pos).Magnitude > 90 then return end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Brightness, cc.TintColor = 0.25, Color3.fromRGB(185, 215, 255)
	cc.Parent = cam
	TweenService:Create(cc, TweenInfo.new(0.25), { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	Debris:AddItem(cc, 0.3)
end

local function strike(root)
	thunder(root)
	task.spawn(function()
		local blue = Color3.fromRGB(45, 125, 255)
		local hit = root.Position
		local sky = hit + Vector3.new(math.random(-14, 14), 70, math.random(-14, 14))
		local main = fractal(sky, hit, 0.2, 5)
		local branches = {}
		for _ = 1, 6 do
			local k = math.random(4, #main - 6)
			local start = main[k]
			local stop = start + Vector3.new(math.random(-12, 12), -math.random(4, 14), math.random(-12, 12))
			branches[#branches + 1] = fractal(start, stop, 0.22, 3)
		end
		-- one bright stroke, then weaker return strokes along the same channel
		for flash, width in ipairs({ 0.9, 0.45, 0.7 }) do
			local parts = {}
			drawBolt(parts, main, width, blue)
			if flash == 1 then
				for _, branch in ipairs(branches) do drawBolt(parts, branch, width * 0.35, blue) end
			end
			for _ = 1, 6 do -- arcs crawling over the body
				local from = hit + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 6
				drawBolt(parts, fractal(from, hit + Vector3.new(0, math.random(-3, 2), 0), 0.3, 3), 0.1, blue)
			end
			local glow = att()
			glow.WorldPosition = hit + Vector3.new(0, 2, 0)
			parts[#parts + 1] = glow
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness = blue, 60, width * 14
			light.Parent = glow
			screenFlash(hit)
			task.wait(0.07)
			destroyAll(parts)
			task.wait(flash == 1 and 0.05 or 0.09)
		end
		impact(hit, { glow = blue, core = Color3.new(1, 1, 1) })
	end)
end

local function finish(model, boom)
	local st = active[model]
	if not st then return end
	active[model] = nil
	st.spark.Enabled = false
	st.head.Transparency = 1
	st.light.Enabled = false
	for _, bolt in ipairs(st.bolts) do bolt[3].Enabled = false end
	if boom then impact(st.last, st.pal) end
	if (boom or not model.Parent) and isOn() and Crown.Settings and Crown.Settings["Veil_Hit Lightning"] ~= false then
		local root = survivorNear(st.last, st.dir)
		if root then strike(root) end
	end
	-- beri waktu trail memudar
	task.delay(1.2, function()
		for _, a in ipairs(st.parts) do a:Destroy() end
	end)
end

local function setPair(pair, center, offset)
	pair[1].WorldPosition = center + offset
	pair[2].WorldPosition = center - offset
end

table.insert(conns, RunService.RenderStepped:Connect(function(dt)
	local newLevel = readLevel()
	if newLevel ~= level then
		level = newLevel
		for _, st in pairs(active) do style(st) end
	end
	for model, st in pairs(active) do
		if not model.Parent or not isOn() then
			finish(model, false)
		else
			local pos = model:GetPivot().Position
			local move = pos - st.last
			if move.Magnitude > 0.01 then st.dir = move.Unit end
			st.last = pos
			st.t += dt
			local ref = math.abs(st.dir.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis
			local side = st.dir:Cross(ref).Unit
			local up = side:Cross(st.dir).Unit
			local w = LEVELS[level].w
			setPair(st.glow, pos, side * 0.55 * w)
			setPair(st.core, pos, up * 0.14 * w)
			setPair(st.aura, pos, up * 0.8 * w)
			st.head.CFrame = CFrame.new(pos)
			for i, ribbon in ipairs(st.ribbons) do
				local galaxy = st.pal.galaxy
				local a = st.t * (galaxy and 28 or 22) + i * math.pi * 2 / #st.ribbons
				local out = side * math.cos(a) + up * math.sin(a)
				local radius = galaxy and 1.3 or 0.6
				setPair(ribbon, pos + out * radius * w, out * (galaxy and 0.16 or 0.09) * w)
			end
			st.sparkAtt.WorldPosition = pos

			table.insert(st.history, 1, pos)
			st.history[7] = nil
			if st.t - st.boltAt > 0.05 then
				st.boltAt = st.t
				local prev = pos
				for i, bolt in ipairs(st.bolts) do
					local h = st.history[i + 1]
					if h then
						local nextPos = h + side * (math.random() - 0.5) * 1.6 + up * (math.random() - 0.5) * 1.6
						bolt[1].WorldPosition, bolt[2].WorldPosition = prev, nextPos
						bolt[3].Enabled = not st.pal.galaxy and math.random() > 0.7
						prev = nextPos
					else
						bolt[3].Enabled = false
					end
				end
			end
		end
	end
end))

local function watch(model)
	if not model:IsA("Model") then return end
	task.defer(function()
		local phase = model:GetAttribute("VeilSpearPhase")
		if not isOn() or model:GetAttribute("VeilSpearId") == nil then return end
		if phase ~= "flight" then
			impact(model:GetPivot().Position, palette(nil))
			return
		end
		start(model)
		local c
		c = model:GetAttributeChangedSignal("VeilSpearPhase"):Connect(function()
			if model:GetAttribute("VeilSpearPhase") ~= "flight" then
				c:Disconnect()
				-- posisi final dipasang game setelah atribut, ambil di frame berikutnya
				task.defer(function()
					if active[model] then active[model].last = model:GetPivot().Position end
					finish(model, true)
				end)
			end
		end)
	end)
end

-- blue lightning around the spear while Veil is holding it
local Players = game:GetService("Players")
local HELD_ARCS, HELD_STEPS = 4, 5
local held = {} -- [spear instance] = { part, beams, light }
local scanAt, zapAt = 0, 0

local function visiblePart(spear)
	local best, size = nil, 0
	local list = spear:GetDescendants()
	table.insert(list, spear)
	for _, d in ipairs(list) do
		if d:IsA("BasePart") and d.Transparency < 1 and d.LocalTransparencyModifier < 1 and d.Size.Magnitude > size then
			best, size = d, d.Size.Magnitude
		end
	end
	return best
end

local function release(spear)
	local h = held[spear]
	if not h then return end
	held[spear] = nil
	for _, arc in ipairs(h.arcs) do
		for _, a in ipairs(arc.points) do a:Destroy() end
	end
	h.lightAtt:Destroy()
end

local function charge(spear, part)
	local h = { part = part, arcs = {}, lightAtt = att() }
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = NORMAL.glow, 10, 3
	light.Parent = h.lightAtt
	for i = 1, HELD_ARCS do
		local arc = { points = {}, beams = {} }
		for p = 1, HELD_STEPS + 1 do arc.points[p] = att() end
		for p = 1, HELD_STEPS do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = arc.points[p], arc.points[p + 1]
			b.Color = ColorSequence.new(i % 2 == 0 and NORMAL.core or NORMAL.glow)
			b.Width0, b.Width1 = 0.09, 0.05
			b.LightEmission, b.LightInfluence = 1, 0
			b.FaceCamera, b.Segments = true, 1
			b.Parent = arc.points[p]
			arc.beams[p] = b
		end
		h.arcs[i] = arc
	end
	held[spear] = h
end

local function scan()
	local found = {}
	local function check(container)
		local spear = container and container:FindFirstChild("Spear")
		local part = spear and visiblePart(spear)
		if part then found[spear] = part end
	end
	for _, plr in ipairs(Players:GetPlayers()) do check(plr.Character) end
	local cam = workspace.CurrentCamera
	if cam then
		check(cam:FindFirstChild("VM") or cam:FindFirstChild("ViewModel") or cam:FindFirstChild("Viewmodel"))
	end
	for spear in pairs(held) do
		if not found[spear] or held[spear].part ~= found[spear] then release(spear) end
	end
	for spear, part in pairs(found) do
		if not held[spear] then charge(spear, part) end
	end
end

table.insert(conns, RunService.RenderStepped:Connect(function()
	if Crown.Settings and Crown.Settings["Veil_Held Lightning"] == false then
		for spear in pairs(held) do release(spear) end
		return
	end
	local now = os.clock()
	if now - scanAt > 0.2 then
		scanAt = now
		scan()
	end
	local zap = now - zapAt > 0.05
	if zap then zapAt = now end
	for _, h in pairs(held) do
		local cf, s = h.part.CFrame, h.part.Size
		-- follow the longest axis of the spear
		local axis, u, v, length = cf.LookVector, cf.RightVector, cf.UpVector, s.Z
		if s.X > length then axis, u, length = cf.RightVector, cf.LookVector, s.X end
		if s.Y > length then axis, u, v, length = cf.UpVector, cf.RightVector, cf.LookVector, s.Y end
		h.lightAtt.WorldPosition = cf.Position
		for _, arc in ipairs(h.arcs) do
			if zap then
				arc.offsets = {}
				for p = 1, HELD_STEPS + 1 do
					arc.offsets[p] = Vector2.new(math.random() - 0.5, math.random() - 0.5) * 0.9
				end
				local visible = math.random() > 0.2
				for _, b in ipairs(arc.beams) do b.Enabled = visible end
			end
			for p, a in ipairs(arc.points) do
				local o = arc.offsets and arc.offsets[p] or Vector2.zero
				a.WorldPosition = cf.Position + axis * (((p - 1) / HELD_STEPS - 0.5) * length) + u * o.X + v * o.Y
			end
		end
	end
end))

-- Twist of Fate: lightning along the bullet, strike when it reaches the killer
local function isTofBullet(obj)
	local items = game:GetService("ReplicatedStorage"):FindFirstChild("Items")
	local tof = items and items:FindFirstChild("Twist of Fate")
	local bullets = tof and tof:FindFirstChild("Bullets")
	return bullets ~= nil and (obj:IsA("Model") or obj:IsA("BasePart")) and bullets:FindFirstChild(obj.Name) ~= nil
end

local function killerNear(pos)
	for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root and plr.Team and plr.Team.Name == "Killer" and (root.Position - pos).Magnitude < 6 then
			return root
		end
	end
end

table.insert(conns, workspace.ChildAdded:Connect(function(obj)
	if (Crown.Settings and Crown.Settings["TOF_Lightning"] == false) or not isTofBullet(obj) then return end
	local start = obj:GetPivot().Position
	local blue = Color3.fromRGB(45, 125, 255)
	local parts, last = {}, start
	local born, moved, drawn = os.clock(), os.clock(), 0
	local c
	c = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local pos = obj.Parent and obj:GetPivot().Position or last
		if (pos - last).Magnitude > 0.05 then moved, last = now, pos end
		if now - moved < 0.08 and now - born < 2 then
			if now - drawn > 0.03 and (pos - start).Magnitude > 1 then
				drawn = now
				destroyAll(parts)
				table.clear(parts)
				local back = math.min((pos - start).Magnitude, 30)
				local tail = pos - (pos - start).Unit * back
				drawBolt(parts, fractal(tail, pos, 0.1, 4), 0.25, blue)
				drawBolt(parts, fractal(tail, pos, 0.18, 3), 0.1, blue)
			end
			return
		end
		c:Disconnect()
		destroyAll(parts)
		if (last - start).Magnitude < 1 then return end
		-- final flash from the gun to the hit point
		local flash = {}
		drawBolt(flash, fractal(start, last, 0.06, 6), 0.35, blue)
		task.delay(0.1, function() destroyAll(flash) end)
		impact(last, { glow = blue, core = Color3.new(1, 1, 1) })
		local root = killerNear(last)
		if root then strike(root) end
	end)
end))

-- lightning for every survivor (yourself included) who dies on the third hook
local hookState = {} -- [player] = { char, count, hooked, pos, done }
local hookAt = 0
table.insert(conns, RunService.Heartbeat:Connect(function()
	if os.clock() - hookAt < 0.15 then return end
	hookAt = os.clock()
	local Players = game:GetService("Players")
	for plr in pairs(hookState) do
		if plr.Parent ~= Players then hookState[plr] = nil end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if not (plr.Team and plr.Team.Name == "Killer") then
			local char = plr.Character
			local st = hookState[plr]
			local root = char and char:FindFirstChild("HumanoidRootPart")
			-- a new body outside spectator means a new round
			if char and root and (not st or (st.char ~= char and st.done)) and not (plr.Team and plr.Team.Name == "Spectator") then
				st = { char = char, count = 0, hooked = false, done = false }
				hookState[plr] = st
			end
			if st and not st.done then
				local c = st.char
				local hum = c:FindFirstChildOfClass("Humanoid")
				local hooked = c:GetAttribute("IsHooked") == true
				if hooked and not st.hooked then st.count += 1 end
				st.hooked = hooked
				local value = c:FindFirstChild("HookCount")
				local hooks = value and value:IsA("ValueBase") and tonumber(value.Value) or tonumber(c:GetAttribute("HookCount")) or 0
				hooks = math.max(hooks, st.count)
				local hrp = c:FindFirstChild("HumanoidRootPart")
				if hrp then st.pos = hrp.Position end
				local dead = c:GetAttribute("IsDead") == true or c:GetAttribute("Dead") == true
					or (hum ~= nil and hum.Health <= 0) or not c:IsDescendantOf(workspace)
					or (plr.Team ~= nil and plr.Team.Name == "Spectator")
				if hooks >= 3 or (dead and hooks >= 2 and hooked) or (dead and st.count >= 3) then
					st.done = true
					if st.pos and Crown.Settings and Crown.Settings["Veil_Hook Death FX"] ~= false then
						strike({ Position = st.pos })
					end
				elseif dead then
					st.done = true
				end
			end
		end
	end
end))

G.RickThunderTest = function()
	local char = game:GetService("Players").LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then thunder(root) end
end

table.insert(conns, workspace.ChildAdded:Connect(watch))
for _, c in ipairs(conns) do table.insert(Crown.Connections, c) end

G.VeilFxStop = function()
	for _, c in ipairs(conns) do c:Disconnect() end
	for model in pairs(active) do finish(model, false) end
	for spear in pairs(held) do release(spear) end
end
end
