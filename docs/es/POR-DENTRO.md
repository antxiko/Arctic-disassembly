# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `arctic.rom` (131.072 bytes, sha1 `e8e416977f5dae3635362c513bba004ea89a0bf4`):

    make comprueba    # el sha256 del volcado
    make              # los listados, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX2)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 131.072 |
| de ellos, código | 11.816 |
| y datos, con nombre | 119.256 |
| bytes sin identificar | 0 |
| instrucciones | 6.060 |
| instrucciones comentadas | 2.909 (48,0 %) |
| rutinas y etiquetas | 732 |

En las **14.098 vueltas** de las 31 soluciones, las bolas y la memoria de vídeo entera del cartucho son iguales a las que calculamos y pintamos desde la ROM. Todo está medido en nuestro emulador, no en un MSX2. Con diez bolas y a velocidad 3, allí el juego no llega siempre a su ritmo.

## Cómo va

Todo pasa en un bucle (`vuelta`, 0x80CE): mira una tecla, mueve cada bola tantos pasos como velocidad lleve y comprueba los choques. Cada tipo de vía es una lista de reglas: en tal paso, si vienes en tal rumbo, sales en tal otro. Las hay para **16 rumbos**.

Cada mapa son una, dos o tres capas de vías. Al juntarlas, donde se cruzan dos el juego apunta cuál tapa a cuál.

## De qué año es

**El cartucho no lo dice.** El volcado se llama «1987», pero [Generation MSX](https://www.generation-msx.nl/software/artdink-corporation/arctic/1342) lo da de julio de 1989, y es lo que hemos puesto aquí. Tampoco lleva ningún nombre de persona: solo **Artdink** y **Pony Canyon Inc.**

## Los otros volcados

| | |
|---|---|
| El «1989» | este mismo, retocado: guarda unas rutinas en otro sitio de la memoria. No sabemos para qué |
| El disquete, y el marcado «[b]» | una conversión posterior, de 1990 según su texto |
