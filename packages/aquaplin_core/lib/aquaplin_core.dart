/// Núcleo do AquaPlin Sistemas.
///
/// Única porta de acesso ao banco de dados, compartilhada pelo programa do
/// Windows e pelo aplicativo Android do técnico.
library;

export 'src/agenda/servico_agenda.dart';
export 'src/atualizacao/servico_atualizacao.dart';
export 'src/auditoria/servico_auditoria.dart';
export 'src/backup/servico_backup.dart';
export 'src/banco/banco.dart';
export 'src/banco/tabelas.dart';
export 'src/banco/tabelas_clientes.dart';
export 'src/banco/tabelas_equipamentos.dart';
export 'src/banco/tabelas_piscinas.dart';
export 'src/banco/tabelas_estoque.dart';
export 'src/banco/tabelas_financeiro.dart';
export 'src/banco/tabelas_produtos.dart';
export 'src/banco/tabelas_servicos.dart';
export 'src/clientes/cep.dart';
export 'src/clientes/cnpj.dart';
export 'src/clientes/sugestoes.dart';
export 'src/clientes/importacao_clientes.dart';
export 'src/clientes/servico_clientes.dart';
export 'src/clientes/validacoes.dart';
export 'src/equipamentos/consumo.dart';
export 'src/equipamentos/servico_equipamentos.dart';
export 'src/financeiro/calculos_financeiros.dart';
export 'src/financeiro/catalogo_financeiro.dart';
export 'src/financeiro/leitor_cupom.dart';
export 'src/financeiro/leitor_extrato.dart';
export 'src/financeiro/leitor_nfe.dart';
export 'src/financeiro/servico_financeiro.dart';
export 'src/financeiro/servico_fornecedores.dart';
export 'src/ids.dart';
export 'src/modulos/registro_modulos.dart';
export 'src/orcamentos/pdf_orcamento.dart';
export 'src/orcamentos/servico_orcamentos.dart';
export 'src/piscinas/calculo_volume.dart';
export 'src/piscinas/servico_piscinas.dart';
export 'src/produtos/leitor_xlsx.dart';
export 'src/estoque/servico_estoque.dart';
export 'src/produtos/servico_produtos.dart';
export 'src/servicos/servico_anexos.dart';
export 'src/relatorios/servico_relatorios.dart';
export 'src/servicos/servico_atendimentos.dart';
export 'src/servicos/tipos_servico.dart';
export 'src/seguranca/permissoes.dart';
export 'src/seguranca/senhas.dart';
export 'src/seguranca/servico_autenticacao.dart';
export 'src/seguranca/servico_permissoes.dart';
export 'src/seguranca/servico_usuarios.dart';
export 'src/sincronizacao/cifra.dart';
export 'src/sincronizacao/cliente_sincronizacao.dart';
export 'src/sincronizacao/foto_banco.dart';
export 'src/sincronizacao/operacoes.dart';
export 'src/sincronizacao/servidor_http.dart';
export 'src/sincronizacao/sincronizacao_central.dart';
export 'src/versao.dart';
