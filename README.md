# Aether UI

Тёмно-синяя гуишка для Roblox в стиле меню CS2-читов: сайдбар с категориями, вкладки сверху, два столбца групп, шестерёнки с доп. настройками, инвентарь с карточками скинов, список конфигов, поиск и уведомления.

![preview](preview.png)
![pages](pages.png)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/Aether-UI./main/example.lua?t=" .. os.time()))()
```

Или без GitHub-загрузки: скачай `Aether_Script.lua` (библиотека и пример в одном файле), вставь в инжектор и запусти.

**Insert** скрывает и показывает меню. Окно полупрозрачное с размытием, прозрачность меняется ползунком Menu opacity (`Aether:SetOpacity(0..1)`). 
Окно перетаскивается за сайдбар или верхнюю панель.

## API

```lua
local Aether = loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/Aether-UI./main/Aether.lua"))()
local Window = Aether:CreateWindow({ Title = "AETHER", Expiry = "Never", ToggleKey = Enum.KeyCode.Insert, Accent = Color3.fromRGB(38, 158, 255) })

Window:Category("Miscellaneous")                         -- заголовок в сайдбаре
local Page = Window:Page({ Title = "Main", Icon = "main" })
local Tab  = Page:Tab({ Title = "Movement" })            -- вкладки сверху (если одна — показывается название страницы)
local G    = Tab:Group({ Title = "Movement", Side = "Left" })   -- или Page:Group(...) без вкладок

G:Toggle({ Title, Default, Flag, Callback, Settings = function(S) S:Slider{...} S:Toggle{...} end })  -- шестерёнка
G:Slider({ Title, Min, Max, Default, Increment, Suffix, Width, Flag, Callback })
G:Dropdown({ Title, Options, Default, Multi, Width, Flag, Callback })
G:ColorPicker({ Title, Default, Flag, Callback })
G:Keybind({ Title, Default, Mode = "Toggle" | "Hold", Callback, Changed })
G:TextBox({ Title, Placeholder, Default, Callback })
G:Button({ Title, Callback })
G:Label("text")
G:Grid({ Columns = 3, Items = { { Name, Sub, Color, Icon } }, Default, Callback })   -- карточки инвентаря
G:ConfigList({})                                          -- список конфигов: загрузить / сохранить / удалить / создать

Aether:Notify({ Title, Text, Icon, Duration })
Aether:SetAccent(Color3.fromRGB(160, 90, 255))
Aether:SaveConfig("name") / Aether:LoadConfig("name")
```

Иконки: ragebot antiaim legitbot players world view main inventory scripts configs search save chevron check x plus trash upload download gear palette keyboard star movement sword sound package bell bolt user.

Иконки взяты из [Phosphor Icons](https://phosphoricons.com) (MIT). Все функции в примере только печатают значения.
