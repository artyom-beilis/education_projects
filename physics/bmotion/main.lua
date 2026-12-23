function draw_car(x,y)
  love.graphics.line(x,y,
                     x+50,y,
                     x+50,y-8,
                     x+30,y-10,
                     x+25,y-20,
                     x,y-20,
                     x,y)
  love.graphics.circle("line",x+10,y+5,5)
  love.graphics.circle("line",x+40,y+5,5)
end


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
  
  for i=1,particles do
    
    love.graphics.circle('line',cx + px[i]*scale,py[i]*scale + cy,3)
  end
end