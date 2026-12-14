// Автор 13801 имеет наибольшую Betweenness Centrality.
// Запрос возвращает его эго-подграф первого порядка для визуализации.
MATCH (center:Author {id: 13801})
      -[r:COAUTHORED_WITH]-
      (neighbor:Author)
RETURN center, r, neighbor;
