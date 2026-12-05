#!/bin/zsh
# Uso: ./novo_guia.sh PALAVRA "Título do card" "Resumo do que tem no guia." [capa_do_reel.png]
# Copia o PDF de ~/Claude/archlab-ia/guias/PALAVRA, gera as capas, põe o guia no topo e publica (se o git estiver ligado).
set -e
cd "${0:A:h}"
K=${(U)1}; T="$2"; R="$3"; C="$4"
[[ -z "$K" || -z "$T" || -z "$R" ]] && { echo 'Uso: ./novo_guia.sh PALAVRA "Título" "Resumo." [capa_do_reel.png]'; exit 1; }
SRC=~/Claude/archlab-ia/guias/$K/Guia_${K}_ArchLab.pdf
[[ -f "$SRC" ]] || { echo "Não achei $SRC"; exit 1; }
cp "$SRC" guias/
TMP=$(mktemp -d)
# capa do PDF (1ª página)
sips -s format png "guias/Guia_${K}_ArchLab.pdf" --out "$TMP/c.png" >/dev/null
sips -Z 640 -s format jpeg -s formatOptions 78 "$TMP/c.png" --out "capas/$K.jpg" >/dev/null
# capa do reel 3:4: a informada, ou a *_grade_3x4.png da pasta do vídeo, ou a capa do PDF
if [[ -z "$C" ]]; then
  C=$(ls -t ~/Claude/archlab-ia/videos/*/capa*${(L)K}*grade_3x4.png 2>/dev/null | head -1)
fi
if [[ -n "$C" && -f "$C" ]]; then
  sips -Z 800 -s format jpeg -s formatOptions 80 "$C" --out "reels/$K.jpg" >/dev/null
else
  echo "Aviso: não achei a capa do reel; usei a capa do PDF."; cp "capas/$K.jpg" "reels/$K.jpg"
fi
# páginas e missões, lidas do PDF
cat > "$TMP/i.swift" <<'SW'
import PDFKit
let d = PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1]))!
let t = d.page(at: 0)?.string ?? ""
let m = t.range(of: "[0-9]+ MISS", options: .regularExpression).map { String(t[$0]).components(separatedBy: " ")[0] } ?? "0"
print("\(d.pageCount) \(m)")
SW
read P M <<< "$(swift "$TMP/i.swift" "guias/Guia_${K}_ArchLab.pdf" 2>/dev/null || echo '0 0')"
python3 - "$K" "$T" "$R" "$M" "$P" <<'PY'
import json,sys,datetime
k,t,r,m,p=sys.argv[1:]
d=[g for g in json.load(open('guias.json')) if g['palavra']!=k]
d.insert(0,{"palavra":k,"titulo":t,"resumo":r,"missoes":int(m),"paginas":int(p),"data":datetime.date.today().isoformat()})
open('guias.json','w').write('[\n'+',\n'.join('  '+json.dumps(g,ensure_ascii=False) for g in d)+'\n]\n')
PY
echo "Guia $K entrou no topo ($P páginas, $M missões)."
if git rev-parse --git-dir >/dev/null 2>&1 && git remote | grep -q .; then
  git add guias.json "guias/Guia_${K}_ArchLab.pdf" "capas/$K.jpg" "reels/$K.jpg"
  git commit -qm "Guia $K" && git push -q && echo "Publicado. Em 1 ou 2 minutos aparece no site."
else
  echo "Git não ligado ainda: a página foi atualizada só aqui no Mac."
fi
