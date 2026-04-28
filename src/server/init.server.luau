local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local function connectKillPart(part)
	if not part:IsA("BasePart") then
		return
	end

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		if not character then
			return
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	end)
end

local function isKillPartName(name)
	return name == "KillPart" or name == "KillPartBlanca"
end

for _, instance in ipairs(workspace:GetDescendants()) do
	if isKillPartName(instance.Name) then
		connectKillPart(instance)
	end
end

workspace.DescendantAdded:Connect(function(instance)
	if isKillPartName(instance.Name) then
		connectKillPart(instance)
	end
end)

local activacion = workspace:WaitForChild("Activacion")
local killPartBlanca = workspace:WaitForChild("KillPartBlanca")
local partRoja = workspace:WaitForChild("PartRoja")
local originalKillPartBlancaCFrame = killPartBlanca.CFrame
local originalPartRojaCFrame = partRoja.CFrame

local isTweening = false
local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local function tweenParts(blancaTarget, rojaTarget)
	if isTweening then
		return
	end

	isTweening = true

	local tweenBlanca = TweenService:Create(killPartBlanca, tweenInfo, { CFrame = blancaTarget })
	local tweenRoja = TweenService:Create(partRoja, tweenInfo, { CFrame = rojaTarget })

	tweenBlanca:Play()
	tweenRoja:Play()
	tweenBlanca.Completed:Wait()

	isTweening = false
end

activacion.Touched:Connect(function(hit)
	local character = hit.Parent
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end

	local blancaTarget = partRoja.CFrame
	local rojaTarget = killPartBlanca.CFrame
	tweenParts(blancaTarget, rojaTarget)
end)

local function onCharacterAdded(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid")
	humanoid.Died:Connect(function()
		tweenParts(originalKillPartBlancaCFrame, originalPartRojaCFrame)
	end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(onCharacterAdded)
end)

for _, player in ipairs(Players:GetPlayers()) do
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
end
