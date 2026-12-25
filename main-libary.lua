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
__state.TweenService = {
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
		["help"] = { "Pick one speed mode", "Hide skill effects you don't want", "Turn single things off",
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
__state.parentGui = nil
local ok
ok, __state.hui = pcall(function() return gethui() end)
if ok and typeof(__state.hui) == "Instance" then __state.parentGui = __state.hui
else __state.parentGui = __state.LocalPlayer:WaitForChild("PlayerGui") end
__state.VERSION = 23
-- Refuse only a copy of this version that finished loading. Older or half-loaded
-- copies are stopped and replaced, so they can never block a new run.
__state.existing = __state.parentGui:FindFirstChild("CuteBoostUI")
if __state.existing and __state.existing:GetAttribute("Version") == __state.VERSION then
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "AutoBoost", Text = "AutoBoost is already loaded", Duration = 5,
		})
	end)
	print("[AutoBoost] already loaded")
	return
end
for _, name in ipairs({ "CuteBoostUI", "CuteBoostRing" }) do
	local old = __state.parentGui:FindFirstChild(name)
	if old then
		local stopOld = old:FindFirstChild("Stop")
		if stopOld then task.spawn(function() pcall(function() stopOld:Invoke() end) end) end
		old:Destroy()
	end
end

__state.themeName, __state.lang, __state.userScale, __state.keyName = "Cyborg", "en", 1, "RightShift"
__state.ringOn, __state.ringSize, __state.iconId, __state.auto = false, 200, __state.ICON_ID, false
__state.flags, __state.hiddenNames, __state.foundNames, __state.foundCount = {}, {}, {}, 0
__state.saved, __state.detached, __state.skies = {}, {}, {}
__state.animators, __state.frozen = {}, {}
__state.grayEffect, __state.blankSky, __state.originalQuality = nil
__state.alive, __state.black, __state.generation = true, false, 0
__state.connections = {}

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(__state.connections, c)
	return c
end

local function setPreset(n)
	for _, f in ipairs(__state.FLAGS) do __state.flags[f[1]] = n >= f[2] end
end
setPreset(0)

local function currentLevel()
	for n = 0, __state.MAXLEVEL do
		local same = true
		for _, f in ipairs(__state.FLAGS) do
			if __state.flags[f[1]] ~= (n >= f[2]) then same = false end
		end
		if same then return n end
	end
	return nil
end

local function anyOn()
	return currentLevel() ~= 0 or next(__state.hiddenNames) ~= nil
end

__state.CONFIG = "CuteBoost_v12.json"
__state.autoReload = true
local function saveConfig()
	if type(writefile) ~= "function" then return end
	pcall(function()
		local names = {}
		for name in pairs(__state.hiddenNames) do table.insert(names, name) end
		writefile(__state.CONFIG, __state.HttpService:JSONEncode({
			theme = __state.themeName, reload = __state.autoReload, tween = __state.tweenSpeed, lang = __state.lang, scale = __state.userScale, key = __state.keyName, auto = __state.auto,
			hidden = names, ring = __state.ringOn, ringSize = __state.ringSize,
			icon = __state.iconId > 0 and __state.iconId or nil,
		}))
	end)
end
local function loadConfig()
	if type(readfile) ~= "function" then return end
	local ok2, data = pcall(function() return __state.HttpService:JSONDecode(readfile(__state.CONFIG)) end)
	__state.data = data
	if not ok2 or type(__state.data) ~= "table" then return end
	local function number(v, low, high, fallback)
		if type(v) == "number" and v >= low and v <= high then return v end
		return fallback
	end
	if __state.THEMES[__state.data.theme] then __state.themeName = __state.data.theme end
	if __state.TEXT[__state.data.lang] then __state.lang = __state.data.lang end
	__state.userScale = number(__state.data.scale, 0.85, 1.3, 1)
	__state.tweenSpeed = number(__state.data.tween, 100, 250, 100)
	__state.autoReload = __state.data.reload ~= false
	__state.ringSize = number(__state.data.ringSize, 40, 600, 200)
	__state.iconId = math.floor(number(__state.data.icon, 1, 1e18, __state.ICON_ID))
	__state.ringOn, __state.auto = __state.data.ring == true, __state.data.auto == true
	if type(__state.data.key) == "string" and pcall(function() return Enum.KeyCode[__state.data.key] end) then
		__state.keyName = __state.data.key
	end
	if type(__state.data.hidden) == "table" then
		for _, name in ipairs(__state.data.hidden) do
			if type(name) == "string" then __state.hiddenNames[name] = true end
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
	if __state.foundCount >= 150 or not (isEffect(obj) or obj:IsA("Explosion")) then return false end
	local name = effectKey(obj)
	if __state.foundNames[name] then return false end
	__state.foundNames[name], __state.foundCount = true, __state.foundCount + 1
	return true
end

__state.CLASSES = { "BasePart", "Decal", "Light", "SpecialMesh", "PostEffect", "Clouds", "Atmosphere",
	"Highlight", "Explosion", "Sky", "Animator", "SurfaceAppearance", "SurfaceGui", "BillboardGui" }
__state.relevantClass = {}
local function relevant(obj)
	local result = __state.relevantClass[obj.ClassName]
	if result == nil then
		result = isEffect(obj)
		for _, class in ipairs(__state.CLASSES) do result = result or obj:IsA(class) end
		__state.relevantClass[obj.ClassName] = result
	end
	return result
end

local function desired(obj)
	local want = {}
	if obj == __state.grayEffect then return want end
	if __state.flags.screen then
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
		if __state.flags.particles or (next(__state.hiddenNames) and __state.hiddenNames[effectKey(obj)]) then
			if effect then want.Enabled = false else want.Visible = false end
		end
	end
	if __state.flags.particles and obj:IsA("Highlight") then want.Enabled = false end
	if __state.flags.lights and obj:IsA("Light") then want.Enabled = false end
	if __state.flags.guis and (obj:IsA("SurfaceGui") or obj:IsA("BillboardGui")) then want.Enabled = false end
	if __state.flags.textures then
		if obj:IsA("Decal") then want.Transparency = 1 end
		if obj:IsA("MeshPart") and not lookup() then want.TextureID = "" end
		if obj:IsA("SpecialMesh") and not lookup() then want.TextureId = "" end
	end
	if obj:IsA("BasePart") and not obj:IsA("Terrain") then
		if __state.flags.shadows then want.CastShadow = false end
		if __state.flags.textures then
			want.Material = Enum.Material.SmoothPlastic
			want.Reflectance = 0
		end
	end
	local hides = __state.flags.players or __state.flags.accessories or __state.flags.decor or next(__state.hiddenNames)
	if hides and (obj:IsA("BasePart") or obj:IsA("Decal")) then
		if lookup() then
			if owner ~= __state.LocalPlayer and (__state.flags.players or (__state.flags.accessories and inAccessory)) then
				want.Transparency = 1
			end
		elseif obj:IsA("BasePart") and not obj:IsA("Terrain") and not obj.CanCollide then
			-- Non-solid scenery: grass, props and many skill meshes.
			local holder = obj.Parent
			if __state.flags.decor or __state.hiddenNames[obj.Name] or (holder and __state.hiddenNames[holder.Name]) then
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
				__state.frozen[track] = track.Speed
				track:AdjustSpeed(0)
			end
		end
	end)
end

local function update(obj)
	if not relevant(obj) then return end
	if obj:IsA("Sky") then
		if __state.flags.sky and obj ~= __state.blankSky then detach(obj, __state.skies) end
		return
	end
	if obj:IsA("SurfaceAppearance") then
		if __state.flags.textures and not ownerOf(obj) then detach(obj, __state.detached) end
		return
	end
	if obj:IsA("Animator") then
		__state.animators[obj] = true
		if __state.flags.animations then freeze(obj) end
		return
	end
	if obj:IsA("MeshPart") then
		pcall(function() setHidden(obj, "RenderFidelity", Enum.RenderFidelity.Performance, __state.flags.quality) end)
	end
	local want = desired(obj)
	local original = __state.saved[obj]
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
	__state.saved[obj] = (original and next(original)) and original or nil
end

__state.hiddenOriginal = {} -- [instance] = { property = value }
-- Only works where the executor offers hidden-property access; otherwise does nothing.
local function setHidden(obj, prop, value, on)
	if not obj or type(sethiddenproperty) ~= "function" or type(gethiddenproperty) ~= "function" then return end
	pcall(function()
		local original = __state.hiddenOriginal[obj] or {}
		if on then
			if original[prop] == nil then original[prop] = (gethiddenproperty(obj, prop)) end
			sethiddenproperty(obj, prop, value)
		elseif original[prop] ~= nil then
			sethiddenproperty(obj, prop, original[prop])
			original[prop] = nil
		end
		__state.hiddenOriginal[obj] = next(original) and original or nil
	end)
end

local function updateGlobals()
	setHidden(__state.Terrain, "Decoration", false, __state.flags.textures)
	pcall(function() setHidden(__state.Lighting, "Technology", Enum.Technology.Compatibility, __state.flags.quality) end)
	local function set(obj, prop, value)
		if not obj then return end
		pcall(function()
			local original = __state.saved[obj] or {}
			if __state.flags.shadows then
				if original[prop] == nil then original[prop] = obj[prop] end
				obj[prop] = value
			elseif original[prop] ~= nil then
				obj[prop] = original[prop]
				original[prop] = nil
			end
			__state.saved[obj] = next(original) and original or nil
		end)
	end
	set(__state.Lighting, "GlobalShadows", false)
	set(__state.Lighting, "EnvironmentDiffuseScale", 0)
	set(__state.Lighting, "EnvironmentSpecularScale", 0)
	set(__state.Terrain, "WaterWaveSize", 0)
	set(__state.Terrain, "WaterWaveSpeed", 0)
	set(__state.Terrain, "WaterReflectance", 0)
	set(__state.Terrain, "WaterTransparency", 1)
	if not __state.flags.textures then reattach(__state.detached) end
	if not __state.flags.animations then
		for track, speed in pairs(__state.frozen) do
			pcall(function() track:AdjustSpeed(speed) end)
			__state.frozen[track] = nil
		end
	end
	pcall(function()
		if __state.flags.gray and not __state.grayEffect then
			__state.grayEffect = Instance.new("ColorCorrectionEffect")
			__state.grayEffect.Saturation = -1
			__state.grayEffect.Parent = __state.Lighting
		elseif not __state.flags.gray and __state.grayEffect then
			__state.grayEffect:Destroy()
			__state.grayEffect = nil
		end
	end)
	pcall(function()
		if __state.flags.sky and not __state.blankSky then
			__state.blankSky = Instance.new("Sky")
			for _, face in ipairs({ "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }) do
				__state.blankSky["Skybox" .. face] = ""
			end
			__state.blankSky.CelestialBodiesShown = false
			__state.blankSky.StarCount = 0
			__state.blankSky.Parent = __state.Lighting
		elseif not __state.flags.sky then
			if __state.blankSky then
				__state.blankSky:Destroy()
				__state.blankSky = nil
			end
			reattach(__state.skies)
		end
	end)
	pcall(function()
		local rendering = settings().Rendering
		if __state.flags.quality then
			__state.originalQuality = __state.originalQuality or rendering.QualityLevel
			rendering.QualityLevel = Enum.QualityLevel.Level01
		elseif __state.originalQuality then
			rendering.QualityLevel = __state.originalQuality
			__state.originalQuality = nil
		end
	end)
end

-- Process each container directly: avoid allocating a second table containing
-- every Workspace + Lighting descendant during large effect sweeps.
local function sweep(visit, onDone)
	__state.generation = __state.generation + 1
	local mine = __state.generation
	task.spawn(function()
		updateGlobals()
		local processed, started = 0, os.clock()
		local function process(container)
			for _, obj in ipairs(container:GetDescendants()) do
				if mine ~= __state.generation then return false end
				if obj ~= __state.Terrain then visit(obj) end
				processed = processed + 1
				if processed % 64 == 0 and os.clock() - started >= __state.BUDGET then
					task.wait()
					started = os.clock()
				end
			end
			return true
		end
		if not process(workspace) then return end
		if not process(__state.Lighting) then return end
		if mine == __state.generation and onDone then onDone() end
	end)
end

__state.listDirty = true
__state.queue, __state.head, __state.tail = {}, 1, 0
__state.watching = false -- true while the Effects tab is open
local function onAdded(obj)
	if (__state.watching or anyOn()) and relevant(obj) then
		__state.tail = __state.tail + 1
		__state.queue[__state.tail] = obj
	end
end
connect(workspace.DescendantAdded, onAdded)
connect(__state.Lighting.DescendantAdded, onAdded)

__state.sinceFreeze = 0
connect(__state.RunService.Heartbeat, function(dt)
	local started = os.clock()
	while __state.head <= __state.tail and os.clock() - started <= __state.BUDGET do
		local obj = __state.queue[__state.head]
		__state.queue[__state.head] = nil
		__state.head = __state.head + 1
		if obj.Parent then
			if noteEffect(obj) then __state.listDirty = true end
			if anyOn() then update(obj) end
		end
	end
	if __state.head > __state.tail then __state.head, __state.tail = 1, 0 end
	__state.sinceFreeze = __state.sinceFreeze + dt
	if __state.flags.animations and __state.sinceFreeze >= 0.5 then
		__state.sinceFreeze = 0
		for animator in pairs(__state.animators) do
			if animator.Parent then freeze(animator) else __state.animators[animator] = nil end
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
__state.gui, __state.ringGui = screen("CuteBoostUI", 100), screen("CuteBoostRing", 90)
__state.ringGui.IgnoreGuiInset = true
pcall(function() __state.ringGui.ScreenInsets = Enum.ScreenInsets.None end) -- true screen center on notched phones

__state.painters = {} -- every closure that applies theme, language and state
local function painter(fn) table.insert(__state.painters, fn) end
local function colors() return __state.THEMES[__state.themeName] end
local function muted() return colors().text:Lerp(colors().card, 0.38) end
local function T(key)
	local language = __state.TEXT[__state.lang] or __state.TEXT.en
	local value = language[key]
	if value == nil then value = __state.TEXT.en[key] end
	if value == nil then return tostring(key) end
	return value
end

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
		__state.TweenService:Create(press, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)
	return obj
end
local function paint(obj, on)
	local c = colors()
	obj.BackgroundColor3 = on and c.active or c.button
	obj.TextColor3 = on and c.activeText or c.text
end

---------------------------------------------------------------- icon
__state.icons, __state.iconRun, __state.iconLog = {}, 0, {}
local function makeIcon(parent, x, y, size)
	local image = box("ImageLabel", parent, x, y, size, size)
	image.BackgroundTransparency = 1
	round(image)
	local fallback = label(image, 0, 0, size, size)
	fallback.Text, fallback.TextScaled = "◆", true
	fallback.TextXAlignment = Enum.TextXAlignment.Center
	table.insert(__state.icons, { image, fallback })
	return image
end
local function showIcon(image)
	for _, pair in ipairs(__state.icons) do
		pair[1].Image = image
		pair[2].Visible = image == ""
	end
end
__state.probe = make("ImageLabel", __state.gui, {
	Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, ImageTransparency = 0.99 })
local function setIcons()
	__state.iconRun = __state.iconRun + 1
	local run, id = __state.iconRun, __state.iconId
	showIcon("")
	__state.iconLog = {}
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
				__state.probe.Image = image
				for _ = 1, 25 do
					task.wait(0.2)
					if run ~= __state.iconRun or not __state.alive then return end
					if __state.probe.IsLoaded then
						showIcon(image)
						return
					end
				end
			end
			table.insert(__state.iconLog, "source " .. i .. ": " .. (ok2 and "did not load" or tostring(image)))
		end
	end)
end

---------------------------------------------------------------- window frame
__state.window = box("Frame", __state.gui, 80, 20, __state.WIDTH, __state.HEIGHT, 16)
__state.window.Active, __state.window.Visible = true, false
outline(__state.window)
painter(function() __state.window.BackgroundColor3 = colors().bg end)
__state.scaler = make("UIScale", __state.window, {})

__state.side = box("Frame", __state.window, 10, 10, 150, __state.HEIGHT - 20, 12)
outline(__state.side)
painter(function() __state.side.BackgroundColor3 = colors().card end)
makeIcon(__state.side, 10, 12, 34)
__state.brand = label(__state.side, 50, 12, 94, 34, 14, true)
__state.brand.Active = true
painter(function() __state.brand.Text = T("title") end)
__state.version = label(__state.side, 12, __state.HEIGHT - 46, 126, 18, 10, false, true)
__state.version.Text = "v" .. tostring(__state.VERSION or 23)

__state.heading = label(__state.window, 176, 12, 380, 22, 18, true)
__state.subtitle = label(__state.window, 176, 34, 380, 18, 11, false, true)
__state.heading.Active = true
__state.minimize = button(__state.window, __state.WIDTH - 76, 16, 30, 30, 9)
__state.close = button(__state.window, __state.WIDTH - 40, 16, 30, 30, 9)
__state.minimize.Text, __state.close.Text = "–", "✕"
painter(function() paint(__state.minimize) paint(__state.close) end)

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
__state.navs, __state.pages = {}, {}
__state.page = 1
for i, id in ipairs(__state.PAGE_IDS) do
	local nav = button(__state.side, 8, 62 + (i - 1) * 44, 134, 38)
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
		local c, on = colors(), i == __state.page
		nav.BackgroundColor3 = on and c.button or c.card
		mark.BackgroundColor3, mark.Visible = c.active, on
		name.Text, name.TextColor3 = T("tabs")[i], on and c.text or muted()
		local tone = on and c.active or muted()
		for _, piece in ipairs(fills) do piece.BackgroundColor3 = tone end
		for _, stroke in ipairs(strokes) do stroke.Color = tone end
	end)
	local frame = make("ScrollingFrame", __state.window, {
		Position = UDim2.fromOffset(172, 60), Size = UDim2.fromOffset(478, __state.HEIGHT - 70),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
		CanvasSize = UDim2.fromOffset(0, 0), Visible = false,
	})
	__state.navs[i], __state.pages[id] = nav, { frame = frame, y = 0, glyph = glyph }
end

---------------------------------------------------------------- components
__state.ROW = 466
local function section(p, key)
	local caption = label(p.frame, 6, p.y, __state.ROW - 12, 18, 11, true, true)
	painter(function() caption.Text = string.upper(T(key)) end)
	if string.upper(T(key)) ~= T(key) and __state.lang == "vn" then
		painter(function() caption.Text = T(key) end)
	end
	local card = box("Frame", p.frame, 1, p.y + 22, __state.ROW, 0, 12)
	outline(card)
	painter(function() card.BackgroundColor3 = colors().card end)
	return { page = p, card = card, top = p.y + 22, h = 0 }
end
local function grow(sec, height)
	sec.h = sec.h + height
	sec.card.Size = UDim2.fromOffset(__state.ROW, sec.h)
	sec.page.y = sec.top + sec.h + 14
	sec.page.frame.CanvasSize = UDim2.fromOffset(0, sec.page.y)
end
local function row(sec, height)
	local holder = box("Frame", sec.card, 0, sec.h, __state.ROW, height)
	holder.BackgroundTransparency = 1
	if sec.h > 0 then
		local line = box("Frame", holder, 14, 0, __state.ROW - 28, 1, 0)
		painter(function() line.BackgroundColor3 = colors().border line.BackgroundTransparency = 0.5 end)
	end
	grow(sec, height)
	return holder
end
-- A row with a name and a one-line explanation on the left.
local function titled(sec, key, room)
	local holder = row(sec, 52)
	local name = label(holder, 14, 8, __state.ROW - room - 24, 18, 13, true)
	local about = label(holder, 14, 27, __state.ROW - room - 24, 18, 11, false, true)
	painter(function()
		local item = T(key)
		name.Text, about.Text = item[1], item[2] or ""
	end)
	return holder
end
local function switch(sec, key, get, onClick)
	local holder = titled(sec, key, 70)
	local track = button(holder, __state.ROW - 60, 14, 46, 24, 12)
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
	local control = button(holder, __state.ROW - 146, 10, 132, 32, 9)
	painter(function()
		control.Text = text()
		paint(control)
	end)
	connect(control.Activated, onClick)
	return control
end
__state.activeSlider = nil
local function slider(sec, key, low, high, stepSize, get, set, format)
	local holder = row(sec, 56)
	local name = label(holder, 14, 8, 300, 18, 13, true)
	local value = label(holder, __state.ROW - 114, 8, 100, 18, 13, true)
	value.TextXAlignment = Enum.TextXAlignment.Right
	local track = button(holder, 16, 36, __state.ROW - 32, 8, 4)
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
			__state.activeSlider = self
			self.drag(input.Position.X)
		end
	end)
end

---------------------------------------------------------------- state and actions
__state.misc = { noclip = false, speed = false, jump = false, speedValue = 32, jumpValue = 80 }
__state.statusKind, __state.statusValue = "ready", ""
__state.confirming, __state.deleting, __state.capturing, __state.cap = false, false, false, 0
__state.originalCap, __state.effectRows = nil, {}
__state.bright, __state.glowRange = 0, 0
__state.originalExposure, __state.glow = nil
__state.shape, __state.tint, __state.thick, __state.spin, __state.hudOn = 1, 1, 2, true, false
__state.follow = false
__state.SHAPES = { "Cyber", "Circle", "Cross", "Dot" }
__state.TINTS = {
	{ "Yellow", __state.YELLOW }, { "Cyan", Color3.fromRGB(0, 229, 255) },
	{ "Red", Color3.fromRGB(255, 60, 80) }, { "Green", Color3.fromRGB(70, 255, 130) },
}

local function refresh()
	for _, fn in ipairs(__state.painters) do fn() end
end
local function setStatus(kind, value)
	__state.statusKind, __state.statusValue = kind, value or ""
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
	__state.scaler.Scale = fit * __state.userScale
end
local function changed()
	applyScale()
	saveConfig()
	refresh()
end
local function raise(n)
	__state.auto = false
	local any = false
	for _, f in ipairs(__state.FLAGS) do
		if n >= f[2] and not __state.flags[f[1]] then __state.flags[f[1]], any = true, true end
	end
	if any then applyFlags() else setStatus("locked") end
end
local function onOff(value) return value and T("on") or T("offword") end

local function applyBright()
	if __state.bright ~= 0 then
		__state.originalExposure = __state.originalExposure or __state.Lighting.ExposureCompensation
		__state.Lighting.ExposureCompensation = __state.originalExposure + __state.bright
	elseif __state.originalExposure then
		__state.Lighting.ExposureCompensation = __state.originalExposure
		__state.originalExposure = nil
	end
end
local function applyGlow()
	local character = __state.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if __state.glowRange <= 0 or not root then
		if __state.glow then __state.glow:Destroy() __state.glow = nil end
		return
	end
	if not __state.glow or __state.glow.Parent ~= root then
		if __state.glow then __state.glow:Destroy() end
		__state.glow = make("PointLight", root, { Name = "CuteBoostGlow", Brightness = 2 })
	end
	__state.glow.Range = __state.glowRange
end
connect(__state.LocalPlayer.CharacterAdded, function()
	task.delay(1, function() if __state.alive then applyGlow() end end)
end)

-- crosshair and own FPS/ping panel
__state.ring = make("Frame", __state.ringGui, {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1, Visible = false,
})
corner(__state.ring)
round(__state.ring)
__state.ringStroke = make("UIStroke", __state.ring, { Color = __state.YELLOW, Thickness = 2 })
local function bar(x, y)
	return make("Frame", __state.ring, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), BorderSizePixel = 0 })
end
__state.ticks = { bar(0.5, 0), bar(0.5, 1), bar(0, 0.5), bar(1, 0.5) }
__state.dot = bar(0.5, 0.5)
corner(__state.dot)
round(__state.dot)
__state.hud = box("TextLabel", __state.ringGui, 0, 70, 178, 30)
__state.hud.Position, __state.hud.Visible, __state.hud.Text = UDim2.new(1, -190, 0, 70), false, ""
__state.hud.Font, __state.hud.TextSize = Enum.Font.Code, 14
__state.hud.BackgroundColor3, __state.hud.TextColor3 = Color3.fromRGB(6, 10, 16), Color3.fromRGB(0, 229, 255)
local function drawRing()
	local name, color = __state.SHAPES[__state.shape], __state.TINTS[__state.tint][2]
	__state.ring.Visible, __state.ring.Size = __state.ringOn, UDim2.fromOffset(__state.ringSize, __state.ringSize)
	__state.ringStroke.Color, __state.ringStroke.Thickness = color, __state.thick
	__state.ringStroke.Enabled = name == "Cyber" or name == "Circle"
	for i, tick in ipairs(__state.ticks) do
		tick.Visible = name == "Cyber" or name == "Cross"
		local length = math.max(8, __state.ringSize * (name == "Cross" and 0.35 or 0.12))
		tick.Size = i <= 2 and UDim2.fromOffset(__state.thick + 1, length) or UDim2.fromOffset(length, __state.thick + 1)
		tick.BackgroundColor3 = color
	end
	__state.dot.Visible = name == "Cyber" or name == "Dot"
	__state.dot.Size = UDim2.fromOffset(__state.thick * 2 + 2, __state.thick * 2 + 2)
	__state.dot.BackgroundColor3 = color
	if not (__state.spin and name == "Cyber") then __state.ring.Rotation = 0 end
	__state.hud.Visible = __state.hudOn
end
painter(drawRing)
connect(__state.RunService.RenderStepped, function(dt)
	if __state.ringOn and __state.follow then
		local mouse = __state.UserInputService:GetMouseLocation()
		__state.ring.Position = UDim2.fromOffset(mouse.X, mouse.Y)
	end
	if __state.ringOn and __state.spin and __state.shape == 1 then __state.ring.Rotation = (__state.ring.Rotation + dt * 60) % 360 end
end)

---------------------------------------------------------------- Boost page
__state.boost = __state.pages.boost
__state.modeSection = section(__state.boost, "secMode")
do
	local holder = row(__state.modeSection, 108)
	for n = 0, __state.MAXLEVEL do
		local tile = button(holder, 12 + n * 112, 12, 106, 52, 10)
		tile.Font, tile.TextSize = Enum.Font.GothamBold, 15
		painter(function()
			tile.Text = T("modes")[n]
			paint(tile, currentLevel() == n)
		end)
		connect(tile.Activated, function() raise(n) end)
	end
	local about = label(holder, 14, 72, __state.ROW - 28, 28, 11, false, true)
	painter(function()
		local level = currentLevel()
		about.Text = tostring(level and T("info")[level] or T("customMix")) .. "\n" .. tostring(T(__state.statusKind)) .. tostring(__state.statusValue or "")
	end)
end
__state.perf = section(__state.boost, "secPerf")
__state.fpsValue = nil
do
	local holder = titled(__state.perf, "fpsNow", 140)
	__state.fpsValue = label(holder, __state.ROW - 114, 10, 100, 32, 22, true)
	__state.fpsValue.TextXAlignment, __state.fpsValue.Text = Enum.TextXAlignment.Right, "--"
end
local function setCap(value)
	if type(setfpscap) ~= "function" then
		__state.statusKind, __state.statusValue = "unsupported", ""
		return
	end
	if __state.originalCap == nil then
		local ok2, current = pcall(function() return getfpscap() end)
		__state.originalCap = ok2 and current or 60
	end
	__state.cap = value
	pcall(setfpscap, __state.cap == 0 and __state.originalCap or __state.cap)
end
slider(__state.perf, "cap", 0, 240, 15, function() return __state.cap end, setCap,
	function(v) return v == 0 and T("offword") or tostring(v) end)
__state.lowSamples = 0
switch(__state.perf, "auto", function() return __state.auto end, function()
	__state.auto, __state.lowSamples = not __state.auto, 0
	changed()
end)
switch(__state.perf, "black", function() return __state.black end, function()
	if pcall(function() __state.RunService:Set3dRenderingEnabled(__state.black) end) then
		__state.black = not __state.black
		refresh()
	else
		setStatus("unsupported")
	end
end)

---------------------------------------------------------------- Effects page
__state.effects = __state.pages.effects
__state.tools = section(__state.effects, "secTools")
__state.listSection, __state.rebuildList = nil
action(__state.tools, "rescan", function() return T("scanBtn") end, function()
	__state.foundNames, __state.foundCount = {}, 0
	for _, obj in ipairs(workspace:GetDescendants()) do noteEffect(obj) end
	__state.rebuildList()
end)
action(__state.tools, "hideAll", function() return T("hideAllBtn") end, function()
	for name in pairs(__state.foundNames) do __state.hiddenNames[name] = true end
	applyFlags()
end)
action(__state.tools, "showAll", function() return T("showAllBtn") end, function()
	__state.hiddenNames = {}
	applyFlags()
end)
action(__state.tools, "delete", function() return __state.confirming and T("confirm") or T("deleteBtn") end, function()
	if __state.deleting then return end
	if not __state.confirming then
		__state.confirming = true
		refresh()
		task.delay(3, function()
			if __state.alive then
				__state.confirming = false
				refresh()
			end
		end)
		return
	end
	__state.confirming, __state.deleting = false, true
	setStatus("working")
	local count = 0
	sweep(function(obj)
		local remove = isEffect(obj) or obj:IsA("Decal")
		if obj:IsA("Accessory") then
			local owner = ownerOf(obj)
			remove = owner ~= nil and owner ~= __state.LocalPlayer
		end
		if remove and pcall(function() obj:Destroy() end) then
			__state.saved[obj] = nil
			count = count + 1
		end
	end, function()
		__state.deleting = false
		setStatus("deleted", tostring(count))
	end)
end)
__state.listSection = section(__state.effects, "secFound")
__state.empty = titled(__state.listSection, "none", 0)

__state.rebuildList = function()
	__state.listDirty = false
	for name in pairs(__state.hiddenNames) do
		if not __state.foundNames[name] then __state.foundNames[name], __state.foundCount = true, __state.foundCount + 1 end
	end
	local names = {}
	for name in pairs(__state.foundNames) do table.insert(names, name) end
	table.sort(names)
	for _, entry in pairs(__state.effectRows) do entry.holder.Visible = false end
	for i, name in ipairs(names) do
		local entry = __state.effectRows[name]
		if not entry then
			local holder = box("Frame", __state.listSection.card, 0, 0, __state.ROW, 40)
			holder.BackgroundTransparency = 1
			local text = label(holder, 14, 0, __state.ROW - 130, 40, 13)
			text.Text, text.TextColor3 = name, colors().text
			local control = button(holder, __state.ROW - 106, 6, 92, 28, 8)
			entry = { holder = holder, control = control }
			__state.effectRows[name] = entry
			painter(function()
				control.Text = __state.hiddenNames[name] and T("hiddenBtn") or T("hideBtn")
				paint(control, __state.hiddenNames[name] == true)
			end)
			connect(control.Activated, function()
				__state.hiddenNames[name] = not __state.hiddenNames[name] or nil
				applyFlags()
			end)
		end
		entry.holder.Visible = true
		entry.holder.Position = UDim2.fromOffset(0, (i - 1) * 40)
	end
	__state.empty.Visible = #names == 0
	__state.listSection.h = 0
	grow(__state.listSection, math.max(52, #names * 40))
	refresh()
end

---------------------------------------------------------------- Switches page
local function flagSwitch(sec, key)
	switch(sec, key, function() return __state.flags[key] end, function()
		__state.auto = false
		if __state.flags[key] then
			setStatus("locked")
			return
		end
		__state.flags[key] = true
		applyFlags()
	end)
end
__state.switches = __state.pages.switches
__state.all = section(__state.switches, "secQuick")
action(__state.all, "selectAll", function() return T("selectAllBtn") end, function() raise(__state.MAXLEVEL) end)
for _, group in ipairs({
	{ "secLight", { "gray", "sky", "screen", "shadows", "lights" } },
	{ "secFx", { "particles", "animations" } },
	{ "secWorld", { "textures", "decor", "guis", "quality" } },
	{ "secPlayers", { "accessories", "players" } },
}) do
	local sec = section(__state.switches, group[1])
	for _, key in ipairs(group[2]) do flagSwitch(sec, key) end
end

---------------------------------------------------------------- PvP page
__state.pvp = __state.pages.pvp
__state.cross = section(__state.pvp, "secCross")
switch(__state.cross, "ring", function() return __state.ringOn end, function()
	__state.ringOn = not __state.ringOn
	changed()
end)
switch(__state.cross, "follow", function() return __state.follow end, function()
	__state.follow = not __state.follow
	if not __state.follow then __state.ring.Position = UDim2.fromScale(0.5, 0.5) end
	refresh()
end)
action(__state.cross, "shape", function() return __state.SHAPES[__state.shape] end, function()
	__state.shape = __state.shape % #__state.SHAPES + 1
	refresh()
end)
action(__state.cross, "tint", function() return __state.TINTS[__state.tint][1] end, function()
	__state.tint = __state.tint % #__state.TINTS + 1
	refresh()
end)
slider(__state.cross, "ringSize", 40, 600, 10, function() return __state.ringSize end, function(v) __state.ringSize = v drawRing() end)
slider(__state.cross, "thick", 1, 8, 1, function() return __state.thick end, function(v) __state.thick = v drawRing() end)
switch(__state.cross, "spin", function() return __state.spin end, function()
	__state.spin = not __state.spin
	refresh()
end)
local info = section(__state.pvp, "secInfo")
switch(info, "hud", function() return __state.hudOn end, function()
	__state.hudOn = not __state.hudOn
	refresh()
end)
action(info, "pvpFast", function() return T("run") end, function() raise(__state.MAXLEVEL) end)

-- Local attack-range visualizer. This is a client-side indicator, not a server hitbox.
__state.attackRange, __state.rangeDisc = 30, nil
__state.autoAttackEnabled = false
__state.rangeSection = section(__state.pvp, "secInfo")
slider(__state.rangeSection, "attackRange", 10, 100, 5,
	function() return __state.attackRange end,
	function(v) __state.attackRange = v end,
	function(v) return tostring(v) .. " studs" end)
switch(__state.rangeSection, "autoAttack", function() return __state.autoAttackEnabled end, function()
	__state.autoAttackEnabled = not __state.autoAttackEnabled
	refresh()
end)
do
	local rangeLabel = label(__state.rangeSection.card, 14, __state.rangeSection.h, __state.ROW - 28, 22, 11, false, true)
	rangeLabel.Text = "Attack range indicator (visual only)"
	grow(__state.rangeSection, 24)
	__state.rangeDisc = Instance.new("Part")
	__state.rangeDisc.Name = "CuteBoostAttackRange"
	__state.rangeDisc.Shape = Enum.PartType.Cylinder
	__state.rangeDisc.Anchored = true
	__state.rangeDisc.CanCollide = false
	__state.rangeDisc.CanTouch = false
	__state.rangeDisc.CanQuery = false
	__state.rangeDisc.Material = Enum.Material.Neon
	__state.rangeDisc.Transparency = __state.autoAttackEnabled and 0.88 or 1
	__state.rangeDisc.Color = __state.YELLOW
	__state.rangeDisc.Size = Vector3.new(0.12, __state.attackRange * 2, __state.attackRange * 2)
	__state.rangeDisc.Parent = workspace
	connect(__state.RunService.RenderStepped, function()
		local character = __state.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			__state.rangeDisc.Size = Vector3.new(0.12, __state.attackRange * 2, __state.attackRange * 2)
			__state.rangeDisc.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
			__state.rangeDisc.Transparency = __state.autoAttackEnabled and 0.88 or 1
		else
			__state.rangeDisc.Transparency = 1
		end
	end)
end

-- Entity scan: players and NPC models with living Humanoids inside the yellow range.
-- Uses the equipped Tool's normal activation; game/server weapon rules still apply.
__state.autoAimEnabled, __state.autoLockEnabled = false, false
__state.aimLine = Instance.new("Part")
__state.aimLine.Name = "CuteBoostAimGuide"
__state.aimLine.Anchored, __state.aimLine.CanCollide, __state.aimLine.CanTouch, __state.aimLine.CanQuery = true, false, false, false
__state.aimLine.Material, __state.aimLine.Color, __state.aimLine.Transparency = Enum.Material.Neon, Color3.fromRGB(80, 220, 255), 0.12
__state.aimLine.Size = Vector3.new(0.08, 0.08, 1)
__state.aimLine.Parent = workspace
__state.currentAimTarget = nil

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
	local bestModel, bestRoot, bestDistance = nil, nil, __state.attackRange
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

switch(__state.rangeSection, "autoAim", function() return __state.autoAimEnabled end, function()
	__state.autoAimEnabled = not __state.autoAimEnabled
	if not __state.autoAimEnabled then __state.currentAimTarget = nil end
	refresh()
end)
switch(__state.rangeSection, "autoLock", function() return __state.autoLockEnabled end, function()
	__state.autoLockEnabled = not __state.autoLockEnabled
	refresh()
end)

do
	local attackElapsed = 0
	connect(__state.RunService.Heartbeat, function(dt)
		if not __state.autoAttackEnabled then return end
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
					and (targetRoot.Position - origin.Position).Magnitude <= __state.attackRange then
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
		if not camera then __state.aimLine.Transparency = 1 return end
		local targetModel, targetRoot
		if __state.autoLockEnabled then
			targetModel, targetRoot = findNearestTarget(true)
		elseif __state.autoAimEnabled then
			targetModel, targetRoot = findNearestTarget(false)
		end
		__state.currentAimTarget = targetModel
		if targetRoot and (__state.autoAimEnabled or __state.autoLockEnabled) then
			local origin = camera.CFrame.Position
			local destination = targetRoot.Position
			local delta = destination - origin
			__state.aimLine.Size = Vector3.new(0.08, 0.08, math.max(delta.Magnitude, 0.1))
			__state.aimLine.CFrame = CFrame.lookAt(origin, destination) * CFrame.new(0, 0, -delta.Magnitude / 2)
			__state.aimLine.Transparency = 0.12
			local desired = CFrame.lookAt(origin, destination)
			if __state.autoLockEnabled then
				camera.CFrame = desired
			elseif __state.autoAimEnabled then
				camera.CFrame = camera.CFrame:Lerp(desired, math.clamp(dt * 8, 0, 1))
			end
		else
			__state.aimLine.Transparency = 1
		end
	end)
end

-- Keep teleport speed in its own section above the roster so it cannot overlap player rows.
__state.teleportTweenSpeed = 150
__state.teleportSection = section(__state.pvp, "secTeleport")
slider(__state.teleportSection, "teleportSpeed", 100, 250, 5,
	function() return __state.teleportTweenSpeed end,
	function(v) __state.teleportTweenSpeed = v end,
	function(v) return tostring(v) end)

-- Player roster: headshot, display name, username, and a per-player teleport action.
__state.playerRows, __state.playerSection = {}, section(__state.pvp, "secList")
__state.playerBaseHeight = __state.playerSection.h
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
	local duration = math.max(distance / __state.teleportTweenSpeed, 0.08)
	local tween = __state.RealTweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ CFrame = destination })
	tween:Play()
end
local function rebuildPlayerList()
	for _, entry in pairs(__state.playerRows) do
		entry.holder:Destroy()
	end
	table.clear(__state.playerRows)
	__state.playerSection.h = __state.playerBaseHeight
	local roster = __state.Players:GetPlayers()
	table.sort(roster, function(a, b)
		return string.lower(a.DisplayName) < string.lower(b.DisplayName)
	end)
	for index, other in ipairs(roster) do
		local holder = box("Frame", __state.playerSection.card, 0, __state.playerBaseHeight + (index - 1) * 48, __state.ROW, 48)
		holder.BackgroundTransparency = 1
		local avatar = box("ImageLabel", holder, 12, 6, 36, 36, 18)
		avatar.BackgroundColor3 = colors().button
		avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(other.UserId) .. "&w=150&h=150"
		local playerName = label(holder, 58, 5, __state.ROW - 190, 19, 12, true)
		playerName.Text = other.DisplayName
		local username = label(holder, 58, 24, __state.ROW - 190, 17, 10, false, true)
		username.Text = "@" .. other.Name
		local tp = button(holder, __state.ROW - 112, 8, 98, 30, 8)
		tp.Text = "Teleport"
		paint(tp)
		connect(tp.Activated, function() teleportToPlayer(other) end)
		__state.playerRows[other] = { holder = holder }
	end
	local totalHeight = math.max(48, #roster * 48)
	grow(__state.playerSection, totalHeight)
end
rebuildPlayerList()
connect(__state.Players.PlayerAdded, rebuildPlayerList)
connect(__state.Players.PlayerRemoving, rebuildPlayerList)

---------------------------------------------------------------- Player page
__state.speedOriginal, __state.jumpOriginal, __state.collideOriginal = {}, {}, {}
local function restoreSpeed()
	for h, value in pairs(__state.speedOriginal) do
		pcall(function() h.WalkSpeed = value end)
		__state.speedOriginal[h] = nil
	end
end
local function restoreJump()
	for h, value in pairs(__state.jumpOriginal) do
		pcall(function() h.UseJumpPower, h.JumpPower = value[1], value[2] end)
		__state.jumpOriginal[h] = nil
	end
end
local function restoreCollide()
	for part in pairs(__state.collideOriginal) do
		pcall(function() part.CanCollide = true end)
		__state.collideOriginal[part] = nil
	end
end
__state.player = __state.pages.player
__state.move = section(__state.player, "secMove")
switch(__state.move, "speed", function() return __state.misc.speed end, function()
	__state.misc.speed = not __state.misc.speed
	if not __state.misc.speed then restoreSpeed() end
	refresh()
end)
slider(__state.move, "speedValue", 16, 200, 2, function() return __state.misc.speedValue end, function(v) __state.misc.speedValue = v end)
switch(__state.move, "jump", function() return __state.misc.jump end, function()
	__state.misc.jump = not __state.misc.jump
	if not __state.misc.jump then restoreJump() end
	refresh()
end)
slider(__state.move, "jumpValue", 50, 300, 5, function() return __state.misc.jumpValue end, function(v) __state.misc.jumpValue = v end)
switch(__state.move, "noclip", function() return __state.misc.noclip end, function()
	__state.misc.noclip = not __state.misc.noclip
	if not __state.misc.noclip then restoreCollide() end
	refresh()
end)

__state.waterWalkEnabled, __state.removeLavaEnabled = false, false
__state.waterPlatform, __state.lavaOriginal = nil, {}
__state.worldSection = section(__state.player, "secWorld")
switch(__state.worldSection, "walkWater", function() return __state.waterWalkEnabled end, function()
	__state.waterWalkEnabled = not __state.waterWalkEnabled
	if not __state.waterWalkEnabled and __state.waterPlatform then __state.waterPlatform:Destroy() __state.waterPlatform = nil end
	refresh()
end)
switch(__state.worldSection, "removeLava", function() return __state.removeLavaEnabled end, function()
	__state.removeLavaEnabled = not __state.removeLavaEnabled
	if not __state.removeLavaEnabled then
		for part, state in pairs(__state.lavaOriginal) do
			if part and part.Parent then pcall(function() part.LocalTransparencyModifier = state.transparency part.CanCollide = state.collide end) end
		end
		table.clear(__state.lavaOriginal)
	end
	refresh()
end)

local function isLavaPart(obj)
	if not obj:IsA("BasePart") then return false end
	local n = string.lower(obj.Name)
	return string.find(n, "lava", 1, true) ~= nil or string.find(n, "molten", 1, true) ~= nil
end
__state.lavaScanElapsed = 0
local function updateWorldHelpers(dt)
	local character = __state.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if __state.waterWalkEnabled and root then
		if not __state.waterPlatform or not __state.waterPlatform.Parent then
			__state.waterPlatform = Instance.new("Part")
			__state.waterPlatform.Name = "CuteBoostWaterWalk"
			__state.waterPlatform.Anchored = true
			__state.waterPlatform.Size = Vector3.new(12, 0.5, 12)
			__state.waterPlatform.Transparency = 0.35
			__state.waterPlatform.Material = Enum.Material.ForceField
			__state.waterPlatform.Color = Color3.fromRGB(80, 190, 255)
			__state.waterPlatform.CanCollide = true
			__state.waterPlatform.CanTouch = false
			__state.waterPlatform.CanQuery = false
			__state.waterPlatform.Parent = workspace
		end
		__state.waterPlatform.CFrame = CFrame.new(root.Position.X, root.Position.Y - 4, root.Position.Z)
	elseif __state.waterPlatform then
		__state.waterPlatform:Destroy()
		__state.waterPlatform = nil
	end
	if __state.removeLavaEnabled then
		__state.lavaScanElapsed = __state.lavaScanElapsed + (dt or 0)
		if __state.lavaScanElapsed >= 1 then
			__state.lavaScanElapsed = 0
			for _, obj in ipairs(workspace:GetDescendants()) do
				if isLavaPart(obj) and not __state.lavaOriginal[obj] then
					__state.lavaOriginal[obj] = { transparency = obj.LocalTransparencyModifier, collide = obj.CanCollide }
					obj.LocalTransparencyModifier = 1
					obj.CanCollide = false
				end
			end
		end
	else
		__state.lavaScanElapsed = 0
	end
end
connect(__state.RunService.Heartbeat, updateWorldHelpers)
connect(workspace.DescendantAdded, function(obj)
	if __state.removeLavaEnabled and isLavaPart(obj) and not __state.lavaOriginal[obj] then
		__state.lavaOriginal[obj] = { transparency = obj.LocalTransparencyModifier, collide = obj.CanCollide }
		obj.LocalTransparencyModifier = 1
		obj.CanCollide = false
	end
end)

__state.view = section(__state.player, "secView")
slider(__state.view, "bright", -3, 3, 0.25, function() return __state.bright end, function(v) __state.bright = v applyBright() end,
	function(v) return string.format("%+.2f", v) end)
slider(__state.view, "glow", 0, 60, 2, function() return __state.glowRange end, function(v) __state.glowRange = v applyGlow() end)

__state.partsOf, __state.parts, __state.age = nil, {}, 0
connect(__state.RunService.Stepped, function()
	local character = __state.LocalPlayer.Character
	if not character then return end
	if __state.misc.noclip then
		__state.age = __state.age + 1
		if character ~= __state.partsOf or __state.age >= 30 then
			__state.partsOf, __state.parts, __state.age = character, {}, 0
			for _, p in ipairs(character:GetDescendants()) do
				if p:IsA("BasePart") then table.insert(__state.parts, p) end
			end
		end
		for _, p in ipairs(__state.parts) do
			if p.CanCollide then
				__state.collideOriginal[p] = true
				p.CanCollide = false
			end
		end
	end
end)

local function applyMovement()
	local character = __state.LocalPlayer.Character
	local h = character and character:FindFirstChildOfClass("Humanoid")
	if not h then return end
	if __state.misc.speed then
		__state.speedOriginal[h] = __state.speedOriginal[h] or h.WalkSpeed
		if h.WalkSpeed ~= __state.misc.speedValue then h.WalkSpeed = __state.misc.speedValue end
	end
	if __state.misc.jump then
		__state.jumpOriginal[h] = __state.jumpOriginal[h] or { h.UseJumpPower, h.JumpPower }
		if not h.UseJumpPower then h.UseJumpPower = true end
		if h.JumpPower ~= __state.misc.jumpValue then h.JumpPower = __state.misc.jumpValue end
	end
end
-- Heartbeat is sufficient for character property maintenance; avoid three
-- redundant callbacks per frame.
connect(__state.RunService.Heartbeat, applyMovement)

---------------------------------------------------------------- Server page
__state.serverPage = __state.pages.server
__state.serverStatus, __state.serverDetail, __state.busy, __state.playerLimit = "ready", "", false, 6
local function setServer(kind, detail)
	__state.serverStatus, __state.serverDetail = kind, detail or ""
	refresh()
end

__state.spare, __state.tries = {}, 0 -- other candidates from the last hop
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
		__state.spare = {} -- another server of the same place would be refused too
		setServer("restricted")
		return
	end
	local nextServer = table.remove(__state.spare)
	if nextServer and __state.tries < 3 then
		__state.tries = __state.tries + 1
		task.delay(1, function() if __state.alive then teleport(nextServer.id) end end)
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
		__state.data = data
		if not ok2 or type(__state.data) ~= "table" or type(__state.data.data) ~= "table" then
			if #found > 0 then break end
			local text = tostring(__state.data)
			if type(__state.data) == "table" and __state.data.errors then text = "429" end
			return nil, text:find("429") and "limited" or "failed"
		end
		for _, server in ipairs(__state.data.data) do
			if type(server.id) == "string" and server.id ~= game.JobId and type(server.playing) == "number"
				and server.playing < (server.maxPlayers or 0) then
				table.insert(found, server)
			end
		end
		cursor = __state.data.nextPageCursor
		if type(cursor) ~= "string" then break end
	end
	return found
end

local function hop(choose)
	if __state.busy then return end
	__state.busy = true
	setServer("searching")
	task.spawn(function()
		local list, problem = fetchServers()
		__state.busy = false
		if not __state.alive then return end
		if not list then
			setServer(problem)
			return
		end
		local pick = choose(list)
		__state.spare, __state.tries = {}, 0
		for _, server in ipairs(list) do
			if pick and server ~= pick and server.playing < (server.maxPlayers or 0) - 1 then
				table.insert(__state.spare, server)
			end
		end
		if pick then teleport(pick.id) else setServer("noServer") end
	end)
end

__state.here = section(__state.serverPage, "secThis")
do
	local holder = titled(__state.here, "gameName", 260)
	local value = label(holder, __state.ROW - 274, 10, 260, 32, 13, true)
	value.TextXAlignment, value.Text = Enum.TextXAlignment.Right, "..."
	task.spawn(function()
		local ok2, data = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		value.Text = ok2 and type(data) == "table" and tostring(data.Name) or "?"
	end)
end
action(__state.here, "jobid", function() return T("copy") end, function()
	if game.JobId == "" then
		setServer("noId")
		return
	end
	local copied = type(setclipboard) == "function" and pcall(setclipboard, game.JobId)
	print("[AutoBoost] JobId: " .. game.JobId)
	setServer(copied and "copied" or "unsupported")
end)
do
	local holder = row(__state.here, 62)
	local idText = label(holder, 14, 6, __state.ROW - 28, 24, 12)
	idText.Font, idText.Text = Enum.Font.Code, game.JobId ~= "" and game.JobId or "-"
	local about = label(holder, 14, 34, __state.ROW - 28, 20, 11, false, true)
	painter(function() about.Text = T(__state.serverStatus) .. tostring(__state.serverDetail or "") end)
end

-- A plain list inside the menu, like the game's own leaderboard.
do
	local listCard = section(__state.serverPage, "secList")
	local holder = row(listCard, 96)
	local names = label(holder, 14, 8, __state.ROW - 28, 80, 12)
	names.TextYAlignment = Enum.TextYAlignment.Top
	painter(function()
		local all, shown = __state.Players:GetPlayers(), {}
		for i = 1, math.min(#all, 30) do shown[i] = tostring(all[i].DisplayName) end
		names.Text = #all .. ": " .. table.concat(shown, ", ") .. (#all > 30 and " ..." or "")
	end)
end

__state.joinSection = section(__state.serverPage, "secJoin")
__state.idBox = nil
do
	local holder = row(__state.joinSection, 52)
	__state.idBox = box("TextBox", holder, 14, 10, __state.ROW - 28, 32, 9)
	__state.idBox.Font, __state.idBox.TextSize, __state.idBox.Text = Enum.Font.Code, 12, ""
	__state.idBox.ClearTextOnFocus = false
	painter(function()
		paint(__state.idBox)
		__state.idBox.PlaceholderText = T("idHint")
	end)
end
action(__state.joinSection, "joinId", function() return T("joinBtn") end, function()
	local id = __state.idBox.Text:match("%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x")
	if id then teleport(id) else setServer("badId") end
end)

__state.hopSection = section(__state.serverPage, "secHop")
action(__state.hopSection, "rejoin", function() return T("goBtn") end, function()
	-- Alone in a server it closes when you leave, so ask for any server instead.
	teleport(#__state.Players:GetPlayers() > 1 and game.JobId ~= "" and game.JobId or nil)
end)
action(__state.hopSection, "random", function() return T("goBtn") end, function()
	hop(function(list) return list[#list > 0 and math.random(#list) or 1] end)
end)
action(__state.hopSection, "lowest", function() return T("goBtn") end, function()
	hop(function(list)
		local best
		for _, server in ipairs(list) do
			if server.playing > 0 and (not best or server.playing < best.playing) then best = server end
		end
		return best
	end)
end)
action(__state.hopSection, "under", function() return T("goBtn") end, function()
	hop(function(list)
		local quiet = {}
		for _, server in ipairs(list) do
			if server.playing > 0 and server.playing < __state.playerLimit then table.insert(quiet, server) end
		end
		return quiet[#quiet > 0 and math.random(#quiet) or 1]
	end)
end)
-- Queues the saved copy of this script to run again after a teleport.
__state.SCRIPT_FILE = "FPSBoost.lua"
__state.queueTeleport = queue_on_teleport or queueonteleport
__state.queued = false
local function reloadProblem()
	if type(__state.queueTeleport) ~= "function" then return "unsupported" end
	if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(__state.SCRIPT_FILE) then
		return "noFile"
	end
	return nil
end
switch(__state.hopSection, "reload", function() return __state.autoReload end, function()
	__state.autoReload = not __state.autoReload
	saveConfig()
	local problem = __state.autoReload and reloadProblem()
	if problem then setServer(problem) else refresh() end
end)
connect(__state.LocalPlayer.OnTeleport, function()
	if __state.queued or not __state.autoReload or reloadProblem() then return end
	__state.queued = pcall(__state.queueTeleport, [[
if not game:IsLoaded() then game.Loaded:Wait() end
local ok, data = pcall(function()
	return game:GetService("HttpService"):JSONDecode(readfile("CuteBoost_v12.json"))
end)
if not (ok and data.reload == false) then loadstring(readfile("FPSBoost.lua"))() end
]])
end)
slider(__state.hopSection, "limit", 2, 20, 1, function() return __state.playerLimit end, function(v) __state.playerLimit = v end)

---------------------------------------------------------------- Settings page
__state.settingsPage = __state.pages.settings
__state.look = section(__state.settingsPage, "secLook")
action(__state.look, "theme", function() return __state.themeName end, function()
	__state.themeName = __state.THEME_ORDER[(table.find(__state.THEME_ORDER, __state.themeName) or 0) % #__state.THEME_ORDER + 1]
	changed()
end)
action(__state.look, "language", function() return T("langName") end, function()
	__state.lang = __state.lang == "en" and "vn" or "en"
	changed()
end)
slider(__state.look, "size", 85, 130, 5, function() return math.floor(__state.userScale * 100 + 0.5) end,
	function(v) __state.userScale = v / 100 end, function(v) return v .. "%" end)
slider(__state.look, "tween", 100, 250, 10, function() return __state.tweenSpeed end,
	function(v) __state.tweenSpeed = v end, function(v) return v .. "%" end)
action(__state.look, "key", function() return __state.capturing and T("press") or __state.keyName end, function()
	__state.capturing = true
	refresh()
end)
do
	local holder = titled(__state.look, "icon", 200)
	local iconBox = box("TextBox", holder, __state.ROW - 196, 10, 182, 32, 9)
	iconBox.Font, iconBox.TextSize, iconBox.Text = Enum.Font.Gotham, 12, ""
	painter(function()
		paint(iconBox)
		iconBox.PlaceholderText = T("iconHint")
	end)
	connect(iconBox.FocusLost, function()
		local digits = iconBox.Text:match("%d+")
		if digits then
			__state.iconId = tonumber(digits)
			setIcons()
			saveConfig()
		end
	end)
end
__state.help = section(__state.settingsPage, "secHelp")
__state.reportDone = false
action(__state.help, "report", function() return __state.reportDone and T("copied") or T("copy") end, function()
	local lines = { "FPS Boost report v" .. tostring(__state.VERSION or 23), "placeId: " .. tostring(game.PlaceId) }
	local ok2, name, ver = pcall(function() return identifyexecutor() end)
	table.insert(lines, "executor: " .. (ok2 and (tostring(name) .. " " .. tostring(ver)) or "unknown"))
	for _, entry in ipairs(__state.iconLog) do table.insert(lines, "icon " .. entry) end
	pcall(function()
		for _, entry in ipairs(game:GetService("LogService"):GetLogHistory()) do
			if entry.messageType == Enum.MessageType.MessageError and #lines < 40 then
				table.insert(lines, "error: " .. string.sub(entry.message, 1, 200))
			end
		end
	end)
	local report = table.concat(lines, "\n")
	print(report)
	__state.reportDone = type(setclipboard) == "function" and pcall(setclipboard, report)
	refresh()
end)
action(__state.help, "reset", function() return T("resetBtn") end, function()
	__state.themeName, __state.lang, __state.userScale, __state.keyName = "Cyborg", "en", 1, "RightShift"
	__state.ringOn, __state.ringSize, __state.iconId, __state.auto, __state.capturing = false, 200, __state.ICON_ID, false, false
	__state.hiddenNames = {}
	__state.misc.noclip, __state.misc.speed, __state.misc.jump = false, false, false
	__state.misc.speedValue, __state.misc.jumpValue = 32, 80
	__state.bright, __state.glowRange = 0, 0
	__state.shape, __state.tint, __state.thick, __state.spin, __state.hudOn = 1, 1, 2, true, false
	__state.tweenSpeed, __state.autoReload = 100, true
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
	__state.page, __state.capturing = n, false
	for i, id in ipairs(__state.PAGE_IDS) do
		__state.pages[id].frame.Visible = i == n
		__state.pages[id].glyph.Rotation = 0
	end
	local current = __state.pages[__state.PAGE_IDS[n]]
	current.glyph.Rotation = -25
	__state.TweenService:Create(current.glyph, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
	current.frame.Position = UDim2.fromOffset(172, 72)
	__state.TweenService:Create(current.frame, TweenInfo.new(0.22, Enum.EasingStyle.Quint),
		{ Position = UDim2.fromOffset(172, 60) }):Play()
	__state.watching = n == 2
	if __state.watching then
		for _, obj in ipairs(workspace:GetDescendants()) do noteEffect(obj) end
		__state.rebuildList()
	else
		refresh()
	end
end
painter(function()
	__state.heading.Text, __state.subtitle.Text = T("tabs")[__state.page], T("help")[__state.page]
end)
for i = 1, #__state.PAGE_IDS do connect(__state.navs[i].Activated, function() showPage(i) end) end

__state.dialog = button(__state.window, 0, 0, __state.WIDTH, __state.HEIGHT, 16)
__state.dialog.ZIndex, __state.dialog.Visible, __state.dialog.AutoButtonColor = 10, false, false
__state.panel = box("Frame", __state.dialog, __state.WIDTH / 2 - 150, __state.HEIGHT / 2 - 75, 300, 150, 14)
outline(__state.panel)
__state.question = label(__state.panel, 20, 20, 260, 50, 16, true)
__state.question.TextXAlignment = Enum.TextXAlignment.Center
__state.yesButton = button(__state.panel, 26, 90, 118, 38)
__state.noButton = button(__state.panel, 156, 90, 118, 38)
painter(function()
	__state.dialog.BackgroundColor3, __state.panel.BackgroundColor3 = colors().bg, colors().card
	__state.question.Text, __state.yesButton.Text, __state.noButton.Text = T("sure"), T("yes"), T("no")
	paint(__state.yesButton, true)
	paint(__state.noButton)
end)

---------------------------------------------------------------- launcher, window controls
__state.launcher = button(__state.gui, 0, 0, 56, 56)
__state.launcher.Position, __state.launcher.Visible = UDim2.new(0, 14, 0.5, -28), false
round(__state.launcher)
outline(__state.launcher)
painter(function() paint(__state.launcher) end)
makeIcon(__state.launcher, 5, 5, 46)

local function openWindow()
	applyScale()
	local target = __state.scaler.Scale
	__state.scaler.Scale = target * 0.85
	__state.window.Visible = true
	__state.TweenService:Create(__state.scaler, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = target }):Play()
end

__state.dragInput, __state.dragStart, __state.startPosition, __state.dragTarget = nil
__state.dragged = false
local function draggable(handle, target)
	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			__state.dragInput, __state.dragStart, __state.startPosition = input, input.Position, target.Position
			__state.dragTarget, __state.dragged = target, false
		end
	end)
end
draggable(__state.heading, __state.window)
draggable(__state.brand, __state.window)
draggable(__state.launcher, __state.launcher)
connect(__state.UserInputService.InputChanged, function(input)
	local moving = input.UserInputType == Enum.UserInputType.MouseMovement
	if __state.activeSlider and (moving or input.UserInputType == Enum.UserInputType.Touch) then
		__state.activeSlider.drag(input.Position.X)
		return
	end
	if __state.dragInput and (moving or input == __state.dragInput) then
		local d = input.Position - __state.dragStart
		if d.Magnitude > 6 then __state.dragged = true end
		__state.dragTarget.Position = UDim2.new(__state.startPosition.X.Scale, __state.startPosition.X.Offset + d.X,
			__state.startPosition.Y.Scale, __state.startPosition.Y.Offset + d.Y)
	end
end)
connect(__state.UserInputService.InputEnded, function(input)
	local released = input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
	if __state.activeSlider and released then
		__state.activeSlider = nil
		saveConfig()
		applyScale()
	end
	if input == __state.dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
		__state.dragInput = nil
	end
end)
connect(__state.launcher.Activated, function()
	if __state.dragged then return end
	if __state.window.Visible then __state.window.Visible = false else openWindow() end
end)
connect(__state.minimize.Activated, function() __state.window.Visible = false end)
connect(__state.close.Activated, function() __state.dialog.Visible = true end)
connect(__state.noButton.Activated, function() __state.dialog.Visible = false end)
connect(__state.UserInputService.InputBegan, function(input, processed)
	if __state.capturing then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			__state.capturing, __state.keyName = false, input.KeyCode.Name
			changed()
		end
	elseif not processed and input.KeyCode.Name == __state.keyName then
		__state.gui.Enabled = not __state.gui.Enabled
	end
end)

__state.frames, __state.elapsed = 0, 0
connect(__state.RunService.RenderStepped, function(dt)
	__state.frames, __state.elapsed = __state.frames + 1, __state.elapsed + dt
	if __state.elapsed < 0.5 then return end
	local rate = __state.frames / __state.elapsed
	__state.frames, __state.elapsed = 0, 0
	local shown = math.floor(rate + 0.5)
	__state.fpsValue.Text = tostring(shown)
	if __state.hudOn then
		local ok3, ping = pcall(function() return __state.LocalPlayer:GetNetworkPing() end)
		__state.hud.Text = "FPS " .. shown .. " | " .. (ok3 and math.floor(ping * 2000 + 0.5) or "?") .. " ms"
	end
	if __state.listDirty and __state.page == 2 and __state.window.Visible then __state.rebuildList() end
	__state.lowSamples = (__state.auto and rate < 30) and __state.lowSamples + 1 or 0
	local level = currentLevel()
	if __state.lowSamples >= 12 and level and level < __state.MAXLEVEL then
		__state.lowSamples = 0
		setPreset(level + 1)
		applyFlags()
	end
end)

local function unload()
	if not __state.alive then return end
	__state.alive = false
	for _, c in ipairs(__state.connections) do c:Disconnect() end
	__state.bright, __state.glowRange = 0, 0
	applyBright()
	applyGlow()
	if __state.black then pcall(function() __state.RunService:Set3dRenderingEnabled(true) end) end
	if __state.rangeDisc then __state.rangeDisc:Destroy() __state.rangeDisc = nil end
	if __state.aimLine then __state.aimLine:Destroy() end
	if __state.waterPlatform then __state.waterPlatform:Destroy() __state.waterPlatform = nil end
	for part, state in pairs(__state.lavaOriginal) do
		if part and part.Parent then pcall(function() part.LocalTransparencyModifier = state.transparency part.CanCollide = state.collide end) end
	end
	table.clear(__state.lavaOriginal)
	if __state.cap ~= 0 then pcall(setfpscap, __state.originalCap) end
	restoreCollide()
	restoreSpeed()
	restoreJump()
	setPreset(0)
	__state.hiddenNames = {}
	__state.generation = __state.generation + 1
	updateGlobals()
	for obj in pairs(__state.saved) do
		if obj ~= __state.Lighting and obj ~= __state.Terrain then update(obj) end
	end
	__state.ringGui:Destroy()
end
__state.stop = make("BindableFunction", __state.gui, { Name = "Stop" })
__state.stop.OnInvoke = unload
connect(__state.yesButton.Activated, function()
	unload()
	__state.gui:Destroy()
end)

---------------------------------------------------------------- loading animation
local function intro()
    if AnimationModule and AnimationModule.Play then
        AnimationModule.Play(__state.gui, {
            Duration = 2.4,
            LoadingText = __state.TEXT[__state.lang].loading,
            Icon = __state.ICON_ID ~= 0 and ("rbxassetid://" .. tostring(__state.ICON_ID)) or "",
            OnComplete = function()
                __state.launcher.Visible = true
                openWindow()
            end,
        })
    else
        __state.launcher.Visible = true
        openWindow()
    end
end

setIcons()
showPage(1)
__state.gui.Parent = __state.parentGui
__state.ringGui.Parent = __state.parentGui
intro()
for _, obj in ipairs(workspace:GetDescendants()) do noteEffect(obj) end
if anyOn() then applyFlags() end
__state.gui:SetAttribute("Version", __state.VERSION)
print("[AutoBoost] loaded, version " .. tostring(__state.VERSION or 23))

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
