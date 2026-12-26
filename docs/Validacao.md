# Validação do capítulo I

Godot 4.8 estável, Blender 5.3.1, Intel Iris Xe, Windows. As medições representam esta máquina e variam com a carga.

## Repetir os testes

Na raiz do projeto, use PowerShell.

```powershell
$godot = '..\..\Ferramentas\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --import
foreach ($nome in 'motion','systems','menu','lower','route') {
    & $godot --headless --fixed-fps 60 -s "scripts/tests/$nome.gd"
    if ($LASTEXITCODE -ne 0) { throw "Falha em $nome" }
}
& $godot --resolution 960x540 --fixed-fps 60 -s scripts/tests/route.gd -- --cinema
& $godot -s scripts/tests/bench.gd
```

- motion mede a altura do salto, deslocamento e aterrissagem. Pico observado de 1,076 m.
- systems verifica colisão da porta, escalada, mão no vidro, abertura do armário, escuta, audição, investigação, captura no segundo trecho de fuga e altura da passagem. Usa posicionamento direto para isolar casos.
- menu usa um arquivo de teste separado. Verifica remapeamento, pausa, salvamento e Continuar.
- lower testa a grade antes da solução, erro e retomada da sequência, captura sem distração, retorno à fuga, ponteiros e encerramento.
- route aplica comandos de movimento, interação, salto, esconderijo e corrida. Provoca uma captura e testa o retorno, as duas fugas, as três caldeiras, a sequência de brinquedos, a distração e o abraço final. O percurso com janela usa áudio 3D e salva capturas em docs/capturas. Sem janela, os arquivos de áudio são carregados e a reprodução é desativada para evitar acúmulo de vozes no driver fictício.
- bench mede 90 quadros por perfil no quarto após aquecimento. views captura enquadramentos específicos com reposicionamento.

## Limites atuais

O percurso automatizado conhece as soluções e não mede o tempo de uma primeira partida humana. As duas fugas e as aparições são dirigidas. A audição usa alcance e intensidade. A visão usa direção, distância, postura e abrigo, sem teste de oclusão por geometria arbitrária. As animações são poses procedurais sobre articulações rígidas, sem esqueleto deformável nem biblioteca completa de clipes. Há possíveis interseções de roupa e mãos com móveis. O cenário usa módulos repetidos. A névoa combina planos de luz com volume no perfil cinematográfico. Não há iluminação global em tempo real ou trilha musical. Os efeitos são sintetizados. Não houve avaliação auditiva humana, teste prolongado ou validação em outras GPUs.
