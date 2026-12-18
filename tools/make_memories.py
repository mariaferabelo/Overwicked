"""Gera os recursos .tres das memórias (easter eggs) do Over Wicked."""
def v(x):
    if isinstance(x, bool): return "true" if x else "false"
    if isinstance(x, (int, float)): return repr(float(x)) if isinstance(x, float) else str(x)
    if isinstance(x, str): return '"%s"' % x.replace("\\","\\\\").replace('"','\\"')
    if isinstance(x, tuple) and x[0]=="C": return "Color(%s)" % ", ".join(str(a) for a in x[1:])
    if isinstance(x, tuple) and x[0]=="V": return "Vector2(%s, %s)" % (x[1], x[2])
    if isinstance(x, list): return "[" + ", ".join(v(a) for a in x) + "]"
    raise ValueError(x)
C=lambda r,g,b: ("C",r,g,b,1)
V=lambda x,y: ("V",x,y)
Z0=V(0,0)
def fr(**k): return k
def dump(id,title,hint,frames,music="memoria_pad",finale=False):
    out='[gd_resource type="Resource" script_class="MemoryData" load_steps=2 format=3]\n\n[ext_resource type="Script" path="res://scripts/data/memory_data.gd" id="1_memory"]\n\n[resource]\nscript = ExtResource("1_memory")\n'
    out+=f'id = {v(id)}\ntitle = {v(title)}\nhint = {v(hint)}\nmusic = {v(music)}\nfinale = {v(finale)}\nframes = Array[Dictionary]([\n'
    out+=",\n".join("{" + ", ".join(f'{v(k)}: {v(val)}' for k,val in f.items()) + "}" for f in frames)
    out+="\n])\n"
    open(f"resources/memories/{id}.tres","w").write(out)

WARM=C(1.06,0.98,0.94); COOL=C(0.92,0.97,1.08); PINK=C(1.05,0.96,1.04)
SN=V(0.5,0.1)
# ---------------- Fase 1
dump("memoria_lily","Um jardim, há muito tempo","Pedido especial da Fase 1",[
 fr(art="shop",tint=C(1,0.55,0.8),text="O vapor do caldeirão sobe... e o mundo ao redor fica em silêncio.",hold=3.2,zoom=[1.0,1.14],pan=[Z0,SN],grade=PINK,sfx=[[0.3,"mem_shimmer",-8]]),
 fr(art="garden",trans="flash",text="Uma lembrança. Um jardim de infância, onde tudo ainda era simples.",hold=3.2,zoom=[1.0,1.08],pan=[V(-0.3,0),V(0.3,0)],grade=WARM,sfx=[[0.2,"mem_wind",-10]]),
 fr(art="garden",boy=True,boy_enter=True,text="Severus, ainda menino, espera sozinho debaixo da árvore.",hold=3.0,zoom=[1.1,1.4],pan=[V(-0.5,0.3),V(-0.7,0.4)],grade=WARM),
 fr(art="garden",boy=True,lily=True,trans="cut",text="Uma menina de cabelos ruivos se aproxima, sorrindo como quem já o conhece.",hold=3.6,zoom=[1.0,1.18],pan=[V(0.1,0.2),V(-0.2,0.3)],grade=WARM,sfx=[[2.6,"mem_chime",-8]]),
 fr(art="garden",boy=True,lily=True,flower=True,t0=3.5,trans="cut",text="Na palma da mão dela, uma flor se abre. É a primeira magia que ele vê de perto.",hold=5.8,zoom=[1.3,1.6],pan=[V(-0.2,0.4),V(0.0,0.45)],grade=WARM,sfx=[[0.6,"mem_shimmer",-6],[3.2,"mem_chime",-6]]),
 fr(art="shop",tint=C(1,0.55,0.8),text="Por um instante, o professor quase sorri. Só por um instante.",hold=4.4,zoom=[1.1,1.3],pan=[V(0.4,0.1),V(0.6,0.0)],grade=PINK,sfx=[[0.4,"mem_chime",-8]]),
])
# ---------------- Fase 2
dump("memoria_livro","Margens do Livro","Pedido especial da Fase 2",[
 fr(art="shop",tint=C(0.4,1.0,0.4),text="O professor guarda um velho livro de Poções. As margens estão cheias de rabiscos.",hold=3.4,zoom=[1.0,1.12],pan=[Z0,SN]),
 fr(art="book",open=False,trans="flash",text="Há muitos anos, um garoto de cabelos escuros o abriu pela primeira vez.",hold=3.4,zoom=[1.0,1.08],grade=WARM,sfx=[[0.3,"mem_page",-6]]),
 fr(art="book",open=True,text="Ele não se contentava em seguir a receita. Corrigia, riscava, reinventava, margem por margem.",hold=5.0,zoom=[1.0,1.14],pan=[V(-0.1,0),V(0.15,0.1)],grade=WARM,sfx=[[0.7,"mem_page",-4],[2.0,"mem_quill",-6]]),
 fr(art="book",open=True,full=True,inscription=True,t0=2.0,trans="cut",text="Ideias mais seguras. Traços mais elegantes. Uma assinatura que ninguém ainda conhecia.",hold=4.8,zoom=[1.1,1.3],pan=[V(-0.3,0),V(-0.4,-0.1)],grade=WARM,sfx=[[0.6,"mem_quill",-6],[4.0,"mem_chime",-8]]),
 fr(art="shop",tint=C(0.4,1.0,0.4),text="Algumas ideias brilhantes nunca saem das margens. Mas continuam vivas, nas mãos de quem aprende.",hold=4.6,zoom=[1.1,1.3],pan=[V(0.4,0.1),V(0.6,0.0)]),
])
# ---------------- Fase 3
dump("memoria_corca","A Corça de Prata","Pedido especial da Fase 3",[
 fr(art="shop",tint=C(0.7,0.85,1.0),silver=True,text="A fumaça do caldeirão fica prateada, e o ar esfria de repente.",hold=3.4,zoom=[1.0,1.12],pan=[Z0,SN],grade=COOL,sfx=[[0.3,"mem_wind",-10]]),
 fr(art="doe",mode="glow",snape=True,trans="flash",text="Na ponta da varinha nasce uma luz. Ela vem da lembrança mais querida.",hold=3.6,zoom=[1.0,1.12],pan=[V(-0.3,0),V(0.1,0)],grade=COOL,sfx=[[0.4,"mem_shimmer",-6]]),
 fr(art="doe",mode="appear",snape=True,trans="cut",text="Uma corça de prata surge, silenciosa. A mesma forma que um dia foi dela.",hold=4.2,zoom=[1.0,1.2],pan=[V(-0.2,0.1),V(0.2,0.1)],grade=COOL,sfx=[[0.4,"mem_chime",-4]]),
 fr(art="doe",mode="leave",snape=True,trans="cut",text="Ela o observa por um instante... e segue para onde ele não pode ir.",hold=4.6,zoom=[1.0,1.18],pan=[Z0,V(0.5,0.1)],grade=COOL,sfx=[[2.0,"mem_sparkle",-6]]),
 fr(art="shop",tint=C(0.7,0.85,1.0),silver=True,text="O professor abaixa a varinha. O silêncio, desta vez, não pesa tanto.",hold=4.2,zoom=[1.1,1.3],pan=[V(0.4,0.1),V(0.6,0.0)],grade=COOL),
])
# ---------------- Fase 4
dump("memoria_gelo","A Espada sob o Gelo","Pedido especial da Fase 4",[
 fr(art="shop",tint=C(0.6,0.85,1.0),silver=True,text="O caldeirão congela por um instante. O professor se lembra de uma noite de neve.",hold=3.6,zoom=[1.0,1.12],pan=[Z0,SN],grade=COOL,sfx=[[0.3,"mem_wind",-8]]),
 fr(art="frost",phase="forest",trans="flash",text="Uma floresta coberta de neve. Nenhum som, só o vento.",hold=3.2,zoom=[1.0,1.08],pan=[V(-0.3,0),V(0.3,0)],grade=COOL,sfx=[[0.2,"mem_wind",-6]]),
 fr(art="frost",phase="doe",text="Uma corça de prata atravessa a mata, guiando alguém que ainda não sabe que precisa de ajuda.",hold=5.0,zoom=[1.1,1.25],pan=[V(-0.6,0.2),V(0.1,0.2)],grade=COOL,sfx=[[1.0,"mem_chime",-8]]),
 fr(art="frost",phase="pond",text="No fundo de um lago congelado, uma espada brilha, esperando por quem a mereça.",hold=5.0,zoom=[1.0,1.35],pan=[V(0.0,0.1),V(0.5,0.4)],grade=COOL,sfx=[[0.5,"mem_shimmer",-6],[3.6,"mem_ice",-4]]),
 fr(art="frost",phase="watch",trans="cut",text="Entre as árvores, ele observa de longe. Ninguém pode saber que ele está ali.",hold=4.8,zoom=[1.15,1.35],pan=[V(-0.6,0.2),V(-0.45,0.25)],grade=COOL),
 fr(art="frost",phase="leave",trans="cut",text="O gelo se parte. A espada é encontrada. E o homem de preto some na neve, sem esperar agradecimento.",hold=6.0,zoom=[1.0,1.2],pan=[V(0.3,0.2),V(-0.2,0.1)],grade=COOL,sfx=[[0.4,"mem_ice",-3],[2.2,"mem_glass",-6]]),
 fr(art="shop",tint=C(0.6,0.85,1.0),text="De volta à loja, ele serve uma poção gelada. Algumas bondades nunca precisam de testemunhas.",hold=4.6,zoom=[1.1,1.3],pan=[V(0.4,0.1),V(0.6,0.0)],grade=COOL),
])
# ---------------- Fase 5
dump("memoria_verdade","O Frasco de Memórias","Pedido especial da Fase 5",[
 fr(art="shop",tint=C(0.75,0.55,1.0),text="Há verdades que o tempo guarda melhor do que as palavras.",hold=3.4,zoom=[1.0,1.12],pan=[Z0,SN],grade=C(1.0,0.94,1.1)),
 fr(art="vial",phase="study",trans="flash",text="Numa sala silenciosa, ele prepara um frasco de cristal.",hold=3.4,zoom=[1.0,1.1],pan=[V(-0.3,0),V(0.2,0)],sfx=[[0.5,"mem_glass",-8]]),
 fr(art="vial",phase="draw",trans="cut",text="Com a ponta da varinha, recolhe os fios prateados das próprias lembranças.",hold=5.2,zoom=[1.1,1.35],pan=[V(-0.6,0.2),V(-0.2,0.1)],sfx=[[0.5,"mem_shimmer",-4],[3.6,"mem_heart",-8]]),
 fr(art="vial",phase="fill",trans="cut",text="Cada fio carrega um pedaço da história: um jardim, um livro, uma corça...",hold=4.2,zoom=[1.2,1.2],pan=[V(-0.3,0.1),V(0.1,0.1)],sfx=[[1.0,"mem_chime",-8]]),
 fr(art="vial",phase="pensieve",trans="cut",text="Tudo o que nunca disse em voz alta agora cabe num frasco. A verdade só precisa de alguém para ver.",hold=6.0,zoom=[1.0,1.3],pan=[V(0.0,0.2),V(0.5,0.3)],sfx=[[1.5,"mem_glass",-4],[3.2,"mem_chime",-6]]),
 fr(art="shop",tint=C(0.75,0.55,1.0),text="O professor fecha o armário. Algumas verdades esperam o momento certo.",hold=4.2,zoom=[1.1,1.3],pan=[V(0.4,0.1),V(0.6,0.0)],grade=C(1.0,0.94,1.1)),
])
# ---------------- Fase 6
dump("memoria_fenix","Uma Pena de Fênix","Pedido especial da Fase 6",[
 fr(art="shop",tint=C(1.0,0.85,0.35),text="O elixir dourado borbulha. Dizem que traz sorte a quem sabe merecê-la.",hold=3.6,zoom=[1.0,1.12],pan=[Z0,SN],grade=WARM),
 fr(art="tower",phase="calm",trans="flash",text="Noite alta, no topo da torre. O castelo dorme lá embaixo.",hold=3.4,zoom=[1.0,1.1],pan=[V(0.2,0),V(-0.2,0)],sfx=[[0.2,"mem_wind",-8]]),
 fr(art="tower",phase="phoenix",trans="cut",text="Uma chama cruza o céu: a fênix, símbolo de quem insiste em recomeçar.",hold=5.4,zoom=[1.0,1.18],pan=[V(-0.4,-0.1),V(0.3,-0.1)],sfx=[[0.8,"mem_fire",-4]]),
 fr(art="tower",phase="feather",trans="cut",text="Ela deixa cair uma pena dourada. Pequena, quente, cheia de sorte.",hold=5.6,zoom=[1.1,1.35],pan=[V(-0.2,-0.1),V(-0.6,0.2)],sfx=[[1.0,"mem_shimmer",-5],[4.6,"mem_chime",-5]]),
 fr(art="tower",phase="promise",trans="cut",text="Ele a guarda junto ao peito e escolhe, mais uma vez, de que lado quer estar.",hold=5.2,zoom=[1.2,1.4],pan=[V(-0.6,0.2),V(-0.6,0.25)],grade=WARM,sfx=[[0.5,"mem_card",-8]]),
 fr(art="shop",tint=C(1.0,0.85,0.35),text="Quando tudo parece perdido, uma pequena chama de esperança ainda cruza o céu.",hold=4.6,zoom=[1.1,1.3],pan=[V(0.4,0.1),V(0.6,0.0)],grade=WARM),
])
# ---------------- Final
GOLD=C(1.06,0.98,0.9)
dump("memoria_final","Sempre","Desfecho · conclua a Fase 6",[
 fr(art="shop",tint=C(1.0,0.8,0.5),rain=True,sign="FECHADO",jars_row=True,text="A última poção foi entregue. A loja, finalmente, fecha as portas.",hold=3.8,zoom=[1.0,1.12],pan=[Z0,V(0.3,0.1)],sfx=[[0.2,"mem_bell",-6],[0.8,"mem_wind",-12]]),
 fr(art="shop",tint=C(1.0,0.8,0.5),rain=True,sign="FECHADO",jars_row=True,jars_anim=True,trans="cut",text="Seis poções. Seis lembranças. Cada uma guardada num frasco, no fundo da prateleira.",hold=6.4,zoom=[1.1,1.35],pan=[V(-0.1,-0.4),V(-0.1,-0.5)],sfx=[[0.2,"mem_chime",-8],[1.1,"mem_chime",-8],[2.0,"mem_chime",-8],[2.9,"mem_chime",-8],[3.8,"mem_chime",-8],[4.7,"mem_card",-8]]),
 fr(art="montage",trans="flash",text="Um jardim. Um livro. Uma luz de prata. O gelo. A verdade. Uma chama de fênix.",hold=7.0,zoom=[1.0,1.08],grade=GOLD,sfx=[[0.5,"mem_shimmer",-8],[1.5,"mem_shimmer",-8],[2.5,"mem_shimmer",-8],[3.5,"mem_shimmer",-8],[4.5,"mem_shimmer",-8],[5.5,"mem_shimmer",-8]]),
 fr(art="shop",tint=C(1.0,0.8,0.5),rain=True,sign="FECHADO",jars=6,ghost=1.0,text="E a corça de prata atravessa a loja, devagar, como quem vem buscar um velho amigo.",hold=6.2,zoom=[1.0,1.15],pan=[V(-0.3,0),V(0.4,0.1)],sfx=[[0.8,"mem_chime",-4],[3.0,"mem_shimmer",-6]]),
 fr(art="shop",tint=C(1.0,0.8,0.5),jars=6,dawn=0.7,door=True,door_open=True,sign="FECHADO",snape_x=300,trans="flash",text="A porta se abre sozinha. Lá fora, o dia nasce sobre Hogsmeade.",hold=5.0,zoom=[1.0,1.2],pan=[V(0.2,0),V(0.7,0.1)],grade=GOLD,sfx=[[0.5,"mem_bell",-4],[1.2,"mem_open",-8]]),
 fr(art="shop",tint=C(1.0,0.8,0.5),jars=6,dawn=1.0,door=True,door_open=True,sign="FECHADO",sign_flip=True,snape_x=300,trans="cut",text="Algumas dores não se curam. Mas podem virar poções, e isso ele sabe fazer.",hold=5.6,zoom=[1.1,1.3],pan=[V(0.4,0),V(0.3,-0.4)],grade=GOLD,sfx=[[2.0,"mem_page",-6],[2.7,"mem_chime",-5]]),
 fr(art="shop",tint=C(1.0,0.8,0.5),jars=6,dawn=1.0,door=True,door_open=True,sign="ABERTO",snape_x=300,trans="cut",text="E o Professor de Poções vira a placa mais uma vez: ABERTO.",hold=5.4,zoom=[1.0,1.3],pan=[V(0.0,0.0),V(0.5,-0.2)],grade=GOLD,sfx=[[0.6,"mem_card",-6]]),
],music="memoria_final",finale=True)
print("ok")
