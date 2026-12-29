# Magisk root на realme Note 60x (RMX3938), Android 16, Magisk 31.1

Проверено: загрузчик разблокирован (`ro.boot.flash.locked=0`, `verifiedbootstate=orange`), активный слот `_b`, раздел `init_boot` (8 МиБ).

## 1. Снять `init_boot_a` и `init_boot_b` через BROM

Телефон в BROM (Volume Down + USB), в папке `scripts/`:

```bat
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec read_part init_boot_a 0 0x800000 init_boot_a.img read_part init_boot_b 0 0x800000 init_boot_b.img reset
```

Появятся `init_boot_a.img` и `init_boot_b.img` по 8 388 608 байт (заголовок `ANDROID!`, header version 4, kernel_size=0, ramdisk_size=0x2820DD). Скопируйте оба в `backup\`.

Проверка активного слота: `adb shell getprop ro.boot.slot_suffix` → `_b`, значит патчим `init_boot_b.img`.

## 2. Поставить Magisk и пропатчить образ

```bat
C:\platform-tools\adb.exe install -r Magisk-v31.1.apk
C:\platform-tools\adb.exe push init_boot_b.img /sdcard/Download/init_boot_b.img
```

На телефоне: **Magisk → Установить (Install)** → прокрутить вниз → **Patch firmware / image** → **Select from storage** → `Download/init_boot_b.img` → **OK**.
Дождаться `Установка — Завершено!`, появится `/sdcard/Download/magisk_patched-31100_XXXXX.img`.

```bat
C:\platform-tools\adb.exe pull /sdcard/Download/magisk_patched-31100_XXXXX.img magisk_patched_init_boot_b.img
```

Проверьте: размер 8 388 608 Б, `ANDROID!`, ramdisk_size изменился (в нашем случае `0x215DB3`), SHA-256 отличается от стока.
Проверенный SHA-256: `47034CA8B672508732DE15F046D6E9D2811FA54FA330531698B4558B8A714132` (сток — `71ACCFB5…`).

## 3. Залить патченый `init_boot_b` через BROM

Телефон в BROM, затем:

```bat
5_FLASH_MAGISK_INIT_BOOT.bat
```

или вручную:

```bat
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w_force init_boot_b magisk_patched_init_boot_b.img reset
```

Ожидаемо: `Force Write init_boot_b Done`, телефон перезагружается. Первая загрузка может быть дольше обычной.

## 4. Проверка root и выдача прав

```bat
adb shell su -v      → 31.1:MAGISKSU
adb shell su -c id   → uid=0(root) gid=0(root) context=u:r:magisk:s0
```

В **Magisk v31.1 больше нет всплывающих запросов root** — доступ выдаётся заранее:
**Magisk → Superuser → «+» → выбрать приложение**. Для ADB: **Superuser → «+» → Оболочка (`com.android.shell`, SharedUID)** — после этого `adb shell su` работает. Проверить выданные политики можно только из root: `su -c 'magisk --sqlite "select * from policies"'` (`policy=2` — allow).

Настройки Magisk: **Zygisk** по умолчанию `Disabled` — включается в Настройках (нужна перезагрузка). Приложение Magisk обновлять можно обычным способом.

## Откат root

Залить стоковый `backup\init_boot_b.img` обратно в `init_boot_b` через BROM:

```bat
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w_force init_boot_b backup\init_boot_b.img reset
```

## Нюансы

- Root стоит только в активном слоте `b` (`init_boot_a` остаётся стоковым). После OTA/переключения слота root пропадёт — повторите шаг 3 для нового активного слота.
- OTA может перезаписать `init_boot` и вернуть сток; перед обновлением проверяйте `ro.boot.flash.locked` и наличие Magisk.
- `vbmeta`/dm-verity не трогали: на разблокированном загрузчике (`orange`) патченый `init_boot` грузится и так, `ro.boot.veritymode=enforcing` не мешает.
