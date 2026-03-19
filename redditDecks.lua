local mod = SMODS.current_mod
SMODS.Atlas({key = "ECother", path = "ECother.png", px = 71, py = 95, atlas_table = "ASSET_ATLAS"}):register()

ECconfig = SMODS.current_mod.config
SMODS.current_mod.optional_features = { quantum_enhancements = true }

SMODS.Back{ --purple deck
    name = "Purple Deck",
	key = "archeologydeck",  
  loc_txt = {      
    name = 'Purple Deck',      
    text = {
      "Start at {C:attention}Ante 0{}, but you must",
      "beat {C:red}Ante 10{} to win"
    } 
  }, 
	order = 16,
  unlocked = true,
  discovered = true,
	config = {},
  loc_vars = function(self, info_queue, center)
    return {vars = {}}
  end,
	pos = { x = 1, y = 0 },
	atlas = "ECother",
  apply = function(self, back)
    G.GAME.round_resets.ante = 0
    -- ease_ante(-1)
    G.GAME.round_resets.blind_ante = G.GAME.round_resets.blind_ante or G.GAME.round_resets.ante
    G.GAME.round_resets.blind_ante = G.GAME.round_resets.blind_ante - 1
    -- G.GAME.starting_params.hand_size = G.GAME.starting_params.hand_size - 1
    G.GAME.win_ante = 10
  end
}

SMODS.Back{ --Archeology Deck
    name = "Construction Deck",
	key = "constructiondeck",  
  loc_txt = {      
    name = 'Construction Deck',      
    text = {
      "Start with a copy of {C:blue}Blueprint{}",
      "{C:spectral}Spectral Packs{} cannot appear in the shop"
    } 
  }, 
	order = 17,
  unlocked = true,
  discovered = true,
	config = {jokers = {'j_blueprint'}, restrictions = {
            banned_cards = {id = 'p_buffoon_normal_1', ids = {'p_buffoon_normal_1','p_buffoon_normal_2','p_buffoon_jumbo_1','p_buffoon_mega_1',}}
        }
  },
  loc_vars = function(self, info_queue, center)
    return {vars = {}}
  end,
	pos = { x = 0, y = 0 },
	atlas = "ECother",
  apply = function(self, back)
    local new_pool = {}

    for i, pack in ipairs(G.P_CENTER_POOLS.Booster) do
        if not string.find(pack.key, "spectral") then
            table.insert(new_pool, pack)
        end
    end

    G.P_CENTER_POOLS.Booster = new_pool
  end
}

SMODS.Back{ --Archeology Deck
    name = "Negative Deck",
	key = "negativedeck",  
  loc_txt = {      
    name = 'Negative Deck',      
    text = {
      "All Jokers that appear in the",
      "shop are {C:dark_edition}Negative{}",
      "No {C:green}Rerolls{} in shop"
    } 
  }, 
	order = 18,
  unlocked = true,
  discovered = true,
	config = {},
  loc_vars = function(self, info_queue, center)
    return {vars = {}}
  end,
	pos = { x = 2, y = 0 },
	atlas = "ECother",
  apply = function(self)
      G.GAME.modifiers.neon_deck = true
  end,
}

local ortalab_poll_edition = poll_edition
function poll_edition(key, _mod, _no_neg, _guaranteed, options)
    if G.GAME.modifiers.neon_deck then
      if key ~= 'standard_edition'..G.GAME.round_resets.ante then
            return {negative = true}
        end
    end
    return ortalab_poll_edition(key, _mod, _no_neg, _guaranteed, options)
end

local ortalab_card_for_shop = create_card_for_shop
function create_card_for_shop(area)
    local card = ortalab_card_for_shop(area)
    if G.GAME.modifiers.neon_deck and card.edition then
        card.ability.extra_cost = -1 * math.floor(card.cost / 2)
        G.E_MANAGER:add_event(Event({
            func = function()
                card:set_cost()
                return true
            end
        }))
    end
    
    return card
end


local old_can_reroll = G.FUNCS.can_reroll
G.FUNCS.can_reroll = function(e)
    if G.GAME.modifiers.neon_deck then
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
        return
    end

    return old_can_reroll(e)
end
