# Реестр скриншотов

Скриншоты сгруппированы по этапам выполнения. Промежуточные ошибки и неудачные попытки настройки не
включены в основной комплект. В Word-отчёт дополнительно встроены фрагменты табличных результатов.

| Папка | Этап / содержание | Статус |

|---|---|---|

| `01_environment/` | Запущенный DBMS, база `graph-lab`, версия Neo4j, GDS и доступность алгоритмов | Готово |

| `02_dataset/` | Страница SNAP и результат подготовки CSV | Готово |

| `03_import/` | Контрольное число вершин и связей после импорта | Готово |

| `04_projection/` | Создание и проверка GDS-проекции `caGrQc` | Готово |

| `05_shortest_paths/` | Проверка 1000 пар, сводная статистика и распределение длин путей | Готово |

| `06_centrality/` | Degree, Betweenness и сравнение двух топ-10 | Готово |

| `07_wcc/` | Сводка WCC и топ-10 компонент | Готово |

| `08_louvain/` | Финальный `gds.louvain.write` и топ-10 сохранённого разбиения | Нужны 2 актуальных снимка |

| `09_visualization/` | Визуализация окрестности автора 13801 | Готово |

| `_archive/louvain/` | Снимки предыдущего запуска Louvain; не являются доказательством финальных результатов | Архив |

## Два недостающих скриншота

После `gds.louvain.write` нужно добавить два снимка из одного и того же зафиксированного разбиения:

1. `08_louvain/01_louvain_write_final.png` — вывод `gds.louvain.write`: `nodePropertiesWritten = 5242`, `communityCount = 391`, `ranLevels = 4`, `modularity = 0.859791894565295`.

2. `08_louvain/02_louvain_top10_final.png` — топ-10 из записанного свойства `louvainCommunity`: `1934/267`, `4482/264`, `1719/245`, `2580/242`, `3202/209`, `510/208`, `3451/196`, `1286/190`, `1745/169`, `4534/164`.

Два снимка первого запуска Louvain показывают 392 сообщества, модульность около 0,86106 и максимум

313. Они перенесены в `_archive/louvain/` и не должны использоваться как подтверждение финальных

значений.

## Полный перечень файлов

### `01_environment/`

- `01_desktop.jpg`

- `02_database.jpg`

- `03_gds_plugin.jpg`

- `04_environment_check_1.jpg`

- `04_environment_check_2.jpg`

### `02_dataset/`

- `01_dataset_info.jpg`

- `02_dataset_preparation.jpg`

### `03_import/`

- `03_graph_import_validation.jpg`

### `04_projection/`

- `04_gds_projection.jpg`

### `05_shortest_paths/`

- `05_pairs_check.jpg`

- `06_shortest_path_statistics.jpg`

- `07_path_distribution.png`

### `06_centrality/`

- `01_degree_top10.jpg`

- `02_betweenness_top10.jpg`

- `03_centrality_comparison.jpg`

### `07_wcc/`

- `01_wcc_summary.jpg`

- `02_wcc_top_components.jpg`

### `09_visualization/`

- `01_center_graph.png`
