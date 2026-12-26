-- RICK module: InitHellHands (Kill Effect: Hell Hands / Abyss Hands)
-- Survivor yang mati di hook ditarik tangan neraka atau jurang arwah biru (pilih lewat "Style"). Murni visual di client: tidak memanggil remote apa pun.
local E = ...
local Crown = E.Crown

return function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local Debris = game:GetService("Debris")
	local LP = Players.LocalPlayer

	local CFG = { Hands = 7 }

	-- Audio Abyss: ID dari halaman Creator Store (Pro Sound Effects), belum didengarkan.
	local STYLES = {
		["Hell Hands"] = {
			abyss = false, duration = 5.4, closeAt = 4.7, fxStop = 4.5,
			skin = Color3.fromRGB(38, 22, 20), char = Color3.fromRGB(14, 8, 8),
			ember = Color3.fromRGB(255, 70, 15), claw = Color3.fromRGB(5, 3, 3),
			discEdge = Color3.fromRGB(120, 20, 0), discMid = Color3.fromRGB(35, 3, 0),
			shard = Color3.fromRGB(28, 18, 16), smoke = Color3.fromRGB(25, 8, 8),
			fire0 = Color3.fromRGB(255, 130, 20), fire1 = Color3.fromRGB(90, 0, 0),
			fireSize = 1.6, fireRate = 45, fireSpeed = 2, fireLight = 0.8,
			spark = Color3.fromRGB(255, 190, 80), sparkSize = 0.28, sparkRate = 50,
			tint = Color3.fromRGB(255, 165, 150),
			sounds = {},
		},
		["Abyss Hands"] = {
			abyss = true, duration = 6.2, closeAt = 5.3, fxStop = 4.9,
			skin = Color3.fromRGB(16, 24, 48), char = Color3.fromRGB(4, 7, 18),
			ember = Color3.fromRGB(20, 140, 255), claw = Color3.fromRGB(2, 4, 10),
			discEdge = Color3.fromRGB(0, 90, 220), discMid = Color3.fromRGB(2, 12, 40),
			shard = Color3.fromRGB(14, 20, 36), smoke = Color3.fromRGB(6, 14, 34),
			fire0 = Color3.fromRGB(170, 235, 255), fire1 = Color3.fromRGB(0, 30, 160),
			fireSize = 2.2, fireRate = 70, fireSpeed = 3, fireLight = 1,
			spark = Color3.fromRGB(170, 235, 255), sparkSize = 0.3, sparkRate = 70,
			tint = Color3.fromRGB(140, 185, 255),
			sounds = { -- tanpa jeritan, tanpa petir
				{ id = "rbxassetid://9112795295", at = 0, volume = 1.2, looped = true }, -- Hollow Rumble
				{ id = "rbxassetid://9125880974", at = 0.05, volume = 1.6 }, -- Rock Scrape
				{ id = "rbxassetid://9126214337", at = 0.4, volume = 1.8 }, -- Whisper Bursts
				{ id = "rbxassetid://9116410978", at = 0.6, volume = 1.4 }, -- Magic Swoosh: tangan keluar
				{ id = "rbxassetid://9125402735", at = 1.7, volume = 2 }, -- Boom: cengkeraman
				{ id = "rbxassetid://9116410978", at = 1.95, volume = 1.8, speed = 0.6 }, -- arwah tercabut
				{ id = "rbxassetid://9125880974", at = 3.0, volume = 1.8, speed = 0.7 }, -- tangan raksasa naik
				{ id = "rbxassetid://9125402735", at = 3.95, volume = 2.2, speed = 1.15 }, -- tangan raksasa menutup
				{ id = "rbxassetid://9125402735", at = 4.45, volume = 2.5, speed = 0.65 }, -- ditelan
				{ id = "rbxassetid://9116410978", at = 4.75, volume = 1.6, speed = 1.35 }, -- orb terakhir
			},
		},
	}
	local CORE = Color3.fromRGB(170, 235, 255)

	local G = (getgenv and getgenv()) or _G
	if G.HellStop then pcall(G.HellStop) end
	local alive, conns, state = true, {}, {}

	local function enabled()
		return Crown.Settings["Kill Effect_Hell Hands"] == true
	end

	local folder = Instance.new("Folder")
	folder.Name = "HellHandsFX"
	folder.Parent = workspace

	local function part(size, color, material, parent)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size, p.Color, p.Material = size, color, material or Enum.Material.Slate
		p.Parent = parent
		return p
	end

	local function ease(a, b, t)
		local x = math.clamp((t - a) / (b - a), 0, 1)
		return x * x * (3 - 2 * x)
	end

	-- warna diisi per play() sesuai style yang dipilih
	local SKIN, CHAR, EMBER, CLAW

	-- tulang organik: ellipsoid meruncing yang saling tumpuk, bukan balok
	local function bone(parent, color, material)
		local p = part(Vector3.new(1, 1, 1), color, material or Enum.Material.Slate, parent)
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
		return p
	end

	local function setBone(p, a, b, r)
		local d = b - a
		local len = math.max(d.Magnitude, 0.05)
		p.Size = Vector3.new(r * 2, r * 2, len + r * 1.4)
		local up = math.abs(d.Unit.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
		p.CFrame = CFrame.lookAt((a + b) / 2, b, up)
	end

	local ARM_N = 9
	local function makeHand(parent, s)
		local h = { s = s, arm = {}, veins = {}, fingers = {} }
		for i = 1, ARM_N do
			h.arm[i] = bone(parent, SKIN:Lerp(CHAR, 1 - i / ARM_N))
		end
		for i = 1, 3 do h.veins[i] = bone(parent, EMBER, Enum.Material.Neon) end
		h.palm = bone(parent, SKIN)
		for i = 1, 5 do
			h.fingers[i] = {
				bone(parent, SKIN), bone(parent, SKIN:Lerp(CHAR, 0.35)), bone(parent, CHAR),
				claw = bone(parent, CLAW, Enum.Material.SmoothPlastic),
			}
		end
		return h
	end

	local function bezier(a, b, c, t)
		return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
	end

	-- base = titik keluar di tanah, wrist = pergelangan, grab = titik badan yang dicengkeram
	local function poseHand(h, base, wrist, grab, curl, time, phase)
		local s = h.s
		local out = Vector3.new(base.X - grab.X, 0, base.Z - grab.Z)
		out = out.Magnitude > 0.1 and out.Unit or Vector3.xAxis
		local ctrl = base:Lerp(wrist, 0.5) + out * 1.6 * s + Vector3.new(0, 0.6 * s, 0)
		local side = out:Cross(Vector3.yAxis)
		local prev = base - Vector3.new(0, 1, 0)
		local pts = {}
		for i = 1, ARM_N do
			local u = i / ARM_N
			local p = bezier(base, ctrl, wrist, u) + side * math.sin(time * 5 + phase + u * 7) * 0.14 * s * (1 - u)
			setBone(h.arm[i], prev, p, s * (0.48 - 0.26 * u + 0.05 * math.sin(u * 17)))
			pts[i], prev = p, p
		end
		for i = 1, 3 do
			local k = i * 2
			local off = side * (i - 2) * 0.18 * s + out * 0.2 * s
			setBone(h.veins[i], pts[k] + off, pts[k + 2] + off * 0.4, 0.035 * s)
		end
		local fwd = grab - wrist
		fwd = fwd.Magnitude > 0.05 and fwd.Unit or Vector3.yAxis
		local right = fwd:Cross(Vector3.yAxis)
		right = right.Magnitude > 0.05 and right.Unit or side
		local normal = right:Cross(fwd).Unit
		local knuckle = wrist + fwd * 0.75 * s
		setBone(h.palm, wrist, knuckle, 0.34 * s)
		for i, f in ipairs(h.fingers) do
			local thumb = i == 5
			local spread = thumb and 1.15 or (i - 2.5) * 0.3
			local start = thumb and wrist + fwd * 0.25 * s + right * 0.3 * s or knuckle + right * (i - 2.5) * 0.22 * s
			local dir = CFrame.fromAxisAngle(normal, -spread * (1 - curl * 0.55)):VectorToWorldSpace(fwd)
			local bendAxis = dir:Cross(normal)
			bendAxis = bendAxis.Magnitude > 0.05 and bendAxis.Unit or right
			local p = start
			local twitch = math.sin(time * 9 + phase + i * 2) * 0.08 * (1 - curl)
			for j = 1, 3 do
				local bend = -0.35 + curl * (0.45 + j * 0.3) + twitch
				local d = CFrame.fromAxisAngle(bendAxis, bend):VectorToWorldSpace(dir)
				local q = p + d * (0.72 - j * 0.11) * s
				setBone(f[j], p, q, (0.17 - j * 0.028) * s)
				p, dir = q, d
			end
			setBone(f.claw, p, p + CFrame.fromAxisAngle(bendAxis, 0.5):VectorToWorldSpace(dir) * 0.42 * s, 0.045 * s)
		end
	end

	local function cloneBody(char)
		local was = char.Archivable
		char.Archivable = true
		local ok, c = pcall(char.Clone, char)
		char.Archivable = was
		if not ok or not c then return nil end
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("Highlight") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		return c
	end

	local function groundBelow(pos)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { folder }
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then table.insert(ignore, p.Character) end
		end
		local hooks = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hooks")
		if hooks then table.insert(ignore, hooks) end
		rp.FilterDescendantsInstances = ignore
		local r = workspace:Raycast(pos + Vector3.new(0, 1, 0), Vector3.new(0, -30, 0), rp)
		return r and r.Position or (pos - Vector3.new(0, 4, 0))
	end

	local function emitter(parent, tex, c0, c1, size, rate, speed)
		local e = Instance.new("ParticleEmitter")
		e.Texture = tex
		e.Color = ColorSequence.new(c0, c1)
		e.Size = NumberSequence.new(size, 0)
		e.Transparency = NumberSequence.new(0.2, 1)
		e.Lifetime = NumberRange.new(0.6, 1.3)
		e.Speed = NumberRange.new(speed, speed * 2)
		e.Rate = rate
		e.LightEmission = 0.8
		e.EmissionDirection = Enum.NormalId.Top
		e.Parent = parent
		return e
	end

	-- animasi badan (salinan lokal): sendi digerakkan lewat C0, jalan untuk R6 dan R15
	local function rig(body)
		local root = body:FindFirstChild("HumanoidRootPart")
		local hum = body:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.RequiresNeck, hum.BreakJointsOnDeath = false, false
			hum.EvaluateStateMachine = false
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		if not root then return {} end
		body.PrimaryPart = root
		root.Anchored = true
		local joints = {}
		for _, d in ipairs(body:GetDescendants()) do
			if d:IsA("Motor6D") then
				local name = d.Name:gsub(" ", "")
				table.insert(joints, { m = d, c0 = d.C0, name = name })
			end
		end
		for _, d in ipairs(body:GetDescendants()) do
			if d:IsA("BasePart") and d ~= root then
				d.Anchored, d.Massless, d.CanCollide = false, true, false
			end
		end
		-- bagian yang tidak tersambung ke badan dikunci supaya tidak jatuh
		for _, d in ipairs(body:GetDescendants()) do
			if d:IsA("BasePart") and d.AssemblyRootPart ~= root then d.Anchored = true end
		end
		return joints
	end

	local function animate(joints, t)
		local panic = ease(0.3, 0.9, t)
		local flail = ease(1.6, 2.1, t)
		local reach = ease(3.4, 3.9, t) -- tangan menggapai ke atas minta tolong
		local s = math.sin
		for _, j in ipairs(joints) do
			if j.m.Parent then
				local x, y, z = 0, 0, 0
				local side = j.name:find("Right") and 1 or -1
				local ph = side > 0 and 0 or 2.3
				if j.name:find("Shoulder") then
					x = flail * (1.5 + s(t * 13 + ph) * 0.9) * (1 - reach) + reach * (2.9 + s(t * 7 + ph) * 0.2)
					z = side * (flail * (0.6 + s(t * 9 + ph) * 0.5) * (1 - reach) + reach * 0.25)
				elseif j.name:find("Elbow") then
					x = flail * (0.7 + s(t * 15 + ph) * 0.6) * (1 - reach * 0.8)
				elseif j.name:find("Hip") then
					x = flail * s(t * 11 + ph * 1.4) * 0.8 * (1 - reach * 0.6)
					z = side * flail * 0.15
				elseif j.name:find("Knee") then
					x = -flail * math.abs(s(t * 11 + ph)) * 1.1
				elseif j.name == "Neck" then
					x = -0.5 * panic * (1 - reach) + 0.55 * reach
					y = s(t * 6) * 0.7 * panic * (1 - reach)
				elseif j.name == "Waist" or j.name == "RootJoint" or j.name == "Root" then
					y = s(t * 8) * 0.3 * flail
					x = 0.25 * reach
				end
				j.m.C0 = CFrame.new(j.c0.Position) * CFrame.Angles(x, y, z) * j.c0.Rotation
			end
		end
	end

	-- efek tambahan: rantai, lingkaran rune, arwah, batu melayang, gelombang kejut, pilar
	local function neon(size, color, parent)
		return part(size, color, Enum.Material.Neon, parent)
	end

	local function makeSoul(body)
		local soul = cloneBody(body)
		if not soul then return nil end
		for _, d in ipairs(soul:GetDescendants()) do
			if d:IsA("Decal") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("SurfaceAppearance") or d:IsA("Humanoid") then
				d:Destroy()
			elseif d:IsA("SpecialMesh") then
				d.TextureId = ""
			elseif d:IsA("BasePart") then
				d.Material, d.Color, d.CastShadow, d.LocalTransparencyModifier = Enum.Material.ForceField, CORE, false, 0
				if d:IsA("MeshPart") then d.TextureID = "" end
				if d.Name == "HumanoidRootPart" then d.Transparency = 1 end
			end
		end
		return soul
	end

	local CHAINS, LINKS, SEG, WISPS, ROCKS = 4, 14, 24, 10, 18

	local function makeExtras(root, ground, scale, body)
		local x = { chains = {}, rings = {}, wisps = {}, rocks = {}, waves = {} }
		for i = 1, CHAINS do
			local links = {}
			for k = 1, LINKS do
				links[k] = neon(Vector3.new(0.1, 0.1, 0.1), k % 2 == 0 and EMBER or Color3.fromRGB(40, 70, 130), root)
			end
			x.chains[i] = { links = links, ang = (i - 0.5) / CHAINS * math.pi * 2 }
		end
		for n = 1, 2 do
			x.rings[n] = {}
			for i = 1, SEG do x.rings[n][i] = neon(Vector3.new(0.1, 0.1, 0.1), n == 1 and EMBER or CORE, root) end
		end
		for i = 1, WISPS do
			local p = neon(Vector3.new(0.3, 0.3, 0.3) * scale, CORE, root)
			p.Shape, p.CFrame = Enum.PartType.Ball, CFrame.new(ground)
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = Vector3.new(0, 0.18, 0), Vector3.new(0, -0.18, 0)
			a0.Parent, a1.Parent = p, p
			local trail = Instance.new("Trail")
			trail.Attachment0, trail.Attachment1 = a0, a1
			trail.Color = ColorSequence.new(CORE, EMBER)
			trail.Transparency = NumberSequence.new(0.1, 1)
			trail.Lifetime, trail.LightEmission, trail.FaceCamera = 0.45, 1, true
			trail.Parent = p
			x.wisps[i] = { p = p, trail = trail, phase = i / WISPS * math.pi * 2, speed = 2.2 + math.random() * 1.6 }
		end
		for i = 1, ROCKS do
			x.rocks[i] = {
				p = part(Vector3.one, Color3.fromRGB(14, 20, 34), Enum.Material.Basalt, root),
				ang = math.random() * math.pi * 2,
				dist = 1.5 + math.random() * 3.5,
				high = 1 + math.random() * 4.5,
				size = 0.25 + math.random() * 0.65,
			}
		end
		for i, at in ipairs({ 1.7, 4.45 }) do
			local p = neon(Vector3.new(0.05, 1, 1), EMBER, root)
			p.Shape, p.Transparency = Enum.PartType.Cylinder, 1
			x.waves[i] = { p = p, at = at }
		end
		x.pillar = neon(Vector3.one, EMBER, root)
		x.core = neon(Vector3.one, CORE, root)
		x.pillar.Shape, x.core.Shape = Enum.PartType.Cylinder, Enum.PartType.Cylinder
		x.pillar.Transparency, x.core.Transparency = 1, 1
		if body then x.soul = makeSoul(body) end
		if x.soul then x.soulStart = x.soul:GetPivot() end
		return x
	end

	local function updateExtras(x, root, ground, scale, r, center, sink, t)
		local flat = CFrame.Angles(0, 0, math.rad(90))
		for i, c in ipairs(x.chains) do
			local p = ease(1.25 + i * 0.09, 1.85 + i * 0.09, t) * (1 - ease(4.55, 4.8, t))
			local dir = Vector3.new(math.cos(c.ang), 0, math.sin(c.ang))
			local anchor = ground + dir * math.max(r * 0.5, 1)
			local tip = anchor:Lerp(center + dir * 0.55 - Vector3.new(0, 0.2, 0), p)
			local taut = ease(2.4, 2.75, t)
			local mid = anchor:Lerp(tip, 0.5) + dir * 1.8 * scale * (1 - taut) + Vector3.new(0, 1.2 * (1 - taut), 0)
			local a = anchor
			for k, link in ipairs(c.links) do
				local b = bezier(anchor, mid, tip, k / LINKS)
				local len = (b - a).Magnitude
				link.Transparency = (p <= 0.01 or len < 0.02) and 1 or 0
				if len >= 0.02 then
					local up = math.abs((b - a).Unit.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
					link.Size = Vector3.new(0.3 * scale, 0.1 * scale, len * 1.2)
					link.CFrame = CFrame.lookAt((a + b) / 2, b, up) * CFrame.Angles(0, 0, (k % 2) * math.pi / 2)
				end
				a = b
			end
		end
		for n, ring in ipairs(x.rings) do
			local radius = r * (n == 1 and 0.66 or 0.45)
			local spin = n == 1 and t * 0.9 or -t * 1.6
			for i, p in ipairs(ring) do
				local ang = i / SEG * math.pi * 2 + spin
				local at = ground + Vector3.new(math.cos(ang) * radius, 0.16 + n * 0.02, math.sin(ang) * radius)
				local glyph = i % 3 == 0
				p.Size = glyph and Vector3.new(0.12, 0.08, math.max(radius * 0.22, 0.1))
					or Vector3.new(math.max(radius * math.pi * 2 / SEG * 0.8, 0.1), 0.08, 0.1)
				p.CFrame = CFrame.new(at) * CFrame.Angles(0, -ang + math.pi / 2, 0)
				p.Transparency = radius < 0.3 and 1 or 0.1
			end
		end
		local suck = ease(3.7, 4.6, t)
		for _, w in ipairs(x.wisps) do
			local ang = w.phase + t * w.speed + suck * 6
			local radius = (5.5 - 5 * suck) * scale * ease(0.6, 1.6, t)
			local y = (math.sin(t * 2 + w.phase) + 1.6) * 1.6 * scale * (1 - suck)
			w.p.CFrame = CFrame.new(ground + Vector3.new(math.cos(ang) * radius, y, math.sin(ang) * radius))
			local on = t > 0.6 and t < 4.6
			w.p.Transparency, w.trail.Enabled = on and 0 or 1, on
		end
		for i, k in ipairs(x.rocks) do
			local up = ease(0.7 + (i % 6) * 0.1, 2.3 + (i % 6) * 0.1, t) * (1 - ease(3.6, 4.4, t))
			local dist = k.dist * scale * (1 - 0.6 * ease(3.6, 4.4, t))
			local bob = math.sin(t * 2.5 + i) * 0.25 * up
			local at = ground + Vector3.new(math.cos(k.ang) * dist, k.high * up + bob - 0.3 * (1 - up), math.sin(k.ang) * dist)
			k.p.Size = Vector3.new(k.size, k.size * 0.7, k.size * 0.85)
			k.p.CFrame = CFrame.new(at) * CFrame.Angles(t * 1.3 + i, t * 0.9, i)
			k.p.Transparency = (up <= 0.01) and 1 or 0
		end
		for _, w in ipairs(x.waves) do
			local age = (t - w.at) / 0.65
			if age >= 0 and age < 1 then
				local d = (1 - (1 - age) ^ 3) * 24 * scale
				w.p.Size = Vector3.new(0.12, d, d)
				w.p.CFrame = CFrame.new(ground + Vector3.new(0, 0.25, 0)) * flat
				w.p.Transparency = 0.35 + 0.65 * age
			else
				w.p.Transparency = 1
			end
		end
		local height = 45 * ease(4.4, 4.62, t)
		local width = 3.4 * scale * (1 - ease(4.75, 5.6, t))
		for n, p in ipairs({ x.pillar, x.core }) do
			local w = width * (n == 1 and 1 or 0.4)
			if height > 0.1 and w > 0.05 then
				p.Size = Vector3.new(height, w, w)
				p.CFrame = CFrame.new(ground + Vector3.new(0, height / 2, 0)) * flat
				p.Transparency = n == 1 and 0.55 or 0.1
			else
				p.Transparency = 1
			end
		end
		-- arwah tercabut dari badan, meronta, lalu disentak ke bawah
		if x.soul then
			local out = ease(1.95, 2.7, t)
			local yank = ease(3.35, 3.95, t)
			if out > 0 and yank < 1 then
				x.soul.Parent = root
				local lift = Vector3.new(math.sin(t * 17) * 0.2, 3.4 * out * (1 - yank) - 7 * yank, math.cos(t * 13) * 0.2)
				x.soul:PivotTo(CFrame.new(lift - sink) * x.soulStart * CFrame.Angles(-0.35 * out, math.sin(t * 6) * 0.25, 0))
			else
				x.soul.Parent = nil
			end
		end
	end

	local function backOut(a, b, t)
		local y = math.clamp((t - a) / (b - a), 0, 1) - 1
		return 1 + 2.7 * y * y * y + 1.7 * y * y
	end

	-- poles Abyss: riak air arwah, cipratan, cakar menyala, dua tangan raksasa, orb penutup
	local function makePolish(root, ground, scale, hands)
		local x = { ripples = {}, splashes = {}, giants = {} }
		local function ripple(pos, at, life, size)
			local p = part(Vector3.new(0.05, 0.1, 0.1), CORE, Enum.Material.Neon, root)
			p.Shape, p.Transparency = Enum.PartType.Cylinder, 1
			table.insert(x.ripples, { p = p, pos = pos, at = at, life = life, size = size })
		end
		for i = 0, 2 do ripple(ground + Vector3.new(0, 0.2, 0), 0.1 + i * 0.35, 0.8, 11 * scale) end
		for _, it in ipairs(hands) do
			local at = 0.6 + it.delay
			local pos = Vector3.new(it.base.X, ground.Y + 0.22, it.base.Z)
			ripple(pos, at, 0.5, 4 * scale)
			local src = part(Vector3.new(1, 0.1, 1), CORE, nil, root)
			src.Transparency, src.CFrame = 1, CFrame.new(pos)
			local e = emitter(src, "rbxasset://textures/particles/sparkles_main.dds", CORE, EMBER, 0.6, 0, 9)
			e.Acceleration, e.SpreadAngle = Vector3.new(0, -28, 0), Vector2.new(35, 35)
			table.insert(x.splashes, { e = e, at = at, done = false })
			local aura = emitter(it.h.palm, "rbxasset://textures/particles/fire_main.dds", CORE, EMBER, 0.7 * scale, 14, 0.5)
			aura.LightEmission, aura.Lifetime = 1, NumberRange.new(0.25, 0.5)
			for _, f in ipairs(it.h.fingers) do
				f.claw.Material, f.claw.Color = Enum.Material.Neon, CORE
			end
		end
		local camRight = workspace.CurrentCamera.CFrame.RightVector
		local right = Vector3.new(camRight.X, 0, camRight.Z)
		right = right.Magnitude > 0.1 and right.Unit or Vector3.xAxis
		for i, side in ipairs({ right, -right }) do
			local model = Instance.new("Model")
			x.giants[i] = { model = model, h = makeHand(model, scale * 2.8), side = side }
		end
		x.orb = part(Vector3.one * scale, CORE, Enum.Material.Neon, root)
		x.orb.Shape, x.orb.Transparency, x.orb.CFrame = Enum.PartType.Ball, 1, CFrame.new(ground)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0.45 * scale, 0, 0), Vector3.new(-0.45 * scale, 0, 0)
		a0.Parent, a1.Parent = x.orb, x.orb
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a0, a1
		trail.Color, trail.Transparency = ColorSequence.new(CORE, EMBER), NumberSequence.new(0, 1)
		trail.Lifetime, trail.LightEmission, trail.FaceCamera, trail.Enabled = 0.7, 1, true, false
		trail.Parent = x.orb
		x.trail = trail
		return x
	end

	local function updatePolish(x, root, ground, scale, center, t)
		local flat = CFrame.Angles(0, 0, math.rad(90))
		for _, w in ipairs(x.ripples) do
			local age = (t - w.at) / w.life
			if age >= 0 and age < 1 then
				local d = (1 - (1 - age) ^ 2) * w.size
				w.p.Size = Vector3.new(0.06, d, d)
				w.p.CFrame = CFrame.new(w.pos) * flat
				w.p.Transparency = 0.55 + 0.45 * age
			else
				w.p.Transparency = 1
			end
		end
		for _, s in ipairs(x.splashes) do
			if not s.done and t >= s.at then
				s.done = true
				s.e:Emit(24)
			end
		end
		local rise = backOut(3.0, 3.65, t)
		local close = ease(3.6, 3.95, t)
		for i, g in ipairs(x.giants) do
			if t > 3.0 and t < 4.7 then
				g.model.Parent = root
				local s = g.h.s
				local hidden = ground + g.side * 3.4 * scale - Vector3.new(0, 6 * scale, 0)
				local hover = center + g.side * (3.2 - 2.1 * close) * scale + Vector3.new(0, 1.2 - 1.4 * close, 0)
				local wrist = hidden:Lerp(hover, rise)
				local base = ground + g.side * 3.6 * scale - Vector3.new(0, 1.5 * s + 6 * ease(4.3, 4.7, t), 0)
				local grab = center + Vector3.new(0, 1.8 * (1 - close), 0)
				poseHand(g.h, base, wrist, grab, close, t, i * 2)
			else
				g.model.Parent = nil
			end
		end
		local up = ease(4.75, 5.6, t)
		local showing = t > 4.75 and t < 5.6
		x.orb.CFrame = CFrame.new(ground + Vector3.new(math.sin(up * 14) * 1.2 * (1 - up), 22 * up, math.cos(up * 14) * 1.2 * (1 - up)))
		x.orb.Transparency = showing and up * 0.8 or 1
		x.trail.Enabled = showing
	end

	local function play(body, bodyPos)
		local style = STYLES[Crown.Settings["Kill Effect_Style"]] or STYLES["Hell Hands"]
		local duration, abyss = style.duration, style.abyss
		SKIN, CHAR, EMBER, CLAW = style.skin, style.char, style.ember, style.claw
		local ground = groundBelow(bodyPos)
		local height = math.clamp(bodyPos.Y - ground.Y, 1.5, 12)
		local scale = math.clamp(height / 4.5, 1, 1.9)
		local root = Instance.new("Model")
		root.Parent = folder

		-- lubang: cakram hitam berlapis + cincin bara bergerigi yang berputar
		local flat = CFrame.Angles(0, 0, math.rad(90))
		local discs = {}
		for i, d in ipairs({ { 1.12, style.discEdge, 0.45 }, { 1, style.discMid, 0.05 }, { 0.72, Color3.new(0, 0, 0), 0 } }) do
			local p = part(Vector3.new(0.05, 1, 1), d[2], i == 1 and Enum.Material.Neon or Enum.Material.SmoothPlastic, root)
			p.Shape, p.Transparency = Enum.PartType.Cylinder, d[3]
			discs[i] = { p = p, k = d[1], y = 0.03 * i }
		end
		local shards = {}
		for i = 1, 26 do
			shards[i] = {
				p = part(Vector3.new(1, 1, 1), style.shard, Enum.Material.Basalt, root),
				ang = i / 26 * math.pi * 2 + math.random() * 0.2,
				size = Vector3.new(0.4 + math.random() * 0.6, 0.3 + math.random() * 1.1, 0.3 + math.random() * 0.5),
				tilt = math.random() * 0.8 - 0.4,
			}
		end

		local src = part(Vector3.new(6 * scale, 0.2, 6 * scale), EMBER, nil, root)
		src.Transparency, src.CFrame = 1, CFrame.new(ground)
		local fire = emitter(src, "rbxasset://textures/particles/fire_main.dds", style.fire0, style.fire1, style.fireSize, style.fireRate, style.fireSpeed)
		local smoke = emitter(src, "rbxasset://textures/particles/smoke_main.dds", style.smoke, Color3.new(0, 0, 0), 5, 22, 1)
		fire.LightEmission = style.fireLight
		smoke.LightEmission, smoke.Lifetime = 0, NumberRange.new(1.5, 2.6)
		smoke.Transparency = NumberSequence.new(0.45, 1)
		local embers = emitter(src, "rbxasset://textures/particles/sparkles_main.dds", style.spark, EMBER, style.sparkSize, style.sparkRate, 5)
		embers.Lifetime, embers.Acceleration = NumberRange.new(1, 2.5), Vector3.new(0, 3, 0)
		embers.SpreadAngle = Vector2.new(25, 25)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = EMBER, 26, 0, true
		light.Parent = src

		local camPos = workspace.CurrentCamera.CFrame.Position
		local near = (camPos - ground).Magnitude < 70
		local grade, bloom
		if near then
			grade = Instance.new("ColorCorrectionEffect")
			grade.Parent = game:GetService("Lighting")
			Debris:AddItem(grade, duration + 0.5)
			if abyss then
				bloom = Instance.new("BloomEffect")
				bloom.Intensity, bloom.Size, bloom.Threshold = 0, 24, 1.1
				bloom.Parent = game:GetService("Lighting")
				Debris:AddItem(bloom, duration + 0.5)
			end
		end

		-- tiap tangan mengincar bagian badan yang berbeda
		local targets = {
			Vector3.new(-0.9, -2.4, 0), Vector3.new(0.9, -2.4, 0), Vector3.new(-1.3, 0.2, 0),
			Vector3.new(1.3, 0.2, 0), Vector3.new(0, -0.6, 0.6), Vector3.new(0.2, 1.3, 0.3),
		}
		local hands = {}
		local nHands = math.clamp(math.floor(tonumber(Crown.Settings["Kill Effect_Hands"]) or CFG.Hands), 3, 9)
		for i = 1, nHands do
			local ang = i / nHands * math.pi * 2 + math.random() * 0.5
			hands[i] = {
				h = makeHand(root, scale * (0.85 + math.random() * 0.35)),
				base = ground + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1.8 + math.random()) * scale,
				grab = targets[(i - 1) % #targets + 1],
				delay = (i - 1) * 0.11 + math.random() * 0.1,
				phase = math.random() * 6,
			}
		end

		-- extras menyalin badan untuk arwah, jadi harus sebelum rig() melepas anchor
		local extras = abyss and makeExtras(root, ground, scale, body) or nil
		local polish = abyss and makePolish(root, ground, scale, hands) or nil
		if body then body.Parent = root end
		local joints = body and rig(body) or {}
		local bodyStart = body and body:GetPivot()

		local cues = {}
		for _, cfg in ipairs(style.sounds) do
			local snd = Instance.new("Sound")
			snd.SoundId, snd.Volume = cfg.id, cfg.volume
			snd.Looped, snd.PlaybackSpeed = cfg.looped == true, cfg.speed or 1
			snd.RollOffMinDistance, snd.RollOffMaxDistance = 20, 140
			snd.Parent = src
			table.insert(cues, { cfg = cfg, snd = snd, played = false })
		end
		local lastKick = 0

		local t = 0
		local lastHum
		local conn
		local function stop()
			conn:Disconnect()
			if lastHum then lastHum.CameraOffset = Vector3.zero end
			if grade then grade:Destroy() end
			if bloom then bloom:Destroy() end
			local cam = workspace.CurrentCamera
			if cam and lastKick ~= 0 then cam.FieldOfView -= lastKick end
			lastKick = 0
			if polish then
				for _, g in ipairs(polish.giants) do g.model:Destroy() end
			end
			root:Destroy()
		end
		conn = RunService.RenderStepped:Connect(function(dt)
			t += dt
			if t >= duration or not root.Parent or not alive then
				stop()
				return
			end
			local open = ease(0, 0.9, t) * (1 - ease(style.closeAt, duration, t))
			local r = 8 * scale * open
			for _, d in ipairs(discs) do
				d.p.Size = Vector3.new(0.05, r * d.k, r * d.k)
				d.p.CFrame = CFrame.new(ground + Vector3.new(0, d.y, 0)) * flat
			end
			for _, sh in ipairs(shards) do
				local dir = Vector3.new(math.cos(sh.ang), 0, math.sin(sh.ang))
				local at = ground + dir * (r * 0.55) + Vector3.new(0, -0.8 * (1 - open) + 0.1, 0)
				sh.p.Size = sh.size * math.max(open, 0.05)
				sh.p.CFrame = CFrame.lookAt(at, at + dir) * CFrame.Angles(0.5 + sh.tilt, 0, sh.tilt)
			end
			light.Brightness = 5 * open * (0.8 + math.noise(t * 9, 1) * 0.6)
			fire.Enabled, smoke.Enabled, embers.Enabled = t < style.fxStop, t < style.fxStop, t < style.fxStop
			if grade then
				grade.Brightness, grade.Contrast, grade.Saturation = -0.12 * open, 0.3 * open, -0.35 * open
				grade.TintColor = Color3.new(1, 1, 1):Lerp(style.tint, open)
				local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					lastHum = hum
					local power = (ease(0.6, 1, t) * 0.08 + ease(2.6, 2.9, t) * 0.18) * (1 - ease(3.9, 4.5, t))
					hum.CameraOffset = Vector3.new(math.noise(t * 25, 0), math.noise(0, t * 25), 0) * power
				end
			end

			for _, cue in ipairs(cues) do
				if not cue.played and t >= cue.cfg.at then
					cue.played = true
					cue.snd:Play()
				end
				if cue.played then
					cue.snd.Volume = cue.cfg.volume * (1 - ease(duration - 0.8, duration, t))
				end
			end
			-- hentakan layar (khusus Abyss) saat dicengkeram dan saat ditelan
			local pulse = 0
			for _, at in ipairs(abyss and { 1.7, 3.95, 4.45 } or {}) do
				if t >= at then pulse = math.max(pulse, math.exp(-(t - at) * 6)) end
			end
			if abyss and grade then
				grade.Brightness += 0.3 * pulse
				bloom.Intensity, bloom.Threshold = 0.9 * open + pulse, 1.1
				local cam = workspace.CurrentCamera
				if cam then
					local kick = 14 * pulse
					cam.FieldOfView += kick - lastKick
					lastKick = kick
				end
			end

			-- tarikan tersentak: dua hentakan lalu amblas
			local drag = ease(2.5, 2.75, t) * 0.14 + ease(3.05, 3.3, t) * 0.18 + ease(3.55, 4.4, t) * 0.68
			local sink = Vector3.new(0, drag * (height + 6 * scale), 0)
			local struggle = ease(1.7, 2.0, t) * (1 - ease(3.8, 4.3, t))
			local shake = Vector3.new(math.noise(t * 11, 3), 0, math.noise(t * 11, 9)) * 0.7 * struggle
			local lift = Vector3.new(0, abyss and 1.3 * ease(1.7, 2.4, t) * (1 - ease(2.5, 2.75, t)) or 0, 0)
			local center = bodyPos + shake + lift - sink
			if body and body.Parent then
				local tilt = CFrame.Angles(-0.5 * ease(2.5, 3.6, t), 0, math.noise(t * 7, 5) * 0.35 * struggle)
				body:PivotTo(CFrame.new(shake + lift - sink) * bodyStart * tilt)
				animate(joints, t)
			end
			for _, it in ipairs(hands) do
				local rise = (abyss and backOut or ease)(0.6 + it.delay, 1.7 + it.delay, t)
				local curl = ease(1.55 + it.delay * 0.6, 2.05 + it.delay * 0.6, t)
				local grabAt = center + it.grab * 0.65
				local dirOut = (it.base - ground).Unit
				local hover = grabAt + dirOut * (1.7 - curl * 0.75) * it.h.s + Vector3.new(0, -0.35, 0)
				local hidden = it.base - Vector3.new(0, 4 * scale, 0)
				local wrist = hidden:Lerp(hover, rise) - Vector3.new(0, sink.Y * 0.1, 0)
				local base = it.base - Vector3.new(0, 2 * (1 - rise) + drag * 3, 0)
				poseHand(it.h, base, wrist, hidden:Lerp(grabAt, rise), curl, t, it.phase)
			end
			if extras then updateExtras(extras, root, ground, scale, r, center, sink, t) end
			if polish then updatePolish(polish, root, ground, scale, center, t) end
		end)
		return duration
	end

	-- sembunyikan badan asli (hanya di layar sendiri)
	local function hide(char)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end
		end
	end

	local function flag(p, c, ...)
		for _, name in ipairs({ ... }) do
			if (c and c:GetAttribute(name) == true) or p:GetAttribute(name) == true then return true end
		end
		return false
	end

	table.insert(conns, RunService.Heartbeat:Connect(function()
		if not enabled() then
			if next(state) then table.clear(state) end
			return
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p.Character
			local st = state[p]
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hrp and c:IsDescendantOf(workspace) and (not st or st.char ~= c) then
				-- karakter baru; kalau yang lama mati saat masih di hook, ditangani di bawah dulu
				if not (st and st.hookedAt and not st.done and os.clock() - st.hookedAt < 1) then
					st = { char = c }
					state[p] = st
				end
			end
			if st and not st.done then
				local hooked = st.char == c and hrp and flag(p, c, "IsHooked", "hooked")
				local dead = flag(p, c, "Dead", "IsDead") or (hum and hum.Health <= 0)
					or not st.char:IsDescendantOf(workspace) or st.char ~= c
					or (p.Team ~= nil and p.Team.Name == "Spectator")
				if hooked and not dead then
					st.hookedAt = os.clock()
					st.pos = hrp.Position
					-- salinan badan diperbarui berkala, buat jaga-jaga karakter langsung dihapus
					if not st.clone or os.clock() - st.cloneAt > 2 then
						st.clone, st.cloneAt = cloneBody(c), os.clock()
					end
				elseif dead and st.hookedAt and os.clock() - st.hookedAt < 1 then
					st.done = true
					if st.char.Parent then hide(st.char) end
					if st.clone then
						for _, d in ipairs(st.clone:GetDescendants()) do
							if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
						end
					end
					play(st.clone, st.pos)
				end
			end
		end
	end))

	table.insert(conns, Players.PlayerRemoving:Connect(function(p) state[p] = nil end))
	-- tombol "Test" di menu: mainkan efek pada diri sendiri (hanya di layar sendiri)
	local testing = false
	Crown.TestKillEffect = function()
		local c = LP.Character
		if testing or not (c and c:FindFirstChild("HumanoidRootPart")) then return end
		local copy = cloneBody(c)
		if not copy then return end
		testing = true
		-- badan asli disembunyikan selama tes supaya tarikannya kelihatan
		hide(c)
		local duration = play(copy, c.HumanoidRootPart.Position)
		Debris:AddItem(copy, duration + 1)
		task.delay(duration, function()
			testing = false
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
			end
		end)
	end

	-- lapor audio Abyss yang gagal dimuat di game ini
	task.spawn(function()
		local ids = {}
		for _, cfg in ipairs(STYLES["Abyss Hands"].sounds) do table.insert(ids, cfg.id) end
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(ids, function(id, status)
				if status ~= Enum.AssetFetchStatus.Success then
					warn("[AbyssHands] audio gagal", id, status.Name)
				end
			end)
		end)
	end)

	G.HellStop = function()
		alive = false
		for _, c in ipairs(conns) do c:Disconnect() end
		folder:Destroy()
	end
	if Crown.Connections then
		table.insert(Crown.Connections, { Disconnect = function() pcall(G.HellStop) end })
	end
end
