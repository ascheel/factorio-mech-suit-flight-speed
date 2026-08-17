local UPDATE_INTERVAL = 30

local function get_base_flying_speed(character)
  local proto = character.prototype
  if proto and proto.flying_speed then
    return proto.flying_speed
  end
  return nil
end

local function update_character_flying_speed(player)
  if not (player and player.valid) then
    return
  end

  local character = player.character
  if not (character and character.valid) then
    return
  end

  local running_speed = player.character_running_speed
  if not running_speed then
    return
  end

  local tile_modifier = nil
  if character.surface then
    local tile = character.surface.get_tile(character.position)
    if tile and tile.prototype then
      tile_modifier = tile.prototype.walking_speed_modifier
    end
  end

  if tile_modifier then
    if tile_modifier > 1 then
      -- Apply speed bonus (concrete, etc.)
      running_speed = running_speed * tile_modifier
    elseif tile_modifier < 1 then
      -- Remove speed penalty (oil, etc.)
      running_speed = running_speed / tile_modifier
    end
  end

  local base_flying_speed = get_base_flying_speed(character)
  if not base_flying_speed or base_flying_speed <= 0 then
    return
  end

  local desired_modifier = (running_speed / base_flying_speed) - 1

  if character.character_flying_speed_modifier ~= nil then
    character.character_flying_speed_modifier = desired_modifier
  elseif character.flying_speed_modifier ~= nil then
    character.flying_speed_modifier = desired_modifier
  end
end

local function update_player(player)
  if player and player.valid then
    update_character_flying_speed(player)
  end
end

script.on_event(defines.events.on_player_created, function(event)
  update_player(game.players[event.player_index])
end)

script.on_event(defines.events.on_player_respawned, function(event)
  update_player(game.players[event.player_index])
end)

script.on_event(defines.events.on_player_armor_inventory_changed, function(event)
  update_player(game.players[event.player_index])
end)

script.on_event(defines.events.on_tick, function(event)
  if event.tick % UPDATE_INTERVAL ~= 0 then
    return
  end

  for _, player in pairs(game.connected_players) do
    update_player(player)
  end
end)
