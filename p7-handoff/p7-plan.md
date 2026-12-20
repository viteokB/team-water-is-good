# Практика 7 · NVKDrive

Рабочие ветки в `viteokB/team-water-is-good` содержат изменения, подготовленные с помощью Codex. Скрипты ниже берут из них **только разницу файлов**, создают новую ветку от командной `main` и добавляют изменения в индекс. Каждый участник проверяет код, выполняет свой коммит под своей учётной записью и открывает PR. Укажите помощь Codex в описании PR и в отчёте. Старые коммиты и опубликованные рабочие ветки сохраняются.

## Где запускать

Скачайте свой скрипт из таблицы и положите его рядом с клоном личного форка. Например, для Пименова:

```text
C:\somedir\
├── prepare-pimenov.ps1
└── team-water-is-good\     ← локальный клон elhates13/team-water-is-good
    └── .git\
```

Откройте PowerShell в корне клона. Проверьте, что `origin (push)` ведёт на ваш личный форк и рабочая копия чистая.

```powershell
Set-Location 'C:\somedir\team-water-is-good'
git remote -v
git status --short
```

Выполните только свою строку. Если скрипт лежит в другом месте, укажите его полный путь.

```powershell
& ..\prepare-viteokB.ps1 -ForkOwner viteokB
& ..\prepare-pimenov.ps1 -ForkOwner elhates13
& ..\prepare-zonov.ps1 -ForkOwner IvanZonov
& ..\prepare-anoshkin.ps1 -ForkOwner Tabashi-T
```

Скрипты можно запускать в любом порядке. Ветка 7.6 включает нужное ей логирование, если его ещё нет в командной `main`. Если 7.1–7.2 уже влиты, проверьте, что в подготовленной разнице остались только файлы 7.6. Если Git сообщает о конфликте, выполните `git status`, разрешите конфликт в указанных файлах и добавьте их через `git add` перед коммитом.

## Личный коммит и PR

После успешного запуска проверьте `git diff --cached`, выполните нужные тесты и проверьте свою Git-учётку. Укажите свои имя и подтверждённый в GitHub адрес, если текущие значения неверны. Для подписи Verified используйте подпись, настроенную в вашей Git-учётке.

```powershell
git config user.name
git config user.email
git diff --cached --check
git diff --cached
```

Сделайте **свой** коммит. Например, для ветки Пименова:

```powershell
git commit -m 'feature(api): add health checks and Compose startup'
if ($LASTEXITCODE -ne 0) { throw 'Не удалось создать коммит' }
git log -1 --format=fuller
git push -u origin HEAD
```

| Участник | Скрипт | Ветка для личного PR | Открыть PR |
|---|---|---|---|
| Брайденбихер В. Н. | [prepare-viteokB.ps1](prepare-viteokB.ps1) | `feat/7-job-observability-submission` | [7.1–7.2](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...viteokB:feat/7-job-observability-submission?expand=1) |
| Пименов С. А. | [prepare-pimenov.ps1](prepare-pimenov.ps1) | `feat/7-health-and-compose-submission` | [7.3 и 7.5](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...elhates13:feat/7-health-and-compose-submission?expand=1) |
| Зонов И. Ю. | [prepare-zonov.ps1](prepare-zonov.ps1) | `docs/7-booking-job-migration-submission` | [7.4](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...IvanZonov:docs/7-booking-job-migration-submission?expand=1) |
| Аношкин Г. | [prepare-anoshkin.ps1](prepare-anoshkin.ps1) | `test/7-dependency-failure-submission` | [7.6](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...Tabashi-T:test/7-dependency-failure-submission?expand=1) |

Перед открытием PR проверьте базу `AIProgramIngeneering2026/team-water-is-good:main` и список файлов. Укажите пункт, изменения, проверки и использование ИИ. Назначьте ревьюера из команды. После слияния внесите ссылку на личный PR в [черновик отчёта](https://github.com/viteokB/Zadania/blob/docs/p7-water-is-good/teams/water-is-good/p7.md).

## Что проверить по своей задаче

- **Брайденбихер, 7.1–7.2.** Структурированные события начала, успеха и отказа, отдельные correlation ID для POST и GET, общий `job_id`, отсутствие искусственного секрета в журнале. BookingJob остаётся синхронной. Приёмка требования о фоне открыта.
- **Пименов, 7.3 и 7.5.** Запуск Compose из чистого клона. При остановке PostgreSQL readiness меняется с 200 на 503, liveness остаётся 200. После запуска БД readiness возвращается в 200 без перезапуска API.
- **Зонов, 7.4.** Создание синтетической Job, перенос в отдельный PostgreSQL и чтение того же Job ID и Booking ID через API. Приёмку переноса между экземплярами одной СУБД нужно подтвердить.
- **Аношкин, 7.6.** Отказ фиксации PostgreSQL, откат бронирования, итог Job после истечения аренды и безопасные события журнала.

На объединённом дереве `37f2f0a` прошли 60 Release-тестов, покрытие ветвей ядра — 70,99%. Фактические команды и результаты приведены в черновике отчёта.
