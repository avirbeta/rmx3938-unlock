# Сторонние файлы для папки `scripts/`

Скопируйте сюда (в `scripts/`) файлы из таблицы. Бинарники не входят в репозиторий.

| Файл | Источник | SHA-256 (проверенная версия) |
|---|---|---|
| `spd_dump.exe`, `libusb-1.0.dll` | https://nightly.link/TomKing062/action_spd_dump_it/workflows/build/main → `spd_dump_it_oldpath_235_67304bc_x64_Release.zip` (x64 libusb, ver 235) | — |
| `gen_fdl1-dl.exe`, `gen_spl-unlock.exe`, `chsize.exe` | https://github.com/TomKing062/action_spd_dump_it/releases/download/260725/fdl1_spl_pgpt_tools_win64only_260909.zip | — |
| `custom_exec_no_verify_65015f08.bin`, `fdl2-cboot.bin`, `misc-wipe.bin` | https://github.com/TomKing062/CVE-2022-38694_unlock_bootloader/releases/download/1.72/ums9230_universal_unlock_EMMC.zip | см. ниже |
| `fdl1-sign.bin`, `lk-fdl2-sign.bin` | стоковые FDL1 и lk (FDL2) из прошивки RMX3938; приложены к issue #268: https://github.com/user-attachments/files/31625102/Realme_Note_60x_fdl.zip | см. ниже |
| `fdl1-dl.bin` | получается на месте: `gen_fdl1-dl.exe fdl1-sign.bin` | `ADE12AB4…` |
| `Magisk-v31.1.apk` | https://github.com/topjohnwu/Magisk/releases/tag/v31.1 | `89CEFAC0…` |
| Zadig 2.9 | https://github.com/pbatard/libwdi/releases | — |

## Контрольные хеши (сборка RMX3938export_16_F.25)

```
fdl1-sign.bin                        E1FE65FD2F0AD5099757E954C7F2D6201CE3176DB3A0AC4C6AB388A6A607A011  (59 416 Б)
fdl1-dl.bin                          ADE12AB4322CA0410D3DD9F215E63EE193BA45B4D795B0EDD1CD0962AE3B1B75  (59 416 Б)
lk-fdl2-sign.bin                     24EB1A224402929FC3B3C860A8E428BAD859FF252EA40E7B238E2DD05BA0BAEE  (1 252 744 Б)
fdl2-cboot.bin                       7E047DC508911F02D6D9F56F0FB3CEC1D4067BE55E9FFB3BB65E372B9D3EBDF6  (1 047 272 Б)
misc-wipe.bin                        BD6B67E852D6072E6FB87040F2AC40216D5B661B7FA661E7024569ECF8DDB3A7  (2 048 Б)
custom_exec_no_verify_65015f08.bin   32D8B796FF484C168D7FC63D9ED75D056D0833B55C7D65FBDAF2C548474F3C62  (96 Б)
```

## Важно

- `spd_dump.exe` из `ums9230_universal_unlock_EMMC.zip` — 32-битный (COM-драйвер SPRD), на чистой Windows без x86 Visual C++ Runtime падает с `0xC000007B`. Поэтому используется x64 **libusb**-сборка и драйвер **libusbK** через Zadig. Если хотите COM-вариант — поставьте VC++ 2015–2022 x86 и SPD Driver R4.20.4201, а `Channel9.dll`/`Channel.ini` возьмите из zip.
- `fdl1-sign.bin` и `lk-fdl2-sign.bin` — из официальной прошивки RMX3938 (файлы из issue #268, внутри `lk-fdl2-sign.bin` строка `ums9230 latte 1000`). Для другой сборки/модели берите FDL1/lk из своей прошивки.
- Не используйте FDL и `fdl2-cboot.bin` из UFS-пакета на eMMC-устройстве и наоборот.
- После скачивания проверьте хеши: `Get-FileHash <файл> -Algorithm SHA256`.
