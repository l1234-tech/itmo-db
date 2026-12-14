// Сводная статистика компонент связности
CALL gds.wcc.stream('caGrQc')
YIELD componentId
WITH componentId, count(*) AS componentSize
WITH collect(componentSize) AS sizes
UNWIND sizes AS componentSize
WITH
    count(*) AS componentCount,
    max(componentSize) AS largestComponentSize,
    sum(componentSize) AS totalNodes
RETURN
    componentCount,
    totalNodes,
    largestComponentSize,
    totalNodes - largestComponentSize AS nodesOutsideLargest,
    round(
        100.0 * (totalNodes - largestComponentSize) / totalNodes,
        2
    ) AS outsideLargestPct;

// Десять крупнейших компонент
CALL gds.wcc.stream('caGrQc')
YIELD componentId
WITH componentId, count(*) AS componentSize
RETURN componentId, componentSize
ORDER BY componentSize DESC
LIMIT 10;
