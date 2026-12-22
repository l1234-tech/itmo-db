# Подготовка и импорт данных в Windows

Все команды выполняются из PowerShell. Команды рассчитаны на локальную копию репозитория `itmo-db`;
замените `$repo` на свой реальный путь.

## 1. Проверка Python и подготовка CSV

```powershell

py --version
$repo = "C:\Users\Lenovo\.vscode\itmo-db"
py "$repo\доп-Neo4j\scripts\prepare_dataset.py"

```

Скрипт читает `доп-Neo4j\data\raw\ca-GrQc.txt.gz` и создаёт `nodes.csv`, `edges.csv`, `pairs.csv` в
`доп-Neo4j\data\processed\`.

Ожидаемая контрольная статистика:

- исходных строк с рёбрами: 28 980;

- вершин: 5 242;

- уникальных рёбер без петель: 14 484;

- удалено повторных/обратных записей: 14 484;

- исключено петель: 12;

- случайных пар: 1 000;

- `seed`: 42.

## 2. Копирование CSV в локальный Neo4j Import

В Neo4j Desktop откройте меню экземпляра `Graph Analytics — ca-GrQc` → `Open folder` → `Open path in
terminal`. В открывшемся PowerShell текущая папка должна быть корнем DBMS. Затем выполните:

```powershell

$repo = "C:\Users\Lenovo\.vscode\itmo-db"
$src = Join-Path $repo "доп-Neo4j\data\processed"
New-Item -ItemType Directory -Force -Path ".\import"
Copy-Item "$src\nodes.csv" ".\import\nodes.csv" -Force
Copy-Item "$src\edges.csv" ".\import\edges.csv" -Force
Copy-Item "$src\pairs.csv" ".\import\pairs.csv" -Force
Get-ChildItem ".\import" | Select-Object Name, Length

```

Если локальная копия репозитория лежит в другом месте, поменяйте только значение `$repo`.
`pairs.csv` нужен для этапа кратчайших путей; его также копируем заранее.

## 3. Важные замечания

- В Neo4j Query выберите базу `graph-lab`, а не `neo4j`.

- `LOAD CSV` использует `file:///имя-файла` и читает из каталога `import` активного DBMS.

- Импорт вершин из `02_import_graph.cypher` рассчитан на пустую базу. Не запускайте его второй раз поверх уже загруженных вершин.

- Пароль от Neo4j не записывайте в репозиторий и не добавляйте в отчёт.

- Исходный `.gz` и подготовленные CSV в репозитории уже сохранены; не коммитьте локальную папку DBMS.
