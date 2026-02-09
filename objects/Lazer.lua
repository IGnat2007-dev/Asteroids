local l=require 'love'

function Lazer(x,y,angle)
    local LAZER_SPEED=500
    local exploadingEnum={
        not_exploading=0,
        exploading=1,
        done_exploading=2
    }
    
    local EXPLOAD_DUR=0.4

    return {
        x=x,
        y=y,  --если бы не было cos/sin(angle) то точка летела бы с большей скоростью и в неправильном направлении 
        x_vel=LAZER_SPEED*math.cos(angle)/l.timer.getFPS(),
        y_vel=-LAZER_SPEED*math.sin(angle)/l.timer.getFPS(),
        distance=0,
        exploading=exploadingEnum.not_exploading,
        expload_time=0,

        draw=function(self,faded)
            local opacity=1

            if faded then 
                opacity=0.2
            end

            if self.exploading<1 then
                l.graphics.setColor(1,1,1,opacity)
    
                l.graphics.setPointSize(3)
    
                l.graphics.points(self.x,self.y)
                
            else
                l.graphics.setColor(1,104/255,0,opacity)
                l.graphics.circle('fill',self.x,self.y,7*1.5)


                l.graphics.setColor(1,234/255,0,opacity)
                l.graphics.circle('fill',self.x,self.y,7)
            end
        end,

        move=function(self)
            self.x=self.x+self.x_vel
            self.y=self.y+self.y_vel

            if self.expload_time>0 then
                self.exploading=exploadingEnum.exploading  
            end

            self.distance=self.distance+math.sqrt((self.x_vel^2)+(self.y_vel^2)) -- math sqrt вычисляет квадратный корень числа

            if self.x<0 then
                self.x=l.graphics.getWidth()+1
            elseif self.x-1>l.graphics.getWidth() then
                self.x=-1
            end

            if self.y<0 then
                self.y=l.graphics.getHeight()+1
            elseif self.y+1>l.graphics.getHeight() then
                self.y=0
            end
        end,

        expload =function(self)
            self.expload_time=math.ceil(EXPLOAD_DUR*(l.timer.getFPS()/100))

            if self.expload_time>EXPLOAD_DUR then
                self.exploading=exploadingEnum.done_exploading
            end
        end
    }
end
return Lazer