# Pipeline de vídeo STSA (gratuito)

Lógica absorvida do OpenMontage (AGPL-3.0, lida só como referência, nenhum código copiado) e reimplementada com ferramentas nossas: ffmpeg, imagens com créditos gratuitos, áudio real do Humberto, Bach (domínio público).

## Fluxo de 7 etapas (cada vídeo passa por todas)
1. Pesquisa: 15 a 25 buscas (YouTube, fóruns, notícias, fontes oficiais). Saída: dados com fonte (URL), 5 perguntas reais do público, 3 ângulos diferentes. Sem fonte, não entra.
2. Proposta: 2 ou 3 conceitos com custo estimado (sempre R$ 0). Humberto aprova o conceito antes de gerar qualquer recurso.
3. Roteiro: gancho nos 5 primeiros segundos, 1 ideia por cena, fecho com a oferta de 20% (WhatsApp). Revisão das bancas (Jurídica etc.) via main.
4. Plano de cenas: tabela cena, tempo, imagem, texto em tela, áudio. Cada cena tem prompt de imagem e legenda.
5. Recursos: imagens (créditos gratuitos), cartela da marca, áudio real dele, música Bach 0,26 sem fala e 0,18 sob a voz. Banco livre de vídeo/imagem para B-roll: Pexels, Wikimedia Commons, Archive.org, NASA (conferir licença de cada item).
6. Edição: pipeline/kenburns.sh (imagens viram vídeo com zoom lento, sem parecer slide parado) e pipeline/montar.sh (cortes, legenda queimada, loudnorm, música, cartela final).
7. Revisão e entrega: pipeline/qa_video.sh (duração, resolução, volume LUFS, silêncios, 6 quadros para olhar). Só depois vai ao main para a revisão final dele. Nada sobe no YouTube sem ela.

## Portões de qualidade (regras tiradas da ideia, não do código)
- Nunca entregar vídeo que pareça slideshow parado: toda imagem tem movimento, corte a cada 3 a 6 s.
- Validar o plano antes de renderizar (cenas sem imagem, tempo somado diferente do áudio).
- Autoconferir o render antes de entregar (qa_video.sh) e olhar os quadros.
- Teto de gasto zero: se uma etapa exigir custo, para e pergunta ao main com o valor exato.
- Resultado de cada etapa salvo em arquivo (checkpoint) para retomar sem refazer.
- Voz: só a gravação real dele. Nunca sintetizada.

## Pipelines que passamos a ter (equivalentes)
- Explicador animado (imagens + Ken Burns + narração dele + Bach): kenburns.sh + montar.sh.
- Talking head / avatar: foto + áudio dele (Kling/Pippit, com marca d'água nos planos grátis) + montar.sh com legenda.
- Clipes curtos a partir de um vídeo longo dele: montar.sh com cortes CLIPE:INICIO:FIM e legenda.
- Legendas e tradução: SRT queimado (montar.sh SRT=...).
Lacunas: B-roll indexado por IA (busca semântica de vídeo livre) não implementado; dublagem em outros idiomas exigiria voz sintética, proibida.
