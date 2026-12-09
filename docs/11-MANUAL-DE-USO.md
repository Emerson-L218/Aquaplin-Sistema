# Manual básico de utilização

## No computador do escritório

### Entrar
Abra o **AquaPlin Sistemas**, digite seu login e senha. No primeiro acesso,
crie sua senha definitiva. Para sair ou trocar de pessoa: cartão do usuário
na barra lateral › **Trocar usuário**.

### Clientes
- **Cadastro › Clientes › Novo cliente.** Escolha o tipo:
  - **Fixo**: atendido o ano todo;
  - **Temporário**: atendido na temporada de verão;
  - **Avulso**: serviço pontual (não conta como cliente ativo).
- Digite o CEP para preencher o endereço. Se aparecer aviso de cliente
  parecido, confira antes de salvar para não duplicar.
- Para achar alguém rápido: **Pesquisar cliente** na barra lateral.
- Cliente que parou: **Arquivar** (nada é apagado). Voltou: **Reativar**
  (mesmo código e histórico).
- Fim da temporada: o programa avisa quais temporários encerrar; o
  administrador confirma.
- **Importar planilha** (botão na lista de clientes): traz vários clientes
  de uma planilha do Excel, por exemplo a do antigo app Gestão. O programa
  mostra a prévia (novos, possíveis repetidos e linhas com problema) e só
  grava os marcados depois de **Importar**. Clientes "Inativo" entram já
  arquivados; a piscina só é criada quando a planilha traz comprimento,
  largura e profundidade média (senão o volume vai para as observações).

### Ficha do cliente
Abra o cliente e use as abas:
- **Piscinas**: cadastre formato e medidas; o volume aparece na hora.
- **Equipamentos**: cadastre motores e outros aparelhos com potência e
  horário; o consumo em kWh e o custo aparecem na hora. Para trocar um
  motor, use **Substituir** (o antigo fica no histórico).
- **Estoque**: produtos que ficam na casa do cliente. Lance o **estoque
  inicial**, as **compras** e as **saídas**. A tabela mostra saldo, consumo
  médio e quanto tempo o produto deve durar.
- **Compras**: todas as compras, preservadas.
- **Serviços** / **Extras**: registre o que foi feito e os produtos
  aplicados (saem do estoque automaticamente). Abra um serviço para anexar
  fotos ou mudar a situação.
- **Manutenções**, **Histórico** e **Documentos**: consulta e anexos.

### Produtos
- **Produtos › Base oficial**: consulta da base única de produtos.
- **Produtos › Importar planilha** (administrador): escolha a planilha,
  confira a prévia e confirme.
- **Produtos › Pendências de estoque** (administrador): resolva as saídas
  maiores que o saldo.

### Relatórios (administrador)
**Relatórios › Consumo de produtos**: escolha o cliente (ou todos), o
produto e o período do comparativo.

### Configurações
- **Usuários e permissões** (administrador): cadastre pessoas, redefina
  senhas, ajuste permissões.
- **Backup e restauração**: veja `09-BACKUP-E-RESTAURACAO.md`.
- **Dispositivos e sincronização**: veja `10-SINCRONIZACAO.md`.

## No celular do técnico

1. Abra o **AquaPlin Técnico** e entre com seu login e senha.
2. Procure o cliente e toque nele.
3. **Registrar serviço**: escolha o tipo, a situação e, se usou produto,
   **Adicionar produto aplicado** com a quantidade. Salve.
4. Para fotos: abra o serviço na lista › **Tirar foto** ou **Da galeria**.
5. **Aplicar produto** (sem serviço): escolha o produto e a quantidade.
6. Pode trabalhar sem internet. No escritório, toque em **Sincronizar**.
7. Se aparecer "registros recusados", toque para ver o motivo e avise o
   escritório.
