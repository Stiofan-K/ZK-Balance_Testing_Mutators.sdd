--local base = piece ('base')

-- Doors and Propeller
local lpropeller, rpropeller = piece('lpropeller','rpropeller')

-- Wheels
local wheelbase, lwheelchassis, rwheelchassis = piece ('wheelbase', 'lwheelchassis', 'rwheelchassis')
local lwheels = { piece 'lwheel1', piece 'lwheel2', piece 'lwheel3', piece 'lwheel4'}
local rwheels = { piece 'rwheel1', piece 'rwheel2', piece 'rwheel3', piece 'rwheel4'}

-- Turret
local turretweapon,turretbarrel, firepoint, projectile = piece ('turret','barrel','firepoint','projectile')

local reload1,reload2,reload3 = piece('reload1','reload2','reload3')

local SIG_AIM = 2

local TURRET_TURN_SPEED = math.rad(90)
local BARREL_TURN_SPEED = math.rad(90)


local moving = false
local isAmphib = false

local function RestoreTurretAfterDelay()
	Sleep(6000)
	Turn(turretweapon, y_axis, 0, TURRET_TURN_SPEED/2)
	Turn(turretbarrel, x_axis, 0, BARREL_TURN_SPEED/2)
end

-- things are setup to be
local function Reload()
	Sleep(2000)
	Show(projectile)
	EmitSfx(projectile, 1024)
end

function script.QueryWeapon(num)
	return firepoint
end

function script.AimFromWeapon(num)
	return firepoint
end

function script.AimWeapon(num, heading, pitch)
	Signal(SIG_AIM)
	SetSignalMask(SIG_AIM)
	
	Turn(turretweapon, y_axis, heading, TURRET_TURN_SPEED)
	Turn(turretbarrel, x_axis, -pitch, BARREL_TURN_SPEED)
	WaitForTurn(turretweapon, y_axis)
	WaitForTurn(turretbarrel, x_axis)
	
	-- TODO Restore default would be good
	StartThread(RestoreTurretAfterDelay)
	return true
end

function script.EndBurst(num)
	Hide(projectile)
	StartThread(Reload)
end

-- Misc

local wheelTurnSpeed = 3
local wheelTurnMult = 20

function script.StartMoving()
	moving = true
	local x,y,z = Spring.GetUnitVelocity(unitID)
	wheelTurnSpeed = math.sqrt(x*x+y*y+z*z)*wheelTurnMult
	
	for i,wheel in ipairs(lwheels) do
		Spin(wheel, x_axis, wheelTurnSpeed)
	end
	for i,wheel in ipairs(rwheels) do
		Spin(wheel, x_axis, wheelTurnSpeed)
	end
	if isAmphib then
		Spin(lpropeller, z_axis, wheelTurnSpeed*3)
		Spin(rpropeller, z_axis, wheelTurnSpeed*3)
	end
end

function script.StopMoving()
	moving = false
	for i,wheel in ipairs(lwheels) do
		StopSpin(wheel,x_axis)
	end
	for i,wheel in ipairs(rwheels) do
		StopSpin(wheel,x_axis)
	end
	StopSpin(lpropeller, z_axis)
	StopSpin(rpropeller, z_axis)
end

local function AmphibControl(wantAmbhib)
	if wantAmbhib then
		--Turn(lwheelchassis, z_axis, 100, math.rad(60))
		--Turn(rwheelchassis, z_axis, -100, math.rad(60))
		isAmphib = true
	else
		--Turn(lwheelchassis, z_axis, 0, math.rad(60))
		--Turn(rwheelchassis, z_axis, 0, math.rad(60))
		isAmphib = false
	end
end

local function Wake()
	while true do
		if select(2, Spring.GetUnitPosition(unitID)) <= 0 then			
			StartThread(AmphibControl,true)
			
			if not Spring.GetUnitIsCloaked(unitID) and moving then	
				EmitSfx(lpropeller, 2)
				EmitSfx(rpropeller, 2)
				EmitSfx(lwheelchassis, 2)
				EmitSfx(rwheelchassis, 2)
			end
		else
			StartThread(AmphibControl,false)
		end
		Sleep(100)
	end
end

function script.Create()
	StartThread(GG.Script.SmokeUnit, unitID, {turretweapon})
	
	Hide(firepoint)
	
	local x,y,z = Spring.GetUnitVelocity(unitID)
	wheelTurnSpeed = math.sqrt(x*x+y*y+z*z)*10
	
	moving = false
	StartThread(Wake)
	Spin(projectile, y_axis, 2)
end


local explodables = {lwheelchassis, turretbarrel, piece('lwheel1'), lpropeller }
function script.Killed(recentDamage, maxHealth)
	local severity = recentDamage / maxHealth
	local brutal = severity > 0.5
	for i = 1, #explodables-1 do
		if math.random() < severity then
			Explode(explodables[i], SFX.FALL + (brutal and (SFX.SMOKE + SFX.FIRE) or 0))
		end
	end

	if not brutal then
		return 1
	else
		Explode(turretweapon, SFX.SHATTER)
		return 2
	end
end