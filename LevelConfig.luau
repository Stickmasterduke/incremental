--[[
	LevelConfig.luau
	Location: ReplicatedStorage/Modules/LevelConfig
	Type: ModuleScript

	XP curve, level-up item drop chances, and XP-per-combat formulas.
]]

local LevelConfig = {}

LevelConfig.MaxLevel = 100

-- XP required to go FROM level N to N+1
-- Curve: 200 * N^1.65 ? L1?2 ˜ 200, L10?11 ˜ 9k, L50?51 ˜ 120k
function LevelConfig.XPToNextLevel(level)
	if level >= LevelConfig.MaxLevel then return math.huge end
	return math.floor(200 * (level ^ 1.65))
end

-- XP rewarded on a combat WIN
-- base 40 + 20 per enemy tier + 100 bonus for bosses
-- win-streak multiplier: +8% per streak win, capped at 2x
function LevelConfig.GetCombatXP(enemyTier, isBoss, winStreak)
	local base = 40 + (enemyTier * 20)
	if isBoss then base = base + 100 end
	local streakMult = math.min(2.0, 1 + (math.min(winStreak, 13) * 0.08))
	return math.floor(base * streakMult)
end

-- Item drop CHANCE on level-up (0 to 1), scales with level
function LevelConfig.GetLevelUpDropChance(level)
	if level < 10  then return 0.35 end
	if level < 25  then return 0.55 end
	if level < 50  then return 0.75 end
	if level < 75  then return 0.90 end
	return 1.0  -- guaranteed at level 75+
end

-- Minimum rarity index that CAN drop at level-up
-- 1=Common 2=Uncommon 3=Rare 4=Epic 5=Legendary 6=Mythic
function LevelConfig.GetLevelUpMinRarity(level)
	if level < 10  then return 1 end
	if level < 25  then return 2 end
	if level < 50  then return 3 end
	if level < 75  then return 4 end
	return 5
end

return LevelConfig
