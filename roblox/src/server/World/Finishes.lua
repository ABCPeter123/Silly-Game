-- Material colors shared by the room architecture and its furniture.
local finishes = {
 home    = {"356D6C","80B7AB","E9B17A","916444","F2E4CF","394E54","92C2BA"},
 cafe    = {"A75447","D6876C","E8B66B","79513D","F3E0C9","423D43","83A99A"},
 arcade  = {"534E89","9287C4","E79C75","524A68","DDDAF0","292C49","63C4C5"},
 office  = {"43667D","81A9BB","D3A35D","987353","E7E8DF","354454","80AFAF"},
 garage  = {"536575","8C9DA6","DE9C43","77634F","D4D7D3","303B49","87A9B0"},
 garden  = {"497E62","8DB78C","E5B477","947152","EFE4C8","38564A","88B9A8"},
 gym     = {"456581","729EB8","E97958","856F59","DFE5E2","344454","80B7B9"},
 hotel   = {"775C88","AC94B5","DCA65D","805D48","F2E5CC","493D55","9CAFC7"},
 beach   = {"398C91","78BDB2","E6A274","A27A51","F5E3C4","40596A","77C6C3"},
 museum  = {"555A92","919BC6","D7AD70","786555","E2E4F1","30364E","78B8CA"},
}
local function get(kind)
 local p=finishes[kind] or finishes.home
 local function c(i) return Color3.fromHex(p[i]) end
 return {
  fabric=c(1),seat=c(2),accent=c(3),wood=c(4),cream=c(5),dark=c(6),glass=c(7),
  brass=Color3.fromHex("C8A16B"),metal=Color3.fromHex("8B9DA5"),
  leaf=Color3.fromHex("407553"),leafLight=Color3.fromHex("7CA66A"),
  soil=Color3.fromHex("594638"),water=Color3.fromHex("6AB6C0"),
  screen=Color3.fromHex("64B2BE"),light=Color3.fromHex("FFE7B7"),
 }
end
return get
