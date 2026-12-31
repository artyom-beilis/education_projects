io.stdout:setvbuf("no")
function elastic_collition(m1,m2,v1,v2)
  return (m1 - m2) * v1 /(m1+m2) + 2 * m2 * v2 / (m1+m2)
end

function collides(x,y)
dx = (x-bx) 
dy = (y-by) 
return dx*dx + dy*dy < R
end


function on_key(key, scancode, isrepeat)
  
  if key == 'up' and particles < particles_max then
      local newp = particles + particles_min
        for i=particles + 1, newp do
        create_particle(i)
      end
      particles = newp
  elseif key == 'down' and  particles > particles_min then
    particles = particles - particles_min
  end
  
  local prev_speed = speed

if key == 'right'and speed < speed_max then
speed = speed + speed_min
elseif key == 'left' and speed >  speed_min then
    speed = speed - speed_min
end    
if prev_speed ~= speed then
  local speed_scale = speed /  prev_speed
    for i=1,particles do
      pvx[i] = pvx[i] * speed_scale
      pvy[i] = pvy[i] * speed_scale
    end
  end
end
function love.keypressed(key, scancode, isrepeat)
  on_key(key)
end    


function collision(i)
  local nx =bx - px[i]
  local ny =by - py[i]
  local  na = math.sqrt(nx*nx + ny*ny)
  if na > R then
    return
  end
  nx = nx / na
  ny = ny / na
  
  
  local vel_p = pvx[i]*nx + pvy[i] * ny
  local vel_b = bvx*nx + bvy * ny
  
  local new_vp = elastic_collition(M_p,M_b,vel_p,vel_b)
  local new_vb = elastic_collition(M_b,M_p,vel_b,vel_p)
    local dvp = new_vp - vel_p
    local dvb = new_vb - vel_b
    bvx = bvx + dvb * nx
    bvy = bvy + dvb * ny
    pvx[i] = pvx[i] + nx * dvp
    pvy[i] = pvy[i] + ny * dvp
    
    -- move particle outside
    local delta = 2*(R - na)
    px[i] = px[i] - nx * delta
    py[i] = py[i] - ny * delta
    
end

function wrap_range(pos,vel)
  if pos < 0 then
    pos = -pos
    vel = math.abs(vel)
  end
  if pos > field then
    pos = field - (pos - field)
    vel = - math.abs(vel)
  end
  return pos, vel
end



function create_particle(i)
  local x,y
  repeat
    x=math.random() *  field
    y=math.random() *  field
until not collides(x,y)
px[i] = x
py[i]=y
pvx[i]=love.math.randomNormal(speed,0)
pvy[i]=love.math.randomNormal(speed,0)  
end

function love.load()
local DW, DH = love.window.getDesktopDimensions(1) 
area_size = math.floor(math.min(DW,DH)*0.8)
love.window.setMode(area_size,area_size,{resizable=true})
main_font = love.graphics.newFont('assets/fonts/DejaVuSans.ttf',20)
   love.graphics.setFont(main_font)



  love.window.setTitle('Brownian Motion')
  current_time = 0
  last_rec_time = 0
  queue = {
    xs  = {},
    ys  = {},
    limit =100,
    tail = 0,
}    
  
  M_b = 1000
  M_p = 1
  particles = 100
  particles_max = 500
  particles_min = 50
  speed = 50
  speed_min = 10
  speed_max = 100
field = 1000
R = field * 0.05
bx = field / 2.0
by = field / 2.0
bvx = 0
bvy = 0 
  px={}
  py={}
  pvx = {}
  pvy = {}

  for i =1,particles do
create_particle(i)
end
buttons = {
    { key = 'up', label = 'N+'},
    { key = 'down', label = 'N-'},
    { key = 'right', label = 'T+'},
    { key = 'left', label = 'T-'}
  }
end
    
    
function add_to_queue(x,y)
  local pos = queue.tail % queue.limit
  queue.tail = queue.tail + 1
  queue.xs[pos + 1 ] = x
  queue.ys[pos + 1 ] = y
  end
    
function love.update(dt)
  for i = 1,particles do
    px[i],pvx[i] = wrap_range(px[i] +pvx[i]*dt, pvx[i])
    py[i], pvy[i] = wrap_range(py[i] +pvy[i]*dt,pvy[i])
    bx = bx + bvx * dt
    if (bx - R < 0 and bvx < 0) or (bx + R >field and bvx > 0) then
      bvx = -bvx
    end
    by = by + bvy * dt
    if (by - R < 0 and bvy < 0) or (by + R >field and bvy > 0) then
      bvy = -bvy
    end
    collision(i)
  end
  local rec_delay = 5.0 / queue.limit
  current_time = current_time + dt
  if current_time - last_rec_time > rec_delay then
    add_to_queue(bx,by)
    last_rec_time = current_time
end    
end

function draw_path(cx,cy,scale)
  
  if queue.tail <= 1 then
    return
  end
  local end_pos = queue.tail - 2
  local start_pos =  math.max(0,end_pos - queue.limit + 2)
  for i=start_pos, end_pos do
    local p0 = i % queue.limit  + 1
    local p1 = (i + 1) % queue.limit  + 1
    love.graphics.line(queue.xs[p0]*scale+cx,queue.ys[p0]*scale+cy,queue.xs[p1]*scale+cx,queue.ys[p1]*scale+cy)
    
end    
end

function text_at(x,y,msg)
  local text_h = main_font:getHeight()
  local text_w = main_font:getWidth(msg)
  love.graphics.print(msg,x - text_w / 2,y - text_h / 2)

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



  function love.draw()
  local width, height = love.graphics.getDimensions()
  local size = math.min(width,height)
  scale =  size / field
  local cx = (width - size) / 2
  local cy = (height - size) / 2
  love.graphics.setColor(1,0,0)
  love.graphics.circle('fill',bx * scale + cx, by * scale + cy,R * scale)
  love.graphics.setColor(1,1,1)
love.graphics.rectangle('line',0*scale + cx,0 * scale + cy, field * scale, field * scale)
  love.graphics.setColor(0,0,1)
    
  for i=1,particles do
    
    love.graphics.circle('line',cx + px[i]*scale,py[i]*scale + cy,3)
  end
    love.graphics.setColor(0,1,1)
    draw_path(cx,cy,scale)
    love.graphics.setColor(0,1,0)
    love.graphics.setColor(0,1,0)
    draw_buttons()
end