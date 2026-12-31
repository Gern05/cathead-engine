-- Cathead Engine 2.0.0 - Unified Substepped Physics & Sequential Impulse Solver

local Solver = {}

function Solver.new(ctx)
	local HC = ctx.HC
	local _public = ctx._public
	local _private = ctx._private
	local _instance = ctx._instance
	local _layer = ctx._layer
	local _CE = ctx._CE
	local getPoints = ctx.getPoints
	local approx = ctx.approx
	local Min = ctx.Min
	local Max = ctx.Max
	local candidate_sorter = ctx.candidate_sorter
	local collision_sorter = ctx.collision_sorter
	local collide_linear = ctx.collide_linear
	local collide_angular = ctx.collide_angular

	local move_buffer = {}
	local frame_shifts = setmetatable({}, { __mode = "k" })

	local SOLVER_ITERATIONS = 4
	local PENETRATION_SLOP = 0.001
	local BAUMGARTE_BETA = 0.85
	local RESTITUTION_THRESHOLD = 1.5
	local CONTACT_PROBE = 2.0

	local function isAlive(id)
		return type(id) == "table" and rawget(id, "_type") ~= nil and _public[id] ~= nil and _private[id] ~= nil
	end

	local function isActive(id)
		if not isAlive(id) then return false end
		local pub = _public[id]
		if not pub["active"] then return false end
		local l = _layer[pub["layer"] or 1]
		return not l or l["active"]
	end

	local function recordShift(id, dx, dy, da_rad)
		if not isAlive(id) then return end
		local s = frame_shifts[id]
		if not s then
			s = { dx = 0, dy = 0, da = 0 }
			frame_shifts[id] = s
		end
		s.dx = s.dx + (dx or 0)
		s.dy = s.dy + (dy or 0)
		if da_rad and da_rad ~= 0 then
			s.da = s.da - math.deg(da_rad)
		end
	end

	function Solver.getShift(id)
		if not isAlive(id) then return 0, 0, 0 end
		local s = frame_shifts[id]
		if not s then return 0, 0, 0 end
		return s.dx, s.dy, s.da
	end

	local function canCollide(a, b)
		if not isAlive(a) or not isAlive(b) or a == b then return false end
		local pa, pb = _public[a], _public[b]
		if pa["layer"] ~= pb["layer"] then return false end
		local ca = pa["collisions"]
		return ca ~= nil and (ca[pb["c0"]] or ca[pb["c1"]] or ca[pb["c2"]])
	end

	local function getRadius(id)
		local r = _private[id]["radius"]
		if not r and _private[id]["shape"] then
			local _, _, out_r = _private[id]["shape"]:outcircle()
			r = out_r or 16
			_private[id]["radius"] = r
		end
		return r or 16
	end

	local function checkPlatformOneWay(ent, plat, start_pos, rel_vx, rel_vy)
		local s_ent = _private[ent]["shape"]
		local s_plat = _private[plat]["shape"]
		if not s_ent or not s_plat then return false end

		local p_ent = _public[ent]
		local p_plat = _public[plat]

		local sp_ent = start_pos and start_pos[ent]
		local sp_plat = start_pos and start_pos[plat]

		local ex = sp_ent and sp_ent.x or p_ent["x"]
		local ey = sp_ent and sp_ent.y or p_ent["y"]
		local px = sp_plat and sp_plat.x or p_plat["x"]
		local py = sp_plat and sp_plat.y or p_plat["y"]
		local p_ang = sp_plat and sp_plat.a or p_plat["angle"]

		local v = math.sqrt(0.5)
		local id_x1, id_y1, id_x2, id_y2 = s_ent:bbox()
		if sp_ent then
			local ddx, ddy = ex - p_ent["x"], ey - p_ent["y"]
			id_x1, id_y1, id_x2, id_y2 = id_x1 + ddx, id_y1 + ddy, id_x2 + ddx, id_y2 + ddy
		end

		local candidate_x1, candidate_y1, candidate_x2, candidate_y2 = s_plat:bbox()
		if sp_plat then
			local pdx, pdy = px - p_plat["x"], py - p_plat["y"]
			candidate_x1, candidate_y1, candidate_x2, candidate_y2 = candidate_x1 + pdx, candidate_y1 + pdy, candidate_x2 + pdx, candidate_y2 + pdy
		end

		local was_standing = (_private[ent]["collisions.prev"] and _private[ent]["collisions.prev"][plat])
			or (_private[ent]["collisions"] and _private[ent]["collisions"][plat])
		local depth_tolerance = was_standing and 8.0 or 1.0

		local sa, ca = math.sin(p_ang), -math.cos(p_ang)
		local overlap = (ca <= -v and id_y2 <= candidate_y1 + depth_tolerance)
			or (ca >= v and id_y1 >= candidate_y2 - depth_tolerance)
			or (sa <= -v and id_x2 <= candidate_x1 + depth_tolerance)
			or (sa >= v and id_x1 >= candidate_x2 - depth_tolerance)

		if not overlap then
			if p_ent["shape"] == "circle" then
				if ((ex - px) * sa + (ey - py) * ca) < (p_ent["size.x"] or 1) * 16 - depth_tolerance then
					return false
				end
			else
				local ddx = ex - p_ent["x"]
				local ddy = ey - p_ent["y"]
				local points = getPoints(ent)
				if not points then return false end
				for _, point in ipairs(points) do
					if ((point[1] + ddx) - px) * sa + ((point[2] + ddy) - py) * ca < -depth_tolerance then
						return false
					end
				end
			end
		end


		return true
	end

	local function getContactPoint(a, sa, b, sb, dx, dy, nx, ny)
		local cx, cy
		local cax, cay = sa:center()
		cax, cay = cax + dx, cay + dy

		if _public[a]["shape"] == "circle" then
			local r = getRadius(a)
			cx = cax - nx * r
			cy = cay - ny * r
		else
			local pts = getPoints(a)
			if pts then
				local sum_x, sum_y, cnt = 0, 0, 0
				for _, pt in ipairs(pts) do
					if sb:contains(pt[1], pt[2]) or sb:contains(pt[1] - nx * 0.5, pt[2] - ny * 0.5) then
						sum_x = sum_x + pt[1] + dx
						sum_y = sum_y + pt[2] + dy
						cnt = cnt + 1
					end
				end
				if cnt > 0 then
					cx = sum_x / cnt
					cy = sum_y / cnt
				end
			end
		end

		if _public[b]["shape"] == "circle" then
			local cbx, cby = sb:center()
			local r = getRadius(b)
			local px = cbx + nx * r
			local py = cby + ny * r
			cx = cx and ((cx + px) * 0.5) or px
			cy = cy and ((cy + py) * 0.5) or py
		elseif rawget(b, "_type") ~= "platform" then
			local pts = getPoints(b)
			if pts then
				for _, pt in ipairs(pts) do
					if sa:contains(pt[1], pt[2]) then
						cx = ((cx or (pt[1] - dx)) + pt[1] - dx) * 0.5
						cy = ((cy or (pt[2] - dy)) + pt[2] - dy) * 0.5
					end
				end
			end
		end

		if not cx or not cy then
			cx, cy = sa:support(-nx, -ny)
		end

		return cx, cy
	end

	local function fireCallbacks(a, b, nx, ny, len, vxa, vya, vaa, vxb, vyb, vab)
		if not isAlive(a) or not isAlive(b) then return end
		local pa, pb = _public[a], _public[b]
		local pva, pvb = _private[a], _private[b]
		if not pa["callbacks"] then return end

		if not pva["collisions"][b] or not pvb["collisions"][a] then
			vxa = vxa or (pa["velx"] or 0)
			vya = vya or (pa["vely"] or 0)
			vaa = vaa or (pa["vela"] or 0)
			vxb = vxb or (pb["velx"] or 0)
			vyb = vyb or (pb["vely"] or 0)
			vab = vab or (pb["vela"] or 0)
			if not pva["collisions.prev"][b] or not pvb["collisions.prev"][a] then
				_CE.OnCollideStart(a, b, nx, ny, len, vxa, vya, vaa)
				if isAlive(a) and isAlive(b) then
					_CE.OnCollideStart(b, a, -nx, -ny, len, vxb, vyb, vab)
				end
			end
			if isAlive(a) and isAlive(b) then
				_CE.OnCollide(a, b, nx, ny, len, vxa, vya, vaa)
			end
			if isAlive(a) and isAlive(b) then
				_CE.OnCollide(b, a, -nx, -ny, len, vxb, vyb, vab)
			end
			if isAlive(a) and isAlive(b) then
				pva["collisions"][b] = true
				pvb["collisions"][a] = true
			end
		end
	end

	local detectContact

	local function checkInitialEntityOverlaps(id)
		if not isAlive(id) then return end
		local shape = _private[id]["shape"]
		if not shape then return end

		local candidates = HC.collisions(shape)

		if _private[id]["collisions.prev"] then
			for brod in pairs(_private[id]["collisions.prev"]) do
				if isAlive(brod) and _private[brod]["shape"] and canCollide(id, brod) then
					local s_brod = _private[brod]["shape"]
					if not candidates[s_brod] then
						local hit, dx, dy = detectContact(id, shape, brod, s_brod, _public[id]["velx"] or 0, _public[id]["vely"] or 0, 0, true)
						if hit and not (approx(dx) == 0 and approx(dy) == 0) then
							candidates[s_brod] = { x = dx, y = dy }
						end
					end
				end
			end
		end

		local cands = {}
		local id_x1, id_y1, id_x2, id_y2 = shape:bbox()
		local v = math.sqrt(0.5)

		for candidate, sv in pairs(candidates) do
			local dx, dy = sv.x, sv.y
			local brod = candidate["parent"]
			if not brod or not isAlive(brod) or not canCollide(id, brod) then
				brod = nil
			elseif rawget(brod, "_type") == "platform" then
				if not checkPlatformOneWay(id, brod, nil, _public[id]["velx"] or 0, _public[id]["vely"] or 0) then
					brod = nil
				end
			end

			local len = math.sqrt(dx * dx + dy * dy)
			if brod and len > 1e-6 then
				local velx, vely, nx, ny = _public[id]["velx"], _public[id]["vely"], dx / len, dy / len
				local vn_init = velx * nx + vely * ny
				local was_colliding = _private[id]["collisions.prev"] and _private[id]["collisions.prev"][brod]
				if rawget(brod, "_type") == "hitbox" or (vn_init <= 0 and (was_colliding or true)) then
					if not _private[id]["collisions"][brod] or not _private[id]["collisions"][id] then
						cands[#cands + 1] = { brod, nx, ny, len }
					end
				end
			end
		end

		if collision_sorter then
			table.sort(cands, collision_sorter)
		end

		for _, cand in ipairs(cands) do
			local brod, nx, ny, len = cand[1], cand[2], cand[3], cand[4]
			if isAlive(id) and isAlive(brod) then
				if _public[id]["callbacks"] then
					fireCallbacks(id, brod, nx, ny, len)
				else
					_private[id]["collisions"][brod] = true
					_private[brod]["collisions"][id] = true
				end
				if not isAlive(id) then return end
			end
		end
	end

	local function hasStaticObstacle(ent, static_cands, start_pos)
		local s = _private[ent]["shape"]
		if not s then return false end
		local p_ent = _public[ent]
		local evx, evy = p_ent["velx"] or 0, p_ent["vely"] or 0

		if static_cands then
			for _, cand in ipairs(static_cands) do
				local p = cand["parent"]
				if p and isAlive(p) then
					local hit, dx, dy = s:collidesWith(cand)
					if hit and not (approx(dx) == 0 and approx(dy) == 0) then
						if rawget(p, "_type") ~= "platform" or checkPlatformOneWay(ent, p, start_pos, evx, evy) then
							return true
						end
					end
				end
			end
			return false
		end

		local cols = HC.collisions(s)
		for cand, sv in pairs(cols) do
			local p = cand["parent"]
			if p and p ~= ent and isAlive(p) then
				local pt = rawget(p, "_type")
				if pt ~= "hitbox" and pt ~= "entity" and not (approx(sv.x) == 0 and approx(sv.y) == 0) then
					if canCollide(ent, p) then
						if pt ~= "platform" or checkPlatformOneWay(ent, p, start_pos, evx, evy) then
							return true
						end
					end
				end
			end
		end
		return false
	end

	local function movePositionSafe(ent, dx, dy, static_cands, start_pos)
		if math.abs(dx) <= 1e-6 and math.abs(dy) <= 1e-6 then return 0, 0 end
		local ox, oy = ent["x"], ent["y"]
		ent["x"] = ox + dx
		ent["y"] = oy + dy
		if not hasStaticObstacle(ent, static_cands, start_pos) then
			return dx, dy
		end

		local lo, hi = 0, 1
		for _ = 1, 5 do
			local mid = (lo + hi) * 0.5
			ent["x"] = ox + dx * mid
			ent["y"] = oy + dy * mid
			if hasStaticObstacle(ent, static_cands, start_pos) then
				hi = mid
			else
				lo = mid
			end
		end
		local adx, ady = dx * lo, dy * lo
		ent["x"] = ox + adx
		ent["y"] = oy + ady
		return adx, ady
	end

	local function probeContact(s1, s2, vx, vy, reach)
		local hit, dx, dy = s1:collidesWith(s2)
		if hit and not (approx(dx) == 0 and approx(dy) == 0) then
			return true, dx, dy, 0
		end

		local vlen = math.sqrt(vx * vx + vy * vy)
		if vlen > 1e-6 then
			local px, py = (vx / vlen) * reach, (vy / vlen) * reach
			s1:move(px, py)
			local phit, pdx, pdy = s1:collidesWith(s2)
			s1:move(-px, -py)
			if phit and not (approx(pdx) == 0 and approx(pdy) == 0) then
				local plen = math.sqrt(pdx * pdx + pdy * pdy)
				if plen > 1e-6 then
					return true, pdx, pdy, math.max(0, reach - plen)
				end
			end
		end

		return false
	end

	detectContact = function(id1, s1, id2, s2, vx1, vy1, extra_reach, check_centers)
		local reach = CONTACT_PROBE + (extra_reach or 0)
		local ax1, ay1, ax2, ay2 = s1:bbox()
		local bx1, by1, bx2, by2 = s2:bbox()
		if ax2 + reach < bx1 or ax1 - reach > bx2 or ay2 + reach < by1 or ay1 - reach > by2 then
			return false
		end

		local hit, dx, dy, gap = probeContact(s1, s2, vx1, vy1, reach)
		if hit then return true, dx, dy, gap end

		if check_centers then
			local c1x, c1y = s1:center()
			local c2x, c2y = s2:center()
			local to_cx, to_cy = c2x - c1x, c2y - c1y
			if (vx1 * to_cx + vy1 * to_cy) >= -1e-4 then
				return probeContact(s1, s2, to_cx, to_cy, reach)
			end
		end

		return false
	end

	function Solver.move(id, x, y, angle)
		if not isAlive(id) then return end
		local t = rawget(id, "_type")
		if t ~= "entity" and t ~= "collisionbox" and t ~= "platform" and t ~= "hitbox" then return end

		local entry = move_buffer[id]
		if not entry then
			entry = { dx = 0, dy = 0, da = 0 }
			move_buffer[id] = entry
		end
		entry.dx = entry.dx + (x or 0)
		entry.dy = entry.dy + (y or 0)
		entry.da = entry.da + (angle or 0)
	end

	function Solver.clear()
		for k in pairs(move_buffer) do move_buffer[k] = nil end
		for k in pairs(frame_shifts) do frame_shifts[k] = nil end
	end

	local function detectPassenger(id1, id2, kv2, frame_vel, step_disp, start_pos, kin_contacts, passengers)
		if not isAlive(id1) or not isAlive(id2) then return end
		local s1, s2 = _private[id1]["shape"], _private[id2]["shape"]
		if not s1 or not s2 then return end

		local t2 = rawget(id2, "_type")
		local dyn2 = (t2 == "entity")

		local p1 = _public[id1]
		local p2 = _public[id2]

		local fv1 = frame_vel[id1]
		local press_vx1 = fv1 and fv1.vx or (p1["velx"] or 0)
		local press_vy1 = fv1 and fv1.vy or (p1["vely"] or 0)

		local fv2 = dyn2 and frame_vel[id2] or nil
		local press_vx2 = dyn2 and (fv2 and fv2.vx or (p2["velx"] or 0)) or (kv2 and kv2.vx or 0)
		local press_vy2 = dyn2 and (fv2 and fv2.vy or (p2["vely"] or 0)) or (kv2 and kv2.vy or 0)

		if t2 == "platform" then
			local rel_vx = (p1["velx"] or 0) - press_vx2
			local rel_vy = (p1["vely"] or 0) - press_vy2
			if not checkPlatformOneWay(id1, id2, start_pos, rel_vx, rel_vy) then
				return
			end
		end

		local d1 = step_disp[id1]
		local d2 = step_disp[id2]

		local nx, ny
		local kc = (not dyn2) and kin_contacts and kin_contacts[id1] and kin_contacts[id1][id2]
		if kc then
			nx, ny = kc.nx, kc.ny
		else
			local extra_reach = 0
			if d1 then extra_reach = extra_reach + math.sqrt(d1.dx * d1.dx + d1.dy * d1.dy) end
			if d2 then extra_reach = extra_reach + math.sqrt(d2.dx * d2.dx + d2.dy * d2.dy) end

			local hit, dx, dy = detectContact(id1, s1, id2, s2, press_vx1, press_vy1, extra_reach, not dyn2)
			-- Если носитель уехал вниз/в сторону на этом микрошаге, прощупываем в сторону его смещения
			if not hit and d2 and (d2.dx ~= 0 or d2.dy ~= 0) then
				hit, dx, dy = detectContact(id1, s1, id2, s2, d2.dx, d2.dy, extra_reach, false)
			end
			if not hit then
				local hit2, dx2, dy2 = detectContact(id2, s2, id1, s1, press_vx2, press_vy2, extra_reach, false)
				if hit2 then
					hit, dx, dy = true, -dx2, -dy2
				end
			end
			if not hit then return end

			local len = math.sqrt(dx * dx + dy * dy)
			if len <= 1e-6 then return end
			nx, ny = dx / len, dy / len
		end

		local tx, ty = -ny, nx

		if t2 == "platform" then
			local p_ang = _public[id2]["angle"] or 0
			local plat_nx, plat_ny = math.sin(p_ang), -math.cos(p_ang)
			if (nx * plat_nx + ny * plat_ny) <= 0.7 then
				return
			end
		end

		local mu1 = math.min(math.max(p1["friction"] or 0, 0), 1)
		local mu2 = math.min(math.max(p2["friction"] or (dyn2 and 0 or 1), 0), 1)
		local grip = math.max(mu1, mu2)
		if grip <= 0 then return end

		local cm1 = p1["collisionmode"] or 0
		local cm2 = dyn2 and (p2["collisionmode"] or 0) or 1

		if cm1 == 2 or (dyn2 and cm2 == 2) then
			return
		end

		local effective_grip
		if not dyn2 then
			effective_grip = (cm1 == 0 or grip >= 0.8) and 1.0 or grip
		else
			effective_grip = ((cm1 == 0 or cm2 == 0) and grip >= 0.8) and 1.0 or grip
		end

		local norm_press_1_on_2 = -(press_vx1 * nx + press_vy1 * ny)
		local tang_speed_1 = math.abs(press_vx1 * tx + press_vy1 * ty)

		local norm_press_2_on_1 = (press_vx2 * nx + press_vy2 * ny)
		local tang_speed_2 = math.abs(press_vx2 * tx + press_vy2 * ty)

		local p1_vn = (p1["velx"] or 0) * nx + (p1["vely"] or 0) * ny
		local rel_vn_cur = p1_vn - (press_vx2 * nx + press_vy2 * ny)
		local carrier_moving_away = d2 and ((d2.dx * nx + d2.dy * ny) < -1e-6)

		local valid_1_on_2
		if not dyn2 then
			local not_jumping = (rel_vn_cur <= 1e-4) or (carrier_moving_away and p1_vn <= 1e-4)
			valid_1_on_2 = not_jumping and ((kc ~= nil) or (norm_press_1_on_2 >= -5.0))
		else
			valid_1_on_2 = (norm_press_1_on_2 > 1e-4) and (norm_press_1_on_2 > tang_speed_1 * 0.5)
		end
		local valid_2_on_1 = dyn2 and (norm_press_2_on_1 > 1e-4) and (norm_press_2_on_1 > tang_speed_2 * 0.5)

		if valid_1_on_2 and (not valid_2_on_1 or norm_press_1_on_2 >= norm_press_2_on_1) then
			passengers[#passengers + 1] = {
				passenger = id1,
				carrier = id2,
				dyn2 = dyn2,
				kv2 = kv2,
				nx = nx,
				ny = ny,
				effective_grip = effective_grip
			}
		elseif valid_2_on_1 then
			passengers[#passengers + 1] = {
				passenger = id2,
				carrier = id1,
				dyn2 = dyn2,
				kv2 = nil,
				nx = -nx,
				ny = -ny,
				effective_grip = effective_grip
			}
		end
	end

	local function solvePairImpulse(id1, id2, kv2, st1, st2, inv_dt, frame_vel, start_pos, kin_contacts, beta_override, iter)
		if not isAlive(id1) or not isAlive(id2) then return end
		local s1, s2 = _private[id1]["shape"], _private[id2]["shape"]
		if not s1 or not s2 then return end

		local t2 = rawget(id2, "_type")
		local dyn2 = (t2 == "entity")

		local p1 = _public[id1]
		local p2 = _public[id2]

		local fv1 = frame_vel[id1]
		local press_vx1 = fv1 and fv1.vx or (p1["velx"] or 0)
		local press_vy1 = fv1 and fv1.vy or (p1["vely"] or 0)

		local fv2 = dyn2 and frame_vel[id2] or nil
		local press_vx2 = dyn2 and (fv2 and fv2.vx or (p2["velx"] or 0)) or (kv2 and kv2.vx or 0)
		local press_vy2 = dyn2 and (fv2 and fv2.vy or (p2["vely"] or 0)) or (kv2 and kv2.vy or 0)

		if t2 == "platform" then
			local rel_vx = (p1["velx"] or 0) - press_vx2
			local rel_vy = (p1["vely"] or 0) - press_vy2
			if not checkPlatformOneWay(id1, id2, start_pos, rel_vx, rel_vy) then
				return
			end
		end

		local hit, dx, dy, gap = detectContact(id1, s1, id2, s2, press_vx1, press_vy1, 0, true)
		if not hit then
			local hit2, dx2, dy2, gap2 = detectContact(id2, s2, id1, s1, press_vx2, press_vy2, 0, true)
			if hit2 then
				hit, dx, dy, gap = true, -dx2, -dy2, gap2
			end
		end
		if not hit then return end

		local len = math.sqrt(dx * dx + dy * dy)
		if len <= 1e-6 then return end

		local nx, ny = dx / len, dy / len
		local tx, ty = -ny, nx

		if t2 == "platform" then
			local p_ang = _public[id2]["angle"] or 0
			local plat_nx, plat_ny = math.sin(p_ang), -math.cos(p_ang)
			if (nx * plat_nx + ny * plat_ny) <= 0.7 then
				return
			end
		end

		local cm1 = p1["collisionmode"] or 0
		local cm2 = dyn2 and (p2["collisionmode"] or 0) or 1

		local inv_m1 = 1 / math.max(1e-4, p1["mass"] or 1)
		local inv_m2 = dyn2 and (1 / math.max(1e-4, p2["mass"] or 1)) or 0

		local inv_I1 = (cm1 == 2) and (1 / math.max(1e-4, p1["inertia"] or 1)) or 0
		local inv_I2 = (dyn2 and cm2 == 2) and (1 / math.max(1e-4, p2["inertia"] or 1)) or 0

		local static_cands1 = st1 and st1.cands_solid or nil
		local static_cands2 = st2 and st2.cands_solid or nil

		local mv1_vx = (st1 and st1.mv_dx or 0) * inv_dt
		local mv1_vy = (st1 and st1.mv_dy or 0) * inv_dt
		local mv1_va = (st1 and st1.mv_da_rad or 0) * inv_dt

		local vx1 = (p1["velx"] or 0) + mv1_vx
		local vy1 = (p1["vely"] or 0) + mv1_vy
		local va1 = ((cm1 == 2) and (p1["vela"] or 0) or 0) + mv1_va

		local mv2_vx, mv2_vy, mv2_va = 0, 0, 0
		local vx2, vy2, va2
		if dyn2 then
			mv2_vx = (st2 and st2.mv_dx or 0) * inv_dt
			mv2_vy = (st2 and st2.mv_dy or 0) * inv_dt
			mv2_va = (st2 and st2.mv_da_rad or 0) * inv_dt
			vx2 = (p2["velx"] or 0) + mv2_vx
			vy2 = (p2["vely"] or 0) + mv2_vy
			va2 = ((cm2 == 2) and (p2["vela"] or 0) or 0) + mv2_va
		else
			vx2 = kv2 and kv2.vx or (p2["velx"] or 0)
			vy2 = kv2 and kv2.vy or (p2["vely"] or 0)
			va2 = kv2 and kv2.va or 0
		end

		local rx1, ry1, rx2, ry2 = 0, 0, 0, 0
		if inv_I1 > 0 or inv_I2 > 0 or va2 ~= 0 then
			local px, py = getContactPoint(id1, s1, id2, s2, dx, dy, nx, ny)
			local cx1, cy1 = s1:center()
			local cx2, cy2 = s2:center()
			rx1, ry1 = px - cx1, py - cy1
			rx2, ry2 = px - cx2, py - cy2
		end

		local vpx1 = vx1 - va1 * ry1
		local vpy1 = vy1 + va1 * rx1
		local vpx2 = vx2 - va2 * ry2
		local vpy2 = vy2 + va2 * rx2

		local rel_vn = (vpx1 - vpx2) * nx + (vpy1 - vpy2) * ny

		local max_gap = dyn2 and 1.0 or 0
		if rel_vn > 0 and gap > max_gap then return end

		if not dyn2 and kin_contacts then
			kin_contacts[id1] = kin_contacts[id1] or {}
			kin_contacts[id1][id2] = { nx = nx, ny = ny }
		end

		local press_1_on_2 = -(press_vx1 * nx + press_vy1 * ny)
		local press_2_on_1 = (press_vx2 * nx + press_vy2 * ny)

		local p1_tang = math.abs(press_vx1 * tx + press_vy1 * ty)
		local p2_tang = math.abs(press_vx2 * tx + press_vy2 * ty)
		local id1_resting_on_2 = (press_1_on_2 > 1e-4) and (press_1_on_2 > p1_tang * 0.5)
		local id2_resting_on_1 = dyn2 and (press_2_on_1 > 1e-4) and (press_2_on_1 > p2_tang * 0.5)

		local blocked1, blocked2 = false, false

		-- Предварительная проверка: не упёрты ли объекты в статику вдоль оси разведения
		local probe_eps = 0.05
		if gap == 0 then
			local ox1, oy1 = id1["x"], id1["y"]
			id1["x"], id1["y"] = ox1 + nx * probe_eps, oy1 + ny * probe_eps
			if hasStaticObstacle(id1, static_cands1, start_pos) then
				blocked1 = true
			end
			id1["x"], id1["y"] = ox1, oy1

			if dyn2 then
				local ox2, oy2 = id2["x"], id2["y"]
				id2["x"], id2["y"] = ox2 - nx * probe_eps, oy2 - ny * probe_eps
				if hasStaticObstacle(id2, static_cands2, start_pos) then
					blocked2 = true
				end
				id2["x"], id2["y"] = ox2, oy2
			end
		end

		-- 1. Позиционное разведение при реальном проникновении
		local w1, w2 = blocked1 and 0 or inv_m1, blocked2 and 0 or inv_m2
		if gap == 0 and len > PENETRATION_SLOP then
			local kin_approaching = (not dyn2) and ((vx2 * nx + vy2 * ny) > 1e-4)
			local pos_beta = beta_override or (dyn2 and BAUMGARTE_BETA or (kin_approaching and 0 or 1.0))
			local corr = (len - PENETRATION_SLOP) * pos_beta

			if dyn2 and not blocked1 and not blocked2 then
				if id1_resting_on_2 and not id2_resting_on_1 then
					w1 = 1.0
					w2 = 0.0
				elseif id2_resting_on_1 and not id1_resting_on_2 then
					w1 = 0.0
					w2 = 1.0
				end
			end

			local w_sum = w1 + w2
			if w_sum > 0 then
				local share1 = w1 / w_sum
				local share2 = w2 / w_sum

				local target1_x, target1_y = nx * corr * share1, ny * corr * share1
				local target2_x, target2_y = -nx * corr * share2, -ny * corr * share2

				local act1_x, act1_y = movePositionSafe(id1, target1_x, target1_y, static_cands1, start_pos)
				recordShift(id1, act1_x, act1_y, 0)
				local rem1_x, rem1_y = target1_x - act1_x, target1_y - act1_y
				if (rem1_x * nx + rem1_y * ny) > 1e-4 then
					blocked1 = true
				end

				if dyn2 then
					local act2_x, act2_y = movePositionSafe(id2, target2_x - rem1_x, target2_y - rem1_y, static_cands2, start_pos)
					recordShift(id2, act2_x, act2_y, 0)
					local rem2_x, rem2_y = (target2_x - rem1_x) - act2_x, (target2_y - rem1_y) - act2_y
					if (-rem2_x * nx - rem2_y * ny) > 1e-4 then
						blocked2 = true
					end
					if math.abs(rem2_x) > 1e-6 or math.abs(rem2_y) > 1e-6 then
						local extra_x, extra_y = movePositionSafe(id1, -rem2_x, -rem2_y, static_cands1, start_pos)
						recordShift(id1, extra_x, extra_y, 0)
					end
				end
			end
		end

		-- 1.5. Устранение микрозазора (1-2 пикс.) при приземлении/стоянии на другом entity после его шага
		if beta_override == 1.0 and iter == 1 and dyn2 and gap > PENETRATION_SLOP and gap <= 1.2 then
			local snap_dist = gap - PENETRATION_SLOP
			if id2_resting_on_1 and not id1_resting_on_2 and not blocked2 then
				local p2_len = math.sqrt(press_vx2 * press_vx2 + press_vy2 * press_vy2)
				local align = (p2_len > 1e-4) and ((press_vx2 * nx + press_vy2 * ny) / p2_len) or 0
				if align > 0.9 then
					local act2_x, act2_y = movePositionSafe(id2, nx * snap_dist, ny * snap_dist, static_cands2, start_pos)
					recordShift(id2, act2_x, act2_y, 0)
					gap = 0
				end
			elseif id1_resting_on_2 and not id2_resting_on_1 and not blocked1 then
				local p1_len = math.sqrt(press_vx1 * press_vx1 + press_vy1 * press_vy1)
				local align = (p1_len > 1e-4) and (-(press_vx1 * nx + press_vy1 * ny) / p1_len) or 0
				if align > 0.9 then
					local act1_x, act1_y = movePositionSafe(id1, -nx * snap_dist, -ny * snap_dist, static_cands1, start_pos)
					recordShift(id1, act1_x, act1_y, 0)
					gap = 0
				end
			end
		end

		-- 2. Обмен нормальным и касательным импульсами скорости
		if rel_vn <= 0 then
			local eff_inv_m1 = blocked1 and 0 or inv_m1
			local eff_inv_m2 = blocked2 and 0 or inv_m2
			local eff_inv_I1 = blocked1 and 0 or inv_I1
			local eff_inv_I2 = blocked2 and 0 or inv_I2

			local wn1 = rx1 * ny - ry1 * nx
			local wn2 = rx2 * ny - ry2 * nx
			local k_n = eff_inv_m1 + eff_inv_m2 + (wn1 * wn1) * eff_inv_I1 + (wn2 * wn2) * eff_inv_I2

			if approx(gap) == 0 and k_n > 1e-8 and rel_vn < 0 then
				local e1 = p1["restitution"] or 0
				local e2 = p2["restitution"] or 0
				local e = (gap == 0 and rel_vn < -RESTITUTION_THRESHOLD) and math.max(e1, e2) or 0

				local jn = -(1 + e) * rel_vn / k_n
				local pnx, pny = jn * nx, jn * ny

				local react1, react2 = 1.0, 1.0
				if dyn2 then
					if id1_resting_on_2 and not id2_resting_on_1 and cm2 == 0 then
						react2 = 0.0
					elseif id2_resting_on_1 and not id1_resting_on_2 and cm1 == 0 then
						react1 = 0.0
					end
				end

				local dvx1 = pnx * eff_inv_m1 * react1
				local dvy1 = pny * eff_inv_m1 * react1
				if cm1 == 0 then
					if not dyn2 then
						if math.abs(ny) > 0.3 then
							dvx1 = 0
						end
					else
						if (vx1 >= 0 and dvx1 > 0) or (vx1 <= 0 and dvx1 < 0) then dvx1 = 0 end
						if (vy1 >= 0 and dvy1 > 0) or (vy1 <= 0 and dvy1 < 0) then dvy1 = 0 end
					end
				end

				vx1 = vx1 + dvx1
				vy1 = vy1 + dvy1
				va1 = va1 + jn * wn1 * eff_inv_I1 * react1

				if dyn2 then
					local dvx2 = -pnx * eff_inv_m2 * react2
					local dvy2 = -pny * eff_inv_m2 * react2
					if cm2 == 0 then
						if (vx2 >= 0 and dvx2 > 0) or (vx2 <= 0 and dvx2 < 0) then dvx2 = 0 end
						if (vy2 >= 0 and dvy2 > 0) or (vy2 <= 0 and dvy2 < 0) then dvy2 = 0 end
					end

					vx2 = vx2 + dvx2
					vy2 = vy2 + dvy2
					va2 = va2 - jn * wn2 * eff_inv_I2 * react2
				end

				if dyn2 and cm1 > 0 and cm2 > 0 then
					local mu1 = math.min(math.max(p1["friction"] or 0, 0), 1)
					local mu2 = math.min(math.max(p2["friction"] or 0, 0), 1)
					local mu = math.sqrt(mu1 * mu2)
					if mu == 0 then mu = math.max(mu1, mu2) end

					if mu > 0 then
						local vpx1_t = vx1 - va1 * ry1
						local vpy1_t = vy1 + va1 * rx1
						local vpx2_t = vx2 - va2 * ry2
						local vpy2_t = vy2 + va2 * rx2

						local rel_vt = (vpx1_t - vpx2_t) * tx + (vpy1_t - vpy2_t) * ty
						local wt1 = rx1 * ty - ry1 * tx
						local wt2 = rx2 * ty - ry2 * tx
						local k_t = eff_inv_m1 + eff_inv_m2 + (wt1 * wt1) * eff_inv_I1 + (wt2 * wt2) * eff_inv_I2

						if k_t > 1e-8 then
							local jt = -rel_vt / k_t
							local max_jt = mu * jn
							if jt > max_jt then jt = max_jt elseif jt < -max_jt then jt = -max_jt end

							local ptx, pty = jt * tx, jt * ty
							vx1 = vx1 + ptx * eff_inv_m1
							vy1 = vy1 + pty * eff_inv_m1
							va1 = va1 + jt * wt1 * eff_inv_I1

							vx2 = vx2 - ptx * eff_inv_m2
							vy2 = vy2 - pty * eff_inv_m2
							va2 = va2 - jt * wt2 * eff_inv_I2
						end
					end
				elseif not dyn2 and cm1 > 0 then
					local mu1 = math.min(math.max(p1["friction"] or 0, 0), 1)
					local mu2 = math.min(math.max(p2["friction"] or 1, 0), 1)
					local mu = math.sqrt(mu1 * mu2)
					if mu == 0 then mu = mu1 end

					if mu > 0 then
						local vpx1_t = vx1 - va1 * ry1
						local vpy1_t = vy1 + va1 * rx1
						local vpx2_t = vx2 - va2 * ry2
						local vpy2_t = vy2 + va2 * rx2
						local slide_vt = (vpx1_t - vpx2_t) * tx + (vpy1_t - vpy2_t) * ty
						local wt1 = rx1 * ty - ry1 * tx
						local k_t = eff_inv_m1 + (wt1 * wt1) * eff_inv_I1

						if k_t > 1e-8 and math.abs(slide_vt) > 1e-6 then
							local jt = -slide_vt / k_t
							local max_jt = mu * jn
							if jt > max_jt then jt = max_jt elseif jt < -max_jt then jt = -max_jt end

							local ptx, pty = jt * tx, jt * ty
							vx1 = vx1 + ptx * eff_inv_m1
							vy1 = vy1 + pty * eff_inv_m1
							va1 = va1 + jt * wt1 * eff_inv_I1
						end
					end
				end

				p1["velx"] = vx1 - mv1_vx
				p1["vely"] = vy1 - mv1_vy
				if cm1 == 2 then p1["vela"] = va1 - mv1_va end

				if dyn2 then
					p2["velx"] = vx2 - mv2_vx
					p2["vely"] = vy2 - mv2_vy
					if cm2 == 2 then p2["vela"] = va2 - mv2_va end
				end
			end
			if approx(gap) == 0 then
				if blocked1 and dyn2 then
					local vn2 = vx2 * nx + vy2 * ny
					if vn2 > 0 then
						vx2 = vx2 - vn2 * nx
						vy2 = vy2 - vn2 * ny
						p2["velx"] = vx2 - mv2_vx
						p2["vely"] = vy2 - mv2_vy
					end
				end
				if blocked2 then
					local vn1 = vx1 * nx + vy1 * ny
					if vn1 < 0 then
						vx1 = vx1 - vn1 * nx
						vy1 = vy1 - vn1 * ny
						p1["velx"] = vx1 - mv1_vx
						p1["vely"] = vy1 - mv1_vy
					end
				end
			end

			if rel_vn <= 0 or (dyn2 and gap <= 1.0) then
				fireCallbacks(id1, id2, nx, ny, len, vx1, vy1, va1, vx2, vy2, va2)
			end
		end
	end

	local function applyCarrierTransport(entry, ent_state, sub_dt, frame_vel, step_disp, carried_disp, start_pos, inv_steps)
		local passenger = entry.passenger
		local carrier = entry.carrier
		if not isAlive(passenger) or not isAlive(carrier) then return false end

		local s_pass = _private[passenger]["shape"]
		local s_car = _private[carrier]["shape"]
		if not s_pass or not s_car then return false end

		local c_nx, c_ny = entry.nx, entry.ny
		local c_tx, c_ty = -c_ny, c_nx
		local effective_grip = entry.effective_grip
		local dyn2 = entry.dyn2
		local kv2 = entry.kv2

		local p_disp = step_disp[passenger]
		local c_disp = step_disp[carrier]

		local c_disp_x = c_disp and c_disp.dx or (kv2 and kv2.vx * sub_dt or 0)
		local c_disp_y = c_disp and c_disp.dy or (kv2 and kv2.vy * sub_dt or 0)
		local c_disp_a = c_disp and (-math.rad(c_disp.da)) or (kv2 and kv2.va * sub_dt or 0)

		local r_pass_x, r_pass_y, r_car_x, r_car_y = 0, 0, 0, 0
		if c_disp_a ~= 0 then
			local px, py = getContactPoint(passenger, s_pass, carrier, s_car, c_nx * 0.1, c_ny * 0.1, c_nx, c_ny)
			local cx1, cy1 = s_pass:center()
			local cx2, cy2 = s_car:center()
			r_pass_x, r_pass_y = px - cx1, py - cy1
			r_car_x, r_car_y = px - cx2, py - cy2
		end

		local st_pass = ent_state[passenger]
		local p_cands = st_pass and st_pass.cands_solid or nil

		local car_dx = c_disp_x - c_disp_a * r_car_y
		local car_dy = c_disp_y + c_disp_a * r_car_x
		local car_dt = car_dx * c_tx + car_dy * c_ty
		local car_dn = car_dx * c_nx + car_dy * c_ny

		local p_fv = frame_vel[passenger]
		local p_vx = p_fv and p_fv.vx or (_public[passenger]["velx"] or 0)
		local p_vy = p_fv and p_fv.vy or (_public[passenger]["vely"] or 0)
		local push_along_carrier = p_vx * car_dx + p_vy * car_dy
		if dyn2 and push_along_carrier > 0 and math.abs(car_dn) > math.abs(car_dt) then
			return false
		end

		local target_x = c_tx * car_dt * effective_grip
		local target_y = c_ty * car_dt * effective_grip
		if car_dn < 0 then
			-- Учитываем собственный сдвиг пассажира по нормали за этот микрошаг,
			-- который применится в конце микрошага (vel * sub_dt), чтобы не удваивать погружение
			local p_own_dx = ((_public[passenger]["velx"] or 0) * sub_dt) + (st_pass and st_pass.mv_dx * inv_steps or 0)
			local p_own_dy = ((_public[passenger]["vely"] or 0) * sub_dt) + (st_pass and st_pass.mv_dy * inv_steps or 0)
			local p_own_dn = p_own_dx * c_nx + p_own_dy * c_ny

			local needed_dn = car_dn
			if p_own_dn < 0 then
				needed_dn = math.min(0, car_dn - p_own_dn)
			end
			target_x = target_x + c_nx * needed_dn
			target_y = target_y + c_ny * needed_dn
		end
		if c_disp_a ~= 0 then
			local c, s = math.cos(c_disp_a), math.sin(c_disp_a)
			local nrx = r_pass_x * c - r_pass_y * s
			local nry = r_pass_x * s + r_pass_y * c
			target_x = target_x + (nrx - r_pass_x)
			target_y = target_y + (nry - r_pass_y)
		end

		local prev = carried_disp[passenger]
		local delta_x = target_x - (prev and prev.dx or 0)
		local delta_y = target_y - (prev and prev.dy or 0)

		if math.abs(delta_x) > 1e-7 or math.abs(delta_y) > 1e-7 then
			local adx, ady = movePositionSafe(passenger, delta_x, delta_y, p_cands, start_pos)
			if math.abs(adx) > 1e-7 or math.abs(ady) > 1e-7 then
				recordShift(passenger, adx, ady, 0)
				if p_disp then
					p_disp.dx = p_disp.dx + adx
					p_disp.dy = p_disp.dy + ady
				end
				if not prev then
					carried_disp[passenger] = { dx = adx, dy = ady }
				else
					prev.dx = prev.dx + adx
					prev.dy = prev.dy + ady
				end
				return true
			end
		end

		return false
	end

	function Solver.update(dt)
		for k in pairs(frame_shifts) do frame_shifts[k] = nil end
		if not dt or dt <= 0 then return end
		local inv_dt = 1 / dt

		-- 1. Разбираем буфер Move
		local kin_movers = {}
		local ent_moves = {}
		for id, mv in pairs(move_buffer) do
			move_buffer[id] = nil
			if isActive(id) and (math.abs(mv.dx) > 1e-6 or math.abs(mv.dy) > 1e-6 or math.abs(mv.da) > 1e-6) then
				local t = rawget(id, "_type")
				if t == "entity" then
					ent_moves[id] = mv
				else
					local da_rad = -math.rad(mv.da)
					kin_movers[#kin_movers + 1] = {
						id = id,
						type = t,
						dx = mv.dx,
						dy = mv.dy,
						da = mv.da,
						da_rad = da_rad,
						radius = getRadius(id),
						kv = { vx = mv.dx * inv_dt, vy = mv.dy * inv_dt, va = da_rad * inv_dt }
					}
				end
			end
		end

		-- 2. Активные entity по убыванию массы
		local entities = {}
		if _instance["entity"] then
			for _, id in pairs(_instance["entity"]) do
				if isActive(id) then
					entities[#entities + 1] = id
				end
			end
		end
		table.sort(entities, function(a, b)
			local ma, mb = _public[a]["mass"] or 1, _public[b]["mass"] or 1
			if ma ~= mb then return ma > mb end
			return (rawget(a, "_i") or 0) < (rawget(b, "_i") or 0)
		end)

		local ent_count = #entities
		local kin_count = #kin_movers
		if ent_count == 0 and kin_count == 0 then return end

		for i = 1, ent_count do
			checkInitialEntityOverlaps(entities[i])
		end

		-- 3. Подготовка состояний и расчёт числа микрошагов
		local max_steps = 0
		local ent_state = {}
		local swept_boxes = {}
		local frame_vel = {}
		local v = math.sqrt(0.5)

		for k = 1, kin_count do
			local km = kin_movers[k]
			local steps = math.ceil(math.max(math.sqrt(km.dx * km.dx + km.dy * km.dy), math.abs(km.da_rad) * km.radius * 2))
			if steps > max_steps then max_steps = steps end
		end

		for i = 1, ent_count do
			local id = entities[i]
			if isAlive(id) then
				local mv = ent_moves[id]
				local mv_dx = mv and mv.dx or 0
				local mv_dy = mv and mv.dy or 0
				local mv_da_rad = mv and (-math.rad(mv.da)) or 0

				local velx, vely, vela = _public[id]["velx"] or 0, _public[id]["vely"] or 0, _public[id]["vela"] or 0
				frame_vel[id] = { vx = velx + mv_dx * inv_dt, vy = vely + mv_dy * inv_dt }

				local radius = getRadius(id)
				local tot_dx = velx * dt + mv_dx
				local tot_dy = vely * dt + mv_dy
				local tot_da = vela * dt + mv_da_rad

				local steps = math.ceil(math.max(math.sqrt(tot_dx * tot_dx + tot_dy * tot_dy), math.abs(tot_da) * radius * 2))
				if steps > max_steps then max_steps = steps end

				local shape = _private[id]["shape"]
				local x1, y1, x2, y2 = shape:bbox()
				local slopesnap = _public[id]["slopesnap"] or 0
				local reach = math.max(math.abs(tot_dx), math.abs(tot_dy)) + slopesnap + radius + 16
				swept_boxes[i] = {
					Min(x1, x1 + tot_dx) - reach,
					Min(y1, y1 + tot_dy) - reach,
					Max(x2, x2 + tot_dx) + reach,
					Max(y2, y2 + tot_dy) + reach
				}

				ent_state[id] = { mv_dx = mv_dx, mv_dy = mv_dy, mv_da_rad = mv_da_rad }
			end
		end

		local kin_set = {}
		for k = 1, kin_count do kin_set[kin_movers[k].id] = true end

		for i = 1, ent_count do
			local id = entities[i]
			local st = ent_state[id]
			if isAlive(id) and st then
				local shape = _private[id]["shape"]
				local id_x1, id_y1, id_x2, id_y2 = shape:bbox()
				local box = swept_boxes[i]
				local candidates = HC.shapesInCells(box[1], box[2], box[3], box[4])
				candidates[shape] = nil

				local cands = {}
				local cands_solid = {}
				for candidate, _ in pairs(candidates) do
					local parent = candidate["parent"]
					if parent
					and parent["_type"] ~= "entity"
					and not kin_set[parent]
					and _public[parent]["layer"] == _public[id]["layer"]
					and canCollide(id, parent) then
						local keep = true
						if parent["_type"] == "platform" then
							keep = checkPlatformOneWay(id, parent, nil, _public[id]["velx"] or 0, _public[id]["vely"] or 0)
						end
						if keep then
							cands[#cands + 1] = candidate
						end
					end
				end

				table.sort(cands, candidate_sorter)
				for _, candidate in ipairs(cands) do
					if candidate["parent"]["_type"] ~= "hitbox" then
						cands_solid[#cands_solid + 1] = candidate
					end
				end

				st.cands = cands
				st.cands_solid = cands_solid
			end
		end

		-- 4. Широкая фаза (Broadphase)
		local ent_pairs = {}
		for i = 1, ent_count - 1 do
			local id1 = entities[i]
			local b1 = swept_boxes[i]
			if isAlive(id1) and b1 then
				for j = i + 1, ent_count do
					local id2 = entities[j]
					local b2 = swept_boxes[j]
					if isAlive(id2) and b2 then
						if b1[3] + CONTACT_PROBE >= b2[1] and b1[1] - CONTACT_PROBE <= b2[3] and b1[4] + CONTACT_PROBE >= b2[2] and b1[2] - CONTACT_PROBE <= b2[4] then
							if canCollide(id1, id2) or canCollide(id2, id1) then
								ent_pairs[#ent_pairs + 1] = { id1, id2 }
							end
						end
					end
				end
			end
		end

		local kin_pairs = {}
		for k = 1, kin_count do
			local km = kin_movers[k]
			if km.type ~= "hitbox" and isAlive(km.id) then
				for i = 1, ent_count do
					local ent = entities[i]
					if isAlive(ent) and canCollide(ent, km.id) then
						kin_pairs[#kin_pairs + 1] = { ent, km }
					end
				end
			end
		end

		-- 5. Синхронный цикл микрошагов
		local sub_dt = dt / max_steps
		local inv_steps = 1 / max_steps

		for _ = 1, max_steps do
			local start_pos = {}
			for i = 1, ent_count do
				local id = entities[i]
				if isAlive(id) then
					start_pos[id] = { x = _public[id]["x"], y = _public[id]["y"], a = _public[id]["angle"] }
				end
			end
			for k = 1, kin_count do
				local kid = kin_movers[k].id
				if isAlive(kid) then
					start_pos[kid] = { x = _public[kid]["x"], y = _public[kid]["y"], a = _public[kid]["angle"] }
				end
			end

			for k = 1, kin_count do
				local km = kin_movers[k]
				local kid = km.id
				if isAlive(kid) then
					if km.dx ~= 0 then kid["x"] = kid["x"] + km.dx * inv_steps end
					if km.dy ~= 0 then kid["y"] = kid["y"] + km.dy * inv_steps end
					if km.da ~= 0 then kid["angle"] = kid["angle"] + km.da * inv_steps end
				end
			end

			local kin_contacts = {}
			for _ = 1, SOLVER_ITERATIONS do
				for _, kp in ipairs(kin_pairs) do
					solvePairImpulse(kp[1], kp[2].id, kp[2].kv, ent_state[kp[1]], nil, inv_dt, frame_vel, start_pos, kin_contacts, nil)
				end
				for _, ep in ipairs(ent_pairs) do
					solvePairImpulse(ep[1], ep[2], nil, ent_state[ep[1]], ent_state[ep[2]], inv_dt, frame_vel, start_pos, nil, nil)
				end
			end

			local step_disp = {}
			for id, sp in pairs(start_pos) do
				if isAlive(id) then
					step_disp[id] = {
						dx = _public[id]["x"] - sp.x,
						dy = _public[id]["y"] - sp.y,
						da = _public[id]["angle"] - sp.a
					}
				end
			end

			-- Первый проход pairs: выявление всех пассажиров и запись в локальную переменную
			local passengers = {}
			for _, kp in ipairs(kin_pairs) do
				detectPassenger(kp[1], kp[2].id, kp[2].kv, frame_vel, step_disp, start_pos, kin_contacts, passengers)
			end
			for _, ep in ipairs(ent_pairs) do
				detectPassenger(ep[1], ep[2], nil, frame_vel, step_disp, start_pos, nil, passengers)
			end

			-- Второй проход pairs: перемещение выявленных пассажиров вместе с носителями
			if #passengers > 0 then
				local carried_disp = {}
				for _ = 1, 3 do
					local changed = false
					for _, entry in ipairs(passengers) do
						if applyCarrierTransport(entry, ent_state, sub_dt, frame_vel, step_disp, carried_disp, start_pos, inv_steps) then
							changed = true
						end
					end
					if not changed then break end
				end
			end

			for i = 1, ent_count do
				local id = entities[i]
				local st = ent_state[id]
				if isAlive(id) and st then
					local slopesnap = _public[id]["slopesnap"] or 0
					local radius = getRadius(id)
					local collisionmode = _public[id]["collisionmode"] or 0

					local step_x = (_public[id]["velx"] or 0) * sub_dt + st.mv_dx * inv_steps
					local step_y = (_public[id]["vely"] or 0) * sub_dt + st.mv_dy * inv_steps
					local step_a = (_public[id]["vela"] or 0) * sub_dt + st.mv_da_rad * inv_steps

					local shape = _private[id]["shape"]
					if step_a ~= 0 then
						shape:rotate(step_a)
						_public[id]["angle"] = shape:rotation()
						collide_angular(id, shape, step_a, st.cands, radius, collisionmode)
					end

					if isAlive(id) and (step_x ~= 0 or step_y ~= 0) then
						id["x"] = id["x"] + step_x
						id["y"] = id["y"] + step_y
						collide_linear(id, shape, step_x, step_y, st.cands, st.cands_solid, radius, slopesnap, collisionmode)
					end

					if isAlive(id) and _public[id]["callbacks"] and st.cands then
						local cur_shape = _private[id]["shape"]
						for _, candidate in ipairs(st.cands) do
							local brod = candidate["parent"]
							if brod and isAlive(brod) and rawget(brod, "_type") == "hitbox" then
								local collide, dx, dy = cur_shape:collidesWith(candidate)
								if collide then
									local len = math.sqrt(dx * dx + dy * dy)
									if len > 1e-6 then
										fireCallbacks(id, brod, dx / len, dy / len, len)
										if not isAlive(id) then break end
										cur_shape = _private[id]["shape"]
									end
								end
							end
						end
					end
				end
			end

			-- Финальное разрешение коллизий между entity после шага движения и упора в статику
			for iter = 1, SOLVER_ITERATIONS do
				for _, kp in ipairs(kin_pairs) do
					solvePairImpulse(kp[1], kp[2].id, kp[2].kv, ent_state[kp[1]], nil, inv_dt, frame_vel, start_pos, kin_contacts, 1.0, iter)
				end
				for _, ep in ipairs(ent_pairs) do
					solvePairImpulse(ep[1], ep[2], nil, ent_state[ep[1]], ent_state[ep[2]], inv_dt, frame_vel, start_pos, nil, 1.0, iter)
				end
			end
		end

		if max_steps <= 0 then
			for _ = 1, SOLVER_ITERATIONS do
				for _, kp in ipairs(kin_pairs) do
					solvePairImpulse(kp[1], kp[2].id, kp[2].kv, ent_state[kp[1]], nil, inv_dt, frame_vel, nil, nil, nil)
				end
				for _, p in ipairs(ent_pairs) do
					solvePairImpulse(p[1], p[2], nil, ent_state[p[1]], ent_state[p[2]], inv_dt, frame_vel, nil, nil, nil)
				end
			end
			return
		end
	end

	return Solver
end

return Solver
