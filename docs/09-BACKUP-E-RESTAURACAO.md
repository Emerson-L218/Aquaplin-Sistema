# Backup e restauração

Tela: **Configurações › Backup e restauração** (fazer backup: administrador
e gestor; restaurar: só administrador).

## Onde ficam os dados

`%APPDATA%\AquaPlin Servicos em Piscinas\AquaPlin Sistemas\`

| Item | O que é |
|---|---|
| `aquaplin.sqlite` | o banco de dados (todos os cadastros e históricos) |
| `backups\` | cópias de segurança do banco |
| `anexos\` | fotos e documentos anexados |

Atualizar ou desinstalar o programa **não apaga** essa pasta.

## Backup automático

- Ao abrir o programa, se o último backup tiver mais de 24 horas, ele faz um
  novo automaticamente e confere se a cópia abre sem erro.
- Ficam guardados: 1 por dia (últimos 7 dias), 1 por semana (4 semanas) e
  1 por mês (12 meses). Os mais antigos são apagados sozinhos.
- Antes de cada atualização que muda a estrutura do banco, uma cópia extra
  é guardada (`pre-migracao-…`; as 5 mais recentes).

## Cópia fora do computador (recomendado)

Em **Cópia extra**, escolha uma pasta de pen drive, OneDrive ou Google
Drive. Cada backup passa a ser copiado também para lá. Se o computador
estragar, os dados continuam salvos.

## Backup manual

Clique em **Fazer backup agora** (por exemplo, antes de mudanças grandes).

## Restaurar

1. Em **Backups disponíveis**, clique em **Restaurar** na cópia desejada (ou
   **Restaurar de outro arquivo…** para uma cópia do pen drive).
2. O programa confere se o arquivo está íntegro e se é de uma versão
   compatível, e pede confirmação.
3. Antes de substituir, o banco atual é guardado como
   `antes-restauracao-…` — nada é perdido.
4. O programa fecha. Abra de novo para continuar.

## Atenção

- A pasta `anexos\` (fotos e documentos) **ainda não entra no backup**
  (pendência nº 2). Até lá, inclua essa pasta na cópia do OneDrive/pen drive
  manualmente.
- Os celulares não precisam de backup: tudo o que eles enviam fica no
  computador. O que ainda não foi sincronizado fica só no celular — sincronize
  com frequência.
