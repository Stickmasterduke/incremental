--[[
	ClanConfig.luau
	Location: ReplicatedStorage/Modules/ClanConfig
	Type: ModuleScript
	JJK-themed clan passive boosts. Boosts apply in combat only.
	Players start with 5 free rolls. Additional rolls from Raid Shop only.
]]

local ClanConfig = {}

-- Total weight = 10000
ClanConfig.Clans = {
	{
		Id          = "common_sorcerer";
		Name        = "Common Sorcerer";
		Description = "No notable lineage. Pure grit and determination carry you forward.";
		Icon        = "?";
		Color       = Color3.fromRGB(180, 180, 180);
		Weight      = 4000;   -- 40%
		Rarity      = "Common";
		RarityColor = Color3.fromRGB(180, 180, 180);
		Boost = { AttackMult=1.02; HealthMult=1.02 };
	};
	{
		Id          = "nanami_clan";
		Name        = "Nanami Clan";
		Description = "Disciplined ratio technique practitioners. Precise and methodical fighters.";
		Icon        = "??";
		Color       = Color3.fromRGB(220, 180, 80);
		Weight      = 2500;   -- 25%
		Rarity      = "Uncommon";
		RarityColor = Color3.fromRGB(100, 220, 100);
		Boost = { AttackMult=1.08; DefenseMult=1.06 };
	};
	{
		Id          = "itadori_clan";
		Name        = "Itadori Clan";
		Description = "Superhuman physical ability. A body that defies all logical limits.";
		Icon        = "??";
		Color       = Color3.fromRGB(255, 120, 60);
		Weight      = 1500;   -- 15%
		Rarity      = "Rare";
		RarityColor = Color3.fromRGB(80, 140, 255);
		Boost = { HealthMult=1.15; AttackMult=1.10 };
	};
	{
		Id          = "fushiguro_clan";
		Name        = "Fushiguro Clan";
		Description = "Ten Shadows Technique lineage. Commands divine shikigami.";
		Icon        = "??";
		Color       = Color3.fromRGB(80, 140, 255);
		Weight      = 1000;   -- 10%
		Rarity      = "Rare";
		RarityColor = Color3.fromRGB(80, 140, 255);
		Boost = { AttackMult=1.14; SpeedMult=1.12; CritMult=1.10 };
	};
	{
		Id          = "kamo_clan";
		Name        = "Kamo Clan";
		Description = "Blood Manipulation. Control your own blood as an absolute weapon.";
		Icon        = "??";
		Color       = Color3.fromRGB(200, 40, 40);
		Weight      = 500;    -- 5%
		Rarity      = "Epic";
		RarityColor = Color3.fromRGB(180, 80, 255);
		Boost = { AttackMult=1.18; CritMult=1.15; HealthMult=1.10 };
	};
	{
		Id          = "zenin_clan";
		Name        = "Zenin Clan";
		Description = "Centuries of technique mastery. Ten sacred tools at your command.";
		Icon        = "??";
		Color       = Color3.fromRGB(180, 80, 255);
		Weight      = 400;    -- 4%
		Rarity      = "Epic";
		RarityColor = Color3.fromRGB(180, 80, 255);
		Boost = { AttackMult=1.22; DefenseMult=1.18; SpeedMult=1.15 };
	};
	{
		Id          = "gojo_clan";
		Name        = "Gojo Clan";
		Description = "Six Eyes and Limitless. The pinnacle of all sorcery bloodlines.";
		Icon        = "8";
		Color       = Color3.fromRGB(100, 200, 255);
		Weight      = 100;    -- 1%
		Rarity      = "Legendary";
		RarityColor = Color3.fromRGB(255, 170, 40);
		Boost = { AttackMult=1.35; DefenseMult=1.30; SpeedMult=1.25; CritMult=1.25; HealthMult=1.20 };
	};
}

function ClanConfig.GetById(id)
	for _, c in ipairs(ClanConfig.Clans) do
		if c.Id == id then return c end
	end
	return nil
end

function ClanConfig.RollClan()
	local totalWeight = 0
	for _, c in ipairs(ClanConfig.Clans) do totalWeight = totalWeight + c.Weight end
	local roll = math.random(1, totalWeight)
	local cumulative = 0
	for _, c in ipairs(ClanConfig.Clans) do
		cumulative = cumulative + c.Weight
		if roll <= cumulative then return c end
	end
	return ClanConfig.Clans[1]
end

-- Apply clan boosts to effective stats table (returns modified copy)
function ClanConfig.ApplyBoosts(stats, clanId)
	if not clanId then return stats end
	local clan = ClanConfig.GetById(clanId)
	if not clan or not clan.Boost then return stats end
	local s = {}
	for k, v in pairs(stats) do s[k] = v end
	local b = clan.Boost
	s.Attack     = math.floor(s.Attack    * (b.AttackMult  or 1))
	s.MaxHealth  = math.floor(s.MaxHealth * (b.HealthMult  or 1))
	s.Defense    = math.floor(s.Defense   * (b.DefenseMult or 1))
	s.Speed      = math.floor(s.Speed     * (b.SpeedMult   or 1))
	s.CritDamage = s.CritDamage           * (b.CritMult    or 1)
	return s
end

return ClanConfig
