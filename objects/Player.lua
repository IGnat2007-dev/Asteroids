---@diagnostic disable: lowercase-global
local l=require 'love'
local Lazer=require('objects.Lazer')

function Player(num_lives)
local SHIP_SIZE=30
local EXPLOAD_DUR=3
local VIEW_ANGLE=math.rad(90)--куда смотрит наш корабль прямо,вниз,по деагонали и т.д
local LAZER_DISTANCE=0.6
local MAX_LAZER=5
local USABLE_BLINKS=10*2


return {
    x=l.graphics.getWidth()/2,
    y=l.graphics.getHeight()/2,
    radius=SHIP_SIZE/2,
    angle=VIEW_ANGLE,
    rotation=0,
    expload_time=0,
    exploading=false,
    lazers={},
    invincible=true,
    invincible_seen=true,
    time_blinked=USABLE_BLINKS,
    thrusting=false,
    thrust={
        x=0,
        y=0,
        speed=10,
        big_flame=false,
        flame=2.0
    },
    lives=num_lives or 3,

    drawFlameThrust=function(self,fillType,color)
        if self.invincible_seen then
            table.insert(color,0.5)
        end

        l.graphics.setColor(color)

        l.graphics.polygon(
        fillType,
        self.x-self.radius * (2/3*math.cos(self.angle)+0.5*math.sin(self.angle)),
        self.y+self.radius * (2/3*math.sin(self.angle)-0.5*math.cos(self.angle)),
        self.x-self.radius * self.thrust.flame*math.cos(self.angle),
        self.y+self.radius * self.thrust.flame*math.sin(self.angle),
        self.x-self.radius * (2/3*math.cos(self.angle)-0.5*math.sin(self.angle)),
        self.y+self.radius * (2/3*math.sin(self.angle)+0.5*math.cos(self.angle))
    )
    end,

    shootLazer=function(self)
        if #self.lazers <=MAX_LAZER then
           table.insert(self.lazers,1,Lazer(
            self.x,
            self.y,
            self.angle
        ))
        end
    end,

    destroyLazer=function(self,index)
        table.remove(self.lazers,index)
    end,

    draw=function (self,faded)
        local opacity=1

        if faded then
            opacity=0
        end
        if not self.exploading then
            if self.thrusting then
            if not self.thrust.big_flame then
                
                self.thrust.flame=self.thrust.flame-1/l.timer.getFPS()
                if self.thrust.flame<1.5 then
                    self.thrust.big_flame=true
                end
            else
            self.thrust.flame=self.thrust.flame+1/l.timer.getFPS()
            if self.thrust.flame>2.5 then
                self.thrust.big_flame=false
            end
            end
                self:drawFlameThrust('fill',{0.1,0.3,0.6})
                self:drawFlameThrust('line',{1,0.16,0})
            end

            if show_debugging then
            l.graphics.setColor(1,0,0)

            l.graphics.rectangle('fill',self.x - 1,self.y-1,2,2)

            l.graphics.circle('line',self.x,self.y,self.radius)
            end


            if self.invincible_seen then
                l.graphics.setColor(1,1,1,faded and opacity or 0.5)
            else
                l.graphics.setColor(1,1,1,opacity)

            end

            l.graphics.polygon(
            'line', -- умнажаем на угол чтобы обновлять его при вращении 
            self.x+(1.5*self.radius) * math.cos(self.angle),
            self.y-(1.5*self.radius) * math.sin(self.angle),
            self.x-self.radius*(2/3*math.cos(self.angle)+math.sin(self.angle)),
            self.y+self.radius*(2/3*math.sin(self.angle)-math.cos(self.angle)),
            self.x-self.radius*(2/3*math.cos(self.angle)-math.sin(self.angle)),
            self.y+self.radius*(2/3*math.sin(self.angle)+math.cos(self.angle))
            )

            for _,lazer in pairs(self.lazers) do
                    lazer:draw(faded)
            end
        else
            l.graphics.setColor(1,0,0,opacity)
            l.graphics.circle('fill',self.x,self.y,self.radius*1,5)

            l.graphics.setColor(1,158/255,0)
            l.graphics.circle('fill',self.x,self.y,self.radius)

            l.graphics.setColor(1,234/255,0)
            l.graphics.circle('fill',self.x,self.y,self.radius*0.5)
            
        end
    end,
    
    drawLives=function(self,faded)
        local opacity=1

        if faded then
            opacity=0
        end

        if self.lives==2 then
            l.graphics.setColor(1,1,0.5,opacity)
        elseif self.lives==1 then
            l.graphics.setColor(1,0.2,0.2,opacity)
        else
            l.graphics.setColor(1,1,1,opacity)
        end

        local x_pos,y_pos=45,30

        for i=1,self.lives do

            if self.exploading then
                if i==self.lives then
                    l.graphics.setColor(1,0,0,opacity)
                end
            end
        l.graphics.polygon(
            'line', -- умнажаем на угол чтобы обновлять его при вращении 
            (i*x_pos)+(1.5*self.radius) * math.cos(VIEW_ANGLE),
            y_pos-(1.5*self.radius) * math.sin(VIEW_ANGLE),
            (i*x_pos)-self.radius*(2/3*math.cos(VIEW_ANGLE)+math.sin(VIEW_ANGLE)),
            y_pos+self.radius*(2/3*math.sin(VIEW_ANGLE)-math.cos(VIEW_ANGLE)),
            (i*x_pos)-self.radius*(2/3*math.cos(VIEW_ANGLE)-math.sin(VIEW_ANGLE)),
            y_pos+self.radius*(2/3*math.sin(VIEW_ANGLE)+math.cos(VIEW_ANGLE))
            )

        end
    end,

    movePlayer=function(self,dt)

        if self.invincible then
            self.time_blinked=self.time_blinked-dt*2

            if math.ceil(self.time_blinked)%2==0 then
                self.invincible_seen=false
            else
                self.invincible_seen=true
            end

            if self.time_blinked<=0 then
                self.invincible=false
            end
            
        else
            self.time_blinked=USABLE_BLINKS
            self.invincible_seen=false
        end

        self.exploading=self.expload_time>0
        
        if not self.exploading then
            local FPS=l.timer.getFPS()
            local friction=0.8 --трение

            self.rotation=2 * math.pi/FPS

            if l.keyboard.isDown('a') or l.keyboard.isDown('left') then
                self.angle=self.angle+self.rotation
            end

            if l.keyboard.isDown('d') or l.keyboard.isDown('right') then
                self.angle=self.angle-self.rotation
            end

            if self.thrusting then ---math.cos/sin нужно для того чтобы игрок двигался строго в сторону носа
                self.thrust.x=self.thrust.x+self.thrust.speed*math.cos(self.angle)/FPS
                self.thrust.y=self.thrust.y-self.thrust.speed*math.sin(self.angle)/FPS
            else
                if self.thrust.x ~=0 or self.thrust.y~=0 then
                    self.thrust.x=self.thrust.x-friction*self.thrust.x/FPS

                    self.thrust.y=self.thrust.y-friction*self.thrust.y/FPS
                end
            end

            self.x=self.x+self.thrust.x
            self.y=self.y+self.thrust.y

            if self.x+self.radius<0 then
                self.x=l.graphics.getWidth()+self.radius
            elseif self.x-self.radius>l.graphics.getWidth() then
                self.x=-self.radius
            elseif self.y+self.radius<0 then
                self.y=l.graphics.getHeight()+self.radius
            elseif self.y-self.radius> l.graphics.getHeight() then
                self.y=-self.radius
            end

        end

        for index,lazer in pairs(self.lazers) do
            
            if lazer.distance>LAZER_DISTANCE*l.graphics.getWidth() and (lazer.exploading==0) then
            lazer:expload()
            end

            if lazer.exploading==0 then
                lazer:move()
            elseif lazer.exploading==2 then
                self.destroyLazer(self,index)
            end
        end
    end,

    expload=function(self,dt)
        self.expload_time=math.ceil(EXPLOAD_DUR * (dt*10000))
    end
}
end

return Player