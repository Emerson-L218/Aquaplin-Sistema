# Plano da etapa FINANCEIRO (auditoria + planejamento)

Versão do plano: 11/12/2026. Base: aplicativo na versão **0.13.0** (esquema 9 do banco).
Este documento responde ao pedido `12-PEDIDO-FINANCEIRO.md` ("antes de iniciar,
auditar o projeto existente, apresentar as alterações necessárias e preservar
integralmente os dados atuais"). **Nada será programado antes da aprovação do Emerson.**

---

## 1. O que o aplicativo já tem hoje (auditoria)

| Assunto | Situação hoje | O que significa para o Financeiro |
|---|---|---|
| Banco de dados | Um único banco (SQLite) com 40 tabelas, IDs únicos (UUID v7), nada é apagado (exclusão lógica), tabela `auditoria` com quem mudou o quê | Ótima base. O Financeiro entra **acrescentando** tabelas novas, sem mexer nas antigas. Antes de atualizar, o programa já faz uma cópia de segurança automática do banco |
| Mensalidades (v0.13) | Tabela `mensalidades` com histórico de reajustes por cliente | Será **reaproveitada**: o Financeiro vai gerar as "contas a receber" de cada mês a partir dela |
| Serviços | Tabela `servicos` (rotina/extra, cliente, piscina, técnico, situação, materiais, produtos aplicados, fotos) | Já é praticamente uma Ordem de Serviço, **mas não tem número de OS**. Vamos transformá-la na OS (com número OS-000001) em vez de criar outra coisa paralela |
| Fornecedores | Só existe como **texto livre** dentro da compra de produtos | Precisamos de um cadastro de fornecedores de verdade |
| Compras de produtos | Compras para o **estoque do cliente**, com fornecedor (texto) e valores | Hoje não geram despesa. Não vou transformar compras antigas em despesas automaticamente (o sistema não pode "inventar" quem pagou). Na fase do estoque da empresa, ofereço uma tela para vincular |
| Estoque da empresa | **Não existe** (pendência nº 3 já guardada) | Entra na Fase 4, como o pedido manda |
| Agenda e Orçamentos | **Não existem** | Fase 2 (agenda) e Fase 5 (orçamentos) |
| Anexos (fotos/documentos) | Funcionam, mas hoje **todo anexo precisa ser de um cliente** | Ajuste necessário: comprovante de almoço ou combustível não tem cliente. O banco será ajustado para permitir anexos sem cliente |
| Celular do técnico | Trabalha sem internet, fila de envio sem duplicar (cada ação tem ID único), fotos vão para o PC | A mesma técnica serve para as **despesas do técnico** |
| Permissões | Perfis Administrador, Gestor e Técnico + exceções por usuário, conferidas no núcleo | Vamos criar permissões novas do Financeiro (ver item 6) |
| Valores em dinheiro | Hoje guardados como número decimal | No Financeiro, valores serão guardados **em centavos (número inteiro)**, para nunca ter erro de arredondamento (ex.: R$ 1.200,00 ÷ 3) |

**Conclusão:** não é preciso reconstruir nada. O Financeiro é um módulo novo que usa os
mesmos clientes, serviços, mensalidades, usuários, anexos e auditoria que já existem.

---

## 2. Como o Financeiro vai funcionar (explicado de forma simples)

### 2.1 O "lançamento" é a peça central
Toda entrada ou saída de dinheiro vira um **lançamento** com: número próprio, tipo (receita
ou despesa), categoria e subcategoria, classificação (custo direto, indireto ou
investimento), **origem** (manual, técnico, OS, compra, fornecedor, mensalidade, orçamento,
extrato…), responsável, data da operação, mês de competência, vencimento, data do
pagamento, valor, forma de pagamento, conta ou cartão, cliente, fornecedor, OS,
comprovante, situação de conciliação e histórico de alterações.

### 2.2 Parcelas
Todo lançamento tem **uma ou mais parcelas**. Uma despesa à vista tem 1 parcela; uma compra
de R$ 1.200,00 em 3× tem 3 parcelas de R$ 400,00 (se sobrar centavo, vai na última).
Cada parcela tem seu mês, vencimento e situação (pendente, paga, paga em parte). Todas as
parcelas continuam ligadas à compra original, à OS e ao cliente.

### 2.3 Três "datas" que não se misturam
- **Competência**: a que mês o gasto pertence (ex.: parcela 2/3 → janeiro).
- **Vencimento**: quando precisa ser pago.
- **Pagamento**: quando o dinheiro de fato saiu ou entrou.

O painel terá as duas visões pedidas: **Resultado por competência** e **Fluxo de caixa**,
alternando sem duplicar valores.

### 2.4 Cartão de crédito sem duplicidade
- A **compra** no cartão gera a despesa e as parcelas (cada uma vai para a fatura do mês certo,
  conforme o dia de fechamento do cartão).
- O **pagamento da fatura** é registrado como "quitação" das parcelas daquela fatura: sai
  dinheiro do banco, mas **não** cria despesa nova.
- O sistema mostra separado: compra realizada → parcela lançada → fatura fechada → fatura paga.

### 2.5 Despesa ligada a várias OS
Uma despesa pode ser dividida entre várias OS (ex.: 60% OS-000010 e 40% OS-000011),
informando o valor de cada parte. A soma das partes tem de bater com o total.

### 2.6 Despesas do técnico (celular)
O técnico lança a despesa sem internet, escolhe a finalidade ("Despesa de uma OS",
"Alimentação", "Combustível"…), tira foto do comprovante e, se for cartão de crédito,
informa as parcelas. Na sincronização tudo vai para o PC sem duplicar, com o nome dele.
No PC a despesa aparece como **"Aguardando aprovação"** (continua visível nos relatórios,
com essa marca). Depois de aprovada, o técnico não consegue mais alterá-la.

### 2.7 Extratos e conciliação
Importação de arquivos **OFX** (o formato que quase todo banco oferece) e **CSV**. A tela
mostra **Entradas** e **Saídas em colunas separadas**, com resumo no topo. Importar o mesmo
arquivo de novo não duplica nada. O sistema **sugere** qual lançamento corresponde a cada
linha do extrato (valor, data, descrição); o administrador confirma. Nada é apagado e o
sistema nunca inventa a finalidade: o que ele não reconhecer fica "Não identificado".

---

## 3. Mudanças no banco de dados (preservando tudo)

Só **acréscimos** (esquema 10 em diante). Nenhum dado atual é apagado ou alterado, a não
ser os dois ajustes abaixo, que apenas permitem coisas novas:

1. `servicos` ganha a coluna **número da OS** (OS-000001…). Os serviços já registrados
   recebem número automaticamente, em ordem de data.
2. `anexos` passa a aceitar comprovante **sem cliente** (despesa da empresa).

Tabelas novas (nomes provisórios):

| Tabela | Para quê |
|---|---|
| `contas_financeiras` | Caixa (dinheiro), contas bancárias e carteiras (PIX) |
| `cartoes_credito` | Nome, banco, limite, dia de fechamento, dia de vencimento, conta que paga |
| `faturas_cartao` | Uma por cartão e mês: aberta, fechada, paga |
| `categorias_financeiras` | Categorias e subcategorias (já vêm as do pedido; o administrador cria outras) |
| `formas_pagamento` | Dinheiro, PIX, débito, crédito, boleto, outras configuráveis |
| `fornecedores` | Cadastro de fornecedores (nome, CNPJ/CPF, contato) |
| `lancamentos` | O lançamento (receita ou despesa) com todas as informações do item 2.1 |
| `lancamento_parcelas` | As parcelas, cada uma com competência, vencimento e situação |
| `lancamento_rateios` | Divisão de uma despesa entre várias OS |
| `baixas` | Cada pagamento ou recebimento (aceita pagamento parcial) |
| `pagamentos_fatura` | Quitação de fatura (liga a saída do banco às parcelas, sem despesa nova) |
| `extratos_importados` | Cada arquivo importado (para não importar duas vezes) |
| `extrato_transacoes` | Cada linha do extrato, com o código da transação do banco |
| `conciliacoes` | Ligação entre linha do extrato e lançamento/baixa (nunca apaga o original) |

Nas fases seguintes: `agenda` (Fase 2), estoque da empresa (Fase 4), `orcamentos` (Fase 5).

---

## 4. Entregas (cada uma é um "PR": pacote de mudanças que você aprova antes de entrar no app)

Sigo a ordem de prioridade do pedido. Cada entrega gera um instalador novo do Windows e,
quando mexe no celular, um APK novo.

| Entrega | Versão | Conteúdo | Testes do pedido |
|---|---|---|---|
| **F1 — Base do Financeiro** | 0.14 | Menu Financeiro; contas (caixa/banco); categorias e subcategorias; formas de pagamento; cadastro de fornecedores; **Lançar receita** e **Lançar despesa** (pagos, pendentes, parcelados, recorrentes, parciais); classificação direto/indireto/investimento; comprovantes; histórico de alterações; contas a pagar e a receber; **gerar as mensalidades do mês** a partir das mensalidades dos clientes; consulta de despesas por cliente | 3 |
| **F2 — Cartões e faturas** | 0.15 | Cadastro de cartões; compra parcelada no cartão com distribuição nos meses; faturas (atual, futuras, fechadas, pagas); limite comprometido; pagamento de fatura sem duplicar | 4, 5 |
| **F3 — OS e despesas do técnico** | 0.16 | Número de OS nos serviços; aba **Financeiro da OS** (receitas, custos diretos, parcelas, resultado estimado, rateio); despesa dividida entre várias OS; **Despesas do técnico no celular** (offline, foto, finalidade, parcelas) e aprovação no PC | 1, 2, 11, 12 |
| **F4 — Agenda** | 0.17 | Agenda mensal/semanal das OS por técnico e situação, ligada à ficha do cliente e ao celular | — |
| **F5 — Extratos e conciliação** | 0.18 | Importação OFX/CSV; tabela com Entradas e Saídas em colunas; resumo e filtros; sem duplicar reimportação; sugestões de conciliação; saldo conciliado | 6, 7, 8, 10 |
| **F6 — Estoque da empresa e compras** | 0.19 | Depósito da AquaPlin; compra de fornecedor gera despesa + entrada no estoque da empresa; transferência para o estoque do cliente (sem nova despesa); aplicação direta na OS | 9 |
| **F7 — Orçamentos** | 0.20 | Orçamento → aprovação → OS; receita e custos previstos; PDF | — |
| **F8 — Painéis e relatórios** | 0.21 | Painel de entradas e saídas, competência × caixa, comparativos de meses e anos, por OS, técnico, cliente, fornecedor e categoria, parcelas futuras | todos (revisão final) |

Observação: separei a **Agenda** da OS (o pedido junta as duas na Fase 2) para a entrega da
OS/despesas do técnico não ficar grande demais. A ordem geral do pedido continua a mesma.

---

## 5. Decisões que tomei (você pode mudar com uma palavra)

1. **Cartão parcelado por competência das parcelas**: R$ 1.200,00 em 3× aparece R$ 400,00 em
   dezembro, janeiro e fevereiro (como no exemplo do pedido). Fica como configuração.
2. **Mensalidades**: no início de cada mês o administrador clica em "Gerar mensalidades do
   mês" e vê uma prévia antes de confirmar (nada é criado sozinho, sem você ver). Cada
   cliente terá um **dia de vencimento** (padrão: dia 10, ajustável na ficha).
3. **Compras antigas de produtos** (já registradas no estoque dos clientes) **não** viram
   despesa automaticamente. Na entrega F6 haverá uma tela para você indicar, uma a uma ou em
   lote, quais foram pagas pela AquaPlin.
4. **Despesa do técnico** entra como "Aguardando aprovação" e aparece nos relatórios com
   essa marca até o administrador aprovar ou recusar (com justificativa).
5. **Custos indiretos não entram no resultado da OS** (só se um dia você configurar um
   critério de rateio), exatamente como o pedido manda.
6. **Valores do Financeiro não vão para o celular**, exceto as despesas do próprio técnico
   e a lista de OS dele (sem valores de receita ou resultado).

---

## 6. Permissões novas (padrão)

| Permissão | Administrador | Gestor | Técnico |
|---|:-:|:-:|:-:|
| Ver o Financeiro (painel, lançamentos, relatórios) | ✔ | ✔* | — |
| Lançar receitas e despesas | ✔ | ✔ | — |
| Registrar as próprias despesas (celular) | ✔ | ✔ | ✔ |
| Aprovar despesas | ✔ | — | — |
| Alterar classificação de lançamentos aprovados | ✔ | — | — |
| Cartões, faturas e contas bancárias | ✔ | — | — |
| Importar extratos e conciliar | ✔ | — | — |
| Cadastrar fornecedores | ✔ | ✔ | — |
| Cadastrar categorias financeiras | ✔ | — | — |

\* Como hoje, o administrador pode liberar ou bloquear cada permissão por usuário.

---

## 7. Garantias

- Antes de atualizar, o programa guarda automaticamente uma cópia do banco atual.
- Testes automáticos para cada um dos 12 testes do pedido, na entrega correspondente,
  mais testes de atualização com um banco no formato antigo (para provar que nada se perde).
- Cada entrega só é considerada pronta quando está funcionando de verdade (telas, regras,
  cálculos e testes), com capturas de tela para você conferir.
