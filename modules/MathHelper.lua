-- Copyright (C) The original author or authors
--
-- This software may be modified and distributed under the terms
-- of the zlib license.  See the LICENSE file for details.

-- Required dependency: using the built-in math library
local math = math

local MathHelper = {}

--<summary>
--Does a linear angle interpolation taking into account the spin.
--</summary>
function MathHelper.AngleLinear(a, b, spin, f)
    if spin == 0 then return a end
    if spin > 0 and (b - a) < 0 then b = b + 360.0 end
    if spin < 0 and (b - a) > 0 then b = b - 360.0 end
    return MathHelper.Linear(a, b, f)
end

--<summary>
--Does a linear angle interpolation towards the closest direction.
--</summary>
function MathHelper.CloserAngleLinear(a, b, f)
    if math.abs(b - a) < 180.0 then return MathHelper.Linear(a, b, f) end
    if a < b then a = a + 360.0 else b = b + 360.0 end
    return MathHelper.Linear(a, b, f)
end

--<summary>
--Calculates the interpolation factor of the given value.
--</summary>
function MathHelper.GetFactor(a, b, v)
    return (v - a) / (b - a)
end

--<summary>
--Does a linear interpolation of the two values for the given factor.
--</summary>
function MathHelper.Linear(a, b, f)
    return a + (b - a) * f
end

--<summary>
--Calculates the value of the 1-Dimensional Bezier curve defined with control points c for the given parameter f [0...1] using De Casteljau's algorithm.
--</summary>
function MathHelper.Bezier(...)
    local args = { ... }
    local n = select("#", ...)
    if n == 4 then
        local c0, c1, c2, f = unpack(args)
        return MathHelper.Linear(MathHelper.Linear(c0, c1, f), MathHelper.Linear(c1, c2, f), f)
    elseif n == 5 then
        local c0, c1, c2, c3, f = unpack(args)
        return MathHelper.Linear(MathHelper.Bezier(c0, c1, c2, f), MathHelper.Bezier(c1, c2, c3, f), f)
    elseif n == 6 then
        local c0, c1, c2, c3, c4, f = unpack(args)
        return MathHelper.Linear(MathHelper.Bezier(c0, c1, c2, c3, f), MathHelper.Bezier(c1, c2, c3, c4, f), f)
    elseif n == 7 then
        local c0, c1, c2, c3, c4, c5, f = unpack(args)
        return MathHelper.Linear(MathHelper.Bezier(c0, c1, c2, c3, c4, f), MathHelper.Bezier(c1, c2, c3, c4, c5, f), f)
    else
        error("Invalid number of arguments to Bezier")
    end
end

-- #region BezierCodeFromSomewhere
function MathHelper.Bezier2D(x1, y1, x2, y2, t)
    local duration = 1
    local cx = 3.0 * x1
    local bx = 3.0 * (x2 - x1) - cx
    local ax = 1.0 - cx - bx
    local cy = 3.0 * y1
    local by = 3.0 * (y2 - y1) - cy
    local ay = 1.0 - cy - by

    return MathHelper.Solve(ax, bx, cx, ay, by, cy, t, MathHelper.SolveEpsilon(duration))
end

function MathHelper.SampleCurve(a, b, c, t)
    return ((a * t + b) * t + c) * t
end

function MathHelper.SampleCurveDerivativeX(ax, bx, cx, t)
    return (3.0 * ax * t + 2.0 * bx) * t + cx
end

function MathHelper.SolveEpsilon(duration)
    return 1.0 / (200.0 * duration)
end

function MathHelper.Solve(ax, bx, cx, ay, by, cy, x, epsilon)
    return MathHelper.SampleCurve(ay, by, cy, MathHelper.SolveCurveX(ax, bx, cx, x, epsilon))
end

function MathHelper.SolveCurveX(ax, bx, cx, x, epsilon)
    local t0, t1, t2, x2, d2
    local i

    t2 = x
    for i = 0, 7 do
        x2 = MathHelper.SampleCurve(ax, bx, cx, t2) - x
        if math.abs(x2) < epsilon then return t2 end
        d2 = MathHelper.SampleCurveDerivativeX(ax, bx, cx, t2)
        if math.abs(d2) < 1e-6 then break end
        t2 = t2 - x2 / d2
    end

    t0 = 0.0
    t1 = 1.0
    t2 = x

    if t2 < t0 then return t0 end
    if t2 > t1 then return t1 end

    while t0 < t1 do
        x2 = MathHelper.SampleCurve(ax, bx, cx, t2)
        if math.abs(x2 - x) < epsilon then return t2 end
        if x > x2 then
            t0 = t2
        else
            t1 = t2
        end
        t2 = (t1 - t0) * 0.5 + t0
    end

    return t2
end
-- #endregion

return MathHelper
