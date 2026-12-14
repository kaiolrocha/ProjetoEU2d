"""Valida o catálogo e publica uma visão local sem dependências de rede."""
import csv
from html import escape
from pathlib import Path
from PIL import Image

root=Path(__file__).parent
with (root/"inventario.csv").open(encoding="utf-8-sig") as f:
    head,*rows=csv.reader(f,delimiter=";")
assert len(set(r[0] for r in rows))==len(rows)
# Os gabaritos podem estar apenas no workspace de produção.
with_guides=(root/"png/B1_mapa.png").exists()
guides=set()
body=[]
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
    if g not in ("—","A4 v2.1") and with_guides:
        cells[11]=f'<a href="png/{g}.png">{g}</a> · <a href="png/{g}_mapa.png">mapa</a>'
    if g=="A4 v2.1":
        with Image.open(root/"a001/v21/A4_mapa.png") as im:
            assert im.size==(2048,2048)
        assert (root/"a001/v21/A4.svg").is_file()
        cells[11]='<a href="a001/v21/A4.svg">A4 v2.1</a> · <a href="a001/v21/A4_mapa.png">mapa</a> · <a href="a001/v21/README.md#interfaces">interfaces</a>'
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
<p><a href="a001/v21/README.md">A001 v2.1</a> · Arte v02 aprovada · 512 px provisório · Montagem e integração pendentes · <a href="a001/v02/README.md">v2.0</a> · <a href="a001/README.md">v1.0</a></p>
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
for path in ["README.md","png/A4_dupla.png","RAMPAS.md"]:
    if not (root/path).exists():
        import re
        page=re.sub('<a href="'+re.escape(path)+'">[^<]+</a>', '', page)
(root/"environment_tracker.html").write_text(page,encoding="utf-8")
print(len(rows),"itens,",len(guides),"perfis verificados")
