# Отчёт по дополнительному заданию

## Анализ графа соавторства учёных средствами Neo4j Graph Data Science

**Дисциплина:** Базы данных  
**Автор:** Сырчин А.Д.  
**Группа:** Р3222  
**Преподаватель:** Барсуков М.А.  
**Санкт-Петербург, 2026**

---

## План

1. Текст задания и выбор датасета.

2. Настройка окружения и подготовка данных.

3. Импорт графа в Neo4j.

4. Создание проекции GDS.

5. Поиск кратчайших путей между 1000 парами.

6. Расчёт и сравнение центральностей.

7. Поиск компонент связности.

8. Обнаружение сообществ и визуализация центральной вершины.

9. Выводы.

## 1. Текст задания и выбор датасета

Требуется загрузить открытый граф связей и выполнить анализ его структуры:

1. Найти кратчайшие пути между 1000 случайными парами вершин, определить распределение длин, среднее и максимальное значения.

2. Рассчитать Degree Centrality и Betweenness Centrality для всех вершин, вывести топ-10 по каждому показателю, сравнить рейтинги и объяснить различия.

3. Найти компоненты связности, определить размер крупнейшей компоненты и долю вершин вне неё.

4. Обнаружить сообщества и оценить, отражают ли они содержательную структуру графа.

5. Визуализировать подграф вокруг вершины с максимальной центральностью.

В качестве открытого набора данных выбран **ca-GrQc** из коллекции SNAP Stanford University — граф
соавторства в области General Relativity and Quantum Cosmology. Вершины — авторы, рёбра — совместное
написание научной статьи. Исходные идентификаторы анонимизированы и представлены числами, поэтому
содержательная интерпретация конкретных групп по темам или фамилиям невозможна без дополнительного
обогащения данных.

Источник: <https://snap.stanford.edu/data/ca-GrQc.html>. Архив данных:
<https://snap.stanford.edu/data/ca-GrQc.txt.gz>.

## 2. Настройка окружения и подготовка данных

### 2.1. Среда

| Компонент | Значение |

|---|---|

| ОС | Windows |

| Neo4j Desktop | 2.3.3 |

| Neo4j DBMS / Kernel | 2026.11.0, Enterprise |

| Cypher | 5.25 |

| Graph Data Science | 2026.11.0 |

| Название базы | `graph-lab` |

| URI подключения | `neo4j://127.0.0.1:7687` |

Проверка выполнялась запросами `CALL dbms.components()`, `RETURN gds.version()` и `CALL gds.list()`.
Все три нужных алгоритма были доступны: `gds.betweenness.stream`, `gds.wcc.stream`,
`gds.louvain.stream`.

Скриншоты проверки окружения: [`01_desktop.jpg`](screenshots/01_environment/01_desktop.jpg),
[`02_database.jpg`](screenshots/01_environment/02_database.jpg),
[`03_gds_plugin.jpg`](screenshots/01_environment/03_gds_plugin.jpg),
[`04_environment_check_1.jpg`](screenshots/01_environment/04_environment_check_1.jpg),
[`04_environment_check_2.jpg`](screenshots/01_environment/04_environment_check_2.jpg).

### 2.2. Подготовка исходного графа

Исходный файл `ca-GrQc.txt.gz` считывался скриптом
[`scripts/prepare_dataset.py`](../scripts/prepare_dataset.py). В скрипте:

- пропускаются пустые строки и комментарии;

- обе вершины каждой строки добавляются в множество авторов до обработки петли;

- петли исключаются из графа;

- неориентированная пара приводится к каноническому виду `(min(source, target), max(source, target))`;

- повторные и обратные записи исключаются;

- 1000 уникальных пар вершин выбираются с `random.Random(42)`.

Команда запуска из корня репозитория:

```powershell

py .\доп-Neo4j\scripts\prepare_dataset.py

```

Контрольный результат подготовки:

| Показатель | Значение |

|---|---:|

| Исходных строк с рёбрами | 28 980 |

| Вершин | 5 242 |

| Уникальных рёбер без петель | 14 484 |

| Исключено повторных/обратных записей | 14 484 |

| Исключено петель | 12 |

| Случайных пар | 1 000 |

| Seed | 42 |

В исходной статистике SNAP указано 14 496 рёбер. Подготовленная модель содержит 14 484 связи,
поскольку 12 петель исключены: `14 496 - 12 = 14 484`. Число вершин при этом сохранено равным 5 242
— включая вершины, встречавшиеся в петлях.

Созданы файлы `nodes.csv`, `edges.csv`, `pairs.csv` в `data/processed/`. Скриншоты подготовки:
[`01_dataset_info.jpg`](screenshots/02_dataset/01_dataset_info.jpg),
[`02_dataset_preparation.jpg`](screenshots/02_dataset/02_dataset_preparation.jpg).

### 2.3. PowerShell: копирование CSV в Neo4j Import

После выбора локального DBMS в Neo4j Desktop использовался пункт `Open path in terminal`. В
открывшемся терминале выполнялись команды (значение `$repo` заменяется на путь к локальной копии
репозитория):

```powershell

$repo = "C:\Users\Lenovo\.vscode\itmo-db"
$src = Join-Path $repo "доп-Neo4j\data\processed"
New-Item -ItemType Directory -Force -Path ".\import"
Copy-Item "$src\nodes.csv" ".\import\nodes.csv" -Force
Copy-Item "$src\edges.csv" ".\import\edges.csv" -Force
Copy-Item "$src\pairs.csv" ".\import\pairs.csv" -Force
Get-ChildItem ".\import" | Select-Object Name, Length

```

В Query были проверены заголовки `id`, `source`, `target`, затем количество строк в `pairs.csv` —

1000. Важно, что запросы выполнялись в базе `graph-lab`, а не в стандартной базе `neo4j`.

## 3. Импорт графа в Neo4j

### 3.1. Модель данных

Используется следующая модель:

- узел `(:Author {id: INTEGER})`;

- связь `(:Author)-[:COAUTHORED_WITH]->(:Author)`.

В исходном CSV каждая неориентированная пара хранится один раз. В Neo4j связь записана в одном
направлении, а при проекции GDS её ориентация изменяется на `UNDIRECTED`.

### 3.2. Создание ограничения уникальности

```cypher

CREATE CONSTRAINT author_id IF NOT EXISTS
FOR (a:Author)
REQUIRE a.id IS UNIQUE;

```

### 3.3. Импорт вершин

```cypher

LOAD CSV WITH HEADERS
FROM 'file:///nodes.csv' AS row
CALL {
    WITH row
    CREATE (:Author {id: toInteger(row.id)})
} IN TRANSACTIONS OF 1000 ROWS;

```

После импорта проверено:

```cypher

MATCH (a:Author)
RETURN count(a) AS authors;

```

Результат — **5 242 автора**.

### 3.4. Импорт связей

```cypher

LOAD CSV WITH HEADERS
FROM 'file:///edges.csv' AS row
CALL {
    WITH row
    MATCH (source:Author {id: toInteger(row.source)})
    MATCH (target:Author {id: toInteger(row.target)})
    MERGE (source)-[:COAUTHORED_WITH]->(target)
} IN TRANSACTIONS OF 1000 ROWS;

```

Итоговая проверка:

```cypher

MATCH (a:Author)
OPTIONAL MATCH (a)-[r:COAUTHORED_WITH]->()
RETURN count(DISTINCT a) AS authors, count(r) AS relationships;

```

Получено **5 242 вершины и 14 484 связи**. Скриншот:
[`03_graph_import_validation.jpg`](screenshots/03_import/03_graph_import_validation.jpg).

## 4. Создание проекции GDS

Алгоритмы Graph Data Science работают с графом, загруженным в память. Поэтому создана проекция
`caGrQc`:

```cypher

CALL gds.graph.project(
    'caGrQc',
    'Author',
    {
        COAUTHORED_WITH: {
            orientation: 'UNDIRECTED'
        }
    }
)
YIELD graphName, nodeCount, relationshipCount, projectMillis
RETURN graphName, nodeCount, relationshipCount, projectMillis;

```

Результат:

| Показатель | Значение |

|---|---:|

| Имя проекции | `caGrQc` |

| Вершины | 5 242 |

| Связи в проекции | 28 968 |

Число связей в проекции вдвое больше числа хранимых связей, поскольку граф проецируется как
неориентированный. В исходной базе остаётся 14 484 записи отношений, а проекция GDS представляет
каждую связь в двух направлениях.

Скриншот: [`04_gds_projection.jpg`](screenshots/04_projection/04_gds_projection.jpg).

## 5. Кратчайшие пути между 1000 случайными парами

Для каждой пары из `pairs.csv` запускался `gds.shortestPath.dijkstra.stream`. Все рёбра равнозначны,
поэтому длина пути равна количеству рёбер. Если вершины находятся в разных компонентах, длина пути
равна `null`, статус — `UNREACHABLE`.

Основной запрос:

```cypher

LOAD CSV WITH HEADERS
FROM 'file:///pairs.csv' AS row
MATCH (source:Author {id: toInteger(row.source)})
MATCH (target:Author {id: toInteger(row.target)})
CALL {
    WITH source, target
    CALL gds.shortestPath.dijkstra.stream('caGrQc', {
        sourceNode: source,
        targetNodes: target
    })
    YIELD totalCost
    RETURN min(totalCost) AS distance
}
RETURN
    toInteger(row.source) AS source,
    toInteger(row.target) AS target,
    toInteger(distance) AS pathLength,
    CASE WHEN distance IS NULL THEN 'UNREACHABLE'
         ELSE 'REACHABLE' END AS status
ORDER BY source, target;

```

Результаты сохранены в `data/processed/shortest_paths.csv`.

### 5.1. Сводная статистика

| Показатель | Значение |

|---|---:|

| Всего пар | 1 000 |

| Достижимых пар | 657 (65,7%) |

| Недостижимых пар | 343 (34,3%) |

| Средняя длина пути среди достижимых | 6,09 |

| Максимальная длина | 11 |

Недостижимые пары не включались в среднее и максимум. Доля 34,3% относится к выбранной случайной
выборке, а не ко всем возможным парам вершин графа.

Скриншоты: [`05_pairs_check.jpg`](screenshots/05_shortest_paths/05_pairs_check.jpg),
[`06_shortest_path_statistics.jpg`](screenshots/05_shortest_paths/06_shortest_path_statistics.jpg),
[`07_path_distribution.png`](screenshots/05_shortest_paths/07_path_distribution.png).

### 5.2. Распределение длин

| Длина пути (рёбра) | Количество пар |

|---:|---:|

| 1 | 2 |

| 2 | 7 |

| 3 | 20 |

| 4 | 47 |

| 5 | 148 |

| 6 | 184 |

| 7 | 151 |

| 8 | 63 |

| 9 | 21 |

| 10 | 11 |

| 11 | 3 |

| **Итого** | **657** |

Наиболее частая длина — 6 рёбер. На пути длиной 5–7 рёбер приходится 483 из 657 достижимых пар
(73,5%). Это показывает, что внутри связанных частей графа кратчайшие пути для выбранной выборки
обычно относительно невелики.

![Распределение длин кратчайших путей](figures/path_length_distribution.png)

## 6. Центральность вершин

Для всех вершин рассчитаны Degree Centrality и Betweenness Centrality. Для получения таблиц
использовались потоковые процедуры `gds.degree.stream` и `gds.betweenness.stream`.

### 6.1. Топ-10 Degree Centrality

Degree показывает число непосредственных соседей вершины, то есть количество соавторов в данной
модели графа.

| Место | Автор ID | Degree |

|---:|---:|---:|

| 1 | 21012 | 81 |

| 2 | 21281 | 79 |

| 3 | 12365 | 77 |

| 4 | 22691 | 77 |

| 5 | 6610 | 68 |

| 6 | 9785 | 68 |

| 7 | 21508 | 67 |

| 8 | 17655 | 66 |

| 9 | 2741 | 65 |

| 10 | 19423 | 63 |

Источник данных: `data/processed/degree_top10.csv`. Скриншот:
[`01_degree_top10.jpg`](screenshots/06_centrality/01_degree_top10.jpg).

### 6.2. Топ-10 Betweenness Centrality

Betweenness характеризует, насколько часто вершина входит в кратчайшие пути между другими парами
вершин. Высокое значение может указывать на роль посредника между частями сети.

| Место | Автор ID | Betweenness |

|---:|---:|---:|

| 1 | 13801 | 508 435,354 |

| 2 | 9572 | 352 746,525 |

| 3 | 14599 | 349 992,173 |

| 4 | 7689 | 342 881,133 |

| 5 | 13929 | 338 516,368 |

| 6 | 5052 | 335 351,920 |

| 7 | 14485 | 322 725,946 |

| 8 | 2710 | 306 964,800 |

| 9 | 14265 | 270 935,455 |

| 10 | 17655 | 247 145,822 |

Источник данных: `data/processed/betweenness_top10.csv`. Скриншот:
[`02_betweenness_top10.jpg`](screenshots/06_centrality/02_betweenness_top10.jpg).

### 6.3. Сравнение показателей

В пересечении двух топ-10 находится один автор — **17655**:

| Показатель | Значение | Место в топ-10 |

|---|---:|---:|

| Degree | 66 | 8 |

| Betweenness | 247 145,822 | 10 |

Остальные лидеры рейтингов различаются. Автор с большим числом непосредственных соавторов не
обязательно выступает главным посредником на кратчайших путях. Degree характеризует локальное
количество связей, Betweenness — положение вершины в глобальной структуре путей.

Скриншот: [`03_centrality_comparison.jpg`](screenshots/06_centrality/03_centrality_comparison.jpg).
Полная таблица: `data/processed/centrality_comparison.csv`.

## 7. Компоненты связности

Для поиска компонент применён алгоритм `gds.wcc.stream`.

### 7.1. Сводная статистика

| Показатель | Значение |

|---|---:|

| Всего вершин | 5 242 |

| Компонент связности | 355 |

| Крупнейшая компонента | 4 158 |

| Вершин вне крупнейшей компоненты | 1 084 |

| Доля вне крупнейшей компоненты | 20,68% |

| Доля крупнейшей компоненты | 79,32% |

### 7.2. Десять крупнейших компонент

| Место | Component ID | Размер |

|---:|---:|---:|

| 1 | 2 | 4 158 |

| 2 | 78 | 14 |

| 3 | 296 | 12 |

| 4 | 950 | 10 |

| 5 | 931 | 9 |

| 6 | 742 | 9 |

| 7 | 388 | 8 |

| 8 | 251 | 8 |

| 9 | 631 | 8 |

| 10 | 681 | 8 |

Крупнейшая компонента существенно превосходит остальные. В графе имеется одна большая связная часть
и множество небольших изолированных компонент. Скриншоты:
[`01_wcc_summary.jpg`](screenshots/07_wcc/01_wcc_summary.jpg) и
[`02_wcc_top_components.jpg`](screenshots/07_wcc/02_wcc_top_components.jpg). Полная таблица топ-10
сохранена в `data/processed/wcc_components_top10.csv`.

## 8. Сообщества Louvain и визуализация

### 8.1. Фиксация разбиения Louvain

Для получения одного согласованного результата алгоритм был запущен через `gds.louvain.write` с
записью идентификатора сообщества в свойство `louvainCommunity` каждого автора.

```cypher

CALL gds.louvain.write(
    'caGrQc',
    {writeProperty: 'louvainCommunity'}
)
YIELD
    nodePropertiesWritten,
    communityCount,
    ranLevels,
    modularity,
    modularities,
    communityDistribution
RETURN
    nodePropertiesWritten,
    communityCount,
    ranLevels,
    modularity,
    modularities,
    communityDistribution;

```

Итоговые показатели сохранённого запуска:

| Показатель | Значение |

|---|---:|

| Записано свойств вершин | 5 242 |

| Сообществ | 391 |

| Уровней алгоритма | 4 |

| Модульность | 0,8597918946 |

| Минимальный размер | 1 |

| Медианный размер | 3 |

| Средний размер | 13,40665 |

| 90-й перцентиль размера | 9 |

| 95-й перцентиль | 86 |

| 99-й перцентиль | 242 |

| Максимальный размер | 267 |

### 8.2. Топ-10 крупнейших сообществ

После записи результата топ-10 получен запросом к свойству `louvainCommunity`:

```cypher

MATCH (a:Author)
WHERE a.louvainCommunity IS NOT NULL
WITH a.louvainCommunity AS communityId, count(*) AS communitySize
RETURN communityId, communitySize
ORDER BY communitySize DESC
LIMIT 10;

```

| Место | Community ID | Размер |

|---:|---:|---:|

| 1 | 1934 | 267 |

| 2 | 4482 | 264 |

| 3 | 1719 | 245 |

| 4 | 2580 | 242 |

| 5 | 3202 | 209 |

| 6 | 510 | 208 |

| 7 | 3451 | 196 |

| 8 | 1286 | 190 |

| 9 | 1745 | 169 |

| 10 | 4534 | 164 |

Десять крупнейших сообществ включают в сумме 2 154 вершины (около 41,1% графа). Модульность около
0,86 указывает на выраженную структуру сообществ в терминах используемого графа. При этом медианный
размер равен 3, поэтому распределение сильно смещено к небольшим группам. Поскольку авторы
представлены анонимными ID, сообщества можно интерпретировать только структурно, а не приписывать им
конкретные научные направления.

**Примечание по скриншотам.** В исходной загрузке репозитория находились два снимка предыдущего
запуска Louvain (392 сообщества, модульность около 0,86106, максимум 313). Они не соответствуют
финальному результату и перенесены в `screenshots/_archive/louvain/`. В текущем комплекте итоговые
числа и CSV уже обновлены, но для полного подтверждения нужны два новых снимка в
`screenshots/08_louvain/`: результат `gds.louvain.write` (5 242 свойств, 391 сообщество, 4 уровня,
модульность 0,859791894565295) и топ-10 сохранённого разбиения (крупнейшее сообщество 267 вершин).

### 8.3. Визуализация вершины с максимальной Betweenness

Вершина с максимальной центральностью посредничества — **автор 13801** (`Betweenness = 508
435,354`). Для визуализации был возвращён его подграф первого порядка:

```cypher

MATCH (center:Author {id: 13801})
      -[r:COAUTHORED_WITH]-
      (neighbor:Author)
RETURN center, r, neighbor;

```

Визуализация демонстрирует центральную вершину и её непосредственных соавторов. Высокое значение
Betweenness отражает не только число соседей, но и положение автора на кратчайших путях между
другими участниками сети.

Скриншот: [`01_center_graph.png`](screenshots/09_visualization/01_center_graph.png). В Word-отчёте
также приведён табличный результат запроса.

## 9. Выводы по работе

В ходе дополнительного задания был загружен и исследован граф соавторства SNAP ca-GrQc с 5 242
вершинами и 14 484 уникальными связями без петель. Для анализа был подготовлен граф в Neo4j и
создана неориентированная GDS-проекция.

По 1000 случайным парам кратчайший путь существует для 657 пар. Средняя длина найденного пути равна
6,09 ребра, максимальная — 11. Наиболее часто встречается длина 6 рёбер.

Сравнение центральностей показало, что Degree и Betweenness выделяют разные типы структурно важных
вершин. В оба топ-10 входит только автор 17655. Лидер по Betweenness — автор 13801.

Алгоритм WCC обнаружил 355 компонент. Крупнейшая содержит 4 158 авторов (79,32%); вне неё находятся
1 084 вершины (20,68%).

Louvain после фиксации результата определил 391 сообщество с модульностью 0,85979. Это
свидетельствует о выраженной структуре групп по связям соавторства. Большая часть сообществ мала,
при этом существуют крупные группы до 267 вершин.

Таким образом, выполнены все вычислительные пункты задания: кратчайшие пути, две метрики
центральности, сравнение топ-10, компоненты связности, обнаружение сообществ и визуализация вершины
с максимальной Betweenness.

## Источники

1. SNAP, ca-GrQc Dataset: <https://snap.stanford.edu/data/ca-GrQc.html>.

2. Архив ca-GrQc: <https://snap.stanford.edu/data/ca-GrQc.txt.gz>.

3. Neo4j Graph Data Science — руководство по алгоритмам: <https://neo4j.com/docs/graph-data-science/current/algorithms/>.

4. Neo4j Graph Data Science — руководство по проекциям графа: <https://neo4j.com/docs/graph-data-science/current/management-ops/graph-creation/graph-project/>.
