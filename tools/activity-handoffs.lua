-- Shared activity labels and checkpoints for the notes and presenter deck.
local root = pandoc.path.directory(PANDOC_SCRIPT_FILE) .. "/.."
local file = assert(io.open(root .. "/activities.json", "r"))
local manifest = pandoc.json.decode(file:read("*a"))
file:close()
local activities = {}
for _, activity in ipairs(manifest.activities) do
  activities[activity.id] = activity
end

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    :gsub('"', "&quot;"):gsub("'", "&#39;"))
end

local function get_activity(element)
  local id = element.attributes["data-activity"]
  return assert(activities[id], "Unknown activity: " .. tostring(id))
end

local function title(activity)
  return activity.label .. " — " .. activity.title
end

local function url(activity)
  return manifest.notes_base_url .. activity.path .. "#" .. activity.anchor
end

local function row(label, text, destination)
  if destination then label = '<a href="' .. escape(destination) .. '">' .. label .. "</a>" end
  return "<p><strong>" .. label .. "</strong><br>" .. escape(text) .. "</p>"
end

local function summary(activity, online)
  local finish_path = activity.continuation_path or activity.path
  local finish_anchor = activity.continuation_finish_anchor or activity.finish_anchor
  local start_link = online and url(activity) or ("#" .. activity.anchor)
  local finish_link
  if online then
    finish_link = manifest.notes_base_url .. finish_path .. "#" .. finish_anchor
  else
    finish_link = (finish_path == activity.path and "" or ("../" .. finish_path)) ..
      "#" .. finish_anchor
  end
  return row("Start here", activity.start, start_link) ..
    row("Finish here", activity.finish, finish_link) ..
    row("Expected outcome", activity.outcome)
end

function Header(header)
  local id = header.attributes["data-activity-title"]
  if id then
    local activity = assert(activities[id], "Unknown activity title: " .. id)
    header.content = pandoc.read(title(activity), "markdown").blocks[1].content
  end
  return header
end

function Div(div)
  if div.classes:includes("activity-handoff") then
    local activity = get_activity(div)
    local destination = escape(url(activity))
    local alt = escape("QR code: " .. title(activity) .. " instructions")
    local html = '<div class="activity-handoff" data-activity="' .. activity.id .. '">' ..
      '<div class="exercise"><p class="handoff-timing">' .. escape(activity.timing) .. "</p>" ..
      summary(activity, true) .. '</div><div class="activity-access">' ..
      '<a href="' .. destination .. '" target="_blank" rel="noopener">' ..
      '<img class="activity-qr" src="assets/activities/' .. activity.id .. '.svg" alt="' .. alt .. '">' ..
      "</a><p><a href=\"" .. destination .. '" target="_blank" rel="noopener">Open ' ..
      escape(activity.label) .. ' instructions</a></p>' ..
      '<p class="local-notes-link"><a href="../../site/_site/' .. escape(activity.path) ..
      "#" .. escape(activity.anchor) .. '" target="_blank" rel="noopener">Open local notes build</a></p>' ..
      '<p class="activity-path">' .. escape(activity.path:gsub("/index.html", "/")) ..
      "#" .. escape(activity.anchor) .. "</p>"
    if not manifest.delivery_url_configured then
      html = html .. '<p class="activity-link-warning">Online address not yet configured for this delivery.</p>'
    end
    html = html .. "</div></div>"
    return pandoc.RawBlock("html", html)
  end
  if div.classes:includes("activity-checkpoint") then
    local activity = get_activity(div)
    local html = '<div class="activity-checkpoint" data-activity="' .. activity.id .. '">' ..
      '<p class="activity-timing">' .. escape(activity.timing) .. "</p>" .. summary(activity)
    if activity.continuation_path then
      html = html .. '<p><strong>Two linked parts:</strong> complete Part A here, then ' ..
        '<a href="../' .. escape(activity.continuation_path) .. "#" ..
        escape(activity.continuation_anchor) .. '">continue to Part B: permissions</a>.</p>'
    end
    return pandoc.RawBlock("html", html .. "</div>")
  end
  if div.classes:includes("activity-index") then
    local html = '<div class="activity-index"><ul>'
    for _, activity in ipairs(manifest.activities) do
      html = html .. '<li><a href="' .. escape(activity.path) .. "#" ..
        escape(activity.anchor) .. '">' .. escape(title(activity)) .. "</a></li>"
    end
    return pandoc.RawBlock("html", html .. "</ul></div>")
  end
  if div.classes:includes("activity-index-link") then
    return pandoc.RawBlock("html", '<p class="chapter-ref">Find your numbered activity: ' ..
      '<a href="' .. escape(manifest.notes_base_url) ..
      '#exercises" target="_blank" rel="noopener">participant exercise index</a>.</p>')
  end
end
