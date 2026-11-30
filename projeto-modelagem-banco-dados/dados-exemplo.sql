-- Dados demonstrativos fictícios. Execute uma única vez após esquema.sql,
-- em uma base vazia.

INSERT INTO pessoa (pessoa_id, nome, email, telefone) VALUES
    (1, 'Ana Exemplo', 'ana@example.org', '+55 11 90000-0001'),
    (2, 'Bruno Exemplo', 'bruno@example.org', '+55 11 90000-0002'),
    (3, 'Carla Exemplo', 'carla@example.org', '+55 11 90000-0003'),
    (4, 'Diego Exemplo', 'diego@example.org', NULL),
    (5, 'Elisa Exemplo', 'elisa@example.org', NULL);

INSERT INTO voluntario (pessoa_id, inicio_voluntariado) VALUES
    (1, '2025-01-15'),
    (2, '2025-02-01');

INSERT INTO participante (pessoa_id, cadastrado_em, observacoes) VALUES
    (3, '2025-03-10', 'Participante das oficinas comunitárias.'),
    (4, '2025-03-12', NULL);

INSERT INTO projeto (projeto_id, nome, descricao, status, inicio_em) VALUES
    (1, 'Oficinas comunitárias', 'Atividades de integração e aprendizagem.', 'ativo', '2025-01-01');

INSERT INTO voluntario_projeto
    (voluntario_id, projeto_id, inicio_em, funcao) VALUES
    (1, 1, '2025-01-15', 'Apoio às atividades'),
    (2, 1, '2025-02-01', 'Organização');

INSERT INTO responsabilidade_projeto
    (projeto_id, pessoa_id, tipo_responsabilidade, inicio_em) VALUES
    (1, 5, 'financeiro', '2025-01-01'),
    (1, 4, 'juridico', '2025-01-01');

INSERT INTO atividade
    (atividade_id, projeto_id, nome, inicio_em, fim_em, local) VALUES
    (1, 1, 'Oficina de leitura', '2025-04-05 14:00:00-03', '2025-04-05 16:00:00-03', 'Centro comunitário');

INSERT INTO atividade_voluntario (atividade_id, voluntario_id) VALUES
    (1, 1),
    (1, 2);

INSERT INTO participacao (atividade_id, participante_id, status) VALUES
    (1, 3, 'presente'),
    (1, 4, 'inscrito');

INSERT INTO campanha
    (campanha_id, projeto_id, nome, descricao, inicio_em, fim_em, meta_valor, status) VALUES
    (1, 1, 'Materiais para as oficinas', 'Arrecadação de materiais e recursos.', '2025-03-01', '2025-05-01', 2500.00, 'ativa');

INSERT INTO doacao
    (doacao_id, campanha_id, doador_pessoa_id, valor, recebida_em, forma) VALUES
    (1, 1, 5, 150.00, '2025-03-15', 'pix');

INSERT INTO doacao
    (doacao_id, campanha_id, valor, recebida_em, forma, anonima) VALUES
    (2, 1, 50.00, '2025-03-20', 'dinheiro', TRUE);

-- Avança as sequências após os IDs explícitos usados nesta demonstração.
SELECT setval(pg_get_serial_sequence('pessoa', 'pessoa_id'), (SELECT MAX(pessoa_id) FROM pessoa));
SELECT setval(pg_get_serial_sequence('projeto', 'projeto_id'), (SELECT MAX(projeto_id) FROM projeto));
SELECT setval(pg_get_serial_sequence('atividade', 'atividade_id'), (SELECT MAX(atividade_id) FROM atividade));
SELECT setval(pg_get_serial_sequence('campanha', 'campanha_id'), (SELECT MAX(campanha_id) FROM campanha));
SELECT setval(pg_get_serial_sequence('doacao', 'doacao_id'), (SELECT MAX(doacao_id) FROM doacao));
