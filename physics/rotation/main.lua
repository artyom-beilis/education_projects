io.stdout:setvbuf("no")




function love.load()
love.window.setMode(900,900)
love.window.setTitle("Rotation")
  main_font = love.graphics.newFont('assets/fonts/DejaVuSans.ttf',20)
   love.graphics.setFont(main_font)
state = 0
vis_accel = true

position = 0
p_ref = 0
cur_time  = 0
delay_show = 0.3
angular_velocity = math.pi / 4
radius = 200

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
      if( key == 'm' or key == 'M') then
        vis_accel = not vis_accel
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
function text_at(x,y,msg)
  local text_h = main_font:getHeight()
  local text_w = main_font:getWidth(msg)
  love.graphics.print(msg,x - text_w / 2,y - text_h / 2)

end

function write_angle(x0,y0,x1,y1,x2,y2,vmsg)
  local x=(x0 + x1 +x2) / 3
  local y=(y0 + y1 +y2) / 3
  local xp = (x0 + x1) / 2
  local dx = (xp - x2) / 4
  local yp = (y0 + y1) / 2
  local dy = (yp - y2) / 4
  local msg = 'α'
  text_at(x,y,msg)
  text_at(xp + dx, yp + dy,vmsg)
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
  local ax = -math.sin(ang_pos)*radius*angular_velocity*angular_velocity
  local ay = -math.cos(ang_pos)*radius*angular_velocity*angular_velocity
  
  love.graphics.circle('line',cx + x, cy + y,5)
  love.graphics.setColor(0,1,0)
  if vis_accel then
    draw_vector(cx + x, cy + y, vx, vy)
    if state == 0 then
    love.graphics.setColor(1,0,0)
      draw_vector(cx+x ,cy+y,ax,ay)
end      
  else
    love.graphics.setColor(1,1,0)
    love.graphics.line(cx+x ,cy+y,cx,cy)
end    
  return vx, vy
end


  function love.draw()
  local width, height = love.graphics.getDimensions()
  local cx = width * 0.5
  local cy = height * 0.5
  love.graphics.setLineWidth(2)
  love.graphics.setColor(0,1,1)
  love.graphics.circle('line',cx,cy,radius)
  
  love.graphics.setColor(1,1,1)
  local numbers = string.format('ω=%.2f π/s\nR=%0.0f px\nV=%.0f px/s\nA=%0.0f px/s^2 ',angular_velocity / math.pi, radius, radius * angular_velocity, (radius * angular_velocity*angular_velocity))
  if state > 0 then
    if vis_accel then
      numbers = numbers .. '\n\nα = ω Δt\nV=R ω\nΔV ≈ V⋅α = (Rω)⋅(ωΔt) = R ω²Δt\n=A = ΔV / Δt = R ω²'
    else -- vis velocity
      numbers = numbers .. '\n\nα = ω Δt\nΔp ≈ R α = R ω Δt'
      numbers = numbers.. '\nV = Δp / Δt = ( R ω Δt) / Δt =  R ω\nV=R ω'
 end     
  end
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
     if state >= 2 then
    if vis_accel then
      
      love.graphics.setColor(1,0,1)
        draw_vector(cx + x,cy + y,ref_vx,ref_vy)
          love.graphics.setColor(0,0,1)
        draw_vector(cx + x + ref_vx,cy + y + ref_vy,cur_vx - ref_vx,cur_vy - ref_vy)
        
        write_angle(cx + x + ref_vx,
                    cy + y + ref_vy,
                    cx + x + cur_vx,
                    cy + y + cur_vy,
                    cx + x, cy + y,'ΔV' )
        
        
      else
        local ref_x, ref_y = xy_from_pos(p_ref)
                          love.graphics.setColor(0.7,0.7,1)
        write_angle(cx + ref_x, cy + ref_y, cx+x,cy+y,cx,cy,'Δp')
                  love.graphics.setColor(0,0,1)
        draw_vector(cx + ref_x, cy + ref_y,x - ref_x,y - ref_y)
      
      end
  end
    love.graphics.setColor(1,1,0)
    love.graphics.circle('line',cx, cy,5)
  love.graphics.setColor(0,1,0)

  
end
