--!strict
-- Token bucket per key.

local RateLimiter = {}
RateLimiter.__index = RateLimiter

type Bucket = { tokens: number, at: number }

function RateLimiter.new(perSecond: number, burst: number, now: () -> number)
	return setmetatable({
		perSecond = perSecond,
		burst = burst,
		now = now,
		buckets = {} :: { [any]: Bucket },
	}, RateLimiter)
end

export type RateLimiter = typeof(RateLimiter.new(1, 1, os.clock))

function RateLimiter.allow(self: RateLimiter, key: any): boolean
	local now = self.now()
	local bucket = self.buckets[key]
	if not bucket then
		bucket = { tokens = self.burst, at = now }
		self.buckets[key] = bucket
	end
	bucket.tokens = math.min(self.burst, bucket.tokens + (now - bucket.at) * self.perSecond)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function RateLimiter.forget(self: RateLimiter, key: any)
	self.buckets[key] = nil
end

return RateLimiter
