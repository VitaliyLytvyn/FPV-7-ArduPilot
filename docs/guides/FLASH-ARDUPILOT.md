# Прошивка ArduPilot на TBS Lucid H7

Слова:
- FC (flight controller, політний контролер) — плата, що керує польотом.
- DFU — режим USB мікросхеми. У ньому ПК записує нову прошивку в мікросхему.
- Прошивка (firmware) — програма на FC.
- Параметри (parameters) — налаштування FC (рама, мотори, радіо, фільтри).
- GCS (ground control software) — програма на ПК для керування дроном (Mission Planner).

Плата: V2, папка `TBS_LUCID_H7` (`tools/docs/16A-FC-STACK-PHOTOS.md`). Прошивка: Copter stable 4.7.3 (папку на сервері переглянуто 2026-12-05). Не 4.7.2: її збірка `TBS_LUCID_H7` шукає лише барометр DPS368, а TBS ставить DPS368 або BMP390 (PR 34431); 4.7.3 бачить обидва. TBS: плати, куплені до 2025-08-25, потребують 4.6.1 або новішої.

Папка: https://firmware.ardupilot.org/Copter/stable-4.7.3/TBS_LUCID_H7/

| Файл | Для чого |
|---|---|
| `arducopter_with_bl.hex` | Перше встановлення або повернення з Betaflight (DFU). `bl` = завантажувач (bootloader) усередині |
| `arducopter.apj` | Оновлення з працюючого ArduPilot (GCS) |
| `arducopter.elf` | Файл для налагодження. Не використовувати |
| `features.txt` | Список вбудованих функцій |
| `firmware-version.txt`, `git-version.txt` | Дані про версію |

Чужі папки: `-heli` (гелікоптер), `TBS_LUCID_H7V3`, `_OEM`, `_WING`, `_WING_AIO`, `TBS_LUCID_PRO`. Це інші збірки або плати.

У стандартній збірці немає DDS (`!AP_DDS_ENABLED` у `features.txt`). Використовуйте MAVLink.

## Безпека (усі процедури)

- Батарея відключена. Пропелерів немає. Живіть FC лише від кабелю USB.
- Кабель USB має передавати дані. Кабель лише для зарядки пристрій не показує.
- Прошивайте на Windows. WSL не бачить пристрій USB.
- Не відключайте USB, поки триває завантаження.

## Інструменти (встановити один раз)

1. Mission Planner і файл прошивки: `docs/guides/SETUP-STAGE1.md`, крок 1.
2. Якщо Windows не бачить плату в режимі DFU: посібник TBS, с. 7, радить запустити ImpulseRC Driver Fixer (https://impulserc.com/), коли FC уже в режимі завантажувача. Zadig (STM32 BOOTLOADER, драйвер WinUSB) — звичайний запасний варіант у настановах спільноти.
3. Лише запасний шлях (розділ B): STM32CubeProgrammer; встановлення — `docs/guides/FLASH-CUBEPROGRAMMER.md`, «Підготовка». Містить драйвер STM32 DFU. Може потребувати Java (wiki ArduPilot).

## A. Збережіть поточні налаштування перед прошивкою

Пропустіть, якщо плата нова й ніколи не налаштовувалась.

Якщо ArduPilot зараз працює:
1. Підключіть кабель USB. Відкрийте Mission Planner. Виберіть порт COM і швидкість 115200. Натисніть Connect.
2. Перейдіть Config → Full Parameter List.
3. Натисніть **Save to file**. Назвіть файл `lucid-h7-<дата>.param`. Зберігайте поза папкою Downloads.
4. Також збережіть нотатки про калібрування радіо й компаса, якщо ви їх вели (вони є в параметрах, але копія на папері допомагає).

Якщо зараз працює Betaflight: цей файл не підходить для ArduPilot. Дивіться `docs/guides/FLASH-BETAFLIGHT.md`, щоб усе одно зберегти налаштування Betaflight.

## B. Встановлення або перевстановлення (DFU, `arducopter_with_bl.hex`)

Використовуйте для першого встановлення, повернення з Betaflight і коли плата з ArduPilot не відповідає. Спершу виконайте розділ A.

Покроковий опис живе в одному місці, щоб копії не розходилися:
- **Основний шлях, Mission Planner:** `docs/guides/SETUP-STAGE1.md`, кроки 2–3. Там же сказано, що робити, коли запис не вдався.
- **Запасний шлях, STM32CubeProgrammer** (коли Mission Planner пише «Device Firmware Upgrade failed» або «Image file format not recognized»): `docs/guides/FLASH-CUBEPROGRAMMER.md`.

Невдала прошивка не «вбиває» плату: режим DFU записаний у ROM мікросхеми, тож почати знову можна завжди (ArduPilot wiki, «Loading Firmware onto boards without existing ArduPilot firmware»).

## C. Відновлення налаштувань

Використовуйте після B або після будь-якого стирання.

1. Підключіться в Mission Planner (B, основний шлях, крок 10).
2. Config → Full Parameter List. Натисніть **Load from file**. Виберіть файл `.param` з розділу A.
3. Mission Planner покаже змінені значення. Натисніть **Write Params** (записує їх у FC).
4. Перезавантажте FC: відключіть USB, підключіть знову.
5. Перевірка: значення лишились (вибірково `FRAME_CLASS`, порти `SERIAL`, `FS_THR_ENABLE`).
6. Після Reset to Default повторіть калібрування акселерометра й компаса: скидання стирає їхній прапорець «відкалібровано», навіть якщо ви завантажите старі параметри. Також перевірте калібрування радіо. Тест моторів має пройти без пропелерів.

Правило wiki і форумів: зберігайте файл з назвою версії і ніколи не завантажуйте файл зі старішої версії в новішу прошивку. Використовуйте його лише для відновлення тієї самої версії або після пониження версії. Новіша версія сама перетворює й перейменовує параметри при першому запуску (у 4.7 деякі перейменовано й змінено масштаб). Джерело: https://ardupilot.org/planner/docs/common-loading-firmware.html і теми форумів, прочитано 2026-11-08.

Після прошивки DFU тієї самої версії (4.7.3 → 4.7.3) розділ C — шлях назад. Compare Params (та сама сторінка) показує відмінності перед записом.

## D. Оновлення (ArduPilot уже працює)

Спершу виконайте розділ A. Потім — `docs/guides/FLASH-CUBEPROGRAMMER.md`, розділ «Просте оновлення» (файл `arducopter.apj` через Mission Planner). Оновлення до новішої версії того самого типу апарата зберігає налаштування.

## E. Повернення до початкового стану (заводські значення)

Mission Planner: Config → Full Parameter List → **Reset to Default**. FC перезавантажується сам. Спершу збережіть файл `.param`. Після скидання повторіть калібрування акселерометра й компаса (https://ardupilot.org/copter/docs/common-parameter-reset.html, прочитано 2026-11-08).

## F. Нотатки проєкту

- Після першої прошивки продовжуйте з `docs/guides/SETUP-STAGE1.md`, крок 3 (перевірка версії), далі кроки 4–5 (налаштування з файлу, акселерометр).
- Повернення з Betaflight: виконайте B. Betaflight не зберігає параметрів ArduPilot. Виконайте C, якщо є файл `.param`.

## Джерела

- ArduPilot hwdef README: https://github.com/ArduPilot/ardupilot/blob/master/libraries/AP_HAL_ChibiOS/hwdef/TBS_LUCID_H7/README.md («Initial firmware load can be done with DFU by plugging in USB with the bootloader button pressed», завантажити `with_bl.hex`; оновлення через `*.apj`). Прочитано 2026-11-08.
- Живий список папки: https://firmware.ardupilot.org/Copter/stable-4.7.3/TBS_LUCID_H7/ (6 файлів). Прочитано 2026-12-05.
- Проєкт: `tools/docs/14A-STAGE1-SPEC.md` рядок 139, `docs/03-PARTS.md`.
- Wiki ArduPilot, завантаження DFU: https://ardupilot.org/copter/docs/common-loading-firmware-onto-chibios-only-boards.html («with_bl.hex ... which is what DFU loading requires»; «.apj files cannot be used here»; STM32CubeProgrammer ставить драйвери DFU).
- Wiki ArduPilot, `.apj` у Mission Planner: https://ardupilot.org/copter/docs/common-loading-firmware-onto-pixhawk.html.
- Кнопки параметрів Mission Planner (Load from File, Save to file, Write Params, Compare Params, Reset to Default): https://ardupilot.org/planner/docs/mission-planner-configuration-and-tuning.html.
- Посібник TBS Lucid: https://www.team-blacksheep.com/media/files/tbs-lucid-manual.pdf с. 7 (драйвер), с. 39 (кнопка). Прочитано 2026-11-08.
- Завантаження DFU у Mission Planner (основний шлях розділу B): вихідний код, не wiki. https://github.com/ArduPilot/MissionPlanner `GCSViews/ConfigurationView/ConfigFirmwareManifest.cs` рядки 440–445 (`.hex` → «Do you want to upload this via DFU?» → `DFU.Flash`), `ExtLibs/Utilities/DFU.cs` (USB ID 0483:DF11, без перевірки: рядок 166 `// TODO find device again to verify new version`), `Drivers/STM32Bootloader.inf`. У коді з 2022-06-15, у релізі 1.3.83 (2025-09-10). Issue GitHub #1885 (задокументувати DFU) досі відкрите. Прочитано 2026-11-08. Звіту користувача про успіх не знайдено.
- Інші шляхи: сторінка DFU Loader https://firmware.ardupilot.org/Tools/WebTools/DFULoader/ ; код Betaflight Configurator https://github.com/betaflight/betaflight-configurator (`src/js/protocols/usbdfu.ts`, реліз 2026.6.2 від 2026-09-16); hwdef https://github.com/ArduPilot/ardupilot/blob/master/libraries/AP_HAL_ChibiOS/hwdef/TBS_LUCID_H7/hwdef.dat ; https://oscarliang.com/flash-ardupilot-kakute-f4-f7-fc/ . Прочитано 2026-11-08.
- Досі не перевірено: завантаження DFU через Mission Planner на справжній платі, чи інсталятор Mission Planner сам ставить драйвер DFU, назви вкладок і час STM32CubeProgrammer, назви меню QGroundControl, чи зберігає прошивка DFU параметри (wiki мовчить).

Не запускалось на справжній платі. Запишіть результат тут після першої прошивки.
