local l=require'love'

local Button=require "components.Button"


function Menu(game,player)
    
    local funcs={
        newGame=function ()
            game:startNewGame(player)
        end,
        settings=function ()
            game:changeGameState('settings')
        end,
        quitGame=function ()
            l.event.quit()
        end
    }
    
    local buttons={
        Button(funcs.newGame,nil,nil,l.graphics.getWidth()/3,50,'New Game','center','h3',l.graphics.getWidth()/3,l.graphics.getHeight()*0.25),
        Button(funcs.settings,nil,nil,l.graphics.getWidth()/3,50,'Settings','center','h3',l.graphics.getWidth()/3,l.graphics.getHeight()*0.4),
        Button(funcs.quitGame,nil,nil,l.graphics.getWidth()/3,50,'Quit Game','center','h3',l.graphics.getWidth()/3,l.graphics.getHeight()*0.55),
    }

    return{

        focused='',

        run=function(self,clicked)
            local mouse_x,mouse_y=l.mouse.getPosition()

            for name,button in pairs(buttons) do
                if button:checkHover(mouse_x,mouse_y,cursor_radius) then
                    if clicked then
                        button:click()
                    end

                    self.focused=name

                    button:setTextColor(0.8,0.3,0.4)
                else
                    button:setTextColor(1,1,1)
                end
            end
        end,

        draw=function(self)
            for _,button in pairs(buttons)do
                button:draw()
            end
        end
    }
end

return Menu