# Memória de desenvolvimento — Entre o Sono e as Sombras

Este documento orienta quem assumir o projeto. Leia também `README.md`, `docs/Arquitetura.md`, `docs/Capitulo_II.md` e os scripts atuais antes de modificar o jogo. Confirme cada afirmação sobre funcionamento executando a versão presente no repositório.

## Identidade e objetivo

Jogo original de terror psicológico, aventura, furtividade e puzzle platformer em 2.5D. A criança tem cerca de oito anos, não usa armas e atravessa uma casa ampliada por memórias e pesadelos. A história é contada por objetos, luz, som, movimento e acontecimentos. Evite narrador, diálogos explicativos e textos que resolvam a interpretação pelo jogador. O coelho de pelúcia é um motivo recorrente ligado à memória da criança.

Little Nightmares, Limbo e Inside são referências de escala, silêncio, ritmo, leitura de silhuetas e encenação lateral. **Não copiar** personagens, monstros, modelos, cenários, puzzles específicos, mapas, animações, sons ou músicas dessas obras. O vocabulário visual deste projeto pode surgir da casa, de móveis infantis deformados, espelhos, tecido envelhecido, madeira, mecanismos e anatomias originais.

## Estado verificável em dezembro de 2026

- Godot 4.8, renderizador Forward+, Blender 5.3. Projeto principal em `scenes/environments/Chapter.tscn` e `scripts/systems/SceneManager.gd`.
- Capítulo I começa no quarto, passa pelo corredor, pela Mãe Sem Rosto, pelo átrio de três alas e pelo andar inferior. Os checkpoints originais 0 a 8 estão no projeto. `ReturnHome.gd` conduz a transição ao capítulo II.
- Capítulo II, **A Vigília**, usa `scripts/systems/DreamChapter.gd`, coordenadas X 603 a 701 e checkpoints 9 a 12. Existem um puzzle de três mostradores, travessia durante ciclos de escuta, manivela, perseguição e coelho na saída. A criatura `Vigilia` foi criada por `scripts/tools/dream.py`. O cenário recebeu `RibArch`, `CribTower` e `RootHand`, gerados por `scripts/tools/nightmare_sets.py`. Os arquivos editáveis ficam em `assets/models/blender` e os GLBs em `assets/models`.
- Capítulo III, **O quarto impossível**, usa `scripts/systems/NightmareThree.gd`, coordenadas X 753 a 857 e checkpoints 13 e 14. A galeria ensina a alinhar a sombra em pé e depois pede a posição agachada sob a ronda do colosso. O dormitório mantém as três criaturas adormecidas e a grade de contrapeso. A porta enraizada encerra o capítulo e antecipa o IV.
- `ui/Menu.gd` mantém Continuar e Novo jogo na tela principal. Há seleção de capítulos dentro de Configurações para revisão. Conferir se a seleção está bloqueada por progresso antes de publicar o jogo.
- O teste `scripts/tests/dream_chapter.gd` percorreu o capítulo II com soluções conhecidas e chegou ao III. `scripts/tests/nightmare_three.gd` percorreu o III até a saída. `scripts/tests/dream_restore.gd` verificou a transição e o reinício após captura nos checkpoints do II. Também houve execução renderizada em janela. Isso demonstra uma rota testada, não substitui teste humano de dificuldade, atmosfera e todos os caminhos possíveis.
- O executável Windows e o PCK são exportações locais, ignoradas pelo Git. Para jogar a versão da fonte use `JOGAR.cmd`. Para exportar, use `export_presets.cfg` e Godot 4.8.

## Problemas que a próxima pessoa deve enfrentar primeiro

O roteiro de validação da passagem e da recuperação pelo checkpoint 14 está
em [Dormitório do Capítulo III](Dormitorio_do_Capitulo_III.md).

1. Rever visualmente o capítulo II em jogo. O usuário mostrou uma captura em que espelho, discos, cama e cortina formavam uma fileira repetitiva. Parte dessa composição foi refeita com três modelos originais, mas materiais, volumetria, sombras, poses e variedade de ambientes ainda precisam de um passe artístico sério. Não declarar arte final com base em uma única captura.
2. Observar um jogador novo na galeria do III e medir quanto tempo leva para associar a marca no piso à silhueta e perceber que a segunda exige agachar. A rota é completa no teste, mas a clareza das pistas e o ritmo da busca precisam de validação humana.
3. Testar com jogador humano os capítulos II e III, inclusive falhas, retomada pelo menu e saídas. Os testes automatizados percorrem uma solução conhecida. Medir colisões, câmera, tempo de leitura de pistas e desempenho em perfil cinematográfico.
4. Revisar `ui/Menu.gd` e salvamento. A seleção de capítulos serve à revisão e não deve adiantar o progresso normal sem uma decisão de produto. Verificar o rótulo legado “Rever desfecho”, a marca `finished` e o que ocorre ao retomar no fim do capítulo III.
5. Manter arquivos `.blend` e scripts geradores coerentes com os GLBs. A criatura atual usa pivôs e animação procedural. Um rig mais completo, movimento com peso e materiais de pele, tecido e osso devem substituir o acabamento temporário sem quebrar a silhueta e as colisões.

## História linear proposta

O arco deve formar uma única travessia. Cada final abre fisicamente o próximo ambiente. O menu principal continua simples. Os títulos abaixo são nomes de trabalho.

| Parte | Função na história | Mecânica e imagem principal | Estado |
| --- | --- | --- | --- |
| I — A casa que cresceu | A criança desperta, percebe a sombra independente e segue o coelho. | Mãe Sem Rosto, esconderijos, casa distorcida, memórias no andar inferior. | Implementado, exige refinamento contínuo. |
| II — A Vigília | O abraço do coelho leva a um dormitório onde dormir parece perigoso. | Mostradores, ciclos de escuta, Vigilantes, perseguição. | Percurso implementado e testado, arte em revisão. |
| III — O quarto impossível | A criança sai do dormitório e encontra cópias de sua casa que mudam de escala e posição. | Colosso, sombra própria, camas e portas deslocadas. | Travessia curta implementada; expandir. |
| IV — O reservatório dos que dormem | A porta enraizada leva a um poço submerso. Três figuras dormem sob as raízes; a vibração acorda a criatura mais próxima. | Válvula, reservatório ascendente, grade e plataformas que formam uma subida; captura por ruído e checkpoint. | Primeiro percurso jogável integrado ao fim do III; revisão visual e de ritmo pendente. |
| V — O berçário vazio | Brinquedos e móveis revelam versões contraditórias da mesma lembrança. | Dois projetores de sombra, abrigo e captura no corredor do Cuidador, reencontro com o coelho. | Percurso jogável conectado ao IV. Pistas disponíveis para revisão em primeira partida. |
| VI — Antes do amanhecer | A criança reencontra o quarto inicial e decide se aproxima ou evita a memória que a casa deformou. | Vigia de luz fria, tear com contrapeso, Suspensa e quarto ao amanhecer. | Rota jogável conectada ao berçário. |

O Capítulo IV tem um primeiro percurso jogável, descrito em [Capítulo IV](Capitulo_IV.md). O V leva diretamente ao VI pela sala do coelho. A interação junto à janela do VI abre o [Capítulo VII](Capitulo_VII.md), com o retorno ao quarto e o desfecho. Não preencher lacunas de narrativa com texto expositivo. Antes de produzir cada capítulo, fazer roteiro de cenas com início, desenvolvimento, ápice e transição, além de um mapa de ritmo entre exploração, puzzle, silêncio e ameaça. Introduzir apenas uma mecânica nova por trecho de aprendizagem e depois combiná-la com as anteriores.

## Contratos técnicos e validação

- Uma unidade equivale aproximadamente a um metro. X é avanço principal, Y é altura e Z dá profundidade limitada. O protagonista usa `CharacterBody3D`. Modelos GLB são visuais, colisões ficam em cenas ou corpos do Godot.
- `SceneManager.gd` guarda `SPAWN` e distribui a atualização por checkpoint. `SaveSystem.gd` grava em `user://`. Ao inserir capítulos, atualizar transição, checkpoints, menu e restauração após captura juntos.
- `House.gd` instancia modelos, aplica materiais por nome e reduz a visibilidade por distância. Personagens que precisam aparecer fora desse controle são removidos de `room.props` e devem receber visibilidade própria.
- Não deixar teste que apenas imprime sucesso. Uma verificação de percurso deve alcançar o estado final, falhar com código diferente de zero quando presa, e conferir as interações sem teleportar a criança.
- Validar importação limpa, execução renderizada, ao menos uma rota completa com comandos, captura e reinício, e captura de tela dos momentos principais. Inspecionar a imagem. Um log sem erro não atesta qualidade visual.
- Evitar gerar ou buscar música reconhecível das obras de referência. Sons e música devem ser originais ou provenientes de material autorizado.

## Próxima sequência de trabalho recomendada

Revisar o percurso vertical do IV em uma partida humana: legibilidade das três figuras, tempo de resposta da criatura, leitura da válvula e queda segura sobre as plataformas. Depois, desenhar o Capítulo V e sua ligação com a saída do poço; V ainda não existe.
