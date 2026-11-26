local SPELL_ID = 1296017 -- Comprehend Scroll
local USE_LINE = ITEM_SPELL_TRIGGER_ONUSE .. " " .. AD_TOOLTIP_DECIPHER

local hooked = {}

-- Windows where the normal right-click moves the item.
local ITEM_WINDOWS = {
    Enum.PlayerInteractionType.TradePartner,
    Enum.PlayerInteractionType.Banker,
    Enum.PlayerInteractionType.CharacterBanker,
    Enum.PlayerInteractionType.AccountBanker,
    Enum.PlayerInteractionType.GuildBanker,
    Enum.PlayerInteractionType.MailInfo,
    Enum.PlayerInteractionType.Merchant,
    Enum.PlayerInteractionType.Auctioneer,
}

-- Secure button laid over the hovered scroll: the real right-click lands on it, so the cast is untainted.
-- Left click and mouse motion pass through to the bag button underneath.
local overlay = CreateFrame("Button", "AutoDecipherButton", UIParent, "SecureActionButtonTemplate")
overlay:SetFrameStrata("FULLSCREEN_DIALOG")
overlay:RegisterForClicks("RightButtonUp")
overlay:SetAttribute("useOnKeyDown", false)
overlay:SetAttribute("type", "spell")
overlay:SetAttribute("spell", SPELL_ID)
overlay:Hide()

overlay:SetScript("PostClick", function()
    if SpellIsTargeting() then
        SpellStopTargeting()
    end
end)

-- Set after the scripts above: mouse scripts can implicitly re-enable mouse motion.
overlay:SetMouseMotionEnabled(false)
overlay:SetPropagateMouseMotion(true)
overlay:SetPassThroughButtons("LeftButton")

-- Mage only, and the spell must be in the spellbook.
local function CanDecipher()
    return UnitClassBase("player") == "MAGE" and C_SpellBook.IsSpellKnown(SPELL_ID)
end

local function IsItemWindowOpen()
    for _, interaction in ipairs(ITEM_WINDOWS) do
        if C_PlayerInteractionManager.IsInteractingWithNpcOfType(interaction) then
            return true
        end
    end
    return false
end

-- Consumable > Scroll without an on-use spell; scrolls with one (buff scrolls) are used normally.
local function IsUndecipheredScroll(itemID)
    local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
    return classID == Enum.ItemClass.Consumable
        and subClassID == Enum.ItemConsumableSubclass.Scroll
        and not C_Item.GetItemSpell(itemID)
end

local function GetBagSlot(button)
    if button == UIParent or button == WorldFrame or not button:IsObjectType("Button") then
        return
    end
    local bag = button.GetBag and button:GetBag() or button.GetBagID and button:GetBagID()
    if not bag then
        local parent = button:GetParent()
        bag = parent and parent:GetID()
    end
    return bag, button:GetID()
end

local function HideOverlay(button)
    if overlay.target == button and not InCombatLockdown() then
        overlay.target = nil
        overlay:Hide()
    end
end

-- Only ever called for a verified bag slot button: HookScript on a mouse script enables mouse on that
-- frame, which on UIParent (the owner of chat link tooltips) swallows every click on the world.
local function HookButton(button)
    if hooked[button] then
        return
    end
    hooked[button] = true
    button:HookScript("OnLeave", HideOverlay)
    button:HookScript("OnHide", HideOverlay)
end

local function ShowOverlay(button, itemID)
    local bag, slot = GetBagSlot(button)
    if not bag or not slot or bag < 0 or C_Container.GetContainerItemID(bag, slot) ~= itemID then
        return HideOverlay(button)
    end

    HookButton(button)
    overlay:SetAttribute("target-bag", bag)
    overlay:SetAttribute("target-slot", slot)
    overlay:ClearAllPoints()
    overlay:SetAllPoints(button)
    overlay.target = button
    overlay:Show()
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
    if tooltip:IsForbidden() or not CanDecipher() then
        return
    end

    if not data or not data.id or (issecretvalue and issecretvalue(data.id)) then
        return
    end

    local isScroll = IsUndecipheredScroll(data.id)
    if isScroll then
        tooltip:AddLine(USE_LINE, 0, 1, 0, true)
    end

    if tooltip ~= GameTooltip or InCombatLockdown() then
        return
    end

    local owner = tooltip:GetOwner()
    if not owner then
        return
    end

    if isScroll and not IsItemWindowOpen() then
        ShowOverlay(owner, data.id)
    else
        HideOverlay(owner)
    end
end)
