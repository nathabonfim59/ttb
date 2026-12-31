# Команды
{: #commands}

Просто `ttb` открывает рабочее пространство в этом терминале. `ttb help` выводит этот список кратко.

- **Имена:** панель — это `%4`, вкладка — `@7`, рабочее пространство — его номер или имя. Внутри панели без имени
  подразумевается та, где вы находитесь.
- **Для скриптов:** `--json` выводит один объект, `-q` — ничего. Что есть в каждом объекте, говорит
  `ttb skill show commands`.
- **В другом месте:** `-m MACHINE` выполняет любую из них на [другой машине](remote-workspaces.md), `--config-dir DIR` —
  с другими настройками.
- **Коды выхода:** 0 — готово, 1 — не удалось, 2 — команда не имеет смысла, 124 — время вышло. `run` и `exec` передают
  код того, что запустили.

## Открыть и показать
{: #open-and-show}

| Команда | |
|---|---|
| `ttb PATH...` | вкладка в каждой папке, в окне; если окна нет, оно откроется |
| `ttb attach [WS]` | рабочее пространство в этом терминале |
| `ttb window [WS]` | рабочее пространство в окне |
| `ttb ls` | рабочие пространства и кто их показывает |
| `ttb new [PATH] [--name NAME] [--open]` | рабочее пространство с оболочкой |
| `ttb scope` | рабочее пространство, группа, вкладка и панель, где это выполняется |
| `ttb use [WS или %PANE]` | [выбирает](scripts.md#choose-once), к чему относятся следующие команды; `none` отменяет |

## Запустить и прочитать
{: #run-and-read}

| Команда | |
|---|---|
| `ttb run [--keep] [--cwd DIR] -- CMD...` | команда в отдельном терминале |
| `ttb exec [%PANE] [--timeout SECS] -- LINE` | строка в открытой оболочке |
| `ttb send [%PANE] TEXT [--enter] [--key KEY]` | вводит текст или клавиши, такие как `C-c`, `Escape` или `F5` |
| `ttb send [%PANE] --stdin`, `--from-file PATH` | вводит то, что пришло из канала или файла |
| `ttb capture [%PANE] [--tail N] [--scrollback] [--ansi]` | что на экране |
| `ttb wait [%PANE] [--until STATE,...] [--changed] [--timeout SECS]` | [ждёт](scripts.md#wait-for-something) |
| `ttb procs [%PANE]` | её процессы и порты, которые они слушают |
| `ttb events` | что происходит, по одному объекту JSON в строке |

## Расставить
{: #arrange}

| Команда | |
|---|---|
| `ttb split [%PANE] --v` или `--h` | панель снизу или справа; `--ratio 0.3` задаёт её долю |
| `ttb ws tree`, `new`, `rename`, `stop`, `rm`, `detach` | рабочие пространства; `stop` усыпляет, `rm` завершает оболочки |
| `ttb tab ls`, `new`, `rename`, `move`, `sleep`, `close` | вкладки |
| `ttb tab group @TAB... GROUP` | помещает вкладки в группу; `none` убирает их оттуда |
| `ttb tab select`, `wake`, `closed`, `reopen` | выводит вкладку вперёд, будит её, показывает закрытые, возвращает закрытую |
| `ttb group ls`, `new`, `rename`, `move`, `fold`, `unfold`, `rm` | группы [боковой панели](sidebar.md#pinned-groups), по имени или номеру |
| `ttb group color GROUP COLOR` | `red`, `yellow`, `green`, `cyan`, `blue`, `magenta`, цвет вроде `7fb4ca` или `none` |
| `ttb group folder GROUP DIR` | вкладки из этой папки входят сами; `none` это отменяет |
| `ttb pane ls`, `state`, `close` | панели |
| `ttb pane focus`, `swap`, `resize`, `clear`, `restart`, `handled` | то, что окно делает с панелями |
| `ttb pane move %PANE [--to %PANE --side SIDE]` | к стороне `left`, `right`, `up` или `down` другой панели или в отдельную вкладку |

## Агенты и рабочие деревья
{: #agents-and-worktrees}

| Команда | |
|---|---|
| `ttb agents` | работающие агенты и что они делают |
| `ttb hooks ls`, `install`, `remove` | [точное состояние](hooks.md) |
| `ttb skill install`, `show` | [учит агентов](scripts.md#the-skill) этим командам |
| `ttb worktree new`, `ls`, `rm`, `clean`, `restore` | [рабочая копия на каждую задачу](worktrees.md#on-the-command-line) |

## Машины и телефон
{: #machines-and-the-phone}

| Команда | |
|---|---|
| `ttb machine ls`, `add`, `rm` | [сохранённые машины](remote.md) |
| `ttb machine install HOST` | помещает ttb туда |
| `ttb machine ports [HOST]`, затем `add`, `rm`, `on` или `off` | [порты, которые открываются при каждом подключении](ports.md#ports-of-a-machine) |
| `ttb machine forward HOST PORT...` | [порты](ports.md) |
| `ttb machine forget NAME` | убирает её пароли из связки ключей |
| `ttb machine clipboard NAME on` или `off` | могут ли её программы копировать сюда |
| `ttb phone [--tailscale]`, `phone ls`, `phone rm NAME` | [телефон](phone.md) |

## Сама программа
{: #the-program-itself}

| Команда | |
|---|---|
| `ttb doctor` | проверяет, всё ли на месте |
| `ttb server start`, `stop`, `restart`, `status`, `logs` | сервер; `stop` завершает все оболочки |
| `ttb update [--check]` | [новейшая версия](update.md) |
| `ttb setup` | на [Windows](windows.md#install): меню «Пуск» и `PATH` |
| `ttb version`, `ttb help` | |
