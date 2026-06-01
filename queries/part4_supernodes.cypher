// Знайдемо вузли з найбільшою кількістю зв'язків (супервузли)
MATCH (n)
RETURN labels(n)[0] AS label, 
       coalesce(n.title, toString(n.userId), n.name) AS nodeIdentifier, 
       count{ (n)-[]-() } AS degree
ORDER BY degree DESC
LIMIT 20;
