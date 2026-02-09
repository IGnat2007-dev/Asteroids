---@diagnostic disable: lowercase-global
require 'globals'
local l=require 'love'
local Player=require 'objects/Player'
local Game=require 'states/Game'
local Menu=require 'states.Menu'
local Settings=require'states.Settings'

math.randomseed(os.time())

function l.load()
    l.mouse.setVisible(false)
    local save_data=readJSON('save')

    mouse_x,mouse_y=0,0

    player=Player(3)

    game=Game(save_data)
    menu=Menu(game,player)
    settings=Settings(game,player)
end

function l.keypressed(key)
    if game.state.running then
    if key =='w' or key=='up' then
        player.thrusting=true
    end

    if key =='space' or key=='down' then
        player:shootLazer()
    end

    if key=='escape' then
        game:changeGameState('paused')
    end
elseif game.state.paused then
    if key=='escape' then
        game:changeGameState('running')
    end
elseif game.state.ended then
    if key=='q' then
        l.event.quit()
    end
  end

  if key=='q' then
        l.event.quit()
    end
end

function l.keyreleased(key)
    if key =='w' or key=='up' then
        player.thrusting=false
    end
end

function l.mousepressed(x,y,button,istouch,presses)
    if button ==1 then
        if game.state.running then
            print(player.angle)
            player:shootLazer()
        else
            clickedMouse=true
        end
    end
end

function l.update(dt)
    mouse_x,mouse_y=l.mouse.getPosition()

if game.state.running then
        player:movePlayer(dt)

    for ast_index,asteroid in pairs(asteroids) do
        if not player.exploading and not player.invincible then
            if calculateDistance(player.x,player.y,asteroid.x,asteroid.y) <asteroid.radius then
                player:expload(dt)
                destroy_ast=true
            end
        else
            player.expload_time=player.expload_time-1

            if player.expload_time==0 then
                if player.lives-1<=0 then
                    game:changeGameState('ended')
                    return
                end
                player=Player(player.lives-1)
            end
        end

            for _,lazer in pairs(player.lazers) do
                if calculateDistance(lazer.x,lazer.y,asteroid.x,asteroid.y) <asteroid.radius then
                    lazer:expload()
                    asteroid:destroy(asteroids,ast_index,game)
                end
            end

            if destroy_ast then
                if player.lives-1==0 then
                    if player.expload_time==0 then                        
                        destroy_ast=false
                    end
                else
                    destroy_ast=false
                    asteroid:destroy(asteroids,ast_index,game)
                end
            end

        asteroid:move(dt)
    end

    if #asteroids==0 then
        game.level=game.level+1
        game:startNewGame(player)
    end
elseif game.state.menu then
    menu:run(clickedMouse)

    clickedMouse=false
elseif game.state.settings then
    settings:run(clickedMouse)

    clickedMouse=false
end

end


function l.draw()
    if game.state.running or game.state.paused then
    player:drawLives(game.state.paused)
    player:draw(game.state.paused)

    for _,asteroid in pairs(asteroids) do
        asteroid:draw(game.state.paused)
    end

    game:draw(game.state.paused)

elseif game.state.menu then
    menu:draw()

elseif game.state.settings then
    settings:draw()
elseif game.state.ended then
    game:draw()
end

    if not game.state.running then
        l.graphics.circle('fill',mouse_x,mouse_y,10)
    end
    l.graphics.setColor(1,1,1,1)
    l.graphics.print(l.timer.getFPS(),10,10)
end


