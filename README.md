# realme Note 60x (RMX3938) — разблокировка загрузчика, снятие FRP, Magisk root

Готовые скрипты и инструкция для **realme Note 60x (RMX3938)** на **Unisoc Tiger T612 (ums9230, плата ums9230_latte)**, eMMC, A/B.

Проверено на реальном устройстве:

- модель **RMX3938** (product `RMX3938RU`, device `RE6095`), рынок — realme Note 60x;
- Android 16, сборка **`RMX3938export_16_F.25`**, ядро 5.15.189, активный слот `_b`;
- исходное состояние: `ro.boot.flash.locked=1`, `ro.boot.vbmeta.device_state=locked`, `ro.boot.verifiedbootstate=green`, ADB shell (uid 2000), без root;
- штатные `fastboot oem unlock` / `fastboot flashing unlock` на ums9230 не работают, пункт «Разблокировка загрузчика» в «Для разработчиков» бесполезен.

Результат после процедуры:

| Свойство | До | После |
|---|---|---|
| `ro.boot.flash.locked` | `1` | `0` |
| `ro.boot.vbmeta.device_state` | `locked` | `unlocked` |
| `ro.boot.verifiedbootstate` | `green` | `orange` |
| root | нет | **Magisk 31.1**, `su` → `uid=0(root) context=u:r:magisk:s0` |
| FRP (`persist`) | блокирует мастер настройки | очищен |

> ⚠️ Всё делается на свой страх и риск. Разблокировка стирает данные (factory reset), гарантия может быть аннулирована. Не прерывайте запись разделов и держите заряд батареи > 50 %.

---

## Как это работает

1. **CVE-2022-38694** — переполнение в BootROM Unisoc. `spd_dump` командой `exec_addr 0x65015f08` отправляет в BootROM ROP-цепочку `custom_exec_no_verify_65015f08.bin`, которая запускает FDL1/SPL без проверки подписи.
2. Адреса ums9230: FDL1 — `0x65000800`, FDL2/lk — `0x9efffe00`, ROP — `0x65015f08`.
3. `gen_spl-unlock` патчит ваш собственный SPL (NOP-ит проверки подписи в `nand_boot`) → `spl-unlock.bin`.
4. `fdl2-cboot.bin` (lk с патчем `do_cboot` из пакета TomKing062) пишется в `uboot_a` и `uboot_b`; затем через BootROM запускается `spl-unlock.bin`, который загружает этот lk и выполняет unlock — в `miscdata` по смещению 8192 пишутся unlock-данные (64 байта, не нули).
5. Стоковые SPL и lk возвращаются в оба слота, `misc` очищается.
6. **FRP**: данные FRP лежат в разделе `persist` (`ro.frp.pst=/dev/block/by-name/persist`). В нашем случае `persist` содержал только два FRP-блока (0x0–0x231 и хвост 0x1FD4DF–0x1FD506), всё остальное — нули. Очистка `persist` снимает FRP; калибровки не затрагиваются (бэкап обязателен).
7. **Magisk**: при наличии раздела `init_boot` (GKI, Android 13+) патчится `init_boot_b.img` в приложении Magisk и зашивается обратно через BootROM.

---

## Состав репозитория

```
scripts/
  0_BACKUP.bat                  бэкап splloader, uboot, misc, miscdata (свой дамп!)
  1_MAKE_PATCH.bat              gen_spl-unlock + chsize из своего бэкапа
  2_UNLOCK.bat                  стереть SPL → fdl2-cboot в оба uboot → spl-unlock → проверка miscdata
  3_RESTORE.bat                 вернуть стоковые SPL и lk в оба слота + misc-wipe
  4_CHECK_ADB.bat               проверка getprop после загрузки
  5_FLASH_MAGISK_INIT_BOOT.bat  залить magisk_patched_init_boot_b.img в init_boot_b через BROM
tools/README.md                 какие сторонние файлы положить в scripts/ (ссылки, SHA-256)
docs/MAGISK.md                  получение root через Magisk 31.1
docs/FRP_PERSIST.md             снятие FRP через persist
docs/LIVEBOOT.md                заметка про LiveBoot 1.92 (опционально)
docs/liveboot-bootlog.png       пример работы LiveBoot на этом устройстве
LICENSE                         MIT (только на эти скрипты и тексты)
```

**Бинарники и дампы в репозиторий не входят** (авторские права TomKing062/Chainfire и ваши личные данные устройства). Скачайте их по ссылкам из `tools/README.md` и положите рядом со скриптами в `scripts/`.

---

## Что понадобится

Все файлы кладутся в одну папку `scripts/`:

| Файл | Откуда взять |
|---|---|
| `spd_dump.exe` (x64 libusb, ver 235) + `libusb-1.0.dll` | ночные сборки TomKing062: https://nightly.link/TomKing062/action_spd_dump_it/workflows/build/main → `spd_dump_it_oldpath_235_67304bc_x64_Release.zip` (взят оттуда) |
| `fdl1-sign.bin`, `lk-fdl2-sign.bin` | стоковые FDL1 и lk (FDL2) из прошивки RMX3938. Приложены к issue #268: https://github.com/user-attachments/files/31625102/Realme_Note_60x_fdl.zip (для другой сборки лучше достать из своей прошивки) |
| `fdl1-dl.bin` | получится из `fdl1-sign.bin`: `gen_fdl1-dl.exe fdl1-sign.bin` |
| `gen_fdl1-dl.exe`, `gen_spl-unlock.exe`, `chsize.exe` | https://github.com/TomKing062/action_spd_dump_it/releases/download/260725/fdl1_spl_pgpt_tools_win64only_260909.zip |
| `custom_exec_no_verify_65015f08.bin`, `fdl2-cboot.bin`, `misc-wipe.bin` | `ums9230_universal_unlock_EMMC.zip` из релиза 1.72: https://github.com/TomKing062/CVE-2022-38694_unlock_bootloader/releases/download/1.72/ums9230_universal_unlock_EMMC.zip |
| `Magisk-v31.1.apk` (для root) | https://github.com/topjohnwu/Magisk/releases/tag/v31.1 |
| Zadig 2.9 (драйвер libusbK) | https://github.com/pbatard/libwdi/releases (для Windows) |

Контрольные SHA-256 файлов, на которых проверялась эта инструкция (сборка F.25):

```
fdl1-sign.bin                        E1FE65FD2F0AD5099757E954C7F2D6201CE3176DB3A0AC4C6AB388A6A607A011
fdl1-dl.bin                          ADE12AB4322CA0410D3DD9F215E63EE193BA45B4D795B0EDD1CD0962AE3B1B75
lk-fdl2-sign.bin                     24EB1A224402929FC3B3C860A8E428BAD859FF252EA40E7B238E2DD05BA0BAEE
fdl2-cboot.bin                       7E047DC508911F02D6D9F56F0FB3CEC1D4067BE55E9FFB3BB65E372B9D3EBDF6
misc-wipe.bin                        BD6B67E852D6072E6FB87040F2AC40216D5B661B7FA661E7024569ECF8DDB3A7
custom_exec_no_verify_65015f08.bin   32D8B796FF484C168D7FC63D9ED75D056D0833B55C7D65FBDAF2C548474F3C62
SPL стоковый (F.25), 65 560 Б         796E04F210FB2AC897C5A430065BF4ED202B22F924F4F815C848E046D9EBA403
SPL патченый spl-unlock.bin            E1885EED99B7C483478FC4973475A1805935B8D98E86CA4628A28C7BFE91CF60
init_boot_b.img сток, 8 МиБ            71ACCFB594287CCFD17BC0CF5F4D56C3D59128DD75AB7581DF6F783106AB515B
magisk_patched_init_boot_b.img        47034CA8B672508732DE15F046D6E9D2811FA54FA330531698B4558B8A714132
```

---

## Драйвер и вход в BROM (Windows 10)

1. Скачайте **Zadig** (https://github.com/pbatard/libwdi/releases), запустите от администратора.
2. Выключите телефон. Зажмите **Volume Down**, вставьте USB, держите кнопку **10–15 секунд**. В диспетчере устройств появится `CID:UM9230_SN:…` с USB ID **`1782:4D00`** (это BootROM/download mode).
3. В Zadig: **Options → List All Devices** → выберите `CID:UM9230_SN:…` (`1782 4D00`) → Target driver **libusbK** → **Replace Driver** → ждите `The driver was installed successfully`.
4. Драйвер ставится один раз. В дальнейшем для каждого входа в BROM: выключить → **Volume Down** + USB → держать 10–15 с.

Если в Zadig устройство не появляется — попробуйте `Power + Volume Down`, другой USB-порт (напрямую, не через хаб) или другой кабель; проверьте заряд батареи.

---

## Быстрый старт

Все команды выполняются из папки `scripts/` (там же лежат скачанные бинарники):

```bat
cd /d "C:\path\to\scripts"
0_BACKUP.bat        :: снять свой splloader, uboot, misc, miscdata (файлы окажутся в backup\)
1_MAKE_PATCH.bat    :: gen_spl-unlock + chsize из СВОЕГО бэкапа
2_UNLOCK.bat        :: 4 фазы unlock (см. ниже), проверить m.bin в конце
3_RESTORE.bat       :: вернуть стоковый SPL и lk в оба слота, очистить misc
4_CHECK_ADB.bat     :: проверить getprop, когда телефон загрузится
```

Между фазами `2_UNLOCK.bat` телефон придётся переводить в BROM (скрипт ждёт до 300 с и пишет подсказки):

1. `spd_dump ... e splloader e splloader_bak reset` — стираются оба SPL; телефон уходит в BROM fallback (не загружается — это нормально).
2. `spd_dump ... rawdata 1 ... w uboot_a fdl2-cboot.bin w uboot_b fdl2-cboot.bin reset` — в оба слота пишется unlock-lk.
3. Power cycle (отключить USB, Power 10–15 с, Volume Down + USB) и
   `spd_dump.exe exec_addr 0x65015f08 fdl spl-unlock.bin 0x65000800`
   Ожидаемо: `EXEC FDL1` → `CHECK_BAUD FAIL` / `usb_recv failed` → `device removed` (телефон перезагружается сам).
4. Power cycle и проверка `miscdata` (offset 8192, 64 байта):
   `spd_dump.exe ... read_part miscdata 8192 64 m.bin reset`
   `m.bin` — **64 ненулевых байта** = unlock-данные записаны; 64 нуля = не сработало, запускайте `3_RESTORE.bat` и разбирайтесь.

После `3_RESTORE.bat` телефон загружается в Android. Первый запуск — 1–3 минуты. После factory reset включите «Отладку по USB».

Проверка:

```
adb shell getprop ro.boot.flash.locked        → 0
adb shell getprop ro.boot.vbmeta.device_state → unlocked
adb shell getprop ro.boot.verifiedbootstate   → orange
```

Подробности по каждой команде — в самих `.bat` (они короткие и читаемые).

---

## Root (Magisk)

Подробно: [docs/MAGISK.md](docs/MAGISK.md). Кратко:

1. Снять `init_boot_a` и `init_boot_b` через BROM (`read_part init_boot_b 0 0x800000 init_boot_b.img`), сохранить бэкап.
2. Установить Magisk 31.1, закинуть `init_boot_b.img` в `Download`, в Magisk: **Установить → Patch firmware / image → Select from storage → init_boot.img → OK**.
3. Забрать `magisk_patched-*.img` как `magisk_patched_init_boot_b.img`, залить через BROM (`5_FLASH_MAGISK_INIT_BOOT.bat`).
4. В Magisk 31.1 нет всплывающих запросов root — доступ выдаётся заранее: **Superuser → «+» → приложение**. Для ADB-шела: **Superuser → «+» → Оболочка (com.android.shell)** — после этого `adb shell su` работает.

---

## FRP (persist)

Подробно: [docs/FRP_PERSIST.md](docs/FRP_PERSIST.md). Кратко: снять `persist` (2 МиБ) через BROM, сохранить бэкап, залить 2 МиБ нулей в `persist` (`w_force persist persist_no_frp.bin`). FRP-запрос в мастере настройки пропадает. **Не восстанавливайте исходный `persist` без нужды — вернёт FRP.**

---

## Откат и восстановление

- **Не загружается после unlock/root** — войти в BROM (Volume Down + USB) и запустить `3_RESTORE.bat` (SPL + lk + misc). Для отката root — залить `backup\init_boot_b.img` в `init_boot_b`:
  `spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w_force init_boot_b backup\init_boot_b.img reset`
- **Телефон «застрял в EDL»/чёрный экран** — отключить USB, держать Power 15–30 с (или все кнопки 30 с), зарядить, повторить вход в BROM. BootROM находится в кремнии и доступен всегда при исправном питании.
- **Не прерывайте запись разделов.** Если процесс прервался — просто повторите команду с начала (все операции идемпотентны).
- **Не используйте** `ums9230_universal_unlock_UFS.dangerous.zip` и UFS-FDL на eMMC-устройстве (и наоборот).
- **OTA и полный сброс** могут перезаписать `miscdata`/загрузчики и вернуть lock: перед обновлением проверяйте `getprop ro.boot.flash.locked`, бэкапы из `backup\` не удаляйте.
- Разблокировка неофициальная (через патч загрузчика, а не сервер Realme) — сервисы Realme могут не считать её «легальной».

---

## Благодарности и ссылки

- [TomKing062/CVE-2022-38694_unlock_bootloader](https://github.com/TomKing062/CVE-2022-38694_unlock_bootloader) — эксплойт, `gen_spl-unlock`, `gen_fdl1-dl`, `fdl2-cboot.bin`, `ums9230_universal_unlock_EMMC.zip`, wiki.
- [TomKing062/spreadtrum_flash](https://github.com/TomKing062/spreadtrum_flash) (`spd_dump`), ночные сборки: [nightly.link](https://nightly.link/TomKing062/action_spd_dump_it/workflows/build/main).
- [Issue #268](https://github.com/TomKing062/CVE-2022-38694_unlock_bootloader/issues/268) — отчёт Ven-sh по RMX3938 (Android 16): `unlock_autopatch_9230n.bat`, вложения `Realme_Note_60x_fdl.zip`, `files_i_used.zip`, `files_used.zip`.
- [Issue #174](https://github.com/TomKing062/CVE-2022-38694_unlock_bootloader/issues/174) — RMX3933 (Note 60), пояснения TomKing062 про `get_lock_status` и tethered boot.
- [topjohnwu/Magisk](https://github.com/topjohnwu/Magisk) — v31.1.
- [Chainfire LiveBoot](https://play.google.com/store/apps/details?id=eu.chainfire.liveboot) — v1.92.
- [NCC Group: Unisoc ROM vulnerabilities](https://research.nccgroup.com/2022/09/02/theres-another-hole-in-your-soc-unisoc-rom-vulnerabilities/).

## License

Код скриптов и тексты в этом репозитории — MIT (см. [LICENSE](LICENSE)). Сторонние инструменты и образы распространяются на условиях их авторов.

---

## Если это делает ребёнок

Всё, что здесь описано, реально сделать самому — без мастера и платных программ. Этот репозиторий так и появился: ребёнок сам разблокировал, починил (снял FRP) и зарутил свой realme Note 60x (RMX3938). Главное — читать подсказки скриптов, не спешить и не отключать USB во время записи. Если телефон не загрузился — это не конец: BROM находится в кремнии, и `3_RESTORE.bat` возвращает всё обратно.
