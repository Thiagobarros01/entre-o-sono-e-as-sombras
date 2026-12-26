# Entre o Sono e as Sombras • Capítulo I

Godot 4.8, Blender 5.3. Um metro por unidade. X avança, Y sobe, Z positivo aproxima da lente. A origem de cada ator fica entre os pés. O corredor limita Z para manter a leitura dos saltos. A física governa o corpo, a pose acompanha a velocidade real.

Chapter é a raiz de composição. SceneManager coordena a sequência quarto → móvel → vigília → fuga → escada. PlayerController controla um CharacterBody3D. CameraController recebe posição e fase. InteractionSystem interpreta E, PuzzleSystem mantém o móvel e StealthSystem resolve abrigo. MonsterAI controla patrulha e percepção. LightingManager e AudioManager recebem o estado dramático. SaveSystem grava progresso em user://. O menu pausa a árvore.

A pasta assets/models/blender guarda os modelos editáveis, fora da importação do Godot. Cada módulo Blender exporta um GLB em assets/models. Os pivôs articulados são um contrato com a animação. Manter nomes, orientação e origem ao substituir. Colisões simples independem da malha visual. Reutilizar PackedScene e materiais compartilhados. Priorizar sombras locais próximas e medir o custo na GPU integrada.

Validar importação limpa, deslocamento, salto, bloqueios, solução, captura, restauração e desfecho. Revisar imagens na câmera real e medir o tempo de quadro separadamente dos testes sem janela.

## Reconstrução dos recursos

Abra o PowerShell na raiz. Python 3 com NumPy e Pillow gera mapas e efeitos. O Blender executa build.py com seu próprio Python. Os comandos substituem os recursos gerados de mesmo nome. Preserve edições manuais antes de regenerar.

```powershell
python scripts/tools/textures.py
python scripts/tools/foley.py
python scripts/tools/chimes.py
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' -b --factory-startup --python-exit-code 1 -P scripts/tools/build.py
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' -b --factory-startup --python-exit-code 1 -P scripts/tools/dressing.py
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' -b --factory-startup --python-exit-code 1 -P scripts/tools/lower_floor.py
& '..\..\Ferramentas\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe' --headless --import
```

Para editar um modelo individual, abra o .blend correspondente e exporte em glTF binário com modificadores aplicados, Y para cima e o mesmo nome em assets/models. Em Child e Mother preserve Body, Head, ArmL/R, ElbowL/R, LegL/R e KneeL/R. A função pos do gerador converte coordenadas do jogo para o Blender. A função finish de House associa materiais pelo nome e usa projeção triplanar com mapas de cor, normal e ORM. O canal vermelho guarda oclusão, verde rugosidade e azul metalicidade.

## Integração

- House monta módulos GLB, guarda referências de interação e limita a visibilidade por distância. A cena Player separa colisão e modelo. O ajuste artístico de escala não deve alterar o alcance dos saltos.
- PuzzleSystem limita o movimento horizontal do baú. A subida assistida em PlayerController depende da borda junto a X 15,5. Ao mudar o móvel fixo, atualizar ambos e o teste systems.
- Os checkpoints 0, 1 e 2 recompõem porta, baú, posição e estado da criatura. Não serializam um instante de física. O retorno ao menu mantém o último checkpoint.
- MonsterAI recebe eventos de passo do controlador. A entrada na fuga reposiciona a criatura atrás da criança. A passagem sob o móvel encerra a perseguição. A câmera se afasta e desce na escada.
- AudioManager reutiliza 14 vozes espaciais além da chuva contínua. LightingManager limita luzes e sombras pela distância. O perfil econômico conserva o mesmo renderizador.

## Direção de cena do capítulo I

SetDressing posiciona retratos, móbile, galhos, lustres e lances de escada distantes. A folha direita de cada armário é articulada em execução em torno da dobradiça. MemoryBeat controla o trem e a mão no vidro. SceneManager reinicia esses eventos nos checkpoints. A pausa de escuta da Mãe ocorre uma vez por tentativa junto ao primeiro armário do corredor de patrulha.

Para gerar apenas os dois personagens, use build.py com os argumentos finais -- --actors. Preserve os pivôs Scarf e FootL/R da criança, Skirt e HandL/R da Mãe e Digit0 a Digit4 da mão no vidro. O gerador dressing.py importa as funções de modelagem de build.py. Execute ambos pela raiz do projeto.

O teste route aceita -- --cinema para usar o perfil completo e capturar momentos do percurso. Sem o argumento, a versão com janela usa o perfil econômico. As capturas são locais e ficam fora do versionamento.

## O andar inferior

A escada marca a passagem entre os dois espaços físicos. SceneManager aplica o corte no escuro e recompõe o jogador no início da oficina. As coordenadas de retorno estão em SPAWN. Os três índices originais foram preservados.

| Índice | Local de retorno | Estado restaurado |
|---|---|---|
| 3 | Casa de máquinas | Mostradores desalinhados |
| 4 | Galeria de espelhos | Primeira grade aberta |
| 5 | Salão dos sinos | Duas grades abertas, trem disponível |
| 6 | Corredor dos vultos | Distração resolvida, última fuga pronta |
| 7 | Quarto de volta | Passagem fechada atrás da criança, coelho na cama |

LowerFloor coordena quatro módulos. LowerScenery cria o espaço e atrasa os reflexos em até 39 ciclos de física. MemoryPuzzles trata os ponteiros e a sequência de luzes. BellHunt controla a investigação do trem e usa as articulações de MonsterAI. ReturnHome sincroniza a aproximação, o abraço, o relógio, a sombra e o corte final. A marca finished permite rever o desfecho pelo menu.

O gerador lower_floor.py usa os auxiliares de build.py. Conservar os nomes Needle e Wheel ao alterar a caldeira e os dois nós Ponteiro do relógio. Os três timbres mecânicos, pulsações, batidas e tique-taque vêm de chimes.py.
