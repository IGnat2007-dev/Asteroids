require'globals'
local l=require 'love';

function Asteroids(x,y,ast_size,level)

    local ASTEROID_VERT=10 --Базовое количество вершин
    local ASTEROID_JAG=0.4 --Коэффицент неровности
    local ASEROID_SPEED=math.random(50)+(level * 3)+35 --Скорость зависящая от уровня сложности

    local vert=math.floor(math.random(ASTEROID_VERT+1)+ASTEROID_VERT/2) --высчитываем количество вершин от 5 до 15 чтобы астероиды были разными 

    local offset={}
    for i=1,vert+1,1 do
        -- Диапазон [1 - JAG, 1 + JAG]
        table.insert(offset, 1 + (math.random() * 2 - 1) * ASTEROID_JAG)
    end --self.offset: Массив коэффициентов (обычно от 0.6 до 1.4), которые случайным образом меняют длину радиуса для каждой вершины.
 

    local vel=-1
    if math.random()<0.5 then
        vel=1
    end --переменная vel заставляет астероиды двигаться или вращаться в разные стороны (лево или право шанс 50% (math.random()<0.5))

    local angle=math.rad(math.random(360)) --рандомный угол направления астероида
    return{
        x=x,
        y=y,
        angle=angle, --angle: Угол поворота всего объекта (в радианах). Позволяет астероиду вращаться.
        -- x_vel = ASEROID_SPEED * vel
        -- y_vel = ASEROID_SPEED * vel
        x_vel = ASEROID_SPEED * math.cos(angle),--астероид двигается в направлении носа а направление носа это рандом
        y_vel = ASEROID_SPEED * math.sin(angle),-- по у
        radius=math.ceil(ast_size/2),--ceil округляет число в большую сторону
        vert=vert,
        offset=offset,
        level=level,

        draw=function(self,faded)
            local opacity=1

            if faded then
                opacity=0.2
            end

            l.graphics.setColor(186/255,189/255,182/255,opacity)

            --self.radius*self.offset[1]-РЕГУЛИРУЕТ ДЛИНУ ЛИНИИ,*math.cos(self.angle)-РЕГУЛИРУЕТ НАКЛОН ЛИНИИ
            local points={
                self.x+self.radius*self.offset[1]*math.cos(self.angle),
                self.y+self.radius*self.offset[1]*math.sin(self.angle)
            }

            --расчитываем средний шаг
            local angle_step=(math.pi*2)/self.vert

            for i=1,self.vert-1 do
                -- Угол для текущей вершины 
                local current_angle=self.angle+i*angle_step

                local radius=self.radius*self.offset[i+1]

                table.insert(points,self.x+radius*math.cos(current_angle))
                table.insert(points,self.y+radius*math.sin(current_angle))
            end
            l.graphics.polygon(
                'line',
                points
            )

            if show_debugging then
                l.graphics.setColor(1,0,0)

                l.graphics.rectangle('fill',self.x - 1,self.y-1,2,2)

                l.graphics.circle('line',self.x,self.y,self.radius)
            end
        end,

        move=function(self,dt)
            self.x=self.x+self.x_vel*dt
            self.y=self.y+self.y_vel*dt

            local rotation=0.8
            self.angle=self.angle+rotation*dt
        
            if self.x+self.radius<0 then
                self.x=l.graphics.getWidth()+self.radius 
            elseif self.x-self.radius>l.graphics.getWidth() then
                    self.x=0-self.radius
            end
            
            if self.y+self.radius<0 then
                    self.y=l.graphics.getHeight()+self.radius
            elseif self.y-self.radius> l.graphics.getHeight() then
                    self.y=0-self.radius
            end
        end,

        destroy=function(self,asteroids_tbl,index,game)
            
            if self.radius>MIN_ASTEROID_SIZE then
                table.insert(asteroids_tbl,Asteroids(self.x,self.y,self.radius,self.level))
                
                table.insert(asteroids_tbl,Asteroids(self.x,self.y,self.radius,self.level))
            end

            if self.radius>=ASTEROID_SIZE /2  then
                game.score=game.score+20
            elseif self. radius<=MIN_ASTEROID_SIZE then
                game.score=game.score+40
            else
                game.score=game.score+30
            end

            if game.score >game.high_score then
                game.high_score=game.score
            end

            table.remove(asteroids_tbl,index)
        end

        
    }
    
end

return Asteroids