io.stdout:setvbuf("no")
function elastic_collition(m1,m2,v1,v2)
  return (m1 - m2) * v1 /(m1+m2) + 2 * m2 * v2 / (m1+m2)
end

function collides(x,y)
dx = (x-bx) 
dy = (y-by) 
return dx*dx + dy*dy < R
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



function love.load()
  love.window.setMode(850,850)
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
  particles = 1000
  speed = 100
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
  local x,y
  repeat
    x=math.random() *  field
    y=math.random() *  field
until not collides(x,y)
px[i] = x
py[i]=y
pvx[i]=(math.random() * 2 - 1) * speed
pvy[i]=(math.random() * 2 - 1) * speed
end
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
end