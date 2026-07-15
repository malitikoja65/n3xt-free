-- N3XT Key System
-- License validation is handled by the official Junkie SDK.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local KeySystem = {}
local JUNKIE_LIBRARY_URL = "https://jnkie.com/sdk/library.lua"
local JUNKIE_SERVICE = "free-n3xt"
local JUNKIE_IDENTIFIER = "1109067"
local JUNKIE_PROVIDER = "N3XT Free"
local KEY_CREATE_URL = "https://n3xt-project.xyz/key-create"
local DISCORD_WEBHOOK_URL = "https://discord.com/api/webhooks/1527027662273384559/V-WGVmsDWRFcjCPwALorj0QlN7cmJp1BSGWk2sumNaiDTAmf1t77UGJDwOVrROCaGUda"

local THEME = {
	bg = Color3.fromRGB(9, 9, 14),
	panel = Color3.fromRGB(15, 14, 22),
	panel2 = Color3.fromRGB(13, 13, 20),
	line = Color3.fromRGB(28, 27, 38),
	text = Color3.fromRGB(235, 235, 244),
	muted = Color3.fromRGB(128, 125, 144),
	accent = Color3.fromRGB(41, 112, 255),
	accent2 = Color3.fromRGB(75, 143, 255),
	success = Color3.fromRGB(69, 212, 140),
	error = Color3.fromRGB(245, 91, 108),
}

local function corner(parent, radius)
	local instance = Instance.new("UICorner")
	instance.CornerRadius = UDim.new(0, radius or 6)
	instance.Parent = parent
	return instance
end

local function stroke(parent, color, thickness, transparency)
	local instance = Instance.new("UIStroke")
	instance.Color = color or THEME.line
	instance.Thickness = thickness or 1
	instance.Transparency = transparency or 0
	instance.Parent = parent
	return instance
end

local function gradient(parent, first, second, rotation)
	local instance = Instance.new("UIGradient")
	instance.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, first),
		ColorSequenceKeypoint.new(1, second),
	})
	instance.Rotation = rotation or 0
	instance.Parent = parent
	return instance
end

local function label(parent, text, size, color, font)
	local instance = Instance.new("TextLabel")
	instance.BackgroundTransparency = 1
	instance.Font = font or Enum.Font.GothamMedium
	instance.Text = text
	instance.TextColor3 = color or THEME.text
	instance.TextSize = size or 13
	instance.TextTruncate = Enum.TextTruncate.AtEnd
	instance.TextXAlignment = Enum.TextXAlignment.Left
	instance.TextYAlignment = Enum.TextYAlignment.Center
	instance.Parent = parent
	return instance
end

local function getRequestFunction()
	local environment = type(getgenv) == "function" and getgenv() or _G
	for _, name in ipairs({ "request", "http_request", "syn_request" }) do
		local requestFunction = rawget(environment, name) or rawget(_G, name)
		if type(requestFunction) == "function" then return requestFunction end
	end
	if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
	return nil
end

local function getExecutorName()
	local environment = type(getgenv) == "function" and getgenv() or _G
	for _, name in ipairs({ "identifyexecutor", "getexecutorname" }) do
		local getter = rawget(environment, name) or rawget(_G, name)
		if type(getter) == "function" then
			local ok, name, version = pcall(getter)
			if ok and name then
				return tostring(name) .. (version and (" " .. tostring(version)) or "")
			end
		end
	end
	return "Unknown"
end

local function sendDiscordLog(eventName, reason, color)
	local requestFunction = getRequestFunction()
	if not requestFunction then return end

	local player = Players.LocalPlayer
	local playerName = player and player.Name or "Unknown"
	local payload = {
		username = "N3XT License Logs",
		embeds = {{
			title = eventName,
			color = color or 3447003,
			fields = {
				{ name = "Nick", value = "`" .. playerName .. "`", inline = true },
				{ name = "Executor", value = "`" .. getExecutorName() .. "`", inline = true },
				{ name = "Godzina", value = "`" .. os.date("!%Y-%m-%d %H:%M:%S UTC") .. "`", inline = false },
				{ name = "Powod", value = reason or "—", inline = false },
			},
			timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		}},
	}

	task.spawn(function()
		pcall(requestFunction, {
			Url = DISCORD_WEBHOOK_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payload),
		})
	end)
end

local function createScreenGui()
	local existing = CoreGui:FindFirstChild("N3XTKeySystem")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "N3XTKeySystem"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = CoreGui
	return screenGui
end

local function loadJunkie(providedSdk)
	local sdk
	if type(providedSdk) == "table" then
		sdk = providedSdk
	else
		local environment = type(getgenv) == "function" and getgenv() or _G
		if type(environment.N3XT_JUNKIE) == "table" then
			sdk = environment.N3XT_JUNKIE
		else
			if type(loadstring) ~= "function" then
				return nil, "loadstring is unavailable"
			end
			local loaded, result = pcall(function()
				return loadstring(game:HttpGet(JUNKIE_LIBRARY_URL))()
			end)
			if not loaded or type(result) ~= "table" then
				return nil, "could not load Junkie SDK"
			end
			sdk = result
		end
	end

	sdk.service = JUNKIE_SERVICE
	sdk.identifier = JUNKIE_IDENTIFIER
	sdk.provider = JUNKIE_PROVIDER
	local environment = type(getgenv) == "function" and getgenv() or _G
	environment.N3XT_JUNKIE = sdk
	return sdk
end

-- options = {
--     scriptUrl = "https://.../download", -- optional
--     onVerified = function(responseBody, keyId) end, -- optional; overrides scriptUrl
--     junkie = Junkie, -- optional, for an already loaded SDK instance
-- }
function KeySystem.start(options)
	options = options or {}
	local scriptUrl = options.scriptUrl or "https://api.jnkie.com/api/v1/luascripts/public/87e746e0957382d9a658b3eed4625e58e6d3d62f70edf33d162341215804a22e/download"
	local junkie, junkieError = loadJunkie(options.junkie)
	local screenGui = createScreenGui()
	sendDiscordLog("Key System Opened", "Key system UI displayed", 3447003)
	local submitting = false
	local lastAttempt = 0

	local dimmer = Instance.new("Frame")
	dimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	dimmer.BackgroundTransparency = 0.28
	dimmer.BorderSizePixel = 0
	dimmer.Size = UDim2.fromScale(1, 1)
	dimmer.Parent = screenGui

	local main = Instance.new("Frame")
	main.Name = "KeyWindow"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.BackgroundColor3 = THEME.bg
	main.BorderSizePixel = 0
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Size = UDim2.fromOffset(484, 390)
	main.ClipsDescendants = true
	main.Parent = screenGui
	corner(main, 12)
	stroke(main, Color3.fromRGB(49, 48, 67), 1, 0.04)
	gradient(main, Color3.fromRGB(16, 16, 24), Color3.fromRGB(8, 8, 13), 90)

	local scale = Instance.new("UIScale")
	scale.Scale = 0.92
	scale.Parent = main
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = 1 }):Play()

	local ambientGlow = Instance.new("Frame")
	ambientGlow.BackgroundColor3 = THEME.accent
	ambientGlow.BackgroundTransparency = 0.84
	ambientGlow.BorderSizePixel = 0
	ambientGlow.Position = UDim2.fromOffset(317, -165)
	ambientGlow.Size = UDim2.fromOffset(350, 350)
	ambientGlow.Parent = main
	corner(ambientGlow, 175)
	gradient(ambientGlow, THEME.accent2, Color3.fromRGB(20, 26, 75), 45)

	local topAccent = Instance.new("Frame")
	topAccent.BorderSizePixel = 0
	topAccent.BackgroundColor3 = THEME.accent
	topAccent.Size = UDim2.new(1, -2, 0, 2)
	topAccent.Position = UDim2.fromOffset(1, 0)
	topAccent.Parent = main
	corner(topAccent, 12)
	gradient(topAccent, THEME.accent, THEME.accent2, 0)

	local header = Instance.new("Frame")
	header.BackgroundTransparency = 1
	header.Position = UDim2.fromOffset(29, 23)
	header.Size = UDim2.new(1, -58, 0, 72)
	header.Parent = main

	-- The same native three-stroke N mark used by roblox_ui.lua.
	local logo = Instance.new("Frame")
	logo.Name = "Logo"
	logo.BackgroundTransparency = 1
	logo.Position = UDim2.fromOffset(0, 3)
	logo.Size = UDim2.fromOffset(76, 64)
	logo.Parent = header

	local function logoBar(x, y, width, height, rotation)
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.BorderSizePixel = 0
		bar.Position = UDim2.fromOffset(x, y)
		bar.Size = UDim2.fromOffset(width, height)
		bar.Rotation = rotation
		bar.Parent = logo
		corner(bar, math.min(width, height) * 0.5)
		gradient(bar, THEME.accent, THEME.accent2, 90)
		stroke(bar, Color3.fromRGB(18, 45, 140), 2, 0.18)
		return bar
	end

	logoBar(30, 14, 16, 38, -36)
	logoBar(13, 6, 16, 52, 18)
	logoBar(47, 6, 16, 52, 18)

	local title = label(header, "N3XT", 22, THEME.text, Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(89, 6)
	title.Size = UDim2.fromOffset(180, 26)

	local titleAccent = label(header, "ACCESS PANEL", 10, THEME.accent2, Enum.Font.GothamBold)
	titleAccent.Position = UDim2.fromOffset(90, 31)
	titleAccent.Size = UDim2.fromOffset(200, 16)

	local sessionBadge = Instance.new("Frame")
	sessionBadge.BackgroundColor3 = Color3.fromRGB(13, 22, 31)
	sessionBadge.BackgroundTransparency = 0.08
	sessionBadge.BorderSizePixel = 0
	sessionBadge.AnchorPoint = Vector2.new(1, 0)
	sessionBadge.Position = UDim2.new(1, 0, 0, 11)
	sessionBadge.Size = UDim2.fromOffset(118, 27)
	sessionBadge.Parent = header
	corner(sessionBadge, 8)
	stroke(sessionBadge, Color3.fromRGB(35, 74, 122), 1, 0.2)

	local badgeDot = Instance.new("Frame")
	badgeDot.BackgroundColor3 = THEME.success
	badgeDot.BorderSizePixel = 0
	badgeDot.Position = UDim2.fromOffset(12, 10)
	badgeDot.Size = UDim2.fromOffset(7, 7)
	badgeDot.Parent = sessionBadge
	corner(badgeDot, 4)

	local badgeText = label(sessionBadge, "SECURE GATE", 9, Color3.fromRGB(172, 205, 255), Enum.Font.GothamBold)
	badgeText.Position = UDim2.fromOffset(29, 0)
	badgeText.Size = UDim2.new(1, -36, 1, 0)

	local separator = Instance.new("Frame")
	separator.BackgroundColor3 = THEME.line
	separator.BackgroundTransparency = 0.25
	separator.BorderSizePixel = 0
	separator.Position = UDim2.fromOffset(29, 112)
	separator.Size = UDim2.new(1, -58, 0, 1)
	separator.Parent = main

	local introduction = label(main, "Verify your license to initialize the protected session.", 12, THEME.muted)
	introduction.Position = UDim2.fromOffset(30, 127)
	introduction.Size = UDim2.new(1, -60, 0, 20)

	local keyCaption = label(main, "LICENSE KEY", 10, THEME.muted, Enum.Font.GothamBold)
	keyCaption.Position = UDim2.fromOffset(30, 159)
	keyCaption.Size = UDim2.fromOffset(200, 17)

	local inputShell = Instance.new("Frame")
	inputShell.BackgroundColor3 = Color3.fromRGB(11, 11, 18)
	inputShell.BorderSizePixel = 0
	inputShell.Position = UDim2.fromOffset(29, 181)
	inputShell.Size = UDim2.new(1, -58, 0, 46)
	inputShell.Parent = main
	corner(inputShell, 8)
	local inputStroke = stroke(inputShell, THEME.line, 1, 0.05)

	local inputAccent = Instance.new("Frame")
	inputAccent.BackgroundColor3 = THEME.accent
	inputAccent.BackgroundTransparency = 0.3
	inputAccent.BorderSizePixel = 0
	inputAccent.Position = UDim2.fromOffset(0, 9)
	inputAccent.Size = UDim2.fromOffset(2, 28)
	inputAccent.Parent = inputShell
	corner(inputAccent, 2)

	local keyBox = Instance.new("TextBox")
	keyBox.BackgroundTransparency = 1
	keyBox.ClearTextOnFocus = false
	keyBox.Font = Enum.Font.GothamMedium
	keyBox.PlaceholderColor3 = Color3.fromRGB(87, 85, 101)
	keyBox.PlaceholderText = "Paste your key here"
	keyBox.Text = ""
	keyBox.TextColor3 = THEME.text
	keyBox.TextSize = 13
	keyBox.TextXAlignment = Enum.TextXAlignment.Left
	keyBox.Position = UDim2.fromOffset(17, 0)
	keyBox.Size = UDim2.new(1, -34, 1, 0)
	keyBox.Parent = inputShell

	local getKey = Instance.new("TextButton")
	getKey.AutoButtonColor = false
	getKey.BackgroundColor3 = Color3.fromRGB(29, 42, 68)
	getKey.BorderSizePixel = 0
	getKey.Font = Enum.Font.GothamBold
	getKey.Text = "GET KEY LINK"
	getKey.TextColor3 = Color3.fromRGB(235, 243, 255)
	getKey.TextSize = 11
	getKey.TextStrokeColor3 = Color3.fromRGB(6, 10, 19)
	getKey.TextStrokeTransparency = 0.72
	getKey.Position = UDim2.fromOffset(29, 242)
	getKey.Size = UDim2.fromOffset(132, 43)
	getKey.Parent = main
	corner(getKey, 8)
	local getKeyStroke = stroke(getKey, Color3.fromRGB(62, 96, 154), 1, 0.12)

	local verify = Instance.new("TextButton")
	verify.AutoButtonColor = false
	verify.BackgroundColor3 = Color3.fromRGB(35, 77, 255)
	verify.BorderSizePixel = 0
	verify.Font = Enum.Font.GothamBold
	verify.Text = "VERIFY & LAUNCH"
	verify.TextColor3 = Color3.fromRGB(247, 249, 255)
	verify.TextSize = 12
	verify.TextStrokeColor3 = Color3.fromRGB(7, 17, 94)
	verify.TextStrokeTransparency = 0.78
	verify.Position = UDim2.fromOffset(171, 242)
	verify.Size = UDim2.new(1, -200, 0, 43)
	verify.Parent = main
	corner(verify, 8)
	stroke(verify, Color3.fromRGB(105, 160, 255), 1, 0.25)

	local statusDot = Instance.new("Frame")
	statusDot.BackgroundColor3 = THEME.muted
	statusDot.BorderSizePixel = 0
	statusDot.Position = UDim2.fromOffset(31, 355)
	statusDot.Size = UDim2.fromOffset(6, 6)
	statusDot.Parent = main
	corner(statusDot, 4)

	local status = label(main, "Waiting for a key", 11, THEME.muted)
	status.Position = UDim2.fromOffset(45, 346)
	status.Size = UDim2.new(1, -75, 0, 24)

	local function setStatus(text, color)
		status.Text = text
		status.TextColor3 = color
		statusDot.BackgroundColor3 = color
	end

	local function close(responseBody, keyId)
		TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Position = UDim2.fromScale(0.5, 0.47),
		}):Play()
		TweenService:Create(dimmer, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
		task.delay(0.22, function()
			if screenGui.Parent then screenGui:Destroy() end
			local environment = type(getgenv) == "function" and getgenv() or _G
			environment.N3XT_LICENSE_KEY = keyId
			environment.SCRIPT_KEY = keyId
			environment.N3XT_JUNKIE = junkie
			if type(options.onVerified) == "function" then
				options.onVerified(responseBody, keyId)
				return
			end
			if type(loadstring) ~= "function" then
				warn("N3XT: loadstring is unavailable; the protected script was not started.")
				return
			end
			local fetched, source = pcall(function()
				return game:HttpGet(scriptUrl)
			end)
			if not fetched then
				warn("N3XT: failed to download the protected script.")
				return
			end
			local compiled, compileError = loadstring(source)
			if not compiled then
				warn("N3XT: downloaded script could not be compiled: " .. tostring(compileError))
				return
			end
			local ran, runtimeError = pcall(compiled)
			if not ran then
				warn("N3XT: protected script failed: " .. tostring(runtimeError))
			end
		end)
	end

	local function copyKeyLink()
		local link = KEY_CREATE_URL
		if type(setclipboard) == "function" then
			setclipboard(link)
			setStatus("Key page link copied — paste it in your browser", THEME.success)
		else
			setStatus("Clipboard is unavailable; the URL was sent to console", THEME.muted)
			warn("N3XT key link: " .. link)
		end
	end

	local function submit()
		if submitting then return end
		local keyId = keyBox.Text:match("^%s*(.-)%s*$")
		if keyId == "" then
			setStatus("Enter a license key first", THEME.error)
			return
		end
		if not junkie then
			setStatus("Junkie SDK error: " .. tostring(junkieError), THEME.error)
			return
		end
		if os.clock() - lastAttempt < 1 then return end

		lastAttempt = os.clock()
		submitting = true
		verify.Text = "VERIFYING..."
		setStatus("Checking license with Junkie...", THEME.accent2)
		inputStroke.Color = THEME.accent

		task.spawn(function()
			local ok, validation = pcall(junkie.check_key, keyId)

			submitting = false
			verify.Text = "VERIFY & LAUNCH"
			inputStroke.Color = THEME.line

			if not ok or type(validation) ~= "table" then
				setStatus("Could not reach the Junkie validation service", THEME.error)
				return
			end

			if validation.valid ~= true then
				setStatus(validation.error or "Key is invalid or expired", THEME.error)
				return
			end

			setStatus("License verified — loading N3XT", THEME.success)
			verify.Text = "VERIFIED"
			sendDiscordLog("Protected Script Launch", "Valid key accepted", 5763719)
			task.wait(0.45)
			close(validation, keyId)
		end)
	end

	getKey.MouseButton1Click:Connect(copyKeyLink)
	verify.MouseButton1Click:Connect(submit)
	getKey.MouseEnter:Connect(function()
		TweenService:Create(getKey, TweenInfo.new(0.14), {
			BackgroundColor3 = Color3.fromRGB(46, 66, 105),
			TextColor3 = Color3.fromRGB(240, 246, 255),
		}):Play()
		getKeyStroke.Color = Color3.fromRGB(100, 145, 230)
	end)
	getKey.MouseLeave:Connect(function()
		TweenService:Create(getKey, TweenInfo.new(0.14), {
			BackgroundColor3 = Color3.fromRGB(29, 42, 68),
			TextColor3 = Color3.fromRGB(235, 243, 255),
		}):Play()
		getKeyStroke.Color = Color3.fromRGB(62, 96, 154)
	end)
	verify.MouseEnter:Connect(function()
		TweenService:Create(verify, TweenInfo.new(0.14), {
			TextColor3 = Color3.fromRGB(255, 255, 255),
		}):Play()
	end)
	keyBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then submit() end
	end)
	if not junkie then
		setStatus("Junkie SDK error: " .. tostring(junkieError), THEME.error)
	end

	return screenGui
end

-- Allow the file to be used directly through loadstring(... )(), while still
-- returning the module for callers that want to retain a reference to it.
local autoStartEnvironment = type(getgenv) == "function" and getgenv() or _G
local autoStartOptions = autoStartEnvironment.N3XT_KEY_SYSTEM_OPTIONS
KeySystem.start(type(autoStartOptions) == "table" and autoStartOptions or nil)

return KeySystem
