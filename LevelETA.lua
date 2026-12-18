-- LevelETA: viser hvornaar du rammer dit naeste tiende level og level 60,
-- og hvilket level du er paa ved sengetid. Virker fra level 1 til 60.
local ADDON = "LevelETA"
local NAME = "LevelETA"
local MAXLVL = 60
local PATH = "Interface\\AddOns\\LevelETA\\"
local TEX = PATH .. "Textures\\"
-- the small round dots: drawn where they fall, not pulled onto whole pixels (that made 5 px dots oval)
local function noSnap(t)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
end
local LOGO = TEX .. "Logo"
local F_SEMI = PATH .. "Fonts\\Inter-SemiBold.ttf"
local F_BOLD = PATH .. "Fonts\\Inter-Bold.ttf"

-- XP til naeste level i WoW Forever (samme kurve som Classic). Level 1 til 59.
local XPT = {400,900,1400,2100,2800,3600,4500,5400,6500,7600,8800,10100,11400,12900,14400,
  16000,17700,19400,21300,23200,25200,27300,29400,31700,34000,36400,38900,41400,44300,47400,
  50800,54500,58600,62800,67100,71600,76100,80800,85700,90700,95800,101000,106300,111800,117500,
  123200,129100,135100,141200,147500,153900,160400,167100,173900,180800,187900,195000,202300,209800}

local WINDOW = 7200  -- dit tempo lige nu maales over de sidste 2 timers spilletid
local GROWTH = 0.75  -- hvor meget XP pr. time vokser med level (backtestet paa rigtige data)
local DB

-- ---------- sprog ----------
local LOC = {
  en = {
    level = "Level", today = "Today at %s", tomorrow = "Tomorrow at %s",
    daysFull = {"Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"},
    months = {"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"},
    todayW = "Today", tomorrowW = "Tomorrow", at = "%s %02d:%02d",
    done = "Level 60. Well done!", settings = "Settings",
    rhythm = "Play time", useRhythm = "Use my play times", bed = "Play until", wake = "Play from",
    breakAt = "Break starts", breakLen = "Break length", none = "none", min = "min",
    display = "Display", showWin = "Show window", lock = "Lock window", size = "Size",
    questSec = "Quests and rested", qBuf = "Quest buffer", inn = "Rested XP while logged out",
    reset = "Reset pace", close = "Done", language = "Language: English",
    tipLeft = "Left click: show or hide", tipRight = "Right click: settings", nextLvl = "Next level",
    standalone = "Works on its own. Uses ForeverXP Bar data too, when it is installed.",
    fxbFound = "ForeverXP Bar: found, its level history is used", fxbMissing = "ForeverXP Bar: not installed, using LevelETA's own data",
    goldFound = "GoldETA: found, your gold history is shared with it", goldMissing = "GoldETA: not installed, gold is only saved in the background",
    showGold = "Show GoldETA in this window", goldHead = "GoldETA",
    showTimes = "Show level times", timesHead = "Level times", now = "now", noTimes = "No level times yet",
    avg = "Average per level", hm = "%dh %02dm", timesCount = "Levels in the list",
    foodTip = "Food buff, +5% XP from kills", bagTip = "Sleeping bag, +%d%% XP", nextStack = "+%d%% in %ds",
    sleepBag = "Sleeping bag", campfire = "Campfire", campIn = "Camp buffs in %ds", campReady = "Camp buffs ready",
    fullRested = "Fully rested  +3%", showRest = "Bag and campfire bar",
    barHead = "XP bar", showBar = "Show XP bar", hideBlizz = "Hide Blizzard's XP bar", barSize = "Bar size",
    xph = "XP per hour", nextLevel = "Next level", questsReady = "Quests ready", rested = "Rested",
    xpLeft = "XP left", killsTo = "Kills to level", questsTo = "Quests to level", session = "This session",
    sessTime = "Time", sessXP = "XP", sessKills = "Kills", sessQuests = "Quests", sessLevels = "Levels",
    buffsHead = "XP buffs",
    showAct = "Show activity bar", actHead = "Activity", actLast = "Active, last 10 min", thisLevel = "This level",
    thisSession = "This session", catActive = "Fighting and questing", catTravel = "Travelling", catFlight = "Flying",
    catTown = "In town", catIdle = "AFK", catDead = "Dead", deaths = "Deaths", activeShare = "Active",
    goalHead = "Goal", useGoal = "Use goal", goalLevel = "Level", goalDay = "Day", goalTime = "Time",
    needAct = "You need to be active", atPace = "At your pace now", ahead = "Ahead by", behind = "Behind by",
    impossible = "Not reachable at your pace", goalDone = "Goal reached!", clickGoal = "Click: set goal",
    goalBtn = "Goal", dh = "%dd %dh",
    tabWindow = "Window", tabBar = "XP bar", tabTime = "Play time", winSec = "Window", rowsSec = "Show in the window",
    showToday = "Level when I stop today", showNext = "Next tenth level", show60 = "Level 60", showBuffsWin = "XP buffs", showRace = "Race against your main",
    vsFmt = "vs %s", vsFrom = "vs %s, %d+", ahead = "%s ahead", behind = "%s behind", faster = "%s faster", slower = "%s slower", even = "Neck and neck",
    showMinimap = "Minimap button", onBar = "On the bar", showStats = "Numbers under the bar",
    showBuffsBar = "XP buffs on the bar", setGoal = "Set goal",
    xphShort = "XP/h", spent = "This level", left = "Next", questsShort = "Quests",
    repHr = "Rep/h", repSess = "Session", repHead = "Reputation", repNone = "Watch a faction to see it here",
    repHint = "Open your reputation window and tick Show as Experience Bar on a faction.",
    repLeft = "Rep to next standing", repAt = "%s", repBar = "Reputation bar at level 60", goldBar = "Gold per hour (GoldETA)", goalBar = "Gold left to goal (GoldETA)", barAnim = "Animations", petBar = "Pet loyalty and XP (hunter)", petLoyalty = "Loyalty %d", petXP = "Pet XP", petLevel = "Pet level %d", petToNext = "%s XP to level %d",
    recap60 = "Level 60", showRecap = "Level 60 recap", maxHead = "At level 60", played60 = "Played to 60", slowest = "Slowest level", dh = "%dd %dh", reached = "Reached",
    buffWarn = "Warn when XP buffs run out", leftFmt = "%s left",
    warnSec = "Buff warnings", foodWarn = "Food buff, warn before", bagWarn = "Sleeping bag, warn before", secShort = "sec",
    foodSoon = "Food buff is running out", foodGone = "Food buff ran out", foodAgain = "Eat again to keep +5% XP from kills",
    bagSoon = "Sleeping bag buff is running out", bagGone = "Sleeping bag buff ran out", bagAgain = "Use the sleeping bag again for up to +3% XP",
  },
  da = {
    level = "Level", today = "I dag kl. %s", tomorrow = "I morgen kl. %s",
    daysFull = {"Søndag","Mandag","Tirsdag","Onsdag","Torsdag","Fredag","Lørdag"},
    months = {"jan","feb","mar","apr","maj","jun","jul","aug","sep","okt","nov","dec"},
    todayW = "I dag", tomorrowW = "I morgen", at = "%s kl. %02d:%02d",
    done = "Level 60. Godt gået!", settings = "Indstillinger",
    rhythm = "Spilletid", useRhythm = "Brug mine spilletider", bed = "Spiller til", wake = "Spiller fra",
    breakAt = "Pause starter", breakLen = "Pausens længde", none = "ingen", min = "min",
    display = "Visning", showWin = "Vis vinduet", lock = "Lås vinduet", size = "Størrelse",
    questSec = "Quests og rested", qBuf = "Quest-buffer", inn = "Rested XP når jeg er logget ud",
    reset = "Nulstil tempo", close = "Færdig", language = "Sprog: Dansk",
    tipLeft = "Venstreklik: vis eller skjul", tipRight = "Højreklik: indstillinger", nextLvl = "Næste level",
    standalone = "Virker helt alene. Bruger også data fra ForeverXP Bar, hvis den er installeret.",
    fxbFound = "ForeverXP Bar: fundet, dens levelhistorik bruges", fxbMissing = "ForeverXP Bar: ikke installeret, bruger LevelETA's egne data",
    goldFound = "GoldETA: fundet, din guld-historik deles med den", goldMissing = "GoldETA: ikke installeret, guld gemmes kun i baggrunden",
    showGold = "Vis GoldETA i vinduet", goldHead = "GoldETA",
    showTimes = "Vis level-tider", timesHead = "Level-tider", now = "nu", noTimes = "Ingen level-tider endnu",
    avg = "Snit pr. level", hm = "%dt %02dm", timesCount = "Levels på listen",
    foodTip = "Food buff, +5% XP fra kills", bagTip = "Sovepose, +%d%% XP", nextStack = "+%d%% om %ds",
    sleepBag = "Sovepose", campfire = "Lejrbål", campIn = "Lejr-buffs om %ds", campReady = "Lejr-buffs klar",
    fullRested = "Fuldt udhvilet  +3%", showRest = "Sovepose og lejrbål",
    barHead = "XP-bar", showBar = "Vis XP-bar", hideBlizz = "Skjul Blizzards XP-bar", barSize = "Barens størrelse",
    xph = "XP pr. time", nextLevel = "Næste level", questsReady = "Quests klar", rested = "Rested",
    xpLeft = "XP tilbage", killsTo = "Kills til level", questsTo = "Quests til level", session = "Denne session",
    sessTime = "Tid", sessXP = "XP", sessKills = "Kills", sessQuests = "Quests", sessLevels = "Levels",
    buffsHead = "XP-buffs",
    showAct = "Vis aktivitets-bjælke", actHead = "Aktivitet", actLast = "Aktiv, sidste 10 min", thisLevel = "Dette level",
    thisSession = "Denne session", catActive = "Kamp og quests", catTravel = "Rejser", catFlight = "Flyver",
    catTown = "I byen", catIdle = "AFK", catDead = "Død", deaths = "Dødsfald", activeShare = "Aktiv",
    goalHead = "Mål", useGoal = "Brug mål", goalLevel = "Level", goalDay = "Dag", goalTime = "Klokken",
    needAct = "Du skal være aktiv", atPace = "Med dit tempo nu", ahead = "Foran med", behind = "Bagud med",
    impossible = "Kan ikke nås med dit tempo", goalDone = "Mål nået!", clickGoal = "Klik: sæt mål",
    goalBtn = "Mål", dh = "%dd %dt",
    tabWindow = "Vindue", tabBar = "XP-bar", tabTime = "Spilletid", winSec = "Vinduet", rowsSec = "Vis i vinduet",
    showToday = "Level når jeg stopper i dag", showNext = "Næste tiende level", show60 = "Level 60", showBuffsWin = "XP-buffs", showRace = "Kapløb mod din main",
    vsFmt = "mod %s", vsFrom = "mod %s, %d+", ahead = "%s foran", behind = "%s bagud", faster = "%s hurtigere", slower = "%s langsommere", even = "Helt lige",
    showMinimap = "Minimap-knap", onBar = "På baren", showStats = "Tal under baren",
    showBuffsBar = "XP-buffs på baren", setGoal = "Sæt mål",
    xphShort = "XP/t", spent = "Brugt", left = "Tilbage", questsShort = "Quests",
    repHr = "Rep/t", repSess = "Session", repHead = "Omdømme", repNone = "Følg en faction for at se den her",
    repHint = "Åbn dit omdømme-vindue og sæt flueben i Show as Experience Bar ved en faction.",
    repLeft = "Rep til næste niveau", repAt = "%s", repBar = "Omdømme-bar på level 60", goldBar = "Guld i timen (GoldETA)", goalBar = "Guld til målet (GoldETA)", barAnim = "Animationer", petBar = "Pet loyalitet og XP (hunter)", petLoyalty = "Loyalitet %d", petXP = "Pet XP", petLevel = "Pet level %d", petToNext = "%s XP til level %d",
    recap60 = "Level 60", showRecap = "Level 60 recap", maxHead = "På level 60", played60 = "Spilletid til 60", slowest = "Langsomste level", dh = "%dd %dt", reached = "Nået",
    buffWarn = "Advar når XP-buffs løber ud", leftFmt = "%s tilbage",
    warnSec = "Buff-advarsler", foodWarn = "Food buff, advar før", bagWarn = "Sovepose, advar før", secShort = "sek",
    foodSoon = "Food buff løber snart ud", foodGone = "Food buff er løbet ud", foodAgain = "Spis igen for at beholde +5% XP fra kills",
    bagSoon = "Sovepose-buff løber snart ud", bagGone = "Sovepose-buff er løbet ud", bagAgain = "Brug soveposen igen for op til +3% XP",
  },
}
local function T(k) return (LOC[(DB and DB.lang) or "en"] or LOC.en)[k] end
local labels = {}  -- tekster der skal skifte sprog
local function label(f, key) labels[#labels + 1] = {f, key}; f:SetText(T(key)) end
local function updateLabels() for _, x in ipairs(labels) do x[1]:SetText(T(x[2])) end end

local defaults = {
  play = 0, samples = {}, times = {}, ptimes = {}, fxbTimes = {},
  schedule = true, sleepStart = 23 * 60, sleepEnd = 7 * 60, breakStart = 12 * 60, breakLen = 0,
  questBuffer = 25, inn = true, scale = 1, lang = "en", locked = false, hidden = false, mmAngle = 200,
  showTimes = false, timesCount = 10,
  showBar = true, hideBlizz = true, barScale = 1, questRewards = {},

  showToday = true, showNext = true, show60 = true, showBuffsWin = true, showMinimap = true,
  showStats = true, showBuffsBar = true, showRest = true, tab = 1, buffWarn = true, foodWarn = 20, bagWarn = 5,
}

-- ---------- tid og datoer ----------
local function hhmm(m) return string.format("%02d:%02d", math.floor(m / 60) % 24, m % 60) end

local function midnight(t)
  local d = date("*t", math.floor(t)); d.hour, d.min, d.sec = 0, 0, 0
  return time(d)
end

-- naturlig dato: "I morgen kl. 07:04", "Mandag kl. 18:30", "21. nov kl. 16:15"
local function nice(t, roundMin)
  if roundMin then
    local step = roundMin * 60
    t = math.floor((t + step / 2) / step) * step
  end
  t = math.floor(t)
  local d = date("*t", t)
  local diff = math.floor((midnight(t) - midnight(time())) / 86400 + 0.5)
  local day
  if diff == 0 then day = T("todayW")
  elseif diff == 1 then day = T("tomorrowW")
  elseif diff > 1 and diff < 7 then day = T("daysFull")[d.wday]
  elseif DB.lang == "da" then day = string.format("%d. %s", d.day, T("months")[d.month])  -- ogsaa datoer i fortiden (fx dit level 60 ding)
  else day = string.format("%s %d", T("months")[d.month], d.day) end
  return string.format(T("at"), day, d.hour, d.min)
end

-- ---------- XP ----------
local function mobxp(l) return (45 + 5 * l) ^ GROWTH end

local function scale(level)  -- hvis spillet skulle afvige fra tabellen
  local tbl, mx = XPT[level], UnitXPMax("player")
  if tbl and mx and mx > 0 then return mx / tbl end
  return 1
end

-- spilletid (sek) til et level. head = XP du allerede har i haanden (quests og rested)
local function timeTo(target, r, head)
  local lvl = UnitLevel("player")
  if lvl >= target then return 0 end
  local s, k0, h, t = scale(lvl), mobxp(lvl), head or 0, 0
  for l = lvl, target - 1 do
    local need = (l == lvl) and (UnitXPMax("player") - UnitXP("player")) or (XPT[l] or 0) * s
    local take = math.min(h, need)
    need, h = need - take, h - take
    t = t + need / (r * mobxp(l) / k0)
  end
  return t
end

-- hvilket level (med decimaler) du er paa efter sec sekunders spil
local function levelAfter(sec, r, head)
  local lvl = UnitLevel("player")
  local s, k0, h = scale(lvl), mobxp(lvl), head or 0
  for l = lvl, MAXLVL - 1 do
    local size = (l == lvl) and UnitXPMax("player") or (XPT[l] or 0) * s
    local base = (l == lvl) and UnitXP("player") or 0
    local take = math.min(h, size - base)
    base, h = base + take, h - take
    local rl = r * mobxp(l) / k0
    local tl = (size - base) / rl
    if sec < tl then return l + (base + sec * rl) / size end
    sec = sec - tl
  end
  return MAXLVL
end

-- XP fra faerdige quests, der endnu ikke er afleveret
local questCache, questDirty = 0, true
local function questXP()
  if not questDirty then return questCache end
  questDirty = false
  local ok, total = pcall(function()
    local sum = 0
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
      for i = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and info.questID and C_QuestLog.IsComplete and C_QuestLog.IsComplete(info.questID) then
          sum = sum + ((GetQuestLogRewardXP and GetQuestLogRewardXP(info.questID)) or 0)
        end
      end
    end
    return sum
  end)
  questCache = ok and total or 0
  return questCache
end

local function restedXP() return (GetXPExhaustion and GetXPExhaustion()) or 0 end

-- ---------- XP-buffs ----------
-- Food (Well Fed): +5 % XP fra kills (ikke quests) saa laenge buffen varer, normalt 15 min.
--   Forsvinder naar man doer.
-- Cozy Sleeping Bag (Well-Rested): +1 % al XP pr. stak, op til 3 stakke. Overlever doed.
-- Camp Tent ved et campfire fylder rested XP op til 5 % af et level. Det er almindelig
--   rested XP, saa det er allerede med via GetXPExhaustion.
-- Tiden der er tilbage laeses fra selve buffen, saa talenter der forlaenger den regnes med.
local FOOD_BONUS = 0.05
local BAG_ID = 429959
local buffs, buffsDirty = {}, true
local lastQuestAt = -100

local function clock() return (GetTime and GetTime()) or 0 end
local function num(v)  -- i kamp kan spillet skjule vaerdier
  if type(v) ~= "number" then return nil end
  if issecretvalue then
    local ok, secret = pcall(issecretvalue, v)
    if not ok or secret then return nil end
  end
  return v
end

local function scanBuffs()
  if InCombatLockdown and InCombatLockdown() then return end  -- buffs kan kun laeses uden for kamp
  local fed, bag, stacks, fedIcon, bagIcon
  local campNear, campEnd, campDur, campIcon, campBen
  local ok = pcall(function()
    for i = 1, 80 do
      local name, id, exp, count, icon, dur
      if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
        if not a then break end
        name, id, exp, count, icon = a.name, a.spellId, a.expirationTime, a.applications, a.icon
        dur = num(a.duration)
      elseif UnitBuff then
        local n, ic, c, _, du, e, _, _, _, sid = UnitBuff("player", i)
        if not n then break end
        name, id, exp, count, icon, dur = n, sid, e, c, ic, num(du)
      else
        break
      end
      exp = num(exp)
      if exp and exp > 0 then
        local n = type(name) == "string" and name:lower() or ""
        if n:find("well fed", 1, true) then
          if not fed or exp > fed then fed, fedIcon = exp, icon end
        elseif num(id) == BAG_ID or n:find("well-rested", 1, true) or n:find("well rested", 1, true) then
          bag, stacks, bagIcon = exp, num(count), icon
        elseif n:find("camp benefits", 1, true) then
          campBen, buffs.campBenIcon = exp, icon
        else
          if n:find("campfire", 1, true) then campNear = true end
          if dur and dur >= 50 and dur <= 70 then campEnd, campDur, campIcon = exp, dur, icon end  -- et-minuts nedtaellingen ved baalet
        end
      end
    end
  end)
  if not ok then return end
  -- sovepose: en stak pr. hele minut man ligger i den (op til 3). Naar en ny stak kommer, er naeste et minut efter.
  local newStacks = bag and math.max(1, math.min(3, (stacks and stacks > 0) and stacks or 1)) or 0
  if newStacks > (buffs.bagStacks or 0) and IsResting and IsResting() then
    buffs.sleepAt = clock()
    if newStacks >= 3 then buffs.bagFullAt = clock() end
  end
  -- lejrbaal: nedtaellingen kendes kun mens du er ved baalet
  if campNear and campEnd then buffs.campEnd, buffs.campDur, buffs.campIcon = campEnd, campDur, campIcon
  else buffs.campEnd = nil end
  if campBen and not buffs.campBen then buffs.campDoneAt = clock() end
  buffs.campBen = campBen
  buffs.fedUntil, buffs.bagUntil = fed, bag
  buffs.fedIcon, buffs.bagIcon = fedIcon, bagIcon
  if fedIcon then buffs.lastFedIcon = fedIcon end
  if bagIcon then buffs.lastBagIcon = bagIcon end
  if campIcon then buffs.lastCampIcon = campIcon end
  buffs.bagStacks = bag and math.max(1, math.min(3, (stacks and stacks > 0) and stacks or 1)) or nil
  buffsDirty = false
end

local function fedLeft() local t = buffs.fedUntil and (buffs.fedUntil - clock()) or 0; return t > 0 and t or 0 end
local function bagLeft() local t = buffs.bagUntil and (buffs.bagUntil - clock()) or 0; return t > 0 and t or 0 end

-- hvor stor en del af din XP kommer fra kills (resten er quests). Maales paa de sidste timer.
local function killShare()
  local k, t = 0, 0
  for _, x in ipairs(DB.samples) do
    local c = x.xp - (x.b or 0) - (x.e or 0)
    t = t + c
    if not x.q then k = k + c end
  end
  if t < 5000 then return 0.6 end  -- for lidt data endnu: antag 60 % fra kills
  return math.max(0, math.min(1, k / t))
end

-- ekstra XP du faar fra dine buffs i den tid, de har tilbage
local function buffXP(r)
  if not r or r <= 0 then return 0 end
  local x = fedLeft() * r * killShare() * FOOD_BONUS
  x = x + bagLeft() * r * (buffs.bagStacks or 0) / 100
  return x
end

local function headStart(r) return questXP() * (100 - DB.questBuffer) / 100 + restedXP() + buffXP(r) end

-- ---------- historik ----------
local INFO = {}

local function fxbRecord()  -- ForeverXP Bar gemmer spilletid ved hvert level
  local db = _G.ForeverXPBarDB
  if type(db) ~= "table" or type(db.records) ~= "table" or type(db.records.chars) ~= "table" then return nil end
  local key = (UnitName("player") or "") .. "-" .. ((GetRealmName and GetRealmName()) or "")
  local rec = db.records.chars[key]
  if type(rec) ~= "table" or type(rec.times) ~= "table" then return nil end
  return rec
end

local function durations(times)  -- {L = sekunder paa level L}, {L = true naar tiden er fordelt ud fra XP}
  local d, approx = {}, {}
  if type(times) ~= "table" then return d, approx end
  for L = 1, MAXLVL - 1 do
    local a, b = times[L], times[L + 1]
    if type(a) == "number" and type(b) == "number" and b > a then d[L] = b - a end
  end
  -- mangler starten paa et level (fx et ding der ikke blev set), kendes tiden for to levels tilsammen:
  -- den deles efter hvor meget XP hvert level kraever, saa intet level springes over
  for L = 1, MAXLVL - 2 do
    local a = times[L]
    if type(a) == "number" and not d[L] and times[L + 1] == nil then
      for k = L + 2, math.min(L + 4, MAXLVL) do
        local b = times[k]
        if type(b) == "number" then
          if b > a then
            local tot = 0
            for j = L, k - 1 do tot = tot + (XPT[j] or 0) end
            if tot > 0 then
              for j = L, k - 1 do d[j], approx[j] = (b - a) * (XPT[j] or 0) / tot, true end
            end
          end
          break
        end
      end
    end
  end
  return d, approx
end

-- Tre kilder pr. level, i prioriteret raekkefoelge:
--  1. /played (ptimes): spillets egen tid, helt praecis
--  2. ForeverXP Bar (kopieres ind i fxbTimes, saa den bliver, selv hvis addonen fjernes)
--  3. vores egen maaling ved hvert ding (times)
-- Er to kilder enige (under 25 % forskel), bruges gennemsnittet, ellers den hoejeste prioritet.
local function mergedHistory(rec)
  if rec then
    for L = 1, MAXLVL do
      if type(rec.times[L]) == "number" then DB.fxbTimes[L] = rec.times[L] end
    end
  end
  if INFO.mh then return INFO.mh end  -- samme refresh: genbrug
  local src, ap = {}, {}
  src[1], ap[1] = durations(DB.ptimes)
  src[2], ap[2] = durations(DB.fxbTimes)
  src[3], ap[3] = durations(DB.times)
  local used = {false, false, false}
  local h = {}
  for L = 1, MAXLVL - 1 do
    local best, bi, rough
    for pass = 1, 2 do  -- foerst maalte tider; kun hvis ingen findes, en fordelt tid
      for i = 1, 3 do
        local v = src[i][L]
        if v and ((pass == 1) ~= (ap[i][L] == true)) then
          if not best then best, bi = v, i
          elseif math.abs(best - v) / math.max(best, v) < 0.25 then best = (best + v) / 2; used[i] = true end
        end
      end
      if best then rough = pass == 2; break end
    end
    if best then h[#h + 1] = {L = L, d = best, approx = rough or nil}; used[bi] = true end
  end
  local names = {}
  if used[1] or used[3] then names[#names + 1] = NAME end
  if used[2] then names[#names + 1] = "ForeverXP Bar" end
  INFO.source = #names > 0 and table.concat(names, " + ") or nil
  if INFO.mhOn then INFO.mh = h end
  return h
end

-- Effektivitet = XP pr. sekund delt med hvad levelet giver. Naesten konstant for en spiller.
-- De sidste 12 levels bruges, nye vejer mest (halveringstid 6 levels), og afvigere smides ud.
local function histEfficiency(hist, lvl, s)
  local es = {}
  for i = math.max(1, #hist - 11), #hist do
    local x = hist[i]
    if x.d >= 300 and XPT[x.L] then es[#es + 1] = {L = x.L, e = XPT[x.L] * s / (x.d * mobxp(x.L))} end
  end
  if #es == 0 then return nil end
  local sorted = {}
  for i, x in ipairs(es) do sorted[i] = x.e end
  table.sort(sorted)
  local med = sorted[math.ceil(#sorted / 2)]
  local sw, se = 0, 0
  for _, x in ipairs(es) do
    if x.e > med / 2.5 and x.e < med * 2.5 then
      local w = 0.5 ^ ((lvl - 1 - x.L) / 3)  -- nyere levels vejer mest (halvt saa meget pr. 3 levels tilbage)
      sw, se = sw + w, se + w * x.e
    end
  end
  if sw == 0 then return nil end
  return se / sw, #es
end

-- ---------- tempo ----------
local playedLevelTime, playedAt  -- fra /played: tid paa nuvaerende level, og hvornaar vi fik den

local function rate()  -- XP pr. sekund paa dit nuvaerende level, og om det er et skoen
  local lvl = UnitLevel("player")
  local k0, s = mobxp(lvl), scale(lvl)
  INFO.eh, INFO.liveE, INFO.liveW = nil, nil, nil

  -- 1) dit tempo lige nu: XP og tid fra samme vindue
  local liveR, liveSpan
  local winStart = math.max(DB.play - WINDOW, DB.sessionStart or DB.play)
  local span, gained = DB.play - winStart, 0
  for i = #DB.samples, 1, -1 do
    local x = DB.samples[i]
    if x.p < winStart then break end
    gained = gained + x.xp - (x.b or 0) - (x.e or 0)  -- rested- og buff-bonus taeller ikke som tempo
  end
  if span >= 600 and gained > 0 then liveR, liveSpan = gained / span, span end

  -- uden egne maalinger endnu: brug tiden paa dette level fra /played eller ForeverXP Bar
  local rec = fxbRecord()
  if not liveR then
    local el
    if playedLevelTime then el = playedLevelTime + (time() - playedAt)
    elseif rec and type(rec.times[lvl]) == "number" and type(rec.elapsed) == "number" then el = rec.elapsed - rec.times[lvl] end
    local cur = UnitXP("player")
    if el and el >= 900 and cur > 0 then liveR, liveSpan = cur / el, math.min(el, 3600) end
  end

  -- 2) historik
  local eh = histEfficiency(mergedHistory(rec), lvl, s)
  INFO.eh = eh
  INFO.liveE = liveR and liveR / k0 or nil

  local e
  if eh and liveR then
    local w = math.min(0.4, liveSpan / 10800)  -- dit tempo nu vejer op til 40 % efter 3 timer
    INFO.liveW = w
    e = w * (liveR / k0) + (1 - w) * eh
  elseif eh then e = eh
  elseif liveR then e = liveR / k0
  else
    local minutes = 10 + lvl * 4.5  -- skoen: ca. 15 min ved level 1, ca. 4,5 timer ved level 59
    return math.max(1, UnitXPMax("player") or 1) / (minutes * 60), true
  end
  return e * k0, false
end

-- kort sigt (i dag): glattet over ca. 15 min, hopper direkte hvis den er langt fra
local lastShort
local function shortRate()
  local r, est = rate()
  local lvl = UnitLevel("player")
  if est then return r, true end
  local e = r / mobxp(lvl)
  local dt = math.max(0, DB.play - (lastShort or DB.play)); lastShort = DB.play
  if not DB.eS or math.abs(e - DB.eS) / e > 0.25 then DB.eS = e
  else DB.eS = DB.eS + (e - DB.eS) * math.min(1, dt / 900) end
  return DB.eS * mobxp(lvl), false
end

-- lang sigt (level 50 og 60): historik + dit tempo nu (op til 40 %, som paa kort sigt), glattet over ca. 1 time.
-- Backtestet paa rigtige level-tider: rammer bedre, naar du pludselig levler hurtigere eller langsommere.
local lastLong
local function longRate(r, est)
  if r == nil then r, est = shortRate() end
  if est or not INFO.eh then return r, est end
  local lvl = UnitLevel("player")
  local w = INFO.liveE and math.max(0.1, INFO.liveW or 0.1) or 0
  local e = (1 - w) * INFO.eh + w * (INFO.liveE or INFO.eh)
  local dt = math.max(0, DB.play - (lastLong or DB.play)); lastLong = DB.play
  if not DB.eL or math.abs(e - DB.eL) / e > 0.4 then DB.eL = e
  else DB.eL = DB.eL + (e - DB.eL) * math.min(1, dt / 3600) end
  return DB.eL * mobxp(lvl), false
end

-- ---------- spilletid (sleepEnd = spiller fra, sleepStart = spiller til) ----------
local function inRange(m, a, b)
  if a == b then return false end
  if a < b then return m >= a and m < b end
  return m >= a or m < b
end

local function playing(m)
  if inRange(m, DB.sleepStart, DB.sleepEnd) then return false end
  if DB.breakLen > 0 and inRange(m, DB.breakStart, (DB.breakStart + DB.breakLen) % 1440) then return false end
  return true
end

local function points() return {DB.sleepStart, DB.sleepEnd, DB.breakStart, (DB.breakStart + DB.breakLen) % 1440} end

-- gaa gennem kalenderen i bidder mellem sengetid, opvaagning og pause
local function walk(t, fn)
  local pts = points()
  local d = date("*t", math.floor(t))  -- klokken slaas kun op een gang, resten regnes
  local m, sec = d.hour * 60 + d.min, d.sec
  for _ = 1, 3000 do
    local delta = 1440
    for _, p in ipairs(pts) do
      local x = (p - m) % 1440
      if x > 0 and x < delta then delta = x end
    end
    local chunk = delta * 60 - sec
    if fn(t, m, chunk) then return end
    t = t + chunk
    m, sec = (m + delta) % 1440, 0
  end
end

-- klokkeslaet hvor du har spillet playSec, med soevn og rested XP i en inn regnet med
local function eta(playSec, r)
  local t0, need = time(), math.floor(playSec)
  if not DB.schedule then return t0 + need end
  local mx = UnitXPMax("player") or 0
  local restLeft = math.max(0, mx * 1.5 - restedXP())
  local result = t0 + need
  walk(t0, function(t, m, chunk)
    if playing(m) then
      if chunk >= need then result = t + need; return true end
      need = need - chunk
    elseif DB.inn and r and r > 0 and inRange(m, DB.sleepStart, DB.sleepEnd) then
      local gain = math.min(restLeft, mx * 0.05 * chunk / 28800)  -- 5 % af et level pr. 8 timer
      restLeft = restLeft - gain
      need = math.max(0, need - gain / r)
    end
  end)
  return result
end

local function playableUntil(t1)
  local t0 = time()
  if t1 <= t0 then return 0 end
  if not DB.schedule then return t1 - t0 end
  local total = 0
  walk(t0, function(t, m, chunk)
    chunk = math.min(chunk, t1 - t)
    if playing(m) then total = total + chunk end
    return t + chunk >= t1
  end)
  return total
end

-- ---------- byggeklodser ----------
local function fs(parent, font, size)
  local t = parent:CreateFontString(nil, "OVERLAY")
  t:SetFont(font, size, "")
  t:SetShadowOffset(0, 0)
  if t.SetWordWrap then t:SetWordWrap(false) end
  if t.SetMaxLines then t:SetMaxLines(1) end
  local set = t.SetText  -- skriv kun ny tekst, naar den faktisk er ny (spillet slipper for at tegne teksten om)
  t.SetText = function(self, s) if self._txt ~= s then self._txt = s; set(self, s) end end
  return t
end

-- panel af tre skiver (top, midte, bund), saa hjoernerne ikke forvraenges
local function skin(frame, prefix, texW, canvasW)
  local top = frame:CreateTexture(nil, "BACKGROUND")
  top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(20)
  top:SetTexture(TEX .. prefix .. "Top"); top:SetTexCoord(0, texW / canvasW, 0, 40 / 64)
  local bot = frame:CreateTexture(nil, "BACKGROUND")
  bot:SetPoint("BOTTOMLEFT"); bot:SetPoint("BOTTOMRIGHT"); bot:SetHeight(20)
  bot:SetTexture(TEX .. prefix .. "Bottom"); bot:SetTexCoord(0, texW / canvasW, 0, 40 / 64)
  local mid = frame:CreateTexture(nil, "BACKGROUND")
  mid:SetPoint("TOPLEFT", top, "BOTTOMLEFT"); mid:SetPoint("BOTTOMRIGHT", bot, "TOPRIGHT")
  mid:SetTexture(TEX .. prefix .. "Mid"); mid:SetTexCoord(0, texW / canvasW, 0, 40 / 64)
end

-- navn og guldstreg oeverst
local function header(frame, titleText)
  local title = fs(frame, F_BOLD, 15)
  title:SetPoint("LEFT", frame, "TOPLEFT", 14, -20)
  if titleText then title:SetText(titleText) end
  local line = frame:CreateTexture(nil, "ARTWORK")
  line:SetSize(22, 2); line:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
  line:SetColorTexture(1, 0.8, 0.35, 0.9)
  return title
end

local function movable(frame, canMove)
  frame:SetMovable(true); frame:EnableMouse(true); frame:SetClampedToScreen(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", function(self) if canMove() then self:StartMoving() end end)
end

-- vinduer ligger rigtigt i lag: det vindue du klikker paa eller aabner, kommer foran de andre ETA vinduer,
-- og et hoejt grundniveau goer, at et andet addons vindue i samme strata aldrig havner midt i vores dele
local function lift(frame)
  if frame.SetToplevel then frame:SetToplevel(true) end
  frame:SetFrameLevel(40)
  frame:HookScript("OnShow", function(self) self:Raise() end)
  frame:HookScript("OnMouseDown", function(self) self:Raise() end)
end

-- ---------- hovedvindue ----------
local W = 260
local f = CreateFrame("Frame", "LevelETAFrame", UIParent)
f:SetSize(W, 120)
skin(f, "Panel", 520, 1024)
movable(f, function() return not DB.locked end)
-- ---------- LevelETA og GoldETA klikker sammen i stedet for at ligge oven i hinanden ----------
-- finder den naermeste side af other (under, over, hoejre, venstre), hvis me er taet paa eller overlapper.
-- Returnerer siden og me's nye oeverste venstre hjoerne i me's egne enheder (fra UIParent nederst til venstre).
local function snapSide(me, other, reach)
  if not (other and other.IsShown and other:IsShown() and me.GetLeft and other.GetLeft) then return nil end
  local s1, s2 = me:GetEffectiveScale(), other:GetEffectiveScale()
  local l, r, t, b = me:GetLeft(), me:GetRight(), me:GetTop(), me:GetBottom()
  local L, R, T, B = other:GetLeft(), other:GetRight(), other:GetTop(), other:GetBottom()
  if not (l and r and t and b and L and R and T and B) then return nil end
  l, r, t, b, L, R, T, B = l * s1, r * s1, t * s1, b * s1, L * s2, R * s2, T * s2, B * s2
  local g = 4 * s1
  local w, h = r - l, t - b
  local overlap = l < R and r > L and b < T and t > B
  local best, bd, bx, by
  for _, c in ipairs({{"below", L, B - g}, {"above", L, T + g + h}, {"right", R + g, T}, {"left", L - g - w, T}}) do
    local d = math.sqrt((c[2] - l) ^ 2 + (c[3] - t) ^ 2)
    if not bd or d < bd then best, bd, bx, by = c[1], d, c[2], c[3] end
  end
  if overlap or bd <= reach * s1 then return best, bx / s1, by / s1 end
end
f:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  -- er GoldETA's vindue ikke klikket fast paa LevelETA, klikker LevelETA sig fast ved siden af det
  local g = _G.GoldETAFrame
  if g and not (type(GoldETADB) == "table" and GoldETADB.dock) then
    local side, x, y = snapSide(self, g, 30)
    if side then self:ClearAllPoints(); self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y) end
  end
  local p, _, rp, x, y = self:GetPoint()
  DB.point = {p, rp, x, y}
end)
lift(f)
header(f, "|cffffffffLevel|r|cffffd24aETA|r")

-- raekke: label til venstre, vaerdi til hoejre, tynd streg eller bjaelke under
local function newRow()
  local c = CreateFrame("Frame", nil, f)
  c.line = c:CreateTexture(nil, "ARTWORK")
  c.line:SetPoint("BOTTOMLEFT"); c.line:SetPoint("BOTTOMRIGHT"); c.line:SetHeight(1)
  c.line:SetColorTexture(1, 1, 1, 0.06)
  c.track = c:CreateTexture(nil, "ARTWORK")
  c.track:SetPoint("BOTTOMLEFT", 0, 1); c.track:SetPoint("BOTTOMRIGHT", 0, 1); c.track:SetHeight(3)
  c.track:SetColorTexture(1, 1, 1, 0.08)
  c.fill = c:CreateTexture(nil, "OVERLAY")
  c.fill:SetPoint("BOTTOMLEFT", c.track, "BOTTOMLEFT"); c.fill:SetHeight(3)
  c.fill:SetColorTexture(0.62, 0.82, 1, 0.9)
  c.value = fs(c, F_BOLD, 13); c.value:SetPoint("RIGHT"); c.value:SetJustifyH("RIGHT")
  c.title = fs(c, F_SEMI, 12); c.title:SetPoint("LEFT"); c.title:SetPoint("RIGHT", c.value, "LEFT", -8, 0)
  c.title:SetJustifyH("LEFT"); c.title:SetTextColor(0.55, 0.58, 0.64)
  return c
end
local rows = {newRow(), newRow(), newRow()}

local function setRow(c, y, title, value, progress, last)
  if c._t ~= title then c._t = title; c.title:SetText(title) end
  if c._v ~= value then c._v = value; c.value:SetText(value) end
  local bar = type(progress) == "number"
  c.track:SetShown(bar); c.fill:SetShown(bar)
  if bar then c.fill:SetWidth((W - 28) * math.max(0.02, math.min(1, progress))) end
  c.line:SetShown(not last and not bar)
  local h = bar and 28 or 24
  if c._y ~= y or c._h ~= h then  -- flyt kun, naar placeringen aendrer sig
    c._y, c._h = y, h
    c:SetHeight(h); c:ClearAllPoints()
    c:SetPoint("TOPLEFT", 14, y); c:SetPoint("TOPRIGHT", -14, y)
  end
  c._keep = true; c:Show()
  return y - h
end

-- ---------- level-tider (valgfri liste) ----------
local TX, TR = 84, 68             -- bjaelken starter efter label og slutter foer tiden
local TW = W - 28 - TX - TR

local function dur(sec)
  sec = math.floor(sec + 0.5)
  if sec < 60 then return "<1m" end
  local m = math.floor(sec / 60)
  if m < 60 then return m .. "m" end
  return string.format(T("hm"), math.floor(m / 60), m % 60)
end

-- tid brugt paa det level du er paa nu
local function levelElapsed(rec)
  local lvl = UnitLevel("player")
  if playedLevelTime then return playedLevelTime + (time() - playedAt) end
  if type(DB.times[lvl]) == "number" then return DB.play - DB.times[lvl] end
  if rec and type(rec.times[lvl]) == "number" and type(rec.elapsed) == "number" then return rec.elapsed - rec.times[lvl] end
end

local hideTimes, drawTimes
do
local tSep = f:CreateTexture(nil, "ARTWORK"); tSep:SetHeight(1); tSep:SetColorTexture(1, 1, 1, 0.06)
local tHead = fs(f, F_BOLD, 11); tHead:SetTextColor(1, 0.82, 0.4); label(tHead, "timesHead")
local tAvgLine = f:CreateTexture(nil, "ARTWORK"); tAvgLine:SetHeight(1); tAvgLine:SetColorTexture(1, 1, 1, 0.06)
local tRows = {}

local function timeRow(i)
  if tRows[i] then return tRows[i] end
  local c = CreateFrame("Frame", nil, f)
  c:SetHeight(17)
  c.title = fs(c, F_SEMI, 11); c.title:SetPoint("LEFT"); c.title:SetJustifyH("LEFT")
  c.value = fs(c, F_BOLD, 12); c.value:SetPoint("RIGHT"); c.value:SetJustifyH("RIGHT")
  c.track = c:CreateTexture(nil, "ARTWORK"); c.track:SetHeight(4)
  c.track:SetPoint("LEFT", TX, 0); c.track:SetPoint("RIGHT", -TR, 0)
  c.track:SetColorTexture(1, 1, 1, 0.06)
  c.fill = c:CreateTexture(nil, "OVERLAY"); c.fill:SetHeight(4); c.fill:SetPoint("LEFT", c.track, "LEFT")
  tRows[i] = c
  return c
end

hideTimes = function()
  tSep:Hide(); tHead:Hide(); tAvgLine:Hide()
  for _, c in ipairs(tRows) do c:Hide() end
end

-- det level du er paa nu vises stoerre, de faerdige levels i lille skrift
local function placeTime(i, y, title, value, frac, now)
  local c = timeRow(i)
  local h, bh = 17, 4
  now = now and true or false
  if now then h, bh = 30, 6 end
  if c._now ~= now then  -- skrifttype skiftes kun, naar raekken skifter type (SetFont er dyr)
    c._now = now
    if now then
      c.title:SetFont(F_BOLD, 14); c.value:SetFont(F_BOLD, 16)
      c.title:SetTextColor(0.62, 0.82, 1); c.value:SetTextColor(0.62, 0.82, 1); c.fill:SetColorTexture(0.62, 0.82, 1, 0.9)
    else
      c.title:SetFont(F_SEMI, 11); c.value:SetFont(F_BOLD, 12)
      c.title:SetTextColor(0.55, 0.58, 0.64); c.value:SetTextColor(0.91, 0.92, 0.94); c.fill:SetColorTexture(0.62, 0.82, 1, 0.35)
    end
    c:SetHeight(h); c.track:SetHeight(bh); c.fill:SetHeight(bh)
    c._y = nil
  end
  value = value or ""
  if c._t ~= title then c._t = title; c.title:SetText(title) end
  if c._v ~= value then c._v = value; c.value:SetText(value) end
  local bar = type(frac) == "number"
  c.track:SetShown(bar); c.fill:SetShown(bar)
  if bar then c.fill:SetWidth(math.max(1, TW * math.min(1, frac))) end
  if c._y ~= y then c._y = y; c:ClearAllPoints(); c:SetPoint("TOPLEFT", 14, y); c:SetPoint("TOPRIGHT", -14, y) end
  c._keep = true; c:Show()
  return y - h
end

drawTimes = function(y)
  y = y - 6
  tSep:ClearAllPoints(); tSep:SetPoint("TOPLEFT", 14, y); tSep:SetPoint("TOPRIGHT", -14, y); tSep:Show()
  y = y - 10
  tHead:ClearAllPoints(); tHead:SetPoint("TOPLEFT", 14, y); tHead:Show()
  y = y - 20

  local lvl = UnitLevel("player")
  local rec = fxbRecord()
  local hist = mergedHistory(rec)
  local list = {}
  if lvl < MAXLVL then
    local el = levelElapsed(rec)
    if el and el > 0 then list[1] = {L = lvl, d = el, now = true} end
  end
  -- gaa level for level nedad, saa et level uden tid vises som "?" i stedet for at blive sprunget over
  local sum, n = 0, 0
  local byL, minL = {}, nil
  for _, x in ipairs(hist) do byL[x.L] = x; if not minL or x.L < minL then minL = x.L end end
  if minL then
    local shown = 0
    for L = lvl - 1, minL, -1 do
      local x = byL[L]
      if x then list[#list + 1] = x; sum = sum + x.d; n = n + 1
      else list[#list + 1] = {L = L, missing = true} end
      shown = shown + 1
      if shown >= DB.timesCount then break end
    end
  end

  for _, c in ipairs(tRows) do c._keep = false end
  local function done(y2)  -- skjul kun de raekker der ikke bruges mere
    for _, c in ipairs(tRows) do if not c._keep then c:Hide() end end
    return y2
  end
  if #list == 0 then tAvgLine:Hide(); return done(placeTime(1, y, T("noTimes"))) end

  local mx = 0
  for _, x in ipairs(list) do if x.d then mx = math.max(mx, x.d) end end
  for i, x in ipairs(list) do
    if x.missing then
      y = placeTime(i, y, T("level") .. " " .. x.L, "|cff8c94a3?|r")
    else
      y = placeTime(i, y, T("level") .. " " .. x.L, (x.approx and "~" or "") .. dur(x.d), x.d / mx, x.now)
    end
  end
  if n >= 2 then
    tAvgLine:Hide()  -- ingen streg: lidt luft er nok
    y = placeTime(#list + 1, y - 6, T("avg"), "|cffffd24a" .. dur(sum / n) .. "|r")
  else
    tAvgLine:Hide()
  end
  return done(y)
end

end

-- ---------- aktive XP-buffs som smaa "chips": ikon, procent, tid tilbage ----------
-- ikoner tages altid fra spillet selv: buffens eget ikon, ellers det sidst sete, ellers spellens ikon
local function spellTex(id)
  local ok, t = pcall(function() return (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)) or (GetSpellTexture and GetSpellTexture(id)) end)
  return ok and t or nil
end
local UNKNOWN_ICON = 134400  -- spillets eget spoergsmaalstegn, kun hvis intet andet kendes
local function foodTex() return buffs.fedIcon or buffs.lastFedIcon or UNKNOWN_ICON end
-- Well-Rested-buffens ikon (inv_drink_15) og selve Cozy Sleeping Bag (item 211527, inv_misc_bag_bigbagofenchantments), tjekket paa Wowhead
local WELLRESTED_ICON = "Interface\\Icons\\INV_Drink_15"
local COZYBAG_ICON = "Interface\\Icons\\INV_Misc_Bag_BigBagOfEnchantments"
local function bagTex() return buffs.bagIcon or buffs.lastBagIcon or spellTex(BAG_ID) or WELLRESTED_ICON end
local function cozyTex()
  local ok, t = pcall(function() return (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(211527)) or (GetItemIcon and GetItemIcon(211527)) end)
  return buffs.castIcon or (ok and t) or COZYBAG_ICON
end
local function campTex() return buffs.campIcon or buffs.lastCampIcon or buffs.campBenIcon or UNKNOWN_ICON end

-- hvor laenge foer en buff loeber ud der advares (indstillinger: sekunder for food, minutter for soveposen)
local function foodSoon() return DB.foodWarn or 20 end
local function bagSoon() return (DB.bagWarn or 5) * 60 end
-- ligger du i soveposen, og mangler der stakke: tidspunktet for naeste stak (ellers nil)
-- er soveposen lagt ud inden for den sidste time? (din egen: den har en times cooldown)
local COZY_ITEM = 211527  -- id fra Wowhead; findes den ikke i tasken, slaas den op paa navnet
local cozyId
local function findCozy()
  if cozyId ~= nil then return cozyId end
  cozyId = false
  pcall(function()
    if not (C_Container and C_Container.GetContainerNumSlots) then return end
    for b = 0, 4 do
      for s = 1, C_Container.GetContainerNumSlots(b) or 0 do
        local info = C_Container.GetContainerItemInfo(b, s)
        local id = info and info.itemID
        if id == COZY_ITEM then cozyId = id; return end
        local name = id and C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
        if type(name) == "string" and name:lower():find("sleeping bag", 1, true) then cozyId = id; return end
      end
    end
  end)
  return cozyId
end
local function bagPlaced()
  if buffs.castAt and clock() - buffs.castAt < 3600 then return true end
  local id = findCozy() or COZY_ITEM
  local ok, start = pcall(function()
    if C_Container and C_Container.GetItemCooldown then return (C_Container.GetItemCooldown(id)) end
    if GetItemCooldown then return (GetItemCooldown(id)) end
  end)
  return ok and type(start) == "number" and start > 0 and clock() - start < 3600
end
local function nextStackAt()
  if not (IsResting and IsResting()) then buffs.sleepAt = nil; return nil end
  local st = bagLeft() > 0 and (buffs.bagStacks or 0) or 0
  if st >= 3 then return nil end
  if not buffs.sleepAt then
    if not bagPlaced() then return nil end
    buffs.sleepAt = clock()  -- laa allerede i soveposen: naeste stak kommer senest om et minut
  end
  local t = buffs.sleepAt + 60
  if clock() > t + 15 then
    if not bagPlaced() then return nil end  -- ingen stak og ingen sovepose: du er staaet op
    buffs.sleepAt = clock(); t = buffs.sleepAt + 60
  end
  return t, st
end
local function activeBuffs()
  local list = {}
  local f, b = fedLeft(), bagLeft()
  if f > 0 then list[#list + 1] = {icon = foodTex(), pct = "+5%", left = f, untilT = buffs.fedUntil, warn = foodSoon} end
  if b > 0 then
    list[#list + 1] = {icon = bagTex(), pct = "+" .. (buffs.bagStacks or 1) .. "%", left = b, untilT = buffs.bagUntil, warn = bagSoon}
  end
  return list
end

local winChips, barChips = {}, {}
local placeChips, tickChips
do
-- tid tilbage paa en buff, vist praecis som Blizzards egne buffs ("15 m", "45 s")
local function buffTime(sec)
  sec = math.max(0, sec)
  if SecondsToTimeAbbrev then
    local ok, fmt, val = pcall(SecondsToTimeAbbrev, sec)
    if ok and type(fmt) == "string" then
      local ok2, txt = pcall(string.format, fmt, val)
      if ok2 and txt then return txt end
    end
  end
  if sec >= 3600 then return math.ceil(sec / 3600) .. " h" end
  if sec >= 60 then return math.ceil(sec / 60) .. " m" end
  return math.ceil(sec) .. " s"
end

-- placer chips; tiden og placeringen opdateres hvert sekund af tickChips
local function layoutChips(store)
  local x = store.x0 or 0
  for _, c in ipairs(store) do
    if c:IsShown() then
      local w = c.isz + 4 + (c.pct:GetStringWidth() or 0) + 3 + (c.time:GetStringWidth() or 0)
      if c._w ~= w or c._x ~= x or c._y ~= store.y or c._p ~= store.parent then  -- flyt kun naar noget er aendret
        c._w, c._x, c._y, c._p = w, x, store.y, store.parent
        c:SetWidth(w); c:ClearAllPoints(); c:SetPoint("LEFT", store.parent, "TOPLEFT", x, store.y)
      end
      x = x + w + store.gap
    end
  end
end
local function chipTime(c)
  if type(c.nextAt) == "number" then  -- i soveposen: nedtaelling til naeste stak
    local s = math.max(0, math.ceil(c.nextAt - clock()))
    c.time:SetText(string.format(T("nextStack"), c.nextPct, s))
    c.soon = false; c.time:SetTextColor(0.62, 0.82, 1)
    return
  end
  local left = c.untilT and (c.untilT - clock()) or 0
  c.time:SetText(buffTime(left))
  c.soon = c.warn and left <= c.warn() or false
  if c.soon then c.time:SetTextColor(1, 0.6, 0.35) else c.time:SetTextColor(0.55, 0.58, 0.64) end
end

placeChips = function(parent, store, list, x, y, small)
  local isz, fsz = small and 12 or 14, small and 10 or 11
  store.parent, store.x0, store.y, store.gap = parent, x, y, small and 10 or 14
  for i, b in ipairs(list) do
    local c = store[i]
    if not c then
      c = CreateFrame("Frame", nil, parent); c:SetHeight(16)
      c.icon = c:CreateTexture(nil, "ARTWORK"); c.icon:SetSize(isz, isz); c.icon:SetPoint("LEFT")
      c.pct = fs(c, F_BOLD, fsz); c.pct:SetPoint("LEFT", c.icon, "RIGHT", 4, 0); c.pct:SetTextColor(0.62, 0.82, 1)
      c.time = fs(c, F_SEMI, fsz); c.time:SetPoint("LEFT", c.pct, "RIGHT", 3, 0); c.time:SetTextColor(0.55, 0.58, 0.64)
      store[i] = c
    end
    c.isz, c.untilT, c.warn, c.nextAt, c.nextPct = isz, b.untilT, b.warn, b.nextAt, b.nextPct
    c.icon:SetTexture(b.icon); c.pct:SetText(b.pct)
    chipTime(c)
    c:Show()
  end
  for i = #list + 1, #store do store[i]:Hide() end
  layoutChips(store)
end

-- hvert billede: blink naar en buff er ved at loebe ud; hvert sekund: ny tid
local blinkOn = false
local stores = {winChips, barChips}
tickChips = function()  -- hvert sekund: ny tid, og blink (taend/sluk) naar en buff er ved at loebe ud
  blinkOn = not blinkOn
  for _, store in ipairs(stores) do
    if store[1] then
      for _, c in ipairs(store) do
        if c:IsShown() then
          chipTime(c)
          local a = (c.soon and not blinkOn) and 0.45 or 1
          if c._a ~= a then c._a = a; c:SetAlpha(a) end
        end
      end
      layoutChips(store)
    end
  end
end

end

-- ---------- XP-bar ----------
local BW = 460
local bar = CreateFrame("Frame", "LevelETABar", UIParent)
bar:SetSize(BW, 60); bar:Hide()
lift(bar)
skin(bar, "Bar", 920, 1024)
movable(bar, function() return not DB.locked end)
bar:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  DB.barPoint = {p, rp, x, y}
end)

-- oeverste linje: level, buffs ... XP-tal, procent
local barH = 60
local kfmt, commas, updateBar
do
local bLevel = fs(bar, F_BOLD, 12.5); bLevel:SetPoint("LEFT", bar, "TOPLEFT", 12, -14)
local bPct = fs(bar, F_BOLD, 12.5); bPct:SetPoint("RIGHT", bar, "TOPRIGHT", -12, -14); bPct:SetTextColor(0.62, 0.82, 1)
local bXP = fs(bar, F_SEMI, 10); bXP:SetPoint("RIGHT", bPct, "LEFT", -8, 0); bXP:SetTextColor(0.36, 0.38, 0.44)
-- guld i timen fra GoldETA (kun naar GoldETA er installeret og det er slaaet til), lige foer XP-tallene
INFO.bGold = fs(bar, F_BOLD, 11); INFO.bGold:SetPoint("RIGHT", bXP, "LEFT", -19, 0); INFO.bGold:SetTextColor(1, 0.82, 0.29); INFO.bGold:Hide()
INFO.bGoldSep = bar:CreateTexture(nil, "ARTWORK"); INFO.bGoldSep:SetSize(1, 12); INFO.bGoldSep:SetPoint("LEFT", INFO.bGold, "RIGHT", 9, 0)
INFO.bGoldSep:SetColorTexture(1, 1, 1, 0.12); INFO.bGoldSep:Hide()
INFO.goldOnBar = function()
  local api = type(GoldETA_API) == "table" and GoldETA_API or nil
  local function get(fn)
    if not (api and type(api[fn]) == "function") then return nil end
    local ok, t = pcall(api[fn])
    if ok and type(t) == "string" and t ~= "" then return t end
  end
  local rate = DB.goldBar and get("GoldPerHourText") or nil
  local goal = DB.goalBar and get("GoalLeftText") or nil
  -- proev begge, saa kun maalet, saa kun tempoet, hvis buff-ikonerne fylder for meget
  local tries = {}
  if rate and goal then tries[#tries + 1] = rate .. "  |cff5c6270·|r  " .. goal end
  if goal then tries[#tries + 1] = goal end
  if rate then tries[#tries + 1] = rate end
  local last
  for _, c in ipairs(barChips) do if c:IsShown() then last = c end end
  local cr = last and last.GetRight and last:GetRight()
  for _, txt in ipairs(tries) do
    INFO.bGold:SetText(txt); INFO.bGold:Show()
    local gl = INFO.bGold.GetLeft and INFO.bGold:GetLeft()
    if not (gl and cr and cr > gl - 8) then INFO.bGoldSep:Show(); return end
  end
  INFO.bGold:Hide(); INFO.bGoldSep:Hide()
end
-- bjaelken: baggrund, nuvaerende XP (blaa), quests klar (guld), rested (lyseblaa), afrundet med en maske
local track = CreateFrame("Frame", nil, bar)
track:SetPoint("TOPLEFT", 12, -24); track:SetPoint("TOPRIGHT", -12, -24); track:SetHeight(14)
local TRW = BW - 24
local mask
if track.CreateMaskTexture then
  mask = track:CreateMaskTexture()
  if mask then
    mask:SetTexture(TEX .. "BarMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(track)
  end
end
local function barTex(layer, sub, r, g, b, a)
  local t = track:CreateTexture(nil, layer, nil, sub)
  t:SetColorTexture(r, g, b, a)
  t:SetPoint("TOP"); t:SetPoint("BOTTOM")
  if mask and t.AddMaskTexture then t:AddMaskTexture(mask) end
  return t
end
local segBg = barTex("BACKGROUND", 0, 1, 1, 1, 0.06); segBg:SetPoint("LEFT"); segBg:SetPoint("RIGHT")
local segCur = barTex("ARTWORK", 3, 0.62, 0.82, 1, 0.92)
local segQuest = barTex("ARTWORK", 2, 1, 0.82, 0.29, 0.8)
local segRest = barTex("ARTWORK", 1, 0.62, 0.82, 1, 0.43)
INFO.ticks = {}
for i = 1, 9 do
  local t = track:CreateTexture(nil, "OVERLAY")
  t:SetColorTexture(0, 0, 0, 0.18); t:SetSize(1, 8)
  t:SetPoint("CENTER", track, "LEFT", TRW * i / 10, 0)
  INFO.ticks[i] = t
end
local function setSeg(t, from, to)
  from, to = math.max(0, math.min(1, from)), math.max(0, math.min(1, to))
  if to - from < 0.002 then t:Hide(); return end
  t:ClearAllPoints(); t:SetPoint("TOP"); t:SetPoint("BOTTOM")
  t:SetPoint("LEFT", track, "LEFT", TRW * from, 0); t:SetWidth(TRW * (to - from)); t:Show()
end

-- ---------- animationer paa XP-baren ----------
-- Alt koerer kun, naar noget sker (XP, ding, baren vises): spillets egne animationer, og en kort
-- glidning af bjaelken paa under et halvt sekund. Intet arbejde i hvert billede resten af tiden.
-- Uden animationer (eller hvis spillet mangler en animations-funktion) saettes bjaelken bare direkte.
INFO.barSet = function(c1, c2, c3) setSeg(segCur, 0, c1); setSeg(segQuest, c1, c2); setSeg(segRest, c2, c3) end
INFO.barDing = function() end
pcall(function()
  local function ag(obj)
    local ok, g = pcall(obj.CreateAnimationGroup, obj)
    if ok and g then return g end
  end
  local function alpha(g, from, to, dur, delay, order)
    local a = g:CreateAnimation("Alpha")
    a:SetFromAlpha(from); a:SetToAlpha(to); a:SetDuration(dur)
    if delay then a:SetStartDelay(delay) end
    a:SetOrder(order or 1)
    return a
  end
  local function masked(t) if mask and t.AddMaskTexture then t:AddMaskTexture(mask) end; return t end
  -- lys ved bjaelkens forkant, naar du faar XP
  local spark = masked(track:CreateTexture(nil, "OVERLAY", nil, 6))
  spark:SetTexture(TEX .. "Dot"); noSnap(spark); spark:SetBlendMode("ADD"); spark:SetVertexColor(0.75, 0.9, 1); spark:SetSize(30, 22); spark:SetAlpha(0)
  local sparkAG = ag(spark)
  if sparkAG then alpha(sparkAG, 0, 1, 0.12, nil, 1); alpha(sparkAG, 1, 0, 0.8, nil, 2) end
  -- guldglimt over hele bjaelken og et skinnende stroeg, naar du dinger
  local flash = masked(track:CreateTexture(nil, "OVERLAY", nil, 5))
  flash:SetAllPoints(track); flash:SetColorTexture(1, 0.82, 0.29, 1); flash:SetAlpha(0)
  local flashAG = ag(flash)
  if flashAG then alpha(flashAG, 0, 0.55, 0.15, nil, 1); alpha(flashAG, 0.55, 0, 0.9, nil, 2) end
  local shine = masked(track:CreateTexture(nil, "OVERLAY", nil, 7))
  shine:SetTexture(TEX .. "Dot"); noSnap(shine); shine:SetBlendMode("ADD"); shine:SetVertexColor(1, 0.95, 0.8); shine:SetSize(90, 26)
  shine:SetPoint("CENTER", track, "LEFT", -45, 0); shine:SetAlpha(0)
  local shineAG, shineMove = ag(shine), nil
  if shineAG then
    shineMove = shineAG:CreateAnimation("Translation"); shineMove:SetDuration(0.9); shineMove:SetOrder(1)
    pcall(shineMove.SetSmoothing, shineMove, "IN_OUT")
    alpha(shineAG, 0, 0.9, 0.15, nil, 1); alpha(shineAG, 0.9, 0, 0.3, 0.6, 1)
  end
  -- baren toner frem, naar den vises
  local showAG = ag(bar)
  if showAG then alpha(showAG, 0, 1, 0.35, nil, 1) end
  bar:HookScript("OnShow", function() if DB and DB.barAnim ~= false and showAG then showAG:Stop(); showAG:Play() end end)

  -- bjaelken glider hen til den nye XP i stedet for at hoppe
  local tw = CreateFrame("Frame"); tw:Hide()
  local cur, from, to, t = {0, 0, 0}, {0, 0, 0}, {0, 0, 0}, 0
  local DUR = 0.45
  local function draw()
    setSeg(segCur, 0, cur[1]); setSeg(segQuest, cur[1], cur[2]); setSeg(segRest, cur[2], cur[3])
  end
  tw:SetScript("OnUpdate", function(self, el)
    t = t + el
    local p = math.min(1, t / DUR)
    local e = 1 - (1 - p) ^ 3
    for i = 1, 3 do cur[i] = from[i] + (to[i] - from[i]) * e end
    draw()
    spark:ClearAllPoints(); spark:SetPoint("CENTER", track, "LEFT", TRW * cur[1], 0)
    if p >= 1 then self:Hide() end
  end)
  INFO.barSet = function(c1, c2, c3, animate)
    if animate and DB.barAnim ~= false and bar:IsVisible() then
      from[1], from[2], from[3] = cur[1], cur[2], cur[3]
      to[1], to[2], to[3] = c1, c2, c3
      t = 0
      if c1 > from[1] and sparkAG then
        spark:ClearAllPoints(); spark:SetPoint("CENTER", track, "LEFT", TRW * from[1], 0)
        sparkAG:Stop(); sparkAG:Play()
      end
      tw:Show()
    else
      tw:Hide()
      cur[1], cur[2], cur[3] = c1, c2, c3
      draw()
    end
  end
  INFO.barDing = function()
    if not DB or DB.barAnim == false or not bar:IsVisible() then return end
    if flashAG then flashAG:Stop(); flashAG:Play() end
    if shineAG and shineMove then shineMove:SetOffset(TRW + 90, 0); shineAG:Stop(); shineAG:Play() end
  end
end)

-- tallene under bjaelken paa een linje: navn lige foran tallet, fordelt over hele bredden
local STAT_Y = -49
local stats = {}
for i = 1, 5 do
  local c = {}
  c.dot = bar:CreateTexture(nil, "ARTWORK"); c.dot:SetSize(5, 5); c.dot:SetTexture(TEX .. "Dot"); noSnap(c.dot)
  c.label = fs(bar, F_SEMI, 9.5); c.label:SetTextColor(0.55, 0.58, 0.64)
  c.value = fs(bar, F_BOLD, 11)
  stats[i] = c
end
local lastStats
-- baren bliver bredere (ikke hoejere), naar der ogsaa vises guld fra GoldETA
INFO.barWidth = function(w)
  if bar._w == w then return end
  bar._w = w
  bar:SetWidth(w)
  TRW = w - 24
  for i, t in ipairs(INFO.ticks) do t:ClearAllPoints(); t:SetPoint("CENTER", track, "LEFT", TRW * i / 10, 0) end
  bar._c1, lastStats = nil, nil  -- tegn bjaelken og tallene igen med den nye bredde
end
local function layoutStats(items)
  local parts = {}
  for i, it in ipairs(items) do parts[i] = it[1] .. "=" .. it[2] end
  local key = table.concat(parts, "|")
  if key == lastStats then return end  -- samme tal som sidst: intet at flytte
  lastStats = key
  local widths, total = {}, 0
  for i, it in ipairs(items) do
    local c = stats[i]
    c.label:SetText(T(it[1])); c.value:SetText(it[2]); c.value:SetTextColor(it[3], it[4], it[5])
    local w = (it[6] and 8 or 0) + (c.label:GetStringWidth() or 40) + 4 + (c.value:GetStringWidth() or 36)
    widths[i] = w; total = total + w
  end
  local gap = #items > 1 and math.max(6, (TRW - total) / (#items - 1)) or 0
  local x = 12
  for i, it in ipairs(items) do
    local c = stats[i]
    c.dot:ClearAllPoints(); c.label:ClearAllPoints(); c.value:ClearAllPoints()
    local lx = x
    if it[6] then
      c.dot:SetVertexColor(it[6][1], it[6][2], it[6][3]); c.dot:SetPoint("LEFT", bar, "TOPLEFT", x, STAT_Y); c.dot:Show()
      lx = x + 8
    else
      c.dot:Hide()
    end
    if i == #items and #items > 1 then
      -- the last one sits against the right edge: it can never run out of the bar, whatever the widths
      -- read while the fonts were still loading (just after login) or the bar's width a moment ago
      c.value:SetPoint("RIGHT", bar, "TOPRIGHT", -12, STAT_Y); c.value:Show()
      c.label:SetPoint("RIGHT", c.value, "LEFT", -4, 0); c.label:Show()
      if it[6] then c.dot:ClearAllPoints(); c.dot:SetPoint("RIGHT", c.label, "LEFT", -3, 0) end
    else
      c.label:SetPoint("LEFT", bar, "TOPLEFT", lx, STAT_Y); c.label:Show()
      c.value:SetPoint("LEFT", c.label, "RIGHT", 4, 0); c.value:Show()
    end
    x = x + widths[i] + gap
  end
  for i = #items + 1, #stats do stats[i].dot:Hide(); stats[i].label:Hide(); stats[i].value:Hide() end
end
INFO.restats = function() lastStats = nil end
local function hideStats()
  lastStats = nil
  for _, c in ipairs(stats) do c.dot:Hide(); c.label:Hide(); c.value:Hide() end
end

kfmt = function(n)
  n = math.floor(n + 0.5)
  if n >= 1000 then return string.format("%.1fk", n / 1000) end
  return tostring(n)
end
commas = function(n)
  local s = tostring(math.floor(n + 0.5))
  local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
  return (out:gsub("^,", ""))
end

-- XP du rent faktisk har faaet pr. time de sidste 30 min (med rested og buffs), som ForeverXP Bar viser
local function liveXPh()
  local winStart = DB.play - 1800
  local sum = 0
  for i = #DB.samples, 1, -1 do
    local x = DB.samples[i]
    if x.p < winStart then break end
    sum = sum + x.xp
  end
  local span = math.min(1800, DB.play - (DB.sessionStart or 0))
  if span >= 120 and sum > 0 then return sum / span * 3600 end
  return nil
end

local function restedPct(mx)
  local p = mx > 0 and restedXP() / mx * 100 or 0
  if p >= 10 then return string.format("%d%%", math.floor(p + 0.5)) end
  return string.format("%.1f%%", p)
end


-- ---------- omdoemme: paa level 60 bliver XP-baren til en rep-bar for den faction du foelger ----------
local function watched()
  local ok, d = pcall(function() return C_Reputation and C_Reputation.GetWatchedFactionData and C_Reputation.GetWatchedFactionData() end)
  if ok and type(d) == "table" and d.name then
    return d.name, d.reaction, d.currentReactionThreshold or 0, d.nextReactionThreshold or 1, d.currentStanding or 0, d.factionID
  end
  if GetWatchedFactionInfo then
    local name, st, mn, mx, v, id = GetWatchedFactionInfo()
    if name then return name, st, mn or 0, mx or 1, v or 0, id end
  end
end
INFO.watched = watched
INFO.standing = function(st) return (type(st) == "number" and _G["FACTION_STANDING_LABEL" .. st]) or "" end
-- rep du faar gemmes som smaa samples (et pr. minut), kun den sidste time bruges
INFO.repTrack = function()
  if not DB then return end
  local name, _, _, _, v, id = watched()
  if not name then return end
  local key, R = id or name, DB.rep
  if type(R) ~= "table" or R.key ~= key then DB.rep = {key = key, v = v, s = {}, since = DB.play}; return end
  local d = v - (R.v or v)
  R.v = v
  if d <= 0 then return end
  local p, sm = math.floor(DB.play), R.s
  local last = sm[#sm]
  if last and p - last.p < 60 then last.g = last.g + d else sm[#sm + 1] = {p = p, g = d} end
  while sm[1] and sm[1].p < p - 7200 do table.remove(sm, 1) end
  if DB.sess then DB.sess.rep = (DB.sess.rep or 0) + d end
end
INFO.repRate = function()  -- rep pr. sekund spilletid over den sidste time
  local R = DB.rep
  if type(R) ~= "table" or type(R.s) ~= "table" then return nil end
  local span = math.min(3600, DB.play - (R.since or DB.play))
  if span < 300 then return nil end
  local sum = 0
  for i = #R.s, 1, -1 do
    local x = R.s[i]
    if x.p < DB.play - 3600 then break end
    sum = sum + x.g
  end
  if sum <= 0 then return nil end
  return sum / span
end

local function updateRep()
  if DB.repBar == false then bar:Hide(); return end
  local name, st, mn, mx, v = watched()
  placeChips(bar, barChips, {}, 0, 0, true)
  if not bar._rep then bar._rep = true; segCur:SetColorTexture(0.36, 0.85, 0.5, 0.92) end  -- groen til omdoemme
  setSeg(segQuest, 0, 0); setSeg(segRest, 0, 0)
  if not name then
    bLevel:SetText(T("repHead")); bPct:SetText(""); bXP:SetText(T("repNone"))
    setSeg(segCur, 0, 0); hideStats(); return
  end
  local cur, need = v - mn, math.max(1, mx - mn)
  bLevel:SetText(name)
  bPct:SetText(math.floor(cur / need * 100) .. "%")
  bXP:SetText(kfmt(cur) .. " / " .. kfmt(need) .. "  " .. INFO.standing(st))
  setSeg(segCur, 0, cur / need)
  if not DB.showStats then hideStats(); return end
  local r = INFO.repRate()
  local items = {{"repHr", r and kfmt(r * 3600) or "-", 0.91, 0.92, 0.94}}
  if r then items[#items + 1] = {"left", dur((need - cur) / r), 0.62, 0.82, 1} end
  items[#items + 1] = {"repSess", "+" .. kfmt((DB.sess and DB.sess.rep) or 0), 0.36, 0.85, 0.5, {0.36, 0.85, 0.5}}
  layoutStats(items)
end

-- ---------- pet (kun hunter): loyalitet og pettets XP i en tynd linje under baren ----------
-- Skjuler sig selv uden pet, og naar pettet er paa dit eget level (saa faar det ikke mere XP).
-- a wing on the bar's right side, as tall as the bar: portrait with a mood dot, name and level, loyalty as
-- six dots and its name; while the pet levels, its XP in percent and a slim gold line along the bottom
INFO.petRow = CreateFrame("Frame", nil, bar)
INFO.petRow:SetPoint("TOPLEFT", bar, "TOPRIGHT", 4, 0); INFO.petRow:SetSize(120, 60)
INFO.petRow:Hide(); INFO.petRow:EnableMouse(true)
-- the bar's own frame, cut in nine: its rounded ends stay as they are, the middle stretches to any width
do
  local CAP, TW, CW = 20, 920, 1024   -- CAP on screen; the art is twice as big (920 px for the 460 px bar)
  local TC = CAP * 2
  for _, part in ipairs({ "Top", "Mid", "Bottom" }) do
    local tex = TEX .. "Bar" .. part
    local l = INFO.petRow:CreateTexture(nil, "BACKGROUND"); l:SetTexture(tex); l:SetTexCoord(0, TC / CW, 0, 40 / 64)
    local m = INFO.petRow:CreateTexture(nil, "BACKGROUND"); m:SetTexture(tex); m:SetTexCoord(TC / CW, (TW - TC) / CW, 0, 40 / 64)
    local r = INFO.petRow:CreateTexture(nil, "BACKGROUND"); r:SetTexture(tex); r:SetTexCoord((TW - TC) / CW, TW / CW, 0, 40 / 64)
    l:SetWidth(CAP); r:SetWidth(CAP)
    if part == "Top" then
      l:SetPoint("TOPLEFT"); r:SetPoint("TOPRIGHT"); l:SetHeight(20); r:SetHeight(20)
    elseif part == "Bottom" then
      l:SetPoint("BOTTOMLEFT"); r:SetPoint("BOTTOMRIGHT"); l:SetHeight(20); r:SetHeight(20)
    else
      l:SetPoint("TOPLEFT", 0, -20); l:SetPoint("BOTTOMLEFT", 0, 20); r:SetPoint("TOPRIGHT", 0, -20); r:SetPoint("BOTTOMRIGHT", 0, 20)
    end
    m:SetPoint("TOPLEFT", l, "TOPRIGHT"); m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
  end
end
INFO.petIcon = INFO.petRow:CreateTexture(nil, "ARTWORK"); INFO.petIcon:SetSize(18, 18)
if INFO.petRow.CreateMaskTexture then
  local m = INFO.petRow:CreateMaskTexture()
  if m then
    m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(INFO.petIcon)
    if INFO.petIcon.AddMaskTexture then INFO.petIcon:AddMaskTexture(m) end
  end
end
INFO.petMood = INFO.petRow:CreateTexture(nil, "OVERLAY"); INFO.petMood:SetSize(6, 6); INFO.petMood:SetTexture(TEX .. "Dot"); noSnap(INFO.petMood)
INFO.petMood:SetPoint("CENTER", INFO.petIcon, "BOTTOMRIGHT", -2, 2)
INFO.petText = fs(INFO.petRow, F_BOLD, 11); INFO.petText:SetPoint("LEFT", INFO.petIcon, "RIGHT", 6, 0); INFO.petText:SetTextColor(0.91, 0.92, 0.94)
INFO.petPct = fs(INFO.petRow, F_BOLD, 11); INFO.petPct:SetPoint("RIGHT", INFO.petIcon, "RIGHT", 0, 0); INFO.petPct:SetTextColor(1, 0.82, 0.29)
INFO.petPips = {}
for n = 1, 6 do
  local d = INFO.petRow:CreateTexture(nil, "ARTWORK"); d:SetSize(5, 5); d:SetTexture(TEX .. "Dot"); noSnap(d)
  INFO.petPips[n] = d
end
for n = 2, 6 do INFO.petPips[n]:SetPoint("LEFT", INFO.petPips[n - 1], "RIGHT", 3, 0) end
INFO.petRank = fs(INFO.petRow, F_SEMI, 10); INFO.petRank:SetTextColor(0.55, 0.58, 0.64)
INFO.petBg = INFO.petRow:CreateTexture(nil, "ARTWORK"); INFO.petBg:SetHeight(3); INFO.petBg:SetColorTexture(1, 1, 1, 0.06)
INFO.petFill = INFO.petRow:CreateTexture(nil, "OVERLAY"); INFO.petFill:SetHeight(3); INFO.petFill:SetColorTexture(1, 0.82, 0.29, 0.9)
INFO.petFill:SetPoint("LEFT", INFO.petBg, "LEFT")
INFO.petInfo = function()
  local function plain(v) return not (issecretvalue and issecretvalue(v)) end
  local okC, _, class = pcall(UnitClass, "player")
  if not okC or class ~= "HUNTER" then return nil end
  local okE, has = pcall(UnitExists, "pet")
  if not okE or has ~= true then
    -- the pet is dismissed (or dead): the last we saw of it, greyed out, so the wing stays where it is
    local last = DB.lastPet and DB.lastPet[UnitName("player") or "?"]
    if type(last) ~= "table" then return nil end
    local copy = {}
    for k, v in pairs(last) do copy[k] = v end
    copy.away = true
    return copy
  end
  local info = {}
  -- the old global, or where newer clients keep it (C_PetInfo); a text ("Loyalty Level 3 (Faithful)") or a number
  local loyaltyFn = GetPetLoyalty or (C_PetInfo and C_PetInfo.GetPetLoyalty)
  if loyaltyFn then
    local ok, v = pcall(loyaltyFn)
    if ok and plain(v) then
      if type(v) == "number" and v > 0 then info.loyalty = v
      elseif type(v) == "string" and v ~= "" then
        info.loyaltyText = v
        -- "Loyalty Level 3 (Submissive)", or the level's name alone ("Rebellious"): the six names in order
        local NAMES = { rebellious = 1, unruly = 2, submissive = 3, dependable = 4, faithful = 5, ["best friend"] = 6 }
        local low = v:lower()
        info.loyalty = tonumber(v:match("(%d+)"))
        if not info.loyalty then
          for word, n in pairs(NAMES) do if low:find(word, 1, true) then info.loyalty = n end end
        end
      end
    end
  end
  local xpFn = GetPetExperience or (C_PetInfo and C_PetInfo.GetPetExperience)
  if xpFn then
    local ok, cur, mx = pcall(xpFn)
    if ok and plain(cur) and plain(mx) and type(cur) == "number" and type(mx) == "number" then info.xp, info.xpMax = cur, mx end
  end
  local okL, lvl = pcall(UnitLevel, "pet")
  if okL and plain(lvl) and type(lvl) == "number" then info.level = lvl end
  local okN, name = pcall(UnitName, "pet")
  if okN and plain(name) and type(name) == "string" then info.name = name end
  -- at your own level the pet gets no more XP, and at loyalty 6 (Best Friend) it is as loyal as it gets:
  -- each part goes away when it is done, the row when both are
  info.maxLevel = info.xpMax == 0 or (info.level ~= nil and info.level >= UnitLevel("player"))
  info.maxLoyalty = info.loyalty ~= nil and info.loyalty >= 6
  -- kept for when the pet is dismissed (per character). While it goes away the game can still say "a pet"
  -- for a moment with nothing readable about it: such a half answer never replaces what we know
  DB.lastPet = DB.lastPet or {}
  local key = UnitName("player") or "?"
  if info.name and (info.loyalty or info.loyaltyText) then
    DB.lastPet[key] = { name = info.name, level = info.level, loyalty = info.loyalty, loyaltyText = info.loyaltyText,
      xp = info.xp, xpMax = info.xpMax, maxLevel = info.maxLevel, maxLoyalty = info.maxLoyalty }
  elseif type(DB.lastPet[key]) == "table" then
    local copy = {}
    for k, v in pairs(DB.lastPet[key]) do copy[k] = v end
    copy.away = true
    return copy
  end
  if info.maxLevel and (info.maxLoyalty or not (info.loyalty or info.loyaltyText)) then return nil end
  return info
end
-- shows or hides the wing (h = the bar's height); the bar itself never changes size for it
INFO.updatePet = function(h)
  local info = DB.petBar ~= false and INFO.petInfo() or nil
  local row = INFO.petRow
  if not info or (info.maxLevel and (info.maxLoyalty or not (info.loyalty or info.loyaltyText))) then row:Hide(); return 0 end
  row:SetAlpha(info.away and 0.55 or 1)
  local frac = (not info.maxLevel and info.xpMax and info.xpMax > 0) and math.min(1, (info.xp or 0) / info.xpMax) or nil
  local okP = not info.away and pcall(SetPortraitTexture, INFO.petIcon, "pet")
  if not okP then INFO.petIcon:SetTexture("Interface\\Icons\\Ability_Hunter_BeastTaming") end
  local mood
  if GetPetHappiness then local okH, m = pcall(GetPetHappiness); if okH and type(m) == "number" then mood = m end end
  local MOOD = { {0.85, 0.35, 0.3}, {1, 0.82, 0.29}, {0.36, 0.85, 0.5} }
  if info.away then mood = nil end
  if mood and MOOD[mood] then INFO.petMood:SetVertexColor(MOOD[mood][1], MOOD[mood][2], MOOD[mood][3]); INFO.petMood:Show() else INFO.petMood:Hide() end
  INFO.petText:SetText((info.name or "Pet") .. (info.level and ("  |cff5c6270" .. info.level .. "|r") or ""))
  INFO.petPct:SetText(frac and (math.floor(frac * 100) .. "%") or "")
  -- loyalty: six dots, gold up to the pet's level, and the level's name beside them
  local showLoyal = info.loyalty and not info.maxLoyalty
  for n, d in ipairs(INFO.petPips) do
    if showLoyal then
      local on = n <= info.loyalty
      d:SetVertexColor(on and 1 or 1, on and 0.82 or 1, on and 0.29 or 1); d:SetAlpha(on and 1 or 0.14); d:Show()
    else d:Hide() end
  end
  local rankName = info.loyaltyText and (info.loyaltyText:match("%((.-)%)") or info.loyaltyText)
  local second = (not info.maxLoyalty) and (rankName or "") or ""
  if second == "" and frac then second = kfmt(info.xp or 0) .. " / " .. kfmt(info.xpMax) .. " XP" end
  INFO.petRank:SetText(second)
  -- places: the name line at the top, the loyalty line under it, the XP line at the bottom
  local pad = 10
  local line1 = h >= 56 and -9 or -6
  local xpH = frac and 6 or 0
  INFO.petIcon:ClearAllPoints(); INFO.petIcon:SetPoint("TOPLEFT", row, "TOPLEFT", pad, line1)
  local y2 = math.floor((h + (-line1) + 18 - xpH) / 2) + 1
  INFO.petPips[1]:ClearAllPoints(); INFO.petPips[1]:SetPoint("LEFT", row, "TOPLEFT", pad + 1, -y2)
  INFO.petRank:ClearAllPoints()
  if showLoyal then INFO.petRank:SetPoint("LEFT", INFO.petPips[6], "RIGHT", 6, 0)
  else INFO.petRank:SetPoint("LEFT", row, "TOPLEFT", pad, -y2) end
  -- as narrow as the text allows: the name line or the loyalty line, whichever is wider
  local w1 = 18 + 6 + (INFO.petText:GetStringWidth() or 60) + (frac and ((INFO.petPct:GetStringWidth() or 24) + 8) or 0)
  local w2 = (showLoyal and (6 * 5 + 5 * 3 + 6) or 0) + (INFO.petRank:GetStringWidth() or 0)
  local w = math.floor(math.max(96, math.min(170, math.max(w1, w2) + pad * 2)))
  row:SetSize(w, h)
  INFO.petPct:ClearAllPoints(); INFO.petPct:SetPoint("RIGHT", row, "TOPRIGHT", -pad, line1 - 9)
  INFO.petBg:ClearAllPoints(); INFO.petBg:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", pad, 7); INFO.petBg:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -pad, 7)
  INFO.petBg:SetShown(frac ~= nil)
  INFO.petFill:SetWidth(math.max(0.01, (w - pad * 2) * (frac or 0)))
  INFO.petFill:SetShown(frac ~= nil and frac > 0)
  row:Show()
  return 0
end
INFO.petRow:SetScript("OnEnter", function(self)
  local info = INFO.petInfo()
  if not info then return end
  GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
  GameTooltip:AddLine(info.name or "Pet", 1, 0.82, 0.3)
  if info.level then GameTooltip:AddLine(T("petLevel"):format(info.level), 0.85, 0.85, 0.85) end
  if info.loyaltyText then GameTooltip:AddLine(info.loyaltyText, 0.85, 0.85, 0.85)
  elseif info.loyalty then GameTooltip:AddLine(T("petLoyalty"):format(info.loyalty), 0.85, 0.85, 0.85) end
  if info.xpMax and info.xpMax > 0 then
    GameTooltip:AddDoubleLine(T("petXP"), commas(info.xp or 0) .. " / " .. commas(info.xpMax), 0.85, 0.85, 0.85, 1, 1, 1)
    if info.level then GameTooltip:AddLine(T("petToNext"):format(commas(info.xpMax - (info.xp or 0)), info.level + 1), 0.6, 0.6, 0.6) end
  end
  GameTooltip:Show()
end)
INFO.petRow:SetScript("OnLeave", function() GameTooltip:Hide() end)

updateBar = function(r, head)
  if not DB.showBar then bar:Hide(); return end
  if UnitLevel("player") >= MAXLVL then
    if DB.repBar == false then bar:Hide(); return end
    if bar._scale ~= DB.barScale then bar._scale = DB.barScale; bar:SetScale(DB.barScale) end
    bar:Show()
    INFO.barWidth(((DB.goldBar or DB.goalBar) and type(GoldETA_API) == "table") and 560 or BW)
    barH = DB.showStats and 60 or 44
    barH = barH + INFO.updatePet(barH)
    if bar._h ~= barH then bar._h = barH; bar:SetHeight(barH) end
    updateRep()
    INFO.goldOnBar()
    return
  end
  if bar._scale ~= DB.barScale then bar._scale = DB.barScale; bar:SetScale(DB.barScale) end
  bar:Show()
  INFO.barWidth(((DB.goldBar or DB.goalBar) and type(GoldETA_API) == "table") and 560 or BW)
  barH = DB.showStats and 60 or 44
  barH = barH + INFO.updatePet(barH)
  if bar._h ~= barH then bar._h = barH; bar:SetHeight(barH) end
  local lvl, xp, mx = UnitLevel("player"), UnitXP("player"), UnitXPMax("player")
  if not mx or mx <= 0 then return end
  bLevel:SetText(T("level") .. " " .. lvl)
  bPct:SetText(math.floor(xp / mx * 100) .. "%")
  bXP:SetText(kfmt(xp) .. " / " .. kfmt(mx) .. " XP")
  local q = math.min(questXP(), mx - xp)
  local rs = math.min(restedXP(), math.max(0, mx - xp - q))
  local c1, c2, c3 = xp / mx, (xp + q) / mx, (xp + q + rs) / mx
  if bar._c1 ~= c1 or bar._c2 ~= c2 or bar._c3 ~= c3 then  -- flyt kun bjaelken naar XP har aendret sig
    local animate = type(bar._c1) == "number" and bar._lvl == lvl and c1 >= bar._c1  -- glid kun fremad paa samme level
    bar._c1, bar._c2, bar._c3 = c1, c2, c3
    INFO.barSet(c1, c2, c3, animate)
  end
  bar._lvl = lvl
  placeChips(bar, barChips, DB.showBuffsBar and activeBuffs() or {}, 12 + (bLevel:GetStringWidth() or 55) + 12, -14, true)
  INFO.goldOnBar()
  if not DB.showStats then hideStats(); return end

  local items = {{"xphShort", kfmt(liveXPh() or (r * 3600)), 0.91, 0.92, 0.94}}
  local spent = levelElapsed(fxbRecord())
  if spent and spent > 0 then items[#items + 1] = {"spent", dur(spent), 0.91, 0.92, 0.94} end
  items[#items + 1] = {"left", dur(timeTo(lvl + 1, r, head)), 0.62, 0.82, 1}
  items[#items + 1] = {"questsShort", "+" .. kfmt(questXP()), 1, 0.82, 0.29, {1, 0.82, 0.29}}
  items[#items + 1] = {"rested", restedPct(mx), 0.75, 0.88, 1, {0.62, 0.82, 1}}
  layoutStats(items)
end

end

-- session: nulstilles ved ny login, ikke ved /reload
local function sess()
  DB.sess = DB.sess or {start = time(), xp = 0, kills = 0, quests = 0, levels = 0}
  return DB.sess
end

bar:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_TOP")
  GameTooltip:AddLine(NAME, 1, 0.82, 0.3)
  if UnitLevel("player") >= MAXLVL then
    local name, st, _, mx, v = INFO.watched()
    if name then
      GameTooltip:AddDoubleLine(name, INFO.standing(st), 0.85, 0.85, 0.85, 0.36, 0.85, 0.5)
      GameTooltip:AddDoubleLine(T("repLeft"), commas(math.max(0, mx - v)), 0.85, 0.85, 0.85, 1, 1, 1)
      local r = INFO.repRate()
      if r and type(st) == "number" and st < 8 then
        GameTooltip:AddDoubleLine(INFO.standing(st + 1), nice(eta((mx - v) / r, nil), 15), 0.85, 0.85, 0.85, 1, 0.82, 0)
      end
      GameTooltip:AddDoubleLine(T("repSess"), "+" .. commas((DB.sess and DB.sess.rep) or 0), 0.85, 0.85, 0.85, 0.36, 0.85, 0.5)
    else
      GameTooltip:AddLine(T("repHint"), 0.85, 0.85, 0.85, true)
    end
    GameTooltip:Show()
    return
  end
  local xp, mx = UnitXP("player"), UnitXPMax("player")
  local left = math.max(0, mx - xp)
  GameTooltip:AddDoubleLine(T("xpLeft"), commas(left), 0.85, 0.85, 0.85, 1, 1, 1)
  if DB.lastKill and DB.lastKill > 0 then
    GameTooltip:AddDoubleLine(T("killsTo"), "~" .. math.max(1, math.ceil(left / DB.lastKill)), 0.85, 0.85, 0.85, 1, 0.6, 0.55)
  end
  local qr = DB.questRewards
  if #qr > 0 then
    local sum = 0
    for _, v in ipairs(qr) do sum = sum + v end
    GameTooltip:AddDoubleLine(T("questsTo"), "~" .. math.max(1, math.ceil(left / (sum / #qr))), 0.85, 0.85, 0.85, 1, 0.82, 0.29)
  end
  local s = sess()
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(T("session"), 1, 0.82, 0.3)
  GameTooltip:AddDoubleLine(T("sessTime"), dur(time() - s.start), 0.85, 0.85, 0.85, 1, 1, 1)
  GameTooltip:AddDoubleLine(T("sessXP"), "+" .. commas(s.xp), 0.85, 0.85, 0.85, 1, 1, 1)
  GameTooltip:AddDoubleLine(T("sessKills"), tostring(s.kills), 0.85, 0.85, 0.85, 1, 1, 1)
  GameTooltip:AddDoubleLine(T("sessQuests"), tostring(s.quests), 0.85, 0.85, 0.85, 1, 1, 1)
  if s.levels > 0 then GameTooltip:AddDoubleLine(T("sessLevels"), "+" .. s.levels, 0.85, 0.85, 0.85, 1, 1, 1) end
  local list = activeBuffs()
  if #list > 0 then
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(T("buffsHead"), 1, 0.82, 0.3)
    if fedLeft() > 0 then GameTooltip:AddDoubleLine(T("foodTip"), dur(fedLeft()), 0.85, 0.85, 0.85, 0.62, 0.82, 1) end
    if bagLeft() > 0 then
      GameTooltip:AddDoubleLine(string.format(T("bagTip"), buffs.bagStacks or 1), dur(bagLeft()), 0.85, 0.85, 0.85, 0.62, 0.82, 1)
    end
  end
  GameTooltip:Show()
end)
bar:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Blizzards egen XP-bar (samme rammer som ForeverXP Bar skjuler)
local BLIZZ_BARS = {"StatusTrackingBarManager", "MainStatusTrackingBarContainer", "MainMenuBarXPBar",
  "MainMenuExpBar", "MainMenuBarExpBar", "MainMenuBarMaxLevelBar", "ReputationWatchBar"}
-- Blizzards bar goeres usynlig (alpha 0, ingen mus) i stedet for at blive skjult. Skjuler man den,
-- viser spillet den igen ved hver XP-opdatering og flytter alle actionbars rundt hver gang.
local function applyBlizz()
  if not DB then return end
  for _, name in ipairs(BLIZZ_BARS) do
    local fr = _G[name]
    if fr and type(fr.SetAlpha) == "function" then
      pcall(function()
        if DB.hideBlizz then
          if fr:GetAlpha() > 0 then fr:SetAlpha(0) end
          if not fr.levelETAHid then
            fr.levelETAHid, fr.levelETAMouse = true, {}
            local function mute(x, depth)
              if x.IsMouseEnabled and x:IsMouseEnabled() then
                fr.levelETAMouse[#fr.levelETAMouse + 1] = x; x:EnableMouse(false)
              end
              if depth < 3 and x.GetChildren then for _, ch in ipairs({x:GetChildren()}) do mute(ch, depth + 1) end end
            end
            mute(fr, 0)
          end
        elseif fr.levelETAHid then
          fr.levelETAHid = nil
          fr:SetAlpha(1)
          for _, x in ipairs(fr.levelETAMouse or {}) do pcall(x.EnableMouse, x, true) end
          fr.levelETAMouse = nil
        end
      end)
    end
  end
end

-- ---------- hvile-bar: sovepose og lejrbaal, som en cast bar under XP-baren ----------
local restUpdate
do
local GOLD_C = {1, 0.82, 0.29}
local restRows = {}
local function restRow(i)
  local r = restRows[i]
  if r then return r end
  r = CreateFrame("Frame", nil, bar); r:SetHeight(30)
  -- samme flade panel som baren, i en lav udgave (top og bund deler hoejden)
  local top = r:CreateTexture(nil, "BACKGROUND"); top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(15)
  top:SetTexture(TEX .. "BarTop"); top:SetTexCoord(0, 920 / 1024, 0, 30 / 64)
  local bot = r:CreateTexture(nil, "BACKGROUND"); bot:SetPoint("BOTTOMLEFT"); bot:SetPoint("BOTTOMRIGHT"); bot:SetHeight(15)
  bot:SetTexture(TEX .. "BarBottom"); bot:SetTexCoord(0, 920 / 1024, 10 / 64, 40 / 64)
  r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(16, 16); r.icon:SetPoint("LEFT", 12, 0)
  r.title = fs(r, F_BOLD, 11); r.title:SetPoint("LEFT", r.icon, "RIGHT", 6, 0); r.title:SetTextColor(0.91, 0.92, 0.94)
  r.pips = {}
  for k = 1, 3 do
    local p = r:CreateTexture(nil, "ARTWORK"); p:SetSize(7, 7); p:SetTexture(TEX .. "Dot"); noSnap(p)
    r.pips[k] = p
  end
  r.right = fs(r, F_BOLD, 11); r.right:SetPoint("RIGHT", -12, 0); r.right:SetJustifyH("RIGHT")
  r.track = r:CreateTexture(nil, "ARTWORK"); r.track:SetHeight(6); r.track:SetColorTexture(1, 1, 1, 0.08)
  r.fill = r:CreateTexture(nil, "OVERLAY"); r.fill:SetHeight(6); r.fill:SetPoint("LEFT", r.track, "LEFT")
  restRows[i] = r
  return r
end
local holder = CreateFrame("Frame", nil, bar); holder:SetSize(1, 1); holder:Hide()
local data, lastCalc = {}, 0
local function calc()
  local now = clock()
  local list = {}
  local nxt, st = nextStackAt()
  if nxt then
    list[#list + 1] = {icon = cozyTex(), title = T("sleepBag"), pips = st, s0 = nxt - 60, s1 = nxt,
      text = function(left) return string.format(T("nextStack"), st + 1, math.ceil(left)) end}
  elseif buffs.bagFullAt and now - buffs.bagFullAt < 4 then
    list[#list + 1] = {icon = cozyTex(), title = T("sleepBag"), pips = 3, done = T("fullRested")}
  end
  if buffs.campEnd and buffs.campEnd > now then
    local d = buffs.campDur or 60
    list[#list + 1] = {icon = campTex(), title = T("campfire"), s0 = buffs.campEnd - d, s1 = buffs.campEnd,
      text = function(left) return string.format(T("campIn"), math.ceil(left)) end}
  elseif buffs.campDoneAt and now - buffs.campDoneAt < 4 then
    list[#list + 1] = {icon = buffs.campBenIcon or campTex(), title = T("campfire"), done = T("campReady")}
  end
  return list
end
local function draw()
  local now = clock()
  for i, it in ipairs(data) do
    local r = restRow(i)
    if r._it ~= it then  -- ny raekke: saet det faste op en gang
      r._it = it
      r.icon:SetTexture(it.icon); r.title:SetText(it.title)
      local x = 12 + 16 + 6 + (r.title:GetStringWidth() or 60) + 10
      for k = 1, 3 do
        local p = r.pips[k]
        p:SetShown(it.pips ~= nil); p:ClearAllPoints(); p:SetPoint("LEFT", x + (k - 1) * 11, 0)
        if (it.pips or 0) >= k then p:SetVertexColor(GOLD_C[1], GOLD_C[2], GOLD_C[3]) else p:SetVertexColor(1, 1, 1, 0.16) end
      end
      r.x0 = x + (it.pips and 3 * 11 + 6 or 0)
      r:ClearAllPoints(); r:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -4 - (i - 1) * 34); r:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -4 - (i - 1) * 34)
      r:Show()
    end
    local frac, txt
    if it.done then
      frac, txt = 1, it.done
      r.right:SetTextColor(GOLD_C[1], GOLD_C[2], GOLD_C[3]); r.fill:SetColorTexture(1, 0.82, 0.29, 0.9)
    else
      local left = math.max(0, it.s1 - now)
      frac, txt = math.min(1, math.max(0, 1 - left / math.max(1, it.s1 - it.s0))), it.text(left)
      r.right:SetTextColor(0.62, 0.82, 1); r.fill:SetColorTexture(0.62, 0.82, 1, 0.92)
    end
    r.right:SetText(txt)
    local tx1 = (r:GetWidth() or 460) - 12 - (r.right:GetStringWidth() or 80) - 12
    local tw = math.max(20, tx1 - r.x0)
    if r._tw ~= tw then r._tw = tw; r.track:ClearAllPoints(); r.track:SetPoint("LEFT", r.x0, 0); r.track:SetWidth(tw) end
    r.fill:SetWidth(math.max(1, tw * frac))
  end
  for i = #data + 1, #restRows do restRows[i]:Hide(); restRows[i]._it = nil end
end
holder:SetScript("OnUpdate", function(_, el)  -- koerer kun mens baren vises (hoejst et par minutter ad gangen)
  lastCalc = lastCalc + el
  if lastCalc >= 0.5 then lastCalc = 0; data = calc(); if #data == 0 then holder:Hide(); draw(); return end end
  draw()
end)
restUpdate = function()
  if not DB or DB.showRest == false or not bar:IsShown() then data = {}; draw(); holder:Hide(); return end
  data = calc(); lastCalc = 0
  if #data > 0 then holder:Show(); draw() else holder:Hide(); draw() end
end
end

-- ---------- advarsel naar en XP-buff er ved at loebe ud ----------
local checkBuffWarnings
do
  local toast = CreateFrame("Button", "LevelETAToast", UIParent)
  toast:SetSize(260, 48); toast:SetPoint("TOP", UIParent, "TOP", 0, -150); toast:SetFrameStrata("HIGH"); toast:Hide()
  skin(toast, "Panel", 520, 1024)
  local icon = toast:CreateTexture(nil, "ARTWORK"); icon:SetSize(26, 26); icon:SetPoint("LEFT", 12, 0)
  local title = fs(toast, F_BOLD, 13); title:SetPoint("TOPLEFT", 48, -9); title:SetTextColor(1, 0.82, 0.29)
  local sub = fs(toast, F_SEMI, 11); sub:SetPoint("TOPLEFT", 48, -27); sub:SetTextColor(0.75, 0.78, 0.84)
  local t = 0
  toast:SetScript("OnClick", function() toast:Hide() end)
  toast:SetScript("OnUpdate", function(self, dt)
    t = t + dt
    local a = t < 0.25 and t / 0.25 or (t > 6 and math.max(0, 1 - (t - 6)) or 1)
    self:SetAlpha(a)
    icon:SetAlpha(0.6 + 0.4 * math.abs(math.sin(t * 3)))
    if t > 7 then self:Hide() end
  end)
  local function show(tex, head, text)
    icon:SetTexture(tex); title:SetText(head); sub:SetText(text)
    t = 0; toast:SetAlpha(0); toast:Show()
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.TELL_MESSAGE) or 3081) end
  end

  local seen, warned = {}, {}
  local function check(key, untilT, soon, tex, prefix)
    local now = clock()
    if untilT and untilT > now then
      seen[key] = untilT
      local left = untilT - now
      if left <= soon and warned[key] ~= untilT then
        warned[key] = untilT
        local txt = left < 60 and (math.ceil(left) .. " " .. T("secShort")) or dur(left)
        show(tex, T(prefix .. "Soon"), string.format(T("leftFmt"), txt))
      end
    elseif seen[key] then
      -- buffen er vaek: advar kun hvis tiden var gaaet, ikke hvis du doede
      if now >= seen[key] - 3 then show(tex, T(prefix .. "Gone"), T(prefix .. "Again")) end
      seen[key] = nil
    end
  end
  checkBuffWarnings = function()
    if not DB.buffWarn then return end
    check("fed", buffs.fedUntil, foodSoon(), foodTex(), "food")
    check("bag", buffs.bagUntil, bagSoon(), bagTex(), "bag")
  end
end

-- ---------- kapløb mod din main: dine level-tider deles mellem dine karakterer (LevelETAAccountDB) ----------
do
  local function myKey() return (UnitName("player") or "") .. "-" .. ((GetRealmName and GetRealmName()) or "") end
  local function chars()
    LevelETAAccountDB = LevelETAAccountDB or {}
    LevelETAAccountDB.chars = LevelETAAccountDB.chars or {}
    return LevelETAAccountDB.chars
  end
  -- gem denne karakters tid pr. level, saa dine andre karakterer kan sammenligne med den
  INFO.saveChar = function()
    if not DB then return end
    local d = {}
    for _, x in ipairs(mergedHistory(fxbRecord())) do d[x.L] = math.floor(x.d) end
    local class = UnitClass and select(2, UnitClass("player")) or nil
    chars()[myKey()] = {name = UnitName("player"), class = class, lvl = UnitLevel("player"), d = d}
  end
  -- sammenlign med din hoejeste karakter over de levels I begge har tider for.
  -- lvl < 60: hvor du er nu (el sekunder inde i levelet, frac af levelets XP). lvl = 60: hele vejen til 60.
  INFO.race = function(lvl, el, frac)
    if DB.showRace == false then return nil end
    local my, me = {}, myKey()
    for _, x in ipairs(mergedHistory(fxbRecord())) do my[x.L] = x.d end
    local best
    for key, c in pairs(chars()) do
      local ok = key ~= me and type(c) == "table" and type(c.d) == "table"
      if ok then
        if lvl < MAXLVL then ok = (c.lvl or 0) > lvl and c.d[lvl] ~= nil else ok = (c.lvl or 0) >= MAXLVL end
      end
      if ok then
        local L, a, b = lvl - 1, 0, 0
        while L >= 1 and my[L] and c.d[L] do a, b, L = a + my[L], b + c.d[L], L - 1 end
        local from, span = L + 1, lvl - 1 - L
        if span >= 1 or lvl < MAXLVL then
          local mine, theirs = a + (el or 0), b + (frac or 0) * (c.d[lvl] or 0)
          local cand = {c = c, diff = mine - theirs, from = from, span = span}
          if not best or (c.lvl or 0) > (best.c.lvl or 0) or ((c.lvl or 0) == (best.c.lvl or 0) and span > best.span) then best = cand end
        end
      end
    end
    if not best then return nil end
    local c = best.c
    local nm = c.name or "?"
    local col = c.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
    if col and col.colorStr then nm = "|c" .. col.colorStr .. nm .. "|r" end
    local title = best.from > 1 and string.format(T("vsFrom"), nm, best.from) or string.format(T("vsFmt"), nm)
    local d, v = best.diff, nil
    if math.abs(d) < 60 then v = "|cffe8eaf0" .. T("even") .. "|r"
    elseif d < 0 then v = "|cff5cd97f" .. string.format(T(lvl < MAXLVL and "ahead" or "faster"), dur(-d)) .. "|r"
    else v = "|cffff9a4a" .. string.format(T(lvl < MAXLVL and "behind" or "slower"), dur(d)) .. "|r" end
    return title, v
  end
end

-- de tre faste raekker
local function mainRows(y)
  local lvl = UnitLevel("player")
  if lvl >= MAXLVL then
    if DB.showRecap == false then
      local rt, rv = INFO.race(MAXLVL, 0, 0)  -- kapløbet har sin egen knap
      if rt then return setRow(rows[1], y, rt, rv, nil, true) end
      return y
    end
    -- level 60 recap: hvornaar du naaede det, spilletiden dertil og dit langsomste level
    local function long(sec)
      sec = math.floor(sec)
      if sec < 86400 then return dur(sec) end
      return string.format(T("dh"), math.floor(sec / 86400), math.floor(sec % 86400 / 3600))
    end
    local hist = mergedHistory(fxbRecord())
    local total, n, slow = 0, 0, nil
    for _, x in ipairs(hist) do
      total, n = total + x.d, n + 1
      if not x.approx and (not slow or x.d > slow.d) then slow = x end
    end
    local played = type(DB.ptimes[MAXLVL]) == "number" and DB.ptimes[MAXLVL] or nil
    local list = {}
    list[#list + 1] = {T("recap60"), DB.ding60 and ("|cffffd24a" .. nice(DB.ding60) .. "|r") or ("|cffffd24a" .. T("done") .. "|r")}
    if played then list[#list + 1] = {T("played60"), "|cff9fd0ff" .. long(played) .. "|r"}
    elseif n >= MAXLVL - 1 then list[#list + 1] = {T("played60"), "|cff9fd0ff" .. long(total) .. "|r"} end
    if slow then  -- hurtigste level er altid et af de foerste, saa kun det langsomste vises
      list[#list + 1] = {T("slowest"), string.format("|cff5c6270%s %d|r  |cffe8eaf0%s|r", T("level"), slow.L, dur(slow.d))}
    end
    local rt, rv = INFO.race(MAXLVL, 0, 0)
    if rt then list[#list + 1] = {rt, rv} end
    while #rows < #list do rows[#rows + 1] = newRow() end
    for i, it in ipairs(list) do y = setRow(rows[i], y, it[1], it[2], nil, i == #list) end
    return y
  end

  local r, est = shortRate()
  local rL = longRate(r, est)
  local head = headStart(r)
  local list = {}

  -- level ved sengetid, med bjaelke for hvor langt inde i levelet
  if DB.showToday and DB.schedule and DB.sleepStart ~= DB.sleepEnd then
    local d = date("*t")
    local nowMin = d.hour * 60 + d.min
    d.hour, d.min, d.sec = math.floor(DB.sleepStart / 60), DB.sleepStart % 60, 0
    local bt, key = time(d), "today"
    if nowMin >= DB.sleepStart then bt, key = bt + 86400, "tomorrow" end
    local at = levelAfter(playableUntil(bt), r, head)
    if at >= MAXLVL then
      list[#list + 1] = {string.format(T(key), hhmm(DB.sleepStart)), "|cff9fd0ff" .. T("level") .. " 60|r"}
    else
      local p = at % 1
      list[#list + 1] = {string.format(T(key), hhmm(DB.sleepStart)),
        string.format("|cff9fd0ff%s %d|r  |cff5c6270%d%%|r", T("level"), math.floor(at), math.floor(p * 100)), p}
    end
  end
  -- naeste tiende level og level 60
  local mile = (math.floor(lvl / 10) + 1) * 10
  if DB.showNext and mile < MAXLVL then
    list[#list + 1] = {T("level") .. " " .. mile, "|cffe8eaf0" .. nice(eta(timeTo(mile, rL, head), rL), 15) .. "|r"}
  end
  if DB.show60 then
    list[#list + 1] = {T("level") .. " 60", "|cffffd24a" .. nice(eta(timeTo(MAXLVL, rL, head), rL), 30) .. "|r"}
  end

  local mx = UnitXPMax("player")
  local rt, rv = INFO.race(lvl, levelElapsed(fxbRecord()), (mx and mx > 0) and UnitXP("player") / mx or 0)
  if rt then list[#list + 1] = {rt, rv} end
  while #rows < #list do rows[#rows + 1] = newRow() end
  for i, it in ipairs(list) do y = setRow(rows[i], y, it[1], it[2], it[3], i == #list) end
  return y, r, head, rL
end

-- ---------- sektioner fra andre addons (fx GoldETA), mellem ETA-raekkerne og level-tiderne ----------
local sections = {}
local function drawSections(y)
  for _, sec in ipairs(sections) do
    if not sec.frame then
      sec.frame = CreateFrame("Frame", nil, f)
      sec.frame:SetHeight(1)
      sec.frame:SetPoint("TOPLEFT", 14, y); sec.frame:SetPoint("TOPRIGHT", -14, y)
      pcall(sec.build, sec.frame, W - 28)
    end
    local ok, h = pcall(sec.height)
    h = (ok and type(h) == "number") and h or 0
    if DB.hideSec and DB.hideSec[sec.id] then h = 0 end  -- slaaet fra i LevelETA's indstillinger
    if h > 0 then
      if sec._y ~= y or sec._h ~= h then
        sec._y, sec._h = y, h
        sec.frame:ClearAllPoints(); sec.frame:SetPoint("TOPLEFT", 14, y); sec.frame:SetPoint("TOPRIGHT", -14, y)
        sec.frame:SetHeight(h)
      end
      sec.frame:Show()
      y = y - h
    else
      sec.frame:Hide()
    end
  end
  return y
end

local function refresh()
  if not DB then return end
  local t0 = debugprofilestop and debugprofilestop()
  INFO.mh, INFO.mhOn = nil, true  -- historikken regnes kun ud en gang pr. refresh
  if buffsDirty then scanBuffs() end
  local r, head, rL
  if DB.hidden then
    f:Hide()  -- vinduet er slaaet fra: spring alt arbejdet for det over
  else
    if f._scale ~= DB.scale then f._scale = DB.scale; f:SetScale(DB.scale) end
    for _, c in ipairs(rows) do c._keep = false end
    local y
    y, r, head, rL = mainRows(-44)
    for _, c in ipairs(rows) do if not c._keep then c:Hide() end end
    local list = DB.showBuffsWin and activeBuffs() or {}
    if #list > 0 then
      placeChips(f, winChips, list, 14, y - 12); y = y - 22
    else
      placeChips(f, winChips, list, 0, 0)
    end
    y = drawSections(y)
    if DB.showTimes then y = drawTimes(y) else hideTimes() end
    if f._h ~= y then f._h = y; f:SetHeight(-y + 10) end
    f:SetShown(y < -44)  -- intet at vise: skjul vinduet helt
  end
  if LevelETAMinimapButton then LevelETAMinimapButton:SetShown(DB.showMinimap) end
  local est
  if not r then r, est = shortRate() end
  head = head or headStart(r)
  INFO.r = r
  updateBar(r, head)
  if DB.hideBlizz then applyBlizz() end  -- billigt: saetter kun alpha igen, hvis spillet har aendret den
  restUpdate()
  INFO.mh, INFO.mhOn = nil, false
  if t0 then  -- egen maaling til /lp perf
    local ms = debugprofilestop() - t0
    INFO.pN, INFO.pSum = (INFO.pN or 0) + 1, (INFO.pSum or 0) + ms
    if ms > (INFO.pMax or 0) then INFO.pMax = ms end
  end
end

-- ---------- guld: gemmes kun i baggrunden til GoldETA (vises ikke i LevelETA) ----------
-- samples = {{p = spilletid, c = kobber, k = "in" | "repair" | "flight" | "out"}}, kun de sidste ca. 3 timers spil.
-- Udgifter hos en vendor taeller som "repair", hos en flight master som "flight" (GoldETA traekker kun dem fra tempoet).
local goldTrack
do
  local lastMoney, merchantUntil, taxiUntil = nil, 0, 0
  local KEEP = 10800
  goldTrack = function(kind, a1)
    if not DB or not GetMoney then return end
    local g = DB.gold
    if type(g) ~= "table" or g.v ~= 2 then g = {v = 2, s = {}, lvl = {}, life = {p0 = DB.play, c = 0}}; DB.gold = g end
    local now = clock()
    if kind == "merchant" then merchantUntil = a1 and math.huge or now + 1.5; return end
    if kind == "taxi" then taxiUntil = a1 and math.huge or now + 3; return end
    local m = GetMoney()
    if kind == "world" then lastMoney = m; return end
    if kind == "level" then
      if type(a1) == "number" and not g.lvl[a1] then g.lvl[a1] = m end
      lastMoney = m; return
    end
    if not lastMoney then lastMoney = m; return end
    local d = m - lastMoney
    lastMoney = m
    if d == 0 then return end
    local k = d > 0 and "in" or (now < taxiUntil and "flight") or (now < merchantUntil and "repair") or "out"
    local c, p = math.abs(d), math.floor(DB.play)
    local s = g.s
    local last = s[#s]
    if last and last.k == k and p - last.p < 60 then last.c = last.c + c  -- samme slags inden for et minut: en raekke
    else s[#s + 1] = {p = p, c = c, k = k} end
    while s[1] and s[1].p < p - KEEP do table.remove(s, 1) end
    if k == "in" then g.life.c = g.life.c + c
    elseif k == "repair" or k == "flight" then g.life.c = g.life.c - c end
  end
end

-- ---------- API til andre addons (fx GoldETA) ----------
do
  local pending = false
  LevelETA_API = {
    version = 2,
    -- guld-historik LevelETA har gemt i baggrunden (ogsaa foer GoldETA blev installeret), i GoldETA's format:
    -- {version = 1, play, samples = {{p, c, k}}, life = {p, c}, perLevel = {[level] = kobber}}
    GetGoldHistory = function()
      if not DB then return nil end
      local g = (type(DB.gold) == "table" and DB.gold.v == 2) and DB.gold or nil
      if not g then return {version = 1, play = DB.play, samples = {}, life = {p = 0, c = 0}, perLevel = {}} end
      return {version = 1, play = DB.play, samples = g.s,
        life = {p = math.floor(math.max(0, DB.play - (g.life.p0 or DB.play))), c = g.life.c}, perLevel = g.lvl}
    end,
    -- klokkeslaet (unix-tid) hvor du naar et level, med dine spilletider. nil hvis du allerede er der
    GetLevelETA = function(level)
      if not DB or type(level) ~= "number" or UnitLevel("player") >= level then return nil end
      local rL = longRate()
      local head = headStart(rL)
      local p = timeTo(level, rL, head)
      return eta(p, rL), p
    end,
    -- klokkeslaet efter playSec sekunders spil, med dine spilletider og pauser
    PlayETA = function(playSec)
      if not DB or type(playSec) ~= "number" then return nil end
      return eta(playSec, nil)
    end,
    -- en anden addon kan vise en sektion i vinduet: build(frame, width) kaldes een gang, height() ved hver opdatering
    RegisterSection = function(id, build, height)
      for _, sec in ipairs(sections) do if sec.id == id then return end end
      sections[#sections + 1] = {id = id, build = build, height = height}
      if DB then LevelETA_API.Refresh() end
    end,
    -- tegn vinduet igen lidt efter (samles, saa mange kald giver een opdatering)
    Refresh = function()
      if pending then return end
      pending = true
      local function run() pending = false; refresh() end
      if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
    end,
  }
end

-- indstillinger og maal-vindue i egen blok (Lua tillader kun 200 lokale variabler i filen)
local S, controls, toggleSettings, toggleWindow
do
-- ---------- indstillinger ----------
local SW, COL = 520, 260
S = CreateFrame("Frame", "LevelETASettings", UIParent)
S:SetSize(SW, 498); S:SetPoint("CENTER"); S:SetFrameStrata("HIGH"); S:Hide()
lift(S)
skin(S, "Wide", 1040, 2048)
movable(S, function() return true end)
S:SetScript("OnDragStop", S.StopMovingOrSizing)
tinsert(UISpecialFrames, "LevelETASettings")  -- Esc lukker
local sTitle = header(S)
label(sTitle, "settings")

local closeX = CreateFrame("Button", nil, S)
closeX:SetSize(20, 20); closeX:SetPoint("TOPRIGHT", -10, -10)
local closeT = fs(closeX, F_BOLD, 16); closeT:SetPoint("CENTER"); closeT:SetText("×"); closeT:SetTextColor(0.55, 0.58, 0.64)
closeX:SetScript("OnEnter", function() closeT:SetTextColor(1, 1, 1) end)
closeX:SetScript("OnLeave", function() closeT:SetTextColor(0.55, 0.58, 0.64) end)
closeX:SetScript("OnClick", function() S:Hide() end)

controls = {}
local colX = 0
local host, hostControls = S, controls  -- hvilket vindue byggeklodserne tegner paa

local function section(y, key)
  local t = fs(host, F_BOLD, 11); t:SetPoint("TOPLEFT", colX + 18, y); t:SetTextColor(1, 0.82, 0.4)
  label(t, key)
end

local function toggle(y, lkey, get, set)
  local c = CreateFrame("CheckButton", nil, host)
  c:SetSize(32, 18); c:SetPoint("TOPRIGHT", host, "TOPLEFT", colX + COL - 18, y)
  local off = c:CreateTexture(nil, "ARTWORK"); off:SetAllPoints(); off:SetTexture(TEX .. "ToggleOff"); off:SetTexCoord(0, 1, 0, 36 / 64)
  local on = c:CreateTexture(nil, "ARTWORK"); on:SetAllPoints(); on:SetTexture(TEX .. "ToggleOn"); on:SetTexCoord(0, 1, 0, 36 / 64)
  local t = fs(host, F_SEMI, 12); t:SetPoint("TOPLEFT", colX + 18, y - 2); t:SetTextColor(0.85, 0.87, 0.92)
  label(t, lkey)
  local function show() local v = get(); on:SetShown(v); off:SetShown(not v) end
  c:SetScript("OnClick", function() set(not get()); show(); refresh() end)
  c.load = show
  hostControls[#hostControls + 1] = c
end

local function slider(y, lkey, minV, maxV, step, get, set, fmt)
  local t = fs(host, F_SEMI, 12); t:SetPoint("TOPLEFT", colX + 18, y); t:SetTextColor(0.85, 0.87, 0.92)
  label(t, lkey)
  local val = fs(host, F_BOLD, 12); val:SetPoint("TOPRIGHT", host, "TOPLEFT", colX + COL - 18, y); val:SetTextColor(1, 0.82, 0.4)
  local tw = COL - 36
  local s = CreateFrame("Slider", nil, host)
  s:SetOrientation("HORIZONTAL")
  s:SetSize(tw, 16); s:SetPoint("TOPLEFT", colX + 18, y - 18)
  local track = s:CreateTexture(nil, "BACKGROUND")
  track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(3); track:SetColorTexture(1, 1, 1, 0.12)
  local fill = s:CreateTexture(nil, "ARTWORK")
  fill:SetPoint("LEFT"); fill:SetHeight(3); fill:SetColorTexture(1, 0.8, 0.35, 0.9)
  s:SetThumbTexture(TEX .. "Thumb")
  local thumb = s:GetThumbTexture(); if thumb then thumb:SetSize(16, 16) end
  s:SetMinMaxValues(minV, maxV); s:SetValueStep(step)
  if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
  s:EnableMouseWheel(true)
  s:SetScript("OnMouseWheel", function(self, d)
    self:SetValue(math.max(minV, math.min(maxV, self:GetValue() + d * step)))
  end)
  local function paint(v)
    val:SetText(fmt(v))
    fill:SetWidth(math.max(1, tw * (v - minV) / (maxV - minV)))
  end
  s:SetScript("OnValueChanged", function(self, v)
    v = math.floor(v / step + 0.5) * step
    paint(v)
    if self.loading then return end
    set(v); refresh()
  end)
  s.load = function() s.loading = true; s:SetValue(get()); paint(get()); s.loading = false end
  hostControls[#hostControls + 1] = s
end

local function pill(text, w)
  local b = CreateFrame("Button", nil, host)
  b:SetSize(w, 24)
  local bg = b:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetTexture(TEX .. "Pill"); bg:SetTexCoord(0, 240 / 256, 0, 48 / 64)
  b.bg = bg
  b.text = fs(b, F_SEMI, 12); b.text:SetPoint("CENTER"); b.text:SetTextColor(0.85, 0.87, 0.92)
  b:SetScript("OnEnter", function() b.text:SetTextColor(1, 0.82, 0.4) end)
  b:SetScript("OnLeave", function() b.text:SetTextColor(0.85, 0.87, 0.92) end)
  return b
end

local clockFmt = function(v) return hhmm(v) end

-- faner: Vindue, XP-bar, Spilletid
local TABS = {"tabWindow", "tabBar", "tabTime"}
local pages, tabBtns = {}, {}
local function paintTabs()
  for k, b in ipairs(tabBtns) do
    local on = k == (DB and DB.tab or 1)
    b.text:SetTextColor(on and 1 or 0.55, on and 0.82 or 0.58, on and 0.4 or 0.64)
    b.bg:SetAlpha(on and 1 or 0.45)
  end
end
local function showTab(i)
  DB.tab = i
  for k, p in ipairs(pages) do p:SetShown(k == i) end
  paintTabs()
end
local TBW = (SW - 36 - 16) / 3
for i, key in ipairs(TABS) do
  local b = pill("", TBW); b:SetPoint("TOPLEFT", 18 + (i - 1) * (TBW + 8), -48); label(b.text, key)
  b:SetScript("OnClick", function() showTab(i) end)
  b:SetScript("OnLeave", paintTabs)
  tabBtns[i] = b
  local pg = CreateFrame("Frame", nil, S); pg:SetAllPoints(S); pg:Hide()
  pages[i] = pg
end
local pctFmt = function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end

-- fane 1: vinduet
host = pages[1]
colX = 0
section(-92, "winSec")
toggle(-114, "showWin", function() return not DB.hidden end, function(v) DB.hidden = not v; f:SetShown(v) end)
toggle(-142, "lock", function() return DB.locked end, function(v) DB.locked = v end)
toggle(-170, "showMinimap", function() return DB.showMinimap end, function(v) DB.showMinimap = v end)
slider(-202, "size", 0.6, 2.0, 0.05, function() return DB.scale end, function(v) DB.scale = v end, pctFmt)
section(-236, "goldHead")
toggle(-258, "showGold", function() return not (DB.hideSec and DB.hideSec.GoldETA) end,
  function(v) DB.hideSec = DB.hideSec or {}; DB.hideSec.GoldETA = (not v) or nil end)
section(-292, "maxHead")
toggle(-314, "showRecap", function() return DB.showRecap ~= false end, function(v) DB.showRecap = v end)
colX = COL
section(-92, "rowsSec")
toggle(-114, "showToday", function() return DB.showToday end, function(v) DB.showToday = v end)
toggle(-142, "showNext", function() return DB.showNext end, function(v) DB.showNext = v end)
toggle(-170, "show60", function() return DB.show60 end, function(v) DB.show60 = v end)
toggle(-198, "showBuffsWin", function() return DB.showBuffsWin end, function(v) DB.showBuffsWin = v end)
toggle(-226, "showRace", function() return DB.showRace ~= false end, function(v) DB.showRace = v end)
section(-264, "timesHead")
toggle(-286, "showTimes", function() return DB.showTimes end, function(v) DB.showTimes = v end)
slider(-318, "timesCount", 3, 30, 1, function() return DB.timesCount end, function(v) DB.timesCount = v end,
  function(v) return tostring(v) end)

-- fane 2: XP-bar
host = pages[2]
colX = 0
section(-92, "barHead")
toggle(-114, "showBar", function() return DB.showBar end, function(v) DB.showBar = v end)
toggle(-142, "hideBlizz", function() return DB.hideBlizz end, function(v) DB.hideBlizz = v; applyBlizz() end)
slider(-174, "barSize", 0.6, 2.0, 0.05, function() return DB.barScale end, function(v) DB.barScale = v end, pctFmt)
section(-226, "warnSec")
toggle(-248, "buffWarn", function() return DB.buffWarn end, function(v) DB.buffWarn = v end)
slider(-280, "foodWarn", 5, 120, 5, function() return DB.foodWarn end, function(v) DB.foodWarn = v end,
  function(v) return v .. " " .. T("secShort") end)
slider(-326, "bagWarn", 1, 30, 1, function() return DB.bagWarn end, function(v) DB.bagWarn = v end,
  function(v) return v .. " " .. T("min") end)
colX = COL
section(-92, "onBar")
toggle(-114, "showStats", function() return DB.showStats end, function(v) DB.showStats = v end)
toggle(-142, "showBuffsBar", function() return DB.showBuffsBar end, function(v) DB.showBuffsBar = v end)
toggle(-170, "showRest", function() return DB.showRest end, function(v) DB.showRest = v end)
toggle(-198, "repBar", function() return DB.repBar ~= false end, function(v) DB.repBar = v end)
toggle(-226, "goldBar", function() return DB.goldBar == true end, function(v) DB.goldBar = v end)
toggle(-254, "goalBar", function() return DB.goalBar == true end, function(v) DB.goalBar = v end)
toggle(-282, "barAnim", function() return DB.barAnim ~= false end, function(v) DB.barAnim = v end)
toggle(-310, "petBar", function() return DB.petBar ~= false end, function(v) DB.petBar = v end)

-- fane 3: spilletid, quests og rested
host = pages[3]
colX = 0
section(-92, "rhythm")
toggle(-114, "useRhythm", function() return DB.schedule end, function(v) DB.schedule = v end)
slider(-146, "wake", 0, 1410, 30, function() return DB.sleepEnd end, function(v) DB.sleepEnd = v end, clockFmt)
slider(-192, "bed", 0, 1410, 30, function() return DB.sleepStart end, function(v) DB.sleepStart = v end, clockFmt)
slider(-238, "breakAt", 0, 1410, 30, function() return DB.breakStart end, function(v) DB.breakStart = v end, clockFmt)
slider(-284, "breakLen", 0, 180, 15, function() return DB.breakLen end, function(v) DB.breakLen = v end,
  function(v) return v == 0 and T("none") or (v .. " " .. T("min")) end)
colX = COL
section(-92, "questSec")
slider(-116, "qBuf", 0, 100, 5, function() return DB.questBuffer end, function(v) DB.questBuffer = v end,
  function(v) return string.format("-%d%%", v) end)
toggle(-162, "inn", function() return DB.inn end, function(v) DB.inn = v end)
host = S

-- info: virker alene og sammen med ForeverXP Bar
local infoLine = S:CreateTexture(nil, "ARTWORK")
infoLine:SetPoint("TOPLEFT", 18, -378); infoLine:SetPoint("TOPRIGHT", -18, -378); infoLine:SetHeight(1)
infoLine:SetColorTexture(1, 1, 1, 0); infoLine:Hide()  -- ingen streg over info-teksten
local infoText = fs(S, F_SEMI, 11); infoText:SetPoint("TOPLEFT", 18, -390); infoText:SetTextColor(0.55, 0.58, 0.64)
label(infoText, "standalone")
local fxbDot = S:CreateTexture(nil, "ARTWORK")
fxbDot:SetSize(7, 7); fxbDot:SetPoint("TOPLEFT", 19, -410); fxbDot:SetTexture(TEX .. "Dot"); noSnap(fxbDot)
local fxbText = fs(S, F_SEMI, 11); fxbText:SetPoint("TOPLEFT", 32, -408)
local goldDot = S:CreateTexture(nil, "ARTWORK")
goldDot:SetSize(7, 7); goldDot:SetPoint("TOPLEFT", 19, -426); goldDot:SetTexture(TEX .. "Dot"); noSnap(goldDot)
local goldText = fs(S, F_SEMI, 11); goldText:SetPoint("TOPLEFT", 32, -424)

-- knapper i bunden
local langBtn = pill("", 140); langBtn:SetPoint("BOTTOMLEFT", 18, 16); label(langBtn.text, "language")
langBtn:SetScript("OnClick", function()
  DB.lang = (DB.lang == "da") and "en" or "da"
  updateLabels(); refresh()
  for _, c in ipairs(controls) do c.load() end
end)
local resetBtn = pill("", 130); resetBtn:SetPoint("LEFT", langBtn, "RIGHT", 10, 0); label(resetBtn.text, "reset")
resetBtn:SetScript("OnClick", function()
  DB.samples = {}; DB.sessionStart = DB.play; DB.eS = nil; DB.eL = nil; refresh()
end)
local doneBtn = pill("", 100); doneBtn:SetPoint("BOTTOMRIGHT", -18, 16); label(doneBtn.text, "close")
doneBtn:SetScript("OnClick", function() S:Hide() end)

S:SetScript("OnShow", function()
  -- kun et saet indstillinger ad gangen: GoldETA's lukkes, naar LevelETA's aabnes
  if type(GoldETASettings) == "table" and GoldETASettings.IsShown and GoldETASettings:IsShown() then GoldETASettings:Hide() end
  updateLabels()
  if fxbRecord() then
    fxbDot:SetVertexColor(0.36, 1, 0.48); fxbText:SetText(T("fxbFound")); fxbText:SetTextColor(0.85, 0.87, 0.92)
  else
    fxbDot:SetVertexColor(0.54, 0.56, 0.6); fxbText:SetText(T("fxbMissing")); fxbText:SetTextColor(0.55, 0.58, 0.64)
  end
  local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
  local okG, hasG = pcall(loaded or function() end, "GoldETA")
  if okG and hasG then
    goldDot:SetVertexColor(0.36, 1, 0.48); goldText:SetText(T("goldFound")); goldText:SetTextColor(0.85, 0.87, 0.92)
  else
    goldDot:SetVertexColor(0.54, 0.56, 0.6); goldText:SetText(T("goldMissing")); goldText:SetTextColor(0.55, 0.58, 0.64)
  end
  for _, c in ipairs(controls) do c.load() end
  showTab(DB.tab or 1)
end)

toggleSettings = function() S:SetShown(not S:IsShown()) end
toggleWindow = function()
  DB.hidden = f:IsShown()
  f:SetShown(not DB.hidden)
  if not DB.hidden then refresh() end
  if S:IsShown() then for _, c in ipairs(controls) do c.load() end end
end
end

-- ---------- minimap-knap ----------
local mmb = CreateFrame("Button", "LevelETAMinimapButton", Minimap)
mmb:SetSize(31, 31); mmb:SetFrameStrata("MEDIUM"); mmb:SetFrameLevel(8)
mmb:RegisterForClicks("LeftButtonUp", "RightButtonUp"); mmb:RegisterForDrag("LeftButton")
mmb:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local mmBg = mmb:CreateTexture(nil, "BACKGROUND")
mmBg:SetSize(20, 20); mmBg:SetPoint("TOPLEFT", 7, -5); mmBg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
local mmIcon = mmb:CreateTexture(nil, "ARTWORK")
mmIcon:SetSize(21, 21); mmIcon:SetPoint("TOPLEFT", 5, -5); mmIcon:SetTexture(LOGO)
local mmBorder = mmb:CreateTexture(nil, "OVERLAY")
mmBorder:SetSize(53, 53); mmBorder:SetPoint("TOPLEFT"); mmBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
-- look like a LibDBIcon button: centred like the others in minimap bags, and skins such as
-- DarkMode (which dress every "LibDBIcon10_" button, ring included) dress this one too
mmBg:ClearAllPoints(); mmIcon:ClearAllPoints(); mmBorder:ClearAllPoints(); mmBorder:SetPoint("TOPLEFT")
if AddonCompartmentFrame then
  mmBorder:SetSize(50, 50); mmBg:SetSize(24, 24); mmBg:SetPoint("CENTER"); mmIcon:SetSize(18, 18); mmIcon:SetPoint("CENTER")
else
  mmBorder:SetSize(53, 53); mmBg:SetSize(20, 20); mmBg:SetPoint("TOPLEFT", 7, -5); mmIcon:SetSize(17, 17); mmIcon:SetPoint("TOPLEFT", 7, -6)
end
if _G["LibDBIcon10_LevelETA"] == nil then _G["LibDBIcon10_LevelETA"] = mmb end

local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
local function placeButton()
  local a = math.rad(DB.mmAngle)
  local rad = (Minimap:GetWidth() / 2) + 5
  mmb:ClearAllPoints()
  mmb:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * rad, math.sin(a) * rad)
end
mmb:SetScript("OnDragStart", function(self)
  self:SetScript("OnUpdate", function()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local sc = Minimap:GetEffectiveScale()
    DB.mmAngle = math.deg(atan2(py / sc - my, px / sc - mx))
    placeButton()
  end)
end)
mmb:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
mmb:SetScript("OnClick", function(_, btn) if btn == "RightButton" then toggleSettings() else toggleWindow() end end)
mmb:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:AddLine(NAME, 1, 0.82, 0.3)
  if UnitLevel("player") < MAXLVL then
    local rL = longRate()
    local head = headStart(rL)
    GameTooltip:AddDoubleLine(T("level") .. " 60", nice(eta(timeTo(MAXLVL, rL, head), rL), 30), 0.85, 0.85, 0.85, 1, 0.82, 0)
  end
  if fedLeft() > 0 then GameTooltip:AddDoubleLine(T("foodTip"), dur(fedLeft()), 0.85, 0.85, 0.85, 0.62, 0.82, 1) end
  if bagLeft() > 0 then
    GameTooltip:AddDoubleLine(string.format(T("bagTip"), buffs.bagStacks or 1), dur(bagLeft()), 0.85, 0.85, 0.85, 0.62, 0.82, 1)
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(T("tipLeft"), 0.6, 0.6, 0.6)
  GameTooltip:AddLine(T("tipRight"), 0.6, 0.6, 0.6)
  GameTooltip:Show()
end)
mmb:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- ---------- /played (skjult i chatten) ----------
local wantPlayed = false
local function requestPlayed()
  if not RequestTimePlayed then return end
  wantPlayed = true
  RequestTimePlayed()
end
if ChatFrame_DisplayTimePlayed then
  local orig = ChatFrame_DisplayTimePlayed
  ChatFrame_DisplayTimePlayed = function(...)
    if wantPlayed then return end  -- vores egen forespoergsel: ingen besked i chatten
    return orig(...)
  end
end

-- ---------- events ----------
local lastXP, lastMax, lastLevel, lastEx
local acc = 0
-- buffs og rested vises med det samme: samles op og opdateres en gang lidt efter (flere beskeder paa en gang = en opdatering)
local soonPending = false
local function buffKey() return tostring(buffs.fedUntil) .. tostring(buffs.bagUntil) .. tostring(buffs.bagStacks) .. tostring(buffs.campEnd) .. tostring(buffs.campBen) end
local function updateSoon(checkBuffs)
  if soonPending then return end
  soonPending = true
  local function run()
    soonPending = false
    if not DB then return end
    if checkBuffs then
      local before = buffKey()
      scanBuffs()
      if buffKey() == before then return end  -- intet nyt: intet at tegne
    end
    refresh()
  end
  if C_Timer and C_Timer.After then C_Timer.After(0.2, run) else run() end
end

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_XP_UPDATE")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:RegisterEvent("UPDATE_EXHAUSTION")
f:RegisterEvent("PLAYER_UPDATE_RESTING")
f:RegisterEvent("PLAYER_MONEY")
pcall(f.RegisterEvent, f, "UPDATE_FACTION")
for _, ev in ipairs({"MERCHANT_SHOW", "MERCHANT_CLOSED", "TAXIMAP_OPENED", "TAXIMAP_CLOSED"}) do pcall(f.RegisterEvent, f, ev) end
if f.RegisterUnitEvent then f:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player") else f:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED") end
f:RegisterEvent("TIME_PLAYED_MSG")
f:RegisterEvent("PLAYER_LOGOUT")
if f.RegisterUnitEvent then f:RegisterUnitEvent("UNIT_AURA", "player") else f:RegisterEvent("UNIT_AURA") end
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("PLAYER_DEAD")
f:RegisterEvent("QUEST_TURNED_IN")
f:RegisterEvent("CHAT_MSG_COMBAT_XP_GAIN")
-- hunter: the pet's XP and loyalty, and the pet coming or going (the bar redraws; LevelETA's own frame)
do
  local pf = CreateFrame("Frame")
  for _, ev in ipairs({"UNIT_PET", "UNIT_PET_EXPERIENCE", "PET_UI_UPDATE", "UNIT_HAPPINESS"}) do pcall(pf.RegisterEvent, pf, ev) end
  pf:SetScript("OnEvent", function()
    if DB and INFO.r and updateBar then updateBar(INFO.r, headStart(INFO.r)) end
  end)
end
-- XP fra et kill staar i chatten: "<mob> dies, you gain N experience." (bygget af spillets egen tekst)
local killPattern
local function killXP(msg)
  if type(msg) ~= "string" then return nil end
  if issecretvalue then
    local ok, secret = pcall(issecretvalue, msg)
    if not ok or secret then return nil end
  end
  if killPattern == nil then
    killPattern = false
    local g = _G.COMBATLOG_XPGAIN_FIRSTPERSON
    if type(g) == "string" and g:find("%%d") then
      local p = g:gsub("%%s", "\1"):gsub("%%d", "\2")
      p = p:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
      p = p:gsub("\1", ".-"):gsub("\2", "(%%d+)")
      killPattern = "^" .. p
    end
  end
  local ok, n = pcall(function() return killPattern and msg:match(killPattern) end)
  return ok and tonumber(n) or nil
end

f:SetScript("OnEvent", function(self, event, a1, a2, ...)
  if event == "ADDON_LOADED" and a1 == ADDON then
    LevelETADB = LevelETADB or {}
    DB = LevelETADB
    for k, v in pairs(defaults) do if DB[k] == nil then DB[k] = v end end
    updateLabels()  -- sproget kendes foerst nu
    if not DB.sessionStart then DB.sessionStart = DB.play end
    if DB.calcVer ~= 7 then DB.eS, DB.eL, DB.calcVer = nil, nil, 7 end  -- smid gamle udglattede tempi ud
    if (DB.defVer or 0) < 2 then DB.showBar, DB.hideBlizz, DB.defVer = true, true, 2 end  -- XP-baren er nu slaaet til som standard
    self:ClearAllPoints()
    if DB.point then self:SetPoint(DB.point[1], UIParent, DB.point[2], DB.point[3], DB.point[4])
    else self:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -200) end
    if DB.hidden then self:Hide() end
    if LevelETAMinimapButton then LevelETAMinimapButton:SetShown(DB.showMinimap) end
    bar:ClearAllPoints()
    if DB.barPoint then bar:SetPoint(DB.barPoint[1], UIParent, DB.barPoint[2], DB.barPoint[3], DB.barPoint[4])
    else bar:SetPoint("TOP", UIParent, "TOP", 0, -14) end  -- standard: oeverst paa skaermen, midt for (bar + aktivitets-boks)
    placeButton()
  elseif event == "PLAYER_MONEY" then
    goldTrack("money")
  elseif event == "MERCHANT_SHOW" or event == "MERCHANT_CLOSED" then
    goldTrack("merchant", event == "MERCHANT_SHOW")
  elseif event == "TAXIMAP_OPENED" or event == "TAXIMAP_CLOSED" then
    goldTrack("taxi", event == "TAXIMAP_OPENED")
  elseif event == "PLAYER_ENTERING_WORLD" then
    -- text widths read before the fonts load are wrong: lay the numbers under the bar out again then
    for _, d in ipairs({ 2, 6 }) do C_Timer.After(d, function() INFO.restats(); if INFO.r and updateBar then updateBar(INFO.r, headStart(INFO.r)) end end) end
    goldTrack("world")
    if a1 or not DB.sess then DB.sess = {start = time(), xp = 0, kills = 0, quests = 0, levels = 0} end  -- ny login
    INFO.repTrack()
    if C_Timer and C_Timer.After then C_Timer.After(5, INFO.saveChar) else INFO.saveChar() end
    applyBlizz()
    lastXP, lastMax, lastLevel, lastEx = UnitXP("player"), UnitXPMax("player"), UnitLevel("player"), restedXP()
    questDirty = true
    if C_Timer and C_Timer.After then C_Timer.After(3, requestPlayed) end
    refresh()
  elseif event == "TIME_PLAYED_MSG" then
    -- chatvinduet faar beskeden foer os; slip spaerringen lidt efter
    if C_Timer and C_Timer.After then C_Timer.After(1, function() wantPlayed = false end) else wantPlayed = false end
    local total, atLevel = a1, a2
    if type(total) == "number" and type(atLevel) == "number" then
      playedLevelTime, playedAt = atLevel, time()
      DB.ptimes[UnitLevel("player")] = total - atLevel  -- praecis start paa dette level
    end
  elseif event == "PLAYER_LEVEL_UP" then
    INFO.barDing()
    goldTrack("level", a1)
    if type(a1) == "number" and DB.times[a1] == nil then DB.times[a1] = DB.play end  -- dinget gemmes altid, ogsaa hvis XP-beskeden kommer skaevt
    if a1 == MAXLVL and not DB.ding60 then DB.ding60 = time() end
    if C_Timer and C_Timer.After then C_Timer.After(3, INFO.saveChar) end
    questDirty = true  -- quests giver mindre XP, naar du er et level hoejere: regn dem igen
    if C_Timer and C_Timer.After then
      C_Timer.After(2, requestPlayed)
      C_Timer.After(1, function() questDirty = true; refresh() end)  -- spillet opdaterer quest-XP lidt efter dinget
    end
  elseif event == "QUEST_LOG_UPDATE" then
    questDirty = true
  elseif event == "UNIT_AURA" then
    if a1 == "player" then
      buffsDirty = true
      if not (InCombatLockdown and InCombatLockdown()) then updateSoon(true) end
    end
  elseif event == "PLAYER_LOGOUT" then
    pcall(INFO.saveChar)
  elseif event == "UPDATE_FACTION" then
    INFO.repTrack()
    if UnitLevel("player") >= MAXLVL then updateSoon() end
  elseif event == "PLAYER_REGEN_ENABLED" then
    buffsDirty = true
    updateSoon(true)  -- buffs taget i kamp vises, saa snart kampen er slut
  elseif event == "PLAYER_DEAD" then
    buffs.fedUntil = nil  -- food buff forsvinder ved doed, soveposen bliver
    buffsDirty = true
  elseif event == "QUEST_TURNED_IN" then
    lastQuestAt = clock()
    sess().quests = sess().quests + 1
    if type(a2) == "number" and a2 > 0 then
      table.insert(DB.questRewards, a2)
      while #DB.questRewards > 10 do table.remove(DB.questRewards, 1) end
    end
  elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then
    local n = killXP(a1)
    if n and n > 0 then DB.lastKill = n; sess().kills = sess().kills + 1 end
  elseif event == "UPDATE_EXHAUSTION" then
    local ex = restedXP()
    if lastEx and ex > lastEx then lastEx = ex end  -- rested steg (inn, telt), ikke bonus
    updateSoon(false)  -- vis ny rested med det samme
  elseif event == "PLAYER_UPDATE_RESTING" then
    -- lagt sig i soveposen (lagt ud inden for de sidste 3 min): foerste stak kommer om et minut
    if IsResting and IsResting() and (bagPlaced() or (buffs.castAt and clock() - buffs.castAt < 180)) then buffs.sleepAt = clock()
    elseif IsResting and not IsResting() then buffs.sleepAt = nil end
    updateSoon(false)
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
    if a1 == "player" then
      local id = ...  -- (unit, castGUID, spellID): spellID er det tredje
      local name = id and ((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and GetSpellInfo(id)))
      if type(name) == "string" and not (issecretvalue and issecretvalue(name)) and name:lower():find("sleeping bag", 1, true) then
        buffs.castAt = clock()
        buffs.castIcon = (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)) or buffs.castIcon
        if IsResting and IsResting() then buffs.sleepAt = clock() end
        updateSoon(false)
      end
    end
  elseif event == "PLAYER_XP_UPDATE" then
    local xp, mx, lvl = UnitXP("player"), UnitXPMax("player"), UnitLevel("player")
    local gain
    local leveled = lastLevel and lvl > lastLevel
    if leveled then
      gain = (lastMax - lastXP) + xp
      if not (DB.times[lvl] and DB.play - DB.times[lvl] < 60) then DB.times[lvl] = DB.play end  -- PLAYER_LEVEL_UP kan have gemt det lige foer
      sess().levels = sess().levels + 1
      playedLevelTime, playedAt = 0, time()
    else
      gain = xp - (lastXP or xp)
    end
    local ex = restedXP()
    local bonus = math.max(0, math.min(gain, (lastEx or ex) - ex))  -- brugt rested = bonus-XP
    if gain > 0 then
      sess().xp = sess().xp + gain
      -- quest-XP eller kill-XP, og hvor meget af det dine buffs gav (taeller ikke som tempo)
      local q = clock() - lastQuestAt < 2
      local mult = 1 + ((not q and fedLeft() > 0) and FOOD_BONUS or 0) + ((bagLeft() > 0) and (buffs.bagStacks or 0) / 100 or 0)
      local extra = (gain - bonus) * (1 - 1 / mult)
      DB.samples[#DB.samples + 1] = {p = DB.play, xp = gain, b = bonus, e = extra > 0 and extra or nil, q = q or nil}
    end
    local cut = DB.play - WINDOW * 2
    while DB.samples[1] and DB.samples[1].p < cut do table.remove(DB.samples, 1) end
    lastXP, lastMax, lastLevel, lastEx = xp, mx, lvl, ex
    -- baren opdateres med det samme; resten (tider, vindue, aktivitet) samles og regnes hoejst hvert 2. sekund
    if INFO.r then updateBar(INFO.r, headStart(INFO.r)) else refresh() end
    acc = math.max(acc, 13)
  end
end)

-- uret koerer paa sin egen usynlige ramme, saa spilletid, aktivitet og advarsler taeller med,
-- ogsaa naar vinduet er skjult (fx naar man kun bruger XP-baren)
-- et tik i sekundet (som andre lette addons), intet arbejde i hvert billede
local function tick(el)
  if not DB then return end
  DB.play = DB.play + el
  tickChips()
  if buffsDirty then scanBuffs() end
  checkBuffWarnings()
  acc = acc + el
  if acc >= 15 then acc = 0; refresh() end
end
local clockFrame = CreateFrame("Frame", "LevelETAClock")
if C_Timer and C_Timer.NewTicker and GetTime then
  local last = GetTime()
  C_Timer.NewTicker(1, function() local now = GetTime(); tick(now - last); last = now end)
else
  local a = 0
  clockFrame:SetScript("OnUpdate", function(_, el) a = a + el; if a >= 1 then tick(a); a = 0 end end)
end

-- ---------- kommandoer ----------
SLASH_LEVELETA1 = "/leveleta"
SLASH_LEVELETA2 = "/lp"
SlashCmdList.LEVELETA = function(msg)
  msg = (msg or ""):lower()
  if msg == "vis" or msg == "show" then toggleWindow()
  elseif msg == "auras" then  -- hjaelp til fejlsoegning: dine buffs med id og tid
    for i = 1, 60 do
      local a = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex and C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
      if not a then break end
      local left = (num(a.expirationTime) or 0) > 0 and math.floor(a.expirationTime - clock()) or -1
      print(string.format("%d. %s  id=%s  stacks=%s  dur=%s  left=%ss", i, tostring(a.name), tostring(a.spellId), tostring(a.applications), tostring(a.duration), tostring(left)))
    end
    print("resting:", IsResting and IsResting() and "yes" or "no", " bag placed:", bagPlaced() and "yes" or "no")
  elseif msg == "perf" then
    local P, M = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric
    local function get(fn, ...) local ok, v = pcall(fn, ...); return ok and type(v) == "number" and v or nil end
    if P and P.GetAddOnMetric and M then
      local avg = get(P.GetAddOnMetric, ADDON, M.RecentAverageTime)
      local peak = get(P.GetAddOnMetric, ADDON, M.PeakTime)
      local all = P.GetOverallMetric and get(P.GetOverallMetric, M.RecentAverageTime)
      print(string.format("|cffffd24aLevelETA|r: %.3f ms / frame (avg), peak %.2f ms. All addons: %s ms / frame",
        avg or 0, peak or 0, all and string.format("%.3f", all) or "?"))
      local o1, o5 = get(P.GetAddOnMetric, ADDON, M.CountTimeOver1Ms), get(P.GetAddOnMetric, ADDON, M.CountTimeOver5Ms)
      local a5 = P.GetOverallMetric and get(P.GetOverallMetric, M.CountTimeOver5Ms)
      if o1 then print(string.format("  LevelETA frames over 1 ms: %d, over 5 ms: %d. All addons over 5 ms: %s",
        o1, o5 or 0, a5 and tostring(a5) or "?")) end
    else
      print("|cffffd24aLevelETA|r: this game version has no addon timing (C_AddOnProfiler).")
    end
    if INFO.pN and INFO.pN > 0 then
      print(string.format("  Update: %.2f ms avg, %.2f ms max (%d updates)", INFO.pSum / INFO.pN, INFO.pMax, INFO.pN))
    end
  else toggleSettings() end
end
