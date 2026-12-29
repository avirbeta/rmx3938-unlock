# Снятие FRP через раздел `persist` (realme Note 60x, RMX3938, Android 16)

После разблокировки загрузчика телефон делает factory reset, и мастер настройки снова требует аккаунт Google (FRP). На RMX3938 FRP хранится в разделе `persist` (`ro.frp.pst=/dev/block/by-name/persist`, 2 МиБ).

## 1. Снять и изучить `persist`

Телефон в BROM (Volume Down + USB), в `scripts/`:

```bat
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec read_part persist 0 0x200000 persist.bin reset
```

Скопируйте `persist.bin` в `backup\` (оригинал с FRP — на случай, если понадобится вернуть как было).

В нашем дампе (RMX3938 F.25) ненулевыми были только два участка:

- `0x0..0x231` — 560 байт (заголовок + данные FRP);
- `0x1FD4DF..0x1FD506` — 40 байт (хвостовая копия).

Всё остальное (0x10000..0x1F0000) — нули; калибровок/серийников в `persist` не было. **Проверьте свой дамп**, прежде чем заливать нули целиком.

## 2. Сделать образ без FRP

Вариант А (точечно, безопаснее — только если структура как выше): скопировать `persist.bin` → `persist_no_frp.bin` и обнулить первые 4 КиБ и последние 64 КиБ:

```powershell
$b = [IO.File]::ReadAllBytes("persist.bin")
for ($i = 0; $i -lt 0x1000; $i++) { $b[$i] = 0 }
for ($i = 0x1F0000; $i -lt 0x200000; $i++) { $b[$i] = 0 }
[IO.File]::WriteAllBytes("persist_no_frp.bin", $b)
```

Вариант Б (2 МиБ нулей — в нашем случае дало тот же результат):

```powershell
[IO.File]::WriteAllBytes("persist_no_frp.bin", (New-Object byte[] 2097152))
```

SHA-256 полностью нулевого образа: `5647F05EC18958947D32874EEB788FA396A05D0BAB7C1B71F112CEB7E9B31EEE`.

## 3. Залить `persist_no_frp.bin`

Телефон в BROM:

```bat
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w_force persist persist_no_frp.bin reset
```

Ожидаемо: `Write Part Done: w_force, target: 0x200000` → `Force Write persist Done`, затем reset. Телефон загружается, мастер настройки проходит без запроса аккаунта Google.

## Если FRP всё равно появился

- Проверьте, что запись реально прошла: снова снимите `persist` и убедитесь, что он нулевой.
- FRP может дублироваться в других разделах (`opporeserve`, `oplusreserve*`) или в RPMB — тогда это тема отдельных исследований; в нашем случае хватило `persist`.
- **Не логиньтесь в Google-аккаунт до окончания настройки**, иначе FRP снова взведётся.

## Важно

- **Не восстанавливайте `backup\persist.bin`** без необходимости — это вернёт FRP-блокировку. Очищенный вариант — `persist_no_frp.bin`.
- После того как вы добавите Google-аккаунт в системе, Android снова запишет FRP-данные в `persist` (это нормально).
- Запись `persist` — только после бэкапа. Если что-то пошло не так, вернуть исходный `persist.bin` можно тем же способом:

```bat
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w_force persist backup\persist.bin reset
```
