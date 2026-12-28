io.stdout:setvbuf("no")




function love.load()
local DW, DH = love.window.getDesktopDimensions(1) 
area_size = math.floor(math.min(DW,DH)*0.8)
love.window.setMode(area_size,area_size)
love.window.setTitle("Rotation")
  main_font = love.graphics.newFont('assets/fonts/DejaVuSans.ttf',20)
   love.graphics.setFont(main_font)
state = 0
vis_accel = false

position = 0
p_ref = 0
cur_time  = 0
delay_show = 0.3
angular_velocity = math.pi / 4
radius_limit = area_size * 0.4
radius = math.floor(radius_limit * 0.7  / 10) * 10

buttons = {
    { key = 'up', label = 'ω+'},
    { key = 'down', label = 'ω-'},
    { key = 'right', label = 'R+'},
    { key = 'left', label = 'R-'},
    { key = 'space', label = 'Vis'},
    { key = 'm', label = 'A/V'}
}

end
    
function on_key(key, scancode, isrepeat)
if( key == 'm' or key == 'M') then
        vis_accel = not vis_accel
      end  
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
      local av_limit = math.pi / 2
      if key == 'up' and angular_velocity < av_limit then
        angular_velocity = angular_velocity +  av_delta
    end
      if key == 'down' and  angular_velocity >  - av_limit then
          angular_velocity = angular_velocity - av_delta
        end
      if (key == '=' or key == 'right') and radius < radius_limit then
        radius = radius + 10
      end
      if (key == '-' or key == 'left')  and radius > 50  then
        radius = radius - 10
      end
        
    end
  end
    
function love.keypressed(key, scancode, isrepeat)
  on_key(key)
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

function show_object(ang_pos,show_accel)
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
    if show_accel then
    love.graphics.setColor(1,0,0)
      draw_vector(cx+x ,cy+y,ax,ay)
end      
  else
    love.graphics.setColor(1,1,0)
    love.graphics.line(cx+x ,cy+y,cx,cy)
end    
  return vx, vy
end

function draw_buttons()
  local margin_y = 5
  local margin_x = 10
  local button_width = 0
  local button_height= main_font:getHeight() * 2
  for i = 1,#buttons do
    local text_w = main_font:getWidth(buttons[i].label)
    button_width = math.max(text_w,button_width)
  end
  button_width = button_width + margin_x
  button_height = button_height + margin_y
    local width, height = love.graphics.getDimensions()
    for i=1,#buttons do
      local x0 = width - button_width - margin_x
      local y0 = (i-1)*button_height - margin_y
      buttons[i].x0 = x0
      buttons[i].y0 = y0
      buttons[i].x1 = x0 + button_width
      buttons[i].y1 = y0 + button_height
      love.graphics.rectangle('line',x0,y0,button_width,button_height)
      text_at(x0 + button_width / 2, y0 + button_height / 2,buttons[i].label)
    end
  end


function draw_scale()
  local start_x = 50
  local start_y = 10
  local tick = 5
  local full_range = 100
  for i=0,full_range,100 do
  local tx = start_x + i
  local ty = start_y
  love.graphics.line(tx,  start_y,tx , start_y + tick)
  local msg= string.format('%d',i)
  if i > 0 then
    msg = msg .. 'mm'
end    
  local text_w = main_font:getWidth(msg)
    love.graphics.print(msg,tx - text_w / 2,ty + tick)
  
end
love.graphics.line(start_x,start_y,start_x + full_range, start_y)
  
  end



function love.mousepressed(x, y, but_id)
  if but_id ~= 1 then
    return
  end
  for i=1,#buttons do
    local button = buttons[i]
    if button.x0 <= x and x <= button.x1 and button.y0 <= y and y <= button.y1 then
      on_key(button.key)
      end
  end
  end


function show_calc(msg)
  local margin = 10
  local text_w, wrappedLines = main_font:getWrap(msg, 500)
  local text_H = main_font:getHeight() * #wrappedLines
  local width, height = love.graphics.getDimensions()
  love.graphics.print(msg,width -margin - text_w,height - text_H - margin)

end  


  function love.draw()
  local width, height = love.graphics.getDimensions()
  local cx = width * 0.5
  local cy = height * 0.5
  love.graphics.setLineWidth(2)
  love.graphics.setColor(0,1,1)
  draw_scale()
  love.graphics.circle('line',cx,cy,radius)
  
  love.graphics.setColor(1,1,1)
  local numbers = string.format('ω=%.2f π/s\nR=%0.0f mm\nV=%.0f mm/s\nA=%0.0f mm/s² ',angular_velocity / math.pi, radius, radius * angular_velocity, (radius * angular_velocity*angular_velocity))
  
love.graphics.print(numbers,50, 50)
  
  local numbers_plus = ''
  
  if state > 0 then
    if vis_accel then
      numbers_plus = numbers_plus .. 'α = ω Δt\nV=R ω\nΔV ≈ V⋅α = (Rω)⋅(ωΔt) = R ω²Δt\n=A = ΔV / Δt = R ω²'
    else -- vis velocity
      numbers_plus = numbers_plus .. 'α = ω Δt\nΔp ≈ R α = R ω Δt'
      numbers_plus = numbers_plus.. '\nV = Δp / Δt = ( R ω Δt) / Δt =  R ω\nV=R ω'
 end     

if numbers_plus ~= ''then
  numbers_plus = 'Δt is small!\n' .. numbers_plus
  show_calc(numbers_plus)
  end
end  
  
  local ref_vx = 0
  local cur_vx = 0
  local ref_vy = 0
  local cur_vy = 0
  if state > 0 then
    ref_vx, ref_vy =  show_object(p_ref)
end

  cur_vx, cur_vy  =show_object(position,true)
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

draw_buttons()  
end
