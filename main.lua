local VIRTUAL_WIDTH = 800
local VIRTUAL_HEIGHT = 450
local scale, offsetX, offsetY

local game_active = false
local game_over = false
local on_game = true
local game_freeze_sound_played = false
local game_over_sound_played = false
local pause = false
local pause_timer = 0


local sky_scroll_speed = 20  -- slower than obstacles for parallax effect
local sky1_x = 0
local sky2_x = 0  -- will be set in love.load based on sky image width
local ground_scroll_speed = 40  -- slower than obstacles for parallax effect
local ground1_x = 0
local ground2_x = 0  -- will be set in love.load based on sky image width
local sky_timer = 0
local sky_interval = 1
local jump = false
local GRAVITY = 2800 -- 8200
local JUMP_VELOCITY = -1000 -- 1900
player_velocity_y = 0
local can_jump = false
local jump_delay_timer = 0
local OBSTACLE_SPEED = 400

local player_timer = 0
local player_interval = 0.13 -- seconds between frames (0.1 = 10 FPS, 1/60 ≈ 0.016 for 60 FPS)
local snail_timer = 0
local snail_interval = 0.12
local fly_timer = 0
local fly_interval = 0.07
local spawn_timer = 0
local spawn_interval = 1.2
local move_timer = 0
local move_interval = 1
local score_timer = 0
local score_interval = 0.11

local difficulty_level = 1
local difficulty_increase_timer = 0
local difficulty_increase_interval = 0.10 -- every 10 seconds

local player_width = 70  -- Adjust to your player image size
local player_height = 90 -- Adjust to your player image size
local obstacle_width = 70  -- Adjust to your obstacle image size
local obstacle_height = 70 -- Adjust to your obstacle image size

local score = 0
if love.filesystem.getInfo("high-score.txt") then
    local content = love.filesystem.read("high-score.txt")
    high_score = tonumber(content) or 0
else
    high_score = 0
end
local font = love.graphics.getFont()

player_info = {x = 80, y = 218}
player_walk = {}
player_index = 1
snail = {}
snail_index = 1
fly = {}
fly_index = 1
obstacle_list = {}

function resize(w, h)
    local scaleX = w / VIRTUAL_WIDTH
    local scaleY = h / VIRTUAL_HEIGHT
    scale = math.min(scaleX, scaleY)

    offsetX = (w - VIRTUAL_WIDTH * scale) / 2
    offsetY = (h - VIRTUAL_HEIGHT * scale) / 2
end

local function toVirtual(x, y)
    local virtualX = (x - offsetX) / scale
    local virtualY = (y - offsetY) / scale
    return virtualX, virtualY
end

local function checkCollision(ax, ay, aw, ah, bx, by, bw, bh)
    return ax < bx + bw and
           bx < ax + aw and
           ay < by + bh and
           by < ay + ah
end

function load_image(path)
    return love.graphics.newImage(path)
end

function animate(index)
    if index == 1 then
        index = 2
    elseif index == 2 then
        index = 1
    end
    return index
end

function love.load()
    print("Save dir:", love.filesystem.getSaveDirectory())
    love.window.setMode(0, 0, {fullscreen = true, resizable = false})
    local window_width, window_height = love.graphics.getDimensions()
    local w, h = love.graphics.getDimensions()
    resize(w, h)
    text_initializer = love.graphics.newFont("assets/font/Pixeltype.ttf", 50)
    score_font = love.graphics.newFont("assets/font/Pixeltype.ttf", 50)
    high_score_font = love.graphics.newFont("assets/font/Pixeltype.ttf", 35)
    love.graphics.setFont(text_initializer)
    Player_stand = load_image("assets/graphics/Player/player_stand.png")
    button = load_image("assets/graphics/button.png")
    buttonX, buttonY, buttonScaleX, buttonScaleY = 398, 370, 0.8, 0.9
    buttonWidth = button:getWidth() * buttonScaleX
    buttonHeight = button:getHeight() * buttonScaleY

    sky = load_image("assets/graphics/New sky.png")
    sky2_x = sky:getWidth() -- position it just after the first image (match draw scale)
    ground = load_image("assets/graphics/New ground.png")
    ground2_x = ground:getWidth()
    player_walk[1] = load_image("assets/graphics/Player/player_walk_1.png")
    player_walk[2] = load_image("assets/graphics/Player/player_walk_2.png")
    player_jump = load_image("assets/graphics/Player/jump.png")
    snail[1] = load_image("assets/graphics/snail/snail1.png")
    snail[2] = load_image("assets/graphics/snail/snail2.png")
    fly[1] = load_image("assets/graphics/Fly/Fly1.png")
    fly[2] = load_image("assets/graphics/Fly/Fly2.png")
    GO_screen = load_image("assets/graphics/Game-Over Overlay.png")
    retry_button = load_image("assets/graphics/retry_button.png")
    retry_X, retry_Y, retry_ScaleX, retry_ScaleY = 545, 275, 0.8, 0.8 
    retry_buttonWidth = (retry_button:getWidth() * retry_ScaleX) / 2
    retry_buttonHeight = (retry_button:getHeight() * retry_ScaleY)/ 2
    back_button = load_image("assets/graphics/back_button.png")
    back_buttonX, back_buttonY, back_ScaleX, back_ScaleY = 255, 275, 0.8, 0.8
    back_buttonWidth = (back_button:getWidth() * back_ScaleX) / 2
    back_buttonHeight = (back_button:getHeight() * back_ScaleY) / 2
    jump_sound = love.audio.newSource("assets/audio/jump.mp3", "stream")
    bg_music = love.audio.newSource("assets/audio/music.wav", "stream")
    game_freeze_sound = love.audio.newSource("assets/audio/Game_freeze Sound Effects.wav", "stream")
    game_over_sound = love.audio.newSource("assets/audio/SUPER MARIO - game over - sound effect.wav", "stream")
    button_sound = love.audio.newSource("assets/audio/3BUTTON CLICK Sound Effects.wav", "stream")
    bg_music:setVolume(0.8)
    jump_sound:setVolume(0.6)
    game_over_sound:setVolume(1.6)
    button_sound:setVolume(0.2)
    bg_music:setLooping(true)
end

function love.resize(w, h)
    resize(w, h)
end

function love.update(dt)
    if not on_game then
        return
    end
    
    if not game_over then
        bg_music:play()
    end

    if game_over and not game_freeze_sound_played then
        jump_sound:stop()
        game_freeze_sound:play()
        game_freeze_sound_played = true
    end

    if game_over and not game_over_sound_played and pause then
        game_over_sound:play()
        game_over_sound_played = true
    end

    if not game_active and game_over then
    -- Delay pause activation for 1.2s after game collision
        if not pause then
            pause_timer = pause_timer + dt
            if pause_timer >= 1.2 then
                pause = true
            end
        end
    end

    if game_active == true and game_over == false then
        player_timer = player_timer + dt
        snail_timer = snail_timer + dt
        fly_timer = fly_timer + dt
        spawn_timer = spawn_timer + dt
        move_timer = move_timer + dt
        score_timer = score_timer + dt
        difficulty_increase_timer = difficulty_increase_timer + dt

        -- move both sky images
        sky1_x = sky1_x - sky_scroll_speed * dt
        sky2_x = sky2_x - sky_scroll_speed * dt

        local reset_x = sky:getWidth() -- based on your draw scale
        if sky1_x <= -reset_x then
          sky1_x = sky2_x + reset_x
        end
        if sky2_x <= -reset_x then
            sky2_x = sky1_x + reset_x
        end

        -- move both ground images
        ground1_x = ground1_x - ground_scroll_speed * dt
        ground2_x = ground2_x - ground_scroll_speed * dt

        local ground_reset_x = ground:getWidth() -- based on your draw scale

        -- reset position if sky is fully out of screen
        if ground1_x <= -ground_reset_x then
          ground1_x = ground2_x + ground_reset_x
        end
        if ground2_x <= -ground_reset_x then
            ground2_x = ground1_x + ground_reset_x
        end


        if player_timer >= player_interval then
            player_index = animate(player_index)
            player_timer = 0
        end

        if snail_timer >= snail_interval then
            snail_index = animate(snail_index)
            snail_timer = 0
        end

        if fly_timer >= fly_interval then
            fly_index = animate(fly_index)
            fly_timer = 0
        end

        if score_timer >= score_interval then
            score = score + 1
            score_timer = 0
        end

        -- Gradually increase difficulty
        if difficulty_increase_timer >= difficulty_increase_interval then
            difficulty_increase_timer = 0
            difficulty_level = difficulty_level + 1
        
            OBSTACLE_SPEED = OBSTACLE_SPEED + 0.40 -- increase obstacle speed
            GRAVITY = GRAVITY + 0.200              -- increase fall speed
            JUMP_VELOCITY = JUMP_VELOCITY - 0.20   -- increase jump strength
            sky_scroll_speed = sky_scroll_speed + 000.5
            if ground_scroll_speed < 100 then
                ground_scroll_speed = ground_scroll_speed + 000.5
            end
            if score_interval > 0.06 then        -- cap so it doesn't get too fast
                score_interval = score_interval - 0.00001
            end
            if player_interval > 0.6 then
                player_interval =  player_interval - 0.00001
            end
            if snail_interval > 0.6 then
                snail_interval =  snail_interval - 0.00001
            end
            if fly_interval > 0.4 then
                fly_interval =  fly_interval - 0.00001
            end
            if spawn_interval > 0.9 then
                spawn_interval = spawn_interval - 0.00005
            end
        end

        if move_timer >= move_interval then
            for i, obstacle in ipairs(obstacle_list) do
                obstacle.x = obstacle.x - OBSTACLE_SPEED * dt -- Move left by 4 pixels per frame (adjust speed as needed)
            end
        end
        
        if spawn_timer >= spawn_interval then
            local kind = love.math.random(0,2)
            local obstacle = {}
            if kind == 1 or kind == 2 then
                obstacle.image = snail
                obstacle.x = math.random(900, 1000)
                obstacle.y = 286
            else
                obstacle.image = fly
                obstacle.x = math.random(900, 1000)
                obstacle.y = 134
            end
            table.insert(obstacle_list, obstacle)

            local new_obstacle_list = {}
            for i, obstacles in ipairs(obstacle_list) do
                if obstacle.x > -100 then
                    table.insert(new_obstacle_list, obstacle)
                end
            end
            spawn_timer = 0
        end

        for i, obstacle in ipairs(obstacle_list) do
            if checkCollision(player_info.x, player_info.y, player_width, player_height,
                        obstacle.x, obstacle.y, obstacle_width, obstacle_height) then
                game_over = true
                game_active = false
                if score > high_score then
                    high_score = score
                    love.filesystem.write("high-score.txt", tostring(high_score))
                    print("Save dir:", love.filesystem.getSaveDirectory())
                end
                love.audio.stop(bg_music)
            end
        end
        
        player_velocity_y = player_velocity_y + GRAVITY * dt
        player_info.y = player_info.y + player_velocity_y * dt
        
        if player_info.y > 218 then
            player_info.y = 218
            player_velocity_y = 0
            jump = false
        end

        if game_active and not game_over then
        -- Delay jump activation for 0.2s after game starts
            if not can_jump then
                jump_delay_timer = jump_delay_timer + dt
                if jump_delay_timer >= 0.2 then
                    can_jump = true
                end
            end
        end
    end
end

function love.draw()
    love.graphics.push()
    love.graphics.translate(offsetX, offsetY)
    love.graphics.scale(scale)
    
    if game_active == false and game_over == false then
        love.graphics.clear(0.3686, 0.5059, 0.6353, 1.0)
        love.graphics.draw(Player_stand, 400, 210, 0, 2.4, 2.4, Player_stand:getWidth() / 2, Player_stand:getHeight() / 2)
        love.graphics.draw(button, buttonX, buttonY, 0, buttonScaleX, buttonScaleY, button:getWidth() / 2, button:getHeight() / 2)
        love.graphics.setColor(100/255, 220/255, 180/255) -- Cyan (R,G,B,A)
        local title = "Alien Runner"
        local titleWidth = text_initializer:getWidth(title)
        local titleHeight = text_initializer:getHeight()
        love.graphics.print(title, (VIRTUAL_WIDTH - titleWidth * 1.2) / 2, 75 - (titleHeight * 1.2) / 2, 0, 1.2, 1.2)
        -- love.graphics.print("Pixel Runner",310, 65, 0, 1.2, 1.2, font:getWidth() / 2, font:getHeight() / 2)
        local start = "START"
        local startWidth = text_initializer:getWidth(start)
        local startHeight = text_initializer:getHeight()
        love.graphics.print(start, (VIRTUAL_WIDTH - startWidth * 1.2) / 2, 375 - (titleHeight * 1.2) /2, 0, 1.2, 1.2)
        love.graphics.setColor(1, 1, 1, 1) -- Reset to white for other drawings
    end
    
    if game_active == true or game_over == true then
        -- love.graphics.draw(sky, 400, 0, 0, 0.8, 0.8, sky:getWidth() / 2) -- 1.12
        love.graphics.draw(sky, sky1_x -140, -90)
        love.graphics.draw(sky, sky2_x -140, -90)
        -- love.graphics.draw(ground, 400, 336, 0, 1.25, 1.25, ground:getWidth() / 2)
        love.graphics.draw(ground, ground1_x -140, 335)
        love.graphics.draw(ground, ground2_x -140, 335)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.setFont(high_score_font)
        local high_score_text = string.format("HIGH SCORE: %d", high_score)
        local high_scoreW = high_score_font:getWidth(high_score)
        local textHeight = score_font:getHeight()
        love.graphics.print(high_score_text, 0 - (high_scoreW /2), 40 - (textHeight / 2))
        love.graphics.setFont(score_font)
        local scoreText = string.format("Score: %d", score)
        local textWidth = score_font:getWidth(scoreText)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.print(scoreText, 400 - (textWidth / 2), 70 - (textHeight / 2))
        love.graphics.setColor(1, 1, 1, 1)
        if jump == true then
            love.graphics.draw(player_jump, player_info.x, player_info.y, 0, 1.4, 1.4)
        else
            love.graphics.draw(player_walk[player_index], player_info.x, player_info.y, 0, 1.4, 1.4)
        end
        for i, obstacle in ipairs(obstacle_list) do
            if obstacle.image == snail then
                love.graphics.draw(obstacle.image[snail_index], obstacle.x, obstacle.y, 0, 1.4, 1.4)
            end
            if obstacle.image == fly then
                love.graphics.draw(obstacle.image[fly_index], obstacle.x, obstacle.y, 0, 1.4, 1.4)
            end
        end
    end

    if not game_active and game_over and pause then
        love.graphics.draw(GO_screen, 400, 210, 0, 0.8, 0.8, GO_screen:getWidth()/2, GO_screen:getHeight()/2)
        love.graphics.draw(retry_button, 545, 275, 0, 0.8, 0.8, retry_button:getWidth()/2, retry_button:getHeight()/2)
        love.graphics.draw(back_button, 255, 275, 0, 0.8, 0.8, back_button:getWidth()/2, back_button:getHeight()/2)
    end
    love.graphics.pop()
end


function love.touchpressed(id, x, y, dx, dy, pressure)
    local vx, vy = toVirtual(x, y)
    if game_active == false and game_over == false then
        if vx >= buttonX - buttonWidth / 2 and vx <= buttonX + buttonWidth / 2 and
        vy >= buttonY - buttonHeight / 2 and vy <= buttonY + buttonHeight / 2 then
            button_sound:play()
            game_active = true
            game_over = false
        end
    end

    if not game_active == false and game_over == true then
        if vx >= retry_X - retry_buttonWidth and vx <= retry_X + retry_buttonWidth and
        vy >= retry_Y - retry_buttonHeight and vy <= retry_Y + retry_buttonHeight then
            button_sound:play()
            difficulty_level = 1
            difficulty_increase_timer = 0
            sky1_x = 0
            ground1_x = 0
            sky2_x = sky:getWidth()
            ground2_x = ground:getWidth()
            sky_scroll_speed = 20
            ground_scroll_speed = 40
            GRAVITY = 2800
            JUMP_VELOCITY = -1000
            OBSTACLE_SPEED = 400
            player_interval = 0.13
            snail_interval = 0.12
            fly_interval = 0.07
            spawn_interval = 1.2
            score_interval = 0.11
            game_active = true
            can_jump = false
            jump_delay_timer = 0
            game_over = false
            game_freeze_sound_played = false
            game_over_sound_played = false
            player_info.y = 218
            score = 0
            pause = false
            pause_timer = 0
            on_game = true
            obstacle_list = {} -- reset obstacles too
        end

        if vx >= back_buttonX - back_buttonWidth and vx <= back_buttonX + back_buttonWidth and
        vy >= back_buttonY - back_buttonHeight and vy <= back_buttonY + back_buttonHeight then
            button_sound:play()
            difficulty_level = 1
            difficulty_increase_timer = 0
            sky1_x = 0
            ground1_x = 0
            sky2_x = sky:getWidth()
            ground2_x = ground:getWidth()
            sky_scroll_speed = 20
            ground_scroll_speed = 40
            GRAVITY = 2800
            JUMP_VELOCITY = -1000
            OBSTACLE_SPEED = 400
            player_interval = 0.13
            snail_interval = 0.12
            fly_interval = 0.07
            spawn_interval = 1.2
            score_interval = 0.11
            game_active = false
            can_jump = false
            jump_delay_timer = 0
            game_over = false
            game_freeze_sound_played = false
            game_over_sound_played = false
            player_info.y = 218
            score = 0
            pause = false
            pause_timer = 0
            obstacle_list = {} -- reset obstacles too
        end
    end

    if game_active and not game_over and can_jump then
        if player_info.y == 218 then
            jump = true
            player_velocity_y = JUMP_VELOCITY
            jump_sound:play()
        end
    end
end

function love.mousepressed(x, y, button, istouch)
    local vx, vy = toVirtual(x, y)
    if game_active == false and game_over == false then
        if vx >= buttonX - buttonWidth / 2 and vx <= buttonX + buttonWidth / 2 and
        vy >= buttonY - buttonHeight / 2 and vy <= buttonY + buttonHeight / 2 then
            button_sound:play()
            game_active = true
            game_over = false
        end
    end

    if game_active == false and game_over == true then
        if vx >= retry_X - retry_buttonWidth and vx <= retry_X + retry_buttonWidth and
        vy >= retry_Y - retry_buttonHeight and vy <= retry_Y + retry_buttonHeight then
            button_sound:play()
            difficulty_level = 1
            difficulty_increase_timer = 0
            sky1_x = 0
            ground1_x = 0
            sky2_x = sky:getWidth()
            ground2_x = ground:getWidth()
            sky_scroll_speed = 20
            ground_scroll_speed = 40
            GRAVITY = 2800
            JUMP_VELOCITY = -1000
            OBSTACLE_SPEED = 400
            player_interval = 0.13
            snail_interval = 0.12
            fly_interval = 0.07
            spawn_interval = 1.2
            score_interval = 0.11
            game_active = true
            can_jump = false
            jump_delay_timer = 0
            game_over = false
            game_freeze_sound_played = false
            game_over_sound_played = false
            player_info.y = 218
            score = 0
            pause = false
            pause_timer = 0
            obstacle_list = {} -- reset obstacles too
        end

        if vx >= back_buttonX - back_buttonWidth and vx <= back_buttonX + back_buttonWidth and
        vy >= back_buttonY - back_buttonHeight and vy <= back_buttonY + back_buttonHeight then
            button_sound:play()
            difficulty_level = 1
            difficulty_increase_timer = 0
            sky1_x = 0
            ground1_x = 0
            sky2_x = sky:getWidth()
            ground2_x = ground:getWidth()
            sky_scroll_speed = 20
            ground_scroll_speed = 40
            GRAVITY = 2800
            JUMP_VELOCITY = -1000
            OBSTACLE_SPEED = 400
            player_interval = 0.13
            snail_interval = 0.12
            fly_interval = 0.07
            spawn_interval = 1.2
            score_interval = 0.11
            game_active = false
            can_jump = false
            jump_delay_timer = 0
            game_over = false
            game_freeze_sound_played = false
            game_over_sound_played = false
            player_info.y = 218
            score = 0
            pause = false
            pause_timer = 0
            obstacle_list = {} -- reset obstacles too
        end
    end


    if game_active and not game_over and can_jump then
        if player_info.y == 218 then
            jump = true
            player_velocity_y = JUMP_VELOCITY
            jump_sound:play()
        end
    end
end

function love.focus(focused)
    if not focused then
        on_game = false
        bg_music:pause()
    else
        on_game = true
    end
end