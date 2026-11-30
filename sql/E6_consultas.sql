-- Consultas SQL do Sistema de Controle de Hemocentro (E6)
-- 5 perguntas do enunciado + 5 perguntas propostas pelo grupo

USE hemocentro;

-- Pergunta 1: Qual o estoque atual por tipo sanguineo e por hemocomponente?
SELECT
    b.tipo_sanguineo_confirmado AS tipo_sanguineo,
    h.tipo_componente,
    COUNT(*) AS quantidade_unidades,
    SUM(h.volume_ml) AS volume_total_ml
FROM hemocomponente h
INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa
WHERE h.status = 'DISPONIVEL'
  AND h.data_validade >= CURDATE()
GROUP BY b.tipo_sanguineo_confirmado, h.tipo_componente
ORDER BY b.tipo_sanguineo_confirmado, h.tipo_componente;

-- Pergunta 2: Quais bolsas vencem nos proximos sete dias?
SELECT
    b.codigo_etiqueta,
    b.tipo_sanguineo_confirmado AS tipo_sanguineo,
    h.id_hemocomponente,
    h.tipo_componente,
    h.data_validade,
    DATEDIFF(h.data_validade, CURDATE()) AS dias_para_vencer,
    h.status
FROM hemocomponente h
INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa
WHERE h.status = 'DISPONIVEL'
  AND h.data_validade BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
ORDER BY h.data_validade ASC, b.codigo_etiqueta;

-- Pergunta 3: Quais doadores estao aptos a doar hoje, respeitando o intervalo minimo?
SELECT
    d.id_doador,
    d.nome,
    d.sexo,
    TIMESTAMPDIFF(YEAR, d.data_nascimento, CURDATE()) AS idade,
    r.intervalo_min_dias,
    DATE(MAX(dc.data_doacao)) AS ultima_doacao,
    CASE
        WHEN MAX(dc.data_doacao) IS NULL THEN 'Nunca doou'
        ELSE CONCAT(DATEDIFF(CURDATE(), DATE(MAX(dc.data_doacao))), ' dias')
    END AS tempo_desde_ultima
FROM doador d
INNER JOIN regra_intervalo_doacao r ON r.sexo = d.sexo
LEFT JOIN triagem t ON t.id_doador = d.id_doador
LEFT JOIN doacao dc ON dc.id_triagem = t.id_triagem
GROUP BY d.id_doador, d.nome, d.sexo, d.data_nascimento, r.intervalo_min_dias
HAVING MAX(dc.data_doacao) IS NULL
    OR DATEDIFF(CURDATE(), DATE(MAX(dc.data_doacao))) >= r.intervalo_min_dias
ORDER BY d.nome;

-- Pergunta 4: Qual a taxa de reprovacao na triagem, por motivo?
SELECT
    t.motivo_reprovacao,
    COUNT(*) AS qtd_reprovacoes,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM triagem), 2) AS taxa_sobre_total_pct,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM triagem WHERE apto = 0), 2) AS taxa_entre_reprovados_pct
FROM triagem t
WHERE t.apto = 0
GROUP BY t.motivo_reprovacao
ORDER BY qtd_reprovacoes DESC;

-- Pergunta 5: Quais hospitais mais requisitaram no trimestre?
SELECT
    hp.id_hospital,
    hp.nome AS hospital,
    hp.cidade,
    COUNT(rq.id_requisicao) AS total_requisicoes
FROM hospital hp
INNER JOIN requisicao rq ON rq.id_hospital = hp.id_hospital
WHERE rq.data_requisicao >= DATE_SUB(NOW(), INTERVAL 90 DAY)
GROUP BY hp.id_hospital, hp.nome, hp.cidade
ORDER BY total_requisicoes DESC, hp.nome;

-- Pergunta 6 (Grupo): Quais bolsas tiveram divergencia entre o tipo sanguineo cadastrado no doador e o confirmado na bolsa?
SELECT
    b.id_bolsa,
    b.codigo_etiqueta,
    d.nome AS doador,
    d.tipo_sanguineo_cadastro,
    b.tipo_sanguineo_confirmado,
    b.data_coleta
FROM bolsa b
INNER JOIN doacao dc ON dc.id_doacao = b.id_doacao
INNER JOIN triagem t ON t.id_triagem = dc.id_triagem
INNER JOIN doador d ON d.id_doador = t.id_doador
WHERE b.divergencia_tipagem = 1;

-- Pergunta 7 (Grupo): Quais bolsas apresentaram sorologia reagente e foram descartadas?
SELECT
    b.codigo_etiqueta,
    es.nome_exame,
    re.resultado,
    re.lote_reagente,
    ds.data_descarte,
    ds.motivo_descarte,
    ds.observacao
FROM resultado_exame re
INNER JOIN bolsa b ON b.id_bolsa = re.id_bolsa
INNER JOIN exame_sorologico es ON es.id_exame = re.id_exame
LEFT JOIN descarte ds ON ds.id_bolsa = b.id_bolsa
WHERE re.resultado = 'REAGENTE'
ORDER BY re.data_exame DESC;

-- Pergunta 8 (Grupo): Quais concentrados de hemacias disponiveis em estoque sao compativeis com um receptor A+?
SELECT
    h.id_hemocomponente,
    b.codigo_etiqueta,
    b.tipo_sanguineo_confirmado AS tipo_doador,
    ch.hematocrito_pct,
    ch.solucao_conservante,
    h.data_validade
FROM hemocomponente h
INNER JOIN concentrado_hemacias ch ON ch.id_hemocomponente = h.id_hemocomponente
INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa
INNER JOIN compatibilidade_sanguinea cs ON cs.tipo_doador = b.tipo_sanguineo_confirmado
WHERE cs.tipo_receptor = 'A+'
  AND h.status = 'DISPONIVEL'
  AND h.data_validade >= CURDATE()
ORDER BY h.data_validade ASC;

-- Pergunta 9 (Grupo): Quais hospitais cadastrados ainda nao realizaram nenhuma requisicao?
SELECT
    hp.id_hospital,
    hp.nome,
    hp.cnpj,
    hp.cidade,
    hp.conveniado
FROM hospital hp
LEFT JOIN requisicao rq ON rq.id_hospital = hp.id_hospital
WHERE rq.id_requisicao IS NULL
ORDER BY hp.nome;

-- Pergunta 10 (Grupo): Quais requisicoes estao em aberto ou atendidas parcialmente e quais itens solicitam?
SELECT
    rq.id_requisicao,
    hp.nome AS hospital,
    rq.data_requisicao,
    rq.prioridade,
    rq.status,
    ir.numero_item,
    ir.tipo_componente,
    ir.tipo_sanguineo,
    ir.quantidade_solicitada
FROM requisicao rq
INNER JOIN hospital hp ON hp.id_hospital = rq.id_hospital
INNER JOIN item_requisicao ir ON ir.id_requisicao = rq.id_requisicao
WHERE rq.status IN ('ABERTA', 'ATENDIDA_PARCIAL')
ORDER BY rq.data_requisicao DESC, rq.id_requisicao, ir.numero_item;
