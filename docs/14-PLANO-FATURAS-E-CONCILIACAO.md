# Plano: faturas mensais, conciliação bancária e navegação

Plano de 21/12/2026, feito sobre a versão **0.29.0** do aplicativo.
**Nada será programado antes da aprovação do Emerson.**

## 1. O que já existe e será aproveitado

Li o programa atual antes de planejar. Boa parte do que você pediu já tem base pronta, por isso não preciso recriar nada.

| Assunto | Como está hoje | O que falta |
|---|---|---|
| Mensalidade do mês | "Gerar mensalidades do mês" cria a conta a receber de cada cliente, sem repetir | Não há fatura com ajuste, justificativa, rascunho e situação |
| Fatura x dinheiro recebido | Já são separados: gerar a mensalidade **não** conta como dinheiro recebido. Só o recebimento entra no fluxo de caixa | Mostrar com clareza faturado, recebido, pendente, conciliado e não identificado |
| Pagamento em partes | O recebimento parcial já funciona quando lançado à mão | A conciliação só aceita valor exatamente igual |
| Extrato (OFX e CSV) | Importa, guarda o histórico e recusa o mesmo arquivo duas vezes | Tela que compare fatura e extrato lado a lado |
| Histórico | Toda alteração guarda quem fez, quando e o valor de antes e depois | Registrar também os ajustes da fatura |
| Cópia de segurança | O programa já copia o banco de dados sozinho antes de cada mudança de estrutura | Nada |

## 2. Problemas encontrados na conciliação atual

Encontrei estes pontos lendo o código. Todos serão corrigidos, cada um com um teste automático.

1. **Pode ligar o pagamento ao cliente errado.** O botão "Confirmar sugestões seguras" aceita uma sugestão só por ter o mesmo valor e data próxima, mesmo sem o nome bater. Se dois clientes pagam R$ 350,00 e só um está em aberto, o dinheiro do outro pode ir para ele. **Até a correção, confira uma a uma em vez de usar esse botão.**
2. **Desfazer não reabre a conta.** Hoje, ao desfazer uma conciliação, o recebimento continua valendo e a mensalidade segue como paga.
3. **Estornar deixa o extrato marcado.** Se você estorna um recebimento, a linha do banco continua como "Conciliada".
4. **OFX e CSV do mesmo período podem repetir.** O programa reconhece as linhas pelo código do banco. Se o CSV não traz esse código, as mesmas linhas entram de novo.
5. **Pagamento atrasado não é sugerido** quando passa de 15 dias do vencimento.

## 3. Como vai funcionar

### Fatura
- O menu **Gerar mensalidades do mês** passa a se chamar **Faturas de clientes**. (O nome evita confusão com a fatura do cartão.)
- Você gera a fatura de um cliente ou de todos. Ela nasce como **Rascunho**, e o rascunho ainda não conta como valor a receber.
- No rascunho você ajusta o valor: desconto, acréscimo, abatimento, cobrança complementar, correção ou outro, sempre com justificativa. A mensalidade do cadastro não muda.
- Ao **Emitir**, ela vira conta a receber. As situações Parcialmente paga, Paga e Vencida mudam sozinhas.
- Ajuste depois de emitida é permitido com justificativa, mas o valor final nunca fica menor que o já recebido.
- Só pode existir uma fatura por cliente e mês. Se já existir, o programa abre a que existe.
- As mensalidades já geradas aparecem como faturas emitidas, com os mesmos valores e recebimentos.

### Conciliação
- Tela nova **Conciliação de faturas**, com as três colunas pedidas, o resumo no topo e os filtros. O desenho está em `entregas/faturas/maquete-conciliacao.png`.
- A tela atual de Extratos continua, porque ela também cuida das saídas (despesas e cartões).
- O programa compara CPF/CNPJ, nome do pagador, valor final da fatura e data. A confirmação em lote só vale quando **o valor e a identificação do pagador** batem e não há outro candidato. O resto espera a sua conferência.
- Um pagamento pode quitar várias faturas, e uma fatura pode receber vários pagamentos.
- Fatura de novembro paga em dezembro continua sendo de novembro, e o dinheiro entra no caixa de dezembro.
- **Recebimento já lançado à mão:** a conciliação só liga os dois registros, sem criar outra entrada.
- **Desfazer:** pede o motivo, reabre a fatura e mantém a linha do banco e o histórico.

### Pagamento maior que a fatura
O programa pergunta o que fazer com a sobra: quitar outra fatura do mesmo cliente, virar **crédito** para a próxima fatura (vem como abatimento) ou ficar como outra receita. Em todos os casos, o dinheiro entra no caixa uma vez só.

### Rolagem e teclado
- Barra de rolagem sempre visível onde houver mais conteúdo, inclusive a barra horizontal nas tabelas largas.
- Page Up, Page Down, Home e End em todas as telas. Ao digitar em um campo, Home e End continuam mexendo só no texto.

## 4. Mudanças no banco de dados

São só acréscimos (esquema 22). Nenhum registro atual é apagado.

| Novo | Para quê |
|---|---|
| `faturas` | Cliente, mês, valor original, valor final, emissão, vencimento, situação e ligação com a conta a receber |
| `fatura_ajustes` | Tipo, valor, justificativa, quem fez, valor de antes e de depois |
| `pagadores_conhecidos` | Nome ou CPF/CNPJ que costuma pagar por um cliente (ideia A) |
| Campo novo em `conciliacoes` | Saber se o recebimento nasceu da conciliação, para desfazer do jeito certo |

Para voltar atrás, basta restaurar a cópia feita automaticamente antes da atualização.

## 5. Entregas

| Entrega | Versão | Conteúdo | Testes do pedido |
|---|---|---|---|
| **N1. Rolagem e teclado** | 0.31 | Itens 3, 4 e 5 em todas as telas do computador e do celular | 5 |
| **N2. Faturas de clientes** | 0.32 | Item 1: gerar, ajustar, emitir, cancelar, histórico, PDF da fatura | 1 e 6 |
| **N3. Conciliação de faturas** | 0.33 | Itens 2 e 9, com as cinco correções da parte 2 | 2, 3 e 4 |
| **N4. Conferência final** | 0.34 | Os 6 testes e os 7 critérios do item 9.7 do começo ao fim, revisão das telas e relatório técnico | todos |

A Ajuda (F1) é atualizada em cada entrega. A versão 0.30 é o botão "Lembrar pagamento" pelo WhatsApp, que está sendo feito em separado e vai aparecer também nas faturas.

O instalador novo continua dependendo de o repositório (a pasta do projeto no GitHub) ficar público por um tempo. Dá para fazer isso uma vez só, no fim da N4.

## 6. Ideias para agilizar (você escolhe)

- **A. Lembrar quem paga.** Se a esposa do cliente faz o PIX, você confirma uma vez e o programa reconhece nos meses seguintes. Recomendo.
- **B. Emitir tudo com um clique.** Confere a lista e emite todos os rascunhos sem ajuste de uma vez. Recomendo.
- **C. Desconto que se repete.** Um desconto combinado por alguns meses já vem preenchido no rascunho.
- **D. Mandar a fatura em PDF pelo WhatsApp**, com a mensagem pronta.

## 7. Decisões que tomei (você pode mudar)

1. Só o administrador concilia, desfaz conciliação e ajusta fatura já emitida. O gestor gera e emite.
2. O técnico não vê faturas no celular.
3. As ideias A e B entram no plano. C e D só entram se você pedir.
