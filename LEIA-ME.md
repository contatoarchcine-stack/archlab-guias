# Página de guias do ArchLab IA

Link fixo da bio (TikTok, YouTube e Instagram). Estilo "central de material" (referência: material.setteia.com) na paleta ArchCine. Cada vídeo tem um card com a capa do reel, a palavra, o título e o resumo; ao tocar, abre a página do guia com "Baixar o guia". O mais novo fica no topo.

- `index.html`: a página (paleta ArchCine e SF Pro, iguais aos guias).
- `guias.json`: a lista de guias (palavra, título, resumo, missões, páginas, data). A página se monta a partir dele.
- `guias/`: os PDFs. `capas/`: a 1ª página de cada PDF. `reels/`: a capa 3:4 de cada reel.
- `novo_guia.sh`: entra um guia novo em um comando.
- A página sempre abre na lista de guias (um link com `?g=` também cai na lista). Tocar num card abre a página do guia, com "Voltar para a central de guias" no topo.

## Guia novo (2 minutos)
1. O PDF precisa estar em `~/Claude/archlab-ia/guias/PALAVRA/Guia_PALAVRA_ArchLab.pdf`.
2. No Terminal:
   ```
   cd ~/Claude/archlab-ia/pagina-guias && ./novo_guia.sh PALAVRA "Título do card" "Resumo do que tem no guia."
   ```
3. O script copia o PDF, gera a capa do guia, acha a capa 3:4 do reel em `videos/*/capa*palavra*grade_3x4.png` (ou use o 4º argumento com o caminho), lê páginas e missões do PDF, põe o guia no topo e publica (quando o GitHub estiver ligado).

## E-mail opcional
No topo do `<script>` do `index.html`, preencha `FORM.action` (link do Google Forms terminado em `/formResponse`) e `FORM.campo` (`entry.NNNN` do campo de e-mail). Vazio = o bloco não aparece.

## Ver no Mac
`python3 -m http.server 3010` dentro desta pasta e abra http://localhost:3010.
