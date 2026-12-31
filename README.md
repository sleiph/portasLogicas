# portasLogicas

Programa de simulação de portas lógicas, com fórmulas booleanas e valor de fontes variável. Feito em GDScript, no Godot 4.8 (a versão original, em C# no Unity, está na branch `unity`). `¯\_(ツ)_/¯`

![portasLogicas](/img/capa.png)

### Como usar
Abra a pasta no Godot (`project.godot`) e aperte <kbd>F5</kbd>.

- Clique numa fonte (A–H) pra ligar ou desligar.
- Arraste portas e conectores da barra de baixo pra área de trabalho.
- Arraste as pontas dos conectores até os pinos.
- Clique com o botão direito numa porta ou conector pra apagar.
- A engrenagem abre os botões de sair, mostrar fórmulas, sobre e limpar a área de trabalho (que também desliga as fontes; não tem como desfazer).

### Como está organizado
| Arquivo | O que faz |
| --- | --- |
| `scripts/circuit.gd` | calcula valores e fórmulas |
| `scripts/main.gd` | arrastar, soltar e regras de posicionamento |
| `scripts/gate.gd`, `source.gd`, `wire.gd` | porta, fonte e conector |
| `scripts/menu.gd` | botões do canto |
| `scenes/main.tscn` | a única cena |

Os sprites são brancos pra poder escolher a cor no código.

Pra rodar os testes:

```bash
godot --headless -s tests/test_main.gd
```

---
Algumas mudanças que eu quero fazer são:
- Perpétuos:
	- ~~diminuir a quantidade de código na função update (melhorar performance).~~
	- acessibilidade.
	- intuitividade.
	- Diminuir tamanho do programa.
- Já deviam ter sido feitas, mas por algum motivo não foram:
	- ~~botão pra resetar/limpar a área de trabalho.~~
	- ~~botão pra excluir portas e conectores.~~
	- adicionar a versão do programa no @/ aumentar o tamanho das letras.
	- ~~não iniciar em tela cheia por padrão.~~
	- mudar o texto do header do programa.
- Fáceis:
	- alertas de curto-circuito, ligação de duas entradas, etc...
	- modo preto e branco pra impressão, ou pra gente séria.
	- botão na interface pra mudar o esquema de cores.
	- mudar a cor dos conectores, dependendo do valor conectado.
	- *hovertext* na interface.
	- mudar o prefab da porta na área de trabalho.
	- mudar a tela de intro.
	- aba de ferramentas ser retráctil.
	- separar o script de componentes em entradas e saídas?
	- sons?
	- ~~trocar os colliders de check de validade de posicionamento por checks mais simples de x e y~~
- Médias:
	- conectores mais intuitivos.
	- tabela de valores
	- botão no menu pra mostrar a tabela de valores.
	- animações no menu e, com um pouco mais de ambição, nas portas.
	- quantidade variável de entradas/saídas nas portas.
	- diminuir o tamanho dos *prefabs* e *sprites*, sem quebrar nada.
- Difíceis:
	- controles com o teclado
	- versão mobile.
	- layout adaptável.
	- ~~script mestre pra centralizar as mudanças de valor.~~
	- versão pixelada.

---
![academia de letras](/img/letras.jpg)

Todos os arquivos desse projeto (com exceção da fonte tipográfica utilizada) são de minha autoria e portanto podem ser livremente copiados ou editados por qualquer um, pra qualquer fim.
