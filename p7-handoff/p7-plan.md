# Практика 7 · NVKDrive

Работа начинается от командной main на 148080b. Сохраняем синхронное выполнение BookingJob и существующие timeout/retry. Каждый владелец проверяет свой результат и открывает PR из своего форка в main организации. Скрипты запускаются из клона своего форка и публикуют полученные коммиты с сохранением авторства. Для viteokB исходная и целевая ветки уже находятся в одном форке.

## Как забрать ветку и открыть PR

Все четыре ветки опубликованы в форке `viteokB/team-water-is-good`. Скачайте или скопируйте свой скрипт из этой папки. В PowerShell перейдите в клон **своего форка** NVKDrive и проверьте `git remote -v`. Адрес push для `origin` должен вести на ваш GitHub-репозиторий. Замените `C:/path/to/p7-handoff` на путь к папке со скриптами и выполните только свою строку.

```powershell
& 'C:/path/to/p7-handoff/publish-viteokB.ps1' -ForkOwner 'viteokB'
& 'C:/path/to/p7-handoff/publish-pimenov.ps1' -ForkOwner 'elhates13'
& 'C:/path/to/p7-handoff/publish-zonov.ps1' -ForkOwner 'IvanZonov'
& 'C:/path/to/p7-handoff/publish-anoshkin.ps1' -ForkOwner 'Tabashi-T'
```

Скрипт скачивает ветку по SSH и отправляет её в ваш `origin`, сохраняя историю и авторство. При расхождении истории Git остановит операцию. Для viteokB ветка уже опубликована в нужном форке, поэтому можно сразу открыть ссылку на PR.

| Участник | Скрипт | Ветка | Открыть PR |
|---|---|---|---|
| Брайденбихер В. Н. | [publish-viteokB.ps1](publish-viteokB.ps1) | `feat/7-job-observability` | [7.1–7.2](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...viteokB:feat/7-job-observability?expand=1) |
| Пименов С. А. | [publish-pimenov.ps1](publish-pimenov.ps1) | `feat/7-health-and-compose` | [7.3 и 7.5](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...elhates13:feat/7-health-and-compose?expand=1) |
| Зонов И. Ю. | [publish-zonov.ps1](publish-zonov.ps1) | `docs/7-booking-job-migration` | [7.4](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...IvanZonov:docs/7-booking-job-migration?expand=1) |
| Аношкин Г. | [publish-anoshkin.ps1](publish-anoshkin.ps1) | `test/7-dependency-failure` | [7.6](https://github.com/AIProgramIngeneering2026/team-water-is-good/compare/main...Tabashi-T:test/7-dependency-failure?expand=1) |

Перед созданием PR проверьте базу `AIProgramIngeneering2026/team-water-is-good:main`, свою исходную ветку и список файлов. В описании укажите пункт практики, изменения и проверки. Назначьте ревьюера из команды. После слияния внесите ссылку на PR в [черновик отчёта](https://github.com/viteokB/Zadania/blob/docs/p7-water-is-good/teams/water-is-good/p7.md).

### Дополнительный шаг для 7.6

Сначала влейте PR 7.1–7.2. Затем Аношкин обновляет свою ветку 7.6 в клоне своего форка. Если локальная ветка уже существует, используйте `git switch $branch` вместо `git switch --track`.

```powershell
$branch = 'test/7-dependency-failure'
git fetch origin
if ($LASTEXITCODE -ne 0) { throw 'Не удалось получить ветки личного форка' }
git switch --track "origin/$branch"
if ($LASTEXITCODE -ne 0) { throw 'Не удалось переключиться на ветку' }
git fetch git@github.com:AIProgramIngeneering2026/team-water-is-good.git main
if ($LASTEXITCODE -ne 0) { throw 'Не удалось получить командную main' }
$teamMain = (git rev-parse FETCH_HEAD).Trim()
git merge --no-edit $teamMain
if ($LASTEXITCODE -ne 0) { throw 'Разрешите конфликты слияния перед публикацией' }
git diff --stat $teamMain HEAD
```

Убедитесь, что сравнение показывает только файлы 7.6, затем выполните `git push origin test/7-dependency-failure` и откройте ссылку из таблицы.

## Брайденбихер В. Н. · 7.1, 7.2

Добавить структурированные события начала и завершения выполнения BookingJob, включая бизнес-отказ. Описать поля времени, уровня, операции, job_id, исхода и кода ошибки. Назначать отдельный correlation ID созданию и чтению статуса, связать их с выполнением по job_id. Проверить успех, отказ, оба идентификатора и отсутствие искусственного секрета в захваченных логах. Согласовать имена полей и событий с владельцем 7.6. Фоновая обработка в текущей архитектуре отсутствует, поэтому буквальная приёмка 7.2 остаётся открытой.

## Пименов С. А. · 7.3, 7.5

Добавить liveness и readiness с реальной проверкой PostgreSQL для readiness. Добавить Dockerfile, Compose для API и БД, пример настроек и инструкции по запуску из чистого клона, тестам и остановке. Показать readiness 200, затем readiness 503 при liveness 200, затем восстановление readiness 200 после запуска БД при том же процессе API. Зафиксировать команды и фактические ответы.

## Зонов И. Ю. · 7.4

Создать синтетическую BookingJob через API в отдельной исходной PostgreSQL. Перенести её и нужные зависимости в новый экземпляр PostgreSQL с применёнными EF-миграциями, прочитать исходный job_id через API и проверить статус. Зафиксировать команды и результаты, исключить реальные данные. Допустимость переноса между экземплярами одной СУБД пока не подтверждена преподавателем.

## Аношкин Г. · 7.6

Выбрать внешнюю зависимость на пути BookingJob и автоматизировать отказ. Проверить итог через API. Зафиксировать безопасные события одного запроса и выводы, отдельно описать гипотезу, недостающие данные и способ проверки. Согласовать контракт событий с владельцем 7.1–7.2. Повторить сценарий после интеграции веток и сохранить фактический фрагмент журнала.

## Контрольная копия

Объединённое дерево для проверки находится в `../p7-worktrees/integration` на коммите `37f2f0a`. Прошли все 60 Release-тестов, покрытие ветвей ядра — 70,99%. Подтверждены запуск Compose из чистого клона, восстановление readiness без перезапуска API, перенос Job и откат при отказе PostgreSQL. Команды, результаты и фактические строки журнала внесены в [черновик p7.md](https://github.com/viteokB/Zadania/blob/docs/p7-water-is-good/teams/water-is-good/p7.md).
