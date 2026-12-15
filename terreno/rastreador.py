"""Valida o catálogo e publica uma visão local sem dependências de rede."""
import csv
import json
import sys
from html import escape
from pathlib import Path
from PIL import Image

root=Path(__file__).parent
with (root/"inventario.csv").open(encoding="utf-8-sig") as f:
    head,*rows=csv.reader(f,delimiter=";")
assert len(set(r[0] for r in rows))==len(rows)
# Os gabaritos podem estar apenas no workspace de produção.
with_guides="--public" not in sys.argv and (root/"png/B1_mapa.png").exists()
guides={"A4"} if with_guides else set()
with (root/"familia_a/matriz.csv").open(encoding="utf-8") as f:
    matrix={r[0]:r[1:] for r in list(csv.reader(f,delimiter=";"))[1:]}
with (root/"familia_a/diagnostico.csv").open(encoding="utf-8") as f:
    sources={r["id"]:r for r in csv.DictReader(f,delimiter=";")}
body=[]
abc=json.loads((root/"abc/fontes.json").read_text("utf8"))
for r in rows:
    assert len(r)==len(head) and all(r), r
    assert r[0][0]==r[2] and int(r[3])==ord(r[2])-62
    g=r[11]
    if g not in ("—","A4 v2.1") and with_guides:
        guides.add(g)
        for suffix in ["","_mapa"]:
            with Image.open(root/f"png/{g}{suffix}.png") as im:
                im.verify()
                if suffix and r[4]!="Composição":
                    w,h=map(int,r[6].split("×"))
                    assert im.size==(4*w,4*h+(32 if g=="A4" else 0)),r
    cells=list(map(escape,r))
    if r[2] in ("B","C"):
        item=abc["items"][r[0]]
        urls={d:p.replace("res://","../projeto-eu2d/") for d,p in item["textures"].items()}
        cells[1]+=f'<br><a href="../{item["source"]}"><img loading="lazy" width="144" alt="{r[0]}" src="{urls["2"]}"></a>'
        cells[8]+="<br>"+" · ".join(f'<a href="{url}">{d} px/u</a>' for d,url in urls.items())
        cells[-1]+=f' · {item["format"]} {item["mode"]}'
        if "crop" in item:
            cells[-1]+=f' · <a href="../{item["crop"]}">Recorte nativo</a>'
    if g not in ("—","A4 v2.1") and with_guides:
        cells[11]=f'<a href="png/{g}.png">{g}</a> · <a href="png/{g}_mapa.png">mapa</a>'
    if g=="A4 v2.1":
        with Image.open(root/"a001/v21/A4_mapa.png") as im:
            assert im.size==(2048,2048)
        assert (root/"a001/v21/A4.svg").is_file()
        cells[11]='<a href="a001/v21/A4.svg">A4 v2.1</a> · <a href="a001/v21/A4_mapa.png">mapa</a> · <a href="a001/v21/README.md#interfaces">interfaces</a>'
    if r[2]=="A":
        key=r[0]
        info=sources[key]
        base="../projeto-eu2d/terrain/family_a"
        master="a001/v02" if key=="A001" else "familia_a/fontes"
        master+=f'/elyndor_{key.lower()}_surface_4x4_{r[7].split()[-1]}.png'
        assert (root/master).is_file()
        cells[1]+=f'<br><a href="{master}"><img width="144" alt="{key}" src="{base}/256/{key.lower()}.png"></a>'
        cells[8]+="<br>"+" · ".join(f'<a href="{base}/{w}/{key.lower()}.png">{w}</a>' for w in (256,512,1024))
        cells[10]+='<br>Direita A001–008<br><code>'+" ".join(matrix[key])+'</code><br><a href="familia_a/evidencias/interfaces.png">Juntas</a>'
        cells[-1]+=f' Alfa residual em {info["residuos"]} px do núcleo da fonte. <a href="{base}/catalog.gd">Ficha</a> · <a href="{base}/SurfaceMap.tscn">Mapa</a>'
    if r[0]=="A001":
        cells[-1]+=' <a href="a001/v21/README.md">Relatório</a> · <a href="a001/v21/quatro.png">Montagem</a>'
    body.append('<tr>'+''.join('<td>'+v+'</td>' for v in cells)+'</tr>')
if with_guides:
    assert {p.name[:-9] for p in (root/"png").glob("*_mapa.png")}==guides
page="""<!doctype html><html lang="pt-BR"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Elyndor · Inventário de terreno</title>
<style>
body{margin:3vw;background:#10242b;color:#eff6ed;font:16px system-ui}h1{margin:6px 0}
a,small,output{color:#93e5cb}input,select,button{padding:9px;border:0;border-radius:5px;margin:4px;font:inherit}
section{overflow:auto;max-height:65vh;margin-top:12px}table{border-spacing:0;font-size:14px}
th,td{text-align:left;padding:12px;min-width:102px;max-width:260px;border-bottom:1px solid #355359;background:#19353d}
th{position:sticky;top:0;background:#346358;z-index:2}td:first-child,th:first-child{position:sticky;left:0;min-width:52px;color:#ffdb89}
th:first-child{z-index:3}tr:hover td{background:#24545b}td:nth-child(2),td:last-child{min-width:190px}
</style><small>PROJETO EU2D &nbsp; / &nbsp; PRODUÇÃO AMBIENTAL</small>
<h1>Terreno natural de Elyndor</h1>
<p><a href="abc/README.md">Lotes 04 e 05 · O Despertar</a> ·
<a href="abc/fontes.json">32 fichas</a> · <a href="abc/juntas.csv">B/B e C/C</a> ·
<a href="abc/interfaces.csv">A/B e B/C</a> · <a href="abc/silhuetas.jpg">Inspeção de alfa</a> ·
<a href="familia_c/elyndor_c007_c008_wall_sheet_v01.png">Variante arquivada</a> ·
<a href="abc/render.csv">Desempenho</a></p>
<details><summary>Godot · laboratório e fase experimental · aprovação visual pendente</summary>GALERIA_ABC</details>
<p><a href="a001/v21/README.md">A001 v2.1</a> · Arte v02 aprovada · 512 px provisório · Biblioteca integrada · Família A aprovada · Linear sem mipmaps · <a href="a001/v02/README.md">v2.0</a> · <a href="a001/README.md">v1.0</a></p>
<p><a href="familia_a/README.md">Família A v1.0</a> · <a href="../projeto-eu2d/tests/family_a/FamilyA.tscn">Laboratório F6</a> · <a href="familia_a/juntas.csv">64 pares</a> · A aprovada pelo usuário · T técnica pendente de revisão visual · R ressalva · O orientação não recomendada. Clique na prévia para abrir a matriz.</p>
<p>Perfis candidatos por lote. Suporte existente indica a mecânica disponível. Cada montagem ainda passa por revisão.</p>
<p><a href="inventario.csv">Fonte CSV</a> · <a href="a001/v21/execucao.txt">Testes da A001</a></p>
<details><summary>Referências do workspace local</summary>
<p>Os links da coluna Gabarito usam a pasta local png da preparação ambiental.</p>
<p><a href="README.md">Plano</a> <a href="png/A4_dupla.png">Prancha A4 histórica</a> <a href="RAMPAS.md">Parecer</a></p></details>
<input type="search" id="q" placeholder="Nome, ID ou estado" aria-label="Buscar"><select id="fam" aria-label="Família"><option value="">Todas as famílias</option></select>
<select id="phys" aria-label="Física"><option value="">Toda a física</option></select>
<button id="clear">Limpar</button> <output aria-live="polite"></output>
<section><table><thead><tr>"""+''.join('<th>'+escape(v)+'</th>' for v in head)+"""</tr></thead>
<tbody>"""+'\n'.join(body)+"""</tbody></table></section>
<script>
const rows=[...document.querySelectorAll('tbody tr')], get=id=>document.getElementById(id);
const norm=s=>s.normalize('NFD').replace(/[\\u0300-\\u036f]/g,'').toLowerCase();
for (const [id,i] of [['fam',2],['phys',13]]) {
 for(const value of new Set(rows.map(r=>r.cells[i].textContent))) get(id).add(new Option(value,value));
}
function update(){
 let n=0;
 for (const r of rows){
 r.hidden=!!((get('fam').value && get('fam').value!==r.cells[2].textContent) ||
 (get('phys').value && get('phys').value!==r.cells[13].textContent) ||
 !norm([...r.cells].map(c=>c.textContent).join(' ')).includes(norm(get('q').value)));
 if(!r.hidden)n++;
 }
 document.querySelector('output').textContent=n+' de '+rows.length;
}
document.addEventListener('input',update);
get('clear').onclick=()=>{for(const id of ['q','fam','phys'])get(id).value='';update()};
update();
</script></html>"""
page=page.replace("GALERIA_ABC","".join(f'<a href="abc/{p.name}"><img width="300" loading="lazy" alt="{p.stem}" src="abc/{p.name}"></a>' for p in sorted((root/"abc").glob("*.jpg")) if p.stem!="silhuetas"))
for path in ["README.md","png/A4_dupla.png","RAMPAS.md"]:
    if not (root/path).exists() or ("--public" in sys.argv and path!="README.md"):
        import re
        page=re.sub('<a href="'+re.escape(path)+'">[^<]+</a>', '', page)
(root/"environment_tracker.html").write_text(page,encoding="utf-8")
print(len(rows),"itens,",len(guides),"perfis verificados")
