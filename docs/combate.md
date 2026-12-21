# Reglas de combate — Memoria de fuego

## Principio

El disparo existe para que el cuerpo sienta peligro. **Huir es una victoria válida.** El juego no lleva marcador de bajas.

## Recursos

- Arma: pistola que Elena casi no debería tener (la encuentra o se la deja Chepe solo si hay crisis).
- Munición: **6 tiros** al empezar el peligro. No hay cajas de ammo en la calle.
- Vida: no es una barra arcade. 3 estados: **entera / herida / crítica**. Herida obliga a buscar a Rosa o a esconderte. Crítica: desmayo → recorte “te levantaron vecinos” o game over blando (reintento desde casa).

## Acciones

| Acción | Input prototipo | Resultado |
|---|---|---|
| Caminar | WASD | Silencio relativo |
| Correr | Shift | Más ruido; el retén te ve antes |
| Hablar | E | Diálogo |
| Cubrirte | cerca de muro | El proyectil enemigo no te da |
| Disparar | clic izquierdo | Gasta 1 bala; alerta a todos |
| Huir a zona segura | entrar a pulpería o casa | Combate termina; ficha “sobreviviste” |

## IA del retén (prototipo)

- Patrulla este–oeste frente a la barrera.
- Cono de visión corto.
- Si te ve en la calle en toque de queda: grito → 1.5 s para meterte a un interior → si no, persigue.
- Dispara lento (cadencia baja). No es un deathmatch.

## Lo que cuenta como éxito

- Llegar a un interior.
- Cruzar al callejón sin ser visto.
- Un tiro de aviso que hace retroceder al guardia **una vez**; el segundo ya es letal y cambia el final.

## Lo que rompe la historia

- Disparar a Rosa, Teresita o Chepe → `killed_civilian`. Pantalla: *“Esto no es un juego de puntos.”* Fin oscuro, sin score.
- Rematar a alguien rendido (si se implementa más adelante): mismo corte.

## Lo que no se diseña nunca

- Masacres históricas como oleadas de enemigos.
- El Mozote, el asesinato de Romero u operativos reales como “nivel de disparos”.
- Simulación de táctica militar real (formaciones, calibres, procedimientos).

## Feedback al jugador

- Cada disparo: flash, sonido seco, el Cuaderno puede anotar *“Hoy disparé.”*
- Huida: el capítulo puede cerrar igual de “completo” que si disparaste.
