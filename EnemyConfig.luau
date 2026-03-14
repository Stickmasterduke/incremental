--[[
	EnemyConfig.luau
	Location: ReplicatedStorage/Modules/EnemyConfig
	JJK-themed enemies. Chapters 9 = Jogo, 10 = Toji.
]]

local EnemyConfig = {}

EnemyConfig.TierNames = {
	[1] = "Grade 4";
	[2] = "Grade 3";
	[3] = "Grade 2";
	[4] = "Grade 1";
	[5] = "Special Grade";
	[6] = "Mythic";
}

EnemyConfig.TierColors = {
	[1] = Color3.fromRGB(180, 180, 180);
	[2] = Color3.fromRGB(120, 200, 120);
	[3] = Color3.fromRGB(80, 140, 255);
	[4] = Color3.fromRGB(180, 80, 255);
	[5] = Color3.fromRGB(255, 170, 40);
	[6] = Color3.fromRGB(255, 50, 50);
}

EnemyConfig.Enemies = {
	------------------------------------------------------------------------
	-- TIER 1 — Grade 4 Curses
	------------------------------------------------------------------------
	{
		Id="hollow_grunt"; Name="Grade 4 Curse"; Tier=1;
		Health=120; Attack=12; Defense=2; Speed=4;
		YenReward=25; EssenceReward=0; FragmentChance=0.03; IsBoss=false;
		Loot={}; Sprite="rbxassetid://0";
	};
	{
		Id="wandering_spirit"; Name="Cursed Spirit"; Tier=1;
		Health=160; Attack=15; Defense=3; Speed=6;
		YenReward=40; EssenceReward=0; FragmentChance=0.04; IsBoss=false;
		Loot={}; Sprite="rbxassetid://0";
	};
	{
		Id="shadow_wisp"; Name="Shadow Womb Curse"; Tier=1;
		Health=100; Attack=22; Defense=1; Speed=10;
		YenReward=35; EssenceReward=0; FragmentChance=0.03; IsBoss=false;
		Loot={{ MoveId="shadow_strike"; DropChance=0.07 }};
		Sprite="rbxassetid://0";
	};
	------------------------------------------------------------------------
	-- TIER 2 — Grade 3 Curses
	------------------------------------------------------------------------
	{
		Id="cursed_hound"; Name="Finger Bearer"; Tier=2;
		Health=300; Attack=30; Defense=8; Speed=7;
		YenReward=100; EssenceReward=0; FragmentChance=0.06; IsBoss=false;
		Loot={}; Sprite="rbxassetid://0";
	};
	{
		Id="oni_warrior"; Name="Vengeful Spirit"; Tier=2;
		Health=420; Attack=40; Defense=14; Speed=5;
		YenReward=140; EssenceReward=0; FragmentChance=0.07; IsBoss=false;
		Loot={{ MoveId="iron_fist"; DropChance=0.10 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="curse_king"; Name="Smallpox Deity"; Tier=2;
		Health=700; Attack=55; Defense=18; Speed=8;
		YenReward=400; EssenceReward=8; FragmentChance=0.22; IsBoss=true;
		Loot={{ MoveId="cursed_flame"; DropChance=0.18 }};
		Sprite="rbxassetid://0";
	};
	------------------------------------------------------------------------
	-- TIER 3 — Grade 2 Curses
	------------------------------------------------------------------------
	{
		Id="demon_soldier"; Name="Plasma Curse"; Tier=3;
		Health=800; Attack=65; Defense=22; Speed=8;
		YenReward=300; EssenceReward=2; FragmentChance=0.09; IsBoss=false;
		Loot={}; Sprite="rbxassetid://0";
	};
	{
		Id="blood_fiend"; Name="Dagon (Sealed)"; Tier=3;
		Health=650; Attack=85; Defense=10; Speed=14;
		YenReward=350; EssenceReward=2; FragmentChance=0.10; IsBoss=false;
		Loot={{ MoveId="blood_drain"; DropChance=0.09 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="demon_general_kuro"; Name="Hanami"; Tier=3;
		Health=1400; Attack=110; Defense=40; Speed=10;
		YenReward=900; EssenceReward=18; FragmentChance=0.28; IsBoss=true;
		Loot={{ MoveId="dark_slash"; DropChance=0.22 }};
		Sprite="rbxassetid://0";
	};
	------------------------------------------------------------------------
	-- TIER 4 — Grade 1 Curses
	------------------------------------------------------------------------
	{
		Id="nine_tailed_fox_cub"; Name="Grasshopper Curse"; Tier=4;
		Health=1600; Attack=130; Defense=50; Speed=18;
		YenReward=1400; EssenceReward=10; FragmentChance=0.12; IsBoss=false;
		Loot={{ MoveId="foxfire"; DropChance=0.10 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="thunder_serpent"; Name="Naoya Zenin"; Tier=4;
		Health=1900; Attack=155; Defense=60; Speed=22;
		YenReward=1800; EssenceReward=15; FragmentChance=0.14; IsBoss=false;
		Loot={{ MoveId="lightning_fang"; DropChance=0.09 }};
		Sprite="rbxassetid://0";
	};
	{	-- Chapter 9 enemy
		Id="azure_dragon"; Name="Jogo"; Tier=4;
		Health=3500; Attack=200; Defense=90; Speed=15;
		YenReward=5000; EssenceReward=60; FragmentChance=0.45; IsBoss=true;
		Loot={{ MoveId="dragon_breath"; DropChance=0.22 }};
		Sprite="rbxassetid://0";
	};
	------------------------------------------------------------------------
	-- TIER 5 — Special Grade
	------------------------------------------------------------------------
	{	-- Chapter 10 enemy
		Id="fallen_swordsman"; Name="Toji Fushiguro"; Tier=5;
		Health=4500; Attack=240; Defense=10; Speed=30;
		YenReward=7000; EssenceReward=40; FragmentChance=0.18; IsBoss=false;
		Loot={{ MoveId="void_slash"; DropChance=0.08 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="celestial_monk"; Name="Choso"; Tier=5;
		Health=4000; Attack=200; Defense=120; Speed=18;
		YenReward=6000; EssenceReward=36; FragmentChance=0.18; IsBoss=false;
		Loot={{ MoveId="holy_barrier"; DropChance=0.08 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="shogun_of_flames"; Name="Mahito (True Form)"; Tier=5;
		Health=8000; Attack=280; Defense=150; Speed=20;
		YenReward=30000; EssenceReward=200; FragmentChance=1.00; IsBoss=true;
		Loot={{ MoveId="inferno_domain"; DropChance=0.18 }};
		Sprite="rbxassetid://0";
	};
	------------------------------------------------------------------------
	-- TIER 6 — Mythic
	------------------------------------------------------------------------
	{
		Id="void_emperor"; Name="Kenjaku"; Tier=6;
		Health=18000; Attack=400; Defense=150; Speed=24;
		YenReward=100000; EssenceReward=1000; FragmentChance=0.85; IsBoss=false;
		Loot={{ MoveId="reality_tear"; DropChance=0.06 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="god_of_curses"; Name="Ryomen Sukuna"; Tier=6;
		Health=30000; Attack=560; Defense=200; Speed=30;
		YenReward=400000; EssenceReward=4000; FragmentChance=1.00; IsBoss=true;
		Loot={
			{ MoveId="domain_expansion"; DropChance=0.12 };
			{ MoveId="soul_reap";        DropChance=0.12 };
		};
		Sprite="rbxassetid://0";
	};

	------------------------------------------------------------------------
	-- STORY-EXCLUSIVE ENEMIES (Chapters 11-30)
	------------------------------------------------------------------------
	{
		Id="haruta_shigemo"; Name="Haruta Shigemo"; Tier=3;
		Health=950; Attack=90; Defense=20; Speed=16;
		YenReward=700; EssenceReward=5; FragmentChance=0.12; IsBoss=false;
		Loot={{ MoveId="quick_slash"; DropChance=0.12 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="uraume"; Name="Uraume"; Tier=5;
		Health=5000; Attack=220; Defense=140; Speed=20;
		YenReward=8000; EssenceReward=50; FragmentChance=0.20; IsBoss=false;
		Loot={{ MoveId="frost_wave"; DropChance=0.14 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="mahito_true"; Name="Mahito (Idle Transfiguration)"; Tier=5;
		Health=9000; Attack=310; Defense=160; Speed=22;
		YenReward=35000; EssenceReward=220; FragmentChance=1.00; IsBoss=true;
		Loot={{ MoveId="soul_reap"; DropChance=0.15 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="kenjaku_geto"; Name="Kenjaku (Geto's Body)"; Tier=5;
		Health=11000; Attack=340; Defense=170; Speed=22;
		YenReward=40000; EssenceReward=250; FragmentChance=1.00; IsBoss=true;
		Loot={{ MoveId="divine_judgement"; DropChance=0.14 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_early"; Name="Sukuna (2 Fingers)"; Tier=5;
		Health=12000; Attack=380; Defense=180; Speed=26;
		YenReward=45000; EssenceReward=280; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="void_slash"; DropChance=0.16 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_partial"; Name="Sukuna (4 Fingers)"; Tier=6;
		Health=20000; Attack=460; Defense=190; Speed=28;
		YenReward=120000; EssenceReward=800; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="reality_tear"; DropChance=0.14 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="ishigori"; Name="Ishigori Ryu"; Tier=6;
		Health=22000; Attack=480; Defense=160; Speed=25;
		YenReward=130000; EssenceReward=850; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="thunder_palm"; DropChance=0.18 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="yorozu"; Name="Yorozu"; Tier=6;
		Health=19000; Attack=440; Defense=200; Speed=30;
		YenReward=110000; EssenceReward=780; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="holy_barrier"; DropChance=0.15 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="kashimo"; Name="Hajime Kashimo"; Tier=6;
		Health=24000; Attack=510; Defense=140; Speed=35;
		YenReward=150000; EssenceReward=950; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="soul_reap"; DropChance=0.20 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="hakari"; Name="Kinji Hakari"; Tier=5;
		Health=16000; Attack=420; Defense=130; Speed=28;
		YenReward=80000; EssenceReward=550; FragmentChance=0.90; IsBoss=false;
		Loot={{ MoveId="healing_mantra"; DropChance=0.18 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="angel_hana"; Name="Angel (Hana Kurusu)"; Tier=5;
		Health=14000; Attack=360; Defense=160; Speed=22;
		YenReward=70000; EssenceReward=480; FragmentChance=0.85; IsBoss=false;
		Loot={{ MoveId="divine_judgement"; DropChance=0.20 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="takaba"; Name="Takaba"; Tier=5;
		Health=13000; Attack=350; Defense=150; Speed=20;
		YenReward=65000; EssenceReward=450; FragmentChance=0.80; IsBoss=false;
		Loot={{ MoveId="inferno_domain"; DropChance=0.18 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="kenjaku_final"; Name="Kenjaku (True Form)"; Tier=6;
		Health=28000; Attack=530; Defense=200; Speed=28;
		YenReward=200000; EssenceReward=1500; FragmentChance=1.00; IsBoss=true;
		Loot={{ MoveId="domain_expansion"; DropChance=0.15 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_10f"; Name="Sukuna (10 Fingers)"; Tier=6;
		Health=32000; Attack=580; Defense=210; Speed=30;
		YenReward=250000; EssenceReward=1800; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="reality_tear"; DropChance=0.18 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_15f"; Name="Sukuna (15 Fingers)"; Tier=6;
		Health=38000; Attack=620; Defense=220; Speed=32;
		YenReward=300000; EssenceReward=2200; FragmentChance=1.00; IsBoss=false;
		Loot={{ MoveId="soul_reap"; DropChance=0.20 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_20f"; Name="Sukuna (20 Fingers)"; Tier=6;
		Health=45000; Attack=680; Defense=230; Speed=35;
		YenReward=380000; EssenceReward=2800; FragmentChance=1.00; IsBoss=true;
		Loot={{ MoveId="domain_expansion"; DropChance=0.22 }};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_megumi"; Name="Sukuna (Megumi's Body)"; Tier=6;
		Health=50000; Attack=720; Defense=240; Speed=38;
		YenReward=450000; EssenceReward=3200; FragmentChance=1.00; IsBoss=true;
		Loot={
			{ MoveId="domain_expansion"; DropChance=0.25 };
			{ MoveId="reality_tear";     DropChance=0.25 };
		};
		Sprite="rbxassetid://0";
	};
	{
		Id="sukuna_final"; Name="Ryomen Sukuna (King of Curses)"; Tier=6;
		Health=75000; Attack=800; Defense=260; Speed=40;
		YenReward=1000000; EssenceReward=5000; FragmentChance=1.00; IsBoss=true;
		Loot={
			{ MoveId="domain_expansion"; DropChance=0.40 };
			{ MoveId="reality_tear";     DropChance=0.40 };
			{ MoveId="soul_reap";        DropChance=0.40 };
		};
		Sprite="rbxassetid://0";
	};
}

function EnemyConfig.GetById(id)
	for _, e in ipairs(EnemyConfig.Enemies) do
		if e.Id == id then return e end
	end
	return nil
end

function EnemyConfig.GetEnemiesForMaxTier(maxTier)
	local result = {}
	for _, e in ipairs(EnemyConfig.Enemies) do
		if e.Tier <= maxTier then table.insert(result, e) end
	end
	return result
end

function EnemyConfig.GetEnemiesAtTier(tier)
	local result = {}
	for _, e in ipairs(EnemyConfig.Enemies) do
		if e.Tier == tier then table.insert(result, e) end
	end
	return result
end

function EnemyConfig.PickRandom(maxTier)
	local roll = math.random(1, 100)
	local chosenTier
	if     roll <= 70 then chosenTier = maxTier
	elseif roll <= 95 then chosenTier = math.max(1, maxTier - 1)
	else                   chosenTier = math.max(1, maxTier - 2)
	end

	local pool = EnemyConfig.GetEnemiesAtTier(chosenTier)
	if #pool == 0 then pool = EnemyConfig.GetEnemiesAtTier(maxTier) end
	if #pool == 0 then return EnemyConfig.Enemies[1] end

	local weighted = {}
	for _, e in ipairs(pool) do
		local w = e.IsBoss and 1 or 3
		for _ = 1, w do table.insert(weighted, e) end
	end
	return weighted[math.random(1, #weighted)]
end

return EnemyConfig
