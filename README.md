# nightfall

Мультифайловый скрипт для BloxStrike: aimbot, silent aim, triggerbot, ESP, combat, movement.
Загружается одной строкой, тянет модули с raw-адресов репозитория.

```
place  114234929420007
universe 7633926880
```

## Установка

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/<owner>/<repo>/main/src/init.lua"))()
```

Меню: `Insert` или `RightShift`. Прицел: зажать `E`.

## Что внутри

### aim
camera-aimbot с FOV, сглаживанием, предсказанием и wall check.
silent aim переписывает направление луча самой игры через `__namecall` — камера не двигается.
triggerbot стреляет сам, когда перекрестие на враге, с задержкой реакции.

### visuals
chams через `Highlight`, бокс на `Drawing`, ник, хп, дистанция, оружие, трейсер.
тиммейты красятся отдельным цветом.

### combat
no recoil считает дельту камеры и вычитает то, что не просила мышь.
hitbox expander увеличивает голову локально, по выключению всё возвращает.

### movement
walk speed, jump power, infinite jump, fly, noclip.

### misc
anti-afk, fullbright, respawn, копирование place id, сохранение и загрузка конфига.

## Структура

```
src/
  init.lua              загрузчик, тянет модули по списку
  core/
    services.lua        сервисы + шимы исполнителя
    theme.lua           палитра, шрифты, размеры
    util.lua            new / corner / stroke / padding / tween
  ui/
    kit.lua             toggle, slider, cycler, button, section
    window.lua          окно, рельса вкладок, страницы, уведомления
  features/
    aim.lua             aimbot · silent · triggerbot
    esp.lua             chams · box · identity · tracer
    combat.lua          no recoil · hitbox
    movement.lua        speed · jump · fly · noclip
    misc.lua            утилиты + конфиг
  boot.lua              петли, клавиши, выгрузка
```

`NF` — общее пространство: `NF.S` сервисы, `NF.T` токены, `NF.ui` окно,
`NF.kit` контролы, `NF.features` модули, `NF.cfg` конфиг.
Выгрузка: `getgenv().NF.destroy()`.

## Требования к исполнителю

| фича | нужно |
| --- | --- |
| окно, esp через highlight, movement | любой исполнитель |
| бокс, трейсер, fov-круги | `Drawing` |
| silent aim | уровень 7+, `hookmetamethod` |
| конфиг | `writefile` / `readfile` |

silent aim на низких уровнях не включится — в меню будет пометка.

## Публикация

```powershell
$env:GITHUB_TOKEN = "ghp_..."
.\publish.ps1
```

Скрипт создаст репозиторий, подставит owner/repo в `src/init.lua`,
закоммитит и запушит. Флаги: `-Repo`, `-Private`, `-Force`, `-Open`.

## Заметки

- aimbot вращает камеру, поэтому работает везде, где игра стреляет из камеры.
- silent aim зависит от того, чем игра строит выстрел: `Raycast` или `ScreenPointToRay`.
- hitbox expander только клиентский, сервер его не видит.
- после крупных патчей игры оффсеты не нужны — вся логика на публичных API.
