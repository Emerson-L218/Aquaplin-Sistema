# Instalação no Windows (computador do escritório)

## Baixar

1. Abra a página de versões do projeto no GitHub (aba **Releases**).
2. Na versão mais recente, baixe `AquaPlin-Sistemas-Setup-<versão>.exe`.

## Instalar ou atualizar

1. Dê dois cliques no arquivo. Como o instalador ainda não tem assinatura
   digital paga, o Windows pode avisar "O Windows protegeu o computador":
   clique em **Mais informações › Executar assim mesmo**.
2. Aceite o pedido de permissão de administrador (o programa é instalado em
   `C:\Arquivos de Programas\AquaPlin Sistemas` e libera a sincronização no
   firewall).
3. Para **atualizar**, basta rodar o instalador novo por cima: ele fecha o
   programa se estiver aberto e mantém todos os dados.

## Atualizar com um clique (a partir da versão 0.13.1)

Em **Configurações › Atualização do sistema** (ou **Ajuda › Verificar
atualização**), só para o administrador:

1. **Verificar atualização** consulta o GitHub. O programa também verifica
   sozinho ao abrir e avisa no sino de notificações.
2. **Baixar e instalar** faz um backup, baixa o instalador, pede a
   confirmação do Windows ("Sim"), fecha, instala por cima e abre de novo
   na versão nova. Os dados não são tocados.
3. Só aparecem as versões **aprovadas** (as que entraram na `main`); as
   versões de teste dos PRs não.

### Chave de acesso do GitHub (uma vez só)

O repositório é privado, então o programa precisa de uma chave só de
leitura:

1. No GitHub: foto do perfil › **Settings** › **Developer settings** ›
   **Personal access tokens** › **Fine-grained tokens** › **Generate new
   token**.
2. Nome: `AquaPlin atualizacao`. Validade: a maior possível (ou sem
   validade, se o GitHub oferecer).
3. **Repository access › Only select repositories** › `Aquaplin-Sistema`.
4. **Permissions › Repository permissions › Contents: Read-only** (nada
   mais).
5. **Generate token**, copie a chave (`github_pat_...`) e cole no campo
   **Chave de acesso** da tela de atualização › **Salvar e verificar**.

A chave fica só no banco do computador do escritório (não vai para os
celulares). Se vencer, o programa avisa; basta criar outra e colar.

## Primeiro uso

1. Abra **AquaPlin Sistemas** pelo atalho da área de trabalho ou do menu
   Iniciar.
2. Banco novo: crie o **administrador** (nome, login e senha forte).
3. Em **Configurações › Usuários e permissões**, cadastre gestor e técnicos
   (cada um troca a senha provisória no primeiro acesso no computador).
4. Em **Produtos › Importar planilha**, importe a base oficial
   (`AquaPlin_Produtos_Marcas.xlsx`).
5. Em **Configurações › Backup e restauração**, configure a **cópia extra**.

## Desinstalar

Painel de Controle › Programas › AquaPlin Sistemas › Desinstalar. Os dados
em `%APPDATA%\AquaPlin Servicos em Piscinas\AquaPlin Sistemas` são
mantidos.
