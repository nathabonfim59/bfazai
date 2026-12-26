-- When a card comes back. A box goes up with every "I knew it" and to 0 with "I missed it".
local M = {}
local DAY = 86400
local STEPS = { DAY, 3 * DAY, 7 * DAY, 14 * DAY, 30 * DAY, 60 * DAY }

-- p is { box, due } or nil for a new card. missed: it was missed earlier in this session.
function M.knew(p, now, missed)
  if missed then return { 0, now + math.floor(DAY / 3) } end
  local box = math.min((p and p[1] or 0) + 1, #STEPS)
  return { box, now + STEPS[box] - math.floor(DAY / 4) } -- a little early, for who studies at the same time every day
end

function M.missed(_, now) return { 0, now } end

function M.is_due(p, now) return p == nil or p[2] <= now end

return M
