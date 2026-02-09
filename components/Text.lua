local l=require('love')

--[[
    PARAMETERS:
    -> text: string - text to be displayed (required)
    -> x: number - x position of text (required)
    -> y: number - y position of text (required)
    -> font_size: string (optional)
        default: "p"
        options: "h1"-"h6", "p"
    -> fade_in: boolean - Should text fade in (optional)
        default: false
    -> fade_out: boolean - Should text fade in (optional)
        default: false
    -> wrap_width: number - Whe should text break (optional)
        default: love.graphics.getWidth() [window width]
    -> align: string - Align text to location (optional)
    -> opacity: number (optional)
        default: 1
        options: 0.1 - 1
        NB: Setting fade_in = true will overwrite this to 0.1
 ]]
function Text(text,x,y,font_size,fade_in,fade_out,wrap_width,align,opacity)
    font_size=font_size or 'p'
    fade_in =fade_in  or false --появление
    fade_out=fade_out  or false -- исчезновение
    wrap_width=wrap_width or l.graphics.getWidth()
    align=align or 'left'
    opacity=opacity or 1

    local TEXT_FADE_DUR=5

    local fonts={
        h1=l.graphics.newFont(60),
        h2=l.graphics.newFont(50),
        h3=l.graphics.newFont(40),
        h4=l.graphics.newFont(30),
        h5=l.graphics.newFont(20),
        h6=l.graphics.newFont(10),
        p=l.graphics.newFont(16)
    }

    if fade_in then
        opacity=0.1
    end

    return {
        text=text,
        x=x,
        y=y,
        opacity=opacity,
        colors={
            r=1,
            g=1,
            b=1
        },

        setColor=function(self,red,green,blue)
            self.colors.r=red
            self.colors.g=green
            self.colors.b=blue
        end,

        draw = function (self,tbl_text,index)
        if self.opacity>0 then
        -- only render text if visible, otherwise skip it
        if fade_in then
                -- добавляем по чуть чуть видимости если текст видно не полностью
                if self.opacity < 1 then
                    self.opacity = self.opacity + (1 / TEXT_FADE_DUR / l.timer.getFPS())
                else
                    fade_in = false
                end
                --если текст видно полностью убавляем видимость               
            elseif fade_out then
                self.opacity = self.opacity - (1 / TEXT_FADE_DUR / l.timer.getFPS())
            end

            l.graphics.setColor(self.colors.r,self.colors.g,self.colors.b,self.opacity)
            l.graphics.setFont(fonts[font_size])
            l.graphics.printf(self.text,self.x,self.y,wrap_width,align)
            l.graphics.setFont(fonts['p'])
        else
            --если текст полностью прозрачен удаляем его и возвращаем фолс
            table.remove(tbl_text,index)
            return false
        end

        return true
    end
    }
end

return Text