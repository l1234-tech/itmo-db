import csv
import gzip
import random
from pathlib import Path


# Корневая папка проекта
BASE_DIR = Path(__file__).resolve().parents[1]

RAW_FILE = BASE_DIR / "data" / "raw" / "ca-GrQc.txt.gz"
OUTPUT_DIR = BASE_DIR / "data" / "processed"

RANDOM_SEED = 42
NUMBER_OF_PAIRS = 1000


def write_csv(path, header, rows):
    """Записывает строки в CSV-файл."""
    with path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(header)
        writer.writerows(rows)


def main():
    if not RAW_FILE.exists():
        raise FileNotFoundError(
            f"Не найден исходный файл: {RAW_FILE}"
        )

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    nodes = set()
    edges = set()

    raw_edge_count = 0
    duplicate_count = 0
    self_loop_count = 0

    # Читаем исходный gzip-архив
    with gzip.open(RAW_FILE, "rt", encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):

            line = line.strip()

            # Пропускаем комментарии и пустые строки
            if not line or line.startswith("#"):
                continue

            parts = line.split()

            if len(parts) != 2:
                raise ValueError(
                    f"Некорректная строка {line_number}: {line}"
                )

            source, target = map(int, parts)
            raw_edge_count += 1

            # Сохраняем обе вершины, включая вершины с петлями
            nodes.update((source, target))

            # Убираем петли из графа
            if source == target:
                self_loop_count += 1
                continue

            # Канонизируем неориентированное ребро
            edge = tuple(sorted((source, target)))

            # Не допускаем дублирования обратных рёбер
            if edge in edges:
                duplicate_count += 1
                continue

            edges.add(edge)

    if len(nodes) < 2:
        raise ValueError("В исходном файле недостаточно вершин.")

    # Сортируем ID для воспроизводимой записи
    node_ids = sorted(nodes)
    sorted_edges = sorted(edges)

    # Выбираем 1000 уникальных случайных пар
    rng = random.Random(RANDOM_SEED)

    pairs = []
    selected_pairs = set()

    while len(pairs) < NUMBER_OF_PAIRS:
        source, target = rng.sample(node_ids, 2)

        pair = tuple(sorted((source, target)))

        if pair not in selected_pairs:
            selected_pairs.add(pair)
            pairs.append(pair)

    # Сохраняем три CSV-файла
    write_csv(
        OUTPUT_DIR / "nodes.csv",
        ["id"],
        [(node_id,) for node_id in node_ids]
    )

    write_csv(
        OUTPUT_DIR / "edges.csv",
        ["source", "target"],
        sorted_edges
    )

    write_csv(
        OUTPUT_DIR / "pairs.csv",
        ["source", "target"],
        pairs
    )

    # Выводим статистику
    print("\n=== DATASET PREPARATION ===")
    print(f"Исходных строк с рёбрами: {raw_edge_count}")
    print(f"Количество вершин: {len(nodes)}")
    print(f"Количество уникальных рёбер: {len(edges)}")
    print(f"Пропущено дубликатов: {duplicate_count}")
    print(f"Пропущено петель: {self_loop_count}")
    print(f"Количество случайных пар: {len(pairs)}")
    print(f"Random seed: {RANDOM_SEED}")

    print("\nСозданные файлы:")
    for filename in ["nodes.csv", "edges.csv", "pairs.csv"]:
        path = OUTPUT_DIR / filename
        print(f"{filename}: {path.stat().st_size} bytes")

    print("\nПодготовка завершена.")


if __name__ == "__main__":
    main()