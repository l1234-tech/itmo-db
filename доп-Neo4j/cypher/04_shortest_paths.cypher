// Кратчайший путь для каждой из 1000 пар из pairs.csv.
// Недостижимые пары сохраняются со значением pathLength = null.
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
    CASE
        WHEN distance IS NULL THEN 'UNREACHABLE'
        ELSE 'REACHABLE'
    END AS status
ORDER BY source, target;

// Итоговая статистика по 1000 парам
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
    count(*) AS totalPairs,
    count(distance) AS reachablePairs,
    count(*) - count(distance) AS unreachablePairs,
    round(avg(distance), 3) AS averagePathLength,
    max(distance) AS maxPathLength;

// Распределение длин найденных кратчайших путей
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
WITH toInteger(distance) AS pathLength
WHERE pathLength IS NOT NULL
RETURN pathLength, count(*) AS frequency
ORDER BY pathLength;
