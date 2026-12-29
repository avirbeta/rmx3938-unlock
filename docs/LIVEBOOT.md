# LiveBoot 1.92 на RMX3938 (Android 16 + Magisk 31.1) — заметка

**LiveBoot** (Chainfire, `eu.chainfire.liveboot`, версия 1.92 от 11.03.2024) — загрузочная анимация, показывающая logcat/dmesg на экране во время загрузки. Приложение закрытое, в F-Droid его нет (Google Play / APKPure). В репозиторий APK не входит.

## Что проверено

- Установлено `eu.chainfire.liveboot` 1.92 (PseudoPro), root выдан в Magisk 31.1 (uid приложения получает `policy=2`).
- Приложение ставит два скрипта:

  ```
  /data/adb/post-fs-data.d/0000liveboot   (root:root, 0700)
  /data/adb/service.d/0000liveboot        (root:root, 0700)
  ```

  Оба ждут появления `/data/user_de/0/eu.chainfire.liveboot/files` и запускают
  `/system/bin/sh /data/user_de/0/eu.chainfire.liveboot/files/liveboot`.
- После перезагрузки LiveBoot реально работает: на экране во время загрузки цветной logcat (см. `docs/liveboot-bootlog.png`), а в `/cache/liveboot.log` после загрузки было ~2,8 МБ логов (опция **Save logs**).

## Настройки (по умолчанию проверенной конфигурации)

Logcat: уровни **All**, буферы **Main, System, Crash**, формат **Brief**, **Colors ON**; **Dmesg ON**; фон тёмный; **Lines 80**; **Word wrap ON**; **Save logs ON**; **Transparent OFF**; Freeload (PseudoPro) ON.

Все параметры передаются аргументами в скрипте `/data/user_de/0/eu.chainfire.liveboot/files/liveboot`, например:

```
... boot dark logcatlevels=VDIWEFS logcatbuffers=MSC logcatformat=brief dmesg=0-99 lines=80 wordwrap save fallbackwidth=720 fallbackheight=1600
```

Если приложение не даёт менять настройки (см. ниже), аргументы можно поправить в этом файле под root и перезагрузиться. Прозрачный фон — добавить `transparent` вместо `dark`.

## Нюанс с Magisk 31.1

В самом приложении пункты **Test run / Uninstall / Reboot** могут быть серыми («Root is required for this feature»): LiveBoot 1.92 через libsuperuser проверяет `su -V`/`su -v`, а Magisk 31.1 отдаёт `su -V` → `31100`, `su -v` → `31.1:MAGISKSU` — старый детектор не распознаёт формат. На фактическую работу это не влияет: root-политика выдана, скрипты установлены, логи на загрузке выводятся.

## Отключение

Удалить приложение и (под root) файлы:

```
/data/adb/post-fs-data.d/0000liveboot
/data/adb/service.d/0000liveboot
```

Либо в приложении **Uninstall** (если кнопка активна). После удаления скриптов перезагрузиться.
