# Estrutura do banco de dados

Gerado automaticamente a partir do banco real (esquema 25, versão 0.36.0) com `dart run tool/gerar_doc_banco.dart`. Banco: SQLite, um único arquivo `aquaplin.sqlite` na pasta de dados do programa.

## Regras comuns

- Toda tabela de cadastro usa as **colunas padrão**: `id` (UUID v7, gerado no PC ou no celular, nunca repetido), `versao`, `criado_em`/`criado_por`, `atualizado_em`/`atualizado_por`, `excluido_em` (exclusão lógica: nada some do banco) e `seq_servidor`.
- Chaves estrangeiras ativas (`PRAGMA foreign_keys = ON`): não existe serviço sem cliente, aplicação sem produto etc.
- Toda alteração relevante grava a tabela `auditoria` (quem, quando, campo, valor anterior e novo).
- Estoque é controlado por **movimentações** (entradas e saídas com lotes), nunca por alteração direta da quantidade.

## Tabelas (68)

### `anexos`

Foto ou documento. O arquivo fica na pasta de anexos, com o nome pelo SHA-256 do conteúdo (o mesmo arquivo não é guardado duas vezes).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `entidade` | TEXT | sim |  |
| `entidade_id` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `nome_original` | TEXT | sim |  |
| `hash` | TEXT | sim |  |
| `extensao` | TEXT | sim |  |
| `tamanho` | INTEGER | sim |  |
| `legenda` | TEXT | não |  |

### `aplicacoes_produto`

Produto aplicado no serviço. Gera uma saída no estoque do cliente (a movimentação tem o mesmo ID da aplicação: nunca desconta duas vezes).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `servico_id` | TEXT | sim | `servicos` |
| `cliente_id` | TEXT | sim | `clientes` |
| `produto_id` | TEXT | sim | `produtos` |
| `quantidade` | REAL | sim |  |
| `data` | INTEGER | sim |  |
| `tecnico_id` | TEXT | não |  |
| `movimentacao_id` | TEXT | sim | `movimentacoes_estoque` |

### `auditoria`

Histórico de alterações — somente inclusão.

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `seq` | INTEGER | sim |  |
| `tabela` | TEXT | sim |  |
| `registro_id` | TEXT | sim |  |
| `operacao` | TEXT | sim |  |
| `campo` | TEXT | não |  |
| `valor_anterior` | TEXT | não |  |
| `valor_novo` | TEXT | não |  |
| `usuario_id` | TEXT | não |  |
| `dispositivo_id` | TEXT | não |  |
| `registrado_em` | INTEGER | sim |  |

### `avisos_reposicao`

Aviso do técnico ao escritório: produto acabando na casa do cliente (T2).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `produto_id` | TEXT | sim | `produtos` |
| `saldo` | REAL | sim |  |
| `observacoes` | TEXT | não |  |
| `resolvido_em` | INTEGER | não |  |
| `resolvido_por` | TEXT | não |  |

### `baixas`

Pagamento ou recebimento (total ou parcial) de uma parcela.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `parcela_id` | TEXT | sim | `lancamento_parcelas` |
| `data` | INTEGER | sim |  |
| `valor` | INTEGER | sim |  |
| `conta_id` | TEXT | não | `contas_financeiras` |
| `forma_pagamento_id` | TEXT | não | `formas_pagamento` |
| `observacoes` | TEXT | não |  |
| `pagamento_fatura_id` | TEXT | não | `pagamentos_fatura` |
| `estornada_em` | INTEGER | não |  |
| `estornada_por` | TEXT | não |  |
| `motivo_estorno` | TEXT | não |  |

### `cartoes_credito`

Cartão de crédito da empresa (F2). Só os 4 últimos dígitos, nunca o número completo.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `instituicao` | TEXT | não |  |
| `final_digitos` | TEXT | não |  |
| `limite` | INTEGER | não |  |
| `dia_fechamento` | INTEGER | sim |  |
| `dia_vencimento` | INTEGER | sim |  |
| `conta_pagamento_id` | TEXT | não | `contas_financeiras` |
| `ativo` | INTEGER | sim |  |

### `categorias_equipamento`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `grupo` | TEXT | sim |  |
| `nome` | TEXT | sim |  |
| `padrao` | INTEGER | sim |  |

### `categorias_financeiras`

Categoria ou subcategoria (com [paiId]) de receita ou despesa.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `pai_id` | TEXT | não | `categorias_financeiras` |
| `classificacao_padrao` | TEXT | não |  |
| `padrao` | INTEGER | sim |  |
| `ativa` | INTEGER | sim |  |

### `categorias_produto`

Categoria de produto (ex.: Cloro, Algicida), vinda da planilha oficial.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `chave` | TEXT | sim |  |

### `cliente_temporadas`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `temporada_id` | TEXT | sim | `temporadas` |
| `ativado_em` | INTEGER | sim |  |
| `encerrado_em` | INTEGER | não |  |
| `encerrado_por` | TEXT | não |  |

### `clientes`

Cliente da AquaPlin. Nunca é apagado: arquivar marca `arquivado_em`; a exclusão (só para cadastro feito por engano) marca `excluido_em`.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `codigo` | INTEGER | sim |  |
| `nome` | TEXT | sim |  |
| `documento` | TEXT | não |  |
| `tipo` | TEXT | sim |  |
| `telefone1` | TEXT | não |  |
| `telefone2` | TEXT | não |  |
| `whatsapp` | TEXT | não |  |
| `email` | TEXT | não |  |
| `observacoes` | TEXT | não |  |
| `dias_atendimento` | TEXT | não |  |
| `frequencia_visita` | TEXT | não |  |
| `referencia_visita` | INTEGER | não |  |
| `frequencia_inverno` | TEXT | não |  |
| `dia_vencimento` | INTEGER | não |  |
| `motivo_arquivamento` | TEXT | não |  |
| `indice_busca` | TEXT | sim |  |

### `compra_empresa_itens`

Item da compra (na unidade do produto).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `compra_id` | TEXT | sim | `compras_empresa` |
| `produto_id` | TEXT | sim | `produtos` |
| `quantidade` | REAL | sim |  |
| `valor_unitario` | INTEGER | sim |  |
| `validade` | INTEGER | não |  |
| `descricao_nota` | TEXT | não |  |

### `compra_itens`

Item de uma compra. Cada item gera um lote de estoque.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `compra_id` | TEXT | sim | `compras` |
| `produto_id` | TEXT | sim | `produtos` |
| `quantidade` | REAL | sim |  |
| `unidade` | TEXT | sim |  |
| `valor_unitario` | REAL | não |  |
| `validade` | INTEGER | não |  |
| `saldo_anterior` | REAL | sim |  |
| `saldo_apos` | REAL | sim |  |

### `compras`

Compra de produtos para um cliente (cabeçalho).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `data` | INTEGER | sim |  |
| `fornecedor` | TEXT | não |  |
| `valor_total` | REAL | não |  |
| `observacoes` | TEXT | não |  |
| `lancamento_id` | TEXT | não |  |
| `pago_por` | TEXT | não |  |

### `compras_empresa`

Compra da AquaPlin num fornecedor (pode vir do XML da NF-e). Gera a despesa no Financeiro e a entrada no estoque da empresa.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `fornecedor_id` | TEXT | não | `fornecedores` |
| `data` | INTEGER | sim |  |
| `numero_nota` | TEXT | não |  |
| `chave_nfe` | TEXT | não |  |
| `valor_total` | INTEGER | sim |  |
| `lancamento_id` | TEXT | não | `lancamentos` |
| `observacoes` | TEXT | não |  |

### `comprovantes_financeiros`

Comprovante (nota fiscal, cupom, recibo, comprovante PIX…) de um lançamento. O arquivo fica na pasta de anexos, pelo SHA-256.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `lancamento_id` | TEXT | sim | `lancamentos` |
| `tipo` | TEXT | sim |  |
| `nome_original` | TEXT | sim |  |
| `hash` | TEXT | sim |  |
| `extensao` | TEXT | sim |  |
| `tamanho` | INTEGER | sim |  |
| `legenda` | TEXT | não |  |

### `conciliacoes`

Ligação entre uma movimentação do extrato e o que ela paga ou recebe no sistema. Desfazer guarda quem e por quê (nada é apagado).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `transacao_id` | TEXT | sim | `extrato_transacoes` |
| `baixa_id` | TEXT | não | `baixas` |
| `pagamento_fatura_id` | TEXT | não | `pagamentos_fatura` |
| `baixa_criada` | INTEGER | sim |  |
| `diferenca` | INTEGER | sim |  |
| `desfeita_em` | INTEGER | não |  |
| `desfeita_por` | TEXT | não |  |
| `motivo_desfazer` | TEXT | não |  |

### `configuracoes`

Configurações gerais (chave/valor).

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `chave` | TEXT | sim |  |
| `valor` | TEXT | sim |  |
| `atualizado_em` | INTEGER | sim |  |

### `contas_financeiras`

Caixa (dinheiro), conta bancária ou carteira digital.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `banco` | TEXT | não |  |
| `agencia` | TEXT | não |  |
| `numero` | TEXT | não |  |
| `saldo_inicial` | INTEGER | sim |  |
| `saldo_inicial_em` | INTEGER | não |  |
| `ativa` | INTEGER | sim |  |

### `creditos_clientes`

Sobra de um pagamento maior que a fatura, guardada como crédito. O dinheiro já entrou como receita; o crédito vira abatimento na próxima fatura gerada.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `transacao_id` | TEXT | sim | `extrato_transacoes` |
| `lancamento_id` | TEXT | sim | `lancamentos` |
| `valor` | INTEGER | sim |  |
| `ajuste_id` | TEXT | não | `fatura_ajustes` |

### `dispositivos`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `usuario_id` | TEXT | não | `usuarios` |
| `ultima_sincronizacao` | INTEGER | não |  |
| `revogado_em` | INTEGER | não |  |
| `chave` | TEXT | não |  |
| `chave_pareamento` | TEXT | não |  |
| `pareamento_expira_em` | INTEGER | não |  |

### `enderecos`

Endereços do cliente. O principal é o da ficha; outros (ex.: casa de praia) poderão ser ligados às piscinas.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `cep` | TEXT | não |  |
| `logradouro` | TEXT | não |  |
| `numero` | TEXT | não |  |
| `complemento` | TEXT | não |  |
| `bairro` | TEXT | não |  |
| `cidade` | TEXT | não |  |
| `uf` | TEXT | não |  |
| `referencia` | TEXT | não |  |
| `principal` | INTEGER | sim |  |

### `equipamentos`

Equipamento instalado em um cliente (opcionalmente ligado a uma piscina). Nunca é apagado: retirar ou substituir muda a situação e o histórico continua ligado a ele.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `piscina_id` | TEXT | não | `piscinas` |
| `categoria_id` | TEXT | sim | `categorias_equipamento` |
| `identificacao` | TEXT | sim |  |
| `nome` | TEXT | não |  |
| `marca` | TEXT | não |  |
| `modelo` | TEXT | não |  |
| `numero_serie` | TEXT | não |  |
| `potencia_valor` | REAL | não |  |
| `potencia_unidade` | TEXT | não |  |
| `tensao` | TEXT | não |  |
| `data_instalacao` | INTEGER | não |  |
| `estado_conservacao` | TEXT | não |  |
| `situacao` | TEXT | sim |  |
| `retirado_em` | INTEGER | não |  |
| `motivo_retirada` | TEXT | não |  |
| `substituido_por_id` | TEXT | não |  |
| `observacoes` | TEXT | não |  |

### `extrato_transacoes`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `extrato_id` | TEXT | sim | `extratos_importados` |
| `conta_id` | TEXT | sim | `contas_financeiras` |
| `data` | INTEGER | sim |  |
| `descricao` | TEXT | sim |  |
| `identificacao` | TEXT | não |  |
| `tipo` | TEXT | sim |  |
| `valor` | INTEGER | sim |  |
| `saldo` | INTEGER | não |  |
| `chave` | TEXT | sim |  |
| `situacao` | TEXT | sim |  |
| `observacoes` | TEXT | não |  |
| `duplicidade_de` | TEXT | não |  |

### `extratos_importados`

Cada arquivo de extrato importado (OFX ou CSV). O resumo do arquivo (hash) impede importar o mesmo arquivo duas vezes.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `conta_id` | TEXT | sim | `contas_financeiras` |
| `nome_arquivo` | TEXT | sim |  |
| `formato` | TEXT | sim |  |
| `hash_arquivo` | TEXT | sim |  |
| `inicio` | INTEGER | não |  |
| `fim` | INTEGER | não |  |
| `saldo_final` | INTEGER | não |  |
| `saldo_final_em` | INTEGER | não |  |
| `quantidade` | INTEGER | sim |  |
| `repetidas` | INTEGER | sim |  |

### `faixas_agua`

Faixa de cada parâmetro da água (pH, cloro livre…). Dentro de `minIdeal..maxIdeal` é verde; dentro de `minAceitavel..maxAceitavel` é amarelo; fora disso é vermelho. O administrador pode mudar.

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `parametro` | TEXT | sim |  |
| `min_ideal` | REAL | sim |  |
| `max_ideal` | REAL | sim |  |
| `min_aceitavel` | REAL | sim |  |
| `max_aceitavel` | REAL | sim |  |
| `atualizado_em` | INTEGER | sim |  |
| `atualizado_por` | TEXT | não |  |

### `fatura_ajustes`

Ajuste pontual do valor da fatura (desconto, acréscimo...). Desfeito, fica guardado com `excluido_em` e o motivo.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `fatura_id` | TEXT | sim | `faturas` |
| `tipo` | TEXT | sim |  |
| `valor` | INTEGER | sim |  |
| `justificativa` | TEXT | sim |  |
| `valor_anterior` | INTEGER | sim |  |
| `valor_novo` | INTEGER | sim |  |
| `motivo_desfazer` | TEXT | não |  |

### `faturas`

Fatura de um cliente (mensal ou avulsa): quanto ele deve pagar. O rascunho não conta em nenhum total; emitida, vira um lançamento a receber. O dinheiro recebido fica em `baixas`, nunca aqui.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `numero` | INTEGER | não |  |
| `cliente_id` | TEXT | não | `clientes` |
| `pessoa_nome` | TEXT | não |  |
| `pessoa_documento` | TEXT | não |  |
| `pessoa_whatsapp` | TEXT | não |  |
| `competencia` | INTEGER | sim |  |
| `chave` | TEXT | não |  |
| `descricao` | TEXT | sim |  |
| `valor_original` | INTEGER | sim |  |
| `valor_final` | INTEGER | sim |  |
| `vencimento` | INTEGER | sim |  |
| `emitida_em` | INTEGER | não |  |
| `situacao` | TEXT | sim |  |
| `lancamento_id` | TEXT | não | `lancamentos` |
| `mensalidade_id` | TEXT | não | `mensalidades` |
| `inverno` | INTEGER | sim |  |
| `tipo` | TEXT | sim |  |
| `observacoes` | TEXT | não |  |
| `cancelada_em` | INTEGER | não |  |
| `motivo_cancelamento` | TEXT | não |  |

### `faturas_cartao`

Fatura mensal de um cartão. Criada quando a primeira parcela cai nela.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cartao_id` | TEXT | sim | `cartoes_credito` |
| `referencia` | INTEGER | sim |  |
| `fechamento` | INTEGER | sim |  |
| `vencimento` | INTEGER | sim |  |

### `fila_sincronizacao`

Fila de envio do celular: cada ação do técnico vira uma operação com ID único, gravada junto com a própria ação. Só sai da fila quando o PC confirma.

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `op_id` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `usuario_id` | TEXT | sim |  |
| `dados` | TEXT | sim |  |
| `criada_em` | INTEGER | sim |  |
| `situacao` | TEXT | sim |  |
| `confirmada_em` | INTEGER | não |  |
| `erro` | TEXT | não |  |

### `formas_pagamento`

Forma de pagamento ou recebimento.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `padrao` | INTEGER | sim |  |
| `ativa` | INTEGER | sim |  |

### `fornecedores`

Fornecedor (loja, distribuidora, prestador de serviço…).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `codigo` | INTEGER | sim |  |
| `nome` | TEXT | sim |  |
| `documento` | TEXT | não |  |
| `telefone` | TEXT | não |  |
| `email` | TEXT | não |  |
| `contato` | TEXT | não |  |
| `observacoes` | TEXT | não |  |
| `indice_busca` | TEXT | sim |  |

### `importacoes_produtos`

Registro de cada importação da planilha (somente inclusão).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `arquivo` | TEXT | sim |  |
| `hash_arquivo` | TEXT | sim |  |
| `aba` | TEXT | sim |  |
| `linhas_lidas` | INTEGER | sim |  |
| `criados` | INTEGER | sim |  |
| `atualizados` | INTEGER | sim |  |
| `iguais` | INTEGER | sim |  |
| `rejeitadas` | INTEGER | sim |  |
| `relatorio` | TEXT | sim |  |

### `itens_estoque`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `produto_id` | TEXT | sim | `produtos` |
| `estoque_minimo` | REAL | não |  |
| `observacoes` | TEXT | não |  |

### `lancamento_parcelas`

Parcela de um lançamento (à vista = 1 parcela).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `lancamento_id` | TEXT | sim | `lancamentos` |
| `numero` | INTEGER | sim |  |
| `total_parcelas` | INTEGER | sim |  |
| `valor` | INTEGER | sim |  |
| `competencia` | INTEGER | sim |  |
| `vencimento` | INTEGER | sim |  |
| `valor_pago` | INTEGER | sim |  |
| `situacao` | TEXT | sim |  |
| `quitada_em` | INTEGER | não |  |
| `fatura_id` | TEXT | não | `faturas_cartao` |

### `lancamento_rateios`

Despesa (ou receita) dividida entre várias Ordens de Serviço (F3): a parte de cada OS. A soma das partes é o valor total do lançamento.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `lancamento_id` | TEXT | sim | `lancamentos` |
| `servico_id` | TEXT | sim | `servicos` |
| `valor` | INTEGER | sim |  |

### `lancamentos`

Receita ou despesa. É a peça central do Financeiro: guarda a origem, a classificação e as ligações (cliente, fornecedor, OS).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `numero` | INTEGER | não |  |
| `tipo` | TEXT | sim |  |
| `descricao` | TEXT | sim |  |
| `categoria_id` | TEXT | sim | `categorias_financeiras` |
| `subcategoria_id` | TEXT | não | `categorias_financeiras` |
| `classificacao` | TEXT | não |  |
| `origem` | TEXT | sim |  |
| `origem_id` | TEXT | não |  |
| `chave_origem` | TEXT | não |  |
| `responsavel_id` | TEXT | não | `usuarios` |
| `data_operacao` | INTEGER | sim |  |
| `competencia` | INTEGER | sim |  |
| `valor_total` | INTEGER | sim |  |
| `forma_pagamento_id` | TEXT | não | `formas_pagamento` |
| `conta_id` | TEXT | não | `contas_financeiras` |
| `cliente_id` | TEXT | não | `clientes` |
| `fornecedor_id` | TEXT | não | `fornecedores` |
| `servico_id` | TEXT | não | `servicos` |
| `cartao_id` | TEXT | não | `cartoes_credito` |
| `finalidade` | TEXT | não |  |
| `observacoes` | TEXT | não |  |
| `recorrencia_id` | TEXT | não |  |
| `aprovacao` | TEXT | sim |  |
| `aprovado_por` | TEXT | não |  |
| `aprovado_em` | INTEGER | não |  |
| `cancelado_em` | INTEGER | não |  |
| `cancelado_por` | TEXT | não |  |
| `motivo_cancelamento` | TEXT | não |  |

### `lotes_estoque`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `produto_id` | TEXT | sim | `produtos` |
| `origem` | TEXT | sim |  |
| `compra_item_id` | TEXT | não | `compra_itens` |
| `movimentacao_id` | TEXT | sim |  |
| `quantidade_inicial` | REAL | sim |  |
| `data_entrada` | INTEGER | sim |  |
| `validade` | INTEGER | não |  |

### `manutencoes`

Manutenção de um equipamento. Continua ligada a ele mesmo depois de retirado ou substituído.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `equipamento_id` | TEXT | sim | `equipamentos` |
| `servico_id` | TEXT | não | `servicos` |
| `data` | INTEGER | sim |  |
| `tipo` | TEXT | sim |  |
| `descricao` | TEXT | sim |  |
| `observacoes` | TEXT | não |  |

### `medicoes_agua`

Uma medição da água feita na piscina do cliente.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `piscina_id` | TEXT | não | `piscinas` |
| `servico_id` | TEXT | não | `servicos` |
| `data` | INTEGER | sim |  |
| `tecnico_id` | TEXT | não |  |
| `ph` | REAL | não |  |
| `alcalinidade` | REAL | não |  |
| `cloro_livre` | REAL | não |  |
| `cloro_total` | REAL | não |  |
| `aspecto` | TEXT | não |  |
| `observacoes` | TEXT | não |  |

### `mensalidades`

Histórico de mensalidades do cliente. Cada reajuste é uma nova linha; a mensalidade atual é a de `vigente_desde` mais recente até hoje. Só administrador e gestor veem: esta tabela não vai para o celular.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `valor` | REAL | sim |  |
| `vigente_desde` | INTEGER | sim |  |
| `motivo` | TEXT | não |  |
| `inverno` | INTEGER | sim |  |

### `modulos`

Módulos instalados e a versão de esquema de cada um.

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `codigo` | TEXT | sim |  |
| `nome` | TEXT | sim |  |
| `habilitado` | INTEGER | sim |  |
| `versao_esquema` | INTEGER | sim |  |
| `instalado_em` | INTEGER | não |  |

### `movimentacao_lotes`

Quanto de cada lote uma saída consumiu (alocação FIFO).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `movimentacao_id` | TEXT | sim | `movimentacoes_estoque` |
| `lote_id` | TEXT | sim | `lotes_estoque` |
| `quantidade` | REAL | sim |  |

### `movimentacoes_empresa`

Movimentação do estoque da empresa (depósito da AquaPlin). O saldo é a soma das movimentações; nada é apagado.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `produto_id` | TEXT | sim | `produtos` |
| `motivo` | TEXT | sim |  |
| `quantidade` | REAL | sim |  |
| `data` | INTEGER | sim |  |
| `custo_unitario` | INTEGER | não |  |
| `compra_item_id` | TEXT | não | `compra_empresa_itens` |
| `cliente_id` | TEXT | não | `clientes` |
| `servico_id` | TEXT | não | `servicos` |
| `movimentacao_cliente_id` | TEXT | não |  |
| `observacoes` | TEXT | não |  |

### `movimentacoes_estoque`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `produto_id` | TEXT | sim | `produtos` |
| `tipo` | TEXT | sim |  |
| `motivo` | TEXT | sim |  |
| `quantidade` | REAL | sim |  |
| `data` | INTEGER | sim |  |
| `origem_tipo` | TEXT | não |  |
| `origem_id` | TEXT | não |  |
| `usuario_id` | TEXT | não |  |
| `situacao` | TEXT | sim |  |
| `corrige_id` | TEXT | não |  |
| `motivo_estorno` | TEXT | não |  |
| `observacoes` | TEXT | não |  |

### `operacoes_recebidas`

Operações já recebidas pelo PC (reenvio do mesmo ID é ignorado).

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `op_id` | TEXT | sim |  |
| `dispositivo_id` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `recebida_em` | INTEGER | sim |  |
| `situacao` | TEXT | sim |  |
| `erro` | TEXT | não |  |

### `orcamento_itens`

Item do orçamento: serviço, produto, material ou equipamento.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `orcamento_id` | TEXT | sim | `orcamentos` |
| `ordem` | INTEGER | sim |  |
| `tipo` | TEXT | sim |  |
| `produto_id` | TEXT | não | `produtos` |
| `descricao` | TEXT | sim |  |
| `quantidade` | REAL | sim |  |
| `unidade` | TEXT | não |  |
| `valor_unitario` | INTEGER | sim |  |
| `custo_unitario` | INTEGER | não |  |
| `composicao_id` | TEXT | não |  |

### `orcamento_modelos`

Modelo pronto de orçamento (agilidade da F7): título, itens e textos que se repetem. Os itens ficam em JSON (lista de objetos).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `tipo` | TEXT | sim |  |
| `titulo` | TEXT | sim |  |
| `itens` | TEXT | sim |  |
| `desconto` | INTEGER | sim |  |
| `condicoes_pagamento` | TEXT | não |  |
| `prazo_execucao` | TEXT | não |  |
| `observacoes` | TEXT | não |  |

### `orcamentos`

Orçamento para um cliente (Entrega F7). Aprovado, vira uma Ordem de Serviço e a receita prevista; valores em centavos.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `numero` | INTEGER | não |  |
| `cliente_id` | TEXT | sim | `clientes` |
| `piscina_id` | TEXT | não | `piscinas` |
| `data` | INTEGER | sim |  |
| `valido_ate` | INTEGER | não |  |
| `tipo` | TEXT | sim |  |
| `titulo` | TEXT | sim |  |
| `situacao` | TEXT | sim |  |
| `desconto` | INTEGER | sim |  |
| `condicoes_pagamento` | TEXT | não |  |
| `prazo_execucao` | TEXT | não |  |
| `observacoes` | TEXT | não |  |
| `enviado_em` | INTEGER | não |  |
| `decidido_em` | INTEGER | não |  |
| `decidido_por` | TEXT | não |  |
| `motivo_recusa` | TEXT | não |  |
| `servico_id` | TEXT | não | `servicos` |

### `pagadores_conhecidos`

Quem costuma pagar por um cliente (ex.: o PIX vem da esposa). Aprendido quando o administrador confirma uma conciliação.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `chave` | TEXT | sim |  |
| `transacao_id` | TEXT | sim | `extrato_transacoes` |

### `pagamentos_fatura`

Pagamento (total ou parcial) de uma fatura: sai da conta e liquida as parcelas da fatura, sem criar despesa nova.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `fatura_id` | TEXT | sim | `faturas_cartao` |
| `data` | INTEGER | sim |  |
| `valor` | INTEGER | sim |  |
| `conta_id` | TEXT | não | `contas_financeiras` |
| `observacoes` | TEXT | não |  |
| `estornado_em` | INTEGER | não |  |
| `estornado_por` | TEXT | não |  |
| `motivo_estorno` | TEXT | não |  |

### `pendencias_estoque`

Saída maior que o saldo disponível: a saída fica registrada inteira e a diferença aguarda decisão do administrador (o saldo não fica negativo).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `produto_id` | TEXT | sim | `produtos` |
| `movimentacao_id` | TEXT | sim | `movimentacoes_estoque` |
| `quantidade_excedente` | REAL | sim |  |
| `situacao` | TEXT | sim |  |
| `resolucao` | TEXT | não |  |
| `observacao_resolucao` | TEXT | não |  |
| `resolvida_por` | TEXT | não |  |
| `resolvida_em` | INTEGER | não |  |

### `perfil_permissoes`

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `perfil` | TEXT | sim | `perfis` |
| `permissao` | TEXT | sim | `permissoes` |

### `perfis`

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `codigo` | TEXT | sim |  |
| `nome` | TEXT | sim |  |

### `permissoes`

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `codigo` | TEXT | sim |  |
| `modulo` | TEXT | sim |  |
| `descricao` | TEXT | sim |  |
| `restrita` | INTEGER | sim |  |

### `piscinas`

Piscina de um cliente. Um cliente pode ter várias (ex.: adulto e infantil, ou uma na casa de praia). Nunca é apagada: desativar marca `arquivado_em`; a exclusão (só para cadastro feito por engano) marca `excluido_em`.  Todas as medidas ficam em metros. O volume e a memória de cálculo são sempre calculados pelo núcleo ao gravar (nunca digitados).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `endereco_id` | TEXT | não | `enderecos` |
| `identificacao` | TEXT | sim |  |
| `tipo` | TEXT | não |  |
| `fabricante` | TEXT | não |  |
| `material` | TEXT | não |  |
| `formato` | TEXT | sim |  |
| `comprimento` | REAL | não |  |
| `largura` | REAL | não |  |
| `diametro` | REAL | não |  |
| `profundidade_minima` | REAL | não |  |
| `profundidade_maxima` | REAL | não |  |
| `profundidade_media` | REAL | sim |  |
| `profundidade_media_manual` | INTEGER | sim |  |
| `volume_m3` | REAL | sim |  |
| `memoria_calculo` | TEXT | sim |  |
| `sistema_tratamento` | TEXT | não |  |
| `revestimento` | TEXT | não |  |
| `tipo_agua` | TEXT | não |  |
| `filtragem` | TEXT | não |  |
| `cloracao` | TEXT | não |  |
| `aquecimento` | TEXT | não |  |
| `hidromassagem` | INTEGER | sim |  |
| `cascata` | INTEGER | sim |  |
| `iluminacao` | INTEGER | sim |  |
| `gerador` | INTEGER | sim |  |
| `outros_acessorios` | TEXT | não |  |
| `observacoes` | TEXT | não |  |
| `motivo_arquivamento` | TEXT | não |  |

### `produtos`

Produto da base oficial única (usada por estoque, técnico, orçamentos e financeiro). Só os 4 campos da planilha são oficiais; a unidade de medida é um complemento definido pelo administrador.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `marca` | TEXT | sim |  |
| `categoria_id` | TEXT | sim | `categorias_produto` |
| `nome` | TEXT | sim |  |
| `funcao` | TEXT | não |  |
| `unidade_medida` | TEXT | não |  |
| `dose_por_m3` | REAL | não |  |
| `correcao_parametro` | TEXT | não |  |
| `correcao_dose_por_m3` | REAL | não |  |
| `correcao_efeito` | REAL | não |  |
| `chave` | TEXT | sim |  |
| `origem` | TEXT | sim |  |
| `importacao_id` | TEXT | não |  |
| `indice_busca` | TEXT | sim |  |

### `regimes_funcionamento`

Regime de funcionamento (horário) de um equipamento elétrico. Alterar o horário encerra o regime vigente e cria outro — o anterior fica no histórico.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `equipamento_id` | TEXT | sim | `equipamentos` |
| `quantidade` | INTEGER | sim |  |
| `horas_dia` | REAL | sim |  |
| `dias_mes` | REAL | sim |  |
| `vigente_desde` | INTEGER | sim |  |
| `vigente_ate` | INTEGER | não |  |

### `sequencias`

Sequências para códigos legíveis (ex.: CLI-000123), geradas só no PC.

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `ultimo_valor` | INTEGER | sim |  |

### `servico_equipamentos`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `servico_id` | TEXT | sim | `servicos` |
| `equipamento_id` | TEXT | sim | `equipamentos` |

### `servico_materiais`

Materiais usados no serviço (peças, areia, conexões…): texto livre.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `servico_id` | TEXT | sim | `servicos` |
| `descricao` | TEXT | sim |  |
| `quantidade` | TEXT | não |  |

### `servicos`

Serviço realizado (ou previsto) em um cliente. Base futura das Ordens de Serviço e da Agenda.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `numero_os` | INTEGER | não |  |
| `cliente_id` | TEXT | sim | `clientes` |
| `piscina_id` | TEXT | não | `piscinas` |
| `tipo_id` | TEXT | sim | `tipos_servico` |
| `natureza` | TEXT | sim |  |
| `data` | INTEGER | sim |  |
| `descricao` | TEXT | não |  |
| `tecnico_id` | TEXT | não |  |
| `situacao` | TEXT | sim |  |
| `observacoes` | TEXT | não |  |
| `duracao_min` | INTEGER | não |  |
| `checkin_em` | INTEGER | não |  |
| `checkout_em` | INTEGER | não |  |
| `chave_agenda` | TEXT | não |  |
| `tarefas` | TEXT | não |  |

### `sessoes`

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `id` | TEXT | sim |  |
| `usuario_id` | TEXT | sim | `usuarios` |
| `dispositivo_id` | TEXT | não |  |
| `iniciada_em` | INTEGER | sim |  |
| `expira_em` | INTEGER | sim |  |
| `encerrada_em` | INTEGER | não |  |

### `tarifas_energia`

Tarifa de energia do cliente em R$/kWh. A mais recente vale; as anteriores ficam no histórico.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `cliente_id` | TEXT | sim | `clientes` |
| `valor_kwh` | REAL | sim |  |
| `vigente_desde` | INTEGER | sim |  |

### `temporadas`

Temporada de verão (ex.: 2026/2027, de 01/11/2026 a 30/04/2027).

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `inicio` | INTEGER | sim |  |
| `fim` | INTEGER | sim |  |

### `tipos_servico`

Tipo de serviço (ex.: Limpeza, Tratamento químico). Os padrões têm ID fixo; o usuário pode criar outros.

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `chave` | TEXT | sim |  |
| `padrao` | INTEGER | sim |  |
| `tarefas` | TEXT | não |  |

### `usuario_permissoes`

Concessão ou negação individual que sobrepõe o perfil.

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `usuario_id` | TEXT | sim | `usuarios` |
| `permissao` | TEXT | sim | `permissoes` |
| `concedida` | INTEGER | sim |  |
| `definida_em` | INTEGER | sim |  |
| `definida_por` | TEXT | não |  |

### `usuarios`

Além das colunas padrão:

| Coluna | Tipo | Obrigatória | Liga com |
|---|---|---|---|
| `nome` | TEXT | sim |  |
| `login` | TEXT | sim |  |
| `hash_senha` | TEXT | sim |  |
| `perfil` | TEXT | sim | `perfis` |
| `ativo` | INTEGER | sim |  |
| `trocar_senha` | INTEGER | sim |  |
| `tentativas_falhas` | INTEGER | sim |  |
| `bloqueado_ate` | INTEGER | não |  |
| `ultimo_acesso` | INTEGER | não |  |

