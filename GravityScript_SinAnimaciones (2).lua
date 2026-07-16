script = Instance.new("LocalScript")

repeat wait()
	a = pcall(function()
		game:WaitForChild("Players").LocalPlayer:WaitForChild("PlayerScripts").ChildAdded:Connect(function(c)
			if c.Name == "PlayerScriptsLoader"then
				c.Disabled = true
			end
		end)
	end)
	if a == true then break end
until true == false

game:WaitForChild("Players").LocalPlayer:WaitForChild("PlayerScripts").ChildAdded:Connect(function(c)
	if c.Name == "PlayerScriptsLoader"then
		c.Disabled = true
	end
end)

function _CameraUI()
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")

	local LocalPlayer = Players.LocalPlayer
	if not LocalPlayer then
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		LocalPlayer = Players.LocalPlayer
	end

	local function waitForChildOfClass(parent, class)
		local child = parent:FindFirstChildOfClass(class)
		while not child or child.ClassName ~= class do
			child = parent.ChildAdded:Wait()
			task.wait()
		end
		return child
	end

	local PlayerGui = waitForChildOfClass(LocalPlayer, "PlayerGui")

	local TOAST_OPEN_SIZE = UDim2.new(0, 326, 0, 58)
	local TOAST_CLOSED_SIZE = UDim2.new(0, 80, 0, 58)
	local TOAST_BACKGROUND_COLOR = Color3.fromRGB(32, 32, 32)
	local TOAST_BACKGROUND_TRANS = 0.4
	local TOAST_FOREGROUND_COLOR = Color3.fromRGB(200, 200, 200)
	local TOAST_FOREGROUND_TRANS = 0

	local function create(className)
		return function(props)
			local inst = Instance.new(className)
			local parent = props.Parent
			props.Parent = nil
			for name, val in pairs(props) do
				if type(name) == "string" then
					inst[name] = val
				else
					val.Parent = inst
				end
			end
			inst.Parent = parent
			return inst
		end
	end

	local initialized = false
	local uiRoot, toast, toastIcon, toastUpperText, toastLowerText

	local function initializeUI()
		assert(not initialized)
		uiRoot = create("ScreenGui"){
			Name = "RbxCameraUI",
			AutoLocalize = false,
			Enabled = true,
			DisplayOrder = -1,
			IgnoreGuiInset = false,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			create("ImageLabel"){
				Name = "Toast",
				Visible = false,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 8),
				Size = TOAST_CLOSED_SIZE,
				Image = "rbxasset://textures/ui/Camera/CameraToast9Slice.png",
				ImageColor3 = TOAST_BACKGROUND_COLOR,
				ImageRectSize = Vector2.new(6, 6),
				ImageTransparency = 1,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(3, 3, 3, 3),
				ClipsDescendants = true,
				create("Frame"){
					Name = "IconBuffer",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(0, 80, 1, 0),
					create("ImageLabel"){
						Name = "Icon",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.new(0, 48, 0, 48),
						ZIndex = 2,
						Image = "rbxasset://textures/ui/Camera/CameraToastIcon.png",
						ImageColor3 = TOAST_FOREGROUND_COLOR,
						ImageTransparency = 1,
					}
				},
				create("Frame"){
					Name = "TextBuffer",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 80, 0, 0),
					Size = UDim2.new(1, -80, 1, 0),
					ClipsDescendants = true,
					create("TextLabel"){
						Name = "Upper",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 0, 0.5, 0),
						Size = UDim2.new(1, 0, 0, 19),
						Font = Enum.Font.GothamSemibold,
						Text = "Camera control enabled",
						TextColor3 = TOAST_FOREGROUND_COLOR,
						TextTransparency = 1,
						TextSize = 19,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
					},
					create("TextLabel"){
						Name = "Lower",
						AnchorPoint = Vector2.new(0, 0),
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 0, 0.5, 3),
						Size = UDim2.new(1, 0, 0, 15),
						Font = Enum.Font.Gotham,
						Text = "Right mouse button to toggle",
						TextColor3 = TOAST_FOREGROUND_COLOR,
						TextTransparency = 1,
						TextSize = 15,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
					},
				},
			},
			Parent = PlayerGui,
		}
		toast = uiRoot.Toast
		toastIcon = toast.IconBuffer.Icon
		toastUpperText = toast.TextBuffer.Upper
		toastLowerText = toast.TextBuffer.Lower
		initialized = true
	end

	local CameraUI = {}

	do
		function CameraUI.setCameraModeToastEnabled(enabled)
			if not enabled and not initialized then return end
			if not initialized then initializeUI() end
			toast.Visible = enabled
			if not enabled then CameraUI.setCameraModeToastOpen(false) end
		end

		local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		function CameraUI.setCameraModeToastOpen(open)
			assert(initialized)
			TweenService:Create(toast, tweenInfo, {
				Size = open and TOAST_OPEN_SIZE or TOAST_CLOSED_SIZE,
				ImageTransparency = open and TOAST_BACKGROUND_TRANS or 1,
			}):Play()
			TweenService:Create(toastIcon, tweenInfo, { ImageTransparency = open and TOAST_FOREGROUND_TRANS or 1 }):Play()
			TweenService:Create(toastUpperText, tweenInfo, { TextTransparency = open and TOAST_FOREGROUND_TRANS or 1 }):Play()
			TweenService:Create(toastLowerText, tweenInfo, { TextTransparency = open and TOAST_FOREGROUND_TRANS or 1 }):Play()
		end
	end

	return CameraUI
end

function _CameraToggleStateController()
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local GameSettings = UserSettings():GetService("UserGameSettings")

	local LocalPlayer = Players.LocalPlayer
	if not LocalPlayer then
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		LocalPlayer = Players.LocalPlayer
	end

	local Mouse = LocalPlayer:GetMouse()
	local Input = _CameraInput()
	local CameraUI = _CameraUI()

	local lastTogglePan = false
	local lastTogglePanChange = tick()
	local CROSS_MOUSE_ICON = "rbxasset://textures/Cursors/CrossMouseIcon.png"
	local lockStateDirty = false
	local wasTogglePanOnTheLastTimeYouWentIntoFirstPerson = false
	local lastFirstPerson = false

	CameraUI.setCameraModeToastEnabled(false)

	return function(isFirstPerson)
		local togglePan = Input.getTogglePan()
		local toastTimeout = 3

		if isFirstPerson and togglePan ~= lastTogglePan then lockStateDirty = true end

		if lastTogglePan ~= togglePan or tick() - lastTogglePanChange > toastTimeout then
			local doShow = togglePan and tick() - lastTogglePanChange < toastTimeout
			CameraUI.setCameraModeToastOpen(doShow)
			if togglePan then lockStateDirty = false end
			lastTogglePanChange = tick()
			lastTogglePan = togglePan
		end

		if isFirstPerson ~= lastFirstPerson then
			if isFirstPerson then
				wasTogglePanOnTheLastTimeYouWentIntoFirstPerson = Input.getTogglePan()
				Input.setTogglePan(true)
			elseif not lockStateDirty then
				Input.setTogglePan(wasTogglePanOnTheLastTimeYouWentIntoFirstPerson)
			end
		end

		if isFirstPerson then
			if Input.getTogglePan() then
				Mouse.Icon = CROSS_MOUSE_ICON
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			else
				Mouse.Icon = ""
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		elseif Input.getTogglePan() then
			Mouse.Icon = CROSS_MOUSE_ICON
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			GameSettings.RotationType = Enum.RotationType.MovementRelative
		elseif Input.getHoldPan() then
			Mouse.Icon = ""
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			GameSettings.RotationType = Enum.RotationType.MovementRelative
		else
			Mouse.Icon = ""
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			GameSettings.RotationType = Enum.RotationType.MovementRelative
		end

		lastFirstPerson = isFirstPerson
	end
end

function _CameraInput()
	local UserInputService = game:GetService("UserInputService")
	local MB_TAP_LENGTH = 0.3

	local rmbDown, rmbUp
	do
		local rmbDownBindable = Instance.new("BindableEvent")
		local rmbUpBindable = Instance.new("BindableEvent")
		rmbDown = rmbDownBindable.Event
		rmbUp = rmbUpBindable.Event

		UserInputService.InputBegan:Connect(function(input, gpe)
			if not gpe and input.UserInputType == Enum.UserInputType.MouseButton2 then
				rmbDownBindable:Fire()
			end
		end)
		UserInputService.InputEnded:Connect(function(input, gpe)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				rmbUpBindable:Fire()
			end
		end)
	end

	local holdPan = false
	local togglePan = false
	local lastRmbDown = 0
	local CameraInput = {}

	function CameraInput.getHoldPan() return holdPan end
	function CameraInput.getTogglePan() return togglePan end
	function CameraInput.getPanning() return togglePan or holdPan end
	function CameraInput.setTogglePan(value) togglePan = value end

	local cameraToggleInputEnabled = false
	local rmbDownConnection, rmbUpConnection

	function CameraInput.enableCameraToggleInput()
		if cameraToggleInputEnabled then return end
		cameraToggleInputEnabled = true
		holdPan = false
		togglePan = false
		if rmbDownConnection then rmbDownConnection:Disconnect() end
		if rmbUpConnection then rmbUpConnection:Disconnect() end
		rmbDownConnection = rmbDown:Connect(function()
			holdPan = true
			lastRmbDown = tick()
		end)
		rmbUpConnection = rmbUp:Connect(function()
			holdPan = false
			if tick() - lastRmbDown < MB_TAP_LENGTH and (togglePan or UserInputService:GetMouseDelta().Magnitude < 2) then
				togglePan = not togglePan
			end
		end)
	end

	function CameraInput.disableCameraToggleInput()
		if not cameraToggleInputEnabled then return end
		cameraToggleInputEnabled = false
		if rmbDownConnection then rmbDownConnection:Disconnect(); rmbDownConnection = nil end
		if rmbUpConnection then rmbUpConnection:Disconnect(); rmbUpConnection = nil end
	end

	return CameraInput
end

-- [[ El resto de los módulos de cámara se mantienen igual que el original ]]
-- _BaseCamera, _BaseOcclusion, _Popper, _ZoomController, _MouseLockController,
-- _TransparencyController, _Poppercam, _Invisicam, _LegacyCamera, _OrbitalCamera,
-- _ClassicCamera, _CameraUtils, _CameraModule
-- (Pega aquí todo ese bloque sin cambios desde el script original)

function _CameraUtils()
	local CameraUtils = {}
	local FFlagUserCameraToggle do
		local success, result = pcall(function() return UserSettings():IsUserFeatureEnabled("UserCameraToggle") end)
		FFlagUserCameraToggle = success and result
	end
	local function round(num) return math.floor(num + 0.5) end
	local Spring = {} do
		Spring.__index = Spring
		function Spring.new(freq, pos)
			return setmetatable({ freq = freq, goal = pos, pos = pos, vel = 0 }, Spring)
		end
		function Spring:step(dt)
			local f = self.freq*2*math.pi
			local g = self.goal; local p0 = self.pos; local v0 = self.vel
			local offset = p0 - g; local decay = math.exp(-f*dt)
			local p1 = (offset*(1 + f*dt) + v0*dt)*decay + g
			local v1 = (v0*(1 - f*dt) - offset*(f*f*dt))*decay
			self.pos = p1; self.vel = v1
			return p1
		end
	end
	CameraUtils.Spring = Spring
	function CameraUtils.map(x, inMin, inMax, outMin, outMax)
		return (x - inMin)*(outMax - outMin)/(inMax - inMin) + outMin
	end
	function CameraUtils.Round(num, places)
		local decimalPivot = 10^places
		return math.floor(num * decimalPivot + 0.5) / decimalPivot
	end
	function CameraUtils.IsFinite(val) return val == val and val ~= math.huge and val ~= -math.huge end
	function CameraUtils.IsFiniteVector3(vec3)
		return CameraUtils.IsFinite(vec3.X) and CameraUtils.IsFinite(vec3.Y) and CameraUtils.IsFinite(vec3.Z)
	end
	function CameraUtils.GetAngleBetweenXZVectors(v1, v2)
		return math.atan2(v2.X*v1.Z-v2.Z*v1.X, v2.X*v1.X+v2.Z*v1.Z)
	end
	function CameraUtils.RotateVectorByAngleAndRound(camLook, rotateAngle, roundAmount)
		if camLook.Magnitude > 0 then
			camLook = camLook.unit
			local currAngle = math.atan2(camLook.z, camLook.x)
			local newAngle = round((math.atan2(camLook.z, camLook.x) + rotateAngle) / roundAmount) * roundAmount
			return newAngle - currAngle
		end
		return 0
	end
	local k = 0.35; local lowerK = 0.8
	local function SCurveTranform(t)
		t = math.clamp(t, -1, 1)
		if t >= 0 then return (k*t) / (k - t + 1) end
		return -((lowerK*-t) / (lowerK + t + 1))
	end
	local DEADZONE = 0.1
	local function toSCurveSpace(t) return (1 + DEADZONE) * (2*math.abs(t) - 1) - DEADZONE end
	local function fromSCurveSpace(t) return t/2 + 0.5 end
	function CameraUtils.GamepadLinearToCurve(thumbstickPosition)
		local function onAxis(axisValue)
			local sign = 1
			if axisValue < 0 then sign = -1 end
			local point = fromSCurveSpace(SCurveTranform(toSCurveSpace(math.abs(axisValue))))
			point = point * sign
			return math.clamp(point, -1, 1)
		end
		return Vector2.new(onAxis(thumbstickPosition.x), onAxis(thumbstickPosition.y))
	end
	function CameraUtils.ConvertCameraModeEnumToStandard(enumValue)
		if enumValue == Enum.TouchCameraMovementMode.Default then return Enum.ComputerCameraMovementMode.Follow end
		if enumValue == Enum.ComputerCameraMovementMode.Default then return Enum.ComputerCameraMovementMode.Classic end
		if enumValue == Enum.TouchCameraMovementMode.Classic or enumValue == Enum.DevTouchCameraMovementMode.Classic or
			enumValue == Enum.DevComputerCameraMovementMode.Classic or enumValue == Enum.ComputerCameraMovementMode.Classic then
			return Enum.ComputerCameraMovementMode.Classic
		end
		if enumValue == Enum.TouchCameraMovementMode.Follow or enumValue == Enum.DevTouchCameraMovementMode.Follow or
			enumValue == Enum.DevComputerCameraMovementMode.Follow or enumValue == Enum.ComputerCameraMovementMode.Follow then
			return Enum.ComputerCameraMovementMode.Follow
		end
		if enumValue == Enum.TouchCameraMovementMode.Orbital or enumValue == Enum.DevTouchCameraMovementMode.Orbital or
			enumValue == Enum.DevComputerCameraMovementMode.Orbital or enumValue == Enum.ComputerCameraMovementMode.Orbital then
			return Enum.ComputerCameraMovementMode.Orbital
		end
		if FFlagUserCameraToggle then
			if enumValue == Enum.ComputerCameraMovementMode.CameraToggle or enumValue == Enum.DevComputerCameraMovementMode.CameraToggle then
				return Enum.ComputerCameraMovementMode.CameraToggle
			end
		end
		if enumValue == Enum.DevTouchCameraMovementMode.UserChoice or enumValue == Enum.DevComputerCameraMovementMode.UserChoice then
			return Enum.DevComputerCameraMovementMode.UserChoice
		end
		return Enum.ComputerCameraMovementMode.Classic
	end
	return CameraUtils
end

-- Módulos de control (sin cambios respecto al original)
function _BaseCharacterController()
	local ZERO_VECTOR3 = Vector3.new(0,0,0)
	local BaseCharacterController = {}
	BaseCharacterController.__index = BaseCharacterController
	function BaseCharacterController.new()
		local self = setmetatable({}, BaseCharacterController)
		self.enabled = false; self.moveVector = ZERO_VECTOR3
		self.moveVectorIsCameraRelative = true; self.isJumping = false
		return self
	end
	function BaseCharacterController:OnRenderStepped(dt) end
	function BaseCharacterController:GetMoveVector() return self.moveVector end
	function BaseCharacterController:IsMoveVectorCameraRelative() return self.moveVectorIsCameraRelative end
	function BaseCharacterController:GetIsJumping() return self.isJumping end
	function BaseCharacterController:Enable(enable)
		error("BaseCharacterController:Enable must be overridden"); return false
	end
	return BaseCharacterController
end

function _Keyboard()
	local UserInputService = game:GetService("UserInputService")
	local ContextActionService = game:GetService("ContextActionService")
	local ZERO_VECTOR3 = Vector3.new(0,0,0)
	local BaseCharacterController = _BaseCharacterController()
	local Keyboard = setmetatable({}, BaseCharacterController)
	Keyboard.__index = Keyboard
	function Keyboard.new(CONTROL_ACTION_PRIORITY)
		local self = setmetatable(BaseCharacterController.new(), Keyboard)
		self.CONTROL_ACTION_PRIORITY = CONTROL_ACTION_PRIORITY
		self.textFocusReleasedConn = nil; self.textFocusGainedConn = nil; self.windowFocusReleasedConn = nil
		self.forwardValue = 0; self.backwardValue = 0; self.leftValue = 0; self.rightValue = 0
		self.jumpEnabled = true
		return self
	end
	function Keyboard:Enable(enable)
		if not UserInputService.KeyboardEnabled then return false end
		if enable == self.enabled then return true end
		self.forwardValue = 0; self.backwardValue = 0; self.leftValue = 0; self.rightValue = 0
		self.moveVector = ZERO_VECTOR3; self.jumpRequested = false; self:UpdateJump()
		if enable then self:BindContextActions(); self:ConnectFocusEventListeners()
		else self:UnbindContextActions(); self:DisconnectFocusEventListeners() end
		self.enabled = enable; return true
	end
	function Keyboard:UpdateMovement(inputState)
		if inputState == Enum.UserInputState.Cancel then self.moveVector = ZERO_VECTOR3
		else self.moveVector = Vector3.new(self.leftValue + self.rightValue, 0, self.forwardValue + self.backwardValue) end
	end
	function Keyboard:UpdateJump() self.isJumping = self.jumpRequested end
	function Keyboard:BindContextActions()
		local function handleMoveForward(actionName, inputState, inputObject)
			self.forwardValue = (inputState == Enum.UserInputState.Begin) and -1 or 0; self:UpdateMovement(inputState); return Enum.ContextActionResult.Pass
		end
		local function handleMoveBackward(actionName, inputState, inputObject)
			self.backwardValue = (inputState == Enum.UserInputState.Begin) and 1 or 0; self:UpdateMovement(inputState); return Enum.ContextActionResult.Pass
		end
		local function handleMoveLeft(actionName, inputState, inputObject)
			self.leftValue = (inputState == Enum.UserInputState.Begin) and -1 or 0; self:UpdateMovement(inputState); return Enum.ContextActionResult.Pass
		end
		local function handleMoveRight(actionName, inputState, inputObject)
			self.rightValue = (inputState == Enum.UserInputState.Begin) and 1 or 0; self:UpdateMovement(inputState); return Enum.ContextActionResult.Pass
		end
		local function handleJumpAction(actionName, inputState, inputObject)
			self.jumpRequested = self.jumpEnabled and (inputState == Enum.UserInputState.Begin); self:UpdateJump(); return Enum.ContextActionResult.Pass
		end
		ContextActionService:BindActionAtPriority("moveForwardAction", handleMoveForward, false, self.CONTROL_ACTION_PRIORITY, Enum.PlayerActions.CharacterForward)
		ContextActionService:BindActionAtPriority("moveBackwardAction", handleMoveBackward, false, self.CONTROL_ACTION_PRIORITY, Enum.PlayerActions.CharacterBackward)
		ContextActionService:BindActionAtPriority("moveLeftAction", handleMoveLeft, false, self.CONTROL_ACTION_PRIORITY, Enum.PlayerActions.CharacterLeft)
		ContextActionService:BindActionAtPriority("moveRightAction", handleMoveRight, false, self.CONTROL_ACTION_PRIORITY, Enum.PlayerActions.CharacterRight)
		ContextActionService:BindActionAtPriority("jumpAction", handleJumpAction, false, self.CONTROL_ACTION_PRIORITY, Enum.PlayerActions.CharacterJump)
	end
	function Keyboard:UnbindContextActions()
		ContextActionService:UnbindAction("moveForwardAction"); ContextActionService:UnbindAction("moveBackwardAction")
		ContextActionService:UnbindAction("moveLeftAction"); ContextActionService:UnbindAction("moveRightAction")
		ContextActionService:UnbindAction("jumpAction")
	end
	function Keyboard:ConnectFocusEventListeners()
		local function onFocusReleased()
			self.moveVector = ZERO_VECTOR3; self.forwardValue = 0; self.backwardValue = 0
			self.leftValue = 0; self.rightValue = 0; self.jumpRequested = false; self:UpdateJump()
		end
		local function onTextFocusGained(textboxFocused) self.jumpRequested = false; self:UpdateJump() end
		self.textFocusReleasedConn = UserInputService.TextBoxFocusReleased:Connect(onFocusReleased)
		self.textFocusGainedConn = UserInputService.TextBoxFocused:Connect(onTextFocusGained)
		self.windowFocusReleasedConn = UserInputService.WindowFocused:Connect(onFocusReleased)
	end
	function Keyboard:DisconnectFocusEventListeners()
		if self.textFocusReleasedCon then self.textFocusReleasedCon:Disconnect(); self.textFocusReleasedCon = nil end
		if self.textFocusGainedConn then self.textFocusGainedConn:Disconnect(); self.textFocusGainedConn = nil end
		if self.windowFocusReleasedConn then self.windowFocusReleasedConn:Disconnect(); self.windowFocusReleasedConn = nil end
	end
	return Keyboard
end

function _Gamepad()
	local UserInputService = game:GetService("UserInputService")
	local ContextActionService = game:GetService("ContextActionService")
	local ZERO_VECTOR3 = Vector3.new(0,0,0)
	local NONE = Enum.UserInputType.None
	local thumbstickDeadzone = 0.2
	local BaseCharacterController = _BaseCharacterController()
	local Gamepad = setmetatable({}, BaseCharacterController)
	Gamepad.__index = Gamepad
	function Gamepad.new(CONTROL_ACTION_PRIORITY)
		local self = setmetatable(BaseCharacterController.new(), Gamepad)
		self.CONTROL_ACTION_PRIORITY = CONTROL_ACTION_PRIORITY
		self.forwardValue = 0; self.backwardValue = 0; self.leftValue = 0; self.rightValue = 0
		self.activeGamepad = NONE; self.gamepadConnectedConn = nil; self.gamepadDisconnectedConn = nil
		return self
	end
	function Gamepad:Enable(enable)
		if not UserInputService.GamepadEnabled then return false end
		if enable == self.enabled then return true end
		self.forwardValue = 0; self.backwardValue = 0; self.leftValue = 0; self.rightValue = 0
		self.moveVector = ZERO_VECTOR3; self.isJumping = false
		if enable then
			self.activeGamepad = self:GetHighestPriorityGamepad()
			if self.activeGamepad ~= NONE then self:BindContextActions(); self:ConnectGamepadConnectionListeners()
			else return false end
		else
			self:UnbindContextActions(); self:DisconnectGamepadConnectionListeners(); self.activeGamepad = NONE
		end
		self.enabled = enable; return true
	end
	function Gamepad:GetHighestPriorityGamepad()
		local connectedGamepads = UserInputService:GetConnectedGamepads()
		local bestGamepad = NONE
		for _, gamepad in pairs(connectedGamepads) do
			if gamepad.Value < bestGamepad.Value then bestGamepad = gamepad end
		end
		return bestGamepad
	end
	function Gamepad:BindContextActions()
		if self.activeGamepad == NONE then return false end
		local function handleJumpAction(actionName, inputState, inputObject)
			self.isJumping = (inputState == Enum.UserInputState.Begin); return Enum.ContextActionResult.Sink
		end
		local function handleThumbstickInput(actionName, inputState, inputObject)
			if inputState == Enum.UserInputState.Cancel then self.moveVector = ZERO_VECTOR3; return Enum.ContextActionResult.Sink end
			if self.activeGamepad ~= inputObject.UserInputType then return Enum.ContextActionResult.Pass end
			if inputObject.KeyCode ~= Enum.KeyCode.Thumbstick1 then return end
			if inputObject.Position.magnitude > thumbstickDeadzone then
				self.moveVector = Vector3.new(inputObject.Position.X, 0, -inputObject.Position.Y)
			else self.moveVector = ZERO_VECTOR3 end
			return Enum.ContextActionResult.Sink
		end
		ContextActionService:BindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2)
		ContextActionService:BindActionAtPriority("jumpAction", handleJumpAction, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.ButtonA)
		ContextActionService:BindActionAtPriority("moveThumbstick", handleThumbstickInput, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.Thumbstick1)
		return true
	end
	function Gamepad:UnbindContextActions()
		if self.activeGamepad ~= NONE then ContextActionService:UnbindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2) end
		ContextActionService:UnbindAction("moveThumbstick"); ContextActionService:UnbindAction("jumpAction")
	end
	function Gamepad:OnNewGamepadConnected()
		local bestGamepad = self:GetHighestPriorityGamepad()
		if bestGamepad == self.activeGamepad then return end
		if bestGamepad == NONE then warn("Gamepad: no connected gamepads"); self:UnbindContextActions(); return end
		if self.activeGamepad ~= NONE then self:UnbindContextActions() end
		self.activeGamepad = bestGamepad; self:BindContextActions()
	end
	function Gamepad:OnCurrentGamepadDisconnected()
		if self.activeGamepad ~= NONE then ContextActionService:UnbindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2) end
		local bestGamepad = self:GetHighestPriorityGamepad()
		if bestGamepad == NONE then self:UnbindContextActions(); self.activeGamepad = NONE
		else self.activeGamepad = bestGamepad; ContextActionService:BindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2) end
	end
	function Gamepad:ConnectGamepadConnectionListeners()
		self.gamepadConnectedConn = UserInputService.GamepadConnected:Connect(function() self:OnNewGamepadConnected() end)
		self.gamepadDisconnectedConn = UserInputService.GamepadDisconnected:Connect(function(gamepadEnum)
			if self.activeGamepad == gamepadEnum then self:OnCurrentGamepadDisconnected() end
		end)
	end
	function Gamepad:DisconnectGamepadConnectionListeners()
		if self.gamepadConnectedConn then self.gamepadConnectedConn:Disconnect(); self.gamepadConnectedConn = nil end
		if self.gamepadDisconnectedConn then self.gamepadDisconnectedConn:Disconnect(); self.gamepadDisconnectedConn = nil end
	end
	return Gamepad
end

-- ControlModule simplificado (solo Keyboard + Gamepad, sin Touch para mantener limpio)
function _ControlModule()
	local ControlModule = {}
	ControlModule.__index = ControlModule
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")
	local UserGameSettings = UserSettings():GetService("UserGameSettings")
	local Keyboard = _Keyboard()
	local Gamepad = _Gamepad()
	local CONTROL_ACTION_PRIORITY = Enum.ContextActionPriority.Default.Value

	local computerInputTypeToModuleMap = {
		[Enum.UserInputType.Keyboard] = Keyboard,
		[Enum.UserInputType.MouseButton1] = Keyboard,
		[Enum.UserInputType.MouseButton2] = Keyboard,
		[Enum.UserInputType.MouseButton3] = Keyboard,
		[Enum.UserInputType.MouseWheel] = Keyboard,
		[Enum.UserInputType.MouseMovement] = Keyboard,
		[Enum.UserInputType.Gamepad1] = Gamepad,
		[Enum.UserInputType.Gamepad2] = Gamepad,
		[Enum.UserInputType.Gamepad3] = Gamepad,
		[Enum.UserInputType.Gamepad4] = Gamepad,
	}
	local lastInputType

	function ControlModule.new()
		local self = setmetatable({}, ControlModule)
		self.controllers = {}
		self.activeControlModule = nil; self.activeController = nil
		self.moveFunction = Players.LocalPlayer.Move
		self.humanoid = nil
		self.lastInputType = Enum.UserInputType.None
		self.humanoidSeatedConn = nil

		Players.LocalPlayer.CharacterAdded:Connect(function(char) self:OnCharacterAdded(char) end)
		Players.LocalPlayer.CharacterRemoving:Connect(function(char) self:OnCharacterRemoving(char) end)
		if Players.LocalPlayer.Character then self:OnCharacterAdded(Players.LocalPlayer.Character) end

		RunService:BindToRenderStep("ControlScriptRenderstep", Enum.RenderPriority.Input.Value, function(dt) self:OnRenderStepped(dt) end)

		UserInputService.LastInputTypeChanged:Connect(function(newLastInputType)
			self:OnLastInputTypeChanged(newLastInputType)
		end)
		UserGameSettings:GetPropertyChangedSignal("ComputerMovementMode"):Connect(function() self:OnComputerMovementModeChange() end)
		Players.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function() self:OnComputerMovementModeChange() end)

		self:OnLastInputTypeChanged(UserInputService:GetLastInputType())
		return self
	end

	function ControlModule:GetMoveVector()
		if self.activeController then return self.activeController:GetMoveVector() end
		return Vector3.new(0,0,0)
	end
	function ControlModule:GetActiveController() return self.activeController end
	function ControlModule:IsJumping()
		if self.activeController then return self.activeController:GetIsJumping() end
		return false
	end

	function ControlModule:SwitchToController(controlModule)
		if not controlModule then
			if self.activeController then self.activeController:Enable(false) end
			self.activeController = nil; self.activeControlModule = nil
		else
			if not self.controllers[controlModule] then
				self.controllers[controlModule] = controlModule.new(CONTROL_ACTION_PRIORITY)
			end
			if self.activeController ~= self.controllers[controlModule] then
				if self.activeController then self.activeController:Enable(false) end
				self.activeController = self.controllers[controlModule]
				self.activeControlModule = controlModule
				self.activeController:Enable(true)
			end
		end
	end

	function ControlModule:OnLastInputTypeChanged(newLastInputType)
		lastInputType = newLastInputType
		local computerModule = computerInputTypeToModuleMap[lastInputType]
		if computerModule then self:SwitchToController(computerModule) end
	end

	function ControlModule:OnComputerMovementModeChange()
		local computerModule = computerInputTypeToModuleMap[lastInputType] or Keyboard
		self:SwitchToController(computerModule)
	end

	function ControlModule:OnRenderStepped(dt)
		if self.activeController and self.activeController.enabled and self.humanoid then
			self.activeController:OnRenderStepped(dt)
			local moveVector = self.activeController:GetMoveVector()
			local cameraRelative = self.activeController:IsMoveVectorCameraRelative()
			if cameraRelative then
				local camera = Workspace.CurrentCamera
				if camera then
					local c, s
					local _, _, _, R00, R01, R02, _, _, R12, _, _, R22 = camera.CFrame:GetComponents()
					if R12 < 1 and R12 > -1 then c = R22; s = R02
					else c = R00; s = -R01*math.sign(R12) end
					local norm = math.sqrt(c*c + s*s)
					moveVector = Vector3.new(
						(c*moveVector.x + s*moveVector.z)/norm, 0,
						(c*moveVector.z - s*moveVector.x)/norm
					)
				end
			end
			self.moveFunction(Players.LocalPlayer, moveVector, false)
			self.humanoid.Jump = self.activeController:GetIsJumping()
		end
	end

	function ControlModule:OnCharacterAdded(char)
		self.humanoid = char:FindFirstChildOfClass("Humanoid")
		while not self.humanoid do
			char.ChildAdded:wait()
			self.humanoid = char:FindFirstChildOfClass("Humanoid")
		end
		if self.humanoidSeatedConn then self.humanoidSeatedConn:Disconnect(); self.humanoidSeatedConn = nil end
	end

	function ControlModule:OnCharacterRemoving(char) self.humanoid = nil end

	return ControlModule.new()
end

-- CameraModule (versión mínima que soporta la cámara personalizada de gravedad)
function _CameraModule()
	local CameraModule = {}
	CameraModule.__index = CameraModule
	local FFlagUserCameraToggle do
		local ok, v = pcall(function() return UserSettings():IsUserFeatureEnabled("UserCameraToggle") end)
		FFlagUserCameraToggle = ok and v
	end
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local UserGameSettings = UserSettings():GetService("UserGameSettings")
	local CameraUtils = _CameraUtils()

	local IDENTITYCF = CFrame.new()
	local lastUpCFrame = IDENTITYCF

	function CameraModule.new()
		local self = setmetatable({}, CameraModule)
		self.activeCameraController = nil
		self.activeMouseLockController = nil
		self.UpVector = Vector3.new(0,1,0)
		self.TransitionRate = 0.30  -- cámara también rota más fluido
		self.UpCFrame = IDENTITYCF

		-- Para IsFirstPerson / IsMouseLocked / IsCamRelative
		RunService:BindToRenderStep("cameraRenderUpdate", Enum.RenderPriority.Camera.Value, function(dt) self:Update(dt) end)
		return self
	end

	local function getRotationBetween(u, v, axis)
		local dot, uxv = u:Dot(v), u:Cross(v)
		if (dot < -0.99999) then return CFrame.fromAxisAngle(axis, math.pi) end
		return CFrame.new(0, 0, 0, uxv.x, uxv.y, uxv.z, 1 + dot)
	end

	function CameraModule:GetUpVector(oldUpVector) return oldUpVector end

	function CameraModule:CalculateUpCFrame()
		local oldUpVector = self.UpVector
		local newUpVector = self:GetUpVector(oldUpVector)
		local backup = workspace.CurrentCamera.CFrame.RightVector
		local transitionCF = getRotationBetween(oldUpVector, newUpVector, backup)
		local vecSlerpCF = IDENTITYCF:Lerp(transitionCF, self.TransitionRate)
		self.UpVector = vecSlerpCF * oldUpVector
		self.UpCFrame = vecSlerpCF * self.UpCFrame
		lastUpCFrame = self.UpCFrame
	end

	function CameraModule:Update(dt)
		self:CalculateUpCFrame()
	end

	function CameraModule:IsFirstPerson() return false end
	function CameraModule:IsMouseLocked() return false end
	function CameraModule:IsToggleMode() return false end
	function CameraModule:IsCamRelative() return self:IsMouseLocked() or self:IsFirstPerson() end

	local Utils = _CameraUtils()
	function Utils.GetAngleBetweenXZVectors(v1, v2)
		local upCFrame = lastUpCFrame
		v1 = upCFrame:VectorToObjectSpace(v1)
		v2 = upCFrame:VectorToObjectSpace(v2)
		return math.atan2(v2.X*v1.Z-v2.Z*v1.X, v2.X*v1.X+v2.Z*v1.Z)
	end

	return CameraModule.new()
end

function _PlayerModule()
	local PlayerModule = {}
	PlayerModule.__index = PlayerModule
	function PlayerModule.new()
		local self = setmetatable({}, PlayerModule)
		self.cameras = _CameraModule()
		self.controls = _ControlModule()
		return self
	end
	function PlayerModule:GetCameras() return self.cameras end
	function PlayerModule:GetControls() return self.controls end
	return PlayerModule.new()
end

function _InitObjects()
	local model = game:GetObjects("rbxassetid://17267177523")[1]
	local SPHERE = model:WaitForChild("Sphere")
	local FLOOR = model:WaitForChild("Floor")
	local VFORCE = model:WaitForChild("VectorForce")
	local BGYRO = model:WaitForChild("BodyGyro")
	local function initObjects(self)
		local hrp = self.HRP
		local humanoid = self.Humanoid
		local sphere = SPHERE:Clone(); sphere.Parent = self.Character
		local floor = FLOOR:Clone(); floor.Parent = self.Character
		local isR15 = (humanoid.RigType == Enum.HumanoidRigType.R15)
		local height = isR15 and (humanoid.HipHeight + 0.05) or 2
		local weld = Instance.new("Weld")
		weld.C0 = CFrame.new(0, -height, 0.1); weld.Part0 = hrp; weld.Part1 = sphere; weld.Parent = sphere
		local weld2 = Instance.new("Weld")
		weld2.C0 = CFrame.new(0, -(height + 1.5), 0); weld2.Part0 = hrp; weld2.Part1 = floor; weld2.Parent = floor
		local gyro = BGYRO:Clone()
		gyro.CFrame = hrp.CFrame
		-- MaxTorque alto para que rote firme pero D alto para amortiguar rebotes
		gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
		gyro.D = 500
		gyro.P = 3000
		gyro.Parent = hrp
		local vForce = VFORCE:Clone()
		vForce.Attachment0 = isR15 and hrp:WaitForChild("RootRigAttachment") or hrp:WaitForChild("RootAttachment")
		vForce.Parent = hrp
		return sphere, gyro, vForce, floor
	end
	return initObjects
end

-- ============================================================
-- GravityController SIN sistema de animaciones propio
-- Las animaciones del personaje corren normalmente via Animate
-- ============================================================
function _GravityController()
	local ZERO = Vector3.new(0, 0, 0)
	local UNIT_Y = Vector3.new(0, 1, 0)
	local IDENTITYCF = CFrame.new()
	local JUMPMODIFIER = 1.15
	-- TRANSITION más alto = rotación de gravedad más rápida y fluida al escalar
	local TRANSITION = 0.35
	-- WALKF más alto = más fuerza horizontal, mejor adherencia a paredes y techos
	local WALKF = 100

	local RUNSERVICE = game:GetService("RunService")

	local InitObjects = _InitObjects()

	local GravityController = {}
	GravityController.__index = GravityController

	local function getRotationBetween(u, v, axis)
		local dot, uxv = u:Dot(v), u:Cross(v)
		if (dot < -0.99999) then return CFrame.fromAxisAngle(axis, math.pi) end
		return CFrame.new(0, 0, 0, uxv.x, uxv.y, uxv.z, 1 + dot)
	end

	local function lookAt(pos, forward, up)
		local r = forward:Cross(up)
		local u = r:Cross(forward)
		return CFrame.fromMatrix(pos, r.Unit, u.Unit)
	end

	local function getMass(array)
		local mass = 0
		for _, part in next, array do
			if part:IsA("BasePart") then mass = mass + part:GetMass() end
		end
		return mass
	end

	local ExecutedPlayerModule = _PlayerModule()

	function GravityController.new(player)
		local self = setmetatable({}, GravityController)

		local playerModule = ExecutedPlayerModule
		self.Controls = playerModule:GetControls()
		self.Camera  = playerModule:GetCameras()

		self.Player    = player
		self.Character = player.Character
		self.Humanoid  = player.Character:WaitForChild("Humanoid")
		self.HRP       = player.Character:WaitForChild("HumanoidRootPart")

		-- NO tocamos PlatformStand: el personaje sigue animándose normal
		-- self.Humanoid.PlatformStand = false  (ya es false por defecto)

		-- Colisionadores y fuerzas
		local collider, gyro, vForce, floor = InitObjects(self)
		floor.Touched:Connect(function() end)
		collider.Touched:Connect(function() end)
		self.Collider = collider
		self.VForce   = vForce
		self.Gyro     = gyro
		self.Floor    = floor

		-- Attachment a partes del mundo
		self.LastPart      = workspace.Terrain
		self.LastPartCFrame = IDENTITYCF

		-- Gravedad
		self.GravityUp = UNIT_Y
		self.Ignores   = {self.Character}

		-- La cámara adapta su "up" según la gravedad
		function self.Camera.GetUpVector(this, oldUpVector)
			return self.GravityUp
		end

		-- Masa
		self.CharacterMass = getMass(self.Character:GetDescendants())
		self.Character.AncestryChanged:Connect(function()
			self.CharacterMass = getMass(self.Character:GetDescendants())
		end)

		-- Estado de salto (simple, sin StateTracker)
		self.IsJumped    = false
		self.JumpTick    = tick()

		-- Conexiones
		self.JumpCon  = RUNSERVICE.RenderStepped:Connect(function(dt)
			if self.Controls:IsJumping() then self:OnJumpRequest() end
		end)
		self.DeathCon = self.Humanoid.Died:Connect(function() self:Destroy() end)
		self.SeatCon  = self.Humanoid.Seated:Connect(function(active) if active then self:Destroy() end end)
		self.HeartCon = RUNSERVICE.Heartbeat:Connect(function(dt) self:OnHeartbeatStep(dt) end)
		RUNSERVICE:BindToRenderStep("GravityStep", Enum.RenderPriority.Input.Value + 1, function(dt) self:OnGravityStep(dt) end)

		return self
	end

	function GravityController:Destroy()
		self.JumpCon:Disconnect()
		self.DeathCon:Disconnect()
		self.SeatCon:Disconnect()
		self.HeartCon:Disconnect()
		RUNSERVICE:UnbindFromRenderStep("GravityStep")
		self.Collider:Destroy()
		self.VForce:Destroy()
		self.Gyro:Destroy()
		-- No restauramos nada de animaciones porque nunca las desactivamos
		self.GravityUp = UNIT_Y
	end

	function GravityController:GetGravityUp(oldGravity) return oldGravity end

	function GravityController:IsGrounded(isJumpCheck)
		if not isJumpCheck then
			local parts = self.Floor:GetTouchingParts()
			for _, part in next, parts do
				if not part:IsDescendantOf(self.Character) then return true end
			end
		else
			if self.IsJumped then return false end
			local valid = {}
			local parts = self.Collider:GetTouchingParts()
			for _, part in next, parts do
				if not part:IsDescendantOf(self.Character) then table.insert(valid, part) end
			end
			if #valid > 0 then
				local max = math.cos(self.Humanoid.MaxSlopeAngle)
				local ray = Ray.new(self.Collider.Position, -10 * self.GravityUp)
				local hit, pos, normal = workspace:FindPartOnRayWithWhitelist(ray, valid, true)
				if hit and max <= self.GravityUp:Dot(normal) then return true end
			end
		end
		return false
	end

	function GravityController:OnJumpRequest()
		if not self.IsJumped and self:IsGrounded(true) then
			local hrpVel = self.HRP.Velocity
			self.HRP.Velocity = hrpVel + self.GravityUp * self.Humanoid.JumpPower * JUMPMODIFIER
			self.IsJumped = true
			self.JumpTick = tick()
			-- Resetear bandera de salto cuando toca el suelo de nuevo
			task.delay(0.5, function()
				self.IsJumped = false
			end)
		end
	end

	function GravityController:GetMoveVector()
		return self.Controls:GetMoveVector()
	end

	function GravityController:OnHeartbeatStep(dt)
		local ray = Ray.new(self.Collider.Position, -1.1 * self.GravityUp)
		local success, hit, pos, normal = pcall(function()
			return workspace:FindPartOnRayWithIgnoreList(ray, self.Ignores)
		end)
		local lastPart = self.LastPart
		if success and hit and lastPart and lastPart == hit then
			local offset = self.LastPartCFrame:ToObjectSpace(self.HRP.CFrame)
			self.HRP.CFrame = hit.CFrame:ToWorldSpace(offset)
		end
		self.LastPart      = hit
		self.LastPartCFrame = hit and hit.CFrame
	end

	function GravityController:OnGravityStep(dt)
		-- Actualizar vector de gravedad con transición escalada por dt
		-- Así va igual de rápido sin importar el framerate
		local oldGravity = self.GravityUp
		local newGravity = self:GetGravityUp(oldGravity)
		local rotation = getRotationBetween(oldGravity, newGravity, workspace.CurrentCamera.CFrame.RightVector)
		-- Usamos 1-(1-TRANSITION)^(dt*60) para que sea frame-rate independiente
		local alpha = 1 - (1 - TRANSITION)^(dt * 60)
		rotation = IDENTITYCF:Lerp(rotation, alpha)
		self.GravityUp = rotation * oldGravity

		-- Vector de movimiento en espacio mundo
		local camCF = workspace.CurrentCamera.CFrame
		local fDot = camCF.LookVector:Dot(newGravity)
		local cForward = math.abs(fDot) > 0.5 and -math.sign(fDot)*camCF.UpVector or camCF.LookVector
		local left    = cForward:Cross(-newGravity).Unit
		local forward = -left:Cross(newGravity).Unit

		local move = self:GetMoveVector()
		local worldMove = forward*move.z - left*move.x
		worldMove = worldMove:Dot(worldMove) > 1 and worldMove.Unit or worldMove
		local isInputMoving = worldMove:Dot(worldMove) > 0

		-- CFrame deseado del personaje
		local hrpCFLook = self.HRP.CFrame.LookVector
		local charF = hrpCFLook:Dot(forward)*forward + hrpCFLook:Dot(left)*left
		local charR = charF:Cross(newGravity).Unit
		local newCharCF = CFrame.fromMatrix(ZERO, charR, newGravity, -charF)

		local newCharRotation = IDENTITYCF
		if isInputMoving then
			-- Velocidad de giro adaptativa: más rápido cuando vas más rápido
			local speed = self.HRP.Velocity.Magnitude
			local turnAlpha = math.clamp(0.25 + speed * 0.035, 0.25, 0.85)
			newCharRotation = IDENTITYCF:Lerp(getRotationBetween(charF, worldMove, newGravity), turnAlpha)
		end

		-- Fuerzas de movimiento
		local g = workspace.Gravity
		-- Contrarrestar la gravedad de Roblox + aplicar la gravedad local
		local gForce  = g * self.CharacterMass * (UNIT_Y - newGravity)

		local cVelocity = self.HRP.Velocity
		local tVelocity = self.Humanoid.WalkSpeed * worldMove
		local gVelocity = cVelocity:Dot(newGravity) * newGravity
		local hVelocity = cVelocity - gVelocity

		-- Umbral bajo para no acumular fuerza innecesaria al estar quieto
		if hVelocity:Dot(hVelocity) < 0.25 then hVelocity = ZERO end

		local dVelocity = tVelocity - hVelocity

		-- Fuerza proporcional al error de velocidad, con cap más alto para paredes
		-- math.max(dt, 1/60) evita divisiones raras si dt es 0
		local walkForceM = math.min(15000, WALKF * self.CharacterMass * dVelocity.Magnitude / math.max(dt, 1/60))
		local walkForce  = walkForceM > 0 and dVelocity.Unit * walkForceM or ZERO

		-- Rotación final (respeta mouse lock si está activo)
		local charRotation = newCharRotation * newCharCF
		if self.Camera:IsCamRelative() then
			local lv  = workspace.CurrentCamera.CFrame.LookVector
			local hlv = lv - charRotation.UpVector:Dot(lv) * charRotation.UpVector
			charRotation = lookAt(ZERO, hlv, charRotation.UpVector)
		end

		-- Aplicar fuerzas y giroscopio
		self.VForce.Force = walkForce + gForce
		self.Gyro.CFrame  = charRotation
	end

	return GravityController
end

-- ============================================================
-- INICIO
-- ============================================================
local PLAYERS = game:GetService("Players")
local GravityController = _GravityController()

local plr = PLAYERS.LocalPlayer
local char

-- Esperar personaje
while true do
	wait(0.1)
	if plr.Character ~= nil then char = plr.Character; break end
end

local Controller = GravityController.new(plr)

-- ============================================================
-- GetGravityUp con raycasts (igual que el original)
-- ============================================================
local PI2 = math.pi*2
local ZERO = Vector3.new(0,0,0)

local LOWER_RADIUS_OFFSET         = 3
local NUM_DOWN_RAYS               = 24
local ODD_DOWN_RAY_START_RADIUS   = 3
local EVEN_DOWN_RAY_START_RADIUS  = 2
local ODD_DOWN_RAY_END_RADIUS     = 1.66666
local EVEN_DOWN_RAY_END_RADIUS    = 1
local NUM_FEELER_RAYS             = 12   -- más rayos laterales = detección más suave en bordes
local FEELER_LENGTH               = 3    -- detecta la pared un poco antes
local FEELER_START_OFFSET         = 2
local FEELER_RADIUS               = 3.5
local FEELER_APEX_OFFSET          = 1
local FEELER_WEIGHTING            = 4   -- menos peso = transición a pared más gradual

function GetGravityUp(self, oldGravityUp)
	local ignoreList = {}
	for i, player in next, PLAYERS:GetPlayers() do
		ignoreList[i] = player.Character
	end

	local hrpCF = self.HRP.CFrame
	local isR15 = (self.Humanoid.RigType == Enum.HumanoidRigType.R15)
	local origin = isR15 and hrpCF.p or hrpCF.p + 0.35*oldGravityUp
	local radialVector = math.abs(hrpCF.LookVector:Dot(oldGravityUp)) < 0.999
		and hrpCF.LookVector:Cross(oldGravityUp)
		or  hrpCF.RightVector:Cross(oldGravityUp)

	local centerRayLength = 25
	local centerRay = Ray.new(origin, -centerRayLength * oldGravityUp)
	local centerHit, _, centerHitNormal = workspace:FindPartOnRayWithIgnoreList(centerRay, ignoreList)

	local downHitCount, feelerHitCount = 0, 0
	local mainDownNormal = ZERO
	if centerHit then mainDownNormal = centerHitNormal end

	local downRaySum = ZERO
	for i = 1, NUM_DOWN_RAYS do
		local dtheta = PI2 * ((i-1)/NUM_DOWN_RAYS)
		local angleWeight = 0.25 + 0.75 * math.abs(math.cos(dtheta))
		local isEvenRay = (i%2 == 0)
		local startRadius = isEvenRay and EVEN_DOWN_RAY_START_RADIUS or ODD_DOWN_RAY_START_RADIUS
		local endRadius   = isEvenRay and EVEN_DOWN_RAY_END_RADIUS   or ODD_DOWN_RAY_END_RADIUS
		local offset = CFrame.fromAxisAngle(oldGravityUp, dtheta) * radialVector
		local dir = (LOWER_RADIUS_OFFSET * -oldGravityUp + (endRadius - startRadius) * offset)
		local ray = Ray.new(origin + startRadius * offset, centerRayLength * dir.unit)
		local ok, hit, _, hitNormal = pcall(function()
			return workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
		end)
		if ok and hit and hitNormal then
			downRaySum = downRaySum + angleWeight * hitNormal
			downHitCount = downHitCount + 1
		end
	end

	local feelerNormalSum = ZERO
	for i = 1, NUM_FEELER_RAYS do
		local dtheta = PI2 * ((i-1)/NUM_FEELER_RAYS)
		local angleWeight = 0.25 + 0.75 * math.abs(math.cos(dtheta))
		local offset = CFrame.fromAxisAngle(oldGravityUp, dtheta) * radialVector
		local dir = (FEELER_RADIUS * offset + LOWER_RADIUS_OFFSET * -oldGravityUp).unit
		local feelerOrigin = origin - FEELER_APEX_OFFSET * -oldGravityUp + FEELER_START_OFFSET * dir
		local ray = Ray.new(feelerOrigin, FEELER_LENGTH * dir)
		local ok, hit, _, hitNormal = pcall(function()
			return workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
		end)
		if ok and hit and hitNormal then
			feelerNormalSum = feelerNormalSum + FEELER_WEIGHTING * angleWeight * hitNormal
			feelerHitCount = feelerHitCount + 1
		end
	end

	if downHitCount + feelerHitCount > 0 then
		local normalSum = mainDownNormal + downRaySum + feelerNormalSum
		if normalSum ~= ZERO then return normalSum.unit end
	end

	return oldGravityUp
end

Controller.GetGravityUp = GetGravityUp
