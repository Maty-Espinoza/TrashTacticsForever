-- Ragefire Chasm (Sima Ígnea), Orgrimmar. Niveles 13-18.
-- Loot de jefes: se lee de AtlasLoot si está instalado. La lista "loot" de cada pack es solo el respaldo,
-- con IDs de Forever según guías públicas (revisión de ítems del 19-oct-2026).
-- Tácticas y niveles de trash: borrador, VERIFICAR EN EL JUEGO y corregir aquí.
-- x/y: posición en el mapa esquemático del addon (0-1), no son coordenadas del juego.
local _, TTF = ...

local mobs = {
  trogg    = { name = "Ragefire Trogg", level = 13, role = "Melee", notes = "Golpea flojo. Tanquéalo al final." },
  shaman   = { name = "Ragefire Shaman", level = 14, role = "Sanador", notes = "Cura y lanza Rayo. Interrumpe la curación y mátalo primero." },
  borer    = { name = "Earthborer", level = 14, role = "Melee", notes = "Su ácido baja tu armadura. Sale de las paredes de los túneles." },
  molten   = { name = "Molten Elemental", level = 15, role = "Melee", notes = "Escudo de fuego: daña a quien lo golpea cuerpo a cuerpo." },
  cultist  = { name = "Searing Blade Cultist", level = 15, role = "Lanzador", notes = "Maldición de agonía. Prioridad media." },
  enforcer = { name = "Searing Blade Enforcer", level = 16, role = "Melee", notes = "Pega fuerte al tanque. Úsalo de último." },
  warlock  = { name = "Searing Blade Warlock", level = 16, role = "Lanzador", notes = "Descarga de sombras y mascota. Mátalo primero o contrólalo." },
  ogg      = { name = "Oggleflint", npcID = 11517, level = 16, role = "Jefe", notes = "Rajar: daño en cono frente a él." },
  tara     = { name = "Taragaman the Hungerer", npcID = 11520, level = 16, role = "Jefe", notes = "Nova de fuego alrededor y Gancho que te lanza a la lava." },
  jerg     = { name = "Jergosh the Invoker", npcID = 11518, level = 16, role = "Jefe", notes = "Inmolar y Maldición de debilidad (se pueden disipar)." },
  bazz     = { name = "Bazzalan", npcID = 11519, level = 16, role = "Jefe", notes = "Golpe siniestro y veneno mortal sobre el tanque." },
}

TTF:RegisterDungeon("RFC", {
  name = "Sima Ígnea (Ragefire Chasm)",
  levels = "13-18",
  atlasLootKey = "RagefireChasm", -- nombre de la mazmorra en AtlasLoot
  mobs = mobs,
  packs = {
    {
      name = "Entrada: troggs", x = 0.50, y = 0.08,
      mobs = { "trogg", "trogg", "shaman" },
      tactics = "Marca al chamán con calavera. Junta los troggs contra la pared de la rampa para que el grupo use AoE.",
      linked = "Todo el grupo viene junto. Hay más troggs bajando la rampa: no retrocedas hacia ellos.",
    },
    {
      name = "Túneles: gusanos", x = 0.35, y = 0.25,
      mobs = { "borer", "borer" },
      tactics = "Pelea con la espalda en la pared. El ácido baja la armadura: usa tu mitigación si llegan dos juntos.",
      linked = "Pueden salir más gusanos de las paredes mientras peleas.",
    },
    {
      name = "Cueva de Oggleflint", x = 0.22, y = 0.42, boss = "ogg",
      mobs = { "ogg", "trogg", "shaman" },
      tactics = "Mata primero a los troggs y chamanes de alrededor. Gira a Oggleflint de espaldas al grupo para que el Rajar solo te pegue a ti.",
      linked = "Si cargas a Oggleflint sin limpiar, se vienen los troggs que lo rodean.",
      loot = { 272999, 272996, 272998 },
    },
    {
      name = "Río de lava: elementales", x = 0.40, y = 0.55,
      mobs = { "molten", "molten" },
      tactics = "Los cuerpo a cuerpo reciben daño por el escudo de fuego. Que los DPS a distancia hagan el trabajo.",
      linked = "Normalmente van de a dos.",
    },
    {
      name = "Taragaman el Hambriento", x = 0.18, y = 0.70, boss = "tara",
      mobs = { "tara" },
      tactics = "Ponte de espaldas a una pared para que el Gancho no te tire a la lava. Los que no son melee, lejos por la Nova de fuego.",
      linked = "Va solo.",
      loot = { 14149, 14148, 14145 },
    },
    {
      name = "Filo Ardiente: culto", x = 0.62, y = 0.62,
      mobs = { "warlock", "cultist", "enforcer" },
      tactics = "Calavera al brujo, cruz al cultista. Usa línea de visión en una esquina para que los lanzadores vengan a ti.",
      linked = "Las patrullas del Filo Ardiente cruzan esta zona: espera a que pasen antes de cargar.",
    },
    {
      name = "Jergosh el Invocador", x = 0.78, y = 0.75, boss = "jerg",
      mobs = { "jerg", "cultist", "enforcer" },
      tactics = "Dos patrullas se unen al pull. Controla una (polimorfia, trampa) y mata a Jergosh. Los sanadores disipan Inmolar.",
      linked = "Al cargar a Jergosh se vienen las dos patrullas cercanas.",
      loot = { 14150, 14147, 14151 },
    },
    {
      name = "Bazzalan", x = 0.88, y = 0.92, boss = "bazz",
      mobs = { "bazz", "warlock", "enforcer" },
      tactics = "Mata primero a Bazzalan; controla a los dos acompañantes si se puede. Usa tu defensivo al inicio por el veneno.",
      linked = "Llega con dos acompañantes.",
      loot = { 273005, 273007, 273003 },
    },
  },
})
