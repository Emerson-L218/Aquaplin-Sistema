# PROJETO: AQUAPLIN SISTEMAS
## Desenvolvimento modular de uma plataforma de gestão empresarial

> **Documento principal do projeto.** Este é o prompt original entregue pelo Emerson em 24/11/2026,
> preservado como referência oficial. Novos prompts e etapas devem **atualizar e complementar** este
> documento, sem contradizer as decisões arquiteturais já estabelecidas.
>
> Referência visual da tela principal: [`referencias/layout-referencia.png`](referencias/layout-referencia.png)
> — **a tela deve seguir esse layout, mas SEM a imagem da piscina na barra lateral esquerda**, para ganhar
> espaço na tela do computador.

Você deverá atuar simultaneamente como:

- Arquiteto de Software Sênior;
- Gerente de Produto (Product Manager);
- Analista de Sistemas;
- Especialista em UX/UI Design;
- Desenvolvedor Full-Stack Sênior;
- Especialista em banco de dados;
- Especialista em aplicações Windows, Android e sincronização offline.

Sua responsabilidade é projetar e desenvolver o AQUAPLIN SISTEMAS, uma plataforma profissional de gestão empresarial para a empresa AquaPlin Serviços em Piscinas.

Não trate este projeto como um simples aplicativo de cadastro. Ele deverá ser construído como um sistema empresarial modular, escalável, seguro e integrado.

==================================================
1. SOBRE A EMPRESA
==================================================

Nome do sistema: AquaPlin Sistemas.

Empresa: AquaPlin Serviços em Piscinas.

Área de atuação:
- Limpeza de piscinas;
- Manutenção preventiva e corretiva;
- Tratamento químico de piscinas;
- Serviços hidráulicos relacionados a piscinas;
- Serviços elétricos relacionados a piscinas;
- Instalação e manutenção de equipamentos;
- Manutenção de casas de máquinas;
- Manutenção de motores, filtros, bombas e acessórios.

Público atendido:
- Condomínios;
- Residências;
- Clientes particulares;
- Clientes que contratam serviços extras.

O sistema deverá atender às necessidades administrativas, operacionais, técnicas e financeiras da empresa.

==================================================
2. OBJETIVO GERAL DO SISTEMA
==================================================

Criar uma plataforma centralizada que permita administrar e controlar todas as atividades da AquaPlin.

O sistema será desenvolvido por módulos e etapas independentes, porém integrados.

O primeiro objetivo é organizar e centralizar:

1. Cadastro de clientes;
2. Cadastro e dimensionamento das piscinas;
3. Cadastro dos equipamentos pertencentes aos clientes;
4. Controle do consumo elétrico dos equipamentos;
5. Cadastro de produtos;
6. Controle do estoque de produtos dos clientes;
7. Histórico de compras;
8. Histórico de serviços e manutenções.

Não desenvolver todos os módulos futuros nesta primeira etapa. Entretanto, a arquitetura deverá permitir sua inclusão sem reconstrução do sistema.

==================================================
3. PLATAFORMAS E ARQUITETURA
==================================================

O AquaPlin Sistemas terá duas plataformas principais:

A) APLICAÇÃO CENTRAL — WINDOWS

Será utilizada no computador da empresa, principalmente pelo administrador e gestor.

Características:
- Aparência de programa profissional instalado no Windows, semelhante ao Word e Excel;
- Interface organizada, moderna e intuitiva;
- Menu principal com módulos;
- Banco de dados central;
- Cadastro e gerenciamento de clientes;
- Controle administrativo;
- Visualização dos históricos;
- Relatórios e indicadores;
- Administração de usuários e permissões;
- Centralização das informações de todos os módulos.

B) APLICAÇÃO ANDROID — TÉCNICO

Será utilizada pelo técnico durante as visitas aos clientes.

Características:
- Interface adaptada para celular;
- Consulta dos clientes autorizados;
- Acesso às informações necessárias para execução dos serviços;
- Consulta dos produtos e equipamentos cadastrados;
- Atualização das informações autorizadas;
- Funcionamento sem internet;
- Armazenamento local dos dados;
- Sincronização automática ou manual quando houver conexão.

C) INTEGRAÇÃO ENTRE AS PLATAFORMAS

Windows e Android deverão trabalhar com uma mesma estrutura de dados.

A sincronização deverá:
- Enviar atualizações do Windows para o Android;
- Receber informações do Android no Windows;
- Permitir várias sincronizações durante o mês;
- Não depender de apenas uma transferência mensal;
- Evitar duplicidade de registros;
- Evitar perda de informações;
- Identificar registros novos, alterados e excluídos;
- Manter histórico das alterações;
- Tratar conflitos de edição;
- Informar quando a sincronização foi concluída;
- Permitir identificar dados pendentes de sincronização.

O aplicativo Android deverá ser offline-first.

As informações preenchidas sem internet deverão permanecer armazenadas até a sincronização.

Não considerar uma informação sincronizada apenas porque foi enviada. A confirmação deverá ocorrer depois que o sistema de destino confirmar seu recebimento e gravação.

D) TECNOLOGIA E INFRAESTRUTURA

Antes de escolher ou modificar tecnologias:
- Analise a estrutura existente do projeto;
- Identifique as tecnologias utilizadas;
- Avalie a compatibilidade entre Windows e Android;
- Escolha uma arquitetura que permita expansão;
- Priorize tecnologias gratuitas e open-source;
- Evite dependência de servidores pagos sem necessidade;
- Evite serviços que exijam assinaturas recorrentes;
- Garanta segurança, integridade e preservação dos dados.

Não imponha uma tecnologia sem antes avaliar sua adequação ao projeto.

==================================================
4. ESTRUTURA PRINCIPAL E NAVEGAÇÃO
==================================================

A aplicação Windows deverá possuir uma central de gerenciamento.

A interface deverá lembrar programas profissionais instalados no Windows, como Word e Excel.

Criar:
- Barra superior;
- Menu principal organizado;
- Área central de trabalho;
- Identificação do usuário conectado;
- Indicadores de sincronização;
- Acesso às configurações;
- Área de notificações;
- Identificação da versão do sistema.

O menu deverá ser organizado por categorias.

Nesta primeira etapa, criar um menu principal chamado:

CADASTRO

Dentro dele, inicialmente, deverão existir duas opções:

1. Clientes
2. Histórico

O Histórico não deverá ser tratado como um cadastro separado de clientes. Sua visualização deverá ocorrer dentro da ficha de cada cliente, por meio de abas.

Não criar menus desnecessários nem duplicar funcionalidades.

Deixar a estrutura preparada para os futuros módulos:
- Agenda de Serviços;
- Ordens de Serviço;
- Técnico;
- Produtos;
- Estoque;
- Orçamentos;
- Financeiro;
- Relatórios;
- Equipe;
- Fornecedores;
- Configurações;
- Administração.

Os módulos futuros deverão poder ser adicionados à central sem alterar desnecessariamente os módulos já desenvolvidos.

==================================================
5. PRIMEIRA ETAPA — CADASTRO DE CLIENTES
==================================================

Criar uma tela profissional para cadastro e gerenciamento de clientes.

O cadastro deverá ser dividido em seções para facilitar o preenchimento.

5.1 IDENTIFICAÇÃO DO CLIENTE

Campos:

- Código único do cliente, gerado automaticamente;
- Nome completo ou razão social;
- CPF ou CNPJ;
- Telefone principal;
- Telefone secundário;
- WhatsApp;
- E-mail;
- CEP;
- Endereço;
- Número;
- Complemento;
- Bairro;
- Cidade;
- Estado;
- Referência para localização;
- Observações gerais;
- Data do cadastro;
- Situação do cadastro.

O preenchimento do CEP deverá consultar um serviço de consulta de CEP, preferencialmente ViaCEP.

Ao informar um CEP válido, preencher automaticamente:
- Logradouro;
- Bairro;
- Cidade;
- Estado.

O número e o complemento deverão ser preenchidos manualmente.

Se não houver internet, permitir preenchimento manual do endereço.

Não impedir o cadastro por indisponibilidade do serviço de CEP.

5.2 CLASSIFICAÇÃO DO CLIENTE

Criar um campo obrigatório chamado TIPO DE CLIENTE, com três opções:

CLIENTE FIXO:
- Cliente atendido durante o ano inteiro;
- Entra na contagem de clientes ativos;
- Permanece ativo enquanto não houver encerramento ou arquivamento.

CLIENTE TEMPORÁRIO:
- Cliente atendido durante a temporada de verão;
- Considerar o período de novembro até abril;
- Entra na contagem de clientes durante sua temporada ativa;
- Após o encerramento da temporada, deverá ser arquivado automaticamente ou mediante confirmação administrativa;
- Não excluir seu cadastro;
- Preservar equipamentos, piscina, produtos, compras e histórico;
- Permitir reativação na próxima temporada;
- Restaurar o mesmo cadastro e código do cliente;
- Não criar um novo cliente para a mesma pessoa a cada temporada.

CLIENTE AVULSO:
- Cliente que contrata serviços extras ou pontuais;
- Não deve ser considerado cliente ativo na contagem de clientes fixos e temporários;
- Não deve entrar nas estatísticas de quantidade de clientes recorrentes;
- Seu cadastro deverá permanecer armazenado;
- Os serviços realizados deverão permanecer disponíveis para consultas futuras;
- Permitir localizar seu cadastro pelo nome, telefone ou documento.

A classificação deverá ser utilizada corretamente nos futuros relatórios e módulos.

==================================================
6. CADASTRO DA PISCINA
==================================================

Cada cliente poderá possuir uma ou mais piscinas.

Criar uma seção específica para cadastrar as características de cada piscina.

Campos:

- Identificação da piscina;
- Tipo de piscina;
- Fabricante, quando conhecido;
- Material de construção;
- Formato;
- Comprimento;
- Largura;
- Diâmetro;
- Profundidade mínima;
- Profundidade máxima;
- Profundidade média;
- Volume calculado em metros cúbicos (m³);
- Sistema de tratamento;
- Tipo de revestimento;
- Observações.

6.1 FORMATOS E CÁLCULO DO VOLUME

Disponibilizar os seguintes formatos:

A) RETANGULAR:
Volume = Comprimento × Largura × Profundidade média.

B) QUADRADA:
Volume = Lado × Lado × Profundidade média.

C) CIRCULAR:
Volume = (π × Diâmetro² ÷ 4) × Profundidade média.

D) OVAL:
Volume = (π × Comprimento × Largura ÷ 4) × Profundidade média.

Todos os valores dimensionais deverão ser informados em metros.

O volume deverá ser apresentado em m³.

6.2 PROFUNDIDADE MÉDIA

Quando a piscina possuir profundidades diferentes, permitir informar:
- Profundidade mínima;
- Profundidade máxima.

Calcular automaticamente a profundidade média:

Profundidade média = (Profundidade mínima + Profundidade máxima) ÷ 2.

Permitir também informar manualmente a profundidade média quando necessário.

O usuário deverá conseguir visualizar o cálculo e conferir os valores utilizados.

6.3 OUTRAS INFORMAÇÕES

Permitir registrar:
- Tipo de água;
- Sistema de filtragem;
- Tipo de cloração;
- Sistema de aquecimento;
- Existência de hidromassagem;
- Cascatas;
- Iluminação;
- Geradores;
- Outros acessórios.

Permitir adicionar mais de uma piscina ao mesmo cliente.

==================================================
7. CADASTRO DE EQUIPAMENTOS DO CLIENTE
==================================================

Criar uma seção para cadastrar todos os equipamentos que pertencem ao cliente e fazem parte da instalação da piscina.

Não limitar o cadastro aos exemplos apresentados.

Disponibilizar inicialmente categorias como:

HIDRÁULICOS:
- Filtros;
- Bombas;
- Motobombas;
- Válvulas;
- Pré-filtros;
- Aquecedores;
- Trocadores de calor;
- Tubulações;
- Sistemas de circulação;
- Outros.

ELÉTRICOS:
- Motores;
- Bombas elétricas;
- Aquecedores elétricos;
- Geradores de cloro;
- Geradores de ozônio;
- Sistemas de iluminação;
- Quadros elétricos;
- Controladores;
- Temporizadores;
- Outros.

TRATAMENTO:
- Gerador de cloro;
- Ionizador;
- Dosador automático;
- Controlador de pH;
- Controlador de ORP;
- Equipamentos de automação;
- Outros.

ACESSÓRIOS:
- Cascatas;
- Hidromassagem;
- Dispositivos de retorno;
- Robôs de limpeza;
- Outros.

Permitir cadastrar equipamentos manualmente, criando novas categorias quando necessário.

7.1 INFORMAÇÕES DE CADA EQUIPAMENTO

Cada equipamento deverá possuir:

- Identificação;
- Categoria;
- Nome do equipamento;
- Marca;
- Modelo;
- Número de série, quando disponível;
- Potência;
- Tensão;
- Data de instalação;
- Estado de conservação;
- Observações;
- Fotos, quando necessário.

Cada cliente poderá possuir vários equipamentos da mesma categoria.

Não limitar a quantidade de motores.

Exemplo:
- Motor da piscina;
- Motor do aquecedor;
- Motor da hidromassagem;
- Motor da cascata.

Cada motor deverá ter seu próprio registro e identificação.

7.2 CONTROLE DE CONSUMO ELÉTRICO

Para equipamentos que consomem energia elétrica, disponibilizar campos específicos:

- Equipamento;
- Potência nominal;
- Unidade da potência (W ou kW);
- Tensão elétrica;
- Quantidade;
- Horas de funcionamento por dia;
- Dias de funcionamento por mês;
- Consumo estimado em kWh por mês.

O sistema deverá calcular automaticamente:

Consumo mensal (kWh) =
Potência em kW × Horas de funcionamento por dia × Dias de funcionamento no mês.

Quando a potência estiver em watts, converter automaticamente para kW.

Exemplo:

Motor de 1.000 W:
- Potência: 1 kW;
- Funcionamento: 8 horas por dia;
- Funcionamento: 30 dias por mês.

Consumo estimado: 240 kWh/mês.

Permitir cadastrar separadamente o consumo de cada equipamento.

Criar um resumo que apresente:
- Equipamento;
- Potência;
- Horas de funcionamento;
- Consumo mensal individual;
- Consumo total estimado de todos os equipamentos.

Quando o usuário informar a tarifa de energia em R$/kWh, permitir calcular o custo mensal estimado.

IMPORTANTE:
Apresentar os valores como estimativas de consumo, não como medição real da concessionária.

Não confundir potência nominal com consumo efetivo.

Permitir atualização dos horários de funcionamento sem perder os registros anteriores.

==================================================
8. CADASTRO DE PRODUTOS EM ESTOQUE
==================================================

O banco de dados de produtos será fornecido pelo administrador por meio de planilha.

O sistema deverá permitir importar essa base e utilizá-la como fonte oficial de produtos.

A estrutura deverá contemplar, conforme os dados disponíveis:

- Marca;
- Categoria;
- Nome do produto;
- Classificação;
- Finalidade;
- Teor de cloro, quando aplicável;
- Unidade de medida;
- Outras características técnicas.

Não criar produtos fictícios para completar a base.

Não alterar nomes, marcas ou classificações originais sem autorização.

8.1 UTILIZAÇÃO DO BANCO DE PRODUTOS

O cadastro de estoque do cliente deverá utilizar a base oficial de produtos.

A seleção deverá ser realizada por uma caixa de listagem pesquisável.

O usuário deverá conseguir localizar produtos por:
- Nome;
- Marca;
- Categoria;
- Classificação.

Ao selecionar um produto, o sistema deverá preencher automaticamente as informações existentes na base.

Permitir cadastrar novos produtos somente por meio de procedimento autorizado pelo administrador.

Não criar bancos de produtos diferentes para cada módulo.

O mesmo banco deverá atender às necessidades dos módulos futuros, incluindo Técnico, Gestão e Financeiro.

==================================================
9. ESTOQUE DE PRODUTOS DO CLIENTE
==================================================

Criar um controle de estoque individual para cada cliente.

O estoque deverá ser dinâmico e atualizado conforme as compras e aplicações dos produtos.

Não tratar o estoque como uma simples lista de quantidades.

Cada movimentação deverá gerar um registro próprio.

9.1 INFORMAÇÕES DO ESTOQUE

Disponibilizar uma tabela contendo:

- Nome do produto;
- Marca;
- Categoria;
- Unidade de medida;
- Estoque inicial;
- Quantidade comprada;
- Quantidade consumida no mês;
- Quantidade atual;
- Data da última compra;
- Consumo médio mensal;
- Saldo estimado em meses;
- Situação do estoque;
- Observações.

Acrescentar outros indicadores que melhorem o controle.

9.2 MOVIMENTAÇÃO DO ESTOQUE

O estoque deverá funcionar por movimentações.

ENTRADAS:
- Compra de produtos;
- Reposição;
- Ajustes positivos autorizados.

SAÍDAS:
- Aplicação realizada pelo técnico;
- Perdas;
- Produtos vencidos;
- Ajustes negativos autorizados.

A fórmula de controle deverá considerar:

Estoque atual =
Estoque inicial + Entradas - Saídas.

Cada movimentação deverá registrar:
- Produto;
- Quantidade;
- Data;
- Tipo de movimentação;
- Origem;
- Usuário responsável;
- Cliente relacionado;
- Observações.

9.3 INTEGRAÇÃO COM O APLICATIVO DO TÉCNICO

Este ponto é obrigatório para a arquitetura.

Quando o técnico registrar a aplicação de um produto durante uma visita:

1. Identificar o cliente;
2. Identificar o produto;
3. Registrar a quantidade aplicada;
4. Registrar a data;
5. Registrar o serviço relacionado;
6. Atualizar o estoque local do aplicativo Android;
7. Gerar a movimentação correspondente;
8. Enviar a movimentação ao AquaPlin Sistemas durante a sincronização;
9. Atualizar o estoque central após confirmação do recebimento.

Não descontar duas vezes o mesmo produto quando ocorrer sincronização.

Cada movimentação deverá possuir identificador único.

O sistema deverá impedir duplicidade mesmo que o técnico tente sincronizar várias vezes.

Não permitir que o estoque fique negativo silenciosamente. Caso a quantidade aplicada ultrapasse o saldo disponível, apresentar alerta e solicitar tratamento autorizado, preservando o registro da aplicação.

9.4 NOVAS COMPRAS

Quando ocorrer uma nova compra do mesmo produto, o estoque existente não poderá ser apagado.

Exemplo:

Produto: Cloro.

Estoque restante antes da compra: 2 kg.

Nova compra: 10 kg.

Novo estoque disponível: 12 kg.

O sistema deverá:
- Manter os 2 kg restantes;
- Acrescentar os 10 kg comprados;
- Registrar a nova compra;
- Preservar a compra anterior;
- Manter as movimentações de consumo;
- Atualizar os indicadores de estoque.

O sistema deverá manter controle de lotes ou entradas de compra, permitindo rastrear a origem e o consumo de cada entrada.

Preferencialmente, utilizar método FIFO para rastreamento do consumo, respeitando também a validade dos produtos quando informada.

9.5 HISTÓRICO DE COMPRAS E DURAÇÃO

Dentro da ficha do cliente, criar um histórico de compras.

Cada compra deverá apresentar:
- Data;
- Produtos comprados;
- Marca;
- Quantidade;
- Unidade;
- Valor, quando informado;
- Saldo anterior;
- Saldo após a compra;
- Observações.

Ao clicar em uma compra anterior, apresentar seus detalhes.

Calcular a duração do produto com base nas movimentações reais de consumo.

Apresentar uma informação como:

"Este produto durou X meses."

A duração deverá ser calculada a partir do histórico de entradas e consumo, não apenas pela diferença entre datas de compras quando houver reposições ou estoque remanescente.

Quando ainda não existir informação suficiente, apresentar "Duração ainda não determinada".

9.6 COMPARAÇÃO DE CONSUMO

Permitir comparar:
- Consumo do mês atual;
- Consumo do mês anterior;
- Consumo dos últimos três meses;
- Consumo dos últimos seis meses;
- Consumo anual.

Apresentar:
- Quantidade consumida;
- Diferença em quantidade;
- Percentual de aumento ou redução;
- Média de consumo.

Quando não houver dados suficientes, não apresentar comparações fictícias.

9.7 RELATÓRIO DE CONSUMO

Criar relatórios para identificar:

- Produtos mais consumidos;
- Produtos menos consumidos;
- Meses de maior consumo;
- Meses de menor consumo;
- Consumo médio mensal;
- Evolução do consumo;
- Produtos que precisam de reposição;
- Produtos com maior variação de consumo.

Apresentar gráficos e tabelas de fácil compreensão.

IMPORTANTE SOBRE PERMISSÕES:

As informações detalhadas de consumo, comparativos e relatórios de consumo deverão ficar disponíveis, nesta primeira etapa, somente para o ADMINISTRADOR.

O gestor e o técnico não deverão visualizar esses relatórios enquanto não houver autorização específica do administrador.

As permissões deverão ser configuráveis e preparadas para expansão futura.

==================================================
10. HISTÓRICO DENTRO DA FICHA DO CLIENTE
==================================================

O histórico deverá ser acessado dentro da ficha do cliente.

Criar abas independentes e organizadas.

Sugestão de abas:

1. Dados gerais;
2. Piscinas;
3. Equipamentos;
4. Estoque de produtos;
5. Compras de produtos;
6. Serviços realizados;
7. Serviços extras;
8. Manutenções;
9. Histórico de alterações;
10. Documentos e fotos.

10.1 HISTÓRICO DE SERVIÇOS

Registrar:
- Data;
- Tipo de serviço;
- Descrição;
- Equipamentos envolvidos;
- Produtos utilizados, quando aplicável;
- Materiais utilizados;
- Técnico responsável;
- Observações;
- Fotos;
- Situação do serviço.

Exemplos:
- Limpeza;
- Tratamento químico;
- Troca de areia do filtro;
- Manutenção do motor;
- Troca de bomba;
- Instalação de equipamento;
- Manutenção hidráulica;
- Manutenção elétrica;
- Limpeza da casa de máquinas.

Permitir acrescentar novos tipos de serviço.

10.2 HISTÓRICO DE MANUTENÇÃO DOS EQUIPAMENTOS

Cada equipamento deverá possuir histórico próprio.

Exemplo:

Motor da piscina:
- Data da instalação;
- Manutenções realizadas;
- Troca de peças;
- Reparos;
- Substituições;
- Observações;
- Fotos.

O histórico deverá permanecer associado ao equipamento mesmo quando ele for substituído ou retirado de funcionamento.

10.3 HISTÓRICO DE ALTERAÇÕES

Registrar alterações importantes no cadastro:
- Data;
- Usuário;
- Campo alterado;
- Informação anterior;
- Informação nova.

Não permitir que alterações apaguem o histórico anterior.

==================================================
11. USUÁRIOS, ACESSOS E PERMISSÕES
==================================================

O AquaPlin Sistemas será utilizado por diferentes funcionários.

Criar gerenciamento de usuários com acesso individual.

Perfis iniciais:

ADMINISTRADOR:
- Acesso total;
- Cadastro de usuários;
- Gerenciamento de permissões;
- Acesso a todos os cadastros;
- Acesso aos relatórios de consumo;
- Importação e atualização da base de produtos;
- Acesso aos registros e movimentações;
- Configurações gerais.

GESTOR:
- Acesso administrativo conforme autorização;
- Cadastro e consulta de clientes;
- Consulta de piscinas e equipamentos;
- Consulta de históricos;
- Gerenciamento das informações autorizadas;
- Sem acesso aos relatórios restritos de consumo, salvo autorização posterior.

TÉCNICO:
- Acesso pelo aplicativo Android;
- Consulta aos clientes autorizados;
- Consulta às piscinas e equipamentos;
- Consulta aos produtos necessários;
- Registro das aplicações;
- Atualização das informações técnicas autorizadas;
- Registro de serviços;
- Funcionamento offline;
- Sem acesso aos relatórios administrativos restritos.

As permissões deverão ser individuais e configuráveis.

Não depender apenas de esconder botões na interface.

As regras deverão ser aplicadas também na camada de dados e nas operações do sistema.

==================================================
12. SEGURANÇA E INTEGRIDADE DOS DADOS
==================================================

Implementar:

- Login individual;
- Senhas protegidas por hash seguro;
- Controle de sessões;
- Controle de permissões;
- Identificadores únicos;
- Validação dos dados;
- Histórico de alterações;
- Proteção contra duplicidade;
- Backup;
- Restauração;
- Tratamento de falhas;
- Proteção contra perda de informações.

Nenhuma operação de atualização deverá apagar registros históricos sem autorização.

Cadastros arquivados não deverão ser confundidos com registros excluídos.

As exclusões deverão respeitar os relacionamentos entre clientes, piscinas, equipamentos, compras e serviços.

==================================================
13. BANCO DE DADOS E ORGANIZAÇÃO
==================================================

Projetar uma estrutura de banco de dados relacional, organizada e preparada para expansão.

As entidades deverão possuir relacionamentos adequados.

Prever pelo menos:

- Usuários;
- Permissões;
- Clientes;
- Tipos de clientes;
- Temporadas;
- Endereços;
- Piscinas;
- Equipamentos;
- Categorias de equipamentos;
- Produtos;
- Categorias de produtos;
- Estoques dos clientes;
- Compras;
- Itens de compras;
- Lotes de produtos;
- Movimentações de estoque;
- Aplicações de produtos;
- Serviços;
- Tipos de serviços;
- Manutenções;
- Fotos e documentos;
- Histórico de alterações;
- Registros de sincronização.

Evitar duplicação de informações.

O produto deverá possuir um cadastro central, reutilizado pelos demais módulos.

As movimentações de estoque deverão ser armazenadas separadamente do saldo atual, permitindo reconstruir e conferir o estoque a partir do histórico.

Criar identificadores estáveis para os registros, especialmente para permitir sincronização offline.

Prever campos de data de criação, atualização e arquivamento, além da identificação do usuário responsável quando aplicável.

==================================================
14. INTEGRAÇÃO COM FUTUROS MÓDULOS
==================================================

O AquaPlin Sistemas será desenvolvido por partes.

Portanto, a arquitetura deverá prever integração futura com:

MÓDULO AGENDA DE SERVIÇOS:
- Agenda mensal;
- Visitas;
- Ordens de serviço;
- Técnicos responsáveis;
- Check-in e check-out;
- Status dos serviços.

MÓDULO ORÇAMENTOS:
- Orçamentos de limpeza;
- Manutenção;
- Serviços elétricos;
- Serviços hidráulicos;
- Instalações;
- Materiais;
- Equipamentos;
- Geração de PDF.

MÓDULO FINANCEIRO:
- Receitas;
- Despesas;
- Contas bancárias;
- Caixa;
- Mensalidades;
- Fornecedores;
- Funcionários;
- Relatórios financeiros.

MÓDULO TÉCNICO:
- Execução de serviços;
- Aplicação de produtos;
- Consumo de materiais;
- Registro de fotos;
- Parâmetros da água;
- Despesas de serviço.

MÓDULO RELATÓRIOS:
- Indicadores administrativos;
- Consumo de produtos;
- Histórico de clientes;
- Desempenho operacional;
- Relatórios gerenciais.

Esses módulos não deverão ser desenvolvidos nesta primeira etapa.

Entretanto, os dados e relacionamentos deverão ser planejados para permitir sua integração.

==================================================
15. DESIGN E EXPERIÊNCIA DO USUÁRIO
==================================================

O sistema deverá ter aparência profissional, moderna e organizada.

Não utilizar aparência de formulário genérico.

Referências de experiência:
- Word;
- Excel;
- Sistemas profissionais de gestão empresarial.

Características:
- Menu lateral ou superior bem organizado;
- Ícones intuitivos;
- Tipografia legível;
- Cores institucionais da AquaPlin;
- Tabelas organizadas;
- Campos alinhados;
- Formulários divididos por seções;
- Abas dentro das fichas;
- Botões de ação claros;
- Pesquisa rápida;
- Filtros;
- Ordenação;
- Paginação quando necessária;
- Mensagens de confirmação;
- Alertas de inconsistência;
- Indicadores visuais.

As telas deverão aproveitar bem o espaço disponível no computador.

No Android, adaptar os formulários para utilização com uma mão, sem campos pequenos ou menus difíceis de acessar.

Evitar excesso de menus e informações simultâneas.

O usuário deverá conseguir localizar rapidamente clientes, produtos, equipamentos e históricos.

**Complemento do Emerson (24/11/2026):** muito importante, a tela deve ser como apresentada no print
enviado ([`referencias/layout-referencia.png`](referencias/layout-referencia.png)), mas sem a imagem da
piscina, para ganhar espaço na tela do computador.

==================================================
16. REGRAS IMPORTANTES DE DESENVOLVIMENTO
==================================================

1. Não desenvolver funcionalidades fora do escopo desta primeira etapa sem necessidade arquitetural.

2. Não limitar o projeto aos exemplos apresentados. Proponha melhorias que façam sentido para a operação da AquaPlin.

3. Não criar funcionalidades fictícias apenas para preencher telas.

4. Não apresentar informações calculadas como se fossem dados reais medidos.

5. Não criar registros duplicados.

6. Não perder informações durante sincronizações.

7. Não apagar históricos ao atualizar estoques ou equipamentos.

8. Não permitir que o técnico acesse informações administrativas restritas.

9. Não criar cadastros separados de produtos para cada módulo.

10. Não comprometer a integração com os futuros módulos.

11. Não criar dependência desnecessária de serviços pagos.

12. Não substituir informações existentes sem autorização.

13. Não desenvolver uma solução provisória que precise ser descartada na próxima etapa.

14. Toda funcionalidade deverá ser efetivamente implementada e testada, não apenas representada visualmente.

==================================================
17. METODOLOGIA DE EXECUÇÃO
==================================================

Antes de começar a programar, execute as seguintes etapas:

FASE 1 — DIAGNÓSTICO

Analise:
- Estrutura do projeto;
- Tecnologias;
- Banco de dados;
- Organização das pastas;
- Componentes existentes;
- Dependências;
- Possibilidades de integração;
- Compatibilidade Windows e Android.

Se já existir código ou banco de dados, preserve o que for aproveitável.

Não recrie o projeto do zero sem demonstrar a necessidade.

FASE 2 — PLANEJAMENTO

Apresente:
- Arquitetura recomendada;
- Estrutura do banco de dados;
- Organização dos módulos;
- Fluxo de navegação;
- Estratégia de sincronização;
- Estratégia de segurança;
- Plano de implementação;
- Riscos técnicos identificados.

FASE 3 — DESENVOLVIMENTO

Implemente a primeira etapa progressivamente.

Ordem recomendada:

1. Estrutura principal do AquaPlin Sistemas;
2. Menu Cadastro;
3. Autenticação e permissões;
4. Cadastro de clientes;
5. Cadastro de piscinas;
6. Cálculo de volume;
7. Cadastro de equipamentos;
8. Cálculo de consumo elétrico;
9. Importação do banco de produtos;
10. Estoque dos clientes;
11. Movimentações e compras;
12. Histórico dentro da ficha do cliente;
13. Relatórios administrativos de consumo;
14. Estrutura de sincronização Android/Windows;
15. Testes e validações.

FASE 4 — TESTES

Realizar testes funcionais e de integridade.

Testar especialmente:

- Cadastro de cliente fixo;
- Cadastro de cliente temporário;
- Arquivamento e restauração de temporários;
- Cadastro de cliente avulso;
- Cálculos de piscinas;
- Cadastro de múltiplos motores;
- Cálculo de consumo elétrico;
- Importação de produtos;
- Compra de produtos;
- Aplicação de produtos;
- Atualização de estoque;
- Histórico de compras;
- Cálculo da duração dos produtos;
- Comparação de consumo;
- Permissões dos usuários;
- Sincronização repetida;
- Funcionamento offline;
- Ausência de duplicidade.

FASE 5 — DOCUMENTAÇÃO

Entregar:
- Arquitetura implementada;
- Estrutura do banco de dados;
- Relação das funcionalidades;
- Instruções de instalação Windows;
- Instruções de instalação Android;
- Instruções de backup e restauração;
- Procedimento de sincronização;
- Manual básico de utilização;
- Relação de pendências e melhorias futuras.

==================================================
18. CRITÉRIOS DE CONCLUSÃO DA PRIMEIRA ETAPA
==================================================

A primeira etapa somente poderá ser considerada concluída quando:

- O cadastro de clientes estiver funcional;
- Os três tipos de clientes estiverem implementados corretamente;
- O cadastro de piscinas estiver funcional;
- Os cálculos de volume estiverem corretos;
- O cadastro de equipamentos permitir múltiplos equipamentos;
- O consumo elétrico estiver calculando corretamente;
- O banco de produtos puder ser importado;
- O estoque dos clientes estiver funcionando;
- As compras e aplicações gerarem movimentações;
- O histórico de compras estiver preservado;
- O cálculo de duração dos produtos estiver implementado;
- Os relatórios de consumo estiverem restritos ao administrador;
- O histórico estiver organizado por abas na ficha do cliente;
- Os acessos estiverem protegidos por permissões;
- A estrutura permitir integração com os módulos futuros;
- Os testes de integridade e duplicidade forem aprovados.

Não declarar uma funcionalidade concluída apenas porque sua tela foi criada.

==================================================
19. DIRETRIZ FINAL
==================================================

O objetivo é construir o AquaPlin Sistemas como a central de administração e controle da AquaPlin Serviços em Piscinas.

O sistema deverá crescer progressivamente, recebendo novos módulos sem perder informações, sem duplicar cadastros e sem comprometer as funcionalidades anteriores.

Priorize:
- Confiabilidade;
- Precisão dos cálculos;
- Organização;
- Facilidade de utilização;
- Segurança;
- Preservação dos dados;
- Integração;
- Sincronização;
- Escalabilidade;
- Baixo custo de manutenção.

Pense sempre na utilização real do sistema dentro da empresa, tanto no computador do administrador quanto no celular do técnico.

Não economize na qualidade da arquitetura, na organização dos dados e na experiência de utilização.

IMPORTANTE:

Comece pela FASE 1 — DIAGNÓSTICO.

Antes de implementar, apresente sua análise técnica e o planejamento da primeira etapa.

Não pule diretamente para a programação.

Depois da aprovação do planejamento, prossiga com a implementação, mantendo o escopo e os critérios de conclusão estabelecidos neste documento.

==================================================
ANEXO — RECOMENDAÇÕES INCORPORADAS AO PROJETO
==================================================

| Item | Recomendação |
|---|---|
| Banco de produtos | Uma única base oficial compartilhada por todos os módulos |
| Estoque | Controle por movimentações, não apenas alteração de quantidade |
| Compras | Preservar todas as compras anteriores |
| Consumo | Descontar automaticamente os produtos aplicados pelo técnico |
| Sincronização | Identificador único para impedir lançamentos duplicados |
| Clientes temporários | Arquivar sem excluir e restaurar na próxima temporada |
| Equipamentos | Histórico individual de cada equipamento |
| Energia elétrica | Calcular consumo individual e total em kWh |
| Permissões | Restringir dados administrativos também no banco de dados |
| Expansão | Permitir adicionar módulos sem reconstruir o sistema |

**Decisão de arquitetura fundamental — estrutura futura do AquaPlin Sistemas:**

```
AquaPlin Sistemas
└── Central administrativa — Windows
    └── Banco de dados central
        ├── Gestão ............. Clientes, equipamentos, estoque e administração
        ├── Financeiro ......... Receitas, despesas, bancos e controle financeiro
        ├── Agenda e Orçamentos  Serviços, visitas, propostas e ordens de serviço
        └── Relatórios ......... Indicadores e informações gerenciais
    └── Sincronização de dados (internet ou conexão local, com funcionamento offline no Android)
        └── Aplicativo Técnico — Android: visitas, serviços, equipamentos, aplicações e atualização de estoque
```

- **Não** desenvolver cada módulo como um aplicativo independente com bancos de dados separados. A arquitetura
  deve compartilhar os mesmos cadastros e identificadores, mantendo os controles de acesso de cada módulo.
- O aplicativo Windows deve ser **realmente instalável e utilizável como programa de computador**, e não
  apenas uma página web aberta no navegador.
- Preservar este prompt como documento principal do projeto. Nas próximas etapas, os novos prompts deverão
  atualizar e complementar este documento, sem contradizer as decisões arquiteturais já estabelecidas.
