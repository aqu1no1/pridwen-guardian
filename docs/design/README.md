# Pridwen Guardian — design system

Pridwen Guardian é a demonstração educacional de detecção de fraudes com Machine Learning do portfólio AI & Fintech. O nome vem de Pridwen, o escudo do rei Artur. O logo junta o escudo azul-marinho de borda prateada, a espada e um gráfico ascendente em azul vivo: **proteção + análise**. A interface segue essa linha: fundo claro, cabeçalho marinho, azul vivo nos dados e prata nos detalhes, com números em fonte mono e cantos quase retos.

## Princípios

1. **Vigilante, não alarmista.** O risco aparece com clareza, mas sem vermelho tomando a tela. Só o risco alto ganha cor forte, e mesmo assim em ponto, barra ou borda.
2. **Um score não é prova.** Toda tela que mostra predição deixa claro que o resultado apoia revisão humana e nunca bloqueia pagamento real.
3. **Números primeiro.** Métricas (precision, recall, F1, PR-AUC) em `IBM Plex Mono`, alinhadas, com rótulo e versão do modelo.

## Voz e conteúdo

- Interface em pt-BR; termos técnicos de ML podem ficar em inglês com tradução na primeira ocorrência ("revocação (*recall*)").
- Frases curtas e factuais: "Revisão humana sugerida", não "Fraude detectada!".
- Use `riskScore` / "escore de risco" a menos que o modelo esteja calibrado; nesse caso, "probabilidade de fraude".
- Toda demonstração com números leva o selo **Dados fictícios**.
- Nunca mostrar CPF, cartão, IP ou localização: o dataset (ULB) só tem `Time`, `Amount` e `V1`–`V28`.

## Cores (tiradas do logo)

| Token | Uso |
| --- | --- |
| `navy` | Marinho do escudo: barra superior, fundo do logo |
| `azure` | Azul vivo do gráfico do logo: barras, linhas, destaques (não texto pequeno no claro) |
| `action` + `on-action` | Botão primário, link, item ativo (versão de `azure` com contraste para texto) |
| `action-soft` | Seleção, linha destacada |
| `silver` | Prata da borda e da espada: detalhes decorativos, nunca texto |
| `surface` / `surface-raised` | Página / cards |
| `ink` / `ink-muted` | Texto principal / secundário |
| `risk-low` · `risk-medium` · `risk-high` | Escala de risco (ponto, barra, borda). Diferem em luminosidade, não só em matiz |
| `risk-high-soft` | Fundo do badge de risco alto, texto em `ink` |

Regra: o texto do badge de risco é sempre `ink`; a cor vem do ponto de 8px à esquerda e, no alto, também do fundo `risk-high-soft`. O rótulo diz "Baixo", "Médio" ou "Alto", então a informação não depende só da cor.

## Tipografia

- `Montserrat` 700 para display, h1 e h2: é geométrica como o letreiro "Pridwen" do logo.
- `IBM Plex Sans` para a interface (body, small, label).
- `IBM Plex Mono` para métricas e valores (`metric`, `data`): números tabulares, IDs de análise, versão do modelo.

## Espaço e forma

Grade de 4px (`space-1` a `space-8`). Cantos pequenos: `radius-sm` (3px) em badges e inputs, `radius-md` (6px) em botões e cards. Sem sombras: a separação vem de `line` (1px) e do contraste `surface` × `surface-raised`.

## Logo

PNG com fundo transparente:

- [`docs/assets/pridwen-guardian-logo.png`](../assets/pridwen-guardian-logo.png): logo completo (símbolo + "Pridwen Guardian"). Use em fundo claro ou neutro médio; o letreiro prateado some sobre `navy`.
- [`apps/web/src/assets/pridwen-guardian-mark.png`](../../apps/web/src/assets/pridwen-guardian-mark.png): só o escudo. Para cabeçalho, favicon e ícone do app; funciona em fundo claro e em `navy`.

Área de respiro mínima: metade da largura do escudo. Tamanho mínimo do escudo: 24px. Não recolorir, distorcer nem aplicar sombra.

## Iconografia

Ícones de traço 1.75px, 20px, cantos retos, em `currentColor`. Geometria simples, no mesmo vocabulário do escudo.

## Tokens

- [`tokens.json`](tokens.json): valores e uso de cada token, nos temas claro e escuro.
- [`apps/web/src/styles/tokens.css`](../../apps/web/src/styles/tokens.css): as mesmas variáveis usadas pela aplicação. O tema escuro é ativado com `data-theme="dark"` no `<html>`.

## Telas

[`telas/01-painel.png`](telas/01-painel.png) é a referência do painel. Todos os números da imagem são fictícios, inclusive as métricas do modelo.

## Pontos em aberto

| Tema | Design | Arquitetura | Decidir na issue |
| --- | --- | --- | --- |
| Níveis de risco | Baixo, Médio e Alto | `LOW` e `HIGH` | 08 |
| Nome do escore | `riskScore` | `fraud_score` | 01 |
| Status da revisão no histórico | "Aguardando revisão", "Revisada: legítima" | Fila de revisão fora do MVP | 24 |
| Latência e limiar no resultado | Exibidos | Ausentes da resposta da API | 11 |
