# Capítulo II — A Vigília

A criança abraça o coelho no quarto de volta. O corte no escuro a deixa num dormitório desproporcional, com camas vazias, espelhos e figuras cobertas. O coelho reaparece ao fim do percurso. A história permanece visual.

A primeira passagem usa três mostradores. Pequenos grupos de coelhos atrás deles indicam quantas vezes girar cada botão. E altera o mostrador próximo. A grade sobe quando os três correspondem às pistas.

O dormitório seguinte abriga o Vigilante, uma criatura original de quatro membros e duas máscaras. Seu corpo sobe ao inspirar e vira durante o período de escuta. Correr nessa janela acumula suspeita e causa captura. Agachar permite passar devagar. O mecanismo junto à criatura só responde fora da janela de escuta.

A última manivela exige duas interações. Depois da grade, outro Vigilante persegue a criança, que deve correr e saltar os móveis. O coelho, junto à saída iluminada, encerra o capítulo ao ser tocado com E.

Os checkpoints 9 a 12 restauram as grades anteriores e o encontro atual. O fim do capítulo I encaminha ao II. O menu oferece acesso direto ao II para revisão. A seleção direta grava o checkpoint, como Continuar.

DreamChapter monta a área entre X 603 e 701, fora do átrio. Os dois Vigilantes têm visibilidade própria. O arquivo editável da criatura fica em assets/models/blender/Vigilia.blend. scripts/tools/dream.py gera esse arquivo e o GLB, incluindo animação de membros e respiração. A animação usa articulações por pivôs. Refinamento anatômico, materiais e atuação ainda comportam trabalho artístico.

A validação dream_chapter percorre toda a área por comandos de movimento e interação. dream_restore verifica transição e restauração após captura. Logs em docs/logs e capturas em docs/capturas são gerados localmente. A duração do teste automatizado usa soluções conhecidas e não estima a duração de uma primeira partida humana.

Abra JOGAR.cmd para executar o projeto atualizado. O executável Windows também foi reexportado e aberto após a validação. O menu oferece acesso direto ao capítulo II.

## Revisão visual do dormitório

A composição de `DreamChapter` foi refeita após revisão das capturas em jogo. `scripts/tools/nightmare_sets.py` gera `RibArch`, `CribTower` e `RootHand` em GLB e os arquivos editáveis em Blender. As peças substituem parte da repetição de camas, cortinas, espelhos e portas. Os mostradores agora ficam na parede.

O percurso da fase 2 foi verificado no Godot com movimento e interações automatizadas após a troca dos cenários. A checagem também foi executada com a janela aberta e capturas renderizadas em `docs/capturas`.
