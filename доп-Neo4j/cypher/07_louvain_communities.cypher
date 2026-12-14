// Запись результата Louvain в свойство каждой вершины.
// Зафиксированный запуск используется далее для статистики и топ-10.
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

// Топ-10 крупнейших сообществ из записанного разбиения
MATCH (a:Author)
WHERE a.louvainCommunity IS NOT NULL
WITH a.louvainCommunity AS communityId, count(*) AS communitySize
RETURN communityId, communitySize
ORDER BY communitySize DESC
LIMIT 10;
