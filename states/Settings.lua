require'globals'

local l=require 'love'
local Button=require'components.Button'

function Settings(game,player)

    local funcs={
        menu=function()
            game:changeGameState('menu')

        end,
        changeGameLevel=function()
            game.level=20
            MIN_ASTEROID_SIZE=math.ceil(ASTEROID_SIZE/10)
            game:startNewGame(player)
            
        end
    }

    local buttons={
        Button(funcs.menu,nil,nil,200,50,'MENU','center','h3',l.graphics.getWidth()/2.25,200,0,0),
        Button(funcs.changeGameLevel,nil,nil,200,50,'HARD LEVEL','center','h3',l.graphics.getWidth()/2.25,400,0,0),
    }
    return{

        run=function(self,clickedMouse)
            local mouse_x,mouse_y=l.mouse.getPosition()
            
            for index, button in ipairs(buttons) do
                if button:checkHover(mouse_x,mouse_y,cursor_radius) then
                    
                    if clickedMouse then
                        button:click()
                    end

                    button:setTextColor(0,1,0)
                    button:setButtonColor(0.5,0.4,0.5)

                else
                    button:setTextColor(1,1,1)
                    button:setButtonColor(0,0,0)
                end
            end
        end,

        draw=function()
            for _, button in ipairs(buttons) do
                button:draw()
            end
        end
    }
end

return Settings