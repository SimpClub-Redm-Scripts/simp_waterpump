RegisterNetEvent('simp_waterpump:setClean', function()
    local src = source
    local player = Player(src)
    if not player then return end
    player.state:set('Cleanliness', 100, true)
    player.state:set('cleanliness', 100, true)
end)
