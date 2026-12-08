local want = "7658055825"
local props = {"Texture","TextureID","TextureId","Image","ColorMap","SoundId"}
local hits, byClass = 0, {}
for _, o in ipairs(game:GetDescendants()) do
  for _, p in ipairs(props) do
    local ok, v = pcall(function() return o[p] end)
    if ok and tostring(v):find(want) then
      hits = hits + 1
      byClass[o.ClassName .. "." .. p] = (byClass[o.ClassName .. "." .. p] or 0) + 1
      if hits <= 5 then print("HIT", o:GetFullName(), p, tostring(v)) end
    end
  end
end
print("total hits:", hits)
for k, n in pairs(byClass) do print(k, n) end
print("customasset:", (getcustomasset or getsynasset) ~= nil, "writefile:", writefile ~= nil)
local ok, d = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/prism658/Resources-fleasion/main/grods.png")
print("grods.png:", ok and #d or d)
