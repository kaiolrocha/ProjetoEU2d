"""Atualiza uma cópia do atlas de trabalho v1.1. Executar na raiz."""
import csv
import json
from pathlib import Path

base = Path("terreno")
here = base/"abc"
src = next(base.glob("*Atlas*v1.1.html"))
original = src.read_text("utf8")
mark = 'type="application/json">'
head, tail = original.split(mark,1)
payload, js = tail.split("</script>",1)
data = json.loads(payload)
records = json.loads((here/"fontes.json").read_text("utf8"))
rows = {r["ID"]: r for r in csv.DictReader((base/"inventario.csv").open(encoding="utf8"),delimiter=";")}
assert len(data["rows"])==len(rows)
for r in data["rows"]:
    if r["Família"] not in ("B","C"):
        continue
    key = r["ID"].replace("001T","001 Terra").replace("002T","002 Terra")
    m = records["items"][key]
    r.update(rows[key])
    r.update(ID=key.replace(" Terra","T"),art=True,actual=f'{m["native"]} × {m["native"]} px',
             format=m["format"]+" · "+m["mode"],file=m["original"],source=m["source"],dx=m["origin"][0])
    r["Física"] = "Núcleo estrutural separado · face compensada" if key[0]=="C" else "Miolo sem colisão própria"
    data["assets"][r["ID"]]=m["textures"]["4"].replace("res://","../projeto-eu2d/")

for p in sorted(here.glob("*.jpg"))+sorted((base/"familia_c").glob("*sheet*")):
    data["assets"][p.stem]=p.relative_to(base).as_posix()
    data["evidence"].append(dict(key=p.stem,title=p.stem.replace("_"," "),desc=(
        "Variante artística arquivada · fora da biblioteca" if "v01" in p.stem and "sheet" in p.stem
        else "Matriz corrigida · divisão em 1408 px" if "sheet" in p.stem else
        "Inspeção sobre fundo contrastante" if "silhuetas" in p.stem else "Godot 4.7.2 · ensaio experimental")))
for d in data["docs"]:
    if d["name"] in ["terreno/inventario.csv","terreno/README.md"]:
        d["text"]=Path(d["name"]).read_text("utf8")
for p in ["README.md","render.csv","fase.csv","alfa.csv","juntas.csv","interfaces.csv","fontes.json"]:
    data["docs"].insert(0,dict(name="terreno/abc/"+p,text=(here/p).read_text("utf8")))

head=head.replace("v1.1 · documento autônomo, sem internet · prévias derivadas; fontes preservadas no ZIP do projeto e no anexo complementar.","v1.2 · abra na pasta terreno com os recursos locais do projeto.")
js=js.replace("A + B","A + B + C").replace("r.Família==='A'?'Integrada'","r.art?'Integrada'").replace("r.Família==='A'?'ok'","r.art?'ok'")
js=js.replace("...pieces.filter(p=>p.id.startsWith('A'))","...pieces.filter(p=>p.id.startsWith('C')),...pieces.filter(p=>p.id.startsWith('A'))")
js=js.replace("ctx.drawImage(im,x,y,w,h)","ctx.drawImage(im,x-(r.dx||0)*u,y,w,h)")
js=js.replace("Prévia WebP otimizada para o atlas; arquivo fonte intacto.","Prévia derivada · matriz preservada.")
js=js.replace(">8</div><small>Integrados · Família A",">32</div><small>Integrados · A + B + C").replace(">118</div><small>Registros futuros · C a I",">106</div><small>Registros futuros · D a I")
start=js.index("<b>Prioridade atual:")
end=js.index("Família A aprovada",start)
js=js[:start]+'<b>O Despertar v02</b> · 24 recursos B/C integrados experimentalmente. Aprovação visual pendente. <a href="abc/README.md">Relatório</a> · <a href="abc/render.csv">Custo</a> · <a href="abc/juntas.csv">Juntas</a> · <a href="abc/interfaces.csv">Interfaces</a>. '+js[end:]
start=js.index("Próximos passos</h3>")
end=js.index("Composições e calços",start)
js=js[:start]+"Revisão em jogo</h3><p>Inspecionar silhuetas externas, juntas com B008, quinas provisórias e leitura do mirante. Consulte as capturas e pranchas em Testes e as medições na documentação. "+js[end:]
result=head+mark+json.dumps(data,ensure_ascii=False).replace("</","<\\/")+"</script>"+js
src.with_name(src.name.replace("v1.1","v1.2")).write_text(result,"utf8")
