# Дополнительное задание: анализ графа соавторства в Neo4j

Проект посвящён анализу открытого графа соавторства SNAP **ca-GrQc** (General Relativity and Quantum
Cosmology) средствами Neo4j Graph Data Science.

## Материалы

- Word-версия отчёта передана отдельным DOCX-файлом вместе с обновлением репозитория.

- [`report/report.md`](report/report.md) — текстовая версия отчёта со всеми основными результатами и командами.

- [`report/screenshots/`](report/screenshots/) — скриншоты выполнения, сгруппированные по этапам.

- [`report/figures/`](report/figures/) — диаграммы для отчёта.

- [`cypher/`](cypher/) — исполняемые Cypher-запросы по этапам.

- [`scripts/prepare_dataset.py`](scripts/prepare_dataset.py) — преобразование исходного SNAP-файла в CSV.

- [`scripts/README_windows.md`](scripts/README_windows.md) — инструкции для Windows / PowerShell.

- [`data/raw/`](data/raw/) — исходный датасет SNAP.

- [`data/processed/`](data/processed/) — подготовленные CSV и результаты алгоритмов.

## Окружение

| Компонент | Значение |

|---|---|

| ОС | Windows |

| Neo4j Desktop | 2.3.3 |

| Neo4j DBMS / Kernel | 2026.11.0, Enterprise |

| Cypher | 5.25 |

| Graph Data Science | 2026.11.0 |

| База данных | `graph-lab` |

| URI | `neo4j://127.0.0.1:7687` |

## Быстрый запуск

1. Запустить локальный DBMS и базу `graph-lab` в Neo4j Desktop.

2. Убедиться, что установлен Graph Data Science. Проверочные запросы находятся в [`cypher/00_environment_check.cypher`](cypher/00_environment_check.cypher).

3. Если нужно повторно подготовить файлы, выполнить из корня локального репозитория:

   ```powershell

   py .\доп-Neo4j\scripts\prepare_dataset.py

   ```

4. Скопировать `nodes.csv`, `edges.csv` и `pairs.csv` в папку `import` активного экземпляра Neo4j. Подробные команды приведены в [`scripts/README_windows.md`](scripts/README_windows.md).

5. В Neo4j Query выбрать базу `graph-lab`, проверить CSV запросами из `cypher/01_preview_csv.cypher`.

6. Для пустой базы выполнить `cypher/02_import_graph.cypher`, затем `03_gds_projection.cypher`.

7. Выполнить запросы из `04_shortest_paths.cypher`, `05_centrality.cypher`, `06_connected_components.cypher`, `07_louvain_communities.cypher` и `08_visualize_top_betweenness.cypher`.

> Важно: `02_import_graph.cypher` рассчитан на пустую базу. Не запускайте импорт повторно поверх уже загруженных вершин. Для повторного эксперимента используйте новую пустую базу или предварительно очистите учебную базу.

## Итоговые результаты

| Показатель | Результат |

|---|---:|

| Вершины | 5 242 |

| Уникальные рёбра после исключения петель | 14 484 |

| Случайные пары (`seed = 42`) | 1 000 |

| Достижимые пары | 657 (65,7%) |

| Недостижимые пары | 343 (34,3%) |

| Средняя длина достижимого кратчайшего пути | 6,09 |

| Максимальная длина кратчайшего пути | 11 |

| Компоненты связности (WCC) | 355 |

| Крупнейшая компонента | 4 158 (79,32%) |

| Сообщества Louvain в зафиксированном запуске | 391 |

| Модульность Louvain | 0,859791894565295 |

| Крупнейшее сообщество | 267 вершин |

| Лидер Betweenness | автор 13801 |

## Состояние скриншотов

Основные скриншоты окружения, подготовки данных, импорта, проекции, кратчайших путей,
центральностей, WCC и визуализации присутствуют. Два старых скриншота первого запуска Louvain не
используются для подтверждения финальных чисел и помещены в архив. Для полного комплекта
доказательств нужны два актуальных скриншота после `gds.louvain.write`; точное содержание и имена
файлов перечислены в [`report/screenshots/README.md`](report/screenshots/README.md).

## Источники данных

- [SNAP ca-GrQc](https://snap.stanford.edu/data/ca-GrQc.html)

- [Архив ca-GrQc.txt.gz](https://snap.stanford.edu/data/ca-GrQc.txt.gz)
