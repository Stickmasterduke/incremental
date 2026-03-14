--[[
	ClientController_client.luau  (StarterPlayerScripts)
	v4 ? Dialogue screen, combat VS layout, element-colored move buttons,
	     reworked Infinite Void VFX, Gojo raid intro dialogue.
]]

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Events = ReplicatedStorage:WaitForChild("Events", 30)
if not Events then warn("[Client] Events not found!") return end

local R = {
	DoWork=Events:WaitForChild("DoWork"); BuyWorker=Events:WaitForChild("BuyWorker");
	BuyWorkUpgrade=Events:WaitForChild("BuyWorkUpgrade"); BuyStatUpgrade=Events:WaitForChild("BuyStatUpgrade");
	StartCombat=Events:WaitForChild("StartCombat"); StartStoryCombat=Events:WaitForChild("StartStoryCombat");
	CombatMove=Events:WaitForChild("CombatMove"); EquipMove=Events:WaitForChild("EquipMove");
	UnequipMove=Events:WaitForChild("UnequipMove"); BuyMove=Events:WaitForChild("BuyMove");
	UpdateData=Events:WaitForChild("UpdateData"); CombatStarted=Events:WaitForChild("CombatStarted");
	CombatTurn=Events:WaitForChild("CombatTurn"); CombatEnd=Events:WaitForChild("CombatEnd");
	Notify=Events:WaitForChild("Notify"); GetData=Events:WaitForChild("GetData");
	UseItem=Events:WaitForChild("UseItem"); LevelUp=Events:WaitForChild("LevelUp");
	ItemDrop=Events:WaitForChild("ItemDrop"); StoryChapterComplete=Events:WaitForChild("StoryChapterComplete");
	StartRaid=Events:WaitForChild("StartRaid"); RaidMove=Events:WaitForChild("RaidMove");
	RaidStarted=Events:WaitForChild("RaidStarted"); RaidTurn=Events:WaitForChild("RaidTurn");
	RaidEnd=Events:WaitForChild("RaidEnd"); RaidUpdate=Events:WaitForChild("RaidUpdate");
	RollClan=Events:WaitForChild("RollClan"); BuyRaidItem=Events:WaitForChild("BuyRaidItem");
	GetRaidLeaderboard=Events:WaitForChild("GetRaidLeaderboard");
	GetRaidCooldown=Events:WaitForChild("GetRaidCooldown");
}

local Modules           = ReplicatedStorage:WaitForChild("Modules")
local MoveConfig        = require(Modules:WaitForChild("MoveConfig"))
local EnemyConfig       = require(Modules:WaitForChild("EnemyConfig"))
local WorkerConfig      = require(Modules:WaitForChild("WorkerConfig"))
local ProgressionConfig = require(Modules:WaitForChild("ProgressionConfig"))
local PlayerDataModule  = require(Modules:WaitForChild("PlayerDataModule"))
local LevelConfig       = require(Modules:WaitForChild("LevelConfig"))
local ItemConfig        = require(Modules:WaitForChild("ItemConfig"))
local StoryConfig       = require(Modules:WaitForChild("StoryConfig"))
local ClanConfig        = require(Modules:WaitForChild("ClanConfig"))

local localData=nil; local inCombat=false; local inRaid=false
local playerTurnActive=false; local combatInfo=nil
local raidBossMaxHp=250000; local raidPlayerMaxHp=100; local raidCooldownRemaining=0
local cbMoveBtns={}; local cbMoveBtns={}; local cbMoveCols={}; local rdMoveBtns={}
local lastUsedMoveId=nil
local CUSTOM_VFX_MOVES={
	basic_punch=true; quick_slash=true; guard_stance=true; shadow_strike=true;
	iron_fist=true; cursed_flame=true; frost_wave=true; blood_drain=true;
	dark_slash=true; thunder_palm=true; flame_burst=true; healing_mantra=true;
	foxfire=true; lightning_fang=true; dragon_breath=true; ice_coffin=true;
	void_slash=true; holy_barrier=true; inferno_domain=true; soul_mend=true;
	reality_tear=true; domain_expansion=true; soul_reap=true; divine_judgement=true;
}
local workerTimers={}; local WORKER_CYCLE=1

local UI={}; local CombatUI={}; local RaidUI={}; local StatsUI={}; local TopUI={}
local workerCards={}; local wuCards={}; local suCards={}
local stChapterBtns={}; local eqSlots={}; local rdLbRows={}

---------------------------------------------------------------------------
-- COLOUR PALETTE
---------------------------------------------------------------------------
local C={
	BG=Color3.fromRGB(8,6,16); BG_PANEL=Color3.fromRGB(14,10,28);
	BG_CARD=Color3.fromRGB(20,14,38); BG_CARD2=Color3.fromRGB(28,20,52);
	BORDER=Color3.fromRGB(48,36,80); ACCENT=Color3.fromRGB(130,45,230);
	ACCENT_LT=Color3.fromRGB(190,100,255); GOLD=Color3.fromRGB(255,210,55);
	GREEN=Color3.fromRGB(55,215,95); RED=Color3.fromRGB(255,55,55);
	RED_DIM=Color3.fromRGB(90,18,18); WHITE=Color3.fromRGB(228,222,242);
	GREY=Color3.fromRGB(108,98,138); BLUE=Color3.fromRGB(65,145,255);
	TEAL=Color3.fromRGB(45,195,170); ORANGE=Color3.fromRGB(255,138,45);
	PINK=Color3.fromRGB(255,75,195); VOID=Color3.fromRGB(80,0,160);
}

---------------------------------------------------------------------------
-- HELPERS
---------------------------------------------------------------------------
local function new(cls,props)
	local inst=Instance.new(cls)
	for k,v in pairs(props) do if k~="Parent" then pcall(function() inst[k]=v end) end end
	if props.Parent then inst.Parent=props.Parent end
	return inst
end
local function tw(obj,props,t,s,d)
	TweenService:Create(obj,TweenInfo.new(t or 0.22,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),props):Play()
end
local function corner(p,r) new("UICorner",{CornerRadius=UDim.new(0,r or 8);Parent=p}) end
local function stroke(p,col,th) return new("UIStroke",{Color=col or C.BORDER;Thickness=th or 1;
	ApplyStrokeMode=Enum.ApplyStrokeMode.Border;Parent=p}) end
local function pad(p,px) local v=UDim.new(0,px or 8)
	new("UIPadding",{PaddingTop=v;PaddingBottom=v;PaddingLeft=v;PaddingRight=v;Parent=p}) end
local function listL(p,gap)
	new("UIListLayout",{Padding=UDim.new(0,gap or 6);SortOrder=Enum.SortOrder.LayoutOrder;Parent=p}) end
local function gridL(p,cs,cp)
	new("UIGridLayout",{CellSize=cs;CellPadding=cp or UDim2.new(0,8,0,8);SortOrder=Enum.SortOrder.LayoutOrder;Parent=p}) end
local function fmt(n)
	n=math.floor(n or 0)
	if n>=1e12 then return ("%.2fT"):format(n/1e12) end
	if n>=1e9  then return ("%.2fB"):format(n/1e9)  end
	if n>=1e6  then return ("%.2fM"):format(n/1e6)  end
	if n>=1e3  then return ("%.1fK"):format(n/1e3)  end
	return tostring(n)
end

-- AutoSize frame
local function autoCard(parent, order, bgCol, padPx, gap)
	local f=new("Frame",{
		Size=UDim2.new(1,0,0,0); AutomaticSize=Enum.AutomaticSize.Y;
		BackgroundColor3=bgCol or C.BG_CARD; LayoutOrder=order or 0; Parent=parent;
	})
	corner(f,10); stroke(f,C.BORDER,1)
	local inner=new("Frame",{
		Size=UDim2.new(1,0,0,0); AutomaticSize=Enum.AutomaticSize.Y;
		BackgroundTransparency=1; Parent=f;
	})
	pad(inner,padPx or 10)
	listL(inner,gap or 6)
	return f,inner
end

-- Fixed-height card
local function fixCard(parent,order,h,bgCol)
	local f=new("Frame",{
		Size=UDim2.new(1,0,0,h); BackgroundColor3=bgCol or C.BG_CARD;
		LayoutOrder=order or 0; ClipsDescendants=false; Parent=parent;
	})
	corner(f,10); stroke(f,C.BORDER,1)
	return f
end

-- Section header
local function secHdr(parent,text,order,col)
	local f=new("Frame",{Size=UDim2.new(1,0,0,34);BackgroundColor3=C.BG_CARD2;LayoutOrder=order or 0;Parent=parent})
	corner(f,8); stroke(f,col or C.ACCENT,1)
	new("Frame",{Size=UDim2.new(0,3,0,18);Position=UDim2.new(0,8,0,8);BackgroundColor3=col or C.ACCENT;BorderSizePixel=0;Parent=f})
	new("TextLabel",{Size=UDim2.new(1,-22,1,0);Position=UDim2.new(0,14,0,0);BackgroundTransparency=1;
		Text=text;TextColor3=col or C.GOLD;Font=Enum.Font.GothamBold;TextSize=12;
		TextXAlignment=Enum.TextXAlignment.Left;Parent=f})
	return f
end

-- Scrolling frame
local function scrollList(parent,pos,size,gap)
	local s=new("ScrollingFrame",{Size=size or UDim2.new(1,0,1,0);Position=pos or UDim2.new(0,0,0,0);
		BackgroundTransparency=1;ScrollBarThickness=4;ScrollBarImageColor3=C.ACCENT;
		CanvasSize=UDim2.new(0,0,0,0);AutomaticCanvasSize=Enum.AutomaticSize.Y;Parent=parent})
	pad(s,10); listL(s,gap or 8)
	return s
end

local function makeBtn(parent,text,size,pos,col)
	col=col or C.ACCENT
	local btn=new("TextButton",{Size=size or UDim2.new(0,160,0,36);Position=pos or UDim2.new(0,0,0,0);
		BackgroundColor3=col;Text=text or "";TextColor3=C.WHITE;
		Font=Enum.Font.GothamBold;TextSize=13;AutoButtonColor=false;Parent=parent})
	corner(btn,7)
	new("Frame",{Size=UDim2.new(1,0,0.4,0);BackgroundColor3=Color3.new(1,1,1);BackgroundTransparency=0.91;BorderSizePixel=0;ZIndex=btn.ZIndex+1;Parent=btn})
	local oc=col
	btn.MouseEnter:Connect(function() tw(btn,{BackgroundColor3=Color3.fromRGB(
		math.min(255,col.R*255+24),math.min(255,col.G*255+24),math.min(255,col.B*255+24))},0.1) end)
	btn.MouseLeave:Connect(function() tw(btn,{BackgroundColor3=oc},0.14) end)
	btn.MouseButton1Down:Connect(function()
		tw(btn,{Size=UDim2.new(size and size.X.Scale or 0,math.max(0,(size and size.X.Offset or 0)-4),
			size and size.Y.Scale or 0,math.max(0,(size and size.Y.Offset or 0)-2))},0.06) end)
	btn.MouseButton1Up:Connect(function() tw(btn,{Size=size or UDim2.new(0,160,0,36)},0.08) end)
	return btn
end

-- Simple info row
local function infoRow(parent,label,col,order)
	local f=new("Frame",{Size=UDim2.new(1,0,0,28);BackgroundColor3=C.BG_CARD;LayoutOrder=order or 0;Parent=parent})
	corner(f,6); pad(f,8)
	new("TextLabel",{Size=UDim2.new(0.55,0,1,0);BackgroundTransparency=1;Text=label;
		TextColor3=col or C.WHITE;Font=Enum.Font.GothamBold;TextSize=11;TextXAlignment=Enum.TextXAlignment.Left;Parent=f})
	local vl=new("TextLabel",{Size=UDim2.new(0.45,0,1,0);Position=UDim2.new(0.55,0,0,0);
		BackgroundTransparency=1;Text="--";TextColor3=C.GREY;Font=Enum.Font.Gotham;
		TextSize=11;TextXAlignment=Enum.TextXAlignment.Right;Parent=f})
	return vl
end

---------------------------------------------------------------------------
-- SCREEN + ROOT  (defined early so dialogue overlay has sg to parent to)
---------------------------------------------------------------------------
local sg=new("ScreenGui",{Name="SoulSurgeUI";ResetOnSpawn=false;IgnoreGuiInset=true;
	ZIndexBehavior=Enum.ZIndexBehavior.Sibling;Parent=playerGui})
local root=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.BG;BorderSizePixel=0;Parent=sg})
new("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(10,6,22));
	ColorSequenceKeypoint.new(1,Color3.fromRGB(5,3,12))});Rotation=135;Parent=root})

---------------------------------------------------------------------------
-- DIALOGUE SCREEN  (must come after makeBtn and sg are defined)
---------------------------------------------------------------------------
local dialogueActive=false

local dialogueOverlay=new("Frame",{
	Size=UDim2.new(1,0,1,0);BackgroundColor3=Color3.fromRGB(0,0,0);
	BackgroundTransparency=1;ZIndex=80;Visible=false;Parent=sg})
new("UIGradient",{Color=ColorSequence.new({
	ColorSequenceKeypoint.new(0,Color3.fromRGB(4,2,14));
	ColorSequenceKeypoint.new(1,Color3.fromRGB(10,4,22))});
	Rotation=135;Parent=dialogueOverlay})

-- Title bar
local dlgTitleBar=new("Frame",{Size=UDim2.new(1,0,0,52);Position=UDim2.new(0,0,0,0);
	BackgroundColor3=Color3.fromRGB(10,6,26);BorderSizePixel=0;ZIndex=81;Parent=dialogueOverlay})
new("Frame",{Size=UDim2.new(1,0,0,1);Position=UDim2.new(0,0,1,-1);
	BackgroundColor3=C.ACCENT;BackgroundTransparency=0.4;BorderSizePixel=0;ZIndex=82;Parent=dlgTitleBar})
local dlgChapterNum=new("TextLabel",{Size=UDim2.new(0,60,1,0);Position=UDim2.new(0,18,0,0);
	BackgroundTransparency=1;Text="";TextColor3=C.ACCENT_LT;Font=Enum.Font.GothamBlack;
	TextSize=13;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=82;Parent=dlgTitleBar})
local dlgChapterTitle=new("TextLabel",{Size=UDim2.new(1,-160,1,0);Position=UDim2.new(0,80,0,0);
	BackgroundTransparency=1;Text="";TextColor3=C.WHITE;Font=Enum.Font.GothamBlack;
	TextSize=16;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=82;Parent=dlgTitleBar})
local dlgLineCounter=new("TextLabel",{Size=UDim2.new(0,80,1,0);Position=UDim2.new(1,-90,0,0);
	BackgroundTransparency=1;Text="1 / 1";TextColor3=C.GREY;Font=Enum.Font.Gotham;
	TextSize=11;TextXAlignment=Enum.TextXAlignment.Right;ZIndex=82;Parent=dlgTitleBar})

-- Portrait box
local dlgPortraitBox=new("Frame",{Size=UDim2.new(0,90,0,90);
	Position=UDim2.new(0,40,0.5,-24);
	BackgroundColor3=Color3.fromRGB(16,10,34);ZIndex=83;Parent=dialogueOverlay})
corner(dlgPortraitBox,12); stroke(dlgPortraitBox,C.ACCENT,2)
local dlgPortraitImg=new("ImageLabel",{
	Size=UDim2.new(1,0,1,0); BackgroundTransparency=1;
	Image=""; ScaleType=Enum.ScaleType.Crop; ZIndex=84; Parent=dlgPortraitBox})
corner(dlgPortraitImg,12)
local dlgPortraitLabel=new("TextLabel",{Size=UDim2.new(1,0,1,0);
	BackgroundTransparency=1;Text="";TextScaled=true;ZIndex=85;Parent=dlgPortraitBox})

local _playerHeadshot=""
task.spawn(function()
	local ok,thumb=pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)
	end)
	if ok and thumb then _playerHeadshot=thumb end
end)

local _gojoAsset=ReplicatedStorage:FindFirstChild("Gojo")
local _gojoImage=""
if _gojoAsset then
	if _gojoAsset:IsA("ImageLabel") or _gojoAsset:IsA("ImageButton") then _gojoImage=_gojoAsset.Image
	elseif _gojoAsset:IsA("Decal") then _gojoImage=_gojoAsset.Texture
	elseif _gojoAsset:IsA("StringValue") then _gojoImage=_gojoAsset.Value
	end
end
local _sukunaAsset=ReplicatedStorage:FindFirstChild("Sukuna")
local _sukunaImage=""
if _sukunaAsset then
	if _sukunaAsset:IsA("ImageLabel") or _sukunaAsset:IsA("ImageButton") then _sukunaImage=_sukunaAsset.Image
	elseif _sukunaAsset:IsA("Decal") then _sukunaImage=_sukunaAsset.Texture
	elseif _sukunaAsset:IsA("StringValue") then _sukunaImage=_sukunaAsset.Value
	end
end

-- Speech bubble
local dlgBubble=new("Frame",{
	Size=UDim2.new(1,-170,0,130);
	Position=UDim2.new(0,150,0.5,-52);
	BackgroundColor3=Color3.fromRGB(14,9,30);ZIndex=83;Parent=dialogueOverlay})
corner(dlgBubble,14); stroke(dlgBubble,C.ACCENT,1)
new("UIGradient",{Color=ColorSequence.new({
	ColorSequenceKeypoint.new(0,Color3.fromRGB(22,12,46));
	ColorSequenceKeypoint.new(1,Color3.fromRGB(10,6,22))});
	Rotation=150;Parent=dlgBubble})

local dlgSpeakerName=new("TextLabel",{Size=UDim2.new(1,-24,0,22);Position=UDim2.new(0,14,0,10);
	BackgroundTransparency=1;Text="";TextColor3=C.ACCENT_LT;Font=Enum.Font.GothamBlack;
	TextSize=13;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=84;Parent=dlgBubble})
local dlgLineText=new("TextLabel",{Size=UDim2.new(1,-28,0,80);Position=UDim2.new(0,14,0,34);
	BackgroundTransparency=1;Text="";TextColor3=C.WHITE;Font=Enum.Font.GothamMedium;
	TextSize=13;TextWrapped=true;TextXAlignment=Enum.TextXAlignment.Left;
	TextYAlignment=Enum.TextYAlignment.Top;ZIndex=84;Parent=dlgBubble})

-- Blinking advance cursor
local dlgCursor=new("TextLabel",{Size=UDim2.new(0,20,0,20);
	Position=UDim2.new(1,-26,1,-24);BackgroundTransparency=1;
	Text="\xe2\x96\xb6";TextColor3=C.ACCENT_LT;Font=Enum.Font.GothamBold;TextSize=14;
	ZIndex=84;Parent=dlgBubble})
task.spawn(function()
	while true do
		task.wait(0.55)
		tw(dlgCursor,{TextTransparency=1},0.25)
		task.wait(0.3)
		tw(dlgCursor,{TextTransparency=0},0.25)
	end
end)

-- Bottom button row
local dlgBtnRow=new("Frame",{Size=UDim2.new(1,0,0,64);Position=UDim2.new(0,0,1,-64);
	BackgroundColor3=Color3.fromRGB(8,5,18);BorderSizePixel=0;ZIndex=83;Parent=dialogueOverlay})
new("Frame",{Size=UDim2.new(1,0,0,1);Position=UDim2.new(0,0,0,0);
	BackgroundColor3=C.BORDER;BorderSizePixel=0;ZIndex=84;Parent=dlgBtnRow})
local dlgNextBtn=makeBtn(dlgBtnRow,"Next \xe2\x96\xb6",UDim2.new(0,160,0,40),UDim2.new(1,-176,0,12),C.ACCENT)
dlgNextBtn.ZIndex=85; dlgNextBtn.TextSize=14
local dlgBeginBtn=makeBtn(dlgBtnRow,"\xe2\x9a\x94 BEGIN",UDim2.new(0,200,0,40),UDim2.new(0.5,-100,0,12),C.RED)
dlgBeginBtn.ZIndex=85; dlgBeginBtn.TextSize=16; dlgBeginBtn.Visible=false

-- Speaker data
local SPEAKER_EMOJI={
	GOJO="???"; SUKUNA="??"; NANAMI="???"; MEGUMI="??";
	NOBARA="??"; ITADORI="??"; IJICHI="??"; TOJI="??";
	MAHITO="??"; KENJAKU="??"; JOGO="??"; CHOSO="??";
	URAUME="??"; HAKARI="??"; ANGEL="??"; TAKABA="??";
	NAOYA="??"; KASHIMO="?"; YOROZU="???"; ISHIGORI="??";
	HARUTA="???"; DAGON="??"; YOU="??";
	["SUKUNA (MEGUMI)"]="??"; ["KENJAKU (GETO'S BODY)"]="??";
	["SMALLPOX DEITY"]="??"; ["VENGEFUL SPIRIT"]="??";
}
local SPEAKER_COL={
	GOJO=Color3.fromRGB(100,210,255); SUKUNA=Color3.fromRGB(255,80,80);
	NANAMI=Color3.fromRGB(220,200,120); MEGUMI=Color3.fromRGB(100,160,255);
	NOBARA=Color3.fromRGB(255,120,180); TOJI=Color3.fromRGB(180,180,180);
	MAHITO=Color3.fromRGB(160,230,160); KENJAKU=Color3.fromRGB(180,80,255);
	JOGO=Color3.fromRGB(255,120,40); URAUME=Color3.fromRGB(180,230,255);
	KASHIMO=Color3.fromRGB(255,230,80); HAKARI=Color3.fromRGB(255,170,40);
	YOU=Color3.fromRGB(120,255,160); DEFAULT=C.ACCENT_LT;
}

local function parseDlgLine(raw)
	if not raw or raw=="" then return {speaker="";text=""} end
	local speaker,line=raw:match("^([A-Z][A-Z%s%(%)':]+):%s*(.+)$")
	if not speaker then return {speaker="";text=raw} end
	line=line:gsub('^"(.+)"$',"%1"):gsub("^'(.+)'$","%1")
	return {speaker=speaker:match("^%s*(.-)%s*$"); text=line}
end

local function showDialogue(lines, chTitle, chNum, chIcon, onBegin)
	if dialogueActive then return end
	dialogueActive=true

	local idx=1
	local total=#lines
	while lines[idx] and lines[idx]=="" do idx=idx+1 end
	if idx>total then dialogueActive=false; onBegin(); return end

	dlgChapterNum.Text = chNum and ("Ch."..tostring(chNum)) or ""
	dlgChapterTitle.Text = chTitle or ""

	dialogueOverlay.BackgroundTransparency=1
	dialogueOverlay.Visible=true
	tw(dialogueOverlay,{BackgroundTransparency=0.08},0.3)

	local nextConn; local beginConn; local bubbleConn

	local function doClose()
		if nextConn then nextConn:Disconnect(); nextConn=nil end
		if beginConn then beginConn:Disconnect(); beginConn=nil end
		if bubbleConn then bubbleConn:Disconnect(); bubbleConn=nil end
		tw(dialogueOverlay,{BackgroundTransparency=1},0.25)
		task.delay(0.28,function()
			dialogueOverlay.Visible=false
			dlgBeginBtn.Visible=false
			dlgNextBtn.Visible=true
			dialogueActive=false
			onBegin()
		end)
	end

	local function showLine(i)
		while lines[i] and lines[i]=="" and i<total do i=i+1 end
		idx=i
		local parsed=parseDlgLine(lines[i])
		local sp=parsed.speaker
		local spKey=sp:upper()
		local _isGojo=(spKey=="GOJO")
		local _isSukuna=(spKey=="SUKUNA" or spKey=="SUKUNA (MEGUMI)")
		local _isYou=(spKey=="YOU" or sp=="")
		if _isGojo and _gojoImage~="" then
			dlgPortraitImg.Image=_gojoImage
			dlgPortraitImg.Visible=true
			dlgPortraitLabel.Text=""
		elseif _isSukuna and _sukunaImage~="" then
			dlgPortraitImg.Image=_sukunaImage
			dlgPortraitImg.Visible=true
			dlgPortraitLabel.Text=""
		elseif _isYou and _playerHeadshot~="" then
			dlgPortraitImg.Image=_playerHeadshot
			dlgPortraitImg.Visible=true
			dlgPortraitLabel.Text=""
		else
			dlgPortraitImg.Image=""
			dlgPortraitImg.Visible=false
			dlgPortraitLabel.Text=SPEAKER_EMOJI[spKey] or SPEAKER_EMOJI[sp] or (chIcon or "??")
		end
		if sp~="" then
			dlgSpeakerName.Text=sp
			dlgSpeakerName.TextColor3=SPEAKER_COL[spKey] or SPEAKER_COL.DEFAULT
		else
			dlgSpeakerName.Text=""
		end
		local isBracket=parsed.text:sub(1,1)=="["
		dlgLineText.Text=parsed.text
		dlgLineText.TextColor3=isBracket and C.GREY or C.WHITE
		dlgLineCounter.Text=i.." / "..total
		local isLast=(i>=total)
		dlgNextBtn.Visible=not isLast
		dlgBeginBtn.Visible=isLast
	end

	showLine(idx)

	local function advance()
		if idx<total then idx=idx+1; showLine(idx) end
	end

	nextConn=dlgNextBtn.MouseButton1Click:Connect(advance)
	beginConn=dlgBeginBtn.MouseButton1Click:Connect(doClose)
	bubbleConn=dlgBubble.InputBegan:Connect(function(inp)
		if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
			if idx<total then advance() else doClose() end
		end
	end)
end

---------------------------------------------------------------------------
-- TOP BAR  (52px)
---------------------------------------------------------------------------
local TOP=52
do
	local tb=new("Frame",{Size=UDim2.new(1,0,0,TOP);BackgroundColor3=C.BG_PANEL;BorderSizePixel=0;ZIndex=10;Parent=root})
	new("Frame",{Size=UDim2.new(1,0,0,1);Position=UDim2.new(0,0,1,-1);BackgroundColor3=C.ACCENT;BackgroundTransparency=0.5;BorderSizePixel=0;ZIndex=11;Parent=tb})
	new("TextLabel",{Size=UDim2.new(0,175,1,0);Position=UDim2.new(0,12,0,0);BackgroundTransparency=1;
		Text="? SOUL SURGE";TextColor3=C.ACCENT_LT;Font=Enum.Font.GothamBlack;TextSize=19;
		TextXAlignment=Enum.TextXAlignment.Left;ZIndex=11;Parent=tb})
	local rankBadge=new("Frame",{Size=UDim2.new(0,158,0,34);Position=UDim2.new(0,192,0.5,-17);
		BackgroundColor3=Color3.fromRGB(24,12,48);ZIndex=11;Parent=tb})
	corner(rankBadge,8); stroke(rankBadge,C.ACCENT,1)
	new("Frame",{Size=UDim2.new(0,3,0.65,0);Position=UDim2.new(0,7,0.175,0);
		BackgroundColor3=C.GOLD;BorderSizePixel=0;ZIndex=12;Parent=rankBadge})
	new("TextLabel",{Size=UDim2.new(1,-14,0,11);Position=UDim2.new(0,13,0,3);
		BackgroundTransparency=1;Text="GRADE";TextColor3=C.GREY;
		Font=Enum.Font.GothamBold;TextSize=7;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=12;Parent=rankBadge})
	UI.rankLbl=new("TextLabel",{Size=UDim2.new(1,-14,0,18);Position=UDim2.new(0,13,0,13);
		BackgroundTransparency=1;Text="Unranked";TextColor3=C.GOLD;Font=Enum.Font.GothamBlack;
		TextSize=14;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=12;Parent=rankBadge})
	local function pill(xOff,txt,tc,bg,w)
		w=w or 126
		local f=new("Frame",{Size=UDim2.new(0,w,0,32);Position=UDim2.new(1,-(xOff+w),0.5,-16);
			BackgroundColor3=bg or C.BG_CARD;ZIndex=11;Parent=tb})
		corner(f,10); stroke(f,C.BORDER,1)
		local l=new("TextLabel",{Size=UDim2.new(1,-6,1,0);Position=UDim2.new(0,3,0,0);
			BackgroundTransparency=1;Text=txt;TextColor3=tc or C.WHITE;Font=Enum.Font.GothamBold;TextSize=12;ZIndex=12;Parent=f})
		return l
	end
	TopUI.yen      = pill(535,"\xa5 0",C.GOLD,Color3.fromRGB(36,28,6),130)
	TopUI.ess      = pill(398,"? 0",C.BLUE,Color3.fromRGB(6,16,40),130)
	TopUI.frag     = pill(261,"?? 0",C.ACCENT_LT,Color3.fromRGB(22,8,42),130)
	TopUI.token    = pill(126,"?? 0 RT",C.ORANGE,Color3.fromRGB(28,14,3),128)
	TopUI.clanRoll = pill(0,"?? 5",C.PINK,Color3.fromRGB(28,8,22),118)
end

---------------------------------------------------------------------------
-- LAYOUT
---------------------------------------------------------------------------
local LEFT_W=264; local TAB_H=44
local leftCol=new("Frame",{Size=UDim2.new(0,LEFT_W,1,-TOP);Position=UDim2.new(0,0,0,TOP);
	BackgroundColor3=C.BG_PANEL;BorderSizePixel=0;ZIndex=3;Parent=root})
new("Frame",{Size=UDim2.new(0,1,1,0);Position=UDim2.new(1,-1,0,0);BackgroundColor3=C.BORDER;BorderSizePixel=0;ZIndex=4;Parent=leftCol})
local tabBar=new("Frame",{Size=UDim2.new(1,-LEFT_W,0,TAB_H);Position=UDim2.new(0,LEFT_W,0,TOP);
	BackgroundColor3=C.BG_PANEL;BorderSizePixel=0;ZIndex=8;Parent=root})
new("Frame",{Size=UDim2.new(1,0,0,1);Position=UDim2.new(0,0,1,-1);BackgroundColor3=C.BORDER;BorderSizePixel=0;ZIndex=9;Parent=tabBar})
local contentArea=new("Frame",{Size=UDim2.new(1,-LEFT_W,1,-TOP-TAB_H);Position=UDim2.new(0,LEFT_W,0,TOP+TAB_H);
	BackgroundTransparency=1;ClipsDescendants=true;ZIndex=2;Parent=root})

-- 8 tabs
local tabBtns={}; local tabPanels={}; local curTab="Upgrades"
local TAB_DEFS={{"Upgrades","??"};{"Moves","??"};{"Combat","??"};{"Story","??"};
	{"Raids","?"};{"Clans","??"};{"Inventory","??"};{"Stats","??"}}
do
	local N=#TAB_DEFS
	for i,def in ipairs(TAB_DEFS) do
		local name,icon=def[1],def[2]; local on=(i==1)
		local btn=new("TextButton",{Size=UDim2.new(1/N,-2,0,TAB_H-8);Position=UDim2.new((i-1)/N,1,0,4);
			BackgroundColor3=on and C.ACCENT or Color3.fromRGB(0,0,0);BackgroundTransparency=on and 0 or 1;
			Text=icon.." "..name;TextColor3=on and C.WHITE or C.GREY;Font=Enum.Font.GothamBold;
			TextSize=9;AutoButtonColor=false;ZIndex=9;Parent=tabBar})
		corner(btn,6)
		new("Frame",{Name="UL";Size=UDim2.new(on and 0.55 or 0,0,0,2);Position=UDim2.new(0.225,0,1,-2);
			BackgroundColor3=C.GOLD;BackgroundTransparency=on and 0 or 1;BorderSizePixel=0;ZIndex=10;Parent=btn})
		tabBtns[name]=btn
		tabPanels[name]=new("Frame",{Name=name.."Panel";Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Visible=on;ZIndex=2;Parent=contentArea})
	end
end
local function switchTab(name)
	if curTab==name then return end; curTab=name
	for n,p in pairs(tabPanels) do
		if n==name then
			p.Position=UDim2.new(1,0,0,0); p.Visible=true
			tw(p,{Position=UDim2.new(0,0,0,0)},0.24,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		elseif p.Visible then
			local closing=p
			tw(closing,{Position=UDim2.new(-1,0,0,0)},0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.delay(0.2,function() closing.Visible=false end)
		end
	end
	for n,b in pairs(tabBtns) do
		local on=(n==name)
		tw(b,{BackgroundColor3=on and C.ACCENT or Color3.fromRGB(0,0,0);BackgroundTransparency=on and 0 or 1;TextColor3=on and C.WHITE or C.GREY},0.16)
		local ul=b:FindFirstChild("UL"); if ul then tw(ul,{Size=UDim2.new(on and 0.55 or 0,0,0,2);BackgroundTransparency=on and 0 or 1},0.18) end
	end
end
for n,b in pairs(tabBtns) do b.MouseButton1Click:Connect(function() switchTab(n) end) end

---------------------------------------------------------------------------
-- LEFT COLUMN
---------------------------------------------------------------------------
do
	local wb=new("TextButton",{Name="WorkBtn";Size=UDim2.new(1,-24,0,178);Position=UDim2.new(0,12,0,10);
		BackgroundColor3=C.BG_CARD;AutoButtonColor=false;Text="";ZIndex=4;Parent=leftCol})
	corner(wb,14); stroke(wb,C.ACCENT,2)
	new("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(30,12,60));
		ColorSequenceKeypoint.new(1,Color3.fromRGB(14,8,28))});Rotation=135;Parent=wb})
	local wGlow=new("Frame",{Size=UDim2.new(1,20,1,20);Position=UDim2.new(0,-10,0,-10);
		BackgroundColor3=C.ACCENT;BackgroundTransparency=0.88;ZIndex=3;Parent=wb}); corner(wGlow,20)
	local _workIconLbl=new("ImageLabel",{Size=UDim2.new(0,80,0,80);Position=UDim2.new(0.5,-40,0,8);
		BackgroundTransparency=1;Image="";ScaleType=Enum.ScaleType.Fit;ZIndex=5;Parent=wb})
	local _cei=ReplicatedStorage:FindFirstChild("CursedEnergyIcon")
	if _cei then
		if _cei:IsA("ImageLabel") or _cei:IsA("ImageButton") then _workIconLbl.Image=_cei.Image
		elseif _cei:IsA("Decal") then _workIconLbl.Image=_cei.Texture
		elseif _cei:IsA("StringValue") then _workIconLbl.Image=_cei.Value
		end
	end
	new("TextLabel",{Size=UDim2.new(1,0,0,22);Position=UDim2.new(0,0,0,58);BackgroundTransparency=1;
		Text="WORK";Font=Enum.Font.GothamBlack;TextSize=20;TextColor3=C.WHITE;ZIndex=5;Parent=wb})
	UI.workYenLbl=new("TextLabel",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,82);BackgroundTransparency=1;
		Text="\xa5+0 per click";TextColor3=C.GOLD;Font=Enum.Font.GothamBold;TextSize=13;ZIndex=5;Parent=wb})
	new("TextLabel",{Size=UDim2.new(1,0,0,13);Position=UDim2.new(0,0,0,104);BackgroundTransparency=1;
		Text="Click to earn Yen";TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;ZIndex=5;Parent=wb})

	local floatArea=new("Frame",{Size=UDim2.new(1,0,0,50);Position=UDim2.new(0,0,0,12);BackgroundTransparency=1;ZIndex=6;Parent=leftCol})
	local wkCool=false
	wb.MouseButton1Click:Connect(function()
		if wkCool then return end; wkCool=true
		tw(wb,{BackgroundColor3=Color3.fromRGB(42,20,80)},0.05); task.wait(0.05); tw(wb,{BackgroundColor3=C.BG_CARD},0.2)
		wGlow.BackgroundTransparency=0.55; tw(wGlow,{BackgroundTransparency=0.88},0.5,Enum.EasingStyle.Sine)
		R.DoWork:FireServer()
		local yen=localData and PlayerDataModule.GetWorkYen(localData) or 8
		local lbl=new("TextLabel",{Size=UDim2.new(0,120,0,28);Position=UDim2.new(0.5,-60,0.8,0);
			BackgroundTransparency=1;Text="+\xa5"..fmt(yen);TextColor3=C.GOLD;Font=Enum.Font.GothamBlack;
			TextSize=22;TextStrokeTransparency=0.4;TextStrokeColor3=Color3.fromRGB(60,35,0);ZIndex=7;Parent=floatArea})
		tw(lbl,{Position=UDim2.new(0.5,-60,-0.4,0);TextTransparency=1;TextStrokeTransparency=1},0.65)
		task.delay(0.7,function() if lbl.Parent then lbl:Destroy() end end)
		task.wait(WorkerConfig.ManualWork.CooldownSec); wkCool=false
	end)

	local ip=new("Frame",{Size=UDim2.new(1,-16,0,28);Position=UDim2.new(0,8,0,194);
		BackgroundColor3=C.BG_CARD;ZIndex=4;Parent=leftCol})
	corner(ip,8); stroke(ip,C.BORDER,1)
	UI.incomeLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="Income: \xa50/s";
		TextColor3=C.TEAL;Font=Enum.Font.GothamMedium;TextSize=11;ZIndex=5;Parent=ip})

	new("TextLabel",{Size=UDim2.new(1,-16,0,20);Position=UDim2.new(0,12,0,228);BackgroundTransparency=1;
		Text="??  WORKERS";TextColor3=C.GOLD;Font=Enum.Font.GothamBold;TextSize=11;
		TextXAlignment=Enum.TextXAlignment.Left;ZIndex=4;Parent=leftCol})

	local wScroll=new("ScrollingFrame",{Size=UDim2.new(1,0,1,-254);Position=UDim2.new(0,0,0,252);
		BackgroundTransparency=1;ScrollBarThickness=3;ScrollBarImageColor3=C.ACCENT;
		CanvasSize=UDim2.new(0,0,0,0);AutomaticCanvasSize=Enum.AutomaticSize.Y;ZIndex=4;Parent=leftCol})
	pad(wScroll,6); listL(wScroll,5)

	for _,wd in ipairs(WorkerConfig.Workers) do
		local card=new("Frame",{Size=UDim2.new(1,-12,0,50);BackgroundColor3=C.BG_CARD;LayoutOrder=wd.Tier;Parent=wScroll})
		corner(card,8); stroke(card,C.BORDER,1); pad(card,6)
		new("TextLabel",{Size=UDim2.new(1,-58,0,15);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;
			Text=wd.Icon.." "..wd.Name;TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=10;
			TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		local ipsL=new("TextLabel",{Size=UDim2.new(1,-58,0,12);Position=UDim2.new(0,0,0,17);BackgroundTransparency=1;
			Text="\xa5"..fmt(wd.IncomePerSec).."/s \xb7 0 owned";TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;
			TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		local hb=makeBtn(card,"Hire",UDim2.new(0,50,0,28),UDim2.new(1,-56,0,5),C.ACCENT); hb.TextSize=9
		hb.MouseButton1Click:Connect(function() R.BuyWorker:FireServer(wd.Id) end)
		local pgBg=new("Frame",{Size=UDim2.new(1,0,0,3);Position=UDim2.new(0,0,1,-9);
			BackgroundColor3=C.BORDER;BorderSizePixel=0;Parent=card}); corner(pgBg,2)
		local pgF=new("Frame",{Size=UDim2.new(0,0,1,0);BackgroundColor3=C.TEAL;BorderSizePixel=0;Parent=pgBg}); corner(pgF,2)
		workerCards[wd.Id]={Card=card;IpsL=ipsL;HireBtn=hb;PgF=pgF;Def=wd}
	end

	-- XP bar
	local xpBar=new("Frame",{Size=UDim2.new(1,0,0,40);Position=UDim2.new(0,0,1,-40);
		BackgroundColor3=Color3.fromRGB(10,6,24);BorderSizePixel=0;ZIndex=8;Parent=leftCol})
	new("Frame",{Size=UDim2.new(1,0,0,1);BackgroundColor3=C.BORDER;BorderSizePixel=0;ZIndex=9;Parent=xpBar})
	local xpF=new("Frame",{Size=UDim2.new(0,0,0,4);Position=UDim2.new(0,0,1,-4);
		BackgroundColor3=Color3.fromRGB(70,190,255);BorderSizePixel=0;ZIndex=9;Parent=xpBar}); corner(xpF,2)
	UI.xpFill=xpF
	local lvlBadge=new("Frame",{Size=UDim2.new(0,44,1,-6);Position=UDim2.new(0,6,0,3);
		BackgroundColor3=C.ACCENT;ZIndex=9;Parent=xpBar}); corner(lvlBadge,7)
	new("TextLabel",{Size=UDim2.new(1,0,0,10);Position=UDim2.new(0,0,0,2);BackgroundTransparency=1;
		Text="LVL";TextColor3=Color3.fromRGB(200,160,255);Font=Enum.Font.GothamBold;TextSize=7;ZIndex=10;Parent=lvlBadge})
	UI.lvlNumLbl=new("TextLabel",{Size=UDim2.new(1,0,0,22);Position=UDim2.new(0,0,0,10);BackgroundTransparency=1;
		Text="1";TextColor3=C.WHITE;Font=Enum.Font.GothamBlack;TextSize=20;ZIndex=10;Parent=lvlBadge})
	UI.xpLbl=new("TextLabel",{Size=UDim2.new(1,-56,0,32);Position=UDim2.new(0,52,0,4);BackgroundTransparency=1;
		Text="0 / 100 XP";TextColor3=Color3.fromRGB(150,200,255);Font=Enum.Font.GothamMedium;
		TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=10;Parent=xpBar})
end

---------------------------------------------------------------------------
-- UPGRADES TAB
---------------------------------------------------------------------------
do
	local p=tabPanels["Upgrades"]
	local s=scrollList(p)
	secHdr(s,"??  Work Power Upgrades",1)
	local SMET={hp_up={i="??";c=C.RED};atk_up={i="??";c=C.ORANGE};def_up={i="???";c=C.BLUE};spd_up={i="??";c=C.TEAL}}
	for i,u in ipairs(WorkerConfig.WorkUpgrades) do
		local c=fixCard(s,10+i,58); pad(c,10)
		new("TextLabel",{Size=UDim2.new(1,-120,0,17);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;
			Text=(u.Icon or "?").." "..u.Name;TextColor3=C.WHITE;Font=Enum.Font.GothamBold;
			TextSize=12;TextXAlignment=Enum.TextXAlignment.Left;Parent=c})
		local ll=new("TextLabel",{Size=UDim2.new(1,-120,0,13);Position=UDim2.new(0,0,0,19);BackgroundTransparency=1;
			Text="Lv 0 / "..u.MaxLevel.."  +\xa5"..u.BonusYen;TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;
			TextXAlignment=Enum.TextXAlignment.Left;Parent=c})
		local bb=makeBtn(c,"Upgrade",UDim2.new(0,110,0,34),UDim2.new(1,-118,0,12),C.ACCENT); bb.TextSize=10
		bb.MouseButton1Click:Connect(function() R.BuyWorkUpgrade:FireServer(u.Id) end)
		wuCards[u.Id]={L=ll;B=bb}
	end
	secHdr(s,"??  Combat Stat Upgrades",100)
	for i,u in ipairs(ProgressionConfig.StatUpgrades) do
		local m=SMET[u.Id] or {i="?";c=C.GOLD}
		local c=fixCard(s,110+i,58); pad(c,10)
		new("TextLabel",{Size=UDim2.new(1,-120,0,17);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;
			Text=m.i.." "..u.Stat.." +"..u.PerLevel.."/lv";TextColor3=C.WHITE;Font=Enum.Font.GothamBold;
			TextSize=12;TextXAlignment=Enum.TextXAlignment.Left;Parent=c})
		local ll=new("TextLabel",{Size=UDim2.new(1,-120,0,13);Position=UDim2.new(0,0,0,19);BackgroundTransparency=1;
			Text="Lv 0 / "..u.MaxLevel;TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;
			TextXAlignment=Enum.TextXAlignment.Left;Parent=c})
		local bb=makeBtn(c,"Upgrade",UDim2.new(0,110,0,34),UDim2.new(1,-118,0,12),m.c); bb.TextSize=10
		bb.MouseButton1Click:Connect(function() R.BuyStatUpgrade:FireServer(u.Id) end)
		suCards[u.Id]={L=ll;B=bb;Meta=m}
	end
end

---------------------------------------------------------------------------
-- MOVES TAB
---------------------------------------------------------------------------
local ELEM_COL={Physical=Color3.fromRGB(210,210,255);Dark=Color3.fromRGB(110,0,200);
	Fire=Color3.fromRGB(255,100,0);Ice=Color3.fromRGB(80,200,255);Lightning=Color3.fromRGB(255,225,0);
	Holy=Color3.fromRGB(255,250,160);Void=Color3.fromRGB(80,0,180);Poison=Color3.fromRGB(90,210,70)}
local ELEM_ICON={Physical="??";Dark="??";Fire="??";Ice="??";Lightning="?";Holy="?";Void="??";Poison="??"}
local TIER_NAME={"Common";"Uncommon";"Rare";"Epic";"Legendary";"Mythic"}
local TIER_COL={C.GREY;C.GREEN;C.BLUE;C.ACCENT_LT;C.GOLD;C.RED}
local EFF_ICON={Burn="??";Poison="??";Freeze="??";Stun="??";Lifesteal="??";Heal="??";Shield="???";AtkUp="??";DefDown="??"}

do
	local p=tabPanels["Moves"]
	local eqRow=new("Frame",{Size=UDim2.new(1,0,0,80);BackgroundColor3=C.BG_CARD;Parent=p})
	stroke(eqRow,C.BORDER,1)
	new("TextLabel",{Size=UDim2.new(1,0,0,22);Position=UDim2.new(0,12,0,4);BackgroundTransparency=1;
		Text="??  EQUIPPED MOVES";TextColor3=C.GOLD;Font=Enum.Font.GothamBold;TextSize=11;
		TextXAlignment=Enum.TextXAlignment.Left;Parent=eqRow})
	for i=1,4 do
		local sf=new("Frame",{Size=UDim2.new(0.25,-6,0,50);Position=UDim2.new((i-1)*0.25,i==1 and 4 or 6,0,26);
			BackgroundColor3=C.BG_CARD2;Parent=eqRow}); corner(sf,7); stroke(sf,C.BORDER,1)
		local el=new("TextLabel",{Size=UDim2.new(1,-26,1,0);Position=UDim2.new(0,4,0,0);BackgroundTransparency=1;
			Text="(empty)";TextColor3=C.GREY;Font=Enum.Font.GothamBold;TextSize=9;
			TextTruncate=Enum.TextTruncate.AtEnd;TextXAlignment=Enum.TextXAlignment.Left;Parent=sf})
		local rb=new("TextButton",{Size=UDim2.new(0,22,0,22);Position=UDim2.new(1,-24,0.5,-11);
			BackgroundColor3=C.RED_DIM;Text="?";TextColor3=C.WHITE;Font=Enum.Font.GothamBold;
			TextSize=9;Visible=false;Parent=sf}); corner(rb,5)
		eqSlots[i]={F=sf;L=el;R=rb;Id=nil}
	end
	local ms=new("ScrollingFrame",{Size=UDim2.new(1,0,1,-80);Position=UDim2.new(0,0,0,80);
		BackgroundTransparency=1;ScrollBarThickness=4;ScrollBarImageColor3=C.ACCENT;
		CanvasSize=UDim2.new(0,0,0,0);AutomaticCanvasSize=Enum.AutomaticSize.Y;Parent=p})
	pad(ms,8); gridL(ms,UDim2.new(0.5,-6,0,138))
	UI.moveScroll=ms
end

---------------------------------------------------------------------------
-- COMBAT TAB  (VS layout)
---------------------------------------------------------------------------
do
	local p=tabPanels["Combat"]

	-- Background image
	do
		local imgLbl=new("ImageLabel",{
			Size=UDim2.new(1,0,1,0); Position=UDim2.new(0,0,0,0);
			BackgroundTransparency=1; ImageTransparency=0.38;
			ScaleType=Enum.ScaleType.Crop; ZIndex=1; Parent=p;
		})
		local ok,imgSrc=pcall(function()
			local asset=ReplicatedStorage:WaitForChild("GojoVsSukuna",4)
			if asset then
				if asset:IsA("ImageLabel") or asset:IsA("ImageButton") then return asset.Image
				elseif asset:IsA("Decal") then return asset.Texture
				elseif asset:IsA("StringValue") then return asset.Value
				end
			end
			return nil
		end)
		if ok and imgSrc and imgSrc~="" then
			imgLbl.Image=imgSrc
		else
			imgLbl.BackgroundTransparency=0
			imgLbl.BackgroundColor3=Color3.fromRGB(4,2,14)
			new("UIGradient",{Color=ColorSequence.new({
				ColorSequenceKeypoint.new(0,Color3.fromRGB(14,0,36));
				ColorSequenceKeypoint.new(0.5,Color3.fromRGB(4,2,14));
				ColorSequenceKeypoint.new(1,Color3.fromRGB(20,4,40))});
				Rotation=135;Parent=imgLbl})
		end
	end

	UI.fightBtn=makeBtn(p,"??  FIGHT",UDim2.new(0,220,0,56),UDim2.new(0.5,-110,0.42,0),C.RED)
	UI.fightBtn.TextSize=16; UI.fightBtn.ZIndex=3

	local arena=new("Frame",{Size=UDim2.new(1,-16,1,-16);Position=UDim2.new(0,8,0,8);
		BackgroundColor3=C.BG_CARD;Visible=false;ZIndex=2;Parent=p})
	corner(arena,12); stroke(arena,C.BORDER,1); UI.arena=arena

	-- -- COMBATANTS ROW (200px) --------------------------------------------
	local combatRow=new("Frame",{Size=UDim2.new(1,-16,0,200);Position=UDim2.new(0,8,0,8);
		BackgroundTransparency=1;Parent=arena})

	-- PLAYER COLUMN (left 44%)
	local plPan=new("Frame",{Size=UDim2.new(0.44,0,1,0);Position=UDim2.new(0,0,0,0);
		BackgroundTransparency=1;Parent=combatRow}); CombatUI.plPan=plPan

	CombatUI.plAvatar=new("ImageLabel",{Size=UDim2.new(0,90,0,90);Position=UDim2.new(0.5,-45,0,0);
		BackgroundColor3=Color3.fromRGB(20,14,38);Image="";ZIndex=3;Parent=plPan})
	corner(CombatUI.plAvatar,12); stroke(CombatUI.plAvatar,C.ACCENT,2)

	CombatUI.plName=new("TextLabel",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,96);
		BackgroundTransparency=1;Text=player.Name;TextColor3=C.BLUE;Font=Enum.Font.GothamBold;
		TextSize=11;TextXAlignment=Enum.TextXAlignment.Center;Parent=plPan})

	local phBg=new("Frame",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,118);
		BackgroundColor3=Color3.fromRGB(8,28,8);Parent=plPan}); corner(phBg,5)
	CombatUI.plHpFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.GREEN;Parent=phBg}); corner(CombatUI.plHpFill,5)
	CombatUI.plHpLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="";
		TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=9;ZIndex=2;Parent=phBg})

	CombatUI.plAtk=new("TextLabel",{Size=UDim2.new(1,0,0,16);Position=UDim2.new(0,0,0,142);
		BackgroundTransparency=1;Text="ATK: --";TextColor3=C.RED;Font=Enum.Font.GothamBold;
		TextSize=10;TextXAlignment=Enum.TextXAlignment.Center;Parent=plPan})

	CombatUI.plShield=new("TextLabel",{Size=UDim2.new(1,0,0,14);Position=UDim2.new(0,0,0,160);
		BackgroundTransparency=1;Text="";TextColor3=C.BLUE;Font=Enum.Font.Gotham;TextSize=9;
		TextXAlignment=Enum.TextXAlignment.Center;Parent=plPan})

	-- VS LABEL (centre 12%)
	new("TextLabel",{Size=UDim2.new(0.12,0,0,30);Position=UDim2.new(0.44,0,0,85);
		BackgroundTransparency=1;Text="VS";TextColor3=C.WHITE;Font=Enum.Font.GothamBlack;
		TextSize=18;TextXAlignment=Enum.TextXAlignment.Center;Parent=combatRow})

	-- ENEMY COLUMN (right 44%)
	local enPan=new("Frame",{Size=UDim2.new(0.44,0,1,0);Position=UDim2.new(0.56,0,0,0);
		BackgroundTransparency=1;Parent=combatRow}); CombatUI.enPan=enPan

	local enIconBox=new("Frame",{Size=UDim2.new(0,90,0,90);Position=UDim2.new(0.5,-45,0,0);
		BackgroundColor3=C.RED_DIM;ZIndex=3;Parent=enPan}); corner(enIconBox,12); stroke(enIconBox,C.RED,2)
	CombatUI.enImg=new("ImageLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;
		Image="";ScaleType=Enum.ScaleType.Crop;ZIndex=4;Parent=enIconBox})
	corner(CombatUI.enImg,12)
	CombatUI.enIcon=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;
		Text="";TextScaled=true;ZIndex=5;Parent=enIconBox})

	CombatUI.enName=new("TextLabel",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,96);
		BackgroundTransparency=1;Text="Enemy";TextColor3=C.RED;Font=Enum.Font.GothamBold;
		TextSize=11;TextXAlignment=Enum.TextXAlignment.Center;Parent=enPan})

	CombatUI.enTier=new("TextLabel",{Size=UDim2.new(1,0,0,14);Position=UDim2.new(0,0,0,0);
		BackgroundTransparency=1;Text="";TextColor3=C.GREY;Font=Enum.Font.GothamMedium;
		TextSize=9;TextXAlignment=Enum.TextXAlignment.Center;Visible=false;Parent=enPan})

	local ehBg=new("Frame",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,118);
		BackgroundColor3=Color3.fromRGB(28,8,8);Parent=enPan}); corner(ehBg,5)
	CombatUI.enHpFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.RED;Parent=ehBg}); corner(CombatUI.enHpFill,5)
	CombatUI.enHpLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="";
		TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=9;ZIndex=2;Parent=ehBg})

	CombatUI.enStat=new("TextLabel",{Size=UDim2.new(1,0,0,16);Position=UDim2.new(0,0,0,142);
		BackgroundTransparency=1;Text="ATK: --";TextColor3=C.RED;Font=Enum.Font.GothamBold;
		TextSize=10;TextXAlignment=Enum.TextXAlignment.Center;Parent=enPan})

	-- -- LOG ---------------------------------------------------------------
	local logF=new("Frame",{Size=UDim2.new(1,-16,0,50);Position=UDim2.new(0,8,0,214);
		BackgroundColor3=C.BG_CARD2;Parent=arena}); corner(logF,8); stroke(logF,C.BORDER,1); pad(logF,7)
	CombatUI.logLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="";
		TextColor3=C.WHITE;Font=Enum.Font.Gotham;TextSize=10;TextWrapped=true;
		TextYAlignment=Enum.TextYAlignment.Top;TextXAlignment=Enum.TextXAlignment.Left;Parent=logF})

	-- -- SKILLS LABEL ------------------------------------------------------
	new("TextLabel",{Size=UDim2.new(1,-16,0,22);Position=UDim2.new(0,8,0,270);
		BackgroundTransparency=1;Text="Skills";TextColor3=C.BLUE;Font=Enum.Font.GothamBold;
		TextSize=12;TextXAlignment=Enum.TextXAlignment.Left;Parent=arena})

	-- -- MOVE BUTTONS ------------------------------------------------------
	local mbF=new("Frame",{Size=UDim2.new(1,-16,0,104);Position=UDim2.new(0,8,0,298);
		BackgroundTransparency=1;Parent=arena}); UI.moveBtnFrame=mbF
	gridL(mbF,UDim2.new(0.48,0,0,46))

	-- Result overlay
	local ro=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=Color3.fromRGB(0,0,0);
		BackgroundTransparency=0.32;Visible=false;ZIndex=12;Parent=arena}); corner(ro,12); CombatUI.resOverlay=ro
	CombatUI.resLbl=new("TextLabel",{Size=UDim2.new(0.85,0,0,48);Position=UDim2.new(0.075,0,0.22,0);
		BackgroundTransparency=1;Text="VICTORY!";TextColor3=C.GOLD;Font=Enum.Font.GothamBlack;TextSize=30;ZIndex=13;Parent=ro})
	CombatUI.rewLbl=new("TextLabel",{Size=UDim2.new(0.85,0,0,90);Position=UDim2.new(0.075,0,0.42,0);
		BackgroundTransparency=1;Text="";TextColor3=C.WHITE;Font=Enum.Font.GothamMedium;TextSize=12;TextWrapped=true;ZIndex=13;Parent=ro})
	local cBtn=makeBtn(ro,"Continue ??",UDim2.new(0,200,0,42),UDim2.new(0.5,-100,0.75,0),C.ACCENT); cBtn.ZIndex=13
	cBtn.MouseButton1Click:Connect(function() inCombat=false; ro.Visible=false; arena.Visible=false; UI.fightBtn.Visible=true end)
	UI.fightBtn.MouseButton1Click:Connect(function() if inCombat or inRaid then return end; R.StartCombat:FireServer() end)
end

---------------------------------------------------------------------------
-- VFX
---------------------------------------------------------------------------
local VFX_ELEM={Physical=Color3.fromRGB(220,215,255);Dark=Color3.fromRGB(110,0,200);Fire=Color3.fromRGB(255,100,0);
	Ice=Color3.fromRGB(80,200,255);Lightning=Color3.fromRGB(255,225,0);Holy=Color3.fromRGB(255,250,160);
	Void=Color3.fromRGB(70,0,160);Poison=Color3.fromRGB(90,210,70)}
local function spawnPt(par,col,fx,fy,tx,ty,sz,dur)
	local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz);Position=UDim2.new(fx,0,fy,0);BackgroundColor3=col;
		ZIndex=par.ZIndex+8;Parent=par}); corner(pt,999)
	tw(pt,{Position=UDim2.new(tx,0,ty,0);BackgroundTransparency=1},dur)
	task.delay(dur+0.05,function() if pt.Parent then pt:Destroy() end end)
end
local function playVFX(element,isCrit,par,style)
	local col=VFX_ELEM[element] or VFX_ELEM.Physical; style=style or "burst"
	local fl=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=col;
		BackgroundTransparency=isCrit and 0.10 or 0.42;ZIndex=par.ZIndex+6;Parent=par}); corner(fl,12)
	tw(fl,{BackgroundTransparency=1},isCrit and 0.55 or 0.28)
	task.delay(0.6,function() if fl.Parent then fl:Destroy() end end)
	if style=="slash" then
		for k=1,isCrit and 4 or 2 do
			local h=math.random(1,3)+(isCrit and 2 or 0)
			local ln=new("Frame",{Size=UDim2.new(1.3,0,0,h);Position=UDim2.new(-0.15,0,math.random(25,75)/100,0);
				BackgroundColor3=k==1 and Color3.new(1,1,1) or col;Rotation=math.random(-15,15);BackgroundTransparency=0.05;ZIndex=par.ZIndex+7;Parent=par})
			tw(ln,{BackgroundTransparency=1;Size=UDim2.new(1.3,0,0,0)},0.28+k*0.04)
			task.delay(0.35,function() if ln.Parent then ln:Destroy() end end)
		end
	elseif style=="blast" then
		local ring=new("Frame",{Size=UDim2.new(0,10,0,10);Position=UDim2.new(0.5,-5,0.5,-5);BackgroundTransparency=1;ZIndex=par.ZIndex+7;Parent=par}); corner(ring,999); stroke(ring,col,isCrit and 4 or 2)
		tw(ring,{Size=UDim2.new(1.1,0,1.1,0);Position=UDim2.new(-0.05,0,-0.05,0)},0.38)
		task.delay(0.4,function() if ring.Parent then ring:Destroy() end end)
		for _=1,isCrit and 18 or 9 do local a=math.random(0,360);local r=math.rad(a);local d=0.3+math.random()*0.2
			spawnPt(par,col,0.5,0.5,0.5+math.cos(r)*d,0.5+math.sin(r)*d,math.random(3,7),0.4+math.random()*0.2) end
	elseif style=="beam" then
		local bm=new("Frame",{Size=UDim2.new(0,isCrit and 10 or 5,1.3,0);Position=UDim2.new(0.5,0,-0.15,0);BackgroundColor3=col;BackgroundTransparency=0.1;ZIndex=par.ZIndex+7;Parent=par})
		tw(bm,{BackgroundTransparency=1},0.35); task.delay(0.4,function() if bm.Parent then bm:Destroy() end end)
		for _=1,isCrit and 14 or 6 do spawnPt(par,col,0.5,0.5,math.random(10,90)/100,math.random(10,90)/100,math.random(4,9),0.3+math.random()*0.15) end
	elseif style=="aura" then
		for ri=1,isCrit and 3 or 2 do
			local r2=new("Frame",{Size=UDim2.new(0.1,0,0.1,0);Position=UDim2.new(0.45,0,0.45,0);BackgroundTransparency=1;ZIndex=par.ZIndex+7;Parent=par}); corner(r2,999); stroke(r2,col,2)
			tw(r2,{Size=UDim2.new(ri*0.45,0,ri*0.45,0);Position=UDim2.new(0.5-ri*0.225,0,0.5-ri*0.225,0)},0.5+ri*0.1,Enum.EasingStyle.Sine)
			task.delay(0.7,function() if r2.Parent then r2:Destroy() end end)
		end
	elseif style=="drain" then
		for k=1,isCrit and 14 or 7 do local a=math.random(0,360);local r=math.rad(a);local d=0.35+math.random()*0.15
			spawnPt(par,col,0.5+math.cos(r)*d,0.5+math.sin(r)*d,0.5,0.5,math.random(3,7),0.5+math.random()*0.2) end
	elseif style=="domain" then
		local df=new("Frame",{Size=UDim2.new(0,0,0,0);AnchorPoint=Vector2.new(0.5,0.5);Position=UDim2.new(0.5,0,0.5,0);BackgroundColor3=Color3.fromRGB(4,0,14);ZIndex=par.ZIndex+9;Parent=par}); corner(df,999)
		tw(df,{Size=UDim2.new(1.1,0,1.1,0)},0.5,Enum.EasingStyle.Back)
		task.delay(0.55,function() for _=1,30 do local a=math.random(0,360);local r=math.rad(a)
				spawnPt(df,Color3.fromRGB(160,0,255),0.5,0.5,0.5+math.cos(r)*0.55,0.5+math.sin(r)*0.55,math.random(2,6),0.65+math.random()*0.25) end end)
		task.delay(1.2,function() tw(df,{BackgroundTransparency=1},0.4); task.delay(0.45,function() if df.Parent then df:Destroy() end end) end)
	end
	if isCrit then
		local wf=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=Color3.new(1,1,1);BackgroundTransparency=0.08;ZIndex=par.ZIndex+10;Parent=par}); corner(wf,12)
		tw(wf,{BackgroundTransparency=1},0.2); task.delay(0.25,function() if wf.Parent then wf:Destroy() end end)
	end
end

---------------------------------------------------------------------------
-- INFINITE VOID VFX  (horizontal sweep ? replaces old starburst)
---------------------------------------------------------------------------
local function playDomainExpansion()
	local ov=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=Color3.fromRGB(0,0,0);
		BackgroundTransparency=1;ZIndex=50;Parent=sg})

	-- PHASE 1: darkness + flash
	tw(ov,{BackgroundTransparency=0},0.45,Enum.EasingStyle.Quad)
	task.wait(0.5)
	local flash=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=Color3.new(1,1,1);
		BackgroundTransparency=0;ZIndex=70;Parent=sg})
	tw(flash,{BackgroundTransparency=1},0.15)
	task.delay(0.2,function() if flash.Parent then flash:Destroy() end end)
	task.wait(0.1)

	-- PHASE 2: "Domain Expansion" + "INFINITE VOID" text
	local domLbl=new("TextLabel",{Size=UDim2.new(1,0,0,46);Position=UDim2.new(0,0,0.24,0);
		BackgroundTransparency=1;Text="Domain Expansion";
		TextColor3=Color3.fromRGB(180,100,255);Font=Enum.Font.GothamBlack;
		TextSize=10;TextTransparency=1;ZIndex=65;Parent=ov})
	tw(domLbl,{TextTransparency=0;TextSize=26},0.7,Enum.EasingStyle.Back)
	task.wait(0.4)
	local voidLbl=new("TextLabel",{Size=UDim2.new(1,0,0,70);Position=UDim2.new(0,0,0.36,0);
		BackgroundTransparency=1;Text="INFINITE VOID";
		TextColor3=Color3.fromRGB(255,248,255);Font=Enum.Font.GothamBlack;
		TextSize=10;TextTransparency=1;ZIndex=65;Parent=ov})
	tw(voidLbl,{TextTransparency=0;TextSize=54},0.8,Enum.EasingStyle.Back)
	task.wait(1.4)
	tw(domLbl,{TextTransparency=1},0.35)
	tw(voidLbl,{TextTransparency=1},0.35)
	task.wait(0.45)

	-- PHASE 3: horizontal line + infinity sweep
	tw(ov,{BackgroundColor3=Color3.fromRGB(3,0,18);BackgroundTransparency=0.08},0.35)
	task.wait(0.1)

	local VCOLS={
		Color3.fromRGB(130,0,230); Color3.fromRGB(190,110,255);
		Color3.fromRGB(240,230,255); Color3.fromRGB(80,0,180); Color3.fromRGB(220,180,255);
	}

	local function sweepLine(yFrac,col,thick,delay,dur,fromRight)
		task.delay(delay,function()
			if not ov.Parent then return end
			local startX=fromRight and 1.05 or -0.05
			local endX=fromRight and -0.05 or 1.05
			local ln=new("Frame",{
				Size=UDim2.new(0.0,0,0,thick);
				Position=UDim2.new(startX,0,yFrac,0);
				AnchorPoint=Vector2.new(fromRight and 1 or 0,0);
				BackgroundColor3=col;BackgroundTransparency=0.05;ZIndex=56;Parent=ov})
			tw(ln,{Size=UDim2.new(0.55,0,0,thick)},dur*0.35,Enum.EasingStyle.Quad)
			tw(ln,{Position=UDim2.new(endX,0,yFrac,0)},dur,Enum.EasingStyle.Sine)
			task.delay(dur*0.6,function() if ln.Parent then tw(ln,{BackgroundTransparency=1},dur*0.4) end end)
			task.delay(dur+0.1,function() if ln.Parent then ln:Destroy() end end)
		end)
	end

	local function flyInfinity(yFrac,col,szPx,delay,dur,fromRight)
		task.delay(delay,function()
			if not ov.Parent then return end
			local startX=fromRight and 1.10 or -0.12
			local endX=fromRight and -0.12 or 1.10
			local inf=new("TextLabel",{
				Size=UDim2.new(0,szPx,0,szPx);
				Position=UDim2.new(startX,0,yFrac,-szPx/2);
				BackgroundTransparency=1;
				Text="\xe2\x88\x9e";
				TextColor3=col; Font=Enum.Font.GothamBlack;
				TextScaled=true; TextTransparency=0.05; ZIndex=62;Parent=ov})
			new("UIStroke",{Color=col;Thickness=2;Transparency=0.5;Parent=inf})
			tw(inf,{Position=UDim2.new(endX,0,yFrac,-szPx/2);TextTransparency=0.5},dur,Enum.EasingStyle.Sine)
			task.delay(dur*0.65,function() if inf.Parent then tw(inf,{TextTransparency=1},dur*0.35) end end)
			task.delay(dur+0.1,function() if inf.Parent then inf:Destroy() end end)
		end)
	end

	local LINES={
		{y=0.04,col=VCOLS[1],th=4,d=0.00,dur=0.7,r=false};{y=0.10,col=VCOLS[3],th=1,d=0.04,dur=0.65,r=true};
		{y=0.17,col=VCOLS[2],th=3,d=0.02,dur=0.72,r=false};{y=0.24,col=VCOLS[4],th=2,d=0.07,dur=0.68,r=true};
		{y=0.31,col=VCOLS[1],th=5,d=0.01,dur=0.60,r=false};{y=0.38,col=VCOLS[5],th=1,d=0.05,dur=0.75,r=true};
		{y=0.45,col=VCOLS[2],th=3,d=0.03,dur=0.65,r=false};{y=0.52,col=VCOLS[3],th=2,d=0.06,dur=0.70,r=true};
		{y=0.59,col=VCOLS[1],th=4,d=0.02,dur=0.66,r=false};{y=0.66,col=VCOLS[4],th=1,d=0.08,dur=0.62,r=true};
		{y=0.73,col=VCOLS[5],th=3,d=0.04,dur=0.73,r=false};{y=0.80,col=VCOLS[2],th=2,d=0.01,dur=0.68,r=true};
		{y=0.87,col=VCOLS[1],th=4,d=0.06,dur=0.64,r=false};{y=0.93,col=VCOLS[3],th=1,d=0.03,dur=0.70,r=true};
	}
	for _,ld in ipairs(LINES) do sweepLine(ld.y,ld.col,ld.th,ld.d,ld.dur,ld.r) end
	task.delay(0.45,function()
		for _,ld in ipairs(LINES) do
			sweepLine(ld.y+0.035,ld.col,math.max(1,ld.th-1),ld.d+0.02,ld.dur*0.88,not ld.r)
		end
	end)

	local INFS={
		{y=0.08,col=VCOLS[3],sz=110,d=0.05,dur=1.30,r=false};{y=0.42,col=VCOLS[1],sz=130,d=0.12,dur=1.40,r=true};
		{y=0.76,col=VCOLS[2],sz=115,d=0.20,dur=1.25,r=false};{y=0.22,col=VCOLS[5],sz=75,d=0.08,dur=1.05,r=true};
		{y=0.55,col=VCOLS[4],sz=85,d=0.18,dur=1.10,r=false};{y=0.88,col=VCOLS[2],sz=70,d=0.02,dur=1.00,r=true};
		{y=0.15,col=VCOLS[1],sz=45,d=0.25,dur=0.75,r=false};{y=0.35,col=VCOLS[3],sz=40,d=0.30,dur=0.70,r=true};
		{y=0.62,col=VCOLS[5],sz=50,d=0.15,dur=0.80,r=false};{y=0.82,col=VCOLS[1],sz=42,d=0.35,dur=0.72,r=true};
	}
	for _,id in ipairs(INFS) do flyInfinity(id.y,id.col,id.sz,id.d,id.dur,id.r) end
	task.delay(0.7,function()
		for _,id in ipairs(INFS) do
			flyInfinity(id.y+0.04,id.col,id.sz*0.7,id.d+0.1,id.dur*1.05,not id.r)
		end
	end)

	for pi=1,4 do
		task.delay(0.15+pi*0.38,function()
			if not ov.Parent then return end
			local pc=VCOLS[((pi-1)%#VCOLS)+1]
			local pf=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=pc;
				BackgroundTransparency=0.78;ZIndex=54;Parent=ov})
			tw(pf,{BackgroundTransparency=1},0.45)
			task.delay(0.5,function() if pf.Parent then pf:Destroy() end end)
		end)
	end

	task.delay(0.9,function()
		if not ov.Parent then return end
		local big=new("TextLabel",{Size=UDim2.new(0.9,0,0.5,0);
			AnchorPoint=Vector2.new(0.5,0.5);Position=UDim2.new(0.5,0,0.5,0);
			BackgroundTransparency=1;Text="\xe2\x88\x9e";
			TextColor3=Color3.fromRGB(255,255,255);Font=Enum.Font.GothamBlack;
			TextScaled=true;TextTransparency=0.92;ZIndex=68;Parent=ov})
		new("UIStroke",{Color=Color3.fromRGB(180,80,255);Thickness=3;Transparency=0.3;Parent=big})
		tw(big,{TextTransparency=0.30},0.55,Enum.EasingStyle.Back)
		task.delay(1.1,function() if big.Parent then tw(big,{TextTransparency=1},0.6) end
			task.delay(0.65,function() if big.Parent then big:Destroy() end end)
		end)
	end)

	task.wait(2.4)
	tw(ov,{BackgroundTransparency=1},0.55,Enum.EasingStyle.Quad)
	task.delay(0.6,function() if ov.Parent then ov:Destroy() end end)
end

---------------------------------------------------------------------------
-- MOVE-SPECIFIC VFX
---------------------------------------------------------------------------
local function screenShake(intensity, duration)
	-- Shakes the root frame so the entire screen shakes
	local target = root
	if not target then return end
	local origin = UDim2.new(0,0,0,0)
	local steps = math.floor(duration / 0.035)
	task.spawn(function()
		for i = 1, steps do
			local ox = (math.random() - 0.5) * 2 * intensity
			local oy = (math.random() - 0.5) * 2 * intensity
			-- Alternate direction for snappy feel
			if i % 2 == 0 then ox = -ox; oy = -oy end
			tw(target, {Position = UDim2.new(0, ox, 0, oy)}, 0.028, Enum.EasingStyle.Sine)
			task.wait(0.035)
		end
		tw(target, {Position = origin}, 0.08, Enum.EasingStyle.Elastic)
	end)
end
local function playMoveVFX(moveId, isCrit, par)
	lastUsedMoveId = moveId

	------------------------------------------------------------------------
	-- TIER 1: BASIC PUNCH
	------------------------------------------------------------------------
	if moveId == "basic_punch" then
		local fl = new("Frame", {Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.new(1,1,1);
			BackgroundTransparency=0.55; ZIndex=par.ZIndex+6; Parent=par})
		corner(fl, 12)
		tw(fl, {BackgroundTransparency=1}, 0.18)
		task.delay(0.22, function() if fl.Parent then fl:Destroy() end end)
		local emoji = new("TextLabel", {
			Size=UDim2.new(0,0,0,0); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.38,0); BackgroundTransparency=1;
			Text="\xf0\x9f\x91\x8a"; TextScaled=true; TextTransparency=0;
			ZIndex=par.ZIndex+10; Parent=par;
		})
		tw(emoji, {Size=UDim2.new(0,90,0,90)}, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		task.delay(0.22, function()
			tw(emoji, {Size=UDim2.new(0,72,0,72)}, 0.12, Enum.EasingStyle.Sine)
			task.delay(0.18, function()
				tw(emoji, {TextTransparency=1; Position=UDim2.new(0.5,0,0.18,0); Size=UDim2.new(0,56,0,56)}, 0.35, Enum.EasingStyle.Quad)
				task.delay(0.4, function() if emoji.Parent then emoji:Destroy() end end)
			end)
		end)
		local ring = new("Frame", {Size=UDim2.new(0,10,0,10); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.38,0); BackgroundTransparency=1; ZIndex=par.ZIndex+7; Parent=par})
		corner(ring, 999); stroke(ring, Color3.fromRGB(255,220,180), 3)
		tw(ring, {Size=UDim2.new(0,100,0,100)}, 0.28, Enum.EasingStyle.Quad)
		tw(ring, {BackgroundTransparency=1}, 0.28)
		task.delay(0.32, function() if ring.Parent then ring:Destroy() end end)

		------------------------------------------------------------------------
		-- TIER 1: QUICK SLASH ? speed lines + white flash arc
		------------------------------------------------------------------------
	elseif moveId == "quick_slash" then
		-- White flash
		local fl = new("Frame", {Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.new(1,1,1);
			BackgroundTransparency=0.60; ZIndex=par.ZIndex+6; Parent=par})
		corner(fl, 12)
		tw(fl, {BackgroundTransparency=1}, 0.14)
		task.delay(0.18, function() if fl.Parent then fl:Destroy() end end)
		-- Speed lines (horizontal streaks)
		for k=1,5 do
			local yp = 0.12 + (k-1)*0.18
			local ln = new("Frame", {
				Size=UDim2.new(0,0,0,isCrit and 3 or 2);
				Position=UDim2.new(-0.1,0,yp,0);
				BackgroundColor3=k==1 and Color3.new(1,1,1) or Color3.fromRGB(210,210,255);
				BackgroundTransparency=0; Rotation=math.random(-4,4);
				ZIndex=par.ZIndex+7; Parent=par;
			})
			tw(ln, {Size=UDim2.new(1.4,0,0,isCrit and 3 or 2); BackgroundTransparency=0.2}, 0.08)
			task.delay(0.10, function()
				if ln.Parent then tw(ln, {BackgroundTransparency=1}, 0.18) end
			end)
			task.delay(0.32, function() if ln.Parent then ln:Destroy() end end)
		end
		-- Diagonal slash arc
		local arc = new("Frame", {
			Size=UDim2.new(0,4,0,0); AnchorPoint=Vector2.new(0.5,0);
			Position=UDim2.new(0.7,0,0.05,0); BackgroundColor3=Color3.new(1,1,1);
			Rotation=-35; ZIndex=par.ZIndex+8; Parent=par;
		})
		tw(arc, {Size=UDim2.new(0,4,0.9,0)}, 0.07, Enum.EasingStyle.Quad)
		task.delay(0.12, function() if arc.Parent then tw(arc, {BackgroundTransparency=1}, 0.18) end end)
		task.delay(0.35, function() if arc.Parent then arc:Destroy() end end)
		screenShake(6, 0.15)

		------------------------------------------------------------------------
		-- TIER 1: GUARD STANCE ? blue barrier on player
		------------------------------------------------------------------------
	elseif moveId == "guard_stance" then
		local shieldPar = CombatUI.plPan or par
		local sf = new("Frame", {Size=UDim2.new(1,12,1,12); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1;
			ZIndex=shieldPar.ZIndex+6; Parent=shieldPar})
		corner(sf, 14); stroke(sf, C.BLUE, 3)
		tw(sf, {Size=UDim2.new(1.25,0,1.25,0)}, 0.35, Enum.EasingStyle.Quad)
		tw(sf, {BackgroundTransparency=1}, 0.35)
		task.delay(0.38, function() if sf.Parent then sf:Destroy() end end)
		local bfl = new("Frame", {Size=UDim2.new(1,0,1,0); BackgroundColor3=C.BLUE;
			BackgroundTransparency=0.60; ZIndex=shieldPar.ZIndex+5; Parent=shieldPar})
		corner(bfl, 12)
		tw(bfl, {BackgroundTransparency=1}, 0.4, Enum.EasingStyle.Sine)
		task.delay(0.45, function() if bfl.Parent then bfl:Destroy() end end)
		task.delay(0.14, function()
			if not shieldPar.Parent then return end
			local sf2 = new("Frame", {Size=UDim2.new(0.6,0,0.6,0); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1;
				ZIndex=shieldPar.ZIndex+6; Parent=shieldPar})
			corner(sf2, 999); stroke(sf2, Color3.fromRGB(160,220,255), 2)
			tw(sf2, {Size=UDim2.new(1.4,0,1.4,0)}, 0.4, Enum.EasingStyle.Quad)
			tw(sf2, {BackgroundTransparency=1}, 0.4)
			task.delay(0.44, function() if sf2.Parent then sf2:Destroy() end end)
		end)
		screenShake(18, 0.45)

		------------------------------------------------------------------------
		-- TIER 1: SHADOW STRIKE ? dark claw marks
		------------------------------------------------------------------------
	elseif moveId == "shadow_strike" then
		local SHADOW=Color3.fromRGB(18,0,45); local CLAW_COL=Color3.fromRGB(130,0,200); local CLAW_EDGE=Color3.fromRGB(220,160,255)
		local veil = new("Frame", {Size=UDim2.new(1,0,1,0); BackgroundColor3=SHADOW;
			BackgroundTransparency=0.15; ZIndex=par.ZIndex+4; Parent=par})
		corner(veil,12); tw(veil,{BackgroundTransparency=1},0.55,Enum.EasingStyle.Quad)
		task.delay(0.6, function() if veil.Parent then veil:Destroy() end end)
		for k=1,10 do
			task.delay(k*0.018, function()
				if not par.Parent then return end
				local sx=0.15+math.random()*0.7; local sz=math.random(4,8)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(sx,0,1.05,0); BackgroundColor3=CLAW_COL; ZIndex=par.ZIndex+5; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx,0,math.random(10,60)/100,0); BackgroundTransparency=1},0.4+math.random()*0.2,Enum.EasingStyle.Quad)
				task.delay(0.65, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		local CLAWS={{x=0.28,y=0.08,rot=-42,w=3,h=0.55,delay=0.08},{x=0.48,y=0.04,rot=-38,w=5,h=0.68,delay=0.14},{x=0.66,y=0.10,rot=-44,w=3,h=0.52,delay=0.20}}
		for _,cd in ipairs(CLAWS) do
			task.delay(cd.delay, function()
				if not par.Parent then return end
				local shadow=new("Frame",{Size=UDim2.new(0,cd.w+6,0,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(cd.x,0,cd.y,0); BackgroundColor3=SHADOW; Rotation=cd.rot; ZIndex=par.ZIndex+6; Parent=par})
				tw(shadow,{Size=UDim2.new(0,cd.w+6,cd.h+0.06,0)},0.10,Enum.EasingStyle.Quad)
				task.delay(0.38, function() if shadow.Parent then tw(shadow,{BackgroundTransparency=1},0.22) end end)
				task.delay(0.65, function() if shadow.Parent then shadow:Destroy() end end)
				local claw=new("Frame",{Size=UDim2.new(0,cd.w,0,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(cd.x,0,cd.y,0); BackgroundColor3=CLAW_COL; Rotation=cd.rot; ZIndex=par.ZIndex+7; Parent=par})
				tw(claw,{Size=UDim2.new(0,cd.w,cd.h,0)},0.09,Enum.EasingStyle.Quad)
				task.delay(0.34, function() if claw.Parent then tw(claw,{BackgroundTransparency=1},0.28) end end)
				task.delay(0.65, function() if claw.Parent then claw:Destroy() end end)
				local edge=new("Frame",{Size=UDim2.new(0,1,0,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(cd.x-0.012,0,cd.y,0); BackgroundColor3=CLAW_EDGE; BackgroundTransparency=0.1;
					Rotation=cd.rot; ZIndex=par.ZIndex+8; Parent=par})
				tw(edge,{Size=UDim2.new(0,1,cd.h-0.04,0)},0.09,Enum.EasingStyle.Quad)
				task.delay(0.28, function() if edge.Parent then tw(edge,{BackgroundTransparency=1},0.22) end end)
				task.delay(0.55, function() if edge.Parent then edge:Destroy() end end)
				task.delay(0.09, function()
					if not par.Parent then return end
					local spark=new("Frame",{Size=UDim2.new(0,7,0,7); AnchorPoint=Vector2.new(0.5,0.5);
						Position=UDim2.new(cd.x-0.015,0,cd.y+cd.h-0.04,0); BackgroundColor3=Color3.new(1,1,1); ZIndex=par.ZIndex+9; Parent=par})
					corner(spark,999)
					tw(spark,{Size=UDim2.new(0,18,0,18); BackgroundTransparency=1},0.28,Enum.EasingStyle.Quad)
					task.delay(0.32, function() if spark.Parent then spark:Destroy() end end)
				end)
			end)
		end
		task.delay(0.26, function()
			if not par.Parent then return end
			local imp=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=CLAW_COL;
				BackgroundTransparency=0.35; ZIndex=par.ZIndex+5; Parent=par})
			corner(imp,12); tw(imp,{BackgroundTransparency=1},0.22)
			task.delay(0.26, function() if imp.Parent then imp:Destroy() end end)
		end)

		------------------------------------------------------------------------
		-- TIER 2: IRON FIST ? devastating ground-pound shockwave
		------------------------------------------------------------------------
	elseif moveId == "iron_fist" then
		-- White-hot impact flash
		local fl = new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.new(1,1,1);
			BackgroundTransparency=0.15; ZIndex=par.ZIndex+6; Parent=par})
		corner(fl,12)
		tw(fl,{BackgroundTransparency=1},0.25)
		task.delay(0.3, function() if fl.Parent then fl:Destroy() end end)
		-- Ground crack lines radiating from impact point
		for k=1,6 do
			local angle = (k-1) * 60 + math.random(-15,15)
			local crack = new("Frame",{
				Size=UDim2.new(0,2,0,0); AnchorPoint=Vector2.new(0.5,1);
				Position=UDim2.new(0.5,0,0.55,0); BackgroundColor3=Color3.fromRGB(255,220,120);
				Rotation=angle; ZIndex=par.ZIndex+7; Parent=par;
			})
			tw(crack,{Size=UDim2.new(0,2,0.4+math.random()*0.15,0)},0.12+k*0.02,Enum.EasingStyle.Quad)
			task.delay(0.35, function() if crack.Parent then tw(crack,{BackgroundTransparency=1},0.3) end end)
			task.delay(0.7, function() if crack.Parent then crack:Destroy() end end)
		end
		-- Shockwave rings (double ring)
		for ri=1,2 do
			task.delay((ri-1)*0.08, function()
				if not par.Parent then return end
				local ring=new("Frame",{Size=UDim2.new(0,8,0,8); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.55,0); BackgroundTransparency=1; ZIndex=par.ZIndex+8; Parent=par})
				corner(ring,999); stroke(ring, ri==1 and Color3.fromRGB(255,240,180) or Color3.fromRGB(190,190,190), ri==1 and 4 or 2)
				tw(ring,{Size=UDim2.new(1.3,0,1.3,0)},0.35,Enum.EasingStyle.Quad)
				task.delay(0.32, function() if ring.Parent then ring:Destroy() end end)
			end)
		end
		-- Debris particles flying up
		for _=1,8 do
			local sx = 0.3+math.random()*0.4; local sz=math.random(3,7)
			local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,0.6,0);
				BackgroundColor3=Color3.fromRGB(160+math.random(0,40),160+math.random(0,40),160+math.random(0,40));
				ZIndex=par.ZIndex+7; Parent=par})
			corner(pt, math.random()>0.5 and 999 or 2)
			tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.3,0,-0.1,0); BackgroundTransparency=1; Rotation=math.random(-180,180)},0.5+math.random()*0.2)
			task.delay(0.75, function() if pt.Parent then pt:Destroy() end end)
		end
		screenShake(22, 0.4)

		------------------------------------------------------------------------
		-- TIER 2: CURSED FLAME ? unholy fire eruption
		------------------------------------------------------------------------
	elseif moveId == "cursed_flame" then
		local FIRE_CORE=Color3.fromRGB(255,80,30); local FIRE_EDGE=Color3.fromRGB(180,30,0); local CURSED=Color3.fromRGB(140,0,200)
		-- Dark flash base
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=FIRE_EDGE;
			BackgroundTransparency=0.30; ZIndex=par.ZIndex+5; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.45)
		task.delay(0.5, function() if fl.Parent then fl:Destroy() end end)
		-- Fire columns rising from bottom
		for k=1,5 do
			local xp=0.08+(k-1)*0.2+math.random()*0.08
			local w=math.random(14,22)
			task.delay(k*0.04, function()
				if not par.Parent then return end
				local flame=new("Frame",{
					Size=UDim2.new(0,w,0,0); AnchorPoint=Vector2.new(0.5,1);
					Position=UDim2.new(xp,0,1.05,0);
					BackgroundColor3=k%2==0 and CURSED or FIRE_CORE;
					BackgroundTransparency=0.1; ZIndex=par.ZIndex+6; Parent=par;
				})
				corner(flame,6)
				tw(flame,{Size=UDim2.new(0,w,0.5+math.random()*0.3,0); Position=UDim2.new(xp,0,1.0,0)},0.18,Enum.EasingStyle.Quad)
				task.delay(0.22, function()
					if flame.Parent then tw(flame,{BackgroundTransparency=1; Size=UDim2.new(0,w*0.4,0.1,0)},0.35,Enum.EasingStyle.Sine) end
				end)
				task.delay(0.6, function() if flame.Parent then flame:Destroy() end end)
			end)
		end
		-- Ember particles
		for _=1,12 do
			task.delay(math.random()*0.15, function()
				if not par.Parent then return end
				local sz=math.random(2,5); local sx=math.random(10,90)/100
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,0.7+math.random()*0.2,0);
					BackgroundColor3=math.random()>0.5 and FIRE_CORE or Color3.fromRGB(255,200,60); ZIndex=par.ZIndex+7; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.15,0,0.05+math.random()*0.2,0); BackgroundTransparency=1},0.5+math.random()*0.3)
				task.delay(0.85, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Expanding cursed fire ring
		local ring=new("Frame",{Size=UDim2.new(0,10,0,10); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1; ZIndex=par.ZIndex+8; Parent=par})
		corner(ring,999); stroke(ring,CURSED,3)
		tw(ring,{Size=UDim2.new(1.2,0,1.2,0)},0.4,Enum.EasingStyle.Quad)
		task.delay(0.38, function() if ring.Parent then ring:Destroy() end end)
		screenShake(10, 0.3)

		------------------------------------------------------------------------
		-- TIER 2: FROST WAVE ? ice crystal burst
		------------------------------------------------------------------------
	elseif moveId == "frost_wave" then
		local ICE=Color3.fromRGB(100,200,255); local ICE_WHITE=Color3.fromRGB(220,240,255); local ICE_DEEP=Color3.fromRGB(40,120,200)
		-- Frost flash overlay
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=ICE_WHITE;
			BackgroundTransparency=0.40; ZIndex=par.ZIndex+5; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.5,Enum.EasingStyle.Sine)
		task.delay(0.55, function() if fl.Parent then fl:Destroy() end end)
		-- Ice crystals (diamond shapes radiating out)
		for k=1,8 do
			local angle=k*45; local rad=math.rad(angle)
			local sz=math.random(6,12)
			task.delay(k*0.025, function()
				if not par.Parent then return end
				local crystal=new("Frame",{
					Size=UDim2.new(0,sz,0,sz); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0);
					BackgroundColor3=k%2==0 and ICE or ICE_WHITE;
					BackgroundTransparency=0.1; Rotation=45;
					ZIndex=par.ZIndex+7; Parent=par;
				})
				local dist=0.25+math.random()*0.15
				tw(crystal,{Position=UDim2.new(0.5+math.cos(rad)*dist,0,0.5+math.sin(rad)*dist,0); BackgroundTransparency=0.6},0.3,Enum.EasingStyle.Quad)
				task.delay(0.35, function() if crystal.Parent then tw(crystal,{BackgroundTransparency=1},0.25) end end)
				task.delay(0.65, function() if crystal.Parent then crystal:Destroy() end end)
			end)
		end
		-- Frost wave ring expanding
		local ring=new("Frame",{Size=UDim2.new(0.1,0,0.1,0); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1; ZIndex=par.ZIndex+8; Parent=par})
		corner(ring,999); stroke(ring,ICE_DEEP,3)
		tw(ring,{Size=UDim2.new(1.15,0,1.15,0)},0.4,Enum.EasingStyle.Quad)
		task.delay(0.38, function() if ring.Parent then ring:Destroy() end end)
		-- Frost mist particles
		for _=1,10 do
			local sx=math.random(10,90)/100; local sy=math.random(10,90)/100
			local sz=math.random(8,18)
			local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(sx,0,sy,0); BackgroundColor3=ICE_WHITE; BackgroundTransparency=0.5;
				ZIndex=par.ZIndex+6; Parent=par})
			corner(pt,999)
			tw(pt,{Size=UDim2.new(0,sz*2,0,sz*2); BackgroundTransparency=1},0.6+math.random()*0.2)
			task.delay(0.85, function() if pt.Parent then pt:Destroy() end end)
		end
		screenShake(8, 0.2)

		------------------------------------------------------------------------
		-- TIER 2: BLOOD DRAIN ? vampiric siphon tendrils
		------------------------------------------------------------------------
	elseif moveId == "blood_drain" then
		local BLOOD=Color3.fromRGB(160,20,20); local BLOOD_DK=Color3.fromRGB(80,0,0); local BLOOD_LT=Color3.fromRGB(255,60,60)
		-- Dark vignette
		local veil=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=BLOOD_DK;
			BackgroundTransparency=0.40; ZIndex=par.ZIndex+5; Parent=par})
		corner(veil,12); tw(veil,{BackgroundTransparency=1},0.7)
		task.delay(0.75, function() if veil.Parent then veil:Destroy() end end)
		-- Drain tendrils converging to center
		for k=1,8 do
			local angle=k*45+math.random(-10,10); local rad=math.rad(angle)
			local startDist=0.45; local sx=0.5+math.cos(rad)*startDist; local sy=0.5+math.sin(rad)*startDist
			task.delay(k*0.03, function()
				if not par.Parent then return end
				local tendril=new("Frame",{
					Size=UDim2.new(0,3,0,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(sx,0,sy,0); BackgroundColor3=k%2==0 and BLOOD_LT or BLOOD;
					Rotation=angle+90; ZIndex=par.ZIndex+7; Parent=par;
				})
				tw(tendril,{Size=UDim2.new(0,3,0.35,0)},0.15,Enum.EasingStyle.Quad)
				tw(tendril,{Position=UDim2.new(0.5,0,0.5,0)},0.4,Enum.EasingStyle.Sine)
				task.delay(0.35, function() if tendril.Parent then tw(tendril,{BackgroundTransparency=1},0.2) end end)
				task.delay(0.6, function() if tendril.Parent then tendril:Destroy() end end)
			end)
		end
		-- Blood droplet particles converging
		for _=1,10 do
			local a=math.random(0,360); local r=math.rad(a); local d=0.3+math.random()*0.2
			spawnPt(par,BLOOD,0.5+math.cos(r)*d,0.5+math.sin(r)*d,0.5,0.5,math.random(3,6),0.45+math.random()*0.15)
		end
		-- Central absorb pulse
		task.delay(0.3, function()
			if not par.Parent then return end
			local pulse=new("Frame",{Size=UDim2.new(0.3,0,0.3,0); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=BLOOD; BackgroundTransparency=0.3;
				ZIndex=par.ZIndex+8; Parent=par})
			corner(pulse,999)
			tw(pulse,{Size=UDim2.new(0.05,0,0.05,0); BackgroundTransparency=1},0.3,Enum.EasingStyle.Quad)
			task.delay(0.35, function() if pulse.Parent then pulse:Destroy() end end)
		end)

		------------------------------------------------------------------------
		-- TIER 3: DARK SLASH ? cursed blade tears reality
		------------------------------------------------------------------------
	elseif moveId == "dark_slash" then
		local DK=Color3.fromRGB(80,20,120); local DK_EDGE=Color3.fromRGB(200,120,255); local DK_CORE=Color3.fromRGB(40,0,60)
		-- Darkness flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=DK_CORE;
			BackgroundTransparency=0.20; ZIndex=par.ZIndex+5; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.4)
		task.delay(0.45, function() if fl.Parent then fl:Destroy() end end)
		-- Two massive X-shaped cursed slashes
		local SLASHES={{x=0.3,y=-0.05,rot=-40,delay=0.0},{x=0.6,y=-0.05,rot=40,delay=0.06}}
		for _,sd in ipairs(SLASHES) do
			task.delay(sd.delay, function()
				if not par.Parent then return end
				-- Dark backing slash
				local bg=new("Frame",{Size=UDim2.new(0,8,0,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(sd.x,0,sd.y,0); BackgroundColor3=DK_CORE;
					Rotation=sd.rot; ZIndex=par.ZIndex+6; Parent=par})
				tw(bg,{Size=UDim2.new(0,8,1.1,0)},0.09,Enum.EasingStyle.Quad)
				task.delay(0.3, function() if bg.Parent then tw(bg,{BackgroundTransparency=1},0.3) end end)
				task.delay(0.65, function() if bg.Parent then bg:Destroy() end end)
				-- Bright edge
				local edge=new("Frame",{Size=UDim2.new(0,2,0,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(sd.x,0,sd.y,0); BackgroundColor3=DK_EDGE;
					Rotation=sd.rot; ZIndex=par.ZIndex+7; Parent=par})
				tw(edge,{Size=UDim2.new(0,2,1.1,0)},0.08,Enum.EasingStyle.Quad)
				task.delay(0.22, function() if edge.Parent then tw(edge,{BackgroundTransparency=1},0.25) end end)
				task.delay(0.5, function() if edge.Parent then edge:Destroy() end end)
			end)
		end
		-- Void particles leaking from slash
		for _=1,14 do
			task.delay(0.08+math.random()*0.1, function()
				if not par.Parent then return end
				local sx=0.2+math.random()*0.6; local sy=0.2+math.random()*0.6; local sz=math.random(2,6)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,sy,0);
					BackgroundColor3=math.random()>0.4 and DK or DK_EDGE; ZIndex=par.ZIndex+6; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.2,0,sy-0.2,0); BackgroundTransparency=1},0.45+math.random()*0.2)
				task.delay(0.7, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		screenShake(14, 0.35)

		------------------------------------------------------------------------
		-- TIER 3: THUNDER PALM ? lightning bolt from above
		------------------------------------------------------------------------
	elseif moveId == "thunder_palm" then
		local BOLT=Color3.fromRGB(255,220,50); local BOLT_WHITE=Color3.new(1,1,1); local BOLT_BLUE=Color3.fromRGB(180,220,255)
		-- Bright white flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=BOLT_WHITE;
			BackgroundTransparency=0.0; ZIndex=par.ZIndex+9; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.12)
		task.delay(0.15, function() if fl.Parent then fl:Destroy() end end)
		-- Main lightning bolt (zigzag from top)
		local segments={{0.5,-0.1,0.42,0.15},{0.42,0.15,0.55,0.35},{0.55,0.35,0.45,0.55},{0.45,0.55,0.52,0.75},{0.52,0.75,0.48,0.95}}
		for i,seg in ipairs(segments) do
			task.delay(i*0.015, function()
				if not par.Parent then return end
				local dx=seg[3]-seg[1]; local dy=seg[4]-seg[2]
				local len=math.sqrt(dx*dx+dy*dy); local ang=math.deg(math.atan2(dx,dy))
				local bolt=new("Frame",{
					Size=UDim2.new(0,i<=2 and 6 or 4,len,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(seg[1],0,seg[2],0); BackgroundColor3=i<=2 and BOLT_WHITE or BOLT;
					Rotation=-ang; ZIndex=par.ZIndex+8; Parent=par;
				})
				task.delay(0.15, function() if bolt.Parent then tw(bolt,{BackgroundTransparency=1},0.25) end end)
				task.delay(0.45, function() if bolt.Parent then bolt:Destroy() end end)
			end)
		end
		-- Electric sparks at impact point
		for _=1,10 do
			local a=math.random(0,360); local r=math.rad(a); local d=0.15+math.random()*0.2
			task.delay(0.05, function()
				spawnPt(par,math.random()>0.5 and BOLT or BOLT_BLUE,0.48,0.85,0.48+math.cos(r)*d,0.85+math.sin(r)*d,math.random(2,5),0.3+math.random()*0.15)
			end)
		end
		-- Yellow tint overlay
		local tint=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=BOLT;
			BackgroundTransparency=0.70; ZIndex=par.ZIndex+6; Parent=par})
		corner(tint,12); tw(tint,{BackgroundTransparency=1},0.5)
		task.delay(0.55, function() if tint.Parent then tint:Destroy() end end)
		screenShake(16, 0.3)

		------------------------------------------------------------------------
		-- TIER 3: FLAME BURST ? explosive fire eruption
		------------------------------------------------------------------------
	elseif moveId == "flame_burst" then
		local F_CORE=Color3.fromRGB(255,120,30); local F_HOT=Color3.fromRGB(255,240,80); local F_DEEP=Color3.fromRGB(200,40,0)
		-- Bright orange flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=F_HOT;
			BackgroundTransparency=0.15; ZIndex=par.ZIndex+6; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.3)
		task.delay(0.35, function() if fl.Parent then fl:Destroy() end end)
		-- Central explosion orb that expands
		local orb=new("Frame",{Size=UDim2.new(0,10,0,10); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=F_HOT; ZIndex=par.ZIndex+8; Parent=par})
		corner(orb,999)
		tw(orb,{Size=UDim2.new(0.6,0,0.6,0); BackgroundColor3=F_CORE},0.15,Enum.EasingStyle.Back)
		task.delay(0.2, function() if orb.Parent then tw(orb,{Size=UDim2.new(1.3,0,1.3,0); BackgroundTransparency=1},0.3) end end)
		task.delay(0.55, function() if orb.Parent then orb:Destroy() end end)
		-- Explosion rings
		for ri=1,3 do
			task.delay(ri*0.06, function()
				if not par.Parent then return end
				local ring=new("Frame",{Size=UDim2.new(0,6,0,6); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1; ZIndex=par.ZIndex+7; Parent=par})
				corner(ring,999); stroke(ring,ri==1 and F_HOT or F_CORE,ri==1 and 4 or 2)
				tw(ring,{Size=UDim2.new(1.0+ri*0.15,0,1.0+ri*0.15,0)},0.35+ri*0.05)
				task.delay(0.35, function() if ring.Parent then ring:Destroy() end end)
			end)
		end
		-- Embers exploding outward
		for _=1,18 do
			local a=math.random(0,360); local r=math.rad(a); local d=0.3+math.random()*0.25
			spawnPt(par,math.random()>0.5 and F_CORE or F_HOT,0.5,0.5,0.5+math.cos(r)*d,0.5+math.sin(r)*d,math.random(2,6),0.35+math.random()*0.2)
		end
		screenShake(14, 0.35)

		------------------------------------------------------------------------
		-- TIER 3: REVERSE CURSED TECHNIQUE ? holy healing aura on PLAYER
		------------------------------------------------------------------------
	elseif moveId == "healing_mantra" then
		local healPar = CombatUI.plPan or par
		local HOLY=Color3.fromRGB(255,240,180); local HOLY_LT=Color3.fromRGB(255,255,220); local HOLY_GRN=Color3.fromRGB(120,255,160)
		-- Warm golden glow
		local glow=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=HOLY;
			BackgroundTransparency=0.45; ZIndex=healPar.ZIndex+5; Parent=healPar})
		corner(glow,12); tw(glow,{BackgroundTransparency=1},0.8,Enum.EasingStyle.Sine)
		task.delay(0.85, function() if glow.Parent then glow:Destroy() end end)
		-- Rising healing particles
		for _=1,12 do
			task.delay(math.random()*0.3, function()
				if not healPar.Parent then return end
				local sx=math.random(15,85)/100; local sz=math.random(3,7)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,0.9,0);
					BackgroundColor3=math.random()>0.5 and HOLY_LT or HOLY_GRN; ZIndex=healPar.ZIndex+6; Parent=healPar})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.1,0,-0.1,0); BackgroundTransparency=1},0.7+math.random()*0.3)
				task.delay(1.05, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Concentric pulse rings
		for ri=1,2 do
			task.delay(ri*0.15, function()
				if not healPar.Parent then return end
				local ring=new("Frame",{Size=UDim2.new(0.2,0,0.2,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1; ZIndex=healPar.ZIndex+7; Parent=healPar})
				corner(ring,999); stroke(ring,HOLY,2)
				tw(ring,{Size=UDim2.new(1.2,0,1.2,0)},0.5,Enum.EasingStyle.Sine)
				task.delay(0.48, function() if ring.Parent then ring:Destroy() end end)
			end)
		end

		------------------------------------------------------------------------
		-- TIER 4: FOXFIRE ? nine mystical flame orbs converge and explode
		------------------------------------------------------------------------
	elseif moveId == "foxfire" then
		local FOX=Color3.fromRGB(255,150,80); local FOX_HOT=Color3.fromRGB(255,220,120); local FOX_BLUE=Color3.fromRGB(100,180,255)
		-- Tint overlay
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=FOX;
			BackgroundTransparency=0.55; ZIndex=par.ZIndex+5; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.6)
		task.delay(0.65, function() if fl.Parent then fl:Destroy() end end)
		-- Nine fire orbs around a circle that converge
		for k=1,9 do
			local angle=k*40; local rad=math.rad(angle)
			local startD=0.42; local orbX=0.5+math.cos(rad)*startD; local orbY=0.5+math.sin(rad)*startD
			task.delay(k*0.035, function()
				if not par.Parent then return end
				local orb=new("Frame",{
					Size=UDim2.new(0,12,0,12); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(orbX,0,orbY,0);
					BackgroundColor3=k%3==0 and FOX_BLUE or FOX_HOT;
					ZIndex=par.ZIndex+7; Parent=par;
				})
				corner(orb,999); stroke(orb,FOX,1)
				-- Converge to center
				tw(orb,{Position=UDim2.new(0.5,0,0.5,0); Size=UDim2.new(0,6,0,6)},0.35,Enum.EasingStyle.Quad)
				task.delay(0.38, function() if orb.Parent then orb:Destroy() end end)
			end)
		end
		-- Delayed explosion after convergence
		task.delay(0.4, function()
			if not par.Parent then return end
			local boom=new("Frame",{Size=UDim2.new(0,8,0,8); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=FOX_HOT; ZIndex=par.ZIndex+9; Parent=par})
			corner(boom,999)
			tw(boom,{Size=UDim2.new(1.4,0,1.4,0); BackgroundTransparency=1},0.3,Enum.EasingStyle.Back)
			task.delay(0.35, function() if boom.Parent then boom:Destroy() end end)
			-- Explosion particles
			for _=1,20 do
				local a=math.random(0,360); local r=math.rad(a); local d=0.3+math.random()*0.25
				spawnPt(par,math.random()>0.5 and FOX or FOX_HOT,0.5,0.5,0.5+math.cos(r)*d,0.5+math.sin(r)*d,math.random(3,7),0.35+math.random()*0.2)
			end
			-- White flash
			local wfl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.new(1,1,1);
				BackgroundTransparency=0.1; ZIndex=par.ZIndex+10; Parent=par})
			corner(wfl,12); tw(wfl,{BackgroundTransparency=1},0.15)
			task.delay(0.2, function() if wfl.Parent then wfl:Destroy() end end)
		end)
		screenShake(16, 0.4)

		------------------------------------------------------------------------
		-- TIER 4: LIGHTNING FANG ? massive electric strike with branching
		------------------------------------------------------------------------
	elseif moveId == "lightning_fang" then
		local LT=Color3.fromRGB(255,240,80); local LT_W=Color3.new(1,1,1); local LT_BLUE=Color3.fromRGB(120,200,255)
		-- Massive white flash (full screen)
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=LT_W;
			BackgroundTransparency=0.0; ZIndex=par.ZIndex+10; Parent=par})
		corner(fl,12)
		tw(fl,{BackgroundTransparency=1},0.18)
		task.delay(0.22, function() if fl.Parent then fl:Destroy() end end)
		-- Main bolt (thick)
		local mainBolt=new("Frame",{
			Size=UDim2.new(0,10,1.3,0); AnchorPoint=Vector2.new(0.5,0);
			Position=UDim2.new(0.5,0,-0.15,0); BackgroundColor3=LT_W;
			ZIndex=par.ZIndex+9; Parent=par;
		})
		tw(mainBolt,{BackgroundColor3=LT},0.1)
		task.delay(0.15, function() if mainBolt.Parent then tw(mainBolt,{BackgroundTransparency=1; Size=UDim2.new(0,3,1.3,0)},0.3) end end)
		task.delay(0.5, function() if mainBolt.Parent then mainBolt:Destroy() end end)
		-- Branch bolts
		for _=1,6 do
			local bx=0.35+math.random()*0.3; local by=math.random(10,80)/100
			local bw=math.random(2,4); local brot=math.random(-60,60)
			task.delay(0.03+math.random()*0.06, function()
				if not par.Parent then return end
				local branch=new("Frame",{
					Size=UDim2.new(0,bw,0,0); AnchorPoint=Vector2.new(0.5,0);
					Position=UDim2.new(bx,0,by,0); BackgroundColor3=LT;
					Rotation=brot; ZIndex=par.ZIndex+8; Parent=par;
				})
				tw(branch,{Size=UDim2.new(0,bw,0.15+math.random()*0.15,0)},0.06)
				task.delay(0.12, function() if branch.Parent then tw(branch,{BackgroundTransparency=1},0.2) end end)
				task.delay(0.35, function() if branch.Parent then branch:Destroy() end end)
			end)
		end
		-- Electric field (rapid flickering sparks)
		for _=1,16 do
			local sx=math.random(10,90)/100; local sy=math.random(10,90)/100; local sz=math.random(2,5)
			task.delay(math.random()*0.2, function()
				spawnPt(par,math.random()>0.5 and LT or LT_BLUE,sx,sy,sx+(math.random()-0.5)*0.15,sy+(math.random()-0.5)*0.15,sz,0.2+math.random()*0.15)
			end)
		end
		-- Yellow tint
		local tint=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=LT;
			BackgroundTransparency=0.60; ZIndex=par.ZIndex+6; Parent=par})
		corner(tint,12); tw(tint,{BackgroundTransparency=1},0.5)
		task.delay(0.55, function() if tint.Parent then tint:Destroy() end end)
		screenShake(20, 0.4)

		------------------------------------------------------------------------
		-- TIER 4: DRAGON'S BREATH ? azure flame sweep
		------------------------------------------------------------------------
	elseif moveId == "dragon_breath" then
		local AZ=Color3.fromRGB(50,180,255); local AZ_HOT=Color3.fromRGB(180,240,255); local AZ_DEEP=Color3.fromRGB(20,80,200)
		-- Blue flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=AZ;
			BackgroundTransparency=0.20; ZIndex=par.ZIndex+6; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.45)
		task.delay(0.5, function() if fl.Parent then fl:Destroy() end end)
		-- Fire breath sweep (wide flame from left side)
		local breath=new("Frame",{
			Size=UDim2.new(0,0,0.6,0); AnchorPoint=Vector2.new(0,0.5);
			Position=UDim2.new(-0.05,0,0.5,0); BackgroundColor3=AZ;
			BackgroundTransparency=0.15; ZIndex=par.ZIndex+7; Parent=par;
		})
		corner(breath,8)
		tw(breath,{Size=UDim2.new(1.2,0,0.6,0)},0.25,Enum.EasingStyle.Quad)
		task.delay(0.28, function()
			if breath.Parent then tw(breath,{BackgroundTransparency=1; Size=UDim2.new(1.2,0,0.3,0)},0.35) end
		end)
		task.delay(0.65, function() if breath.Parent then breath:Destroy() end end)
		-- Azure flame particles
		for _=1,20 do
			task.delay(math.random()*0.2, function()
				if not par.Parent then return end
				local sx=math.random(5,95)/100; local sy=0.3+math.random()*0.4; local sz=math.random(3,8)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,sy,0);
					BackgroundColor3=math.random()>0.4 and AZ_HOT or AZ; ZIndex=par.ZIndex+8; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx+0.15,0,sy-0.15,0); BackgroundTransparency=1; Size=UDim2.new(0,sz*0.5,0,sz*0.5)},0.4+math.random()*0.2)
				task.delay(0.65, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Heat shimmer ring
		local ring=new("Frame",{Size=UDim2.new(0.2,0,0.2,0); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1; ZIndex=par.ZIndex+7; Parent=par})
		corner(ring,999); stroke(ring,AZ_DEEP,3)
		tw(ring,{Size=UDim2.new(1.3,0,1.3,0)},0.45)
		task.delay(0.43, function() if ring.Parent then ring:Destroy() end end)
		screenShake(18, 0.45)

		------------------------------------------------------------------------
		-- TIER 4: ICE COFFIN ? ice prison encasement
		------------------------------------------------------------------------
	elseif moveId == "ice_coffin" then
		local IC=Color3.fromRGB(140,220,255); local IC_W=Color3.fromRGB(230,245,255); local IC_D=Color3.fromRGB(60,140,220)
		-- Blue-white flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=IC_W;
			BackgroundTransparency=0.25; ZIndex=par.ZIndex+6; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.5)
		task.delay(0.55, function() if fl.Parent then fl:Destroy() end end)
		-- Ice pillars rising from edges (left, right, top, bottom)
		local PILLARS={
			{x=0.05,y=1.0,w=0.12,h=0.0,rot=0,   tw={y=0.1,h=0.9}},
			{x=0.83,y=1.0,w=0.12,h=0.0,rot=0,   tw={y=0.1,h=0.9}},
			{x=0.2,y=1.0,w=0.08,h=0.0,rot=0,    tw={y=0.2,h=0.7}},
			{x=0.72,y=1.0,w=0.08,h=0.0,rot=0,   tw={y=0.2,h=0.7}},
		}
		for i,pd in ipairs(PILLARS) do
			task.delay(i*0.04, function()
				if not par.Parent then return end
				local pillar=new("Frame",{
					Size=UDim2.new(pd.w,0,pd.h,0); AnchorPoint=Vector2.new(0.5,1);
					Position=UDim2.new(pd.x,0,pd.y,0);
					BackgroundColor3=i%2==0 and IC or IC_W;
					BackgroundTransparency=0.15; Rotation=pd.rot;
					ZIndex=par.ZIndex+7; Parent=par;
				})
				corner(pillar,4)
				tw(pillar,{Size=UDim2.new(pd.w,0,pd.tw.h,0)},0.2,Enum.EasingStyle.Quad)
				task.delay(0.5, function() if pillar.Parent then tw(pillar,{BackgroundTransparency=1},0.35) end end)
				task.delay(0.9, function() if pillar.Parent then pillar:Destroy() end end)
			end)
		end
		-- Frost overlay that forms like ice on glass
		task.delay(0.15, function()
			if not par.Parent then return end
			local frost=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=IC_D;
				BackgroundTransparency=0.70; ZIndex=par.ZIndex+5; Parent=par})
			corner(frost,12)
			tw(frost,{BackgroundTransparency=0.40},0.3,Enum.EasingStyle.Sine)
			task.delay(0.5, function() if frost.Parent then tw(frost,{BackgroundTransparency=1},0.4) end end)
			task.delay(0.95, function() if frost.Parent then frost:Destroy() end end)
		end)
		-- Ice crystal shatter particles
		for _=1,12 do
			task.delay(0.3+math.random()*0.15, function()
				if not par.Parent then return end
				local sx=math.random(15,85)/100; local sy=math.random(15,85)/100; local sz=math.random(4,10)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(sx,0,sy,0); BackgroundColor3=IC_W; Rotation=45;
					ZIndex=par.ZIndex+8; Parent=par})
				tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.3,0,sy+(math.random()-0.5)*0.3,0);
					BackgroundTransparency=1; Rotation=math.random(-90,90)},0.5+math.random()*0.2)
				task.delay(0.75, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		screenShake(12, 0.35)

		------------------------------------------------------------------------
		-- TIER 5: VOID SLASH ? reality-tearing dimensional cut
		------------------------------------------------------------------------
	elseif moveId == "void_slash" then
		local V=Color3.fromRGB(40,0,60); local V_EDGE=Color3.fromRGB(180,0,255); local V_WHITE=Color3.fromRGB(220,180,255)
		-- Dark screen flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.fromRGB(0,0,0);
			BackgroundTransparency=0.0; ZIndex=par.ZIndex+8; Parent=par})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.35)
		task.delay(0.4, function() if fl.Parent then fl:Destroy() end end)
		-- Reality crack ? single massive diagonal line
		local crack=new("Frame",{
			Size=UDim2.new(0,0,0,3); AnchorPoint=Vector2.new(0,0.5);
			Position=UDim2.new(-0.05,0,0.5,0); BackgroundColor3=V_WHITE;
			Rotation=-25; ZIndex=par.ZIndex+9; Parent=par;
		})
		tw(crack,{Size=UDim2.new(1.3,0,0,3)},0.08,Enum.EasingStyle.Quad)
		task.delay(0.12, function()
			if crack.Parent then tw(crack,{Size=UDim2.new(1.3,0,0,8); BackgroundColor3=V_EDGE},0.05) end
		end)
		task.delay(0.35, function() if crack.Parent then tw(crack,{BackgroundTransparency=1; Size=UDim2.new(1.3,0,0,1)},0.3) end end)
		task.delay(0.7, function() if crack.Parent then crack:Destroy() end end)
		-- Void particles leaking through the crack
		for _=1,20 do
			task.delay(0.1+math.random()*0.15, function()
				if not par.Parent then return end
				local cx=math.random(10,90)/100; local cy=0.4+math.random()*0.2
				local sz=math.random(2,7)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(cx,0,cy,0);
					BackgroundColor3=math.random()>0.6 and V_EDGE or V; ZIndex=par.ZIndex+7; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(cx+(math.random()-0.5)*0.25,0,cy+(math.random()-0.5)*0.3,0);
					BackgroundTransparency=1},0.5+math.random()*0.3)
				task.delay(0.85, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Purple after-image distortion flash
		task.delay(0.1, function()
			if not par.Parent then return end
			local dist=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=V_EDGE;
				BackgroundTransparency=0.55; ZIndex=par.ZIndex+6; Parent=par})
			corner(dist,12); tw(dist,{BackgroundTransparency=1},0.4)
			task.delay(0.45, function() if dist.Parent then dist:Destroy() end end)
		end)
		screenShake(20, 0.5)

		------------------------------------------------------------------------
		-- TIER 5: HOLY BARRIER ? divine shield on PLAYER
		------------------------------------------------------------------------
	elseif moveId == "holy_barrier" then
		local shieldPar = CombatUI.plPan or par
		local HB=Color3.fromRGB(255,250,200); local HB_GOLD=Color3.fromRGB(255,220,100); local HB_W=Color3.fromRGB(255,255,240)
		-- Golden flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=HB;
			BackgroundTransparency=0.30; ZIndex=shieldPar.ZIndex+5; Parent=shieldPar})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.6,Enum.EasingStyle.Sine)
		task.delay(0.65, function() if fl.Parent then fl:Destroy() end end)
		-- Hexagonal barrier rings (3 layers)
		for ri=1,3 do
			task.delay(ri*0.1, function()
				if not shieldPar.Parent then return end
				local sz=0.4+ri*0.25
				local ring=new("Frame",{
					Size=UDim2.new(sz,0,sz,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1;
					Rotation=ri*30; ZIndex=shieldPar.ZIndex+6+ri; Parent=shieldPar;
				})
				corner(ring,4); stroke(ring,ri==2 and HB_GOLD or HB,ri==2 and 3 or 2)
				tw(ring,{Size=UDim2.new(sz+0.15,0,sz+0.15,0); Rotation=ri*30+15},0.5,Enum.EasingStyle.Sine)
				task.delay(0.6, function() if ring.Parent then tw(ring,{BackgroundTransparency=1},0.4) end end)
				task.delay(1.05, function() if ring.Parent then ring:Destroy() end end)
			end)
		end
		-- Holy sparkle particles
		for _=1,10 do
			task.delay(math.random()*0.4, function()
				if not shieldPar.Parent then return end
				local sx=math.random(15,85)/100; local sy=math.random(15,85)/100; local sz=math.random(3,7)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,sy,0);
					BackgroundColor3=HB_W; Rotation=45; ZIndex=shieldPar.ZIndex+8; Parent=shieldPar})
				tw(pt,{Size=UDim2.new(0,sz*2,0,sz*2); BackgroundTransparency=1},0.5+math.random()*0.3)
				task.delay(0.85, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		screenShake(10, 0.25)

		------------------------------------------------------------------------
		-- TIER 5: INFERNO DOMAIN ? fire domain expansion
		------------------------------------------------------------------------
	elseif moveId == "inferno_domain" then
		local ID_CORE=Color3.fromRGB(255,40,0); local ID_HOT=Color3.fromRGB(255,200,50); local ID_DK=Color3.fromRGB(120,0,0)
		-- Dark-to-red domain sphere expanding from center
		local dome=new("Frame",{
			Size=UDim2.new(0,0,0,0); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=ID_DK;
			ZIndex=par.ZIndex+8; Parent=par;
		})
		corner(dome,999)
		tw(dome,{Size=UDim2.new(1.2,0,1.2,0); BackgroundColor3=ID_CORE},0.5,Enum.EasingStyle.Back)
		task.delay(0.55, function()
			if dome.Parent then tw(dome,{BackgroundTransparency=0.3},0.2) end
		end)
		-- Lava crack lines inside dome
		task.delay(0.35, function()
			if not dome.Parent then return end
			for k=1,8 do
				local angle=k*45+math.random(-15,15)
				local lava=new("Frame",{
					Size=UDim2.new(0,2,0,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=ID_HOT;
					Rotation=angle; ZIndex=dome.ZIndex+1; Parent=dome;
				})
				tw(lava,{Size=UDim2.new(0,2,0.4+math.random()*0.3,0)},0.2+k*0.02)
				task.delay(0.4, function() if lava.Parent then tw(lava,{BackgroundTransparency=1},0.35) end end)
				task.delay(0.8, function() if lava.Parent then lava:Destroy() end end)
			end
		end)
		-- Fire particles erupting everywhere
		task.delay(0.4, function()
			for _=1,25 do
				local a=math.random(0,360); local r=math.rad(a); local d=math.random()*0.5
				spawnPt(par,math.random()>0.5 and ID_CORE or ID_HOT,0.5,0.5,0.5+math.cos(r)*d,0.5+math.sin(r)*d,math.random(2,7),0.5+math.random()*0.3)
			end
		end)
		-- Fade and collapse
		task.delay(1.1, function()
			if dome.Parent then tw(dome,{BackgroundTransparency=1},0.4) end
			task.delay(0.45, function() if dome.Parent then dome:Destroy() end end)
		end)
		screenShake(22, 0.6)

		------------------------------------------------------------------------
		-- TIER 5: SOUL MEND ? full restoration holy light on PLAYER
		------------------------------------------------------------------------
	elseif moveId == "soul_mend" then
		local healPar = CombatUI.plPan or par
		local SM=Color3.fromRGB(240,255,220); local SM_GOLD=Color3.fromRGB(255,240,120); local SM_W=Color3.fromRGB(255,255,255)
		-- Bright white flash
		local fl=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=SM_W;
			BackgroundTransparency=0.10; ZIndex=healPar.ZIndex+8; Parent=healPar})
		corner(fl,12); tw(fl,{BackgroundTransparency=1},0.5)
		task.delay(0.55, function() if fl.Parent then fl:Destroy() end end)
		-- Light beam pillar on player
		local beam=new("Frame",{
			Size=UDim2.new(0.4,0,0,0); AnchorPoint=Vector2.new(0.5,1);
			Position=UDim2.new(0.5,0,1.05,0); BackgroundColor3=SM_GOLD;
			BackgroundTransparency=0.2; ZIndex=healPar.ZIndex+7; Parent=healPar;
		})
		tw(beam,{Size=UDim2.new(0.4,0,1.3,0)},0.2,Enum.EasingStyle.Quad)
		task.delay(0.5, function() if beam.Parent then tw(beam,{BackgroundTransparency=1; Size=UDim2.new(0.1,0,1.3,0)},0.4) end end)
		task.delay(0.95, function() if beam.Parent then beam:Destroy() end end)
		-- Massive rising healing particles
		for _=1,18 do
			task.delay(math.random()*0.4, function()
				if not healPar.Parent then return end
				local sx=math.random(10,90)/100; local sz=math.random(3,8)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,0.95,0);
					BackgroundColor3=math.random()>0.4 and SM_GOLD or SM;
					ZIndex=healPar.ZIndex+6; Parent=healPar})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.1,0,-0.15,0); BackgroundTransparency=1},0.8+math.random()*0.3)
				task.delay(1.15, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Concentric healing rings
		for ri=1,3 do
			task.delay(ri*0.12, function()
				if not healPar.Parent then return end
				local ring=new("Frame",{Size=UDim2.new(0.1,0,0.1,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1;
					ZIndex=healPar.ZIndex+7; Parent=healPar})
				corner(ring,999); stroke(ring,ri==2 and SM_GOLD or SM,2)
				tw(ring,{Size=UDim2.new(0.5+ri*0.3,0,0.5+ri*0.3,0)},0.5+ri*0.1,Enum.EasingStyle.Sine)
				task.delay(0.55, function() if ring.Parent then ring:Destroy() end end)
			end)
		end

		------------------------------------------------------------------------
		-- TIER 6: REALITY TEAR ? rip a hole in existence
		------------------------------------------------------------------------
	elseif moveId == "reality_tear" then
		local RT=Color3.fromRGB(20,0,40); local RT_EDGE=Color3.fromRGB(200,0,255); local RT_W=Color3.fromRGB(255,200,255)
		-- Total darkness
		local dark=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.fromRGB(0,0,0);
			BackgroundTransparency=0.0; ZIndex=par.ZIndex+9; Parent=par})
		corner(dark,12)
		tw(dark,{BackgroundTransparency=0.5},0.3)
		-- Horizontal reality tear line
		task.delay(0.2, function()
			if not par.Parent then return end
			local tear=new("Frame",{
				Size=UDim2.new(0,0,0,2); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=RT_W;
				ZIndex=par.ZIndex+11; Parent=par;
			})
			tw(tear,{Size=UDim2.new(1.2,0,0,2)},0.06,Enum.EasingStyle.Quad)
			task.delay(0.08, function()
				if tear.Parent then
					tw(tear,{Size=UDim2.new(1.2,0,0,12); BackgroundColor3=RT_EDGE},0.06)
					-- Void bleeds through the tear
					task.delay(0.06, function()
						if not par.Parent then return end
						local bleed=new("Frame",{
							Size=UDim2.new(1.2,0,0,12); AnchorPoint=Vector2.new(0.5,0.5);
							Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=RT;
							ZIndex=par.ZIndex+10; Parent=par;
						})
						tw(bleed,{Size=UDim2.new(1.2,0,0.5,0)},0.35,Enum.EasingStyle.Quad)
						task.delay(0.4, function() if bleed.Parent then tw(bleed,{BackgroundTransparency=1},0.4) end end)
						task.delay(0.85, function() if bleed.Parent then bleed:Destroy() end end)
					end)
				end
			end)
			task.delay(0.5, function() if tear.Parent then tw(tear,{BackgroundTransparency=1},0.35) end end)
			task.delay(0.9, function() if tear.Parent then tear:Destroy() end end)
		end)
		-- Void particles pouring out
		for _=1,28 do
			task.delay(0.25+math.random()*0.2, function()
				if not par.Parent then return end
				local sx=math.random(5,95)/100; local sz=math.random(2,8)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz); Position=UDim2.new(sx,0,0.45+math.random()*0.1,0);
					BackgroundColor3=math.random()>0.5 and RT_EDGE or RT; ZIndex=par.ZIndex+10; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(sx+(math.random()-0.5)*0.3,0,math.random()>0.5 and -0.1 or 1.1,0);
					BackgroundTransparency=1},0.6+math.random()*0.3)
				task.delay(0.95, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Fade darkness
		task.delay(0.7, function()
			if dark.Parent then tw(dark,{BackgroundTransparency=1},0.45) end
			task.delay(0.5, function() if dark.Parent then dark:Destroy() end end)
		end)
		screenShake(25, 0.6)

		------------------------------------------------------------------------
		-- TIER 6: DOMAIN EXPANSION (generic, NOT infinite void)
		------------------------------------------------------------------------
	elseif moveId == "domain_expansion" then
		local DE=Color3.fromRGB(10,0,30); local DE_EDGE=Color3.fromRGB(160,0,255); local DE_W=Color3.fromRGB(240,200,255)
		-- Dark sphere expansion
		local dome=new("Frame",{
			Size=UDim2.new(0,0,0,0); AnchorPoint=Vector2.new(0.5,0.5);
			Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=DE;
			ZIndex=par.ZIndex+9; Parent=par;
		})
		corner(dome,999)
		tw(dome,{Size=UDim2.new(1.3,0,1.3,0)},0.55,Enum.EasingStyle.Back)
		-- "Domain Expansion" text flash
		task.delay(0.15, function()
			if not par.Parent then return end
			local txt=new("TextLabel",{
				Size=UDim2.new(0.9,0,0,20); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.38,0); BackgroundTransparency=1;
				Text="DOMAIN EXPANSION"; TextColor3=DE_EDGE; Font=Enum.Font.GothamBlack;
				TextSize=10; TextTransparency=0.5; ZIndex=par.ZIndex+12; Parent=par;
			})
			tw(txt,{TextTransparency=0; TextSize=16},0.35,Enum.EasingStyle.Back)
			task.delay(0.6, function() if txt.Parent then tw(txt,{TextTransparency=1},0.3) end end)
			task.delay(0.95, function() if txt.Parent then txt:Destroy() end end)
		end)
		-- Cursed energy tendrils inside the dome
		task.delay(0.4, function()
			if not dome.Parent then return end
			for k=1,12 do
				local angle=k*30; local rad=math.rad(angle)
				local tendril=new("Frame",{
					Size=UDim2.new(0,2,0,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=DE_EDGE;
					Rotation=angle; ZIndex=dome.ZIndex+1; Parent=dome;
				})
				tw(tendril,{Size=UDim2.new(0,2,0.5+math.random()*0.2,0)},0.25+k*0.015)
				task.delay(0.4, function() if tendril.Parent then tw(tendril,{BackgroundTransparency=1},0.3) end end)
				task.delay(0.75, function() if tendril.Parent then tendril:Destroy() end end)
			end
		end)
		-- Energy explosion
		task.delay(0.6, function()
			for _=1,30 do
				local a=math.random(0,360); local r=math.rad(a); local d=0.3+math.random()*0.25
				spawnPt(par,math.random()>0.5 and DE_EDGE or DE_W,0.5,0.5,0.5+math.cos(r)*d,0.5+math.sin(r)*d,math.random(2,7),0.55+math.random()*0.25)
			end
		end)
		-- Purple pulses
		for pi=1,3 do
			task.delay(0.3+pi*0.18, function()
				if not par.Parent then return end
				local pf=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=DE_EDGE;
					BackgroundTransparency=0.75; ZIndex=par.ZIndex+7; Parent=par})
				corner(pf,12); tw(pf,{BackgroundTransparency=1},0.35)
				task.delay(0.4, function() if pf.Parent then pf:Destroy() end end)
			end)
		end
		-- Collapse dome
		task.delay(1.15, function()
			if dome.Parent then tw(dome,{BackgroundTransparency=1},0.4) end
			task.delay(0.45, function() if dome.Parent then dome:Destroy() end end)
		end)
		screenShake(25, 0.7)

		------------------------------------------------------------------------
		-- TIER 6: SOUL REAP ? harvest the enemy's very soul
		------------------------------------------------------------------------
	elseif moveId == "soul_reap" then
		local SR=Color3.fromRGB(50,0,80); local SR_EDGE=Color3.fromRGB(180,60,255); local SR_DK=Color3.fromRGB(15,0,30)
		-- Dark veil
		local veil=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=SR_DK;
			BackgroundTransparency=0.10; ZIndex=par.ZIndex+5; Parent=par})
		corner(veil,12); tw(veil,{BackgroundTransparency=0.50},0.3)
		task.delay(0.9, function() if veil.Parent then tw(veil,{BackgroundTransparency=1},0.4) end end)
		task.delay(1.35, function() if veil.Parent then veil:Destroy() end end)
		-- Vortex spinning drain (ring that spins and shrinks)
		for ri=1,3 do
			local startSz=0.8+ri*0.2
			task.delay(ri*0.08, function()
				if not par.Parent then return end
				local ring=new("Frame",{
					Size=UDim2.new(startSz,0,startSz,0); AnchorPoint=Vector2.new(0.5,0.5);
					Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1;
					Rotation=0; ZIndex=par.ZIndex+6+ri; Parent=par;
				})
				corner(ring,999); stroke(ring,ri==2 and SR_EDGE or SR,ri==2 and 3 or 2)
				tw(ring,{Size=UDim2.new(0.05,0,0.05,0); Rotation=360},0.7,Enum.EasingStyle.Quad)
				task.delay(0.68, function() if ring.Parent then ring:Destroy() end end)
			end)
		end
		-- Soul particles being ripped out (larger, more dramatic)
		for _=1,20 do
			local a=math.random(0,360); local r=math.rad(a); local d=0.35+math.random()*0.2
			task.delay(math.random()*0.2, function()
				if not par.Parent then return end
				local sz=math.random(4,10)
				local pt=new("Frame",{Size=UDim2.new(0,sz,0,sz);
					Position=UDim2.new(0.5+math.cos(r)*d,0,0.5+math.sin(r)*d,0);
					BackgroundColor3=math.random()>0.5 and SR_EDGE or Color3.fromRGB(200,160,255);
					ZIndex=par.ZIndex+8; Parent=par})
				corner(pt,999)
				tw(pt,{Position=UDim2.new(0.5,0,0.5,0); BackgroundTransparency=1; Size=UDim2.new(0,2,0,2)},0.5+math.random()*0.2,Enum.EasingStyle.Sine)
				task.delay(0.75, function() if pt.Parent then pt:Destroy() end end)
			end)
		end
		-- Central soul absorb flash
		task.delay(0.55, function()
			if not par.Parent then return end
			local core=new("Frame",{Size=UDim2.new(0.4,0,0.4,0); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.5,0); BackgroundColor3=SR_EDGE;
				BackgroundTransparency=0.2; ZIndex=par.ZIndex+10; Parent=par})
			corner(core,999)
			tw(core,{Size=UDim2.new(0,0,0,0); BackgroundTransparency=1},0.3,Enum.EasingStyle.Back,Enum.EasingDirection.In)
			task.delay(0.35, function() if core.Parent then core:Destroy() end end)
		end)
		screenShake(20, 0.5)

		------------------------------------------------------------------------
		-- TIER 6: DIVINE JUDGEMENT ? golden beam of judgement from the sky
		------------------------------------------------------------------------
	elseif moveId == "divine_judgement" then
		local DJ=Color3.fromRGB(255,255,200); local DJ_GOLD=Color3.fromRGB(255,210,55); local DJ_W=Color3.new(1,1,1)
		-- Phase 1: Darkness before the light
		local dark=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=Color3.fromRGB(0,0,0);
			BackgroundTransparency=0.30; ZIndex=par.ZIndex+5; Parent=par})
		corner(dark,12)
		-- Phase 2: Massive golden beam from above
		task.delay(0.2, function()
			if not par.Parent then return end
			-- Beam of light
			local beam=new("Frame",{
				Size=UDim2.new(0,0,1.3,0); AnchorPoint=Vector2.new(0.5,0);
				Position=UDim2.new(0.5,0,-0.15,0); BackgroundColor3=DJ_W;
				BackgroundTransparency=0.0; ZIndex=par.ZIndex+10; Parent=par;
			})
			tw(beam,{Size=UDim2.new(0,40,1.3,0)},0.12,Enum.EasingStyle.Quad)
			task.delay(0.15, function()
				if beam.Parent then tw(beam,{Size=UDim2.new(0,25,1.3,0); BackgroundColor3=DJ_GOLD},0.1) end
			end)
			-- Beam glow halo
			local glow=new("Frame",{
				Size=UDim2.new(0,60,1.3,0); AnchorPoint=Vector2.new(0.5,0);
				Position=UDim2.new(0.5,0,-0.15,0); BackgroundColor3=DJ;
				BackgroundTransparency=0.55; ZIndex=par.ZIndex+9; Parent=par;
			})
			tw(glow,{Size=UDim2.new(0,100,1.3,0)},0.18)
			task.delay(0.5, function()
				if beam.Parent then tw(beam,{BackgroundTransparency=1; Size=UDim2.new(0,5,1.3,0)},0.4) end
				if glow.Parent then tw(glow,{BackgroundTransparency=1},0.45) end
			end)
			task.delay(0.95, function()
				if beam.Parent then beam:Destroy() end
				if glow.Parent then glow:Destroy() end
			end)
		end)
		-- Phase 3: Impact explosion at bottom
		task.delay(0.25, function()
			if not par.Parent then return end
			-- White flash
			local imp=new("Frame",{Size=UDim2.new(1,0,1,0); BackgroundColor3=DJ_W;
				BackgroundTransparency=0.0; ZIndex=par.ZIndex+11; Parent=par})
			corner(imp,12); tw(imp,{BackgroundTransparency=1},0.2)
			task.delay(0.25, function() if imp.Parent then imp:Destroy() end end)
			-- Explosion ring
			local ring=new("Frame",{Size=UDim2.new(0,8,0,8); AnchorPoint=Vector2.new(0.5,0.5);
				Position=UDim2.new(0.5,0,0.7,0); BackgroundTransparency=1;
				ZIndex=par.ZIndex+9; Parent=par})
			corner(ring,999); stroke(ring,DJ_GOLD,4)
			tw(ring,{Size=UDim2.new(1.4,0,1.4,0)},0.4,Enum.EasingStyle.Quad)
			task.delay(0.38, function() if ring.Parent then ring:Destroy() end end)
		end)
		-- Golden energy particles erupting
		task.delay(0.28, function()
			for _=1,25 do
				local a=math.random(0,360); local r=math.rad(a); local d=0.25+math.random()*0.3
				spawnPt(par,math.random()>0.4 and DJ_GOLD or DJ,0.5,0.7,0.5+math.cos(r)*d,0.7+math.sin(r)*d-0.2,math.random(3,8),0.4+math.random()*0.25)
			end
		end)
		-- Light rays radiating from impact
		task.delay(0.3, function()
			if not par.Parent then return end
			for k=1,8 do
				local angle=k*45
				local ray=new("Frame",{
					Size=UDim2.new(0,2,0,0); AnchorPoint=Vector2.new(0.5,1);
					Position=UDim2.new(0.5,0,0.7,0); BackgroundColor3=DJ;
					Rotation=angle; ZIndex=par.ZIndex+8; Parent=par;
				})
				tw(ray,{Size=UDim2.new(0,2,0.5+math.random()*0.2,0)},0.2+k*0.015)
				task.delay(0.35, function() if ray.Parent then tw(ray,{BackgroundTransparency=1},0.3) end end)
				task.delay(0.7, function() if ray.Parent then ray:Destroy() end end)
			end
		end)
		-- Fade darkness
		task.delay(0.3, function()
			if dark.Parent then tw(dark,{BackgroundTransparency=1},0.5) end
			task.delay(0.55, function() if dark.Parent then dark:Destroy() end end)
		end)
		screenShake(25, 0.6)

		------------------------------------------------------------------------
		-- FALLBACK ? generic VFX for any unknown move
		------------------------------------------------------------------------
	else
		local def = MoveConfig.GetById(moveId)
		if def then playVFX(def.Element, isCrit, par, def.VFXStyle or "burst") end
	end
end

---------------------------------------------------------------------------
-- STORY TAB
---------------------------------------------------------------------------
do
	local p=tabPanels["Story"]
	local s=scrollList(p,nil,nil,8)
	local ACT_LABS={[1]="ACT I \x97 Awakening";[6]="ACT II \x97 Grade Up";[11]="ACT III \x97 Shibuya";[18]="ACT IV \x97 Culling Game";[25]="ACT V \x97 Final Battle"}

	for _,ch in ipairs(StoryConfig.Chapters) do
		if ACT_LABS[ch.Id] then
			local ah=new("Frame",{Size=UDim2.new(1,0,0,32);BackgroundColor3=C.BG_CARD2;LayoutOrder=ch.Id-0.5;Parent=s})
			corner(ah,7); stroke(ah,C.VOID,1)
			new("TextLabel",{Size=UDim2.new(1,-14,1,0);Position=UDim2.new(0,10,0,0);BackgroundTransparency=1;
				Text="??  "..ACT_LABS[ch.Id];TextColor3=C.ACCENT_LT;Font=Enum.Font.GothamBold;TextSize=11;TextXAlignment=Enum.TextXAlignment.Left;Parent=ah})
		end

		local card=fixCard(s,ch.Id,96); pad(card,10)
		new("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(22,14,42));ColorSequenceKeypoint.new(1,Color3.fromRGB(14,9,28))});Rotation=90;Parent=card})
		local nb=new("Frame",{Size=UDim2.new(0,28,0,22);Position=UDim2.new(0,0,0,0);BackgroundColor3=ch.DiffColor;Parent=card}); corner(nb,5)
		new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text=tostring(ch.Id);TextColor3=Color3.fromRGB(10,5,20);Font=Enum.Font.GothamBlack;TextSize=11;Parent=nb})
		new("TextLabel",{Size=UDim2.new(1,-104,0,22);Position=UDim2.new(0,32,0,0);BackgroundTransparency=1;
			Text=ch.Title;TextColor3=C.WHITE;Font=Enum.Font.GothamBlack;TextSize=12;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		local dp=new("Frame",{Size=UDim2.new(0,68,0,16);Position=UDim2.new(1,-68,0,3);BackgroundColor3=ch.DiffColor;Parent=card}); corner(dp,999)
		new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text=ch.Difficulty;TextColor3=Color3.fromRGB(10,5,20);Font=Enum.Font.GothamBold;TextSize=7;Parent=dp})
		new("TextLabel",{Size=UDim2.new(1,0,0,13);Position=UDim2.new(0,0,0,26);BackgroundTransparency=1;
			Text=ch.Subtitle;TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=10;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		new("TextLabel",{Size=UDim2.new(1,0,0,11);Position=UDim2.new(0,0,0,42);BackgroundTransparency=1;
			Text=ch.RewardPreview;TextColor3=C.TEAL;Font=Enum.Font.Gotham;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		local sl=new("TextLabel",{Size=UDim2.new(1,-110,0,16);Position=UDim2.new(0,0,0,60);BackgroundTransparency=1;
			Text="?? Locked";TextColor3=C.GREY;Font=Enum.Font.GothamBold;TextSize=10;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		local sb=makeBtn(card,"?? START",UDim2.new(0,98,0,26),UDim2.new(1,-100,0,58),C.ACCENT); sb.TextSize=9

		local cid=ch.Id
		local chDef=ch
		sb.MouseButton1Click:Connect(function()
			if inCombat or inRaid or dialogueActive then return end
			local lines=chDef.DialogueBefore or {"[ A battle awaits... ]"}
			showDialogue(lines, chDef.Title, cid, chDef.Icon or "??", function()
				R.StartStoryCombat:FireServer(cid)
				switchTab("Combat")
			end)
		end)
		stChapterBtns[ch.Id]={Card=card;SL=sl;SB=sb}
	end
end

---------------------------------------------------------------------------
-- RAIDS TAB
---------------------------------------------------------------------------
do
	local p=tabPanels["Raids"]
	local s=scrollList(p,nil,nil,10)
	UI.raidScroll=s

	local hc=fixCard(s,1,158); pad(hc,14)
	new("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(0,30,60));ColorSequenceKeypoint.new(1,Color3.fromRGB(4,12,28))});Rotation=135;Parent=hc})
	stroke(hc,Color3.fromRGB(100,200,255),2)
	new("TextLabel",{Size=UDim2.new(1,0,0,26);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;
		Text="?  GOJO SATORU RAID";TextColor3=Color3.fromRGB(100,210,255);Font=Enum.Font.GothamBlack;TextSize=17;TextXAlignment=Enum.TextXAlignment.Left;Parent=hc})
	new("TextLabel",{Size=UDim2.new(1,0,0,14);Position=UDim2.new(0,0,0,28);BackgroundTransparency=1;
		Text="The Strongest. 250,000 HP. Every 4 player moves: Infinite Void.";TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=hc})
	new("TextLabel",{Size=UDim2.new(1,0,0,13);Position=UDim2.new(0,0,0,44);BackgroundTransparency=1;
		Text="?? Win: 30 Tokens  ?  ?? Participate: 5  ?  ?? 1% Infinite Void drop";TextColor3=C.TEAL;Font=Enum.Font.GothamMedium;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=hc})
	local cdBg=new("Frame",{Size=UDim2.new(1,0,0,20);Position=UDim2.new(0,0,0,60);BackgroundColor3=Color3.fromRGB(20,10,40);Parent=hc}); corner(cdBg,6)
	RaidUI.coolFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=Color3.fromRGB(100,200,255);Parent=cdBg}); corner(RaidUI.coolFill,6)
	RaidUI.coolLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="Ready!";TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=10;ZIndex=2;Parent=cdBg})

	UI.startRaidBtn=makeBtn(hc,"?  ENTER RAID",UDim2.new(0,180,0,42),UDim2.new(0.5,-90,0,86),Color3.fromRGB(0,140,220)); UI.startRaidBtn.TextSize=13

	local GOJO_RAID_INTRO={
		"[ The air shifts before you see him. The temperature drops three degrees. ]",
		"[ Then he appears. Casual. Unbothered. Slightly annoyed you took this long. ]",
		"GOJO: \"So you actually showed up. Good. I was starting to get bored.\"",
		"GOJO: \"250,000 HP. I'm not holding back. Well \xe2\x80\x94 I'm holding back a little. But not the fun amount.\"",
		"GOJO: \"Every four moves I use Domain Expansion: Infinite Void. Fair warning. Well. Warning, anyway. Fair is debatable.\"",
		"GOJO: \"Oh, and if you somehow manage to kill me? You get a 1% chance at Infinite Void as a drop. I find that hilarious.\"",
		"GOJO: \"The strongest sorcerer in history, defeated by someone who farms curses for pocket change. Incredible.\"",
		"GOJO: \"Come on then. Show me what you've got. I mean it \xe2\x80\x94 actually try. I want to feel something today.\"",
	}
	UI.startRaidBtn.MouseButton1Click:Connect(function()
		if inCombat or inRaid or dialogueActive then return end
		showDialogue(GOJO_RAID_INTRO,"GOJO SATORU RAID",nil,"?",function()
			R.StartRaid:FireServer()
		end)
	end)

	local ra=fixCard(s,2,230); stroke(ra,Color3.fromRGB(100,200,255),2); pad(ra,12); UI.raidArena=ra; ra.Visible=false
	local rebg=new("Frame",{Size=UDim2.new(1,0,0,22);Position=UDim2.new(0,0,0,0);BackgroundColor3=Color3.fromRGB(28,8,8);Parent=ra}); corner(rebg,6)
	RaidUI.enHpFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.BLUE;Parent=rebg}); corner(RaidUI.enHpFill,6)
	RaidUI.enHpLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="HP: 250,000";TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=10;ZIndex=2;Parent=rebg})
	local rpbg=new("Frame",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,28);BackgroundColor3=Color3.fromRGB(8,28,8);Parent=ra}); corner(rpbg,5)
	RaidUI.plHpFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.GREEN;Parent=rpbg}); corner(RaidUI.plHpFill,5)
	RaidUI.plHpLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="YOUR HP";TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=9;ZIndex=2;Parent=rpbg})
	RaidUI.dmgLbl=new("TextLabel",{Size=UDim2.new(1,0,0,16);Position=UDim2.new(0,0,0,52);BackgroundTransparency=1;
		Text="Damage dealt: 0";TextColor3=C.ORANGE;Font=Enum.Font.GothamBold;TextSize=11;TextXAlignment=Enum.TextXAlignment.Left;Parent=ra})
	RaidUI.logLbl=new("TextLabel",{Size=UDim2.new(1,0,0,40);Position=UDim2.new(0,0,0,70);BackgroundTransparency=1;Text="";
		TextColor3=C.WHITE;Font=Enum.Font.Gotham;TextSize=10;TextWrapped=true;TextXAlignment=Enum.TextXAlignment.Left;Parent=ra})
	local rmf=new("Frame",{Size=UDim2.new(1,0,0,96);Position=UDim2.new(0,0,0,114);BackgroundTransparency=1;Parent=ra}); UI.raidMoveBtnFrame=rmf
	gridL(rmf,UDim2.new(0.48,0,0,44))

	local rrc=fixCard(s,3,64); stroke(rrc,C.GOLD,2); pad(rrc,12); UI.raidResultCard=rrc; rrc.Visible=false
	RaidUI.resLbl=new("TextLabel",{Size=UDim2.new(1,0,0,26);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;Text="";TextColor3=C.GOLD;Font=Enum.Font.GothamBlack;TextSize=18;Parent=rrc})
	RaidUI.resSub=new("TextLabel",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,28);BackgroundTransparency=1;Text="";TextColor3=C.WHITE;Font=Enum.Font.GothamMedium;TextSize=11;Parent=rrc})

	secHdr(s,"??  RAID SHOP",10,C.ORANGE)
	local _,rscInner=autoCard(s,11,C.BG_CARD2,8,6)
	local SHOP={{Id="shop_clan_roll";N="Clan Roll ??";Cost=10;Col=C.PINK};
		{Id="shop_essence_500";N="Soul Essence ?500 ?";Cost=20;Col=C.BLUE};
		{Id="shop_frag_50";N="Spirit Frags ?50 ??";Cost=15;Col=C.ACCENT_LT};
		{Id="shop_rare_item";N="Rare Item ??";Cost=50;Col=C.GREEN};
		{Id="shop_epic_item";N="Epic Item ??";Cost=100;Col=C.ACCENT_LT};
		{Id="shop_leg_item";N="Legendary Item ??";Cost=200;Col=C.GOLD}}
	for i,sd in ipairs(SHOP) do
		local row=new("Frame",{Size=UDim2.new(1,0,0,40);BackgroundColor3=C.BG_CARD;LayoutOrder=i;Parent=rscInner})
		corner(row,7); stroke(row,C.BORDER,1); pad(row,6)
		new("TextLabel",{Size=UDim2.new(0.6,0,0,16);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;
			Text=sd.N;TextColor3=sd.Col;Font=Enum.Font.GothamBold;TextSize=11;TextXAlignment=Enum.TextXAlignment.Left;Parent=row})
		local bb=makeBtn(row,"?? "..sd.Cost.." RT",UDim2.new(0,90,0,28),UDim2.new(1,-94,0,6),C.ORANGE); bb.TextSize=9
		local sid=sd.Id; bb.MouseButton1Click:Connect(function() R.BuyRaidItem:FireServer(sid) end)
	end

	secHdr(s,"??  RAID LEADERBOARD (Top 100 DMG)",20,C.GOLD)
	local _,lbInner=autoCard(s,21,C.BG_CARD2,8,4)
	for i=1,15 do
		local row=new("Frame",{Size=UDim2.new(1,0,0,26);BackgroundColor3=C.BG_CARD;LayoutOrder=i;Parent=lbInner}); corner(row,5)
		new("TextLabel",{Size=UDim2.new(0,26,1,0);BackgroundTransparency=1;Text=tostring(i)..".";
			TextColor3=i<=3 and C.GOLD or C.GREY;Font=Enum.Font.GothamBold;TextSize=10;Parent=row})
		local nl=new("TextLabel",{Size=UDim2.new(0.6,0,1,0);Position=UDim2.new(0,28,0,0);BackgroundTransparency=1;
			Text="---";TextColor3=C.WHITE;Font=Enum.Font.GothamMedium;TextSize=10;TextXAlignment=Enum.TextXAlignment.Left;Parent=row})
		local dl=new("TextLabel",{Size=UDim2.new(0.35,0,1,0);Position=UDim2.new(0.65,0,0,0);BackgroundTransparency=1;
			Text="";TextColor3=C.ORANGE;Font=Enum.Font.GothamBold;TextSize=10;TextXAlignment=Enum.TextXAlignment.Right;Parent=row})
		rdLbRows[i]={N=nl;D=dl}
	end
	local refRow=new("Frame",{Size=UDim2.new(1,0,0,34);BackgroundTransparency=1;LayoutOrder=99;Parent=lbInner})
	local refBtn=makeBtn(refRow,"?? Refresh",UDim2.new(0,110,0,30),UDim2.new(0.5,-55,0,2),C.GREY); refBtn.TextSize=10
	refBtn.MouseButton1Click:Connect(function()
		local lb=R.GetRaidLeaderboard:InvokeServer()
		if lb then for i,row in ipairs(rdLbRows) do local e=lb[i]
				if e then row.N.Text=e.Name; row.D.Text=fmt(e.Damage) else row.N.Text="---"; row.D.Text="" end end end
	end)

	-- Raid battle overlay
	local rbo=new("Frame",{Size=UDim2.new(1,0,1,0);Position=UDim2.new(0,0,0,0);
		BackgroundColor3=Color3.fromRGB(3,0,12);BackgroundTransparency=1;ZIndex=20;Visible=false;Parent=p})
	UI.raidBattleOverlay=rbo
	new("UIGradient",{Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(0,18,45));
		ColorSequenceKeypoint.new(1,Color3.fromRGB(3,0,12))});Rotation=135;Parent=rbo})

	local bossCard=new("Frame",{Size=UDim2.new(1,-24,0,118);Position=UDim2.new(0,12,0,18);
		BackgroundColor3=Color3.fromRGB(10,4,26);ZIndex=21;Parent=rbo})
	corner(bossCard,12); stroke(bossCard,Color3.fromRGB(100,200,255),2)
	local _bossImgLbl=new("ImageLabel",{
		Size=UDim2.new(0,90,0,110); Position=UDim2.new(1,-102,0,4);
		BackgroundTransparency=1; Image=_gojoImage; ScaleType=Enum.ScaleType.Crop;
		ZIndex=22; Parent=bossCard})
	corner(_bossImgLbl,10)
	new("TextLabel",{Size=UDim2.new(1,-16,0,24);Position=UDim2.new(0,12,0,6);BackgroundTransparency=1;
		Text="?  GOJO SATORU";TextColor3=Color3.fromRGB(100,210,255);Font=Enum.Font.GothamBlack;
		TextSize=15;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=22;Parent=bossCard})
	local rebg2=new("Frame",{Size=UDim2.new(1,-24,0,22);Position=UDim2.new(0,12,0,36);
		BackgroundColor3=Color3.fromRGB(28,8,8);ZIndex=22;Parent=bossCard}); corner(rebg2,6)
	RaidUI.enHpFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.BLUE;ZIndex=23;Parent=rebg2}); corner(RaidUI.enHpFill,6)
	RaidUI.enHpLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="HP: 250,000";
		TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=10;ZIndex=24;Parent=rebg2})
	RaidUI.dmgLbl=new("TextLabel",{Size=UDim2.new(1,-24,0,16);Position=UDim2.new(0,12,0,66);BackgroundTransparency=1;
		Text="Damage dealt: 0";TextColor3=C.ORANGE;Font=Enum.Font.GothamBold;TextSize=11;
		TextXAlignment=Enum.TextXAlignment.Left;ZIndex=22;Parent=bossCard})
	new("TextLabel",{Size=UDim2.new(1,-24,0,13);Position=UDim2.new(0,12,0,88);BackgroundTransparency=1;
		Text="?? Infinite Void triggers every 4 player moves!";TextColor3=C.RED;
		Font=Enum.Font.Gotham;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;ZIndex=22;Parent=bossCard})

	new("TextLabel",{Size=UDim2.new(1,0,0,26);Position=UDim2.new(0,0,0,142);BackgroundTransparency=1;
		Text="?  VS  ?";TextColor3=C.GOLD;Font=Enum.Font.GothamBlack;TextSize=14;ZIndex=21;Parent=rbo})

	local plCard2=new("Frame",{Size=UDim2.new(1,-24,0,68);Position=UDim2.new(0,12,0,172);
		BackgroundColor3=Color3.fromRGB(6,18,10);ZIndex=21;Parent=rbo})
	corner(plCard2,12); stroke(plCard2,C.GREEN,1)
	new("TextLabel",{Size=UDim2.new(1,-16,0,20);Position=UDim2.new(0,12,0,4);BackgroundTransparency=1;
		Text="YOU";TextColor3=C.GREEN;Font=Enum.Font.GothamBlack;TextSize=13;
		TextXAlignment=Enum.TextXAlignment.Left;ZIndex=22;Parent=plCard2})
	local rpbg2=new("Frame",{Size=UDim2.new(1,-24,0,18);Position=UDim2.new(0,12,0,28);
		BackgroundColor3=Color3.fromRGB(8,28,8);ZIndex=22;Parent=plCard2}); corner(rpbg2,5)
	RaidUI.plHpFill=new("Frame",{Size=UDim2.new(1,0,1,0);BackgroundColor3=C.GREEN;ZIndex=23;Parent=rpbg2}); corner(RaidUI.plHpFill,5)
	RaidUI.plHpLbl=new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="YOUR HP";
		TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=9;ZIndex=24;Parent=rpbg2})

	RaidUI.logLbl=new("TextLabel",{Size=UDim2.new(1,-24,0,38);Position=UDim2.new(0,12,0,248);BackgroundTransparency=1;
		Text="";TextColor3=C.WHITE;Font=Enum.Font.Gotham;TextSize=10;TextWrapped=true;
		TextXAlignment=Enum.TextXAlignment.Left;ZIndex=21;Parent=rbo})

	local rmf2=new("Frame",{Size=UDim2.new(1,-24,0,100);Position=UDim2.new(0,12,0,292);
		BackgroundTransparency=1;ZIndex=21;Parent=rbo})
	UI.raidMoveBtnFrame=rmf2
	gridL(rmf2,UDim2.new(0.48,0,0,44))
end

---------------------------------------------------------------------------
-- CLANS TAB
---------------------------------------------------------------------------
do
	local p=tabPanels["Clans"]
	local s=scrollList(p,nil,nil,10)
	local cc=fixCard(s,1,180); stroke(cc,C.ACCENT,2); pad(cc,14)
	new("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(20,6,42));ColorSequenceKeypoint.new(1,Color3.fromRGB(8,3,18))});Rotation=135;Parent=cc})
	new("TextLabel",{Size=UDim2.new(1,0,0,16);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;
		Text="YOUR CLAN";TextColor3=C.GREY;Font=Enum.Font.GothamBold;TextSize=11;TextXAlignment=Enum.TextXAlignment.Left;Parent=cc})
	UI.clanIcon=new("TextLabel",{Size=UDim2.new(0,44,0,44);Position=UDim2.new(0,0,0,20);BackgroundTransparency=1;Text="??";TextScaled=true;Parent=cc})
	UI.clanName=new("TextLabel",{Size=UDim2.new(1,-56,0,26);Position=UDim2.new(0,50,0,24);BackgroundTransparency=1;
		Text="No Clan";TextColor3=C.WHITE;Font=Enum.Font.GothamBlack;TextSize=18;TextXAlignment=Enum.TextXAlignment.Left;Parent=cc})
	UI.clanRarity=new("TextLabel",{Size=UDim2.new(1,-56,0,15);Position=UDim2.new(0,50,0,52);BackgroundTransparency=1;
		Text="Roll to discover your lineage";TextColor3=C.GREY;Font=Enum.Font.GothamMedium;TextSize=10;TextXAlignment=Enum.TextXAlignment.Left;Parent=cc})
	UI.clanBoost=new("TextLabel",{Size=UDim2.new(1,0,0,28);Position=UDim2.new(0,0,0,70);BackgroundTransparency=1;
		Text="";TextColor3=C.TEAL;Font=Enum.Font.GothamMedium;TextSize=10;TextXAlignment=Enum.TextXAlignment.Left;Parent=cc})
	UI.rollBtn=makeBtn(cc,"?? ROLL CLAN",UDim2.new(0,164,0,40),UDim2.new(0.5,-82,0,102),Color3.fromRGB(160,0,255)); UI.rollBtn.TextSize=12
	UI.rollBtn.MouseButton1Click:Connect(function() R.RollClan:FireServer() end)
	UI.rollsLbl=new("TextLabel",{Size=UDim2.new(1,0,0,14);Position=UDim2.new(0,0,0,146);BackgroundTransparency=1;
		Text="5 rolls remaining";TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=10;Parent=cc})

	secHdr(s,"??  ALL CLANS",10)
	for _,clan in ipairs(ClanConfig.Clans) do
		local card=fixCard(s,20,70); pad(card,10)
		local b=clan.Boost; local bp={}
		if b.AttackMult  then bp[#bp+1]="ATK\xd7"..b.AttackMult  end
		if b.HealthMult  then bp[#bp+1]="HP\xd7"..b.HealthMult   end
		if b.DefenseMult then bp[#bp+1]="DEF\xd7"..b.DefenseMult end
		if b.SpeedMult   then bp[#bp+1]="SPD\xd7"..b.SpeedMult   end
		if b.CritMult    then bp[#bp+1]="CRIT\xd7"..b.CritMult   end
		new("TextLabel",{Size=UDim2.new(0,34,0,34);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;Text=clan.Icon;TextScaled=true;Parent=card})
		new("TextLabel",{Size=UDim2.new(1,-102,0,18);Position=UDim2.new(0,38,0,0);BackgroundTransparency=1;
			Text=clan.Name;TextColor3=clan.Color;Font=Enum.Font.GothamBlack;TextSize=13;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		local rf=new("Frame",{Size=UDim2.new(0,62,0,16);Position=UDim2.new(1,-62,0,2);BackgroundColor3=clan.RarityColor;Parent=card}); corner(rf,999)
		new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text=clan.Rarity;TextColor3=Color3.fromRGB(10,5,20);Font=Enum.Font.GothamBold;TextSize=7;Parent=rf})
		new("TextLabel",{Size=UDim2.new(1,-38,0,13);Position=UDim2.new(0,38,0,20);BackgroundTransparency=1;
			Text=table.concat(bp,"  \xb7  ");TextColor3=C.TEAL;Font=Enum.Font.GothamMedium;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		new("TextLabel",{Size=UDim2.new(1,-38,0,12);Position=UDim2.new(0,38,0,34);BackgroundTransparency=1;
			Text=clan.Description;TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
		new("TextLabel",{Size=UDim2.new(0,68,0,12);Position=UDim2.new(1,-68,0,36);BackgroundTransparency=1;
			Text=math.floor(clan.Weight/100).."% chance";TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=8;TextXAlignment=Enum.TextXAlignment.Right;Parent=card})
	end
end

---------------------------------------------------------------------------
-- INVENTORY TAB
---------------------------------------------------------------------------
do
	local p=tabPanels["Inventory"]
	local rc=new("Frame",{Size=UDim2.new(1,-16,0,60);Position=UDim2.new(0,8,0,8);BackgroundColor3=C.BG_CARD;Parent=p})
	corner(rc,10); stroke(rc,C.ACCENT,1); pad(rc,10)
	new("TextLabel",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,0);BackgroundTransparency=1;Text="??  REROLLS";
		TextColor3=C.GOLD;Font=Enum.Font.GothamBold;TextSize=12;TextXAlignment=Enum.TextXAlignment.Left;Parent=rc})
	new("TextLabel",{Size=UDim2.new(1,0,0,13);Position=UDim2.new(0,0,0,20);BackgroundTransparency=1;
		Text="Clan rerolls in the Clans tab \xb7 Earn rolls via Raid Shop";TextColor3=C.GREY;
		Font=Enum.Font.Gotham;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=rc})

	local invTooltip=new("Frame",{Size=UDim2.new(0,210,0,0);AutomaticSize=Enum.AutomaticSize.Y;
		BackgroundColor3=C.BG_CARD2;BackgroundTransparency=0.04;Visible=false;ZIndex=90;Parent=sg})
	corner(invTooltip,8); stroke(invTooltip,C.ACCENT,1); pad(invTooltip,10)
	new("UIListLayout",{Padding=UDim.new(0,4);SortOrder=Enum.SortOrder.LayoutOrder;Parent=invTooltip})
	local ttName=new("TextLabel",{Size=UDim2.new(1,0,0,18);BackgroundTransparency=1;
		Font=Enum.Font.GothamBlack;TextSize=13;TextColor3=C.WHITE;
		TextXAlignment=Enum.TextXAlignment.Left;LayoutOrder=1;ZIndex=91;Parent=invTooltip})
	local ttRar=new("TextLabel",{Size=UDim2.new(1,0,0,13);BackgroundTransparency=1;
		Font=Enum.Font.GothamBold;TextSize=9;TextColor3=C.GREY;
		TextXAlignment=Enum.TextXAlignment.Left;LayoutOrder=2;ZIndex=91;Parent=invTooltip})
	local ttDesc=new("TextLabel",{Size=UDim2.new(1,0,0,0);AutomaticSize=Enum.AutomaticSize.Y;
		BackgroundTransparency=1;Font=Enum.Font.Gotham;TextSize=10;
		TextColor3=Color3.fromRGB(200,195,220);TextWrapped=true;
		TextXAlignment=Enum.TextXAlignment.Left;LayoutOrder=3;ZIndex=91;Parent=invTooltip})
	local ttBoost=new("TextLabel",{Size=UDim2.new(1,0,0,13);BackgroundTransparency=1;
		Font=Enum.Font.GothamBold;TextSize=9;TextColor3=C.TEAL;
		TextXAlignment=Enum.TextXAlignment.Left;LayoutOrder=4;ZIndex=91;Parent=invTooltip})
	local function showItemTooltip(card,iDef,rc2,count)
		ttName.Text=iDef.Name
		ttRar.Text=(ItemConfig.RarityNames[iDef.Rarity] or "Common").."  |  x"..count
		ttRar.TextColor3=rc2
		ttDesc.Text=iDef.Description or "A powerful item. Use it to activate its effect in combat."
		local boost=iDef.Boost; local bp={}
		if boost then
			if boost.AttackMult  then bp[#bp+1]="ATK \xd7"..boost.AttackMult  end
			if boost.HealthMult  then bp[#bp+1]="HP \xd7"..boost.HealthMult   end
			if boost.DefenseMult then bp[#bp+1]="DEF \xd7"..boost.DefenseMult end
			if boost.SpeedMult   then bp[#bp+1]="SPD \xd7"..boost.SpeedMult   end
			if boost.CritMult    then bp[#bp+1]="CRIT \xd7"..boost.CritMult   end
		end
		ttBoost.Text=#bp>0 and ("? "..table.concat(bp,"  ")) or ""
		ttBoost.Visible=#bp>0
		local ap=card.AbsolutePosition; local as=card.AbsoluteSize
		local tx=ap.X+as.X+8; local tipW=210
		if tx+tipW>sg.AbsoluteSize.X-10 then tx=ap.X-tipW-8 end
		invTooltip.Position=UDim2.new(0,tx,0,ap.Y)
		invTooltip.Visible=true
	end
	local function hideItemTooltip() invTooltip.Visible=false end
	local is=new("ScrollingFrame",{Size=UDim2.new(1,0,1,-76);Position=UDim2.new(0,0,0,76);BackgroundTransparency=1;
		ScrollBarThickness=4;ScrollBarImageColor3=C.ACCENT;CanvasSize=UDim2.new(0,0,0,0);AutomaticCanvasSize=Enum.AutomaticSize.Y;Parent=p})
	pad(is,8); gridL(is,UDim2.new(0,130,0,130)); UI.invScroll=is
end

---------------------------------------------------------------------------
-- STATS TAB
---------------------------------------------------------------------------
do
	local p=tabPanels["Stats"]
	local s=scrollList(p)
	secHdr(s,"??  Combat Stats",1)
	StatsUI.hp    = infoRow(s,"??  Max HP",   C.RED,    10)
	StatsUI.atk   = infoRow(s,"??  Attack",   C.ORANGE, 11)
	StatsUI.def   = infoRow(s,"???  Defense",  C.BLUE,   12)
	StatsUI.spd   = infoRow(s,"??  Speed",    C.TEAL,   13)
	StatsUI.crit  = infoRow(s,"?  Crit Mult",C.GOLD,   14)
	secHdr(s,"??  Progress",20)
	StatsUI.level  = infoRow(s,"? Level",       C.GOLD,   30)
	StatsUI.wins   = infoRow(s,"? Wins",         C.GREEN,  31)
	StatsUI.losses = infoRow(s,"? Losses",        C.RED,    32)
	StatsUI.streak = infoRow(s,"?? Best Streak",  C.ORANGE, 33)
	StatsUI.boss   = infoRow(s,"?? Boss Kills",   C.PINK,   34)
	secHdr(s,"??  Economy",40)
	StatsUI.lifetime = infoRow(s,"?? Lifetime ?",  C.GOLD,   50)
	StatsUI.raidhs   = infoRow(s,"?? Raid Record", C.ORANGE, 51)
	StatsUI.rtokens  = infoRow(s,"?? Raid Tokens", C.ORANGE, 52)
end

---------------------------------------------------------------------------
-- NOTIFICATION SYSTEM
---------------------------------------------------------------------------
local notifHolder=new("Frame",{Size=UDim2.new(0,290,0,0);AutomaticSize=Enum.AutomaticSize.Y;
	Position=UDim2.new(0.5,-145,0,TOP+8);BackgroundTransparency=1;ZIndex=40;Parent=sg})
listL(notifHolder,4)

local function showNotif(text,col)
	col=col or C.ACCENT_LT
	local card=new("Frame",{Size=UDim2.new(1,0,0,0);BackgroundColor3=C.BG_CARD;BackgroundTransparency=0.1;ZIndex=41;Parent=notifHolder})
	corner(card,8); stroke(card,col,1)
	new("Frame",{Size=UDim2.new(0,3,1,0);BackgroundColor3=col;BorderSizePixel=0;Parent=card})
	new("TextLabel",{Size=UDim2.new(1,-12,1,0);Position=UDim2.new(0,8,0,0);BackgroundTransparency=1;
		Text=text;TextColor3=C.WHITE;Font=Enum.Font.GothamBold;TextSize=11;TextWrapped=true;
		TextXAlignment=Enum.TextXAlignment.Left;ZIndex=42;Parent=card})
	tw(card,{Size=UDim2.new(1,0,0,36)},0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
	task.delay(3,function() tw(card,{Size=UDim2.new(1,0,0,0);BackgroundTransparency=1},0.3)
		task.delay(0.35,function() if card.Parent then card:Destroy() end end) end)
end
R.Notify.OnClientEvent:Connect(function(text,col) showNotif(text,col) end)

---------------------------------------------------------------------------
-- refreshUI
---------------------------------------------------------------------------
local function updateMoveSlots(data)
	for i=1,4 do
		eqSlots[i].Id=nil; eqSlots[i].L.Text="(empty)"; eqSlots[i].L.TextColor3=C.GREY
		eqSlots[i].R.Visible=false; stroke(eqSlots[i].F,C.BORDER,1)
	end
	for si,moveId in ipairs(data.EquippedMoves or {}) do
		local md=MoveConfig.GetById(moveId)
		if md and eqSlots[si] then
			eqSlots[si].Id=moveId
			eqSlots[si].L.Text=(ELEM_ICON[md.Element] or "").." "..md.Name
			eqSlots[si].L.TextColor3=ELEM_COL[md.Element] or C.WHITE
			eqSlots[si].R.Visible=true; stroke(eqSlots[si].F,ELEM_COL[md.Element] or C.ACCENT,1)
			local mid=moveId
			eqSlots[si].R.MouseButton1Click:Connect(function() R.UnequipMove:FireServer(mid) end)
		end
	end
	if UI.moveScroll then
		for _,c in ipairs(UI.moveScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		for _,moveId in ipairs(data.OwnedMoves or {}) do
			local md=MoveConfig.GetById(moveId); if not md then continue end
			local isEq=false
			for _,eid in ipairs(data.EquippedMoves or {}) do if eid==moveId then isEq=true; break end end
			local col=TIER_COL[md.Tier] or C.GREY; local ec=ELEM_COL[md.Element] or C.WHITE
			local card=new("Frame",{BackgroundColor3=C.BG_CARD;Parent=UI.moveScroll})
			corner(card,10); stroke(card,isEq and col or C.BORDER,isEq and 2 or 1); pad(card,8)
			local tf=new("Frame",{Size=UDim2.new(0,52,0,14);Position=UDim2.new(0,0,0,0);BackgroundColor3=col;Parent=card}); corner(tf,999)
			new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text=TIER_NAME[md.Tier] or "?";TextColor3=Color3.fromRGB(10,5,20);Font=Enum.Font.GothamBold;TextSize=7;Parent=tf})
			new("TextLabel",{Size=UDim2.new(1,0,0,18);Position=UDim2.new(0,0,0,16);BackgroundTransparency=1;
				Text=md.Name;TextColor3=ec;Font=Enum.Font.GothamBold;TextSize=11;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
			local effTxt=md.Effect and (" "..(EFF_ICON[md.Effect.Type] or "")) or ""
			new("TextLabel",{Size=UDim2.new(1,0,0,12);Position=UDim2.new(0,0,0,36);BackgroundTransparency=1;
				Text=(ELEM_ICON[md.Element] or "")..md.Element.."  ?? "..fmt(md.BaseDamage)..effTxt;
				TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=8;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
			new("TextLabel",{Size=UDim2.new(1,0,0,11);Position=UDim2.new(0,0,0,50);BackgroundTransparency=1;
				Text="Acc: "..md.Accuracy.."% \xb7 Crit: "..md.CritChance.."%";TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=8;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
			local eqBtn=makeBtn(card,isEq and "Unequip" or "Equip",UDim2.new(1,0,0,28),UDim2.new(0,0,0,64),isEq and C.RED_DIM or C.ACCENT)
			eqBtn.TextSize=9
			local mid=moveId
			eqBtn.MouseButton1Click:Connect(function()
				if isEq then R.UnequipMove:FireServer(mid) else R.EquipMove:FireServer(mid) end end)
		end
	end
end

local function refreshUI()
	local data=localData; if not data then return end
	TopUI.yen.Text     ="\xa5 "..fmt(data.Yen or 0)
	TopUI.ess.Text     ="? "..fmt(data.SoulEssence or 0)
	TopUI.frag.Text    ="?? "..fmt(data.SpiritFragments or 0)
	TopUI.token.Text   ="?? "..fmt(data.RaidTokens or 0).." RT"
	TopUI.clanRoll.Text="?? "..(data.ClanRolls or 0)
	local rank=ProgressionConfig.GetRankForYen(data.LifetimeYen or 0); UI.rankLbl.Text=rank.Name
	UI.workYenLbl.Text ="\xa5+"..fmt(PlayerDataModule.GetWorkYen(data)).." per click"
	UI.incomeLbl.Text  ="?? Income: ?"..fmt(PlayerDataModule.GetPassiveIncome(data)).."/s"

	for wId,wc in pairs(workerCards) do
		local owned=(data.WorkersOwned and data.WorkersOwned[wId]) or 0
		local cost=WorkerConfig.GetCost(wc.Def,owned)
		wc.HireBtn.Text="Hire \xa5"..fmt(cost)
		wc.IpsL.Text="\xa5"..fmt(wc.Def.IncomePerSec).."/s \xb7 "..owned.." owned"
		wc.HireBtn.BackgroundColor3=(data.Yen or 0)>=cost and C.ACCENT or C.GREY
	end
	for uId,uc in pairs(wuCards) do
		local def=WorkerConfig.GetUpgradeById(uId); if not def then continue end
		local lvl=(data.WorkUpgradeLevels and data.WorkUpgradeLevels[uId]) or 0
		local cy,ce=WorkerConfig.GetUpgradeCost(def,lvl)
		uc.L.Text="Lv "..lvl.." / "..def.MaxLevel.."  +\xa5"..def.BonusYen
		if lvl>=def.MaxLevel then uc.B.Text="MAX"; uc.B.BackgroundColor3=C.GOLD
		else uc.B.Text="\xa5"..fmt(cy)..(ce>0 and " +?"..ce or "")
			uc.B.BackgroundColor3=((data.Yen or 0)>=cy and (data.SoulEssence or 0)>=(ce or 0)) and C.ACCENT or C.GREY end
	end
	for uId,uc in pairs(suCards) do
		local def=ProgressionConfig.GetStatUpgradeById(uId); if not def then continue end
		local lvl=(data.StatLevels and data.StatLevels[uId]) or 0
		local cost=ProgressionConfig.GetStatUpgradeCost(def,lvl)
		uc.L.Text="Lv "..lvl.." / "..def.MaxLevel
		if lvl>=def.MaxLevel then uc.B.Text="MAX"; uc.B.BackgroundColor3=C.GOLD
		else uc.B.Text="\xa5"..fmt(cost); uc.B.BackgroundColor3=(data.Yen or 0)>=cost and (uc.Meta and uc.Meta.c or C.BLUE) or C.GREY end
	end

	updateMoveSlots(data)

	for chId,cb in pairs(stChapterBtns) do
		local done=data.StoryProgress and data.StoryProgress[chId]
		local unlocked=(chId==1) or (data.StoryProgress and data.StoryProgress[chId-1])
		if done then cb.SL.Text="? Complete"; cb.SL.TextColor3=C.GREEN; cb.SB.Text="?? Replay"; cb.SB.BackgroundColor3=C.GREY; stroke(cb.Card,C.GREEN,1)
		elseif unlocked then cb.SL.Text="? Available"; cb.SL.TextColor3=C.ACCENT_LT; cb.SB.Text="?? START"; cb.SB.BackgroundColor3=C.ACCENT; stroke(cb.Card,C.BORDER,1)
		else cb.SL.Text="?? Locked"; cb.SL.TextColor3=C.GREY; cb.SB.Text="??"; cb.SB.BackgroundColor3=C.GREY end
	end

	local clan=data.Clan and ClanConfig.GetById(data.Clan)
	if clan then
		UI.clanIcon.Text=clan.Icon; UI.clanName.Text=clan.Name; UI.clanName.TextColor3=clan.Color
		UI.clanRarity.Text=clan.Rarity; UI.clanRarity.TextColor3=clan.RarityColor
		local b=clan.Boost; local bp={}
		if b.AttackMult  then bp[#bp+1]="ATK\xd7"..b.AttackMult  end
		if b.HealthMult  then bp[#bp+1]="HP\xd7"..b.HealthMult   end
		if b.DefenseMult then bp[#bp+1]="DEF\xd7"..b.DefenseMult end
		if b.SpeedMult   then bp[#bp+1]="SPD\xd7"..b.SpeedMult   end
		if b.CritMult    then bp[#bp+1]="CRIT\xd7"..b.CritMult   end
		UI.clanBoost.Text=table.concat(bp,"  \xb7  ")
		UI.rollBtn.Text="?? REROLL ("..(data.ClanRolls or 0).." left)"
	else
		UI.clanIcon.Text="??"; UI.clanName.Text="No Clan"; UI.clanName.TextColor3=C.WHITE
		UI.clanRarity.Text="Roll to discover your lineage"; UI.clanRarity.TextColor3=C.GREY; UI.clanBoost.Text=""
		UI.rollBtn.Text="?? ROLL ("..(data.ClanRolls or 0).." remaining)"
	end
	UI.rollsLbl.Text=(data.ClanRolls or 0).." rolls remaining"
	UI.rollBtn.BackgroundColor3=(data.ClanRolls or 0)>0 and Color3.fromRGB(160,0,255) or C.GREY

	if UI.invScroll then
		for _,c in ipairs(UI.invScroll:GetChildren()) do
			if not c:IsA("UIGridLayout") and not c:IsA("UIPadding") and not c:IsA("UIListLayout") then c:Destroy() end
		end
		local hasAny=false
		for itemId,count in pairs(data.Inventory or {}) do
			if count and count>0 then
				hasAny=true; local iDef=ItemConfig.GetById(itemId); if not iDef then continue end
				local rc2=ItemConfig.RarityColors[iDef.Rarity] or C.WHITE
				local card=new("Frame",{BackgroundColor3=C.BG_CARD;ClipsDescendants=true;Parent=UI.invScroll})
				corner(card,10); stroke(card,rc2,2)
				new("Frame",{Size=UDim2.new(1,0,0,3);BackgroundColor3=rc2;BorderSizePixel=0;ZIndex=2;Parent=card})
				new("TextLabel",{Size=UDim2.new(1,0,0,50);Position=UDim2.new(0,0,0,5);
					BackgroundTransparency=1;Text=iDef.Icon or "??";TextScaled=true;ZIndex=2;Parent=card})
				new("TextLabel",{Size=UDim2.new(1,-8,0,15);Position=UDim2.new(0,4,0,57);
					BackgroundTransparency=1;Text=iDef.Name;TextColor3=rc2;Font=Enum.Font.GothamBold;
					TextSize=9;TextXAlignment=Enum.TextXAlignment.Center;
					TextTruncate=Enum.TextTruncate.AtEnd;ZIndex=2;Parent=card})
				local cb2=new("Frame",{Size=UDim2.new(0,28,0,15);Position=UDim2.new(1,-30,0,5);
					BackgroundColor3=rc2;ZIndex=3;Parent=card}); corner(cb2,999)
				new("TextLabel",{Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Text="\xd7"..count;
					TextColor3=Color3.fromRGB(10,5,20);Font=Enum.Font.GothamBold;TextSize=7;ZIndex=4;Parent=cb2})
				new("TextLabel",{Size=UDim2.new(1,0,0,16);Position=UDim2.new(0,0,0,28);BackgroundTransparency=1;
					Text=iDef.Name;TextColor3=rc2;Font=Enum.Font.GothamBold;TextSize=10;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
				new("TextLabel",{Size=UDim2.new(1,0,0,12);Position=UDim2.new(0,0,0,46);BackgroundTransparency=1;
					Text="x"..count.."  \xb7  "..ItemConfig.RarityNames[iDef.Rarity];TextColor3=C.GREY;Font=Enum.Font.Gotham;TextSize=9;TextXAlignment=Enum.TextXAlignment.Left;Parent=card})
				local isAct=data.ActiveBoosts and data.ActiveBoosts[itemId]
				local ub=makeBtn(card,isAct and "? Active" or "Use",UDim2.new(1,-10,0,26),UDim2.new(0,5,1,-31),isAct and C.TEAL or C.ACCENT); ub.TextSize=9; ub.ZIndex=3
				if not isAct then local iid=itemId; ub.MouseButton1Click:Connect(function() R.UseItem:FireServer(iid) end) end
				card.MouseEnter:Connect(function() showItemTooltip(card,iDef,rc2,count) end)
				card.MouseLeave:Connect(function() hideItemTooltip() end)
			end
		end
		if not hasAny then
			new("TextLabel",{Size=UDim2.new(1,-16,0,40);Position=UDim2.new(0,8,0,8);BackgroundTransparency=1;
				Text="No items yet. Win fights to earn drops!";TextColor3=C.GREY;Font=Enum.Font.GothamMedium;TextSize=12;Parent=UI.invScroll})
		end
	end

	local stats=PlayerDataModule.GetEffectiveStats(data)
	StatsUI.hp.Text      = fmt(stats.MaxHealth)
	StatsUI.atk.Text     = fmt(stats.Attack)
	StatsUI.def.Text     = fmt(stats.Defense)
	StatsUI.spd.Text     = fmt(stats.Speed)
	StatsUI.crit.Text    = ("%.1fx"):format(stats.CritDamage or 1.5)
	StatsUI.level.Text   = "Lv. "..(data.Level or 1)
	StatsUI.wins.Text    = fmt(data.Wins or 0)
	StatsUI.losses.Text  = fmt(data.Losses or 0)
	StatsUI.streak.Text  = fmt(data.BestStreak or 0)
	StatsUI.boss.Text    = fmt(data.BossKills or 0)
	StatsUI.lifetime.Text= "\xa5 "..fmt(data.LifetimeYen or 0)
	StatsUI.raidhs.Text  = fmt(data.RaidHighscore or 0).." dmg"
	StatsUI.rtokens.Text = fmt(data.RaidTokens or 0).." tokens"

	local lvl=data.Level or 1; local xp=data.XP or 0
	local needed=LevelConfig.XPToNextLevel(lvl)
	local ratio=needed==math.huge and 1 or math.clamp(xp/needed,0,1)
	tw(UI.xpFill,{Size=UDim2.new(ratio,0,1,0)},0.35)
	UI.xpLbl.Text=("%s / %s XP"):format(fmt(xp), needed==math.huge and "MAX" or fmt(needed))
	if UI.lvlNumLbl then UI.lvlNumLbl.Text=tostring(lvl) end
end

R.UpdateData.OnClientEvent:Connect(function(data) localData=data; refreshUI() end)

---------------------------------------------------------------------------
-- COMBAT EVENTS
---------------------------------------------------------------------------
local function updateCombatBars(eHp,eMax,pHp,pMax)
	local er=math.clamp(eHp/math.max(1,eMax),0,1); local pr=math.clamp(pHp/math.max(1,pMax),0,1)
	tw(CombatUI.enHpFill,{Size=UDim2.new(er,0,1,0)},0.3); tw(CombatUI.plHpFill,{Size=UDim2.new(pr,0,1,0)},0.3)
	CombatUI.enHpFill.BackgroundColor3=er<0.3 and C.RED or er<0.6 and C.ORANGE or C.RED
	CombatUI.plHpFill.BackgroundColor3=pr<0.3 and C.RED or pr<0.6 and C.ORANGE or C.GREEN
	CombatUI.enHpLbl.Text=fmt(eHp).." / "..fmt(eMax); CombatUI.plHpLbl.Text=fmt(pHp).." / "..fmt(pMax)
end

local function rebuildMoveBtns(equippedMoves)
	for _,c in ipairs(UI.moveBtnFrame:GetChildren()) do
		if not c:IsA("UIGridLayout") and not c:IsA("UIPadding") then c:Destroy() end
	end; cbMoveBtns={}; cbMoveCols={}
	for _,moveId in ipairs(equippedMoves or {}) do
		local md=MoveConfig.GetById(moveId); if not md then continue end
		local btnCol=ELEM_COL[md.Element] or C.ACCENT
		local btn=makeBtn(UI.moveBtnFrame,(ELEM_ICON[md.Element] or "").." "..md.Name,UDim2.new(0.48,0,0,44),nil,btnCol)
		btn.TextSize=10; btn.TextTruncate=Enum.TextTruncate.AtEnd
		cbMoveBtns[#cbMoveBtns+1]=btn; cbMoveCols[#cbMoveCols+1]=btnCol
		local mid=moveId
		btn.MouseButton1Click:Connect(function()
			if not playerTurnActive then return end; playerTurnActive=false
			for _,b2 in ipairs(cbMoveBtns) do b2.BackgroundColor3=C.GREY end
			R.CombatMove:FireServer(mid)
			if mid=="infinite_void" then task.spawn(playDomainExpansion)
			else playMoveVFX(mid, false, CombatUI.enPan) end
			task.delay(5,function()
				if inCombat and not playerTurnActive then
					playerTurnActive=true
					for i,b2 in ipairs(cbMoveBtns) do tw(b2,{BackgroundColor3=cbMoveCols[i] or C.ACCENT},0.2) end
				end
			end)
		end)
	end
end

R.CombatStarted.OnClientEvent:Connect(function(info)
	inCombat=true; combatInfo=info; UI.fightBtn.Visible=false; UI.arena.Visible=true; CombatUI.resOverlay.Visible=false
	CombatUI.enName.Text=info.EnemyName
	local _enName=(info.EnemyName or ""):upper()
	local _isSukunaFight=(_enName:find("SUKUNA") ~= nil)
	if _isSukunaFight and _sukunaImage~="" then
		CombatUI.enImg.Image=_sukunaImage
		CombatUI.enImg.Visible=true
		CombatUI.enIcon.Text=""
	else
		CombatUI.enImg.Image=""
		CombatUI.enImg.Visible=false
		CombatUI.enIcon.Text=info.EnemyIcon or "??"
	end
	CombatUI.enStat.Text="ATK: "..(info.EnemyATK and fmt(info.EnemyATK) or "?")
	CombatUI.logLbl.Text=""
	if localData then
		local stats=PlayerDataModule.GetEffectiveStats(localData)
		CombatUI.plAtk.Text="ATK: "..fmt(stats.Attack)
	end
	task.spawn(function()
		local ok,thumb=pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)
		end)
		if ok and thumb and CombatUI.plAvatar then CombatUI.plAvatar.Image=thumb end
	end)
	updateCombatBars(info.EnemyHP,info.EnemyMaxHP,info.PlayerHP,info.PlayerMaxHP)
	rebuildMoveBtns(info.EquippedMoves); playerTurnActive=true
	for i,b in ipairs(cbMoveBtns) do tw(b,{BackgroundColor3=cbMoveCols[i] or C.ACCENT},0.18) end
	switchTab("Combat")
end)

R.CombatTurn.OnClientEvent:Connect(function(result)
	if not result then return end
	updateCombatBars(result.EnemyHP,combatInfo and combatInfo.EnemyMaxHP or 1,result.PlayerHP,combatInfo and combatInfo.PlayerMaxHP or 1)
	local msg=""
	if result.Actor=="Player" then
		msg=result.Hit and ("You used "..result.MoveName.."!"..(result.Crit and " ? CRIT!" or "")..
			(result.Damage>0 and " Dealt "..fmt(result.Damage).." dmg." or "")..
			(result.HealAmount and result.HealAmount>0 and " Healed "..fmt(result.HealAmount).."." or ""))
			or ("You used "..result.MoveName.." \x97 MISSED!")
	else
		msg=result.Hit and ("Enemy "..result.MoveName.."! Took "..fmt(result.Damage).." dmg."..(result.Crit and " ? CRIT!" or "")) or "Enemy is stunned!"
	end
	CombatUI.logLbl.Text=msg
	if result.Hit and result.Damage>0 then
		if result.Actor=="Player" then
			-- Skip generic VFX for custom moves (already played from button click)
			if not (lastUsedMoveId and CUSTOM_VFX_MOVES[lastUsedMoveId]) then
				local elem = result.MoveElement or "Physical"
				playVFX(elem, result.Crit, CombatUI.enPan, "slash")
			end
		else
			playVFX(result.MoveElement or "Physical", result.Crit, CombatUI.plPan, "burst")
		end
	end
	if result.Actor=="Enemy" then playerTurnActive=true
		for i,b in ipairs(cbMoveBtns) do tw(b,{BackgroundColor3=cbMoveCols[i] or C.ACCENT},0.18) end end
end)

R.CombatEnd.OnClientEvent:Connect(function(data)
	inCombat=false; playerTurnActive=false
	local won=data.Winner=="Player"
	CombatUI.resLbl.Text=won and "?? VICTORY!" or "?? DEFEATED"; CombatUI.resLbl.TextColor3=won and C.GOLD or C.RED
	local rew=data.Rewards or {}; local lines={}
	if rew.Yen and rew.Yen>0 then lines[#lines+1]="\xa5 "..fmt(rew.Yen) end
	if rew.SoulEssence and rew.SoulEssence>0 then lines[#lines+1]="? "..fmt(rew.SoulEssence).." Essence" end
	if rew.SpiritFragments and rew.SpiritFragments>0 then lines[#lines+1]="?? "..fmt(rew.SpiritFragments).." Frags" end
	if rew.XP and rew.XP>0 then lines[#lines+1]="? "..fmt(rew.XP).." XP" end
	if rew.MoveDrop then local mv=MoveConfig.GetById(rew.MoveDrop); if mv then lines[#lines+1]="?? "..mv.Name.." UNLOCKED!" end end
	CombatUI.rewLbl.Text=table.concat(lines,"\n"); CombatUI.resOverlay.Visible=true
	if won then playVFX("Holy",true,CombatUI.enPan,"aura") end
end)

---------------------------------------------------------------------------
-- RAID EVENTS
---------------------------------------------------------------------------
R.RaidStarted.OnClientEvent:Connect(function(info)
	inRaid=true; raidBossMaxHp=info.EnemyMaxHP or 250000; raidPlayerMaxHp=info.PlayerMaxHP or 100
	UI.raidArena.Visible=false; UI.raidResultCard.Visible=false; UI.startRaidBtn.Visible=false
	RaidUI.enHpLbl.Text="Gojo Satoru \x97 HP: "..fmt(info.EnemyHP)
	RaidUI.plHpLbl.Text="Your HP: "..fmt(info.PlayerHP)
	RaidUI.dmgLbl.Text="Damage dealt: 0"
	RaidUI.logLbl.Text="GOJO: \"Oh? You actually came. Good. This was getting boring.\""
	tw(RaidUI.enHpFill,{Size=UDim2.new(1,0,1,0)},0.3); tw(RaidUI.plHpFill,{Size=UDim2.new(1,0,1,0)},0.3)
	for _,c in ipairs(UI.raidMoveBtnFrame:GetChildren()) do c:Destroy() end; rdMoveBtns={}
	for _,moveId in ipairs(info.EquippedMoves or {}) do
		local md=MoveConfig.GetById(moveId); if not md then continue end
		local btn=makeBtn(UI.raidMoveBtnFrame,(ELEM_ICON[md.Element] or "").." "..md.Name,UDim2.new(0.48,0,0,42),nil,ELEM_COL[md.Element] or C.WHITE); btn.TextSize=9
		btn.TextTruncate=Enum.TextTruncate.AtEnd
		local mid=moveId; btn.MouseButton1Click:Connect(function() if not inRaid then return end; R.RaidMove:FireServer(mid) end)
		rdMoveBtns[#rdMoveBtns+1]=btn
	end
	switchTab("Raids")
	if UI.raidScroll then UI.raidScroll.Visible=false end
	if UI.raidBattleOverlay then
		UI.raidBattleOverlay.BackgroundTransparency=1
		UI.raidBattleOverlay.Visible=true
		tw(UI.raidBattleOverlay,{BackgroundTransparency=0},0.4,Enum.EasingStyle.Quad)
	end
end)

R.RaidTurn.OnClientEvent:Connect(function(result)
	if not result then return end
	tw(RaidUI.enHpFill,{Size=UDim2.new(math.clamp((result.EnemyHP or 0)/raidBossMaxHp,0,1),0,1,0)},0.3)
	tw(RaidUI.plHpFill,{Size=UDim2.new(math.clamp((result.PlayerHP or 0)/raidPlayerMaxHp,0,1),0,1,0)},0.3)
	RaidUI.enHpLbl.Text="Gojo \x97 HP: "..fmt(result.EnemyHP or 0); RaidUI.plHpLbl.Text="Your HP: "..fmt(result.PlayerHP or 0)
	if result.IsRaidIV then
		RaidUI.logLbl.Text="? INFINITE VOID! Took "..fmt(result.Damage or 0).." dmg!"
		task.spawn(playDomainExpansion)
	elseif result.Actor=="Player" then
		RaidUI.logLbl.Text="You used "..result.MoveName.."! Dealt "..fmt(result.Damage or 0).." dmg."
	else
		RaidUI.logLbl.Text="Gojo attacked! You took "..fmt(result.Damage or 0).." dmg."
	end
end)

R.RaidUpdate.OnClientEvent:Connect(function(info)
	if not info then return end
	RaidUI.dmgLbl.Text="Damage dealt: "..fmt(info.DamageDealt or 0)
	tw(RaidUI.enHpFill,{Size=UDim2.new(math.clamp((info.BossHP or 0)/raidBossMaxHp,0,1),0,1,0)},0.2)
	RaidUI.enHpLbl.Text="Gojo \x97 HP: "..fmt(info.BossHP or 0)
end)

R.RaidEnd.OnClientEvent:Connect(function(result)
	inRaid=false
	RaidUI.resLbl.Text=result.Won and "?? RAID VICTORY!" or "?? RAID FAILED"
	RaidUI.resLbl.TextColor3=result.Won and C.GOLD or C.RED
	RaidUI.resSub.Text="Damage: "..fmt(result.DamageDealt or 0).."  \xb7  Tokens: +"..fmt(result.Tokens or 0)..(result.MoveDrop=="infinite_void" and "\n?? INFINITE VOID DROPPED!" or "")
	raidCooldownRemaining=300
	if UI.raidBattleOverlay then
		tw(UI.raidBattleOverlay,{BackgroundTransparency=1},0.35,Enum.EasingStyle.Quad)
		task.delay(0.38,function() UI.raidBattleOverlay.Visible=false end)
	end
	task.delay(0.15,function()
		if UI.raidScroll then UI.raidScroll.Visible=true end
		UI.raidArena.Visible=false; UI.raidResultCard.Visible=true; UI.startRaidBtn.Visible=true
	end)
end)

---------------------------------------------------------------------------
-- COOLDOWN TICKER
---------------------------------------------------------------------------
RunService.Heartbeat:Connect(function(dt)
	if raidCooldownRemaining>0 then
		raidCooldownRemaining=math.max(0,raidCooldownRemaining-dt)
		tw(RaidUI.coolFill,{Size=UDim2.new(math.clamp(1-(raidCooldownRemaining/300),0,1),0,1,0)},0.1)
		if raidCooldownRemaining<=0 then RaidUI.coolLbl.Text="Ready!"; RaidUI.coolFill.BackgroundColor3=C.GREEN
		else RaidUI.coolLbl.Text=("Cooldown: %d:%02d"):format(math.floor(raidCooldownRemaining/60),math.floor(raidCooldownRemaining%60))
			RaidUI.coolFill.BackgroundColor3=Color3.fromRGB(100,200,255) end
	end
	if localData then
		for wId,wc in pairs(workerCards) do
			local owned=(localData.WorkersOwned and localData.WorkersOwned[wId]) or 0
			if owned>0 then
				workerTimers[wId]=(workerTimers[wId] or 0)+dt
				if workerTimers[wId]>=WORKER_CYCLE then
					workerTimers[wId]=workerTimers[wId]%WORKER_CYCLE
				end
				local pct=workerTimers[wId]/WORKER_CYCLE
				wc.PgF.Size=UDim2.new(pct,0,1,0)
				wc.PgF.BackgroundColor3=pct>0.8 and C.GREEN or pct>0.4 and C.TEAL or Color3.fromRGB(65,160,255)
			else
				wc.PgF.Size=UDim2.new(0,0,1,0)
			end
		end
	end
end)

---------------------------------------------------------------------------
-- MISC EVENTS
---------------------------------------------------------------------------
R.LevelUp.OnClientEvent:Connect(function(lvl) showNotif("? LEVEL UP! Now Level "..lvl,C.GOLD) end)
R.ItemDrop.OnClientEvent:Connect(function(itemId)
	local iDef=ItemConfig.GetById(itemId); if not iDef then return end
	showNotif("?? "..ItemConfig.RarityNames[iDef.Rarity].." Drop: "..iDef.Name,ItemConfig.RarityColors[iDef.Rarity] or C.WHITE) end)
R.StoryChapterComplete.OnClientEvent:Connect(function(chId)
	local ch=StoryConfig.GetChapter(chId); if ch then showNotif("? Chapter "..chId.." Complete! "..ch.Title,C.GOLD) end end)

---------------------------------------------------------------------------
-- INIT
---------------------------------------------------------------------------
task.spawn(function()
	task.wait(0.5)
	local data=R.GetData:InvokeServer()
	if data then localData=data; refreshUI() end
	local rem=R.GetRaidCooldown:InvokeServer()
	if rem and rem>0 then raidCooldownRemaining=rem end
end)

print("[ClientController] Soul Surge v4 \x97 UI loaded OK.")
