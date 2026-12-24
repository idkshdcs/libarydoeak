-- FPS Boost: client-side FPS booster and UI. Standard Roblox APIs; executor extras are optional.
-- Levels and toggles are reversible. "Delete effects" is not (rejoin to undo).
print("[AutoBoost] starting")
-- Animation module is injected by gay.lua before this file runs.
local AnimationModule = _G.__FPSBoostAnimation

local function main()
local __state = {}

__state.Players = game:GetService("Players")
__state.Lighting = game:GetService("Lighting")
__state.UserInputService = game:GetService("UserInputService")
__state.RunService = game:GetService("RunService")
__state.HttpService = game:GetService("HttpService")
__state.RealTweenService = game:GetService("TweenService")
__state.tweenSpeed = 100 -- percent; higher makes menu animations quicker
local TweenService = {
	Create = function(_, object, info, goal)
		return __state.RealTweenService:Create(object, TweenInfo.new(info.Time * 100 / __state.tweenSpeed,
			info.EasingStyle, info.EasingDirection, info.RepeatCount, info.Reverses), goal)
	end,
}
__state.TeleportService = game:GetService("TeleportService")

__state.LocalPlayer = __state.Players.LocalPlayer
__state.Terrain = workspace:FindFirstChildOfClass("Terrain")

__state.ICON_ID = 15274979310 -- 0 = no picture
__state.MAXLEVEL = 3
__state.BUDGET = 0.002 -- seconds of sweep work per frame
__state.WIDTH, __state.HEIGHT = 660, 420
__state.YELLOW = Color3.fromRGB(255, 214, 10)

__state.THEMES = {
	Cyborg = { bg = Color3.fromRGB(6, 10, 16), card = Color3.fromRGB(11, 19, 29),
		button = Color3.fromRGB(17, 30, 44), active = Color3.fromRGB(0, 229, 255),
		activeText = Color3.fromRGB(2, 14, 20), text = Color3.fromRGB(214, 248, 255),
		border = Color3.fromRGB(0, 150, 180) },
	Graphite = { bg = Color3.fromRGB(28, 28, 28), card = Color3.fromRGB(38, 38, 38),
		button = Color3.fromRGB(54, 54, 54), active = Color3.fromRGB(225, 225, 225),
		activeText = Color3.fromRGB(16, 16, 16), text = Color3.fromRGB(240, 240, 240),
		border = Color3.fromRGB(105, 105, 105) },
	Black = { bg = Color3.fromRGB(8, 8, 8), card = Color3.fromRGB(18, 18, 18),
		button = Color3.fromRGB(32, 32, 32), active = Color3.fromRGB(200, 200, 200),
		activeText = Color3.fromRGB(0, 0, 0), text = Color3.fromRGB(235, 235, 235),
		border = Color3.fromRGB(85, 85, 85) },
	Silver = { bg = Color3.fromRGB(222, 222, 222), card = Color3.fromRGB(238, 238, 238),
		button = Color3.fromRGB(205, 205, 205), active = Color3.fromRGB(50, 50, 50),
		activeText = Color3.fromRGB(255, 255, 255), text = Color3.fromRGB(20, 20, 20),
		border = Color3.fromRGB(120, 120, 120) },
}
__state.THEME_ORDER = { "Cyborg", "Graphite", "Black", "Silver" }

-- Each flag and the level that turns it on.
__state.FLAGS = {
	{ "gray", 1 }, { "sky", 1 }, { "screen", 1 },
	{ "particles", 2 }, { "shadows", 2 }, { "animations", 2 },
	{ "textures", 3 }, { "lights", 3 }, { "accessories", 3 }, { "players", 3 },
	{ "quality", 3 }, { "decor", 3 }, { "guis", 3 },
}

__state.TEXT = {
	en = {
		title = "FPS Boost", on = "ON", offword = "OFF", langName = "English",
		tabs = { "Boost", "Effects", "Switches", "PvP", "Player", "Server", "Settings" },
		help = { "Pick one speed mode", "Hide skill effects you don't want", "Turn single things off",
			"Crosshair and your own stats", "Movement and lighting", "Rejoin, hop or join by id", "Look, language and help" },
		modes = { [0] = "Off", "Light", "Medium", "Fast" },
		info = { [0] = "Original graphics", "Gray world, blank sky, no screen effects",
			"Also no particles, shadows or others' animations", "Fast mode: bare map with no extras" },
		customMix = "Custom mix", ready = "Ready", working = "Working...", done = "Done",
		deleted = "Deleted: ", unsupported = "Not supported here", locked = "Locked on until you close or rejoin",
		loading = "Loading", sure = "Close and unload?", yes = "Yes", no = "No",
		run = "Apply", scanBtn = "Scan", confirm = "Tap again", deleteBtn = "Delete", hideAllBtn = "Hide all",
		showAllBtn = "Show all", hideBtn = "Hide", hiddenBtn = "Hidden", selectAllBtn = "Select all",
		press = "Press a key", copy = "Copy", copied = "Copied", resetBtn = "Reset", iconHint = "Icon id or link",
		attackRange = { "Attack range" }, autoAttack = { "Auto-attack entities", "Activates your equipped Tool when eligible humanoid targets are inside the yellow zone" },
		autoAim = { "Auto-aim", "Softly guides the camera toward the selected target" }, autoLock = { "Auto-lock", "Snaps the camera toward the nearest player" },
		walkWater = { "Walk on water", "Creates a temporary local platform beneath your character" }, removeLava = { "Remove lava", "Locally hides and disables parts identified as lava" },
		teleportSpeed = { "Teleport tween speed" }, secTeleport = "Teleport movement",
		secThis = "This server", reload = { "Reload after teleport", "Needs FPSBoost.lua in the workspace folder" },
		noFile = "Save this script as FPSBoost.lua in the workspace folder", tween = { "Menu animation speed" }, secList = "Players here", follow = { "Follow the mouse", "Off keeps it at screen center" },
		gameName = { "Game" }, restricted = "Roblox blocked this teleport (773): the place is restricted", secJoin = "Join by id", secHop = "Server hop", joinBtn = "Join", goBtn = "Go",
		idHint = "Paste JobId here", searching = "Searching...", joining = "Joining...", badId = "That is not a JobId",
		noServer = "No matching server found", limited = "Roblox is rate limiting, wait a minute",
		failed = "Could not fetch servers", tpFailed = "Join failed: ", noId = "No id in Studio",
		jobid = { "JobId" }, joinId = { "Join this id", "Same game only" },
		rejoin = { "Rejoin", "Back into this server" }, random = { "Random server", "Any server with a free slot" },
		lowest = { "Emptiest server", "Fewest players found" }, under = { "Quiet server", "Fewer players than your limit" },
		limit = { "Player limit (fewer than)" },
		secMode = "Speed mode", secPerf = "Performance", secTools = "Effect tools", secFound = "Effects found",
		secQuick = "Quick pick", secLight = "Sky and lighting", secFx = "Effects and motion",
		secWorld = "Map detail", secPlayers = "Other players", secCross = "Crosshair", secInfo = "Match tools",
		secMove = "Movement", secView = "Your view", secLook = "Appearance", secHelp = "Help",
		fpsNow = { "Current FPS", "Updates twice a second" }, cap = { "FPS cap" },
		auto = { "Auto boost", "Raises the mode when FPS stays low" },
		black = { "Black screen (AFK)", "Stops 3D drawing while you're away" },
		rescan = { "Scan again", "Use a skill first, then scan" }, hideAll = { "Hide every effect", "Hides all effects in the list" },
		showAll = { "Show hidden effects", "Brings hidden effects back" },
		delete = { "Delete effects", "Permanent until you rejoin" }, none = { "No effects yet", "Use a skill, then scan again" },
		selectAll = { "Turn everything on", "Stays on until you close" },
		gray = { "Grayscale", "Removes color from the world" }, sky = { "Blank sky", "Removes the skybox" },
		screen = { "Screen effects", "Turns off blur, bloom and haze" }, shadows = { "No shadows", "Flat lighting and calm water" },
		lights = { "No lamps", "Turns off map and skill lights" }, particles = { "No particles", "Fire, smoke, trails and beams" },
		animations = { "Freeze others", "Stops other characters' animations" }, textures = { "No textures", "Plain smooth materials" },
		decor = { "No decorations", "Hides non-solid scenery" }, guis = { "No map labels", "Hides signs and floating text" },
		quality = { "Lowest quality", "Asks Roblox for minimum detail" }, accessories = { "No accessories", "Hides others' accessories" },
		players = { "Hide players", "Makes other characters invisible" },
		ring = { "Show crosshair", "A screen marker only, it does not aim" }, shape = { "Shape", "Tap to change" },
		tint = { "Color", "Tap to change" }, ringSize = { "Crosshair size" }, thick = { "Line thickness" },
		spin = { "Spin", "Rotates the Cyber shape" }, hud = { "FPS and ping panel", "Shows your own numbers" },
		pvpFast = { "Fast mode for PvP", "Highest speed mode, stays on" },
		speed = { "Custom speed", "Some games reset or block this" }, speedValue = { "Speed" },
		jump = { "Custom jump", "Some games reset or block this" }, jumpValue = { "Jump power" },
		noclip = { "No-clip", "Walk through walls" }, bright = { "Brightness" }, glow = { "Light radius around you" },
		theme = { "Theme", "Tap to change colors" }, language = { "Language", "English or Vietnamese" },
		size = { "Menu size" }, key = { "Hide key", "Hides or shows the menu" }, icon = { "Icon", "Paste an asset id" },
		report = { "Bug report", "Copies errors and executor info" }, reset = { "Reset settings", "Locked modes stay on" },
	},
	vn = {
		title = "Tăng FPS", on = "BẬT", offword = "TẮT", langName = "Tiếng Việt",
		tabs = { "Tăng tốc", "Hiệu ứng", "Công tắc", "PvP", "Nhân vật", "Máy chủ", "Cài đặt" },
		help = { "Chọn một mức tăng tốc", "Ẩn hiệu ứng chiêu không muốn", "Tắt riêng từng thứ",
			"Tâm ngắm và chỉ số của bạn", "Di chuyển và ánh sáng", "Vào lại, đổi hoặc nhập id", "Giao diện, ngôn ngữ, trợ giúp" },
		modes = { [0] = "Tắt", "Nhẹ", "Vừa", "Nhanh" },
		info = { [0] = "Đồ họa gốc", "Trắng đen, xóa trời, tắt hiệu ứng màn hình",
			"Thêm: tắt hạt, bóng, hoạt ảnh người khác", "Chế độ nhanh: bản đồ tối giản" },
		customMix = "Tự chọn", ready = "Sẵn sàng", working = "Đang xử lý...", done = "Xong",
		deleted = "Đã xóa: ", unsupported = "Không hỗ trợ ở đây", locked = "Đã khóa đến khi đóng hoặc vào lại",
		loading = "Đang tải", sure = "Đóng và gỡ script?", yes = "Có", no = "Không",
		run = "Áp dụng", scanBtn = "Quét", confirm = "Bấm lại", deleteBtn = "Xóa", hideAllBtn = "Ẩn hết",
		showAllBtn = "Hiện hết", hideBtn = "Ẩn", hiddenBtn = "Đã ẩn", selectAllBtn = "Chọn tất cả",
		press = "Nhấn phím", copy = "Sao chép", copied = "Đã chép", resetBtn = "Đặt lại", iconHint = "ID hoặc link",
		attackRange = { "Tầm đánh" }, autoAttack = { "Tự động tấn công thực thể", "Kích hoạt Tool đang cầm khi mục tiêu hợp lệ ở trong vùng vàng" },
		autoAim = { "Tự động ngắm", "Điều hướng camera mượt về mục tiêu đã chọn" }, autoLock = { "Khóa mục tiêu", "Khóa camera vào người chơi gần nhất" },
		walkWater = { "Đi trên mặt nước", "Tạo sàn cục bộ tạm thời dưới nhân vật" }, removeLava = { "Xóa dung nham", "Ẩn và vô hiệu hóa các phần được nhận diện là dung nham" },
		teleportSpeed = { "Tốc độ tween dịch chuyển" }, secTeleport = "Di chuyển dịch chuyển",
		secThis = "Máy chủ này", reload = { "Tự chạy lại khi đổi máy chủ", "Cần FPSBoost.lua trong thư mục workspace" },
		noFile = "Lưu script tên FPSBoost.lua vào thư mục workspace", tween = { "Tốc độ hiệu ứng menu" }, secList = "Người chơi ở đây", follow = { "Theo chuột", "Tắt thì nằm giữa màn hình" },
		gameName = { "Trò chơi" }, restricted = "Roblox chặn dịch chuyển (773): nơi này bị hạn chế", secJoin = "Vào bằng id", secHop = "Đổi máy chủ", joinBtn = "Vào", goBtn = "Đi",
		idHint = "Dán JobId vào đây", searching = "Đang tìm...", joining = "Đang vào...", badId = "JobId không hợp lệ",
		noServer = "Không tìm thấy máy chủ phù hợp", limited = "Roblox giới hạn, đợi một phút",
		failed = "Không lấy được danh sách", tpFailed = "Vào thất bại: ", noId = "Studio không có id",
		jobid = { "JobId" }, joinId = { "Vào id này", "Chỉ cùng game" },
		rejoin = { "Vào lại", "Quay lại máy chủ này" }, random = { "Máy chủ ngẫu nhiên", "Máy chủ còn chỗ" },
		lowest = { "Máy chủ vắng nhất", "Ít người nhất tìm được" }, under = { "Máy chủ ít người", "Ít hơn giới hạn của bạn" },
		limit = { "Giới hạn người (ít hơn)" },
		secMode = "Mức tăng tốc", secPerf = "Hiệu năng", secTools = "Công cụ hiệu ứng", secFound = "Hiệu ứng tìm thấy",
		secQuick = "Chọn nhanh", secLight = "Bầu trời và ánh sáng", secFx = "Hiệu ứng và chuyển động",
		secWorld = "Chi tiết bản đồ", secPlayers = "Người chơi khác", secCross = "Tâm ngắm", secInfo = "Khi thi đấu",
		secMove = "Di chuyển", secView = "Góc nhìn của bạn", secLook = "Giao diện", secHelp = "Trợ giúp",
		fpsNow = { "FPS hiện tại", "Cập nhật hai lần mỗi giây" }, cap = { "Giới hạn FPS" },
		auto = { "Tự tăng tốc", "Tăng mức khi FPS thấp lâu" },
		black = { "Màn hình đen (AFK)", "Ngừng vẽ 3D khi bạn vắng mặt" },
		rescan = { "Quét lại", "Dùng chiêu trước rồi quét" }, hideAll = { "Ẩn mọi hiệu ứng", "Ẩn tất cả trong danh sách" },
		showAll = { "Hiện hiệu ứng đã ẩn", "Đưa hiệu ứng trở lại" },
		delete = { "Xóa hiệu ứng", "Mất đến khi vào lại" }, none = { "Chưa có hiệu ứng", "Dùng chiêu rồi quét lại" },
		selectAll = { "Bật tất cả", "Giữ đến khi đóng" },
		gray = { "Trắng đen", "Bỏ màu của thế giới" }, sky = { "Trời trống", "Bỏ skybox" },
		screen = { "Hiệu ứng màn hình", "Tắt mờ, lóa và sương" }, shadows = { "Tắt bóng", "Ánh sáng phẳng, nước lặng" },
		lights = { "Tắt đèn", "Tắt đèn bản đồ và chiêu" }, particles = { "Tắt hạt", "Lửa, khói, vệt và tia" },
		animations = { "Đứng hình người khác", "Dừng hoạt ảnh của họ" }, textures = { "Tắt hoa văn", "Vật liệu trơn" },
		decor = { "Tắt trang trí", "Ẩn cảnh vật xuyên được" }, guis = { "Tắt chữ trong map", "Ẩn bảng và chữ nổi" },
		quality = { "Đồ họa thấp nhất", "Yêu cầu Roblox giảm chi tiết" }, accessories = { "Tắt phụ kiện", "Ẩn phụ kiện người khác" },
		players = { "Ẩn người chơi", "Làm nhân vật khác vô hình" },
		ring = { "Hiện tâm ngắm", "Chỉ là dấu trên màn hình, không tự ngắm" }, shape = { "Kiểu", "Bấm để đổi" },
		tint = { "Màu", "Bấm để đổi" }, ringSize = { "Cỡ tâm ngắm" }, thick = { "Độ dày nét" },
		spin = { "Xoay", "Xoay kiểu Cyber" }, hud = { "Bảng FPS và ping", "Chỉ số của chính bạn" },
		pvpFast = { "Chế độ nhanh cho PvP", "Mức cao nhất, giữ luôn" },
		speed = { "Tốc độ tùy chỉnh", "Một số game sẽ chặn" }, speedValue = { "Tốc độ" },
		jump = { "Lực nhảy tùy chỉnh", "Một số game sẽ chặn" }, jumpValue = { "Lực nhảy" },
		noclip = { "Xuyên tường", "Đi xuyên qua tường" }, bright = { "Độ sáng" }, glow = { "Bán kính đèn quanh bạn" },
		theme = { "Giao diện", "Bấm để đổi màu" }, language = { "Ngôn ngữ", "Tiếng Anh hoặc Việt" },
		size = { "Cỡ menu" }, key = { "Phím ẩn", "Ẩn hoặc hiện menu" }, icon = { "Biểu tượng", "Dán asset id" },
		report = { "Báo lỗi", "Chép lỗi và thông tin executor" }, reset = { "Đặt lại cài đặt", "Mức đã khóa vẫn giữ" },
	},
}

---------------------------------------------------------------- state
local parentGui
local ok, hui = pcall(function() return gethui() end)
if ok and typeof(hui) == "Instance" then parentGui = hui
else parentGui = __state.LocalPlayer:WaitForChild("PlayerGui") end
local VERSION = 23
-- Refuse only a copy of this version that finished loading. Older or half-loaded
-- copies are stopped and replaced, so they can never block a new run.
local existing = parentGui:FindFirstChild("CuteBoostUI")
if existing and existing:GetAttribute("Version") == VERSION then
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "AutoBoost", Text = "AutoBoost is already loaded", Duration = 5,
		})
	end)
	print("[AutoBoost] already loaded")
	return
end
for _, name in ipairs({ "CuteBoostUI", "CuteBoostRing" }) do
	local old = parentGui:FindFirstChild(name)
	if old then
		local stopOld = old:FindFirstChild("Stop")
		if stopOld then task.spawn(function() pcall(function() stopOld:Invoke() end) end) end
		old:Destroy()
	end
end

local themeName, lang, userScale, keyName = "Cyborg", "en", 1, "RightShift"
local ringOn, ringSize, iconId, auto = false, 200, __state.ICON_ID, false
local flags, hiddenNames, foundNames, foundCount = {}, {}, {}, 0
local saved, detached, skies = {}, {}, {}
local animators, frozen = {}, {}
local grayEffect, blankSky, originalQuality
local alive, black, generation = true, false, 0
local connections = {}

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local function setPreset(n)
	for _, f in ipairs(__state.FLAGS) do flags[f[1]] = n >= f[2] end
end
setPreset(0)

local function currentLevel()
	for n = 0, __state.MAXLEVEL do
		local same = true
		for _, f in ipairs(__state.FLAGS) do
			if flags[f[1]] ~= (n >= f[2]) then same = false end
		end
		if same then return n end
	end
	return nil
end

local function anyOn()
	return currentLevel() ~= 0 or next(hiddenNames) ~= nil
end

__state.CONFIG = "CuteBoost_v12.json"
local autoReload = true
local function saveConfig()
	if type(writefile) ~= "function" then return end
	pcall(function()
		local names = {}
		for name in pairs(hiddenNames) do table.insert(names, name) end
		writefile(__state.CONFIG, __state.HttpService:JSONEncode({
			theme = themeName, reload = autoReload, tween = __state.tweenSpeed, lang = lang, scale = userScale, key = keyName, auto = auto,
			hidden = names, ring = ringOn, ringSize = ringSize,
			icon = iconId > 0 and iconId or nil,
		}))
	end)
end
local function loadConfig()
	if type(readfile) ~= "function" then return end
	local ok2, data = pcall(function() return __state.HttpService:JSONDecode(readfile(__state.CONFIG)) end)
	if not ok2 or type(data) ~= "table" then return end
	local function number(v, low, high, fallback)
		if type(v) == "number" and v >= low and v <= high then return v end
		return fallback
	end
	if __state.THEMES[data.theme] then themeName = data.theme end
	if __state.TEXT[data.lang] then lang = data.lang end
	userScale = number(data.scale, 0.85, 1.3, 1)
	__state.tweenSpeed = number(data.tween, 100, 250, 100)
	autoReload = data.reload ~= false
	ringSize = number(data.ringSize, 40, 600, 200)
	iconId = math.floor(number(data.icon, 1, 1e18, __state.ICON_ID))
	ringOn, auto = data.ring == true, data.auto == true
	if type(data.key) == "string" and pcall(function() return Enum.KeyCode[data.key] end) then
		keyName = data.key
	end
	if type(data.hidden) == "table" then
		for _, name in ipairs(data.hidden) do
			if type(name) == "string" then hiddenNames[name] = true end
		end
	end
end
loadConfig()

---------------------------------------------------------------- engine
local function isEffect(obj)
	return obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
		or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")
end

local function ownerOf(obj)
	local inAccessory, node = false, obj
	while node and node ~= workspace do
		if node:IsA("Accessory") then inAccessory = true end
		if node:IsA("Model") then
			local player = __state.Players:GetPlayerFromCharacter(node)
			if player then return player, inAccessory end
		end
		node = node.Parent
	end
	return nil, inAccessory
end

-- The name an effect is listed under: its holder, or itself when it sits on a character.
local function effectKey(obj)
	if obj:IsA("Explosion") then return "Explosion" end
	local node = obj.Parent
	while node and node:IsA("Attachment") do node = node.Parent end
	if not node or node == workspace or ownerOf(obj) then return obj.Name end
	return node.Name
end

local function noteEffect(obj)
	if foundCount >= 150 or not (isEffect(obj) or obj:IsA("Explosion")) then return false end
	local name = effectKey(obj)
	if foundNames[name] then return false end
	foundNames[name], foundCount = true, foundCount + 1
	return true
end

__state.CLASSES = { "BasePart", "Decal", "Light", "SpecialMesh", "PostEffect", "Clouds", "Atmosphere",
	"Highlight", "Explosion", "Sky", "Animator", "SurfaceAppearance", "SurfaceGui", "BillboardGui" }
local relevantClass = {}
local function relevant(obj)
	local result = relevantClass[obj.ClassName]
	if result == nil then
		result = isEffect(obj)
		for _, class in ipairs(__state.CLASSES) do result = result or obj:IsA(class) end
		relevantClass[obj.ClassName] = result
	end
	return result
end

local function desired(obj)
	local want = {}
	if obj == grayEffect then return want end
	if flags.screen then
		if obj:IsA("PostEffect") or obj:IsA("Clouds") then want.Enabled = false end
		if obj:IsA("Atmosphere") then want.Density = 0 end
	end
	local owner, inAccessory, looked
	local function lookup()
		if not looked then
			looked = true
			owner, inAccessory = ownerOf(obj)
		end
		return owner
	end
	local effect = isEffect(obj)
	if effect or obj:IsA("Explosion") then
		if flags.particles or (next(hiddenNames) and hiddenNames[effectKey(obj)]) then
			if effect then want.Enabled = false else want.Visible = false end
		end
	end
	if flags.particles and obj:IsA("Highlight") then want.Enabled = false end
	if flags.lights and obj:IsA("Light") then want.Enabled = false end
	if flags.guis and (obj:IsA("SurfaceGui") or obj:IsA("BillboardGui")) then want.Enabled = false end
	if flags.textures then
		if obj:IsA("Decal") then want.Transparency = 1 end
		if obj:IsA("MeshPart") and not lookup() then want.TextureID = "" end
		if obj:IsA("SpecialMesh") and not lookup() then want.TextureId = "" end
	end
	if obj:IsA("BasePart") and not obj:IsA("Terrain") then
		if flags.shadows then want.CastShadow = false end
		if flags.textures then
			want.Material = Enum.Material.SmoothPlastic
			want.Reflectance = 0
		end
	end
	local hides = flags.players or flags.accessories or flags.decor or next(hiddenNames)
	if hides and (obj:IsA("BasePart") or obj:IsA("Decal")) then
		if lookup() then
			if owner ~= __state.LocalPlayer and (flags.players or (flags.accessories and inAccessory)) then
				want.Transparency = 1
			end
		elseif obj:IsA("BasePart") and not obj:IsA("Terrain") and not obj.CanCollide then
			-- Non-solid scenery: grass, props and many skill meshes.
			local holder = obj.Parent
			if flags.decor or hiddenNames[obj.Name] or (holder and hiddenNames[holder.Name]) then
				want.Transparency = 1
			end
		end
	end
	return want
end

-- Skies and surface textures are moved out rather than edited.
local function detach(obj, store)
	local parent = obj.Parent
	if parent and pcall(function() obj.Parent = nil end) then store[obj] = parent end
end
local function reattach(store)
	for obj, parent in pairs(store) do
		pcall(function() obj.Parent = parent end)
		store[obj] = nil
	end
end

local function freeze(animator)
	local mine = __state.LocalPlayer.Character
	if mine and animator:IsDescendantOf(mine) then return end -- own tracks keep tools working
	pcall(function()
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			if track.Speed ~= 0 then
				frozen[track] = track.Speed
				track:AdjustSpeed(0)
			end
		end
	end)
end

local function update(obj)
	if not relevant(obj) then return end
	if obj:IsA("Sky") then
		if flags.sky and obj ~= blankSky then detach(obj, skies) end
		return
	end
	if obj:IsA("SurfaceAppearance") then
		if flags.textures and not ownerOf(obj) then detach(obj, detached) end
		return
	end
	if obj:IsA("Animator") then
		animators[obj] = true
		if flags.animations then freeze(obj) end
		return
	end
	if obj:IsA("MeshPart") then
		pcall(function() setHidden(obj, "RenderFidelity", Enum.RenderFidelity.Performance, flags.quality) end)
	end
	local want = desired(obj)
	local original = saved[obj]
	if original then
		for prop, value in pairs(original) do
			if want[prop] == nil then
				pcall(function() obj[prop] = value end)
				original[prop] = nil
			end
		end
	end
	for prop, value in pairs(want) do
		pcall(function()
			local current = obj[prop]
			if current ~= value then
				original = original or {}
				if original[prop] == nil then original[prop] = current end
				obj[prop] = value
			end
		end)
	end
	saved[obj] = (original and next(original)) and original or nil
end

local hiddenOriginal = {} -- [instance] = { property = value }
-- Only works where the executor offers hidden-property access; otherwise does nothing.
local function setHidden(obj, prop, value, on)
	if not obj or type(sethiddenproperty) ~= "function" or type(gethiddenproperty) ~= "function" then return end
	pcall(function()
		local original = hiddenOriginal[obj] or {}
		if on then
			if original[prop] == nil then original[prop] = (gethiddenproperty(obj, prop)) end
			sethiddenproperty(obj, prop, value)
		elseif original[prop] ~= nil then
			sethiddenproperty(obj, prop, original[prop])
			original[prop] = nil
		end
		hiddenOriginal[obj] = next(original) and original or nil
	end)
end

local function updateGlobals()
	setHidden(__state.Terrain, "Decoration", false, flags.textures)
	pcall(function() setHidden(__state.Lighting, "Technology", Enum.Technology.Compatibility, flags.quality) end)
	local function set(obj, prop, value)
		if not obj then return end
		pcall(function()
			local original = saved[obj] or {}
			if flags.shadows then
				if original[prop] == nil then original[prop] = obj[prop] end
				obj[prop] = value
			elseif original[prop] ~= nil then
				obj[prop] = original[prop]
				original[prop] = nil
			end
			saved[obj] = next(original) and original or nil
		end)
	end
	set(__state.Lighting, "GlobalShadows", false)
	set(__state.Lighting, "EnvironmentDiffuseScale", 0)
	set(__state.Lighting, "EnvironmentSpecularScale", 0)
	set(__state.Terrain, "WaterWaveSize", 0)
	set(__state.Terrain, "WaterWaveSpeed", 0)
	set(__state.Terrain, "WaterReflectance", 0)
	set(__state.Terrain, "WaterTransparency", 1)
	if not flags.textures then reattach(detached) end
	if not flags.animations then
		for track, speed in pairs(frozen) do
			pcall(function() track:AdjustSpeed(speed) end)
			frozen[track] = nil
		end
	end
	pcall(function()
		if flags.gray and not grayEffect then
			grayEffect = Instance.new("ColorCorrectionEffect")
			grayEffect.Saturation = -1
			grayEffect.Parent = __state.Lighting
		elseif not flags.gray and grayEffect then
			grayEffect:Destroy()
			grayEffect = nil
		end
	end)
	pcall(function()
		if flags.sky and not blankSky then
			blankSky = Instance.new("Sky")
			for _, face in ipairs({ "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }) do
				blankSky["Skybox" .. face] = ""
			end
			blankSky.CelestialBodiesShown = false
			blankSky.StarCount = 0
			blankSky.Parent = __state.Lighting
		elseif not flags.sky then
			if blankSky then
				blankSky:Destroy()
				blankSky = nil
			end
			reattach(skies)
		end
	end)
	pcall(function()
		local rendering = settings().Rendering
		if flags.quality then
			originalQuality = originalQuality or rendering.QualityLevel
			rendering.QualityLevel = Enum.QualityLevel.Level01
		elseif originalQuality then
			rendering.QualityLevel = originalQuality
			originalQuality = nil
		end
	end)
end

local function allObjects()
	local list = workspace:GetDescendants()
	for _, obj in ipairs(__state.Lighting:GetDescendants()) do table.insert(list, obj) end
	return list
end

local function sweep(visit, onDone)
	generation = generation + 1
	local mine = generation
	task.spawn(function()
		updateGlobals()
		local started = os.clock()
		for i, obj in ipairs(allObjects()) do
			if mine ~= generation then return end
			if obj ~= __state.Terrain then visit(obj) end
			if i % 64 == 0 and os.clock() - started > __state.BUDGET then
				task.wait()
				started = os.clock()
			end
		end
		if mine == generation and onDone then onDone() end
	end)
end

local listDirty = true
local queue, head, tail = {}, 1, 0
local watching = false -- true while the Effects tab is open
local function onAdded(obj)
	if (watching or anyOn()) and relevant(obj) then
		tail = tail + 1
		queue[tail] = obj
	end
end
connect(workspace.DescendantAdded, onAdded)
connect(__state.Lighting.DescendantAdded, onAdded)

local sinceFreeze = 0
connect(__state.RunService.Heartbeat, function(dt)
	local started = os.clock()
	while head <= tail and os.clock() - started <= __state.BUDGET do
		local obj = queue[head]
		queue[head] = nil
		head = head + 1
		if obj.Parent then
			if noteEffect(obj) then listDirty = true end
			if anyOn() then update(obj) end
		end
	end
	if head > tail then head, tail = 1, 0 end
	sinceFreeze = sinceFreeze + dt
	if flags.animations and sinceFreeze >= 0.5 then
		sinceFreeze = 0
		for animator in pairs(animators) do
			if animator.Parent then freeze(animator) else animators[animator] = nil end
		end
	end
end)

---------------------------------------------------------------- UI kit
local function screen(name, order)
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.ResetOnSpawn = false
	g.DisplayOrder = order
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	return g
end
local gui, ringGui = screen("CuteBoostUI", 100), screen("CuteBoostRing", 90)
ringGui.IgnoreGuiInset = true
pcall(function() ringGui.ScreenInsets = Enum.ScreenInsets.None end) -- true screen center on notched phones

local painters = {} -- every closure that applies theme, language and state
local function painter(fn) table.insert(painters, fn) end
local function colors() return __state.THEMES[themeName] end
local function muted() return colors().text:Lerp(colors().card, 0.38) end
local function T(key) return __state.TEXT[lang][key] end

local function make(class, parent, props)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end
local function corner(obj, radius)
	return make("UICorner", obj, { CornerRadius = UDim.new(0, radius or 10) })
end
local function round(obj)
	obj:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
end
local function outline(obj)
	local stroke = make("UIStroke", obj, { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	painter(function() stroke.Color, stroke.Transparency = colors().border, 0.55 end)
	return stroke
end
local function box(class, parent, x, y, w, h, radius)
	local obj = make(class, parent, {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BorderSizePixel = 0 })
	corner(obj, radius)
	return obj
end
local function label(parent, x, y, w, h, size, bold, dim)
	local obj = box("TextLabel", parent, x, y, w, h)
	obj.BackgroundTransparency = 1
	obj.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
	obj.TextSize, obj.TextWrapped, obj.Text = size or 13, true, ""
	obj.TextXAlignment = Enum.TextXAlignment.Left
	painter(function() obj.TextColor3 = dim and muted() or colors().text end)
	return obj
end
local function button(parent, x, y, w, h, radius)
	local obj = box("TextButton", parent, x, y, w, h, radius)
	obj.Font, obj.TextSize, obj.TextWrapped = Enum.Font.GothamMedium, 13, true
	obj.Text, obj.AutoButtonColor = "", true
	local press = make("UIScale", obj, {})
	connect(obj.Activated, function()
		press.Scale = 0.95
		TweenService:Create(press, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)
	return obj
end
local function paint(obj, on)
	local c = colors()
	obj.BackgroundColor3 = on and c.active or c.button
	obj.TextColor3 = on and c.activeText or c.text
end

---------------------------------------------------------------- icon
local icons, iconRun, iconLog = {}, 0, {}
local function makeIcon(parent, x, y, size)
	local image = box("ImageLabel", parent, x, y, size, size)
	image.BackgroundTransparency = 1
	round(image)
	local fallback = label(image, 0, 0, size, size)
	fallback.Text, fallback.TextScaled = "◆", true
	fallback.TextXAlignment = Enum.TextXAlignment.Center
	table.insert(icons, { image, fallback })
	return image
end
local function showIcon(image)
	for _, pair in ipairs(icons) do
		pair[1].Image = image
		pair[2].Visible = image == ""
	end
end
local probe = make("ImageLabel", gui, {
	Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, ImageTransparency = 0.99 })
local function setIcons()
	iconRun = iconRun + 1
	local run, id = iconRun, iconId
	showIcon("")
	iconLog = {}
	if id <= 0 then return end
	local sources = {
		function()
			assert(isfile("CuteBoost_icon.png"), "no local file")
			return getcustomasset("CuteBoost_icon.png")
		end,
		function()
			local root = game:GetObjects(string.format("rbxassetid://%.0f", id))[1]
			if root:IsA("Decal") then return root.Texture end
			return root:FindFirstChildWhichIsA("Decal", true).Texture
		end,
		function() return string.format("rbxthumb://type=Asset&id=%.0f&w=150&h=150", id) end,
	}
	task.spawn(function()
		for i, source in ipairs(sources) do
			local ok2, image = pcall(source)
			if ok2 then
				probe.Image = image
				for _ = 1, 25 do
					task.wait(0.2)
					if run ~= iconRun or not alive then return end
					if probe.IsLoaded then
						showIcon(image)
						return
					end
				end
			end
			table.insert(iconLog, "source " .. i .. ": " .. (ok2 and "did not load" or tostring(image)))
		end
	end)
end

---------------------------------------------------------------- window frame
local window = box("Frame", gui, 80, 20, __state.WIDTH, __state.HEIGHT, 16)
window.Active, window.Visible = true, false
outline(window)
painter(function() window.BackgroundColor3 = colors().bg end)
local scaler = make("UIScale", window, {})

local side = box("Frame", window, 10, 10, 150, __state.HEIGHT - 20, 12)
outline(side)
painter(function() side.BackgroundColor3 = colors().card end)
makeIcon(side, 10, 12, 34)
local brand = label(side, 50, 12, 94, 34, 14, true)
brand.Active = true
painter(function() brand.Text = T("title") end)
local version = label(side, 12, __state.HEIGHT - 46, 126, 18, 10, false, true)
version.Text = "v" .. VERSION

local heading = label(window, 176, 12, 380, 22, 18, true)
local subtitle = label(window, 176, 34, 380, 18, 11, false, true)
heading.Active = true
local minimize = button(window, __state.WIDTH - 76, 16, 30, 30, 9)
local close = button(window, __state.WIDTH - 40, 16, 30, 30, 9)
minimize.Text, close.Text = "–", "✕"
painter(function() paint(minimize) paint(close) end)

__state.PAGE_IDS = { "boost", "effects", "switches", "pvp", "player", "server", "settings" }
-- Icons are built from frames on a 20x20 grid: no emoji, no image assets.
-- Each piece is { x, y, width, height, rotation, rounded, hollow } with x and y at its centre.
__state.SHAPE_ICONS = {
	boost = { { 11, 6, 4, 11, 30 }, { 10, 10, 9, 3, 0 }, { 9, 14, 4, 11, 30 } },
	effects = { { 9, 11, 3, 16, 0, true }, { 9, 11, 16, 3, 0, true }, { 9, 11, 6, 6, 45 }, { 16, 4, 4, 4, 45 } },
	switches = { { 10, 5, 18, 8, 0, true, true }, { 14, 5, 4, 4, 0, true },
		{ 10, 15, 18, 8, 0, true, true }, { 6, 15, 4, 4, 0, true } },
	pvp = { { 10, 10, 13, 13, 0, true, true }, { 10, 2, 2, 5 }, { 10, 18, 2, 5 }, { 2, 10, 5, 2 },
		{ 18, 10, 5, 2 }, { 10, 10, 3, 3, 0, true } },
	player = { { 10, 5, 8, 8, 0, true }, { 10, 15, 16, 8, 0, true } },
	server = { { 10, 4, 18, 6, 0, false, true }, { 10, 10, 18, 6, 0, false, true },
		{ 10, 16, 18, 6, 0, false, true }, { 5, 4, 2, 2 }, { 5, 10, 2, 2 }, { 5, 16, 2, 2 } },
	settings = { { 10, 4, 18, 2 }, { 10, 10, 18, 2 }, { 10, 16, 18, 2 }, { 13, 4, 5, 5, 0, true },
		{ 6, 10, 5, 5, 0, true }, { 12, 16, 5, 5, 0, true } },
}
local navs, pages = {}, {}
local page = 1
for i, id in ipairs(__state.PAGE_IDS) do
	local nav = button(side, 8, 62 + (i - 1) * 44, 134, 38)
	local mark = box("Frame", nav, 4, 9, 4, 20)
	round(mark)
	local glyph = box("Frame", nav, 14, 9, 20, 20, 0)
	glyph.BackgroundTransparency = 1
	local fills, strokes = {}, {}
	for _, p in ipairs(__state.SHAPE_ICONS[id]) do
		local piece = make("Frame", glyph, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(p[1], p[2]),
			Size = UDim2.fromOffset(p[3], p[4]), Rotation = p[5] or 0, BorderSizePixel = 0,
		})
		corner(piece, 1)
		if p[6] then round(piece) end
		if p[7] then
			piece.BackgroundTransparency = 1
			table.insert(strokes, make("UIStroke", piece, { Thickness = 1.6 }))
		else
			table.insert(fills, piece)
		end
	end
	local name = label(nav, 42, 0, 88, 38, 13)
	painter(function()
		local c, on = colors(), i == page
		nav.BackgroundColor3 = on and c.button or c.card
		mark.BackgroundColor3, mark.Visible = c.active, on
		name.Text, name.TextColor3 = T("tabs")[i], on and c.text or muted()
		local tone = on and c.active or muted()
		for _, piece in ipairs(fills) do piece.BackgroundColor3 = tone end
		for _, stroke in ipairs(strokes) do stroke.Color = tone end
	end)
	local frame = make("ScrollingFrame", window, {
		Position = UDim2.fromOffset(172, 60), Size = UDim2.fromOffset(478, __state.HEIGHT - 70),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
		CanvasSize = UDim2.fromOffset(0, 0), Visible = false,
	})
	navs[i], pages[id] = nav, { frame = frame, y = 0, glyph = glyph }
end

---------------------------------------------------------------- components
local ROW = 466
local function section(p, key)
	local caption = label(p.frame, 6, p.y, ROW - 12, 18, 11, true, true)
	painter(function() caption.Text = string.upper(T(key)) end)
	if string.upper(T(key)) ~= T(key) and lang == "vn" then
		painter(function() caption.Text = T(key) end)
	end
	local card = box("Frame", p.frame, 1, p.y + 22, ROW, 0, 12)
	outline(card)
	painter(function() card.BackgroundColor3 = colors().card end)
	return { page = p, card = card, top = p.y + 22, h = 0 }
end
local function grow(sec, height)
	sec.h = sec.h + height
	sec.card.Size = UDim2.fromOffset(ROW, sec.h)
	sec.page.y = sec.top + sec.h + 14
	sec.page.frame.CanvasSize = UDim2.fromOffset(0, sec.page.y)
end
local function row(sec, height)
	local holder = box("Frame", sec.card, 0, sec.h, ROW, height)
	holder.BackgroundTransparency = 1
	if sec.h > 0 then
		local line = box("Frame", holder, 14, 0, ROW - 28, 1, 0)
		painter(function() line.BackgroundColor3 = colors().border line.BackgroundTransparency = 0.5 end)
	end
	grow(sec, height)
	return holder
end
-- A row with a name and a one-line explanation on the left.
local function titled(sec, key, room)
	local holder = row(sec, 52)
	local name = label(holder, 14, 8, ROW - room - 24, 18, 13, true)
	local about = label(holder, 14, 27, ROW - room - 24, 18, 11, false, true)
	painter(function()
		local item = T(key)
		name.Text, about.Text = item[1], item[2] or ""
	end)
	return holder
end
local function switch(sec, key, get, onClick)
	local holder = titled(sec, key, 70)
	local track = button(holder, ROW - 60, 14, 46, 24, 12)
	local knob = box("Frame", track, 3, 3, 18, 18)
	round(knob)
	painter(function()
		local c, on = colors(), get()
		track.BackgroundColor3 = on and c.active or c.button
		knob.Position = UDim2.fromOffset(on and 25 or 3, 3)
		knob.BackgroundColor3 = on and c.activeText or muted()
	end)
	connect(track.Activated, onClick)
	return track
end
local function action(sec, key, text, onClick)
	local holder = titled(sec, key, 150)
	local control = button(holder, ROW - 146, 10, 132, 32, 9)
	painter(function()
		control.Text = text()
		paint(control)
	end)
	connect(control.Activated, onClick)
	return control
end
local activeSlider
local function slider(sec, key, low, high, stepSize, get, set, format)
	local holder = row(sec, 56)
	local name = label(holder, 14, 8, 300, 18, 13, true)
	local value = label(holder, ROW - 114, 8, 100, 18, 13, true)
	value.TextXAlignment = Enum.TextXAlignment.Right
	local track = button(holder, 16, 36, ROW - 32, 8, 4)
	local fill = box("Frame", track, 0, 0, 0, 8, 4)
	local knob = box("Frame", track, 0, 0, 16, 16)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	round(knob)
	local self = {}
	local function draw()
		local part = math.clamp((get() - low) / (high - low), 0, 1)
		fill.Size = UDim2.fromScale(part, 1)
		knob.Position = UDim2.fromScale(part, 0.5)
		name.Text = T(key)[1]
		value.Text = format and format(get()) or tostring(get())
	end
	painter(function()
		local c = colors()
		track.BackgroundColor3 = c.button
		fill.BackgroundColor3, knob.BackgroundColor3 = c.active, c.active
		draw()
	end)
	function self.drag(screenX)
		local part = math.clamp((screenX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		set(math.floor((low + (high - low) * part) / stepSize + 0.5) * stepSize)
		draw()
	end
	connect(track.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			activeSlider = self
			self.drag(input.Position.X)
		end
	end)
end

---------------------------------------------------------------- state and actions
local misc = { noclip = false, speed = false, jump = false, speedValue = 32, jumpValue = 80 }
local statusKind, statusValue = "ready", ""
local confirming, deleting, capturing, cap = false, false, false, 0
local originalCap, effectRows = nil, {}
local bright, glowRange = 0, 0
local originalExposure, glow
local shape, tint, thick, spin, hudOn = 1, 1, 2, true, false
local follow = false
__state.SHAPES = { "Cyber", "Circle", "Cross", "Dot" }
__state.TINTS = {
	{ "Yellow", __state.YELLOW }, { "Cyan", Color3.fromRGB(0, 229, 255) },
	{ "Red", Color3.fromRGB(255, 60, 80) }, { "Green", Color3.fromRGB(70, 255, 130) },
}

local function refresh()
	for _, fn in ipairs(painters) do fn() end
end
local function setStatus(kind, value)
	statusKind, statusValue = kind, value or ""
	refresh()
end
local function applyFlags()
	setStatus("working")
	saveConfig()
	sweep(update, function() setStatus("done") end)
end
local function applyScale()
	local camera = workspace.CurrentCamera
	local fit = 1
	if camera and camera.ViewportSize.Y > 100 then
		fit = math.min(1, (camera.ViewportSize.Y - 30) / __state.HEIGHT, (camera.ViewportSize.X - 90) / __state.WIDTH)
	end
	scaler.Scale = fit * userScale
end
local function changed()
	applyScale()
	saveConfig()
	refresh()
end
local function raise(n)
	auto = false
	local any = false
	for _, f in ipairs(__state.FLAGS) do
		if n >= f[2] and not flags[f[1]] then flags[f[1]], any = true, true end
	end
	if any then applyFlags() else setStatus("locked") end
end
local function onOff(value) return value and T("on") or T("offword") end

local function applyBright()
	if bright ~= 0 then
		originalExposure = originalExposure or __state.Lighting.ExposureCompensation
		__state.Lighting.ExposureCompensation = originalExposure + bright
	elseif originalExposure then
		__state.Lighting.ExposureCompensation = originalExposure
		originalExposure = nil
	end
end
local function applyGlow()
	local character = __state.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if glowRange <= 0 or not root then
		if glow then glow:Destroy() glow = nil end
		return
	end
	if not glow or glow.Parent ~= root then
		if glow then glow:Destroy() end
		glow = make("PointLight", root, { Name = "CuteBoostGlow", Brightness = 2 })
	end
	glow.Range = glowRange
end
connect(__state.LocalPlayer.CharacterAdded, function()
	task.delay(1, function() if alive then applyGlow() end end)
end)

-- crosshair and own FPS/ping panel
local ring = make("Frame", ringGui, {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1, Visible = false,
})
corner(ring)
round(ring)
local ringStroke = make("UIStroke", ring, { Color = __state.YELLOW, Thickness = 2 })
local function bar(x, y)
	return make("Frame", ring, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), BorderSizePixel = 0 })
end
local ticks = { bar(0.5, 0), bar(0.5, 1), bar(0, 0.5), bar(1, 0.5) }
local dot = bar(0.5, 0.5)
corner(dot)
round(dot)
local hud = box("TextLabel", ringGui, 0, 70, 178, 30)
hud.Position, hud.Visible, hud.Text = UDim2.new(1, -190, 0, 70), false, ""
hud.Font, hud.TextSize = Enum.Font.Code, 14
hud.BackgroundColor3, hud.TextColor3 = Color3.fromRGB(6, 10, 16), Color3.fromRGB(0, 229, 255)
local function drawRing()
	local name, color = __state.SHAPES[shape], __state.TINTS[tint][2]
	ring.Visible, ring.Size = ringOn, UDim2.fromOffset(ringSize, ringSize)
	ringStroke.Color, ringStroke.Thickness = color, thick
	ringStroke.Enabled = name == "Cyber" or name == "Circle"
	for i, tick in ipairs(ticks) do
		tick.Visible = name == "Cyber" or name == "Cross"
		local length = math.max(8, ringSize * (name == "Cross" and 0.35 or 0.12))
		tick.Size = i <= 2 and UDim2.fromOffset(thick + 1, length) or UDim2.fromOffset(length, thick + 1)
		tick.BackgroundColor3 = color
	end
	dot.Visible = name == "Cyber" or name == "Dot"
	dot.Size = UDim2.fromOffset(thick * 2 + 2, thick * 2 + 2)
	dot.BackgroundColor3 = color
	if not (spin and name == "Cyber") then ring.Rotation = 0 end
	hud.Visible = hudOn
end
painter(drawRing)
connect(__state.RunService.RenderStepped, function(dt)
	if ringOn and follow then
		local mouse = __state.UserInputService:GetMouseLocation()
		ring.Position = UDim2.fromOffset(mouse.X, mouse.Y)
	end
	if ringOn and spin and shape == 1 then ring.Rotation = (ring.Rotation + dt * 60) % 360 end
end)

---------------------------------------------------------------- Boost page
local boost = pages.boost
local modeSection = section(boost, "secMode")
do
	local holder = row(modeSection, 108)
	for n = 0, __state.MAXLEVEL do
		local tile = button(holder, 12 + n * 112, 12, 106, 52, 10)
		tile.Font, tile.TextSize = Enum.Font.GothamBold, 15
		painter(function()
			tile.Text = T("modes")[n]
			paint(tile, currentLevel() == n)
		end)
		connect(tile.Activated, function() raise(n) end)
	end
	local about = label(holder, 14, 72, ROW - 28, 28, 11, false, true)
	painter(function()
		local level = currentLevel()
		about.Text = (level and T("info")[level] or T("customMix")) .. "\n" .. T(statusKind) .. statusValue
	end)
end
local perf = section(boost, "secPerf")
local fpsValue
do
	local holder = titled(perf, "fpsNow", 140)
	fpsValue = label(holder, ROW - 114, 10, 100, 32, 22, true)
	fpsValue.TextXAlignment, fpsValue.Text = Enum.TextXAlignment.Right, "--"
end
local function setCap(value)
	if type(setfpscap) ~= "function" then
		statusKind, statusValue = "unsupported", ""
		return
	end
	if originalCap == nil then
		local ok2, current = pcall(function() return getfpscap() end)
		originalCap = ok2 and current or 60
	end
	cap = value
	pcall(setfpscap, cap == 0 and originalCap or cap)
end
slider(perf, "cap", 0, 240, 15, function() return cap end, setCap,
	function(v) return v == 0 and T("offword") or tostring(v) end)
local lowSamples = 0
switch(perf, "auto", function() return auto end, function()
	auto, lowSamples = not auto, 0
	changed()
end)
switch(perf, "black", function() return black end, function()
	if pcall(function() __state.RunService:Set3dRenderingEnabled(black) end) then
		black = not black
		refresh()
	else
		setStatus("unsupported")
	end
end)

---------------------------------------------------------------- Effects page
local effects = pages.effects
local tools = section(effects, "secTools")
local listSection, rebuildList
action(tools, "rescan", function() return T("scanBtn") end, function()
	foundNames, foundCount = {}, 0
	for _, obj in ipairs(workspace:GetDescendants()) do noteEffect(obj) end
	rebuildList()
end)
action(tools, "hideAll", function() return T("hideAllBtn") end, function()
	for name in pairs(foundNames) do hiddenNames[name] = true end
	applyFlags()
end)
action(tools, "showAll", function() return T("showAllBtn") end, function()
	hiddenNames = {}
	applyFlags()
end)
action(tools, "delete", function() return confirming and T("confirm") or T("deleteBtn") end, function()
	if deleting then return end
	if not confirming then
		confirming = true
		refresh()
		task.delay(3, function()
			if alive then
				confirming = false
				refresh()
			end
		end)
		return
	end
	confirming, deleting = false, true
	setStatus("working")
	local count = 0
	sweep(function(obj)
		local remove = isEffect(obj) or obj:IsA("Decal")
		if obj:IsA("Accessory") then
			local owner = ownerOf(obj)
			remove = owner ~= nil and owner ~= __state.LocalPlayer
		end
		if remove and pcall(function() obj:Destroy() end) then
			saved[obj] = nil
			count = count + 1
		end
	end, function()
		deleting = false
		setStatus("deleted", tostring(count))
	end)
end)
listSection = section(effects, "secFound")
local empty = titled(listSection, "none", 0)

rebuildList = function()
	listDirty = false
	for name in pairs(hiddenNames) do
		if not foundNames[name] then foundNames[name], foundCount = true, foundCount + 1 end
	end
	local names = {}
	for name in pairs(foundNames) do table.insert(names, name) end
	table.sort(names)
	for _, entry in pairs(effectRows) do entry.holder.Visible = false end
	for i, name in ipairs(names) do
		local entry = effectRows[name]
		if not entry then
			local holder = box("Frame", listSection.card, 0, 0, ROW, 40)
			holder.BackgroundTransparency = 1
			local text = label(holder, 14, 0, ROW - 130, 40, 13)
			text.Text, text.TextColor3 = name, colors().text
			local control = button(holder, ROW - 106, 6, 92, 28, 8)
			entry = { holder = holder, control = control }
			effectRows[name] = entry
			painter(function()
				control.Text = hiddenNames[name] and T("hiddenBtn") or T("hideBtn")
				paint(control, hiddenNames[name] == true)
			end)
			connect(control.Activated, function()
				hiddenNames[name] = not hiddenNames[name] or nil
				applyFlags()
			end)
		end
		entry.holder.Visible = true
		entry.holder.Position = UDim2.fromOffset(0, (i - 1) * 40)
	end
	empty.Visible = #names == 0
	listSection.h = 0
	grow(listSection, math.max(52, #names * 40))
	refresh()
end

---------------------------------------------------------------- Switches page
local function flagSwitch(sec, key)
	switch(sec, key, function() return flags[key] end, function()
		auto = false
		if flags[key] then
			setStatus("locked")
			return
		end
		flags[key] = true
		applyFlags()
	end)
end
local switches = pages.switches
local all = section(switches, "secQuick")
action(all, "selectAll", function() return T("selectAllBtn") end, function() raise(__state.MAXLEVEL) end)
for _, group in ipairs({
	{ "secLight", { "gray", "sky", "screen", "shadows", "lights" } },
	{ "secFx", { "particles", "animations" } },
	{ "secWorld", { "textures", "decor", "guis", "quality" } },
	{ "secPlayers", { "accessories", "players" } },
}) do
	local sec = section(switches, group[1])
	for _, key in ipairs(group[2]) do flagSwitch(sec, key) end
end

---------------------------------------------------------------- PvP page
local pvp = pages.pvp
local cross = section(pvp, "secCross")
switch(cross, "ring", function() return ringOn end, function()
	ringOn = not ringOn
	changed()
end)
switch(cross, "follow", function() return follow end, function()
	follow = not follow
	if not follow then ring.Position = UDim2.fromScale(0.5, 0.5) end
	refresh()
end)
action(cross, "shape", function() return __state.SHAPES[shape] end, function()
	shape = shape % #__state.SHAPES + 1
	refresh()
end)
action(cross, "tint", function() return __state.TINTS[tint][1] end, function()
	tint = tint % #__state.TINTS + 1
	refresh()
end)
slider(cross, "ringSize", 40, 600, 10, function() return ringSize end, function(v) ringSize = v drawRing() end)
slider(cross, "thick", 1, 8, 1, function() return thick end, function(v) thick = v drawRing() end)
switch(cross, "spin", function() return spin end, function()
	spin = not spin
	refresh()
end)
local info = section(pvp, "secInfo")
switch(info, "hud", function() return hudOn end, function()
	hudOn = not hudOn
	refresh()
end)
action(info, "pvpFast", function() return T("run") end, function() raise(__state.MAXLEVEL) end)

-- Local attack-range visualizer. This is a client-side indicator, not a server hitbox.
local attackRange, rangeDisc = 30, nil
local autoAttackEnabled = false
local rangeSection = section(pvp, "secInfo")
slider(rangeSection, "attackRange", 10, 100, 5,
	function() return attackRange end,
	function(v) attackRange = v end,
	function(v) return tostring(v) .. " studs" end)
switch(rangeSection, "autoAttack", function() return autoAttackEnabled end, function()
	autoAttackEnabled = not autoAttackEnabled
	refresh()
end)
do
	local rangeLabel = label(rangeSection.card, 14, rangeSection.h, ROW - 28, 22, 11, false, true)
	rangeLabel.Text = "Attack range indicator (visual only)"
	grow(rangeSection, 24)
	rangeDisc = Instance.new("Part")
	rangeDisc.Name = "CuteBoostAttackRange"
	rangeDisc.Shape = Enum.PartType.Cylinder
	rangeDisc.Anchored = true
	rangeDisc.CanCollide = false
	rangeDisc.CanTouch = false
	rangeDisc.CanQuery = false
	rangeDisc.Material = Enum.Material.Neon
	rangeDisc.Transparency = 0.88
	rangeDisc.Color = __state.YELLOW
	rangeDisc.Size = Vector3.new(0.12, attackRange * 2, attackRange * 2)
	rangeDisc.Parent = workspace
	connect(__state.RunService.RenderStepped, function()
		local character = __state.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			rangeDisc.Size = Vector3.new(0.12, attackRange * 2, attackRange * 2)
			rangeDisc.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
			rangeDisc.Transparency = 0.88
		else
			rangeDisc.Transparency = 1
		end
	end)
end

-- Entity scan: players and NPC models with living Humanoids inside the yellow range.
-- Uses the equipped Tool's normal activation; game/server weapon rules still apply.
local autoAimEnabled, autoLockEnabled = false, false
local aimLine = Instance.new("Part")
aimLine.Name = "CuteBoostAimGuide"
aimLine.Anchored, aimLine.CanCollide, aimLine.CanTouch, aimLine.CanQuery = true, false, false, false
aimLine.Material, aimLine.Color, aimLine.Transparency = Enum.Material.Neon, Color3.fromRGB(80, 220, 255), 0.12
aimLine.Size = Vector3.new(0.08, 0.08, 1)
aimLine.Parent = workspace
local currentAimTarget = nil

local function getLivingTarget(model)
	if not model or model == __state.LocalPlayer.Character then return nil end
	local hum = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
	if hum and hum.Health > 0 and root and root:IsA("BasePart") then return hum, root end
	return nil
end

local function findNearestTarget(playersOnly)
	local character = __state.LocalPlayer.Character
	local origin = character and character:FindFirstChild("HumanoidRootPart")
	if not origin then return nil end
	local bestModel, bestRoot, bestDistance = nil, nil, attackRange
	if playersOnly then
		for _, plr in ipairs(__state.Players:GetPlayers()) do
			if plr ~= __state.LocalPlayer then
				local hum, root = getLivingTarget(plr.Character)
				if hum and root then
					local distance = (root.Position - origin.Position).Magnitude
					if distance <= bestDistance then bestModel, bestRoot, bestDistance = plr.Character, root, distance end
				end
			end
		end
	else
		local seen = {}
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Model") and not seen[obj] then
				seen[obj] = true
				local hum, root = getLivingTarget(obj)
				if hum and root then
					local distance = (root.Position - origin.Position).Magnitude
					if distance <= bestDistance then bestModel, bestRoot, bestDistance = obj, root, distance end
				end
			end
		end
	end
	return bestModel, bestRoot
end

switch(rangeSection, "autoAim", function() return autoAimEnabled end, function()
	autoAimEnabled = not autoAimEnabled
	if not autoAimEnabled then currentAimTarget = nil end
	refresh()
end)
switch(rangeSection, "autoLock", function() return autoLockEnabled end, function()
	autoLockEnabled = not autoLockEnabled
	refresh()
end)

do
	local attackElapsed = 0
	connect(__state.RunService.Heartbeat, function(dt)
		if not autoAttackEnabled then return end
		attackElapsed = attackElapsed + dt
		if attackElapsed < 0.3 then return end
		attackElapsed = 0
		local character = __state.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local tool = character and character:FindFirstChildOfClass("Tool")
		if not humanoid or humanoid.Health <= 0 or not tool then return end
		local origin = character and character:FindFirstChild("HumanoidRootPart")
		if not origin then return end
		local eligible = {}
		local seen = {}
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Model") and not seen[obj] then
				seen[obj] = true
				local targetHumanoid, targetRoot = getLivingTarget(obj)
				if targetHumanoid and targetRoot
					and (targetRoot.Position - origin.Position).Magnitude <= attackRange then
					table.insert(eligible, targetRoot)
				end
			end
		end
		-- Activate once per eligible target; actual damage/targeting remains controlled by the game.
		for _, targetRoot in ipairs(eligible) do
			local camera = workspace.CurrentCamera
			if camera then
				local savedCamera = camera.CFrame
				camera.CFrame = CFrame.lookAt(savedCamera.Position, targetRoot.Position)
				pcall(function() tool:Activate() end)
				camera.CFrame = savedCamera
			else
				pcall(function() tool:Activate() end)
			end
		end
	end)
end

do
	local camera = workspace.CurrentCamera
	connect(__state.RunService.RenderStepped, function(dt)
		camera = workspace.CurrentCamera or camera
		if not camera then aimLine.Transparency = 1 return end
		local targetModel, targetRoot
		if autoLockEnabled then
			targetModel, targetRoot = findNearestTarget(true)
		elseif autoAimEnabled then
			targetModel, targetRoot = findNearestTarget(false)
		end
		currentAimTarget = targetModel
		if targetRoot and (autoAimEnabled or autoLockEnabled) then
			local origin = camera.CFrame.Position
			local destination = targetRoot.Position
			local delta = destination - origin
			aimLine.Size = Vector3.new(0.08, 0.08, math.max(delta.Magnitude, 0.1))
			aimLine.CFrame = CFrame.lookAt(origin, destination) * CFrame.new(0, 0, -delta.Magnitude / 2)
			aimLine.Transparency = 0.12
			local desired = CFrame.lookAt(origin, destination)
			if autoLockEnabled then
				camera.CFrame = desired
			elseif autoAimEnabled then
				camera.CFrame = camera.CFrame:Lerp(desired, math.clamp(dt * 8, 0, 1))
			end
		else
			aimLine.Transparency = 1
		end
	end)
end

-- Keep teleport speed in its own section above the roster so it cannot overlap player rows.
local teleportTweenSpeed = 150
local teleportSection = section(pvp, "secTeleport")
slider(teleportSection, "teleportSpeed", 100, 250, 5,
	function() return teleportTweenSpeed end,
	function(v) teleportTweenSpeed = v end,
	function(v) return tostring(v) end)

-- Player roster: headshot, display name, username, and a per-player teleport action.
local playerRows, playerSection = {}, section(pvp, "secList")
local playerBaseHeight = playerSection.h
local function teleportToPlayer(target)
	if not target or target == __state.LocalPlayer then return end
	local character = __state.LocalPlayer.Character
	local targetCharacter = target.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not targetRoot or not humanoid or humanoid.Health <= 0 then
		setStatus("unsupported", " - character unavailable")
		return
	end
	local destination = targetRoot.CFrame * CFrame.new(0, 0, 3)
	local distance = (destination.Position - root.Position).Magnitude
	local duration = math.max(distance / teleportTweenSpeed, 0.08)
	local tween = __state.RealTweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ CFrame = destination })
	tween:Play()
end
local function rebuildPlayerList()
	for _, entry in pairs(playerRows) do
		entry.holder:Destroy()
	end
	table.clear(playerRows)
	playerSection.h = playerBaseHeight
	local roster = __state.Players:GetPlayers()
	table.sort(roster, function(a, b)
		return string.lower(a.DisplayName) < string.lower(b.DisplayName)
	end)
	for index, other in ipairs(roster) do
		local holder = box("Frame", playerSection.card, 0, playerBaseHeight + (index - 1) * 48, ROW, 48)
		holder.BackgroundTransparency = 1
		local avatar = box("ImageLabel", holder, 12, 6, 36, 36, 18)
		avatar.BackgroundColor3 = colors().button
		avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(other.UserId) .. "&w=150&h=150"
		local playerName = label(holder, 58, 5, ROW - 190, 19, 12, true)
		playerName.Text = other.DisplayName
		local username = label(holder, 58, 24, ROW - 190, 17, 10, false, true)
		username.Text = "@" .. other.Name
		local tp = button(holder, ROW - 112, 8, 98, 30, 8)
		tp.Text = "Teleport"
		paint(tp)
		connect(tp.Activated, function() teleportToPlayer(other) end)
		playerRows[other] = { holder = holder }
	end
	local totalHeight = math.max(48, #roster * 48)
	grow(playerSection, totalHeight)
end
rebuildPlayerList()
connect(__state.Players.PlayerAdded, rebuildPlayerList)
connect(__state.Players.PlayerRemoving, rebuildPlayerList)

---------------------------------------------------------------- Player page
local speedOriginal, jumpOriginal, collideOriginal = {}, {}, {}
local function restoreSpeed()
	for h, value in pairs(speedOriginal) do
		pcall(function() h.WalkSpeed = value end)
		speedOriginal[h] = nil
	end
end
local function restoreJump()
	for h, value in pairs(jumpOriginal) do
		pcall(function() h.UseJumpPower, h.JumpPower = value[1], value[2] end)
		jumpOriginal[h] = nil
	end
end
local function restoreCollide()
	for part in pairs(collideOriginal) do
		pcall(function() part.CanCollide = true end)
		collideOriginal[part] = nil
	end
end
local player = pages.player
local move = section(player, "secMove")
switch(move, "speed", function() return misc.speed end, function()
	misc.speed = not misc.speed
	if not misc.speed then restoreSpeed() end
	refresh()
end)
slider(move, "speedValue", 16, 200, 2, function() return misc.speedValue end, function(v) misc.speedValue = v end)
switch(move, "jump", function() return misc.jump end, function()
	misc.jump = not misc.jump
	if not misc.jump then restoreJump() end
	refresh()
end)
slider(move, "jumpValue", 50, 300, 5, function() return misc.jumpValue end, function(v) misc.jumpValue = v end)
switch(move, "noclip", function() return misc.noclip end, function()
	misc.noclip = not misc.noclip
	if not misc.noclip then restoreCollide() end
	refresh()
end)

local waterWalkEnabled, removeLavaEnabled = false, false
local waterPlatform, lavaOriginal = nil, {}
local worldSection = section(player, "secWorld")
switch(worldSection, "walkWater", function() return waterWalkEnabled end, function()
	waterWalkEnabled = not waterWalkEnabled
	if not waterWalkEnabled and waterPlatform then waterPlatform:Destroy() waterPlatform = nil end
	refresh()
end)
switch(worldSection, "removeLava", function() return removeLavaEnabled end, function()
	removeLavaEnabled = not removeLavaEnabled
	if not removeLavaEnabled then
		for part, state in pairs(lavaOriginal) do
			if part and part.Parent then pcall(function() part.LocalTransparencyModifier = state.transparency part.CanCollide = state.collide end) end
		end
		table.clear(lavaOriginal)
	end
	refresh()
end)

local function isLavaPart(obj)
	if not obj:IsA("BasePart") then return false end
	local n = string.lower(obj.Name)
	return string.find(n, "lava", 1, true) ~= nil or string.find(n, "molten", 1, true) ~= nil
end
local lavaScanElapsed = 0
local function updateWorldHelpers(dt)
	local character = __state.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if waterWalkEnabled and root then
		if not waterPlatform or not waterPlatform.Parent then
			waterPlatform = Instance.new("Part")
			waterPlatform.Name = "CuteBoostWaterWalk"
			waterPlatform.Anchored = true
			waterPlatform.Size = Vector3.new(12, 0.5, 12)
			waterPlatform.Transparency = 0.35
			waterPlatform.Material = Enum.Material.ForceField
			waterPlatform.Color = Color3.fromRGB(80, 190, 255)
			waterPlatform.CanCollide = true
			waterPlatform.CanTouch = false
			waterPlatform.CanQuery = false
			waterPlatform.Parent = workspace
		end
		waterPlatform.CFrame = CFrame.new(root.Position.X, root.Position.Y - 4, root.Position.Z)
	elseif waterPlatform then
		waterPlatform:Destroy()
		waterPlatform = nil
	end
	if removeLavaEnabled then
		lavaScanElapsed = lavaScanElapsed + (dt or 0)
		if lavaScanElapsed >= 1 then
			lavaScanElapsed = 0
			for _, obj in ipairs(workspace:GetDescendants()) do
				if isLavaPart(obj) and not lavaOriginal[obj] then
					lavaOriginal[obj] = { transparency = obj.LocalTransparencyModifier, collide = obj.CanCollide }
					obj.LocalTransparencyModifier = 1
					obj.CanCollide = false
				end
			end
		end
	else
		lavaScanElapsed = 0
	end
end
connect(__state.RunService.Heartbeat, updateWorldHelpers)
connect(workspace.DescendantAdded, function(obj)
	if removeLavaEnabled and isLavaPart(obj) and not lavaOriginal[obj] then
		lavaOriginal[obj] = { transparency = obj.LocalTransparencyModifier, collide = obj.CanCollide }
		obj.LocalTransparencyModifier = 1
		obj.CanCollide = false
	end
end)

local view = section(player, "secView")
slider(view, "bright", -3, 3, 0.25, function() return bright end, function(v) bright = v applyBright() end,
	function(v) return string.format("%+.2f", v) end)
slider(view, "glow", 0, 60, 2, function() return glowRange end, function(v) glowRange = v applyGlow() end)

local partsOf, parts, age = nil, {}, 0
connect(__state.RunService.Stepped, function()
	local character = __state.LocalPlayer.Character
	if not character then return end
	if misc.noclip then
		age = age + 1
		if character ~= partsOf or age >= 30 then
			partsOf, parts, age = character, {}, 0
			for _, p in ipairs(character:GetDescendants()) do
				if p:IsA("BasePart") then table.insert(parts, p) end
			end
		end
		for _, p in ipairs(parts) do
			if p.CanCollide then
				collideOriginal[p] = true
				p.CanCollide = false
			end
		end
	end
end)

local function applyMovement()
	local character = __state.LocalPlayer.Character
	local h = character and character:FindFirstChildOfClass("Humanoid")
	if not h then return end
	if misc.speed then
		speedOriginal[h] = speedOriginal[h] or h.WalkSpeed
		if h.WalkSpeed ~= misc.speedValue then h.WalkSpeed = misc.speedValue end
	end
	if misc.jump then
		jumpOriginal[h] = jumpOriginal[h] or { h.UseJumpPower, h.JumpPower }
		if not h.UseJumpPower then h.UseJumpPower = true end
		if h.JumpPower ~= misc.jumpValue then h.JumpPower = misc.jumpValue end
	end
end
connect(__state.RunService.Stepped, applyMovement)
connect(__state.RunService.Heartbeat, applyMovement)
connect(__state.RunService.RenderStepped, applyMovement)

---------------------------------------------------------------- Server page
local serverPage = pages.server
local serverStatus, serverDetail, busy, playerLimit = "ready", "", false, 6
local function setServer(kind, detail)
	serverStatus, serverDetail = kind, detail or ""
	refresh()
end

local spare, tries = {}, 0 -- other candidates from the last hop
local function teleport(jobId)
	setServer("joining")
	local ok2, problem = pcall(function()
		if jobId then
			__state.TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, __state.LocalPlayer)
		else
			__state.TeleportService:Teleport(game.PlaceId, __state.LocalPlayer)
		end
	end)
	if not ok2 then setServer("tpFailed", tostring(problem)) end
end
connect(__state.TeleportService.TeleportInitFailed, function(who, result, message)
	if who ~= __state.LocalPlayer then return end
	local text = tostring(message)
	if result == Enum.TeleportResult.Unauthorized or text:lower():find("restricted") then
		spare = {} -- another server of the same place would be refused too
		setServer("restricted")
		return
	end
	local nextServer = table.remove(spare)
	if nextServer and tries < 3 then
		tries = tries + 1
		task.delay(1, function() if alive then teleport(nextServer.id) end end)
	else
		setServer("tpFailed", text)
	end
end)

-- Up to three pages of the public server list, emptiest first.
local function fetchServers()
	local found, cursor = {}, nil
	for _ = 1, 3 do
		local url = string.format("https://games.roblox.com/v1/games/%.0f/servers/Public", game.PlaceId)
			.. "?sortOrder=Asc&excludeFullGames=true&limit=100"
		if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end
		local ok2, data = pcall(function() return __state.HttpService:JSONDecode(game:HttpGet(url)) end)
		if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then
			if #found > 0 then break end
			local text = tostring(data)
			if type(data) == "table" and data.errors then text = "429" end
			return nil, text:find("429") and "limited" or "failed"
		end
		for _, server in ipairs(data.data) do
			if type(server.id) == "string" and server.id ~= game.JobId and type(server.playing) == "number"
				and server.playing < (server.maxPlayers or 0) then
				table.insert(found, server)
			end
		end
		cursor = data.nextPageCursor
		if type(cursor) ~= "string" then break end
	end
	return found
end

local function hop(choose)
	if busy then return end
	busy = true
	setServer("searching")
	task.spawn(function()
		local list, problem = fetchServers()
		busy = false
		if not alive then return end
		if not list then
			setServer(problem)
			return
		end
		local pick = choose(list)
		spare, tries = {}, 0
		for _, server in ipairs(list) do
			if pick and server ~= pick and server.playing < (server.maxPlayers or 0) - 1 then
				table.insert(spare, server)
			end
		end
		if pick then teleport(pick.id) else setServer("noServer") end
	end)
end

local here = section(serverPage, "secThis")
do
	local holder = titled(here, "gameName", 260)
	local value = label(holder, ROW - 274, 10, 260, 32, 13, true)
	value.TextXAlignment, value.Text = Enum.TextXAlignment.Right, "..."
	task.spawn(function()
		local ok2, data = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		value.Text = ok2 and type(data) == "table" and tostring(data.Name) or "?"
	end)
end
action(here, "jobid", function() return T("copy") end, function()
	if game.JobId == "" then
		setServer("noId")
		return
	end
	local copied = type(setclipboard) == "function" and pcall(setclipboard, game.JobId)
	print("[AutoBoost] JobId: " .. game.JobId)
	setServer(copied and "copied" or "unsupported")
end)
do
	local holder = row(here, 62)
	local idText = label(holder, 14, 6, ROW - 28, 24, 12)
	idText.Font, idText.Text = Enum.Font.Code, game.JobId ~= "" and game.JobId or "-"
	local about = label(holder, 14, 34, ROW - 28, 20, 11, false, true)
	painter(function() about.Text = T(serverStatus) .. serverDetail end)
end

-- A plain list inside the menu, like the game's own leaderboard.
do
	local listCard = section(serverPage, "secList")
	local holder = row(listCard, 96)
	local names = label(holder, 14, 8, ROW - 28, 80, 12)
	names.TextYAlignment = Enum.TextYAlignment.Top
	painter(function()
		local all, shown = __state.Players:GetPlayers(), {}
		for i = 1, math.min(#all, 30) do shown[i] = tostring(all[i].DisplayName) end
		names.Text = #all .. ": " .. table.concat(shown, ", ") .. (#all > 30 and " ..." or "")
	end)
end

local joinSection = section(serverPage, "secJoin")
local idBox
do
	local holder = row(joinSection, 52)
	idBox = box("TextBox", holder, 14, 10, ROW - 28, 32, 9)
	idBox.Font, idBox.TextSize, idBox.Text = Enum.Font.Code, 12, ""
	idBox.ClearTextOnFocus = false
	painter(function()
		paint(idBox)
		idBox.PlaceholderText = T("idHint")
	end)
end
action(joinSection, "joinId", function() return T("joinBtn") end, function()
	local id = idBox.Text:match("%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x")
	if id then teleport(id) else setServer("badId") end
end)

local hopSection = section(serverPage, "secHop")
action(hopSection, "rejoin", function() return T("goBtn") end, function()
	-- Alone in a server it closes when you leave, so ask for any server instead.
	teleport(#__state.Players:GetPlayers() > 1 and game.JobId ~= "" and game.JobId or nil)
end)
action(hopSection, "random", function() return T("goBtn") end, function()
	hop(function(list) return list[#list > 0 and math.random(#list) or 1] end)
end)
action(hopSection, "lowest", function() return T("goBtn") end, function()
	hop(function(list)
		local best
		for _, server in ipairs(list) do
			if server.playing > 0 and (not best or server.playing < best.playing) then best = server end
		end
		return best
	end)
end)
action(hopSection, "under", function() return T("goBtn") end, function()
	hop(function(list)
		local quiet = {}
		for _, server in ipairs(list) do
			if server.playing > 0 and server.playing < playerLimit then table.insert(quiet, server) end
		end
		return quiet[#quiet > 0 and math.random(#quiet) or 1]
	end)
end)
-- Queues the saved copy of this script to run again after a teleport.
local SCRIPT_FILE = "FPSBoost.lua"
local queueTeleport = queue_on_teleport or queueonteleport
local queued = false
local function reloadProblem()
	if type(queueTeleport) ~= "function" then return "unsupported" end
	if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(SCRIPT_FILE) then
		return "noFile"
	end
	return nil
end
switch(hopSection, "reload", function() return autoReload end, function()
	autoReload = not autoReload
	saveConfig()
	local problem = autoReload and reloadProblem()
	if problem then setServer(problem) else refresh() end
end)
connect(__state.LocalPlayer.OnTeleport, function()
	if queued or not autoReload or reloadProblem() then return end
	queued = pcall(queueTeleport, [[
if not game:IsLoaded() then game.Loaded:Wait() end
local ok, data = pcall(function()
	return game:GetService("HttpService"):JSONDecode(readfile("CuteBoost_v12.json"))
end)
if not (ok and data.reload == false) then loadstring(readfile("FPSBoost.lua"))() end
]])
end)
slider(hopSection, "limit", 2, 20, 1, function() return playerLimit end, function(v) playerLimit = v end)

---------------------------------------------------------------- Settings page
local settingsPage = pages.settings
local look = section(settingsPage, "secLook")
action(look, "theme", function() return themeName end, function()
	themeName = __state.THEME_ORDER[(table.find(__state.THEME_ORDER, themeName) or 0) % #__state.THEME_ORDER + 1]
	changed()
end)
action(look, "language", function() return T("langName") end, function()
	lang = lang == "en" and "vn" or "en"
	changed()
end)
slider(look, "size", 85, 130, 5, function() return math.floor(userScale * 100 + 0.5) end,
	function(v) userScale = v / 100 end, function(v) return v .. "%" end)
slider(look, "tween", 100, 250, 10, function() return __state.tweenSpeed end,
	function(v) __state.tweenSpeed = v end, function(v) return v .. "%" end)
action(look, "key", function() return capturing and T("press") or keyName end, function()
	capturing = true
	refresh()
end)
do
	local holder = titled(look, "icon", 200)
	local iconBox = box("TextBox", holder, ROW - 196, 10, 182, 32, 9)
	iconBox.Font, iconBox.TextSize, iconBox.Text = Enum.Font.Gotham, 12, ""
	painter(function()
		paint(iconBox)
		iconBox.PlaceholderText = T("iconHint")
	end)
	connect(iconBox.FocusLost, function()
		local digits = iconBox.Text:match("%d+")
		if digits then
			iconId = tonumber(digits)
			setIcons()
			saveConfig()
		end
	end)
end
local help = section(settingsPage, "secHelp")
local reportDone = false
action(help, "report", function() return reportDone and T("copied") or T("copy") end, function()
	local lines = { "FPS Boost report v" .. VERSION, "placeId: " .. tostring(game.PlaceId) }
	local ok2, name, ver = pcall(function() return identifyexecutor() end)
	table.insert(lines, "executor: " .. (ok2 and (tostring(name) .. " " .. tostring(ver)) or "unknown"))
	for _, entry in ipairs(iconLog) do table.insert(lines, "icon " .. entry) end
	pcall(function()
		for _, entry in ipairs(game:GetService("LogService"):GetLogHistory()) do
			if entry.messageType == Enum.MessageType.MessageError and #lines < 40 then
				table.insert(lines, "error: " .. string.sub(entry.message, 1, 200))
			end
		end
	end)
	local report = table.concat(lines, "\n")
	print(report)
	reportDone = type(setclipboard) == "function" and pcall(setclipboard, report)
	refresh()
end)
action(help, "reset", function() return T("resetBtn") end, function()
	themeName, lang, userScale, keyName = "Cyborg", "en", 1, "RightShift"
	ringOn, ringSize, iconId, auto, capturing = false, 200, __state.ICON_ID, false, false
	hiddenNames = {}
	misc.noclip, misc.speed, misc.jump = false, false, false
	misc.speedValue, misc.jumpValue = 32, 80
	bright, glowRange = 0, 0
	shape, tint, thick, spin, hudOn = 1, 1, 2, true, false
	__state.tweenSpeed, autoReload = 100, true
	applyBright()
	applyGlow()
	restoreCollide()
	restoreSpeed()
	restoreJump()
	applyScale()
	setIcons()
	applyFlags()
end)

---------------------------------------------------------------- navigation and dialog
local function showPage(n)
	page, capturing = n, false
	for i, id in ipairs(__state.PAGE_IDS) do
		pages[id].frame.Visible = i == n
		pages[id].glyph.Rotation = 0
	end
	local current = pages[__state.PAGE_IDS[n]]
	current.glyph.Rotation = -25
	TweenService:Create(current.glyph, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
	current.frame.Position = UDim2.fromOffset(172, 72)
	TweenService:Create(current.frame, TweenInfo.new(0.22, Enum.EasingStyle.Quint),
		{ Position = UDim2.fromOffset(172, 60) }):Play()
	watching = n == 2
	if watching then
		for _, obj in ipairs(workspace:GetDescendants()) do noteEffect(obj) end
		rebuildList()
	else
		refresh()
	end
end
painter(function()
	heading.Text, subtitle.Text = T("tabs")[page], T("help")[page]
end)
for i = 1, #__state.PAGE_IDS do connect(navs[i].Activated, function() showPage(i) end) end

local dialog = button(window, 0, 0, __state.WIDTH, __state.HEIGHT, 16)
dialog.ZIndex, dialog.Visible, dialog.AutoButtonColor = 10, false, false
local panel = box("Frame", dialog, __state.WIDTH / 2 - 150, __state.HEIGHT / 2 - 75, 300, 150, 14)
outline(panel)
local question = label(panel, 20, 20, 260, 50, 16, true)
question.TextXAlignment = Enum.TextXAlignment.Center
local yesButton = button(panel, 26, 90, 118, 38)
local noButton = button(panel, 156, 90, 118, 38)
painter(function()
	dialog.BackgroundColor3, panel.BackgroundColor3 = colors().bg, colors().card
	question.Text, yesButton.Text, noButton.Text = T("sure"), T("yes"), T("no")
	paint(yesButton, true)
	paint(noButton)
end)

---------------------------------------------------------------- launcher, window controls
local launcher = button(gui, 0, 0, 56, 56)
launcher.Position, launcher.Visible = UDim2.new(0, 14, 0.5, -28), false
round(launcher)
outline(launcher)
painter(function() paint(launcher) end)
makeIcon(launcher, 5, 5, 46)

local function openWindow()
	applyScale()
	local target = scaler.Scale
	scaler.Scale = target * 0.85
	window.Visible = true
	TweenService:Create(scaler, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = target }):Play()
end

local dragInput, dragStart, startPosition, dragTarget
local dragged = false
local function draggable(handle, target)
	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput, dragStart, startPosition = input, input.Position, target.Position
			dragTarget, dragged = target, false
		end
	end)
end
draggable(heading, window)
draggable(brand, window)
draggable(launcher, launcher)
connect(__state.UserInputService.InputChanged, function(input)
	local moving = input.UserInputType == Enum.UserInputType.MouseMovement
	if activeSlider and (moving or input.UserInputType == Enum.UserInputType.Touch) then
		activeSlider.drag(input.Position.X)
		return
	end
	if dragInput and (moving or input == dragInput) then
		local d = input.Position - dragStart
		if d.Magnitude > 6 then dragged = true end
		dragTarget.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + d.X,
			startPosition.Y.Scale, startPosition.Y.Offset + d.Y)
	end
end)
connect(__state.UserInputService.InputEnded, function(input)
	local released = input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
	if activeSlider and released then
		activeSlider = nil
		saveConfig()
		applyScale()
	end
	if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragInput = nil
	end
end)
connect(launcher.Activated, function()
	if dragged then return end
	if window.Visible then window.Visible = false else openWindow() end
end)
connect(minimize.Activated, function() window.Visible = false end)
connect(close.Activated, function() dialog.Visible = true end)
connect(noButton.Activated, function() dialog.Visible = false end)
connect(__state.UserInputService.InputBegan, function(input, processed)
	if capturing then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			capturing, keyName = false, input.KeyCode.Name
			changed()
		end
	elseif not processed and input.KeyCode.Name == keyName then
		gui.Enabled = not gui.Enabled
	end
end)

local frames, elapsed = 0, 0
connect(__state.RunService.RenderStepped, function(dt)
	frames, elapsed = frames + 1, elapsed + dt
	if elapsed < 0.5 then return end
	local rate = frames / elapsed
	frames, elapsed = 0, 0
	local shown = math.floor(rate + 0.5)
	fpsValue.Text = tostring(shown)
	if hudOn then
		local ok3, ping = pcall(function() return __state.LocalPlayer:GetNetworkPing() end)
		hud.Text = "FPS " .. shown .. " | " .. (ok3 and math.floor(ping * 2000 + 0.5) or "?") .. " ms"
	end
	if listDirty and page == 2 and window.Visible then rebuildList() end
	lowSamples = (auto and rate < 30) and lowSamples + 1 or 0
	local level = currentLevel()
	if lowSamples >= 12 and level and level < __state.MAXLEVEL then
		lowSamples = 0
		setPreset(level + 1)
		applyFlags()
	end
end)

local function unload()
	if not alive then return end
	alive = false
	for _, c in ipairs(connections) do c:Disconnect() end
	bright, glowRange = 0, 0
	applyBright()
	applyGlow()
	if black then pcall(function() __state.RunService:Set3dRenderingEnabled(true) end) end
	if rangeDisc then rangeDisc:Destroy() rangeDisc = nil end
	if aimLine then aimLine:Destroy() end
	if waterPlatform then waterPlatform:Destroy() waterPlatform = nil end
	for part, state in pairs(lavaOriginal) do
		if part and part.Parent then pcall(function() part.LocalTransparencyModifier = state.transparency part.CanCollide = state.collide end) end
	end
	table.clear(lavaOriginal)
	if cap ~= 0 then pcall(setfpscap, originalCap) end
	restoreCollide()
	restoreSpeed()
	restoreJump()
	setPreset(0)
	hiddenNames = {}
	generation = generation + 1
	updateGlobals()
	for obj in pairs(saved) do
		if obj ~= __state.Lighting and obj ~= __state.Terrain then update(obj) end
	end
	ringGui:Destroy()
end
local stop = make("BindableFunction", gui, { Name = "Stop" })
stop.OnInvoke = unload
connect(yesButton.Activated, function()
	unload()
	gui:Destroy()
end)

---------------------------------------------------------------- loading animation
local function intro()
    if AnimationModule and AnimationModule.Play then
        AnimationModule.Play(gui, {
            Duration = 2.4,
            LoadingText = __state.TEXT[lang].loading,
            Icon = __state.ICON_ID ~= 0 and ("rbxassetid://" .. ICON_ID) or "",
            OnComplete = function()
                launcher.Visible = true
                openWindow()
            end,
        })
    else
        launcher.Visible = true
        openWindow()
    end
end

setIcons()
showPage(1)
gui.Parent = parentGui
ringGui.Parent = parentGui
intro()
for _, obj in ipairs(workspace:GetDescendants()) do noteEffect(obj) end
if anyOn() then applyFlags() end
gui:SetAttribute("Version", VERSION)
print("[AutoBoost] loaded, version " .. VERSION)

end

local function runMain()
	local ok, err = xpcall(main, function(message)
		return tostring(message) .. "\n" .. debug.traceback()
	end)
	if not ok then
		warn("[FPSBoost] " .. err)
		pcall(function()
			local errorGui = Instance.new("ScreenGui")
			local errorBox = Instance.new("TextButton")
			errorBox.Size = UDim2.new(0.6, 0, 0.4, 0)
			errorBox.Position = UDim2.new(0.2, 0, 0.3, 0)
			errorBox.TextWrapped = true
			errorBox.TextSize = 14
			errorBox.Text = "FPS Boost error (click to close)\n" .. err
			errorBox.Activated:Connect(function() errorGui:Destroy() end)
			errorBox.Parent = errorGui
			errorGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		end)
	end
	return ok
end

-- Client-side key gate. This is a local UI check, not server-side authentication.
local gatePlayer = game:GetService("Players").LocalPlayer
local gateTweenService = game:GetService("TweenService")
local ACCESS_KEY = "gaygaygay"
local NOTIFICATION_SECONDS = 3

local playerGui = gatePlayer:WaitForChild("PlayerGui")
local oldGate = playerGui:FindFirstChild("CuteBoostKeyGate")
if oldGate then oldGate:Destroy() end
local oldNotice = playerGui:FindFirstChild("CuteBoostKeyNotice")
if oldNotice then oldNotice:Destroy() end

local gateGui = Instance.new("ScreenGui")
gateGui.Name = "CuteBoostKeyGate"
gateGui.ResetOnSpawn = false
gateGui.IgnoreGuiInset = true
gateGui.DisplayOrder = 10000
gateGui.Parent = playerGui

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(5, 8, 14)
backdrop.BackgroundTransparency = 0.18
backdrop.BorderSizePixel = 0
backdrop.Parent = gateGui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(360, 252)
panel.BackgroundColor3 = Color3.fromRGB(12, 21, 32)
panel.BorderSizePixel = 0
panel.Parent = backdrop
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(0, 190, 215)
panelStroke.Transparency = 0.45
panelStroke.Thickness = 1.2
panelStroke.Parent = panel

local gateTitle = Instance.new("TextLabel")
gateTitle.BackgroundTransparency = 1
gateTitle.Position = UDim2.fromOffset(22, 17)
gateTitle.Size = UDim2.new(1, -44, 0, 32)
gateTitle.Font = Enum.Font.GothamBold
gateTitle.Text = "FPS BOOST  /  ACCESS"
gateTitle.TextColor3 = Color3.fromRGB(0, 229, 255)
gateTitle.TextSize = 19
gateTitle.TextXAlignment = Enum.TextXAlignment.Left
gateTitle.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(22, 51)
subtitle.Size = UDim2.new(1, -44, 0, 22)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Enter your access key to initialize the interface."
subtitle.TextColor3 = Color3.fromRGB(160, 177, 194)
subtitle.TextSize = 11
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

local keyInput = Instance.new("TextBox")
keyInput.Position = UDim2.fromOffset(22, 91)
keyInput.Size = UDim2.new(1, -44, 0, 44)
keyInput.BackgroundColor3 = Color3.fromRGB(25, 39, 54)
keyInput.BorderSizePixel = 0
keyInput.Font = Enum.Font.Gotham
keyInput.PlaceholderText = "Enter access key"
keyInput.Text = ""
keyInput.TextColor3 = Color3.fromRGB(240, 248, 255)
keyInput.PlaceholderColor3 = Color3.fromRGB(145, 160, 175)
keyInput.TextSize = 14
keyInput.ClearTextOnFocus = false
keyInput.TextXAlignment = Enum.TextXAlignment.Left
keyInput.Parent = panel
Instance.new("UICorner", keyInput).CornerRadius = UDim.new(0, 9)
local inputPadding = Instance.new("UIPadding")
inputPadding.PaddingLeft = UDim.new(0, 12)
inputPadding.PaddingRight = UDim.new(0, 48)
inputPadding.Parent = keyInput

local revealKey = Instance.new("TextButton")
revealKey.Position = UDim2.new(1, -62, 0, 97)
revealKey.Size = UDim2.fromOffset(34, 32)
revealKey.BackgroundColor3 = Color3.fromRGB(39, 57, 74)
revealKey.BorderSizePixel = 0
revealKey.Font = Enum.Font.GothamBold
revealKey.Text = "SHOW"
revealKey.TextColor3 = Color3.fromRGB(190, 210, 225)
revealKey.TextSize = 9
revealKey.Parent = panel
Instance.new("UICorner", revealKey).CornerRadius = UDim.new(0, 7)
local keyVisible = true
revealKey.Activated:Connect(function()
	keyVisible = not keyVisible
	keyInput.TextTransparency = keyVisible and 0 or 1
	revealKey.Text = keyVisible and "HIDE" or "SHOW"
end)

local checkKey = Instance.new("TextButton")
checkKey.Position = UDim2.fromOffset(22, 150)
checkKey.Size = UDim2.new(1, -44, 0, 42)
checkKey.BackgroundColor3 = Color3.fromRGB(0, 190, 215)
checkKey.BorderSizePixel = 0
checkKey.Font = Enum.Font.GothamBold
checkKey.Text = "VERIFY KEY"
checkKey.TextColor3 = Color3.fromRGB(2, 14, 20)
checkKey.TextSize = 13
checkKey.AutoButtonColor = true
checkKey.Parent = panel
Instance.new("UICorner", checkKey).CornerRadius = UDim.new(0, 9)

local keyStatus = Instance.new("TextLabel")
keyStatus.BackgroundTransparency = 1
keyStatus.Position = UDim2.fromOffset(22, 199)
keyStatus.Size = UDim2.new(1, -44, 0, 28)
keyStatus.Font = Enum.Font.Gotham
keyStatus.Text = "Waiting for key..."
keyStatus.TextColor3 = Color3.fromRGB(150, 170, 188)
keyStatus.TextSize = 11
keyStatus.TextXAlignment = Enum.TextXAlignment.Left
keyStatus.Parent = panel

local noticeSerial = 0
local function showKeyNotification(success, heading, detail)
	noticeSerial += 1
	local thisNotice = noticeSerial
	local existing = playerGui:FindFirstChild("CuteBoostKeyNotice")
	if existing then existing:Destroy() end

	local noticeGui = Instance.new("ScreenGui")
	noticeGui.Name = "CuteBoostKeyNotice"
	noticeGui.ResetOnSpawn = false
	noticeGui.IgnoreGuiInset = true
	noticeGui.DisplayOrder = 10001
	noticeGui.Parent = playerGui

	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, -112)
	card.Size = UDim2.new(0.92, 0, 0, 94)
	card.BackgroundColor3 = Color3.fromRGB(13, 23, 35)
	card.BorderSizePixel = 0
	card.Parent = noticeGui
	local widthLimit = Instance.new("UISizeConstraint")
	widthLimit.MaxSize = Vector2.new(390, 94)
	widthLimit.MinSize = Vector2.new(250, 94)
	widthLimit.Parent = card
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Color = success and Color3.fromRGB(74, 220, 145) or Color3.fromRGB(245, 94, 94)
	stroke.Transparency = 0.25
	stroke.Thickness = 1.3
	stroke.Parent = card

	local statusDot = Instance.new("Frame")
	statusDot.Position = UDim2.fromOffset(14, 17)
	statusDot.Size = UDim2.fromOffset(9, 9)
	statusDot.BackgroundColor3 = success and Color3.fromRGB(74, 220, 145) or Color3.fromRGB(245, 94, 94)
	statusDot.BorderSizePixel = 0
	statusDot.Parent = card
	Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

	local headingLabel = Instance.new("TextLabel")
	headingLabel.BackgroundTransparency = 1
	headingLabel.Position = UDim2.fromOffset(31, 10)
	headingLabel.Size = UDim2.new(1, -45, 0, 25)
	headingLabel.Font = Enum.Font.GothamBold
	headingLabel.Text = heading
	headingLabel.TextColor3 = success and Color3.fromRGB(110, 238, 165) or Color3.fromRGB(255, 125, 125)
	headingLabel.TextSize = 14
	headingLabel.TextXAlignment = Enum.TextXAlignment.Left
	headingLabel.Parent = card

	local detailLabel = Instance.new("TextLabel")
	detailLabel.BackgroundTransparency = 1
	detailLabel.Position = UDim2.fromOffset(14, 37)
	detailLabel.Size = UDim2.new(1, -28, 0, 18)
	detailLabel.Font = Enum.Font.Gotham
	detailLabel.Text = detail or ""
	detailLabel.TextColor3 = Color3.fromRGB(190, 205, 218)
	detailLabel.TextSize = 11
	detailLabel.TextXAlignment = Enum.TextXAlignment.Left
	detailLabel.Parent = card

	local countdown = Instance.new("TextLabel")
	countdown.BackgroundTransparency = 1
	countdown.Position = UDim2.fromOffset(14, 58)
	countdown.Size = UDim2.new(1, -28, 0, 17)
	countdown.Font = Enum.Font.Gotham
	countdown.Text = "Closing in 3.0s"
	countdown.TextColor3 = Color3.fromRGB(145, 165, 183)
	countdown.TextSize = 10
	countdown.TextXAlignment = Enum.TextXAlignment.Left
	countdown.Parent = card

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 14, 1, -8)
	track.Size = UDim2.new(1, -28, 0, 3)
	track.BackgroundColor3 = Color3.fromRGB(43, 58, 72)
	track.BorderSizePixel = 0
	track.Parent = card
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = success and Color3.fromRGB(74, 220, 145) or Color3.fromRGB(245, 94, 94)
	fill.BorderSizePixel = 0
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	gateTweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 22)
	}):Play()
	gateTweenService:Create(fill, TweenInfo.new(NOTIFICATION_SECONDS, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 1, 0)
	}):Play()

	task.spawn(function()
		local startedAt = os.clock()
		while noticeGui.Parent and noticeSerial == thisNotice do
			local remaining = math.max(0, NOTIFICATION_SECONDS - (os.clock() - startedAt))
			countdown.Text = string.format("Closing in %.1fs", remaining)
			if remaining <= 0 then break end
			task.wait(0.1)
		end
		if noticeGui.Parent and noticeSerial == thisNotice then
			gateTweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, 0, 0, -112)
			}):Play()
			task.wait(0.22)
			if noticeGui.Parent and noticeSerial == thisNotice then noticeGui:Destroy() end
		end
	end)
end

local started = false
local failedAttempts = 0
local checking = false
local function checkEnteredKey()
	if started or checking then return end
	checking = true
	local entered = (keyInput.Text or ""):match("^%s*(.-)%s*$")
	if entered == ACCESS_KEY then
		started = true
		checkKey.Text = "INITIALIZING..."
		checkKey.AutoButtonColor = false
		checkKey.BackgroundColor3 = Color3.fromRGB(48, 166, 125)
		keyStatus.TextColor3 = Color3.fromRGB(100, 235, 150)
		keyStatus.Text = "Key accepted. Initializing interface..."
		gateGui:Destroy()
		local callOk, loaded = pcall(runMain)
		local ok = callOk and loaded == true
		showKeyNotification(ok, ok and "ACCESS GRANTED" or "INITIALIZATION FAILED", ok and "FPS Boost interface enabled." or "The script encountered an error while loading.")
	else
		failedAttempts += 1
		keyInput.Text = ""
		keyStatus.TextColor3 = Color3.fromRGB(255, 115, 115)
		keyStatus.Text = string.format("Incorrect key. Attempt %d.", failedAttempts)
		showKeyNotification(false, "ACCESS DENIED", "The key was not recognized. Check it and try again.")
		if failedAttempts % 5 == 0 then
			checkKey.Active = false
			checkKey.AutoButtonColor = false
			for seconds = 5, 1, -1 do
				if not gateGui.Parent then break end
				checkKey.Text = "WAIT " .. seconds .. "s"
				task.wait(1)
			end
			if gateGui.Parent then
				checkKey.Text = "VERIFY KEY"
				checkKey.Active = true
				checkKey.AutoButtonColor = true
			end
		end
	end
	checking = false
end
checkKey.Activated:Connect(checkEnteredKey)
keyInput.FocusLost:Connect(function(enterPressed)
	if enterPressed then checkEnteredKey() end
end)
print("error?")
