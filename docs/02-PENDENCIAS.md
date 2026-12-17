# Pendências para atualizações futuras

Pedidos do Emerson guardados para incluir depois, da melhor maneira, numa
próxima atualização do aplicativo. Este arquivo complementa o
`00-DOCUMENTO-PRINCIPAL.md` e o `01-DIAGNOSTICO-E-PLANEJAMENTO.md`.

| # | Pendência | Origem | Situação |
|---|-----------|--------|----------|
| 1 | Relatório de consumo com **vários produtos no mesmo gráfico** (só produtos da mesma unidade, ex.: kg com kg) | Revisão da Entrega 9 | Aguardando |
| 2 | Incluir a pasta `anexos` (fotos e documentos) no **backup** | Entrega 8 | Aguardando |
| 3 | **Estoque da empresa** (depósito da AquaPlin), além do estoque na casa do cliente | Revisão da Entrega 7 | **Feito** na F6 (versão 0.19.0): Produtos › Estoque da AquaPlin e compras |
| 4 | **Código de recuperação** da senha do administrador | Revisão da Entrega 4 | Aguardando pedido do Emerson |

## Melhorias técnicas sugeridas

| # | Melhoria | Por quê |
|---|---|---|
| 5 | Cifrar o banco do celular (SQLCipher) | Proteção extra se o celular for perdido |
| 6 | Sincronização com TLS (certificado do PC) | Hoje a cifra é do próprio aplicativo (AES-256-GCM) |
| 7 | Ver no celular as fotos que estão no computador (sob demanda) | Hoje só as fotos tiradas no próprio celular aparecem nele |
| 8 | Editar no celular um serviço ainda não sincronizado | Hoje só no computador |
| 9 | Assinatura digital do instalador Windows | Evita o aviso do SmartScreen (certificado pago) |
| 10 | Atualizações de dependências (setup-java v5, Flutter) | Avisos de versões antigas no GitHub Actions |

## Limites conhecidos do aplicativo do técnico (Entrega 10)

- No celular o técnico **registra** serviços, manutenções, aplicações de
  produto e fotos. Editar ou excluir registros, criar tipos de serviço e
  cadastrar clientes continuam só no computador do escritório.
- As fotos tiradas no celular vão para o computador. As fotos que já estão no
  computador **não** são copiadas para o celular (para não lotar a memória);
  no celular aparece "guardado no computador do escritório".
- A sincronização acontece só pelo Wi-Fi do escritório, com o programa aberto
  no computador. Os dados vão cifrados com uma chave própria de cada celular
  (AES-256-GCM); não passam pela internet.
