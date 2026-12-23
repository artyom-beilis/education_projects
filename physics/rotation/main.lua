io.stdout:setvbuf("no")




function love.load()
love.window.setMode(900,900)
love.window.setTitle("Rotation")

state = 0

position = 0
p_ref = 0
cur_time  = 0
delay_show = 0.3
angular_velocity = math.pi / 4
radius = 150

end
    
function love.keypressed(key, scancode, isrepeat)
  local av_delta = math.pi / 32
    if key == 'space' then
      if state == 0 then
        p_ref = position
        pref_time = cur_time
        state = 1
      else
        state = 0
      end
    end
    if state == 0 then
      if key == 'up' then
        angular_velocity = angular_velocity +  av_delta
    end
      if key == 'down' then
          angular_velocity = angular_velocity - av_delta
        end
      if key == '=' or key == 'right' then
        radius = radius + 10
      end
      if (key == '-' or key == 'left')  and radius > 50  then
        radius = radius - 10
      end
    end
  end
    
    
function love.update(dt)
  cur_time = cur_time+ dt
 
 if state == 1 and cur_time - pref_time > delay_show then
    state = 2
   end
 
  if state <= 1 then
    position = position + angular_velocity * dt
  end
  
end


function rotate(x,y,angle)
  local ca = math.cos(angle)
  local sa = math.sin(angle)
  local xr =  x * ca + y * sa
  local yr =  x * -sa + y * ca
  return xr, yr
end

function draw_vector(x0,y0,vx,vy)
  local tx = x0 + vx
  local ty = y0 + vy
  av = math.sqrt(vx*vx + vy*vy)
  local nx = vx / av
  local ny = vy / av
  
  love.graphics.line(x0,y0, tx, ty)
  local ang =  math.pi * 3 / 4
  local left_x, left_y = rotate(nx*10,ny*10,ang)
  local right_x, right_y = rotate(nx*10,ny*10, -ang)
  love.graphics.line(tx, ty, tx + left_x, ty + left_y)
    love.graphics.line(tx, ty, tx + right_x, ty + right_y)
  
end


function xy_from_pos(ang_pos)
    local x = math.sin(ang_pos)*radius
  local y = math.cos(ang_pos)*radius
  return x,y
  end

function show_object(ang_pos)
  local width, height = love.graphics.getDimensions()
  local cx = width * 0.5
  local cy = height * 0.5
  local x,y  = xy_from_pos(ang_pos)
  local vx = math.cos(ang_pos)*radius*angular_velocity
  local vy = -math.sin(ang_pos)*radius*angular_velocity
  love.graphics.circle('line',cx + x, cy + y,10)
  love.graphics.setColor(0,1,0)
  draw_vector(cx + x, cy + y, vx, vy)
  return vx, vy
end


  function love.draw()
  local width, height = love.graphics.getDimensions()
  love.graphics.setColor(1,1,1)
  local numbers = string.format('omega=%.0f deg/s\nR=%0.0f px\nV=%.0f px/s\nA=%0.0f px/s^2 ',angular_velocity / math.pi * 180, radius, radius * angular_velocity, (radius * angular_velocity*angular_velocity))
  love.graphics.print(numbers,50,50)
  local ref_vx = 0
  local cur_vx = 0
  local ref_vy = 0
  local cur_vy = 0
  if state > 0 then
    ref_vx, ref_vy =  show_object(p_ref)
end

  cur_vx, cur_vy  =show_object(position)
  local x,y  = xy_from_pos(position)
  local cx = width * 0.5
  local cy = height * 0.5
  local ax = -math.sin(position)*radius*angular_velocity*angular_velocity
  local ay = -math.cos(position)*radius*angular_velocity*angular_velocity
     if state >= 2 then
  love.graphics.setColor(1,0,1)
      draw_vector(cx + x,cy + y,ref_vx,ref_vy)
        love.graphics.setColor(0,0,1)
      draw_vector(cx + x + ref_vx,cy + y + ref_vy,cur_vx - ref_vx,cur_vy - ref_vy)
  end
  love.graphics.setColor(1,1,0)
  love.graphics.circle('line',cx, cy,5)
  love.graphics.setColor(0,1,0)
  love.graphics.setColor(1,0,0)
  draw_vector(cx+x ,cy+y,ax,ay)
  
end