# Procedimento de sincronização

## Como funciona

- O **computador do escritório** é o centro. Ao abrir o programa, ele liga
  o servidor de sincronização na porta **47321**. O instalador libera essa
  porta no Firewall do Windows **só para este programa e só para aparelhos
  da rede local**.
- O **celular** guarda uma cópia dos dados que o técnico pode ver e
  trabalha **sem rede**: registrar serviço, aplicar produto, registrar
  manutenção e tirar fotos funcionam em qualquer lugar. Cada ação vai para
  uma **fila** dentro do celular.
- Ao tocar em **Sincronizar** no Wi-Fi do escritório:
  1. as fotos que o computador ainda não tem são enviadas;
  2. as ações da fila são enviadas, cada uma com seu identificador único;
  3. o computador aplica cada ação com as mesmas regras do programa (e
     confere as permissões do técnico de novo);
  4. o computador devolve os dados atualizados, que substituem a cópia do
     celular.
- Uma ação que já chegou ao computador **nunca é aplicada duas vezes**, mesmo
  que o celular a envie de novo (por exemplo, se a rede cair no meio).
- Se o computador **recusar** uma ação (exemplo: cliente arquivado no
  escritório), ela aparece no celular como "registro recusado", com o motivo.
- Tudo o que passa pelo Wi-Fi vai **cifrado** (AES-256-GCM) com uma chave
  própria de cada celular. Nada passa pela internet.
- O celular não recebe: valores de compra, mensalidades, senhas dos outros usuários,
  auditoria e backups. As **fotos que já estão no computador** não vão na
  sincronização comum: o celular baixa cada uma quando o técnico toca em
  *Ver foto* (e, se a opção estiver ligada, as dos clientes da agenda de
  hoje e amanhã — veja abaixo).
- Do Financeiro, o celular recebe **só as despesas que o próprio técnico
  lançou** (com a situação: aguardando, aprovada ou recusada), além das
  categorias. Contas, cartões, fornecedores e os lançamentos do escritório
  não vão para o celular. A despesa do técnico sobe com a foto do cupom
  (a foto vai primeiro); o número da despesa e o da OS são dados pelo
  computador.
- **Orçamentos** ficam **só no computador**; quando aprovado, a OS
  agendada vai para o celular como qualquer visita da Agenda.
- Extratos do banco e conciliações ficam **só no computador** (não vão
  para o celular). O **estoque da AquaPlin** (depósito, compras de
  fornecedor) também; produto entregue a um cliente aparece no celular no
  estoque daquele cliente (*Vindo do estoque da AquaPlin*). Quem pagou as
  compras dos clientes (e a despesa ligada) não vai para o celular.
- Da **Agenda**, o celular recebe as visitas agendadas e manda de volta
  **Cheguei** (`agenda.checkin`), a saída (`agenda.checkout`) e a
  **conclusão** com os produtos aplicados (`agenda.concluir`). Cada uma
  leva a hora em que foi feita no celular e é aplicada uma vez só. Agendar,
  reagendar, cancelar e gerar as visitas do mês são feitos só no computador.

## Conectar um celular (uma vez por celular)

1. No computador: **Configurações › Dispositivos e sincronização ›
   Conectar um celular**. Escolha o técnico e clique em **Gerar código**.
2. Anote o **endereço** (começa com 192.168…) e o **código** (ex.:
   `ABCDE-23456`). O código vale 15 minutos e só pode ser usado uma vez.
3. No celular, no Wi-Fi do escritório: abra o **AquaPlin Técnico**, digite
   o endereço e o código e toque em **Conectar**. O celular baixa os dados.
4. Entre com o **login** e a **senha** do técnico.

> Se o endereço mostrado não funcionar, confira no computador: tecla
> Windows → `cmd` → `ipconfig` → "Adaptador de Rede sem Fio Wi-Fi" →
> "Endereço IPv4".

## No dia a dia

- Trabalhe normalmente, com ou sem rede. O cartão no topo mostra quantos
  registros aguardam envio.
- No escritório, com o programa aberto no computador, toque em
  **Sincronizar**. A barra lateral e a barra de status do computador mostram
  a última sincronização.
- Técnico novo ou senha trocada no computador: na tela de entrada do
  celular, toque em **Atualizar dados do computador** antes de entrar.

## Desconectar um celular

Celular perdido, trocado ou técnico que saiu: no computador, em
Dispositivos e sincronização, clique em **Desconectar**. Ele não sincroniza
mais; o que já foi enviado continua guardado. Para usar de novo, conecte
outra vez com um código novo.

## Limites conhecidos

- Comunicação HTTP na rede local com cifra própria do aplicativo (não TLS).
- Desde a versão 0.26.0 (T5) o banco do celular é **cifrado** (veja
  abaixo). As fotos ficam na pasta privada do aplicativo, sem cifra
  própria; o celular deve ter bloqueio de tela.
- No celular não se edita, exclui ou cadastra clientes e tipos de serviço
  (isso é feito no escritório).

## Correções feitas no celular (T3, versão 0.24.0)

Operações novas: `servico.alterar`, `servico.corrigirAplicacao`,
`manutencao.alterar`, `estoque.corrigir`, `agua.alterar` e
`despesa.corrigir`. Cada uma leva a **versão** do registro que o celular
tinha (`versaoBase`). O PC aplica as operações na mesma ordem do celular,
então uma correção feita antes de enviar chega com a versão certa. Se o
escritório mudou o registro depois (a versão do PC é outra), a operação é
recusada com a mensagem "O escritório também alterou este registro" e o
celular recebe de volta o que está no PC. As aplicações de produto num
serviço têm ID fixo (`aplicacao/<serviço>/<ordem>`), igual no celular e no
PC, para que a correção encontre a mesma aplicação.

## Fotos antigas do computador no celular (T4, versão 0.25.0)

- Rota nova no PC: `GET /v1/arquivos/<hash>.<ext>` devolve a foto cifrada
  com a chave do celular. Só responde a celular pareado e só para arquivo
  que pertence a um anexo não excluído (senão, 404).
- O celular confere o conteúdo pelo hash antes de guardar. A foto fica na
  mesma pasta de anexos do celular e entra na lista "fotos baixadas"
  (configuração `fotos.baixadas`, com a data em que foi aberta pela última
  vez).
- **Limite de 300 MB**: passando disso, o celular apaga as fotos baixadas
  que foram abertas há mais tempo. Fotos tiradas no próprio celular nunca
  são apagadas por essa regra, e no computador nada é apagado.
- **Fotos da agenda**: ao sincronizar, o celular já baixa (até 60, as mais
  novas primeiro) as fotos dos clientes com serviço marcado para hoje e
  amanhã. Liga/desliga no menu ⋮ › *Fotos do escritório* (configuração
  `fotos.agenda`; ligada por padrão). Se a rede cair no meio, para sem erro
  e tenta de novo na próxima sincronização.

## Banco do celular cifrado (T5, versão 0.26.0)

- No Android o aplicativo usa o SQLite com cifra **SQLite3 Multiple
  Ciphers** (mesma ideia do SQLCipher), escolhido no `pubspec.yaml` do app
  (`hooks › user_defines › sqlite3 › source: android: sqlite3mc`). No PC
  continua o SQLite comum.
- A chave é aleatória (32 bytes), criada na primeira abertura e guardada no
  **cofre do Android** (Keystore, pelo `flutter_secure_storage`). Ela nunca
  vai para o PC nem para o banco.
- Ao abrir, `CifraBanco.preparar`:
  - banco que ainda não existe → nasce cifrado;
  - banco antigo sem cifra → é cifrado na hora (`PRAGMA rekey`), com uma
    cópia temporária que volta se algo falhar; nada da fila de envio se
    perde;
  - banco que não abre com a chave (ex.: chave perdida) → é posto de lado
    (`aquaplin.sqlite.ilegivel-<data>`) e o celular começa vazio: é só
    conectar de novo ao PC, que manda tudo outra vez;
  - aparelho sem a biblioteca com cifra → segue sem cifra, com aviso.
- O backup automático do Android foi desligado (`allowBackup="false"`):
  uma cópia restaurada em outro aparelho não teria a chave.
- O menu ⋮ do celular mostra "Dados do celular protegidos".

