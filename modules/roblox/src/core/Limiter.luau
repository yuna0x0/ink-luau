--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Limits how often something happens: `burst` times at once, then `rate` times
-- per second.

export type Limiter = { rate: number, burst: number, left: number, time: number }

local Limiter = {}

function Limiter.new(rate: number, burst: number, now: number): Limiter
	return { rate = rate, burst = burst, left = burst, time = now }
end

function Limiter.allow(limiter: Limiter, now: number): boolean
	limiter.left = math.min(limiter.burst, limiter.left + (now - limiter.time) * limiter.rate)
	limiter.time = now
	if limiter.left < 1 then
		return false
	end
	limiter.left -= 1
	return true
end

return Limiter
