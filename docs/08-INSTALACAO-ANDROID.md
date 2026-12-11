# Instalação no Android (celular do técnico)

## Baixar e instalar

1. No celular, abra a página de versões do projeto no GitHub (aba
   **Releases**) e baixe `AquaPlin-Tecnico-<versão>.apk`
   (ou baixe no computador e passe para o celular por cabo/WhatsApp).
2. Toque no arquivo baixado. Se o Android pedir, permita **instalar apps
   desta fonte** (Configurações › Apps › acesso especial › Instalar apps
   desconhecidos).
3. Toque em **Instalar**.

## Atualizar

**Pelo próprio app (a partir da versão 0.13.1):** quando o computador do
escritório tiver uma versão nova, ao tocar em **Sincronizar** aparece
"Nova versão do app" com o botão **Atualizar app**. O celular baixa a
versão do computador pelo Wi-Fi (sem internet) e o Android mostra a tela
"Atualizar". Na primeira vez, o Android pede para permitir que o AquaPlin
instale atualizações: ligue a opção, volte e toque de novo.

**Manualmente:** Instale o APK novo por cima: os dados do celular são mantidos. O aplicativo
é assinado sempre com a mesma chave da AquaPlin; por isso o Android aceita a
atualização.

> Só na primeira vez que trocou da versão de testes para a assinada (dez/2026)
> foi preciso desinstalar e instalar de novo.

## Primeiro uso

Veja `10-SINCRONIZACAO.md` › "Conectar um celular".

## A chave de assinatura

O arquivo `aquaplin-tecnico.jks` e as senhas ficam **fora do repositório**,
guardados pela AquaPlin e cadastrados como segredos do GitHub
(`AQUAPLIN_KEYSTORE_BASE64`, `AQUAPLIN_KEYSTORE_PASSWORD`,
`AQUAPLIN_KEY_ALIAS`, `AQUAPLIN_KEY_PASSWORD`). Sem essa chave não é
possível publicar atualizações que instalem por cima — guarde uma cópia em
local seguro.
